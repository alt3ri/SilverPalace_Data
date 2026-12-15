local OnlyFScenarioPlayerManager = require("Module.CommonSubModule.SubModule_Scenario.ModuleSystem.ScenarioPlayerManager.OnlyFScenarioPlayerManager")
local s_BW_SIA_SignInActivity = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_BW_SIA_SignInActivity:OnConstruct()
  self.HasReceivedPop = false
  self.CurrentActivityID = 0
  self._ActivityQueryActivityID = nil
  self._ActivityQueryContext = nil
  self._PendingRefreshActivityID = nil
  self.CurrentSignInActivityData = {}
  self.PopSignInActivityID = 0
  self.PopSignInActivityData = {}
  self._SignInRewardDaysByActivity = nil
  self._FirstPageTurnActiveIDs = {}
  self._FirstPageTurnUserID = nil
  self.NetHandlerSignInActivityPop = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_SIGNIN_ACTIVITY_POP.cmd, self, self.OnReceiveSignInActivityPop)
  self.NetHandlerSignInActivityData = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_SIGNIN_ACTIVITY_DATA.cmd, self, self.OnReceiveSignInActivityData)
  self.NetHandlerSignInActivityReward = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_SIGNIN_ACTIVITY_REWARD.cmd, self, self.OnReceiveClaimSignInActivityReward)
  self.OnSignInActivityPopDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnSignInActivityDataUpdateDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnClaimSignInActivityRewardDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnActivityQueryFinished = _SP.DeclarationUtil.LuaMultiCastDelegate()
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self._QueryDisconnectedHandle = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.DisConnected, self, self.OnActivityQueryDisconnected)
  self.BindIDActivityListUpdate = nil
  self.BindIDActivityExpired = nil
end

function s_BW_SIA_SignInActivity:OnInitialize()
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if PlayerDetailDataModule then
    self.ItemTableReader = self.ParentSubModule:GetOtherSubModule("ItemTableReader")
  end
  local ActivityModule = self:GetOtherSubModule("Activity")
  if ActivityModule then
    self.BindIDActivityListUpdate = ActivityModule:RegisterActivityListUpdateDelegate(self, self.OnActivityListUpdate)
    self.BindIDActivityExpired = ActivityModule:RegisterActivityExpiredDelegate(self, self.OnActivityExpired)
    self._ActivityUnlockResultBindID = ActivityModule:RegisterActivityUnlockResultDelegate(self, self._OnActivityUnlockResult)
  end
  self:InitDefaultSignInActivityData(self.CurrentSignInActivityData)
  self._UserChangedBindID = _SP.LocalCacheManager:RegisterOnUserChgDelegate(self, self._OnUserChanged)
  self:_RefreshFirstPageTurnRedDots()
end

function s_BW_SIA_SignInActivity:OnUnInitialize()
  self:OnActivityQueryDisconnected()
  _SP.NetWork:UnRegisterNetHandler(self._QueryDisconnectedHandle)
  self._QueryDisconnectedHandle = nil
  self._PendingRefreshActivityID = nil
  self.OnActivityQueryFinished:RemoveAll()
  self:_ClearFirstPageTurnRedDots()
  self._SignInRewardDaysByActivity = nil
  if self._UserChangedBindID then
    _SP.LocalCacheManager:UnRegisterOnUserChgDelegate(self._UserChangedBindID)
    self._UserChangedBindID = nil
  end
  self.CurrentActivityID = 0
  self.HasReceivedPop = false
  self.PopSignInActivityID = 0
  self:InitDefaultSignInActivityData(self.CurrentSignInActivityData)
  if self.NetHandlerSignInActivityPop then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandlerSignInActivityPop)
    self.NetHandlerSignInActivityPop = nil
  end
  if self.NetHandlerSignInActivityData then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandlerSignInActivityData)
    self.NetHandlerSignInActivityData = nil
  end
  if self.NetHandlerSignInActivityReward then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandlerSignInActivityReward)
    self.NetHandlerSignInActivityReward = nil
  end
  if self.OnSignInActivityPopDelegate then
    self.OnSignInActivityPopDelegate:RemoveAll()
  end
  if self.OnSignInActivityDataUpdateDelegate then
    self.OnSignInActivityDataUpdateDelegate:RemoveAll()
  end
  if self.OnClaimSignInActivityRewardDelegate then
    self.OnClaimSignInActivityRewardDelegate:RemoveAll()
  end
  local ActivityModule = self:GetOtherSubModule("Activity")
  if ActivityModule then
    if self.BindIDActivityListUpdate then
      ActivityModule:UnRegisterActivityListUpdateDelegate(self.BindIDActivityListUpdate)
      self.BindIDActivityListUpdate = nil
    end
    if self.BindIDActivityExpired then
      ActivityModule:UnRegisterActivityExpiredDelegate(self.BindIDActivityExpired)
      self.BindIDActivityExpired = nil
    end
    if self._ActivityUnlockResultBindID then
      ActivityModule:UnRegisterActivityUnlockResultDelegate(self._ActivityUnlockResultBindID)
      self._ActivityUnlockResultBindID = nil
    end
  end
end

function s_BW_SIA_SignInActivity:RegisterSignInActivityPopDelegate(LuaObject, Callback, ...)
  return self.OnSignInActivityPopDelegate:Register(LuaObject, Callback, ...)
end

function s_BW_SIA_SignInActivity:UnRegisterSignInActivityPopDelegate(BindID)
  self.OnSignInActivityPopDelegate:UnRegister(BindID)
end

function s_BW_SIA_SignInActivity:RegisterSignInActivityDataUpdateDelegate(LuaObject, Callback, ...)
  return self.OnSignInActivityDataUpdateDelegate:Register(LuaObject, Callback, ...)
end

function s_BW_SIA_SignInActivity:UnRegisterSignInActivityDataUpdateDelegate(BindID)
  self.OnSignInActivityDataUpdateDelegate:UnRegister(BindID)
end

function s_BW_SIA_SignInActivity:RegisterClaimSignInActivityRewardDelegate(LuaObject, Callback, ...)
  return self.OnClaimSignInActivityRewardDelegate:Register(LuaObject, Callback, ...)
end

function s_BW_SIA_SignInActivity:UnRegisterClaimSignInActivityRewardDelegate(BindID)
  self.OnClaimSignInActivityRewardDelegate:UnRegister(BindID)
end

function s_BW_SIA_SignInActivity:OnReceiveSignInActivityPop(MsgInfo)
  if not MsgInfo or not MsgInfo.activity_data then
    _SP.Logger.LogError("s_BW_SIA_SignInActivity:OnReceiveSignInActivityPop Error!!! MsgInfo or MsgInfo.activity_data is nil")
    return
  end
  _SP.Logger.LogFormat("s_BW_SIA_SignInActivity:OnReceiveSignInActivityPop ActivityID:%d self.CurrentActivityID:%d", MsgInfo.activity_data.activity_id, self.CurrentActivityID)
  self.HasReceivedPop = true
  self.PopSignInActivityID = MsgInfo.activity_data.activity_id
  if self.CurrentActivityID == self.PopSignInActivityID and self.CurrentActivityID > 0 then
    self:UpdateSignInActivityDataByProto(MsgInfo.activity_data, self.CurrentSignInActivityData)
    self.OnSignInActivityDataUpdateDelegate:Broadcast(MsgInfo.activity_data.activity_id)
  else
  end
  self.OnSignInActivityPopDelegate:Broadcast(self.PopSignInActivityID)
end

function s_BW_SIA_SignInActivity:RequestSignInActivityData(ActivityID, bLockSend, PrepareContext)
  if not _SP.NetWork:IsNetMode() then
    return false
  end
  ActivityID = tonumber(ActivityID) or 0
  if ActivityID <= 0 then
    _SP.Logger.LogWarn("s_BW_SIA_SignInActivity:RequestSignInActivityData ActivityID:%d <= 0", ActivityID)
    return
  end
  if not PrepareContext and ActivityID ~= self.CurrentActivityID then
    _SP.Logger.LogWarn("s_BW_SIA_SignInActivity:RequestSignInActivityData ActivityID:%d ~= self.CurrentActivityID:%d", ActivityID, self.CurrentActivityID)
    return
  end
  bLockSend = bLockSend or false
  _SP.Logger.LogFormat("s_BW_SIA_SignInActivity:RequestSignInActivityData ActivityID:%d bLockSend:%s", ActivityID, tostring(bLockSend))
  local MsgBody = {activity_id = ActivityID}
  if self:IsActivityQueryPending() then
    if not PrepareContext then
      self._PendingRefreshActivityID = ActivityID
    end
    return false
  end
  self._ActivityQueryActivityID = ActivityID
  self._ActivityQueryContext = PrepareContext
  local MsgResp
  local bLocalMode = false
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_SIGNIN_ACTIVITY_DATA, MsgBody, bLockSend, bLocalMode, MsgResp)
  return true
end

function s_BW_SIA_SignInActivity:OnReceiveSignInActivityData(MsgInfo)
  local ActivityID = self._ActivityQueryActivityID
  local Context = self._ActivityQueryContext
  local Data = MsgInfo and MsgInfo.activity_data
  if Data and (tonumber(Data.activity_id) or 0) > 0 and tonumber(Data.activity_id) ~= ActivityID then
    return
  end
  if not MsgInfo or 0 ~= MsgInfo.result then
    self:_FinishActivityQuery(false)
    if not MsgInfo then
      return
    end
    _SP.Logger.LogError("s_BW_SIA_SignInActivity:OnReceiveSignInActivityData result = %q", _SP.NetWork:GetErrorMessage(MsgInfo.result))
    local Popup = self:GetOtherSubModule("Popup")
    if Popup then
      Popup:ShowErrorCodeToast(MsgInfo.result)
    end
    return
  end
  if not MsgInfo.activity_data then
    _SP.Logger.LogError("s_BW_SIA_SignInActivity:OnReceiveSignInActivityData Error!!! MsgInfo.activity_data is nil")
    self:_FinishActivityQuery(false)
    return
  end
  _SP.Logger.LogFormat("s_BW_SIA_SignInActivity:OnReceiveSignInActivityData msg.result:%d, msg.activity_data.activity_id:%d", MsgInfo.result, MsgInfo.activity_data.activity_id)
  local PreparedData = {}
  self:InitDefaultSignInActivityData(PreparedData)
  self:UpdateSignInActivityDataByProto(MsgInfo.activity_data, PreparedData)
  if not Context and ActivityID == self.CurrentActivityID then
    self.CurrentSignInActivityData = PreparedData
    self.OnSignInActivityDataUpdateDelegate:Broadcast(ActivityID)
  end
  self:_FinishActivityQuery(PreparedData.bValid == true, PreparedData)
end

function s_BW_SIA_SignInActivity:IsActivityQueryPending()
  return self._ActivityQueryActivityID ~= nil
end

function s_BW_SIA_SignInActivity:PrepareActivityData(ActivityID, Context)
  return self:RequestSignInActivityData(ActivityID, false, Context)
end

function s_BW_SIA_SignInActivity:_FinishActivityQuery(bSuccess, PreparedData)
  local ActivityID, Context = self._ActivityQueryActivityID, self._ActivityQueryContext
  self._ActivityQueryActivityID = nil
  self._ActivityQueryContext = nil
  if ActivityID then
    self.OnActivityQueryFinished:Broadcast(ActivityID, bSuccess, Context, PreparedData)
  end
  local RefreshActivityID = self._PendingRefreshActivityID
  self._PendingRefreshActivityID = nil
  if RefreshActivityID and RefreshActivityID == self.CurrentActivityID then
    self:RequestSignInActivityData(RefreshActivityID)
  end
end

function s_BW_SIA_SignInActivity:OnActivityQueryDisconnected()
  local ActivityID, Context = self._ActivityQueryActivityID, self._ActivityQueryContext
  self._ActivityQueryActivityID = nil
  self._ActivityQueryContext = nil
  if ActivityID then
    self.OnActivityQueryFinished:Broadcast(ActivityID, false, Context)
  end
end

function s_BW_SIA_SignInActivity:RequestClaimSignInActivityReward(ActivityID, Day)
  if not _SP.NetWork:IsNetMode() then
    return
  end
  ActivityID = ActivityID or 0
  Day = Day or 0
  if ActivityID ~= self.CurrentActivityID then
    _SP.Logger.LogWarn("s_BW_SIA_SignInActivity:RequestSignInActivityData C->S ActivityID:%d ~= self.CurrentActivityID:%d", ActivityID, self.CurrentActivityID)
    return
  end
  if not self:CanClaimReward(ActivityID, Day) then
    _SP.Logger.LogWarn("s_BW_SIA_SignInActivity:RequestSignInActivityData C->S Activity:%d, Day:%d reward cant not claim now!!!", ActivityID, Day)
    return
  end
  local MsgBody = {activity_id = ActivityID}
  local MsgResp
  local bLocalMode = false
  _SP.Logger.LogFormat("s_BW_SIA_SignInActivity:RequestSignInActivityData C->S Activity:%d, Day:%d, bLocalMode:%s", ActivityID, Day, tostring(bLocalMode))
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_SIGNIN_ACTIVITY_REWARD, MsgBody, true, bLocalMode, MsgResp)
end

function s_BW_SIA_SignInActivity:OnReceiveClaimSignInActivityReward(MsgInfo)
  if 0 ~= MsgInfo.result then
    _SP.Logger.LogError("s_BW_SIA_SignInActivity:OnReceiveClaimSignInActivityReward S->C result = %q", _SP.NetWork:GetErrorMessage(MsgInfo.result))
    local Popup = self:GetOtherSubModule("Popup")
    if Popup then
      Popup:ShowErrorCodeToast(MsgInfo.result)
    end
    return
  end
  _SP.Logger.LogFormat("s_BW_SIA_SignInActivity:OnReceiveClaimSignInActivityReward msg.result:%d, msg.activity_data.activity_id:%d, day:%d", MsgInfo.result, MsgInfo.activity_id, MsgInfo.day)
  if MsgInfo.activity_id ~= self.CurrentActivityID then
    _SP.Logger.LogWarn("s_BW_SIA_SignInActivity:OnReceiveClaimSignInActivityReward MsgInfo.activity_id:%d ~= CurrentActivityID:%d", MsgInfo.activity_id, self.CurrentActivityID)
    return
  end
  local LatestDay = MsgInfo.day
  for i = 1, LatestDay do
    local RewardInfo = self.CurrentSignInActivityData.RewardInfoList[i]
    if RewardInfo then
      RewardInfo.HasLogin = true
      RewardInfo.HasClaimed = true
      RewardInfo.CanClaim = false
    end
  end
  self.OnClaimSignInActivityRewardDelegate:Broadcast(MsgInfo.activity_id, _SP.DeepCopyTable(MsgInfo.reward_items, {}))
end

function s_BW_SIA_SignInActivity:InitDefaultSignInActivityData(SignInActivityDataRef)
  SignInActivityDataRef = SignInActivityDataRef or {}
  SignInActivityDataRef.bValid = false
  SignInActivityDataRef.ActivityID = 0
  SignInActivityDataRef.Name = 0
  SignInActivityDataRef.Desc = 0
  SignInActivityDataRef.InfoID = 0
  SignInActivityDataRef.StartTime = 0
  SignInActivityDataRef.EndTime = 0
  SignInActivityDataRef.ActivityState = 0
  SignInActivityDataRef.ActivityType = 0
  SignInActivityDataRef.RewardInfoList = {}
end

function s_BW_SIA_SignInActivity:UpdateSignInActivityDataByActivityData(ActivityID, SignInActivityDataRef, bResetToDefault)
  local ActivityModule = self:GetOtherSubModule("Activity")
  if not ActivityModule then
    _SP.Logger.LogWarn("UpdateSignInActivityDataByActivityData Error!!! ActivitySubModule is nil")
    return
  end
  SignInActivityDataRef = SignInActivityDataRef or {}
  bResetToDefault = bResetToDefault or false
  local ActivityData = ActivityModule:GetActivityData(ActivityID)
  if not ActivityData then
    _SP.Logger.LogError("UpdateSignInActivityDataByActivityData Error!!! ActivityData is nil ActivityID:%d", ActivityID)
    if bResetToDefault then
      self:InitDefaultSignInActivityData(SignInActivityDataRef)
    else
      SignInActivityDataRef.bValid = false
    end
    return
  end
  SignInActivityDataRef.bValid = true
  SignInActivityDataRef.ActivityID = ActivityData.ActivityID
  SignInActivityDataRef.Name = ActivityData.Name
  SignInActivityDataRef.Desc = ActivityData.Desc
  SignInActivityDataRef.InfoID = ActivityData.FeatureInfoID
  SignInActivityDataRef.StartTime = ActivityData.StartTime
  SignInActivityDataRef.EndTime = ActivityData.EndTime
  SignInActivityDataRef.ActivityState = ActivityData.ActivityState
  SignInActivityDataRef.ActivityType = ActivityData.ActivityType
end

function s_BW_SIA_SignInActivity:UpdateSignInActivityRewardInfoListByProto(MsgSignInActivityData, SignInActivityDataRef)
  if not MsgSignInActivityData then
    return
  end
  SignInActivityDataRef.RewardInfoList = {}
  local ClientSignRewardConfigs = self:GetSignInRewardConfig(MsgSignInActivityData.activity_id)
  for _, DayRewardConf in ipairs(MsgSignInActivityData.reward_confs) do
    local Day = DayRewardConf.day
    local RewardItems = {}
    local RewardInfo = {}
    for _, ItemIDCount in ipairs(DayRewardConf.items) do
      RewardItems[#RewardItems + 1] = {
        ItemID = ItemIDCount.item_id,
        ItemCount = ItemIDCount.count
      }
    end
    RewardInfo.RewardItems = RewardItems
    RewardInfo.HasLogin = false
    RewardInfo.HasClaimed = false
    RewardInfo.CanClaim = false
    RewardInfo.bJackPot = false
    local RewardConfig = ClientSignRewardConfigs[Day]
    if RewardConfig then
      RewardInfo.bJackPot = RewardConfig.bJackPot or false
    end
    SignInActivityDataRef.RewardInfoList[Day] = RewardInfo
  end
  for _, DaySignInData in ipairs(MsgSignInActivityData.signin_datas) do
    local Day = DaySignInData.day
    local RewardInfo = SignInActivityDataRef.RewardInfoList[Day]
    if RewardInfo then
      RewardInfo.HasLogin = DaySignInData.is_signed_in
      RewardInfo.HasClaimed = DaySignInData.has_claimed
      RewardInfo.CanClaim = RewardInfo.HasLogin and not RewardInfo.HasClaimed
    else
      _SP.Logger.LogError("UpdateSignInActivityRewardInfoListByProto Error!!! cant find RewardInfo of Activity:%d, Day:%d", MsgSignInActivityData.activity_id, Day)
    end
  end
end

function s_BW_SIA_SignInActivity:UpdateSignInActivityDataByProto(MsgSignInActivityData, SignInActivityDataRef)
  if not MsgSignInActivityData then
    return
  end
  SignInActivityDataRef = SignInActivityDataRef or {}
  self:UpdateSignInActivityDataByActivityData(MsgSignInActivityData.activity_id, SignInActivityDataRef, false)
  self:UpdateSignInActivityRewardInfoListByProto(MsgSignInActivityData, SignInActivityDataRef)
end

function s_BW_SIA_SignInActivity:HasFirstPageTurnRedDot(ActivityID)
  ActivityID = tonumber(ActivityID) or 0
  return self._FirstPageTurnUserID ~= nil and self._FirstPageTurnUserID == _SP.LocalCacheManager.CurUserId and self._FirstPageTurnActiveIDs[ActivityID] == true
end

function s_BW_SIA_SignInActivity:MarkFirstPageTurnRead(ActivityID)
  ActivityID = tonumber(ActivityID) or 0
  if not self:HasFirstPageTurnRedDot(ActivityID) then
    return
  end
  local CacheConfig = self.ParentSubModule.SubModuleConfig.FirstPageTurnCache
  if self:_IsFirstPageTurnRead(ActivityID) or _SP.LocalCacheManager:SaveUserSetting(CacheConfig.Version, CacheConfig.System, tostring(ActivityID), "true") then
    self:_SetFirstPageTurnRedDot(ActivityID, false)
  end
end

function s_BW_SIA_SignInActivity:_BuildSignInRewardDaysIndex()
  if self._SignInRewardDaysByActivity then
    return true
  end
  local RewardTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_SignInActivityRewardTable)
  if not RewardTable then
    return false
  end
  self._SignInRewardDaysByActivity = {}
  for _, RowData in pairs(RewardTable) do
    if RowData.ActivityID > 0 and RowData.Day > 0 then
      self._SignInRewardDaysByActivity[RowData.ActivityID] = math.max(self._SignInRewardDaysByActivity[RowData.ActivityID] or 0, RowData.Day)
    end
  end
  return true
end

function s_BW_SIA_SignInActivity:_IsFirstPageTurnRead(ActivityID)
  local CacheConfig = self.ParentSubModule.SubModuleConfig.FirstPageTurnCache
  return _SP.LocalCacheManager:GetLCUserSetting(CacheConfig.Version, CacheConfig.System, tostring(ActivityID)) == "true"
end

function s_BW_SIA_SignInActivity:_SetFirstPageTurnRedDot(ActivityID, bActive)
  local RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  if RedDotUIModule then
    local ConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType
    if bActive then
      RedDotUIModule:AddMultiLayerDynamicRedDotNode({
        {
          RedDotConfigType = ConfigType.ActivityCenter_Tab_Normal_Client,
          DynamicId = ActivityID
        },
        {
          RedDotConfigType = ConfigType.ActivitySignIn_FirstPageTurn,
          DynamicId = ActivityID
        }
      })
    end
    RedDotUIModule:SetRedDotActive(ConfigType.ActivitySignIn_FirstPageTurn, ActivityID, bActive, "SignInFirstPageTurn")
  end
  self._FirstPageTurnActiveIDs[ActivityID] = bActive and true or nil
end

function s_BW_SIA_SignInActivity:_RefreshFirstPageTurnRedDots()
  local UserID = _SP.LocalCacheManager.CurUserId
  local ActivityModule = self:GetOtherSubModule("Activity")
  if not (nil ~= UserID and "" ~= UserID and ActivityModule) or not self:_BuildSignInRewardDaysIndex() then
    self:_ClearFirstPageTurnRedDots()
    return
  end
  self._FirstPageTurnUserID = UserID
  local ServerTime
  if _SP.GameTimeClockSystem:IsServerTimeValid() then
    ServerTime = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
  end
  local ActivityState = _SP.MsgEnum.EnmActivityState
  local ActiveIDs = {}
  for ActivityID, ActivityData in pairs(ActivityModule:GetAllActivityList()) do
    if ActivityData:IsValid() and (ActivityData.ActivityState == ActivityState.ENM_ACTIVITY_STATE_RUNNING or ActivityData.ActivityState == ActivityState.ENM_ACTIVITY_STATE_COMPLETED) and (ActivityData.StartTime <= 0 or ServerTime and ServerTime >= ActivityData.StartTime) and (self._SignInRewardDaysByActivity[ActivityID] or 0) > 7 then
      local SignInConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_SignInActivityTable, ActivityID)
      if SignInConfig and SignInConfig.TemplateType == _SP.DataManager.DataEnumTypeConfig.SignInUIType.Custom and not self:_IsFirstPageTurnRead(ActivityID) then
        ActiveIDs[ActivityID] = true
        self:_SetFirstPageTurnRedDot(ActivityID, true)
      end
    end
  end
  for ActivityID in pairs(self._FirstPageTurnActiveIDs) do
    if not ActiveIDs[ActivityID] then
      self:_SetFirstPageTurnRedDot(ActivityID, false)
    end
  end
end

function s_BW_SIA_SignInActivity:_ClearFirstPageTurnRedDots()
  for ActivityID in pairs(self._FirstPageTurnActiveIDs) do
    self:_SetFirstPageTurnRedDot(ActivityID, false)
  end
  self._FirstPageTurnUserID = nil
end

function s_BW_SIA_SignInActivity:_OnUserChanged()
  self:_ClearFirstPageTurnRedDots()
end

function s_BW_SIA_SignInActivity:_OnActivityUnlockResult(ActivityID, bSuccess)
  if bSuccess and self._FirstPageTurnUserID == _SP.LocalCacheManager.CurUserId then
    self:_RefreshFirstPageTurnRedDots()
  end
end

function s_BW_SIA_SignInActivity:GetCurrentSignInActivityData()
  return _SP.SPUtil.MakeDeepConst(self.CurrentSignInActivityData)
end

function s_BW_SIA_SignInActivity:GetPopSignInActivityData()
  return _SP.SPUtil.MakeDeepConst(self.PopSignInActivityData)
end

function s_BW_SIA_SignInActivity:SetActivityID(ActivityID, PreparedData)
  self.CurrentActivityID = ActivityID
  if PreparedData and PreparedData.ActivityID == ActivityID then
    self.CurrentSignInActivityData = PreparedData
  end
end

function s_BW_SIA_SignInActivity:GetSignInRewardConfig(ActivityID)
  local ClientSignRewardConfig = {}
  ActivityID = tonumber(ActivityID) or 0
  local P_SignInActivityRewardTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_SignInActivityRewardTable)
  if not P_SignInActivityRewardTable then
    _SP.Logger.LogWarn(" s_BW_SIA_SignInActivity:GetSignInRewardConfig can't find P_SignInActivityRewardTable!!!")
    return ClientSignRewardConfig
  end
  for _, RowData in pairs(P_SignInActivityRewardTable) do
    if RowData.ActivityID == ActivityID then
      local RewardItems = {}
      for _, StrRewardItem in ipairs(RowData.Items) do
        local RewardArray = _SP.SPUtil.split(StrRewardItem, "=")
        if #RewardArray >= 2 then
          local ItemID = tonumber(RewardArray[1]) or 0
          local ItemCount = tonumber(RewardArray[2]) or 0
          if ItemID > 0 and ItemCount >= 0 then
            RewardItems[#RewardItems + 1] = {ItemID = ItemID, ItemCount = ItemCount}
          end
        end
      end
      ClientSignRewardConfig[RowData.Day] = {
        bJackPot = RowData.Jackpot or false,
        RewardItems = RewardItems
      }
    end
  end
  return ClientSignRewardConfig
end

function s_BW_SIA_SignInActivity:CanClaimReward(ActivityID, Day)
  if self.CurrentSignInActivityData == nil then
    _SP.Logger.LogWarn("CanClaimedReward CurrentSignInActivityData is nil")
    return false
  end
  if self.CurrentSignInActivityData and self.CurrentSignInActivityData.RewardInfoList then
    local RewardInfo = self.CurrentSignInActivityData.RewardInfoList[Day]
    if RewardInfo then
      return RewardInfo.HasLogin and not RewardInfo.HasClaimed
    else
      _SP.Logger.LogWarn("CanClaimedReward CurrentSignInActivityData or CurrentSignInActivityData does not contains this day:%d, ActivityID:%d", Day, ActivityID)
    end
  end
  return false
end

function s_BW_SIA_SignInActivity:HasClaimedReward(ActivityID, Day)
  ActivityID = tonumber(ActivityID) or 0
  Day = tonumber(Day) or 0
  if ActivityID ~= self.CurrentActivityID then
    _SP.Logger.LogWarn("HasClaimedReward ActivityID:%d ~= self.CurrentActivityID:%d", ActivityID, self.CurrentActivityID)
    return false
  end
  if self.CurrentSignInActivityData == nil or nil == self.CurrentSignInActivityData.RewardInfoList then
    _SP.Logger.LogWarn("HasClaimedReward CurrentSignInActivityData or CurrentSignInActivityData.RewardInfoList is nil")
    return false
  end
  local RewardInfo = self.CurrentSignInActivityData.RewardInfoList[Day]
  if RewardInfo then
    return RewardInfo.HasClaimed
  else
    _SP.Logger.LogWarn("HasClaimedReward CurrentSignInActivityData or CurrentSignInActivityData does not contains this day:%d, ActivityID:%d", Day, ActivityID)
  end
  return false
end

function s_BW_SIA_SignInActivity:OnPopupQueueActivate(OutParams, ActivityID)
  _SP.Logger.LogWarn("s_BW_SIA_SignInActivity:OnPopupQueueActivate ActivityID:%d", ActivityID)
end

function s_BW_SIA_SignInActivity:OnActivityListUpdate()
  self:_RefreshFirstPageTurnRedDots()
  if self.CurrentActivityID <= 0 then
    return
  end
  self:UpdateSignInActivityDataByActivityData(self.CurrentActivityID, self.CurrentSignInActivityData, true)
end

function s_BW_SIA_SignInActivity:OnActivityExpired(ActivityID)
  ActivityID = tonumber(ActivityID) or 0
  if self._FirstPageTurnActiveIDs[ActivityID] then
    self:_SetFirstPageTurnRedDot(ActivityID, false)
  end
end

function s_BW_SIA_SignInActivity:BroadcastSignInActivityDataUpdateDelegate()
  self.OnSignInActivityDataUpdateDelegate(self.CurrentActivityID)
end

function s_BW_SIA_SignInActivity:GetDebugMsgActivityData(ActivityID)
  local MsgRewardConfigs = {}
  local MsgSignInDatas = {}
  local SignInRewardConfigs = self:GetSignInRewardConfig(ActivityID)
  for Day, RewardConfig in ipairs(SignInRewardConfigs) do
    MsgSignInDatas[Day] = {
      day = Day,
      is_signed_in = Day <= 3,
      has_claimed = false
    }
    local ItemIDCounts = {}
    for _, RewardItem in ipairs(RewardConfig.RewardItems) do
      ItemIDCounts[#ItemIDCounts + 1] = {
        item_id = RewardItem.ItemID,
        count = RewardItem.ItemCount
      }
    end
    MsgRewardConfigs[Day] = {day = Day, items = ItemIDCounts}
  end
  local MsgActivityData = {
    result = 0,
    activity_data = {
      activity_id = ActivityID,
      signin_datas = MsgSignInDatas,
      reward_confs = MsgRewardConfigs
    }
  }
  return MsgActivityData
end

function s_BW_SIA_SignInActivity:GetDebugSignInActivityDataResp(ActivityID)
  local MsgSignInActivityData = self:GetDebugMsgActivityData(ActivityID)
  local MsgResp = {
    id = _SP.MsgInfo.MsgType.SC_SIGNIN_ACTIVITY_DATA.cmd,
    msg = MsgSignInActivityData
  }
  return MsgResp
end

function s_BW_SIA_SignInActivity:GetDebugMsgActivityReward(ActivityID, Day)
  local ItemIDCounts = {}
  local SignInRewardConfigs = self:GetSignInRewardConfig(ActivityID)
  for ConfigDay, RewardConfig in ipairs(SignInRewardConfigs) do
    if ConfigDay <= Day then
      for _, RewardItem in ipairs(RewardConfig.RewardItems) do
        ItemIDCounts[#ItemIDCounts + 1] = {
          item_id = RewardItem.ItemID,
          count = RewardItem.ItemCount
        }
      end
    end
  end
  local MsgActivityReward = {
    result = 0,
    activity_id = ActivityID,
    day = Day,
    reward_items = ItemIDCounts
  }
  return MsgActivityReward
end

function s_BW_SIA_SignInActivity:GetDebugClaimSignInActivityRewardResp(ActivityID, Day)
  local MsgActivityReward = self:GetDebugMsgActivityReward(ActivityID, Day)
  local MsgResp = {
    id = _SP.MsgInfo.MsgType.SC_SIGNIN_ACTIVITY_REWARD.cmd,
    msg = MsgActivityReward
  }
  return MsgResp
end

return s_BW_SIA_SignInActivity
