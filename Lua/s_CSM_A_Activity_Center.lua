local s_CSM_A_Activity_Center = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local RED_DOT_TAB_CONFIG_TYPES

local function GetRedDotTabConfigTypes()
  if nil == RED_DOT_TAB_CONFIG_TYPES then
    local ConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType
    RED_DOT_TAB_CONFIG_TYPES = {
      ConfigType.ActivityCenter_Tab_Normal,
      ConfigType.ActivityCenter_Tab_New,
      ConfigType.ActivityCenter_Tab_Normal_Client
    }
  end
  return RED_DOT_TAB_CONFIG_TYPES
end

local ABYSS_GLIMPSE_UMG_NAME = "UMG_ActivityAbyssGlimpse_Main"

function s_CSM_A_Activity_Center:OnConstruct()
  _SP.Logger.Log("s_CSM_A_Activity_Center:OnConstruct")
  self.ActivityList = {}
  self._ExpiredActivityWindows = {}
  self.__DebugFlag = 0
  self.__LastRequestUnlockActivityID = 0
  self._ActivityJumpTransmitID = nil
  self._ActivityJumpTransmitFinishBindID = nil
  self.CheckActivityExpiredInterval = 1.0
  self.TimerCheckActivityExpired = _SP.DeclarationUtil.LuaTimerEvent()
  self.TimerCheckActivityExpired:Bind(self, self.OnCheckActivityExpired)
  self.OnActivityListUpdateDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnActivityDataUpdateDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnActivityExpiredDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnActivityUnlockResultDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.NetHandlerActivityList = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_ACTIVITY_LIST_RES.cmd, self, self.OnReceiveActivityList)
  self.NetHandlerActivityListNotify = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_ACTIVITY_LIST_NTF.cmd, self, self.OnReceiveActivityListNotify)
  self.NetHandlerActivityUnlock = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_ACTIVITY_UNLOCK_RES.cmd, self, self.OnReceiveActivityUnlock)
  self.CoreTickHandle = nil
end

function s_CSM_A_Activity_Center:OnInitializeNetworkData(WaitingList)
  _SP.Logger.Log("s_CSM_A_Activity_Center:OnInitializeNetworkData")
end

function s_CSM_A_Activity_Center:OnInitialize()
  _SP.Logger.Log("s_CSM_A_Activity_Center:OnInitialize")
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  self._WPBattleRewardSourceDynamicId = 1001
  if self.RedDotUIModule then
    self._WPBattleRewardRedDotChangeRegisterId = self.RedDotUIModule:RegisterRedDotNodeUpdateChange(self, self._RefreshForwardedActivityRedDots)
  end
  local TransmitModule = self:GetOtherSubModule("TransmitSystem")
  if TransmitModule then
    self._ActivityJumpTransmitFinishBindID = TransmitModule:RegisterOnTransmitFinishWithData(self, self._OnActivityJumpTransmitFinish)
  end
  self:RequestActivityList()
end

function s_CSM_A_Activity_Center:OnUnInitialize()
  _SP.Logger.Log("s_CSM_A_Activity_Center:OnUnInitialize")
  local TransmitModule = self:GetOtherSubModule("TransmitSystem")
  if TransmitModule and self._ActivityJumpTransmitFinishBindID then
    TransmitModule:UnRegisterOnTransmitFinishWithData(self._ActivityJumpTransmitFinishBindID)
  end
  self._ActivityJumpTransmitFinishBindID = nil
  self._ActivityJumpTransmitID = nil
  if nil ~= self.TimerCheckActivityExpired then
    self.TimerCheckActivityExpired:UnBind()
    self.TimerCheckActivityExpired = nil
  end
  if nil ~= self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
  if nil ~= self.NetHandlerActivityList then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandlerActivityList)
    self.NetHandlerActivityList = nil
  end
  if nil ~= self.NetHandlerActivityListNotify then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandlerActivityListNotify)
    self.NetHandlerActivityListNotify = nil
  end
  if nil ~= self.NetHandlerActivityUnlock then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandlerActivityUnlock)
    self.NetHandlerActivityUnlock = nil
  end
  if self.OnActivityListUpdateDelegate then
    self.OnActivityListUpdateDelegate:RemoveAll()
  end
  if self.OnActivityDataUpdateDelegate then
    self.OnActivityDataUpdateDelegate:RemoveAll()
  end
  if self.OnActivityExpiredDelegate then
    self.OnActivityExpiredDelegate:RemoveAll()
  end
  if self.OnActivityUnlockResultDelegate then
    self.OnActivityUnlockResultDelegate:RemoveAll()
  end
  if self._WPBattleRewardRedDotChangeRegisterId and self.RedDotUIModule then
    self.RedDotUIModule:UnRegisterRedDotNodeUpdateChange(self._WPBattleRewardRedDotChangeRegisterId)
    self._WPBattleRewardRedDotChangeRegisterId = nil
  end
  self.RedDotUIModule = nil
  self._ExpiredActivityWindows = {}
end

function s_CSM_A_Activity_Center:OnCoreTick(DeltaTime)
  if self.TimerCheckActivityExpired and self.TimerCheckActivityExpired:IsStart() then
    self.TimerCheckActivityExpired:TickEvent(DeltaTime)
  end
end

function s_CSM_A_Activity_Center:IsDebugMode()
end

function s_CSM_A_Activity_Center:RegisterActivityListUpdateDelegate(LuaObject, Callback, ...)
  return self.OnActivityListUpdateDelegate:Register(LuaObject, Callback, ...)
end

function s_CSM_A_Activity_Center:UnRegisterActivityListUpdateDelegate(BindID)
  self.OnActivityListUpdateDelegate:UnRegister(BindID)
end

function s_CSM_A_Activity_Center:RegisterActivityDataUpdateDelegate(LuaObject, Callback, ...)
  return self.OnActivityDataUpdateDelegate:Register(LuaObject, Callback, ...)
end

function s_CSM_A_Activity_Center:UnRegisterActivityDataUpdateDelegate(BindID)
  self.OnActivityDataUpdateDelegate:UnRegister(BindID)
end

function s_CSM_A_Activity_Center:RegisterActivityExpiredDelegate(LuaObject, Callback, ...)
  return self.OnActivityExpiredDelegate:Register(LuaObject, Callback, ...)
end

function s_CSM_A_Activity_Center:UnRegisterActivityExpiredDelegate(BindID)
  self.OnActivityExpiredDelegate:UnRegister(BindID)
end

function s_CSM_A_Activity_Center:RegisterActivityUnlockResultDelegate(LuaObject, Callback, ...)
  return self.OnActivityUnlockResultDelegate:Register(LuaObject, Callback, ...)
end

function s_CSM_A_Activity_Center:UnRegisterActivityUnlockResultDelegate(BindID)
  self.OnActivityUnlockResultDelegate:UnRegister(BindID)
end

function s_CSM_A_Activity_Center:RequestActivityList()
  if not _SP.NetWork:IsNetMode() then
    return
  end
  local MsgResp
  local bLocalMode = false
  _SP.Logger.LogFormat("s_CSM_A_Activity_Center:RequestActivityList C->S bLocalMode:%s", tostring(bLocalMode))
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_ACTIVITY_LIST_REQ, {}, false, bLocalMode, MsgResp)
end

function s_CSM_A_Activity_Center:OnReceiveActivityList(MsgInfo)
  _SP.Logger.Log("s_CSM_A_Activity_Center:OnReceiveActivityList S->C")
  if not MsgInfo then
    _SP.Logger.LogError("s_CSM_A_Activity_Center:OnReceiveActivityList Error!!! MsgInfo is nil")
    return
  end
  if 0 == MsgInfo.result then
    local MsgActivityList = MsgInfo.activity_list
    self:InitActivityList(MsgActivityList and MsgActivityList.activity_infos or {})
  else
    _SP.Logger.LogError("s_CSM_A_Activity_Center:OnReceiveActivityList Error!!! Msg.Result:%d, ErrorInfo:%q", MsgInfo.result, _SP.NetWork:GetErrorMessage(MsgInfo.result))
    local PopupModule = self:GetOtherSubModule("Popup")
    if PopupModule then
      PopupModule:ShowErrorCodeToast(MsgInfo.result)
    end
  end
  self.OnActivityListUpdateDelegate:Broadcast()
end

function s_CSM_A_Activity_Center:OnReceiveActivityListNotify(MsgInfo)
  _SP.Logger.Log("s_CSM_A_Activity_Center:OnReceiveActivityListNotify S->C ")
  local MsgActivityList = MsgInfo.activity_list
  self:UpdateAllActivityDataByServer(MsgActivityList and MsgActivityList.activity_infos or {})
  self:RebuildRedDotTree()
  self:RefreshAllActivityClientRedDot()
  self.OnActivityListUpdateDelegate:Broadcast()
end

function s_CSM_A_Activity_Center:RequestUnlockActivity(ActivityID, bClientCheck)
  if not _SP.NetWork:IsNetMode() then
    return
  end
  ActivityID = tonumber(ActivityID) or 0
  bClientCheck = bClientCheck or false
  local bCanUnlock = bClientCheck and self:CanUnlockActivityClientCheck(ActivityID) or true
  if not bCanUnlock then
    _SP.Logger.Log(string.format("s_CSM_A_Activity_Center:RequestUnlockActivity C->S client check failed!!! ActivityID:%d", ActivityID))
    self.OnActivityUnlockResultDelegate:Broadcast(ActivityID, false)
    return
  end
  self.__LastRequestUnlockActivityID = ActivityID
  local MsgResp
  local bLocalMode = false
  _SP.Logger.LogFormat("s_CSM_A_Activity_Center:RequestUnlockActivity C->S ActivityID:%d, bLocalMode:%s", ActivityID, tostring(bLocalMode))
  local MsgBody = {activity_id = ActivityID}
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_ACTIVITY_UNLOCK_REQ, MsgBody, false, bLocalMode, MsgResp)
end

function s_CSM_A_Activity_Center:OnReceiveActivityUnlock(MsgInfo)
  local ActivityID = self.__LastRequestUnlockActivityID or 0
  self.__LastRequestUnlockActivityID = 0
  _SP.Logger.LogFormat("s_CSM_A_Activity_Center:OnReceiveActivityUnlock S->C ActivityID:%d result:%d", ActivityID, MsgInfo.result)
  if 0 == MsgInfo.result then
    ActivityID = MsgInfo.activity_id or 0
    local ActivityData = self:GetActivityDataRef(ActivityID)
    if not ActivityData then
      _SP.Logger.LogError("s_CSM_A_Activity_Center:OnReceiveActivityUnlock Error!!! ActivityID:%d not exist!", ActivityID)
      self.OnActivityUnlockResultDelegate:Broadcast(ActivityID, false)
      return
    end
    _SP.Logger.LogFormat("s_CSM_A_Activity_Center:OnReceiveActivityUnlock S->C succeed ActivityID:%d", ActivityID)
    ActivityData:SetActivityState(_SP.MsgEnum.EnmActivityState.ENM_ACTIVITY_STATE_RUNNING)
    self.OnActivityUnlockResultDelegate:Broadcast(ActivityID, true)
  else
    _SP.Logger.LogError("s_CSM_A_Activity_Center:OnReceiveActivityUnlock S->C Error!!! Msg.Result:%d Info:%q", MsgInfo.result, _SP.NetWork:GetErrorMessage(MsgInfo.result))
    self.OnActivityUnlockResultDelegate:Broadcast(ActivityID, false)
    local PopupModule = self:GetOtherSubModule("Popup")
    if PopupModule then
      PopupModule:ShowErrorCodeToast(MsgInfo.result)
    end
  end
end

function s_CSM_A_Activity_Center:InitActivityList(MsgActivityList)
  local bHasLimitTimeActivity = self:UpdateAllActivityDataByServer(MsgActivityList)
  self:RebuildRedDotTree()
  self:RefreshAllActivityClientRedDot()
  if bHasLimitTimeActivity then
    if self.CoreTickHandle == nil then
      self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
    end
    if self.TimerCheckActivityExpired and not self.TimerCheckActivityExpired:IsStart() then
      self.TimerCheckActivityExpired:Start(true, self.CheckActivityExpiredInterval)
    end
  end
end

function s_CSM_A_Activity_Center:BuildActivityData(InActivityID)
  return _SP.MakeClass(self.ParentSubModule.SubModuleConfig.ActivityDataClassPath).New(InActivityID)
end

function s_CSM_A_Activity_Center:UpdateAllActivityDataByServer(MsgActivityInfoList)
  if not MsgActivityInfoList then
    _SP.Logger.LogError("s_CSM_A_Activity_Center:UpdateAllActivityDataByServer Error!!! MsgActivityInfoList is nil!")
    return
  end
  local bHasVLimitTimeActivity = false
  local ValidActivityIDs = {}
  local ExpiredActivities = {}
  local CurrentServerTime
  if _SP.GameTimeClockSystem:IsServerTimeValid() then
    CurrentServerTime = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
  end
  for _, MsgActivityInfo in ipairs(MsgActivityInfoList) do
    local ActivityID = MsgActivityInfo.activity_id or 0
    local ActivityData = self:GetActivityDataRef(ActivityID)
    local bWasValid = nil ~= ActivityData and ActivityData:IsValid()
    local bWasExpired = bWasValid and ActivityData:IsExpired()
    local OldStartTime = bWasValid and ActivityData.StartTime or nil
    local OldEndTime = bWasValid and ActivityData.EndTime or nil
    if not ActivityData then
      ActivityData = self:BuildActivityData(ActivityID)
      if ActivityData and ActivityData:IsValid() then
        ValidActivityIDs[ActivityID] = true
        ActivityData:UpdateActivityDataByServer(MsgActivityInfo)
        self.ActivityList[ActivityID] = ActivityData
        if ActivityData:IsLimitTime() and not ActivityData:IsFinished() then
          bHasVLimitTimeActivity = true
        end
      end
    else
      ActivityData:UpdateActivityDataByServer(MsgActivityInfo)
      ValidActivityIDs[ActivityID] = true
      if ActivityData:IsLimitTime() and not ActivityData:IsFinished() then
        bHasVLimitTimeActivity = true
      end
    end
    if ValidActivityIDs[ActivityID] then
      local bSameWindow = bWasValid and OldStartTime == ActivityData.StartTime and OldEndTime == ActivityData.EndTime
      local bTimeExpired = nil ~= CurrentServerTime and ActivityData.EndTime > 0 and CurrentServerTime >= ActivityData.EndTime
      if ActivityData:IsExpired() or bWasValid and bTimeExpired then
        self:_CollectActivityExpired(ActivityData, ExpiredActivities, bWasValid and (not bWasExpired or not bSameWindow))
      end
    end
  end
  for ID, ActivityData in pairs(self.ActivityList) do
    if not ValidActivityIDs[ID] then
      self.ActivityList[ID] = nil
      if ActivityData:IsValid() and nil ~= CurrentServerTime and ActivityData.EndTime > 0 and CurrentServerTime >= ActivityData.EndTime then
        self:_CollectActivityExpired(ActivityData, ExpiredActivities, not ActivityData:IsExpired())
      end
    end
  end
  self:_BroadcastActivityExpired(ExpiredActivities, true)
  return bHasVLimitTimeActivity
end

function s_CSM_A_Activity_Center:UpdateActivityDataByServer(ActivityID, MsgActivityInfo)
  local ActivityData = self:GetActivityData(ActivityID)
  if not ActivityData then
    _SP.Logger.LogWarn("s_CSM_A_Activity_Center:UpdateActivityDataByServer ActivityID:%d not exist!", ActivityID)
  else
    ActivityData:UpdateActivityDataByServer(MsgActivityInfo)
  end
end

function s_CSM_A_Activity_Center.SortActivityListInternal(A, B)
  if not A or not B then
    return false
  end
  local IsAValid = A:IsValid()
  local IsBValid = B:IsValid()
  local IsALimit = A:IsLimitTime()
  local IsBLimit = B:IsLimitTime()
  local IsAFinished = A:IsFinished()
  local IsBFinished = B:IsFinished()
  if IsAValid ~= IsBValid then
    return IsAValid
  elseif IsALimit ~= IsBLimit then
    return IsALimit
  elseif IsAFinished ~= IsBFinished then
    return not IsAFinished
  elseif A.SortID ~= B.SortID then
    return A.SortID > B.SortID
  elseif A.StartTime ~= B.StartTime then
    return A.StartTime > B.StartTime
  else
    return A.ActivityID > B.ActivityID
  end
end

function s_CSM_A_Activity_Center:GetAllActivityList()
  return _SP.SPUtil.clone(self.ActivityList)
end

function s_CSM_A_Activity_Center:GetActivityData(ActivityID)
  ActivityID = tonumber(ActivityID) or 0
  return _SP.SPUtil.clone(self.ActivityList[ActivityID])
end

function s_CSM_A_Activity_Center:GetActivityDataRef(ActivityID)
  ActivityID = tonumber(ActivityID) or 0
  return self.ActivityList[ActivityID]
end

function s_CSM_A_Activity_Center:GetLimitTimeActivityList()
  return self:GetSpecActivityList(true)
end

function s_CSM_A_Activity_Center:GetUnlimitTimeActivityList()
  return self:GetSpecActivityList(false)
end

function s_CSM_A_Activity_Center:GetSpecActivityList(bLimitTime)
  local TargetActivityDatas = {}
  for ID, ActivityData in pairs(self.ActivityList) do
    if ActivityData and ActivityData:IsValid() and bLimitTime == ActivityData:IsLimitTime() then
      TargetActivityDatas[#TargetActivityDatas + 1] = ActivityData
    end
  end
  table.sort(TargetActivityDatas, self.SortActivityListInternal)
  return _SP.SPUtil.clone(TargetActivityDatas)
end

function s_CSM_A_Activity_Center:IsActivityUnlocked(ActivityID)
  ActivityID = tonumber(ActivityID) or 0
  local ActivityData = self:GetActivityDataRef(ActivityID)
  if not ActivityData then
    _SP.Logger.LogWarn("s_CSM_A_Activity_Center:IsActivityUnlocked ActivityID:%d not exist!", ActivityID)
    return false
  end
  return ActivityData:IsUnlocked()
end

function s_CSM_A_Activity_Center:CanUnlockActivity(ActivityID)
  ActivityID = tonumber(ActivityID) or 0
  local ActivityData = self:GetActivityDataRef(ActivityID)
  if not ActivityData then
    _SP.Logger.LogWarn("s_CSM_A_Activity_Center:IsActivityUnlocked ActivityID:%d not exist!", ActivityID)
    return false
  end
  return ActivityData:CanUnlock()
end

function s_CSM_A_Activity_Center:IsActivityFinished(ActivityID)
  ActivityID = tonumber(ActivityID) or 0
  local ActivityData = self:GetActivityDataRef(ActivityID)
  if not ActivityData then
    _SP.Logger.LogWarn("s_CSM_A_Activity_Center:IsActivityFinished ActivityID:%d not exist!", ActivityID)
    return false
  end
  return ActivityData:IsFinished()
end

function s_CSM_A_Activity_Center:CanUnlockActivityClientCheck(ActivityID)
  ActivityID = tonumber(ActivityID) or 0
  local ActivityData = self:GetActivityDataRef(ActivityID)
  if not ActivityData then
    _SP.Logger.LogWarn("s_CSM_A_Activity_Center:CanUnlockActivityClientCheck ActivityID:%d not exist!", ActivityID)
    return false
  end
  return self:IsActivityPreUnlockTaskFinished(ActivityID)
end

function s_CSM_A_Activity_Center:CanPreUnlockActivity(ActivityID)
  ActivityID = tonumber(ActivityID) or 0
  local ActivityData = self:GetActivityDataRef(ActivityID)
  if not ActivityData then
    _SP.Logger.LogWarn("s_CSM_A_Activity_Center:IsActivityUnlocked ActivityID:%d not exist!", ActivityID)
    return false
  end
  return ActivityData:CanPreUnlock()
end

function s_CSM_A_Activity_Center:IsActivityTasksFinished(ActivityID)
  ActivityID = tonumber(ActivityID) or 0
  local ActivityData = self:GetActivityDataRef(ActivityID)
  if not ActivityData then
    _SP.Logger.LogWarn("s_CSM_A_Activity_Center:IsActivityTasksFinished ActivityID:%d not exist!", ActivityID)
    return false
  end
  local TaskIDs = ActivityData.UnlockTasks or {}
  if 0 == #TaskIDs then
    return true
  end
  local TaskSubModule = self:GetOtherSubModule("GameTaskSystem")
  if not TaskSubModule then
    _SP.Logger.LogWarn("s_CSM_A_Activity_Center:IsActivityTasksFinished Error!!! TaskSubModule is nil!")
    return false
  end
  local bAllFinished = true
  for _, TaskID in ipairs(TaskIDs) do
    local TaskType = ActivityData:GetUnlockTaskType(TaskID)
    local bFinished = TaskSubModule:IsTaskFinished(TaskType, TaskID)
    if not bFinished then
      return false
    end
  end
  return bAllFinished
end

function s_CSM_A_Activity_Center:GetActivityTaskStateDetails(ActivityID)
  ActivityID = tonumber(ActivityID) or 0
  local ActivityData = self:GetActivityDataRef(ActivityID)
  if not ActivityData then
    _SP.Logger.LogWarn("s_CSM_A_Activity_Center:GetActivityTaskStateDetails ActivityID:%d not exist!", ActivityID)
    return {}
  end
  local TaskSubModule = self:GetOtherSubModule("GameTaskSystem")
  if not TaskSubModule then
    _SP.Logger.LogWarn("s_CSM_A_Activity_Center:GetActivityTaskStateDetails Error!!! TaskSubModule is nil!")
    return {}
  end
  local TaskIDs = ActivityData.UnlockTasks or {}
  if 0 == #TaskIDs then
    return {}
  end
  local TaskStateDetails = {}
  for TaskIndex, TaskID in ipairs(TaskIDs) do
    local TaskType = ActivityData:GetUnlockTaskType(TaskID)
    local bFinished = TaskSubModule:IsTaskFinished(TaskType, TaskID)
    TaskStateDetails[#TaskStateDetails + 1] = {
      Index = TaskIndex,
      TaskID = TaskID,
      bFinished = bFinished
    }
  end
  return TaskStateDetails
end

function s_CSM_A_Activity_Center:GetActivityUnlockTaskInfo(ActivityID)
  ActivityID = tonumber(ActivityID) or 0
  local ActivityData = self:GetActivityDataRef(ActivityID)
  if not ActivityData then
    _SP.Logger.LogWarn("s_CSM_A_Activity_Center:GetActivityUnlockTaskInfo ActivityID:%d not exist!", ActivityID)
    return {}
  end
  local UnlockTaskInfo = {}
  local TaskStateDetails = self:GetActivityTaskStateDetails(ActivityID)
  for _, Detail in ipairs(TaskStateDetails) do
    UnlockTaskInfo[#UnlockTaskInfo + 1] = {
      TaskIndex = Detail.Index,
      TaskID = Detail.TaskID,
      bFinished = Detail.bFinished,
      bIsLevel = false,
      bIsFeature = false
    }
  end
  if ActivityData.UnlockLevel > 0 then
    local TeamLevel, _ = _SP.NetWork:GetPlayerTeamLevel()
    UnlockTaskInfo[#UnlockTaskInfo + 1] = {
      TaskIndex = #UnlockTaskInfo + 1,
      TaskID = ActivityData.UnlockLevel,
      bFinished = TeamLevel >= ActivityData.UnlockLevel,
      bIsLevel = true,
      bIsFeature = false
    }
  end
  local FeatureLock = tonumber(ActivityData.FeatureLock) or 0
  if FeatureLock > 0 then
    local bFeatureFinished = false
    local FeatureRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_UnlockFeatureTable, FeatureLock)
    if nil == FeatureRow then
      _SP.Logger.LogCfgError("P_UnlockFeatureTable", FeatureLock, nil, "s_CSM_A_Activity_Center:GetActivityUnlockTaskInfo FeatureID:%d not exist", FeatureLock)
    else
      local GlobalEvent = self:GetOtherSubModule("GlobalEvent")
      if GlobalEvent and type(GlobalEvent.IsFeatureUnlocked) == "function" then
        bFeatureFinished = GlobalEvent:IsFeatureUnlocked(FeatureLock) and true or false
      else
        _SP.Logger.LogWarn("s_CSM_A_Activity_Center:GetActivityUnlockTaskInfo GlobalEvent not registered, FeatureID:%d", FeatureLock)
      end
    end
    UnlockTaskInfo[#UnlockTaskInfo + 1] = {
      TaskIndex = #UnlockTaskInfo + 1,
      TaskID = FeatureLock,
      bFinished = bFeatureFinished,
      bIsLevel = false,
      bIsFeature = true
    }
  end
  table.sort(UnlockTaskInfo, function(left, right)
    if left.bFinished == right.bFinished then
      return left.TaskIndex < right.TaskIndex
    end
    return not left.bFinished and right.bFinished
  end)
  return UnlockTaskInfo
end

function s_CSM_A_Activity_Center:IsActivityPreUnlockTaskFinished(ActivityID)
  ActivityID = tonumber(ActivityID) or 0
  local ActivityData = self:GetActivityDataRef(ActivityID)
  if not ActivityData then
    _SP.Logger.LogWarn("s_CSM_A_Activity_Center:IsActivityPreUnlockTaskFinished Error!!! ActivityID:%d not exist!", ActivityID)
    return false
  end
  if not ActivityData:CanPreUnlock() then
    return false
  end
  local PreUnlockTask = ActivityData.PreUnlockTaskID
  if PreUnlockTask <= 0 then
    return true
  end
  local TaskSubModule = self:GetOtherSubModule("GameTaskSystem")
  if not TaskSubModule then
    _SP.Logger.LogWarn("s_CSM_A_Activity_Center:IsActivityPreUnlockTaskFinished TaskSubModule is nil!")
    return false
  end
  return TaskSubModule:IsTaskFinished(ActivityData.PreUnlockTaskType, PreUnlockTask)
end

function s_CSM_A_Activity_Center:IsActivityRecommendTaskFinished(ActivityID)
  ActivityID = tonumber(ActivityID) or 0
  local ActivityData = self:GetActivityDataRef(ActivityID)
  if not ActivityData then
    _SP.Logger.LogWarn("s_CSM_A_Activity_Center:IsActivityRecommendTaskFinished ActivityID:%d not exist!", ActivityID)
    return false
  end
  local RecommendTaskID = ActivityData.RecommendTaskID
  if RecommendTaskID <= 0 then
    return false
  end
  local TaskSubModule = self:GetOtherSubModule("GameTaskSystem")
  if not TaskSubModule then
    _SP.Logger.LogWarn("s_CSM_A_Activity_Center:IsActivityRecommendTaskFinished TaskSubModule is nil!")
    return false
  end
  return TaskSubModule:IsTaskFinished(ActivityData.RecommendTaskType, RecommendTaskID)
end

function s_CSM_A_Activity_Center:ExecuteActivityJump(ActivityID, SwitchReason)
  local ActivityData = self:GetActivityDataRef(ActivityID)
  if not ActivityData or not ActivityData:IsValid() then
    _SP.Logger.LogWarn("s_CSM_A_Activity_Center:ExecuteActivityJump invalid ActivityID:%s", tostring(ActivityID))
    return
  end
  local JumpSysType = ActivityData.JumpSysType or 0
  local JumpSystemID = ActivityData.JumpSystemID or 0
  if 0 == JumpSysType then
    _SP.SystemFunctionController:ExecuteSystemJump(JumpSystemID, SwitchReason)
  elseif 1 == JumpSysType then
    if self._ActivityJumpTransmitID ~= nil then
      _SP.Logger.LogWarn("s_CSM_A_Activity_Center:ExecuteActivityJump already in transmit, ActivityID:%d", ActivityID)
      return
    end
    local TransmitModule = self:GetOtherSubModule("TransmitSystem")
    if nil == TransmitModule then
      _SP.Logger.LogError("s_CSM_A_Activity_Center:ExecuteActivityJump TransmitSystem not registered, ActivityID:%d", ActivityID)
      return
    end
    if nil == self._ActivityJumpTransmitFinishBindID then
      _SP.Logger.LogError("s_CSM_A_Activity_Center:ExecuteActivityJump transmit finish delegate not registered, ActivityID:%d", ActivityID)
      return
    end
    local GameplaySystemDispatcher = self:GetOtherSubModule("GameplaySystemDispatcher")
    if GameplaySystemDispatcher and GameplaySystemDispatcher:CheckIsExclusivityStartedAndQueue("ActivityJump") then
      return
    end
    self._ActivityJumpTransmitID = JumpSystemID
    if TransmitModule:GetSubModuleSystem("TransmitSystem"):TransmitByID(JumpSystemID) == false then
      self._ActivityJumpTransmitID = nil
    end
  else
    _SP.Logger.LogWarn("s_CSM_A_Activity_Center:ExecuteActivityJump unknown JumpSysType:%d for ActivityID:%d", JumpSysType, ActivityID)
  end
end

function s_CSM_A_Activity_Center:_OnActivityJumpTransmitFinish(Data)
  if self._ActivityJumpTransmitID ~= nil and nil ~= Data and Data.transmitID == self._ActivityJumpTransmitID then
    self._ActivityJumpTransmitID = nil
  end
end

function s_CSM_A_Activity_Center:CanExecuteActivityJump(ActivityID)
  local ActivityData = self:GetActivityDataRef(ActivityID)
  if not ActivityData or not ActivityData:IsValid() then
    return false
  end
  local JumpSysType = ActivityData.JumpSysType or 0
  local JumpSystemID = ActivityData.JumpSystemID or 0
  if 0 == JumpSysType then
    return _SP.SystemFunctionController:CanExecuteSystemJump(JumpSystemID)
  elseif 1 == JumpSysType then
    return JumpSystemID > 0
  end
  return false
end

function s_CSM_A_Activity_Center:_CollectActivityExpired(ActivityData, ExpiredActivities, bNotify)
  local ActivityID = ActivityData.ActivityID
  local ExpiredWindow = self._ExpiredActivityWindows[ActivityID]
  ActivityData:SetActivityState(_SP.MsgEnum.EnmActivityState.ENM_ACTIVITY_STATE_ENDED)
  if ExpiredWindow and ExpiredWindow.StartTime == ActivityData.StartTime and ExpiredWindow.EndTime == ActivityData.EndTime then
    return
  end
  self._ExpiredActivityWindows[ActivityID] = {
    StartTime = ActivityData.StartTime,
    EndTime = ActivityData.EndTime
  }
  if bNotify then
    ExpiredActivities[#ExpiredActivities + 1] = ActivityID
  end
end

function s_CSM_A_Activity_Center:_BroadcastActivityExpired(ExpiredActivities, bFromServerUpdate)
  for _, ActivityID in ipairs(ExpiredActivities) do
    _SP.Logger.LogFormat("s_CSM_A_Activity_Center:ActivityExpired ActivityID:%d FromServer:%s", ActivityID, tostring(bFromServerUpdate))
    self.OnActivityExpiredDelegate:Broadcast(ActivityID, bFromServerUpdate)
  end
end

function s_CSM_A_Activity_Center:OnCheckActivityExpired()
  local bServerTimeValid = _SP.GameTimeClockSystem:IsServerTimeValid()
  if not bServerTimeValid then
    return
  end
  local CurrentServerTime = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
  local ExpiredActivities = {}
  for ActivityID, ActivityData in pairs(self.ActivityList) do
    if ActivityData and ActivityData:IsLimitTime() and ActivityData.EndTime > 0 and CurrentServerTime >= ActivityData.EndTime and not ActivityData:IsExpired() then
      self:_CollectActivityExpired(ActivityData, ExpiredActivities, true)
    end
  end
  self:_BroadcastActivityExpired(ExpiredActivities, false)
end

function s_CSM_A_Activity_Center:RebuildRedDotTree()
  if not self.RedDotUIModule then
    return
  end
  for ActivityID, ActivityData in pairs(self.ActivityList) do
    if ActivityData and ActivityData:IsValid() then
      self:BuildActivityRedDotSubTree(ActivityID, ActivityData)
    end
  end
  self:_SyncWPBattleRewardRedDotForAllActivities()
end

function s_CSM_A_Activity_Center:BuildActivityRedDotSubTree(ActivityID, ActivityData)
  if not self.RedDotUIModule then
    return
  end
  if ActivityData.UMGName == "UMG_ActivityWantedPoster_Main" then
    local RedDotClientConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType
    self.RedDotUIModule:AddMultiLayerDynamicRedDotNode({
      {
        RedDotConfigType = RedDotClientConfigType.ActivityCenter_Tab_Normal_Client,
        DynamicId = ActivityID
      },
      {
        RedDotConfigType = RedDotClientConfigType.ActivityWantedPoster_Shadow_WeeklyCredit,
        DynamicId = ActivityID
      }
    })
    self.RedDotUIModule:AddMultiLayerDynamicRedDotNode({
      {
        RedDotConfigType = RedDotClientConfigType.ActivityCenter_Tab_Normal_Client,
        DynamicId = ActivityID
      },
      {
        RedDotConfigType = RedDotClientConfigType.ActivityWantedPoster_Shadow_WantedPoster_BattleButton,
        DynamicId = ActivityID
      }
    })
  end
  if ActivityData.UMGName == ABYSS_GLIMPSE_UMG_NAME then
    local RedDotClientConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType
    self.RedDotUIModule:AddMultiLayerDynamicRedDotNode({
      {
        RedDotConfigType = RedDotClientConfigType.ActivityCenter_Tab_Normal_Client,
        DynamicId = ActivityID
      },
      {
        RedDotConfigType = RedDotClientConfigType.ActivityAbyssGlimpse_Shadow_Rotation,
        DynamicId = ActivityID
      }
    })
  end
end

function s_CSM_A_Activity_Center:ClearAllRedDotTree()
  if not self.RedDotUIModule then
    return
  end
  for _, ConfigType in ipairs(GetRedDotTabConfigTypes()) do
    self.RedDotUIModule:RemoveAllDynamicRedDotIDData(ConfigType)
  end
end

function s_CSM_A_Activity_Center:_RefreshForwardedActivityRedDots()
  if not self.RedDotUIModule then
    return
  end
  local RedDotConfig = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType
  if self._WPBattleRewardSourceDynamicId then
    local bActive = self.RedDotUIModule:IsRedDotActive(RedDotConfig.WantedPoster_BattleReward, self._WPBattleRewardSourceDynamicId)
    for ActivityID, ActivityData in pairs(self.ActivityList) do
      if ActivityData and ActivityData:IsValid() and ActivityData.UMGName == "UMG_ActivityWantedPoster_Main" then
        self.RedDotUIModule:SetRedDotActive(RedDotConfig.ActivityWantedPoster_Shadow_WantedPoster_BattleButton, ActivityID, bActive, "ActivityCenter WPBattleButton forward")
      end
    end
  end
  self:_RefreshAbyssGlimpseRotationRedDots()
end

function s_CSM_A_Activity_Center:_RefreshAbyssGlimpseRotationRedDots()
  if not self.RedDotUIModule then
    return
  end
  local RotationAbyssID = self:_GetActiveRotationAbyssID()
  if not RotationAbyssID then
    return
  end
  local RedDotConfig = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType
  local bActive = self.RedDotUIModule:IsRedDotActive(RedDotConfig.Abyss_RotationOpen_New, RotationAbyssID)
  for ActivityID, ActivityData in pairs(self.ActivityList) do
    if ActivityData and ActivityData:IsValid() and ActivityData.UMGName == ABYSS_GLIMPSE_UMG_NAME then
      self.RedDotUIModule:SetRedDotActive(RedDotConfig.ActivityAbyssGlimpse_Shadow_Rotation, ActivityID, bActive, "ActivityCenter AbyssGlimpse rotation forward")
    end
  end
end

function s_CSM_A_Activity_Center:_GetActiveRotationAbyssID()
  local AbyssModule = self:GetOtherSubModule("AbyssSystem")
  if not AbyssModule then
    return nil
  end
  return AbyssModule:GetActiveRotationAbyssID()
end

function s_CSM_A_Activity_Center:_SyncWPBattleRewardRedDotForAllActivities()
  self:_RefreshForwardedActivityRedDots()
end

function s_CSM_A_Activity_Center:RefreshAllActivityClientRedDot()
  if not self.RedDotUIModule then
    return
  end
  local ConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.ActivityCenter_Tab_Normal_Client
  for ActivityID, ActivityData in pairs(self.ActivityList) do
    if ActivityData and ActivityData:IsValid() then
      local SubModuleName = _SP.SystemFunctionController:GetSystemSubModuleName(ActivityData.ClientSystemType)
      if not _SP.SPUtil.IsNullOrEmpty(SubModuleName) then
        local SubModule = self:GetOtherSubModule(SubModuleName)
        if SubModule and type(SubModule.HasRedDot) == "function" then
          self.RedDotUIModule:SetRedDotActive(ConfigType, ActivityID, SubModule:HasRedDot(), "Activity_Center_Refresh")
        end
      end
    end
  end
end

function s_CSM_A_Activity_Center:GM_RefreshAndPrintAbyssGlimpseRedDots()
  if not self.RedDotUIModule then
    _SP.Logger.LogWarn("[ActivityAbyssGlimpse][GM] RedDotUI is unavailable")
    return false
  end
  local AbyssModule = self:GetOtherSubModule("AbyssSystem")
  if not AbyssModule or not AbyssModule:GetAbyssMainSystem() then
    _SP.Logger.LogWarn("[ActivityAbyssGlimpse][GM] AbyssSystem is unavailable")
    return false
  end
  local RedDotConfig = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType
  if not (RedDotConfig.Abyss_RotationOpen_New and RedDotConfig.ActivityAbyssGlimpse_Shadow_Rotation) or not RedDotConfig.ActivityCenter_Tab_Normal_Client then
    _SP.Logger.LogWarn("[ActivityAbyssGlimpse][GM] Required red-dot config IDs are unavailable")
    return false
  end
  self:_RefreshAbyssGlimpseRotationRedDots()
  local RotationAbyssID = self:_GetActiveRotationAbyssID()
  local PrintData = {
    bDataReady = AbyssModule:IsNetDataReady(),
    RotationAbyssID = RotationAbyssID or "none",
    bForwardSkipped = nil == RotationAbyssID,
    SourceState = "unavailable: no rotation ID",
    Activities = {}
  }
  if RotationAbyssID then
    PrintData.SourceState = self.RedDotUIModule:IsRedDotActive(RedDotConfig.Abyss_RotationOpen_New, RotationAbyssID)
  end
  for ActivityID, ActivityData in pairs(self.ActivityList) do
    if ActivityData and ActivityData.UMGName == ABYSS_GLIMPSE_UMG_NAME then
      PrintData.Activities[#PrintData.Activities + 1] = {
        ActivityID = ActivityID,
        bActivityValid = ActivityData:IsValid(),
        bShadowActive = self.RedDotUIModule:IsRedDotActive(RedDotConfig.ActivityAbyssGlimpse_Shadow_Rotation, ActivityID),
        bTabActive = self.RedDotUIModule:IsRedDotActive(RedDotConfig.ActivityCenter_Tab_Normal_Client, ActivityID)
      }
    end
  end
  if 0 == #PrintData.Activities then
    _SP.Logger.LogWarn("[ActivityAbyssGlimpse][GM] No matching activity in the current activity list")
  end
  _SP.Logger.LogFormat([[
[ActivityAbyssGlimpse][GM] Rotation red-dot forwarding:
%s]], _SP.TableToString(PrintData, 5))
  return true
end

function s_CSM_A_Activity_Center:GetDebugActivityListResp()
  local TestActivityInfo1 = {
    activity_id = 1,
    activity_type = 2,
    start_time = 1764705500,
    end_time = 1767383940,
    state = 1,
    sort_id = 999,
    show_level = 1,
    open_level = 3,
    open_required_tasks = {},
    recommend_task = {},
    can_early_unlock = false,
    early_required_task = {},
    preview_rewards = {}
  }
  local TestActivityInfo2 = {
    activity_id = 2,
    activity_type = 2,
    start_time = 1764705600,
    end_time = 1767383940,
    state = 1,
    sort_id = 998,
    show_level = 1,
    open_level = 1,
    open_required_tasks = {
      {
        task_id = 11002,
        task_type = _SP.DataManager.DataEnumTypeConfig.EGameTaskType.QuestMain
      }
    },
    recommend_task = {
      task_id = 31090,
      task_type = _SP.DataManager.DataEnumTypeConfig.EGameTaskType.QuestMain
    },
    can_early_unlock = true,
    early_required_task = {
      task_id = 91001,
      task_type = _SP.DataManager.DataEnumTypeConfig.EGameTaskType.QuestMain
    },
    preview_rewards = {
      {item_id = 11201001, count = 10},
      {item_id = 770002, count = 0},
      {item_id = 21206001, count = 10}
    }
  }
  local TestActivityInfo3 = {
    activity_id = 3,
    activity_type = 2,
    start_time = 1764705700,
    end_time = 1767383940,
    state = 1,
    sort_id = 997,
    show_level = 1,
    open_level = 3,
    open_required_tasks = {
      {
        task_id = 91004,
        task_type = _SP.DataManager.DataEnumTypeConfig.EGameTaskType.QuestMain
      }
    },
    recommend_task = {
      task_id = 31090,
      task_type = _SP.DataManager.DataEnumTypeConfig.EGameTaskType.QuestMain
    },
    can_early_unlock = false,
    early_required_task = {},
    preview_rewards = {
      {item_id = 11201001, count = 10},
      {item_id = 770002, count = 0},
      {item_id = 21206001, count = 10}
    }
  }
  local RestNum = self.__DebugFlag % 3
  local TestActivityInfoList = {}
  if 0 == RestNum then
    TestActivityInfoList = {
      TestActivityInfo1,
      TestActivityInfo2,
      TestActivityInfo3
    }
  elseif 1 == RestNum then
    TestActivityInfo1.state = 4
    TestActivityInfoList = {
      TestActivityInfo1,
      TestActivityInfo2,
      TestActivityInfo3
    }
  else
    TestActivityInfo3.state = 4
    TestActivityInfoList = {TestActivityInfo3, TestActivityInfo2}
  end
  local Response = {
    id = _SP.MsgInfo.MsgType.SC_ACTIVITY_LIST_RES.cmd,
    msg = {
      result = 0,
      activity_list = {activity_infos = TestActivityInfoList}
    }
  }
  self.__DebugFlag = self.__DebugFlag + 1
  return Response
end

function s_CSM_A_Activity_Center:GetDebugUnlockActivityResp(ActivityID)
  local Response = {}
  if 0 == self.__DebugFlag % 2 then
    Response = {
      id = _SP.MsgInfo.MsgType.SC_ACTIVITY_UNLOCK_RES.cmd,
      msg = {
        result = 0,
        activity_id = ActivityID or 0
      }
    }
  else
    Response = {
      id = _SP.MsgInfo.MsgType.SC_ACTIVITY_UNLOCK_RES.cmd,
      msg = {
        result = 10001,
        activity_id = ActivityID or 0
      }
    }
  end
  self.__DebugFlag = self.__DebugFlag + 1
  return Response
end

return s_CSM_A_Activity_Center
