local s_CSM_MRA_MultiRewardActivity = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_MRA_MultiRewardActivity:OnConstruct()
  self._ActivityConfigByID = {}
  self._ActivityInfoByID = {}
  self._RemainCountByActivityID = {}
  self._PendingCountRequestByActivityID = {}
  self._ActivityQueryActivityID = nil
  self._ActivityQueryContext = nil
  self._DeferredCountRequests = {}
  self.OnActivityQueryFinished = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._RequestedQueryByKey = {}
  self._TrackedActivityID = {}
  self._LoggedAmbiguousQuery = {}
  self._bActivityListReady = false
  self._bActivityListRequestInFlight = false
  self._CurrentActivityID = 0
  self._NextCountRefreshTimestamp = nil
  self._ActivitySubModule = nil
  self._DataUpdateDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self:_LoadActivityConfig()
  self._CountResponseHandler = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_MULTI_REWARD_ACTIVITY_DATA_RSP.cmd, self, self.OnReceiveCountResponse)
  self._CountNotifyHandler = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_MULTI_REWARD_ACTIVITY_COUNT_NTF.cmd, self, self.OnReceiveCountNotify)
  self._ActivityListResponseHandler = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_ACTIVITY_LIST_RES.cmd, self, self.OnReceiveActivityList)
  self._ActivityListNotifyHandler = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_ACTIVITY_LIST_NTF.cmd, self, self.OnReceiveActivityListNotify)
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self._QueryDisconnectedHandle = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.DisConnected, self, self.OnActivityQueryDisconnected)
  self._NetOnEstablishEventID = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.OnNetEstablished)
end

function s_CSM_MRA_MultiRewardActivity:OnInitialize()
  self._ActivitySubModule = self:GetOtherSubModule("Activity")
  if self._ActivitySubModule then
    self:_ImportActivityCenterData()
  else
    self:_RequestActivityList()
  end
  self._CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
end

function s_CSM_MRA_MultiRewardActivity:OnUnInitialize()
  self:OnActivityQueryDisconnected()
  _SP.NetWork:UnRegisterNetHandler(self._QueryDisconnectedHandle)
  self._QueryDisconnectedHandle = nil
  self._DeferredCountRequests = nil
  self.OnActivityQueryFinished:RemoveAll()
  if self._CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self._CoreTickHandle)
    self._CoreTickHandle = nil
  end
  if self._NetOnEstablishEventID then
    _SP.NetWork:UnRegisterNetHandler(self._NetOnEstablishEventID)
    self._NetOnEstablishEventID = nil
  end
  if self._CountResponseHandler then
    _SP.NetWork:UnRegisterNetHandler(self._CountResponseHandler)
    self._CountResponseHandler = nil
  end
  if self._CountNotifyHandler then
    _SP.NetWork:UnRegisterNetHandler(self._CountNotifyHandler)
    self._CountNotifyHandler = nil
  end
  if self._ActivityListResponseHandler then
    _SP.NetWork:UnRegisterNetHandler(self._ActivityListResponseHandler)
    self._ActivityListResponseHandler = nil
  end
  if self._ActivityListNotifyHandler then
    _SP.NetWork:UnRegisterNetHandler(self._ActivityListNotifyHandler)
    self._ActivityListNotifyHandler = nil
  end
  if self._DataUpdateDelegate then
    self._DataUpdateDelegate:RemoveAll()
    self._DataUpdateDelegate = nil
  end
  self._ActivitySubModule = nil
  self._ActivityConfigByID = nil
  self._ActivityInfoByID = nil
  self._RemainCountByActivityID = nil
  self._PendingCountRequestByActivityID = nil
  self._RequestedQueryByKey = nil
  self._TrackedActivityID = nil
  self._LoggedAmbiguousQuery = nil
end

function s_CSM_MRA_MultiRewardActivity:OnCoreTick()
  if not self:IsActivityQueryPending() then
    local ActivityID, bForce = next(self._DeferredCountRequests)
    if ActivityID then
      self._DeferredCountRequests[ActivityID] = nil
      self:_RequestCount(ActivityID, bForce)
    end
  end
  if not _SP.GameTimeClockSystem:IsServerTimeValid() then
    self._NextCountRefreshTimestamp = nil
    return
  end
  if nil == self._NextCountRefreshTimestamp then
    self:_ProcessRequestedQueries(true)
    self:_RecalculateNextCountRefreshTimestamp()
  end
  self:_ProcessPendingRequestedQueryUpdates()
  local CurrentServerTime = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
  if not CurrentServerTime then
    self._NextCountRefreshTimestamp = nil
    return
  end
  if self._NextCountRefreshTimestamp and self._NextCountRefreshTimestamp > 0 and CurrentServerTime >= self._NextCountRefreshTimestamp then
    self._NextCountRefreshTimestamp = nil
    self:_RefreshTrackedCountsAtBoundary()
    self:_RecalculateNextCountRefreshTimestamp()
  end
end

function s_CSM_MRA_MultiRewardActivity:OnReceiveActivityList(MsgInfo)
  if not MsgInfo then
    _SP.Logger.LogError("s_CSM_MRA_MultiRewardActivity:OnReceiveActivityList received nil message")
    return
  end
  self._bActivityListRequestInFlight = false
  if 0 ~= MsgInfo.result then
    _SP.Logger.LogWarnFormat("s_CSM_MRA_MultiRewardActivity:OnReceiveActivityList failed, result=%s, error=%s", tostring(MsgInfo.result), tostring(_SP.NetWork:GetErrorMessage(MsgInfo.result)))
    return
  end
  local ActivityList = MsgInfo.activity_list
  if not ActivityList or type(ActivityList.activity_infos) ~= "table" then
    _SP.Logger.LogWarn("s_CSM_MRA_MultiRewardActivity:OnReceiveActivityList missing activity list; preserving cached metadata")
    return
  end
  self:_ReplaceActivityInfo(ActivityList.activity_infos)
end

function s_CSM_MRA_MultiRewardActivity:OnReceiveActivityListNotify(MsgInfo)
  if not MsgInfo then
    _SP.Logger.LogError("s_CSM_MRA_MultiRewardActivity:OnReceiveActivityListNotify received nil message")
    return
  end
  self._bActivityListRequestInFlight = false
  local ActivityList = MsgInfo.activity_list
  if not ActivityList or type(ActivityList.activity_infos) ~= "table" then
    _SP.Logger.LogWarn("s_CSM_MRA_MultiRewardActivity:OnReceiveActivityListNotify missing activity list; preserving cached metadata")
    return
  end
  self:_ReplaceActivityInfo(ActivityList.activity_infos)
end

function s_CSM_MRA_MultiRewardActivity:OnReceiveCountResponse(MsgInfo)
  local RequestedActivityID = self._ActivityQueryActivityID
  local Context = self._ActivityQueryContext
  local ResponseActivityID = tonumber(MsgInfo and MsgInfo.activity_id) or 0
  if ResponseActivityID > 0 and RequestedActivityID and ResponseActivityID ~= RequestedActivityID then
    return
  end
  self._ActivityQueryActivityID = nil
  self._ActivityQueryContext = nil
  if RequestedActivityID then
    self._PendingCountRequestByActivityID[RequestedActivityID] = nil
  end
  if not MsgInfo then
    _SP.Logger.LogError("s_CSM_MRA_MultiRewardActivity:OnReceiveCountResponse received nil message")
    self.OnActivityQueryFinished:Broadcast(RequestedActivityID, false, Context)
    return
  end
  local ActivityID = tonumber(MsgInfo.activity_id) or 0
  if ActivityID > 0 then
    self._PendingCountRequestByActivityID[ActivityID] = nil
  else
    self._PendingCountRequestByActivityID = {}
  end
  if 0 ~= MsgInfo.result then
    _SP.Logger.LogWarn("s_CSM_MRA_MultiRewardActivity:OnReceiveCountResponse failed, activityID=%d, result=%s, error=%s", ActivityID, tostring(MsgInfo.result), tostring(_SP.NetWork:GetErrorMessage(MsgInfo.result)))
    self:_BroadcastDataForActivityID(ActivityID, MsgInfo.result)
    self.OnActivityQueryFinished:Broadcast(RequestedActivityID, false, Context)
    return
  end
  if not self._ActivityConfigByID[ActivityID] then
    _SP.Logger.LogCfgError("P_MultiRewardActivityTable", ActivityID, nil, "s_CSM_MRA_MultiRewardActivity:OnReceiveCountResponse unknown activity ID")
    self.OnActivityQueryFinished:Broadcast(RequestedActivityID, false, Context)
    return
  end
  self._RemainCountByActivityID[ActivityID] = {
    RemainCount = tonumber(MsgInfo.remain_count) or 0,
    RefreshAt = self:_GetCountRefreshTimestamp(ActivityID)
  }
  self:_BroadcastDataForActivityID(ActivityID, 0)
  self.OnActivityQueryFinished:Broadcast(ActivityID, true, Context)
end

function s_CSM_MRA_MultiRewardActivity:IsActivityQueryPending()
  return self._ActivityQueryActivityID ~= nil
end

function s_CSM_MRA_MultiRewardActivity:PrepareActivityData(ActivityID, Context)
  return self:_RequestCount(ActivityID, true, Context)
end

function s_CSM_MRA_MultiRewardActivity:OnActivityQueryDisconnected()
  local ActivityID, Context = self._ActivityQueryActivityID, self._ActivityQueryContext
  self._ActivityQueryActivityID = nil
  self._ActivityQueryContext = nil
  self._PendingCountRequestByActivityID = {}
  if ActivityID then
    self.OnActivityQueryFinished:Broadcast(ActivityID, false, Context)
  end
end

function s_CSM_MRA_MultiRewardActivity:OnReceiveCountNotify(MsgInfo)
  if not MsgInfo then
    _SP.Logger.LogError("s_CSM_MRA_MultiRewardActivity:OnReceiveCountNotify received nil message")
    return
  end
  local ActivityID = tonumber(MsgInfo.activity_id) or 0
  if ActivityID <= 0 or not self._ActivityConfigByID[ActivityID] then
    _SP.Logger.LogWarnFormat("s_CSM_MRA_MultiRewardActivity:OnReceiveCountNotify ignored unknown activityID=%d", ActivityID)
    return
  end
  self._RemainCountByActivityID[ActivityID] = {
    RemainCount = tonumber(MsgInfo.remain_count) or 0,
    RefreshAt = self:_GetCountRefreshTimestamp(ActivityID)
  }
  self:_BroadcastDataForActivityID(ActivityID, 0)
end

function s_CSM_MRA_MultiRewardActivity:OnNetEstablished()
  self:OnActivityQueryDisconnected()
  self._PendingCountRequestByActivityID = {}
  if not self._bActivityListReady then
    self._bActivityListRequestInFlight = false
    self:_RequestActivityList()
  end
  local ActivityIDList = {}
  for ActivityID in pairs(self._TrackedActivityID or {}) do
    ActivityIDList[#ActivityIDList + 1] = ActivityID
  end
  table.sort(ActivityIDList)
  local RequestCount = 0
  for _, ActivityID in ipairs(ActivityIDList) do
    self._RemainCountByActivityID[ActivityID] = nil
    self:_BroadcastDataForActivityID(ActivityID, 0)
    if self:_RequestCount(ActivityID, true) then
      RequestCount = RequestCount + 1
    end
  end
  if RequestCount > 0 then
    _SP.Logger.LogFormat("[MRA] refreshed %d tracked activity counts after network establish", RequestCount)
  end
end

function s_CSM_MRA_MultiRewardActivity:GetMultiRewardActivityData(MultiRewardActivityPlayType, TargetID)
  local Config = self:_FindUniqueLiveConfig(MultiRewardActivityPlayType, TargetID)
  if not Config then
    return nil
  end
  return self:_BuildActivityData(Config, MultiRewardActivityPlayType, TargetID)
end

function s_CSM_MRA_MultiRewardActivity:RequestMultiRewardActivityData(MultiRewardActivityPlayType, TargetID)
  MultiRewardActivityPlayType = tonumber(MultiRewardActivityPlayType)
  TargetID = tonumber(TargetID)
  if not self:_IsValidQuery(MultiRewardActivityPlayType, TargetID) then
    return
  end
  local QueryKey = self:_MakeQueryKey(MultiRewardActivityPlayType, TargetID)
  self._RequestedQueryByKey[QueryKey] = {
    PlayType = MultiRewardActivityPlayType,
    TargetID = TargetID,
    bPendingInitialUpdate = self._bActivityListReady
  }
  if not self._bActivityListReady then
    self:_RequestActivityList()
    return
  end
  local Config = self:_FindUniqueLiveConfig(MultiRewardActivityPlayType, TargetID)
  if not Config then
    return
  end
  self._TrackedActivityID[Config.ActivityID] = true
  self:_RequestCount(Config.ActivityID, false)
  self:_RecalculateNextCountRefreshTimestamp()
end

function s_CSM_MRA_MultiRewardActivity:SetActivityID(ActivityID, SelectTaskID, PreparedActivityData)
  self._CurrentActivityID = tonumber(ActivityID) or 0
  if self._CurrentActivityID <= 0 then
    return
  end
  if not self._ActivityConfigByID[self._CurrentActivityID] then
    _SP.Logger.LogCfgError("P_MultiRewardActivityTable", self._CurrentActivityID, nil, "s_CSM_MRA_MultiRewardActivity:SetActivityID activity config is missing")
    return
  end
  if not self._bActivityListReady then
    self:_RequestActivityList()
    return
  end
  if not PreparedActivityData then
    self:_RequestCount(self._CurrentActivityID, false)
  end
  self._TrackedActivityID[self._CurrentActivityID] = true
  self:_RecalculateNextCountRefreshTimestamp()
end

function s_CSM_MRA_MultiRewardActivity:RegisterMultiRewardActivityDataUpdateDelegate(LuaObject, Callback)
  return self._DataUpdateDelegate:Register(LuaObject, Callback)
end

function s_CSM_MRA_MultiRewardActivity:UnRegisterMultiRewardActivityDataUpdateDelegate(BindID)
  if self._DataUpdateDelegate then
    self._DataUpdateDelegate:UnRegister(BindID)
  end
end

function s_CSM_MRA_MultiRewardActivity:_LoadActivityConfig()
  local TableType = _SP.DataManager.DBConfig.TableType.P_MultiRewardActivityTable
  local ConfigTable = _SP.DataManager:GetTable(TableType) or {}
  for ActivityID, Row in pairs(ConfigTable) do
    local ConfigID = tonumber(Row.ID) or tonumber(ActivityID) or 0
    if ConfigID > 0 then
      self._ActivityConfigByID[ConfigID] = {
        ActivityID = ConfigID,
        PlayType = tonumber(Row.Type) or 0,
        Param = Row.Param,
        CountType = tonumber(Row.CountType) or 0,
        Count = tonumber(Row.Count) or 0,
        Factor = tonumber(Row.Factor) or 0
      }
    end
  end
end

function s_CSM_MRA_MultiRewardActivity:_ImportActivityCenterData()
  if not self._ActivitySubModule or type(self._ActivitySubModule.GetActivityCenterSystem) ~= "function" then
    return
  end
  local ActivityCenterSystem = self._ActivitySubModule:GetActivityCenterSystem()
  if not ActivityCenterSystem or "function" ~= type(ActivityCenterSystem.GetAllActivityList) then
    return
  end
  local ActivityList = ActivityCenterSystem:GetAllActivityList()
  local NewActivityInfoByID = {}
  for Key, ActivityInfo in pairs(ActivityList or {}) do
    local ActivityID = tonumber(ActivityInfo.ActivityID) or tonumber(Key) or 0
    if ActivityID > 0 then
      NewActivityInfoByID[ActivityID] = {
        StartTime = tonumber(ActivityInfo.StartTime) or 0,
        EndTime = tonumber(ActivityInfo.EndTime) or 0,
        State = tonumber(ActivityInfo.ActivityState) or 0
      }
    end
  end
  if next(NewActivityInfoByID) ~= nil then
    self._ActivityInfoByID = NewActivityInfoByID
    self._bActivityListReady = true
    self:_ProcessRequestedQueries(false)
  end
end

function s_CSM_MRA_MultiRewardActivity:_ReplaceActivityInfo(ActivityInfoList)
  if type(ActivityInfoList) ~= "table" then
    _SP.Logger.LogError("s_CSM_MRA_MultiRewardActivity:_ReplaceActivityInfo activity list is invalid")
    return
  end
  local NewActivityInfoByID = {}
  for _, ActivityInfo in ipairs(ActivityInfoList) do
    local ActivityID = tonumber(ActivityInfo.activity_id) or 0
    if ActivityID > 0 then
      NewActivityInfoByID[ActivityID] = {
        StartTime = tonumber(ActivityInfo.start_time) or 0,
        EndTime = tonumber(ActivityInfo.end_time) or 0,
        State = tonumber(ActivityInfo.state) or 0
      }
    end
  end
  self._ActivityInfoByID = NewActivityInfoByID
  self._bActivityListReady = true
  self._bActivityListRequestInFlight = false
  self._LoggedAmbiguousQuery = {}
  self:_ProcessRequestedQueries(true)
end

function s_CSM_MRA_MultiRewardActivity:_RequestActivityList()
  if self._bActivityListReady or self._bActivityListRequestInFlight or not _SP.NetWork:IsNetMode() then
    return
  end
  self._bActivityListRequestInFlight = true
  if self._ActivitySubModule and type(self._ActivitySubModule.RequestActivityList) == "function" then
    self._ActivitySubModule:RequestActivityList()
  else
    _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_ACTIVITY_LIST_REQ, {}, false)
  end
end

function s_CSM_MRA_MultiRewardActivity:_ProcessRequestedQueries(bBroadcast)
  if not self._bActivityListReady then
    return
  end
  for _, Query in pairs(self._RequestedQueryByKey) do
    local Config = self:_FindUniqueLiveConfig(Query.PlayType, Query.TargetID)
    local Data
    if Config then
      self._TrackedActivityID[Config.ActivityID] = true
      self:_RequestCount(Config.ActivityID, false)
      Data = self:_BuildActivityData(Config, Query.PlayType, Query.TargetID)
    end
    if bBroadcast then
      Query.bPendingInitialUpdate = false
      self._DataUpdateDelegate:Broadcast(Query.PlayType, Query.TargetID, Data, 0)
    end
  end
  local CurrentActivityID = self._CurrentActivityID
  if CurrentActivityID > 0 and self._ActivityConfigByID[CurrentActivityID] and self:_IsActivityLive(CurrentActivityID) then
    self._TrackedActivityID[CurrentActivityID] = true
    self:_RequestCount(CurrentActivityID, false)
  end
  self:_RecalculateNextCountRefreshTimestamp()
end

function s_CSM_MRA_MultiRewardActivity:_ProcessPendingRequestedQueryUpdates()
  local bProcessedAny = false
  for _, Query in pairs(self._RequestedQueryByKey) do
    if Query.bPendingInitialUpdate then
      Query.bPendingInitialUpdate = false
      local Config = self:_FindUniqueLiveConfig(Query.PlayType, Query.TargetID)
      local Data
      if Config then
        self._TrackedActivityID[Config.ActivityID] = true
        self:_RequestCount(Config.ActivityID, false)
        Data = self:_BuildActivityData(Config, Query.PlayType, Query.TargetID)
      end
      self._DataUpdateDelegate:Broadcast(Query.PlayType, Query.TargetID, Data, 0)
      bProcessedAny = true
    end
  end
  if bProcessedAny then
    self:_RecalculateNextCountRefreshTimestamp()
  end
end

function s_CSM_MRA_MultiRewardActivity:_IsValidQuery(PlayType, TargetID)
  local PlayTypeConfig = _SP.DataManager.DataEnumTypeConfig.MultiRewardActivityPlayType
  return (PlayType == PlayTypeConfig.Dungeon or PlayType == PlayTypeConfig.Wanted) and nil ~= TargetID and TargetID > 0
end

function s_CSM_MRA_MultiRewardActivity:_MakeQueryKey(PlayType, TargetID)
  return tostring(PlayType) .. ":" .. tostring(TargetID)
end

function s_CSM_MRA_MultiRewardActivity:_DoesParamMatch(ParamList, TargetID)
  if nil == ParamList then
    return true
  end
  if type(ParamList) == "number" then
    return 0 == ParamList or ParamList == TargetID
  end
  if type(ParamList) ~= "table" then
    return false
  end
  if 0 == #ParamList then
    return true
  end
  for _, ParamID in ipairs(ParamList) do
    local ConfigTargetID = tonumber(ParamID) or 0
    if 0 == ConfigTargetID or ConfigTargetID == TargetID then
      return true
    end
  end
  return false
end

function s_CSM_MRA_MultiRewardActivity:_FindUniqueLiveConfig(PlayType, TargetID)
  PlayType = tonumber(PlayType)
  TargetID = tonumber(TargetID)
  if not self:_IsValidQuery(PlayType, TargetID) or not self._bActivityListReady then
    return nil
  end
  local MatchedConfig
  for ActivityID, Config in pairs(self._ActivityConfigByID) do
    if Config.PlayType == PlayType and self:_DoesParamMatch(Config.Param, TargetID) and self:_IsActivityLive(ActivityID) then
      if MatchedConfig then
        local QueryKey = self:_MakeQueryKey(PlayType, TargetID)
        if not self._LoggedAmbiguousQuery[QueryKey] then
          _SP.Logger.LogCfgError("P_MultiRewardActivityTable", ActivityID, nil, "s_CSM_MRA_MultiRewardActivity: ambiguous match for playType=%d targetID=%d", PlayType, TargetID)
          self._LoggedAmbiguousQuery[QueryKey] = true
        end
        return nil
      end
      MatchedConfig = Config
    end
  end
  return MatchedConfig
end

function s_CSM_MRA_MultiRewardActivity:_IsActivityLive(ActivityID)
  if not self._bActivityListReady then
    return false
  end
  local ActivityInfo = self._ActivityInfoByID[ActivityID]
  if not ActivityInfo or not _SP.GameTimeClockSystem:IsServerTimeValid() then
    return false
  end
  local CurrentServerTime = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
  if not CurrentServerTime then
    return false
  end
  local EndedState = _SP.MsgEnum.EnmActivityState.ENM_ACTIVITY_STATE_ENDED
  if ActivityInfo.State == EndedState then
    return false
  end
  if ActivityInfo.StartTime > 0 and CurrentServerTime < ActivityInfo.StartTime then
    return false
  end
  if ActivityInfo.EndTime > 0 and CurrentServerTime >= ActivityInfo.EndTime then
    return false
  end
  return true
end

function s_CSM_MRA_MultiRewardActivity:_BuildActivityData(Config, PlayType, TargetID)
  local CountCache = self._RemainCountByActivityID[Config.ActivityID]
  local bCountReady = nil ~= CountCache
  if bCountReady and nil ~= CountCache.RefreshAt then
    if not _SP.GameTimeClockSystem:IsServerTimeValid() then
      bCountReady = CountCache.RefreshAt > 0
    else
      local CurrentServerTime = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
      bCountReady = nil ~= CurrentServerTime and CurrentServerTime < CountCache.RefreshAt
    end
  end
  return {
    ActivityID = Config.ActivityID,
    MultiRewardActivityPlayType = PlayType,
    DungeonID = TargetID,
    CountType = Config.CountType,
    Count = Config.Count,
    Factor = Config.Factor,
    RemainCount = CountCache and CountCache.RemainCount or nil,
    bCountReady = bCountReady
  }
end

function s_CSM_MRA_MultiRewardActivity:_RequestCount(ActivityID, bForce, PrepareContext)
  local Config = self._ActivityConfigByID[ActivityID]
  if not Config or not self:_IsActivityLive(ActivityID) then
    return false
  end
  local CountCache = self._RemainCountByActivityID[ActivityID]
  if not bForce and CountCache then
    local bFresh = CountCache.RefreshAt == nil
    if not bFresh and not _SP.GameTimeClockSystem:IsServerTimeValid() then
      bFresh = CountCache.RefreshAt > 0
    elseif not bFresh then
      local CurrentServerTime = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
      bFresh = nil ~= CurrentServerTime and CurrentServerTime < CountCache.RefreshAt
    end
    if bFresh then
      return true
    end
  end
  if self:IsActivityQueryPending() then
    if not PrepareContext then
      self._DeferredCountRequests[ActivityID] = self._DeferredCountRequests[ActivityID] or bForce or false
    end
    return false
  end
  if not _SP.NetWork:IsNetMode() then
    _SP.Logger.LogWarnFormat("s_CSM_MRA_MultiRewardActivity:_RequestCount skipped without network, activityID=%d", ActivityID)
    return false
  end
  self._PendingCountRequestByActivityID[ActivityID] = true
  self._ActivityQueryActivityID = ActivityID
  self._ActivityQueryContext = PrepareContext
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_MULTI_REWARD_ACTIVITY_DATA_REQ, {activity_id = ActivityID}, false)
  return true
end

function s_CSM_MRA_MultiRewardActivity:_GetCountRefreshTimestamp(ActivityID)
  local Config = self._ActivityConfigByID[ActivityID]
  if not Config then
    return nil
  end
  local CountType = _SP.DataManager.DataEnumTypeConfig.MultiRewardActivityCountType
  if not _SP.GameTimeClockSystem:IsServerTimeValid() then
    if Config.CountType == CountType.Day or Config.CountType == CountType.Week then
      return 0
    end
    return nil
  end
  if Config.CountType == CountType.Day then
    return _SP.GameTimeClockSystem:GetDayRefreshTimestamp()
  elseif Config.CountType == CountType.Week then
    return _SP.GameTimeClockSystem:GetWeekRefreshTimestamp()
  end
  return nil
end

function s_CSM_MRA_MultiRewardActivity:_RecalculateNextCountRefreshTimestamp()
  if not _SP.GameTimeClockSystem:IsServerTimeValid() then
    self._NextCountRefreshTimestamp = nil
    return
  end
  local CountType = _SP.DataManager.DataEnumTypeConfig.MultiRewardActivityCountType
  local bNeedsDayRefresh = false
  local bNeedsWeekRefresh = false
  for ActivityID in pairs(self._TrackedActivityID) do
    local Config = self._ActivityConfigByID[ActivityID]
    if Config and self:_IsActivityLive(ActivityID) then
      if Config.CountType == CountType.Day then
        bNeedsDayRefresh = true
      elseif Config.CountType == CountType.Week then
        bNeedsWeekRefresh = true
      end
    end
  end
  local NextRefreshTimestamp
  if bNeedsDayRefresh then
    NextRefreshTimestamp = _SP.GameTimeClockSystem:GetDayRefreshTimestamp()
  end
  if bNeedsWeekRefresh then
    local WeekRefreshTimestamp = _SP.GameTimeClockSystem:GetWeekRefreshTimestamp()
    if not NextRefreshTimestamp or NextRefreshTimestamp > WeekRefreshTimestamp then
      NextRefreshTimestamp = WeekRefreshTimestamp
    end
  end
  self._NextCountRefreshTimestamp = NextRefreshTimestamp or 0
end

function s_CSM_MRA_MultiRewardActivity:_RefreshTrackedCountsAtBoundary()
  local CountType = _SP.DataManager.DataEnumTypeConfig.MultiRewardActivityCountType
  for ActivityID in pairs(self._TrackedActivityID) do
    local Config = self._ActivityConfigByID[ActivityID]
    if Config and (Config.CountType == CountType.Day or Config.CountType == CountType.Week) and self:_IsActivityLive(ActivityID) then
      self:_RequestCount(ActivityID, true)
    end
  end
end

function s_CSM_MRA_MultiRewardActivity:_BroadcastDataForActivityID(ActivityID, ErrorCode)
  if ActivityID <= 0 then
    return
  end
  for _, Query in pairs(self._RequestedQueryByKey) do
    local Config = self:_FindUniqueLiveConfig(Query.PlayType, Query.TargetID)
    if Config and Config.ActivityID == ActivityID then
      Query.bPendingInitialUpdate = false
      self._DataUpdateDelegate:Broadcast(Query.PlayType, Query.TargetID, self:_BuildActivityData(Config, Query.PlayType, Query.TargetID), ErrorCode or 0)
    end
  end
end

function s_CSM_MRA_MultiRewardActivity:GM_ForceRefreshActivityCount(ActivityID)
  ActivityID = tonumber(ActivityID) or 0
  if ActivityID <= 0 or not self._ActivityConfigByID[ActivityID] then
    _SP.Logger.LogWarnFormat("[MRA][GM] invalid ActivityID=%s", tostring(ActivityID))
    return false
  end
  if not self._bActivityListReady then
    self:_RequestActivityList()
    _SP.Logger.LogWarnFormat("[MRA][GM] activity-list metadata is not ready for ActivityID=%d; retry after it arrives", ActivityID)
    return false
  end
  if not self:_IsActivityLive(ActivityID) then
    _SP.Logger.LogWarnFormat("[MRA][GM] activity is not live, ActivityID=%d", ActivityID)
    return false
  end
  self._TrackedActivityID[ActivityID] = true
  local bRequested = self:_RequestCount(ActivityID, true)
  self:_RecalculateNextCountRefreshTimestamp()
  return bRequested
end

function s_CSM_MRA_MultiRewardActivity:GM_PrintStatus()
  local bServerTimeValid = _SP.GameTimeClockSystem:IsServerTimeValid()
  local CurrentServerTime = bServerTimeValid and _SP.GameTimeClockSystem:GetGameServerTimeInSeconds() or nil
  _SP.Logger.LogFormat("[MRA][GM] activityListReady=%s requestInFlight=%s serverTimeValid=%s serverTime=%s", tostring(self._bActivityListReady), tostring(self._bActivityListRequestInFlight), tostring(bServerTimeValid), tostring(CurrentServerTime))
  local ActivityIDList = {}
  for ActivityID in pairs(self._ActivityConfigByID or {}) do
    ActivityIDList[#ActivityIDList + 1] = ActivityID
  end
  table.sort(ActivityIDList)
  if 0 == #ActivityIDList then
    _SP.Logger.LogWarn("[MRA][GM] no P_MultiRewardActivityTable rows were loaded")
    return false
  end
  for _, ActivityID in ipairs(ActivityIDList) do
    local Config = self._ActivityConfigByID[ActivityID]
    local ActivityInfo = self._ActivityInfoByID[ActivityID]
    local CountCache = self._RemainCountByActivityID[ActivityID]
    local ParamText = "*"
    if "table" == type(Config.Param) and #Config.Param > 0 then
      local ParamIDList = {}
      for _, ParamID in ipairs(Config.Param) do
        ParamIDList[#ParamIDList + 1] = tostring(ParamID)
      end
      ParamText = table.concat(ParamIDList, ",")
    elseif type(Config.Param) == "number" and 0 ~= Config.Param then
      ParamText = tostring(Config.Param)
    end
    local Snapshot = self:_BuildActivityData(Config, Config.PlayType, 0)
    _SP.Logger.LogFormat("[MRA][GM] ActivityID=%d PlayType=%d Param={%s} CountType=%d Count=%d Factor=%d Live=%s StartTime=%s EndTime=%s State=%s RemainCount=%s CountReady=%s RefreshAt=%s", ActivityID, Config.PlayType, ParamText, Config.CountType, Config.Count, Config.Factor, tostring(self:_IsActivityLive(ActivityID)), tostring(ActivityInfo and ActivityInfo.StartTime), tostring(ActivityInfo and ActivityInfo.EndTime), tostring(ActivityInfo and ActivityInfo.State), tostring(Snapshot.RemainCount), tostring(Snapshot.bCountReady), tostring(CountCache and CountCache.RefreshAt))
  end
  return true
end

return s_CSM_MRA_MultiRewardActivity
