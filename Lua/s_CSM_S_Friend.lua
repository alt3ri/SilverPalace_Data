local s_CSM_S_Friend = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local json = require("Util/Json/dkjson")

function s_CSM_S_Friend:OnConstruct()
  self:_ResetCaches()
  self._NetHandlerIDList = {}
  local MsgType = _SP.MsgInfo.MsgType
  local HandlerList = {
    {
      MsgType.SC_FRIEND_LIST_RSP,
      self._Response_FriendList
    },
    {
      MsgType.SC_FRIEND_RECEIVED_APPLY_LIST_RSP,
      self._Response_ReceivedFriendApplyList
    },
    {
      MsgType.SC_FRIEND_SENT_APPLY_LIST_RSP,
      self._Response_SentFriendApplyList
    },
    {
      MsgType.SC_FRIEND_BLACKLIST_RSP,
      self._Response_Blacklist
    },
    {
      MsgType.SC_FRIEND_SEARCH_RSP,
      self._Response_SearchFriend
    },
    {
      MsgType.SC_FRIEND_RECOMMEND_LIST_RSP,
      self._Response_RecommendFriendList
    },
    {
      MsgType.SC_FRIEND_APPLY_RSP,
      self._Response_ApplyFriend
    },
    {
      MsgType.SC_FRIEND_HANDLE_APPLY_RSP,
      self._Response_HandleFriendApply
    },
    {
      MsgType.SC_FRIEND_REMOVE_RSP,
      self._Response_RemoveFriend
    },
    {
      MsgType.SC_FRIEND_UPDATE_REMARK_NAME_RSP,
      self._Response_UpdateFriendRemarkName
    },
    {
      MsgType.SC_FRIEND_ADD_TO_BLACKLIST_RSP,
      self._Response_AddToBlacklist
    },
    {
      MsgType.SC_FRIEND_REMOVE_FROM_BLACKLIST_RSP,
      self._Response_RemoveFromBlacklist
    },
    {
      MsgType.SC_FRIEND_RELATION_QUERY_RSP,
      self._Response_FriendRelationQuery
    },
    {
      MsgType.SC_FRIEND_LIST_CHANGED_NTF,
      self._Notify_FriendListChanged
    },
    {
      MsgType.SC_FRIEND_RECEIVED_APPLY_LIST_CHANGED_NTF,
      self._Notify_ReceivedFriendApplyListChanged
    },
    {
      MsgType.SC_FRIEND_SENT_APPLY_LIST_CHANGED_NTF,
      self._Notify_SentFriendApplyListChanged
    },
    {
      MsgType.SC_FRIEND_BLACKLIST_CHANGED_NTF,
      self._Notify_BlacklistChanged
    },
    {
      MsgType.SC_FRIEND_SETTING_LIST_RSP,
      self._Response_FriendSettingList
    },
    {
      MsgType.SC_FRIEND_SETTING_GET_RSP,
      self._Response_FriendSettingGet
    },
    {
      MsgType.SC_FRIEND_UPDATE_SETTING_RSP,
      self._Response_FriendSettingUpdate
    },
    {
      MsgType.SC_FRIEND_SETTING_CHANGED_NTF,
      self._Notify_FriendSettingChanged
    },
    {
      MsgType.SC_PS_FRIEND_LIST_RSP,
      self._Response_PSFriendList
    },
    {
      MsgType.SC_PS_FRIEND_BLACKLIST_RSP,
      self._Response_PSBlacklist
    }
  }
  for _, Handler in ipairs(HandlerList) do
    self:_RegisterFriendNetHandler(Handler[1], Handler[2])
  end
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self._NetEstablishedHandlerID = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self._OnEstablished)
  self.OnFriendListChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnReceivedFriendApplyListChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnSentFriendApplyListChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnBlacklistChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnFriendSearchResultChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnRecommendedFriendListChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnPSFriendListChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnPSBlacklistChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnRecommendFriendListResult = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnApplyFriendResult = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnHandleFriendApplyResult = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnRemoveFriendResult = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnUpdateFriendRemarkNameResult = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnAddToBlacklistResult = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnRemoveFromBlacklistResult = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnFriendRelationQueryResult = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnPSCrossPlayRestrictedChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnPSCommunicationRestrictedChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnFriendSettingsChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnFriendSettingUpdateResult = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._PSFriendTimeoutTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self._PSFriendTimeoutTimer:Bind(self, self._OnPSFriendPlatformTimeout)
  self._PSBlacklistTimeoutTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self._PSBlacklistTimeoutTimer:Bind(self, self._OnPSBlacklistPlatformTimeout)
  self._PSRestrictionTimeoutTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self._PSRestrictionTimeoutTimer:Bind(self, self._OnPSCommunicationRestrictionTimeout)
end

function s_CSM_S_Friend:_RegisterFriendNetHandler(MsgTypeConfig, Callback)
  if type(MsgTypeConfig) ~= "table" or type(MsgTypeConfig.cmd) ~= "number" then
    _SP.Logger.LogError("s_CSM_S_Friend:_RegisterFriendNetHandler: invalid msg type config = %s", tostring(MsgTypeConfig))
    return false
  end
  if type(Callback) ~= "function" then
    _SP.Logger.LogError("s_CSM_S_Friend:_RegisterFriendNetHandler: invalid callback for cmd = %s", tostring(MsgTypeConfig.cmd))
    return false
  end
  self._NetHandlerIDList[#self._NetHandlerIDList + 1] = _SP.NetWork:RegisterNetHandler(MsgTypeConfig.cmd, self, Callback)
  return true
end

function s_CSM_S_Friend:OnInitializeNetworkData()
end

function s_CSM_S_Friend:OnActive()
  self:Request_FriendSettingList()
  self:_InitializePSPlatformSocial()
  if _SP.UserEligibilitySystem == nil then
    _SP.Logger.LogError("s_CSM_S_Friend:OnActive: UserEligibilitySystem not found, skip SDK eligibility cache sync IsCNRegion=%s", tostring(_SP.CPPUtil.IsCNRegion()))
    return
  end
  self:_RegisterSDKSocialEligibilityResultReceivedDelegate()
  local bRestricted = _SP.UserEligibilitySystem:IsSocialRestricted()
  _SP.Logger.LogFormat("[FriendData][SDKEligibility][LOGIN_CACHE] restricted=%s source=LoginCache", tostring(bRestricted))
  self:_OnSDKSocialEligibilityResultReceived(bRestricted)
end

function s_CSM_S_Friend:OnInitialize()
  self._SDKSocialEligibilityResultReceivedHandle = nil
  self._MaxFriendCount = self:_ReadFriendConstConfig("MaxFriendCount", 100)
  self._MaxFriendApplyCount = self:_ReadFriendConstConfig("MaxFriendApplyCount", 25)
  self._FriendApplyExpireDuration = self:_ReadFriendConstConfig("FriendApplyExpireDuration", 604800)
  self._MaxBlacklistCount = self:_ReadFriendConstConfig("MaxBlacklistCount", 50)
  self._RecommendFriendCount = self:_ReadFriendConstConfig("RecommendFriendCount", 20)
  self._RecommendRefreshCD = self:_ReadFriendConstConfig("RecommendRefreshCD", 10)
  self._RecommendRepeatCD = self:_ReadFriendConstConfig("RecommendRepeatCD", 3600)
  self._RemarkNameLength = self:_ReadFriendConstConfig("RemarkNameLength", 14)
  self._FilterFriendKeywordLength = self:_ReadFriendConstConfig("FilterFriendKeywordLength", 20)
  self._SearchFriendKeywordLength = self:_ReadFriendConstConfig("SearchFriendKeywordLength", 20)
  self._PSMaxFriendCount = self:_ReadPositiveFriendConfig("PSMaxFriendCount", 2000)
  self._PSMaxBlacklistCount = self:_ReadPositiveFriendConfig("PSMaxBlacklistCount", 2000)
  self._PSFriendRequestPageSize = self:_ReadPositiveFriendConfig("PSFriendRequestPageSize", 100)
  self._PSFriendDisplayPageSize = self:_ReadPositiveFriendConfig("PSFriendDisplayPageSize", 20)
  self._PSBlacklistRequestPageSize = self:_ReadPositiveFriendConfig("PSBlacklistRequestPageSize", 100)
  self._PSBlacklistDisplayPageSize = self:_ReadPositiveFriendConfig("PSBlacklistDisplayPageSize", 20)
  self._PSListSyncOnBlacklistChanged = 1 == self:_ReadFriendConstConfig("PSListSyncOnBlacklistChanged", 0)
  self._FriendListRequestRepeatCD = tonumber(self.ParentSubModule.SubModuleConfig.FriendListRequestRepeatCD) or 1
  local TimeoutSeconds = self.ParentSubModule and self.ParentSubModule.SubModuleConfig and self.ParentSubModule.SubModuleConfig.PSRequestTimeoutSeconds
  if type(TimeoutSeconds) ~= "number" or TimeoutSeconds <= 0 then
    _SP.Logger.LogWarn("s_CSM_S_Friend:OnInitialize: invalid PSRequestTimeoutSeconds(%s), fallback to 10", tostring(TimeoutSeconds))
    TimeoutSeconds = 10
  end
  self._PSRequestTimeoutSeconds = TimeoutSeconds
  self._sensitive_word_module = self:GetOtherSubModule("SensitiveWord")
  if nil == self._sensitive_word_module then
    _SP.Logger.LogError("s_CSM_S_Friend:OnInitialize: SensitiveWord module not found")
  end
  self:_RegisterSDKSocialEligibilityResultReceivedDelegate()
end

function s_CSM_S_Friend:OnUnInitialize()
  self:_UnRegisterSDKSocialEligibilityResultReceivedDelegate()
  self._PSCommunicationRestrictionGeneration = (self._PSCommunicationRestrictionGeneration or 0) + 1
  self._PSCommunicationRestrictionRequestId = nil
  self._PSCommunicationRestrictionResponseReceived = true
  if nil ~= self._PSFriendTimeoutTimer then
    self._PSFriendTimeoutTimer:UnBind()
    self._PSFriendTimeoutTimer = nil
  end
  if nil ~= self._PSBlacklistTimeoutTimer then
    self._PSBlacklistTimeoutTimer:UnBind()
    self._PSBlacklistTimeoutTimer = nil
  end
  if nil ~= self._PSRestrictionTimeoutTimer then
    self._PSRestrictionTimeoutTimer:UnBind()
    self._PSRestrictionTimeoutTimer = nil
  end
  if nil ~= self._NetHandlerIDList then
    for _, HandlerID in ipairs(self._NetHandlerIDList) do
      _SP.NetWork:UnRegisterNetHandler(HandlerID)
    end
  end
  if nil ~= self._NetEstablishedHandlerID then
    _SP.NetWork:UnRegisterNetHandler(self._NetEstablishedHandlerID)
  end
  if self.OnFriendListChanged then
    self.OnFriendListChanged:RemoveAll()
  end
  if self.OnReceivedFriendApplyListChanged then
    self.OnReceivedFriendApplyListChanged:RemoveAll()
  end
  if self.OnSentFriendApplyListChanged then
    self.OnSentFriendApplyListChanged:RemoveAll()
  end
  if self.OnBlacklistChanged then
    self.OnBlacklistChanged:RemoveAll()
  end
  if self.OnFriendSearchResultChanged then
    self.OnFriendSearchResultChanged:RemoveAll()
  end
  if self.OnRecommendedFriendListChanged then
    self.OnRecommendedFriendListChanged:RemoveAll()
  end
  if self.OnPSFriendListChanged then
    self.OnPSFriendListChanged:RemoveAll()
  end
  if self.OnPSBlacklistChanged then
    self.OnPSBlacklistChanged:RemoveAll()
  end
  if self.OnRecommendFriendListResult then
    self.OnRecommendFriendListResult:RemoveAll()
  end
  if self.OnApplyFriendResult then
    self.OnApplyFriendResult:RemoveAll()
  end
  if self.OnHandleFriendApplyResult then
    self.OnHandleFriendApplyResult:RemoveAll()
  end
  if self.OnRemoveFriendResult then
    self.OnRemoveFriendResult:RemoveAll()
  end
  if self.OnUpdateFriendRemarkNameResult then
    self.OnUpdateFriendRemarkNameResult:RemoveAll()
  end
  if self.OnAddToBlacklistResult then
    self.OnAddToBlacklistResult:RemoveAll()
  end
  if self.OnRemoveFromBlacklistResult then
    self.OnRemoveFromBlacklistResult:RemoveAll()
  end
  if self.OnFriendRelationQueryResult then
    self.OnFriendRelationQueryResult:RemoveAll()
  end
  if self.OnPSCrossPlayRestrictedChanged then
    self.OnPSCrossPlayRestrictedChanged:RemoveAll()
  end
  if self.OnPSCommunicationRestrictedChanged then
    self.OnPSCommunicationRestrictedChanged:RemoveAll()
  end
  if self.OnFriendSettingsChanged then
    self.OnFriendSettingsChanged:RemoveAll()
  end
  if self.OnFriendSettingUpdateResult then
    self.OnFriendSettingUpdateResult:RemoveAll()
  end
  self:_ResetCaches()
end

function s_CSM_S_Friend:_RegisterSDKSocialEligibilityResultReceivedDelegate()
  local IsCNRegion = _SP.CPPUtil.IsCNRegion()
  if IsCNRegion then
    return false
  end
  if self._SDKSocialEligibilityResultReceivedHandle ~= nil then
    return true
  end
  local UserEligibilitySystem = _SP.UserEligibilitySystem
  if nil == UserEligibilitySystem or type(UserEligibilitySystem.RegisterOnSocialEligibilityResultReceivedDelegate) ~= "function" then
    return false
  end
  self._SDKSocialEligibilityResultReceivedHandle = UserEligibilitySystem:RegisterOnSocialEligibilityResultReceivedDelegate(self, self._OnSDKSocialEligibilityResultReceived)
  return self._SDKSocialEligibilityResultReceivedHandle ~= nil
end

function s_CSM_S_Friend:_UnRegisterSDKSocialEligibilityResultReceivedDelegate()
  local Handle = self._SDKSocialEligibilityResultReceivedHandle
  if nil == Handle then
    return false
  end
  local UserEligibilitySystem = _SP.UserEligibilitySystem
  if nil ~= UserEligibilitySystem and type(UserEligibilitySystem.UnRegisterOnSocialEligibilityResultReceivedDelegate) == "function" then
    UserEligibilitySystem:UnRegisterOnSocialEligibilityResultReceivedDelegate(Handle)
  end
  self._SDKSocialEligibilityResultReceivedHandle = nil
  return true
end

function s_CSM_S_Friend:_OnSDKSocialEligibilityResultReceived(bRestricted)
  local IsCNRegion = _SP.CPPUtil.IsCNRegion()
  if IsCNRegion then
    return
  end
  if type(bRestricted) ~= "boolean" then
    _SP.Logger.LogWarn("[FriendData][Setting][SDK_SOCIAL_RESTRICTED] ignore invalid result=%s", tostring(bRestricted))
    return
  end
  local SettingType = self:_GetFriendSettingType("FRIEND_SETTING_SDK_SOCIAL_RESTRICTED")
  if nil == SettingType then
    _SP.Logger.LogError("[FriendData][Setting][SDK_SOCIAL_RESTRICTED] setting type is unavailable")
    return
  end
  local Value = bRestricted and 1 or 0
  if self:GetFriendSettingValue(SettingType) == Value then
    _SP.Logger.LogFormat("[FriendData][Setting][SDK_SOCIAL_RESTRICTED] unchanged value=%s skip=true", tostring(Value))
    return
  end
  local bAccepted = self:Request_FriendSettingUpdate(SettingType, Value)
  _SP.Logger.LogFormat("[FriendData][Setting][SDK_SOCIAL_RESTRICTED] update value=%s accepted=%s", tostring(Value), tostring(bAccepted))
end

function s_CSM_S_Friend:OnCoreTick(DeltaTime)
  local FriendTimer = self._PSFriendTimeoutTimer
  if nil ~= FriendTimer and FriendTimer:IsStart() then
    FriendTimer:TickEvent(DeltaTime)
  end
  local BlacklistTimer = self._PSBlacklistTimeoutTimer
  if nil ~= BlacklistTimer and BlacklistTimer:IsStart() then
    BlacklistTimer:TickEvent(DeltaTime)
  end
  local RestrictionTimer = self._PSRestrictionTimeoutTimer
  if nil ~= RestrictionTimer and RestrictionTimer:IsStart() then
    RestrictionTimer:TickEvent(DeltaTime)
  end
end

function s_CSM_S_Friend:_ResetCaches()
  self._FriendDataMap = {}
  self._FriendUIDList = {}
  self._ReceivedFriendApplyDataMap = {}
  self._ReceivedFriendApplyUIDList = {}
  self._SentFriendApplyDataMap = {}
  self._SentFriendApplyUIDList = {}
  self._BlacklistDataMap = {}
  self._BlacklistUIDList = {}
  self._FriendSearchResultDataMap = {}
  self._FriendSearchResultUIDList = {}
  self._RecommendedFriendDataMap = {}
  self._RecommendedFriendUIDList = {}
  self._PendingRemarkNameRequest = nil
  self._PendingRequestMap = {}
  self._PendingWaitingHandleMap = {}
  self._RequestGeneration = 0
  self._SearchKeyword = nil
  self._SearchNextCursor = ""
  self._SearchPageIndex = -1
  self._SearchHasMore = false
  self._SearchGeneration = 0
  self._AllowRecommend = true
  self._PSCrossPlayRestricted = false
  self._PSCommunicationRestricted = false
  self._FriendSettingValueMap = {}
  self._PSFriendUpdateRegistrationId = nil
  self._PSBlockListUpdateRegistrationId = nil
  self._PSCommunicationRestrictionGeneration = (self._PSCommunicationRestrictionGeneration or 0) + 1
  self._PSCommunicationRestrictionRequestId = nil
  self._PSCommunicationRestrictionResponseReceived = true
  self._LastRecommendRequestTime = nil
  self._LastListRequestTimeMap = {}
  self.bFriendListReady = false
  self._PSFriendDataMap = {}
  self._PSFriendUIDList = {}
  self._PSFriendAllUIDList = {}
  self._PSFriendChannelUIDList = {}
  self._PSFriendChannelUIDSet = {}
  self._PSFriendChannelUIDMap = {}
  self._PSFriendVisibleCount = 0
  self._PSFriendPlatformOffset = 0
  self._PSFriendPlatformTotalCount = 0
  self._PSFriendPlatformFinished = false
  self._PSFriendPlatformPageIndex = 0
  self._PSFriendChangeVersion = 0
  self._PSFriendReady = false
  self._PSFriendDirty = false
  self._PSFriendPageContext = nil
  self._PSFriendSyncResetSent = false
  self._PSBlacklistDataMap = {}
  self._PSBlacklistUIDList = {}
  self._PSBlacklistAllUIDList = {}
  self._PSBlacklistChannelUIDList = {}
  self._PSBlacklistChannelUIDSet = {}
  self._PSBlacklistChannelUIDMap = {}
  self._PSBlacklistVisibleCount = 0
  self._PSBlacklistChangeVersion = 0
  self._PSBlacklistReady = false
  self._PSBlacklistDirty = false
  self._PSBlacklistPageContext = nil
  self._PSBlacklistSyncResetSent = false
  self._MockServerPSFriendChannelUIDList = nil
  self._MockServerPSBlacklistChannelUIDList = nil
  self._MockServerPSFriendDataMap = nil
  self._MockServerPSBlacklistDataMap = nil
  self._MockPSFriendPlatformResults = 0
  self._MockPSFriendServerResults = 0
  self._MockPSBlacklistPlatformResults = 0
  self._MockPSBlacklistServerResults = 0
  self._MockPSNDefaultLoaded = false
end

function s_CSM_S_Friend:_IsValidUID(UID)
  return type(UID) == "number" and 0 ~= UID
end

function s_CSM_S_Friend:_GetDataUID(Data)
  if type(Data) ~= "table" or "table" ~= type(Data.Profile) then
    return nil
  end
  local UID = Data.Profile.UID
  if not self:_IsValidUID(UID) then
    return nil
  end
  return UID
end

function s_CSM_S_Friend:_GetProtocolDataUID(ProtocolData)
  local DataUID = self:_GetDataUID(ProtocolData)
  if nil ~= DataUID then
    return DataUID
  end
  if type(ProtocolData) ~= "table" or "table" ~= type(ProtocolData.profile_data) then
    return nil
  end
  local UID = ProtocolData.profile_data.uid
  if not self:_IsValidUID(UID) then
    return nil
  end
  return UID
end

function s_CSM_S_Friend:_MakeDataFromSource(SourceData, DataClass)
  if self:_GetDataUID(SourceData) ~= nil then
    return DataClass.NewFromInstance(SourceData)
  end
  return DataClass.NewFromProtocol(SourceData)
end

function s_CSM_S_Friend:_BuildDataCache(ProtocolDataList, DataClass)
  local DataMap = {}
  local UIDList = {}
  if type(ProtocolDataList) ~= "table" then
    return DataMap, UIDList
  end
  for _, ProtocolData in ipairs(ProtocolDataList) do
    local Data = self:_MakeDataFromSource(ProtocolData, DataClass)
    local UID = self:_GetDataUID(Data)
    if nil == UID then
      _SP.Logger.LogWarn("s_CSM_S_Friend:_BuildDataCache: Invalid data entry")
    else
      if nil == DataMap[UID] then
        UIDList[#UIDList + 1] = UID
      end
      DataMap[UID] = Data
    end
  end
  return DataMap, UIDList
end

function s_CSM_S_Friend:_ReplaceDataList(ProtocolDataList, DataClass, MapFieldName, UIDListFieldName)
  local DataMap, UIDList = self:_BuildDataCache(ProtocolDataList, DataClass)
  self[MapFieldName] = DataMap
  self[UIDListFieldName] = UIDList
  return UIDList
end

function s_CSM_S_Friend:_RemoveDataUIDList(UIDList, MapFieldName, UIDListFieldName)
  if type(UIDList) ~= "table" then
    return false
  end
  local DataMap = self[MapFieldName]
  local RemovedUIDMap = {}
  local bChanged = false
  for _, UID in ipairs(UIDList) do
    if self:_IsValidUID(UID) and nil ~= DataMap[UID] then
      DataMap[UID] = nil
      RemovedUIDMap[UID] = true
      bChanged = true
    end
  end
  if not bChanged then
    return false
  end
  local NewUIDList = {}
  for _, UID in ipairs(self[UIDListFieldName]) do
    if not RemovedUIDMap[UID] then
      NewUIDList[#NewUIDList + 1] = UID
    end
  end
  self[UIDListFieldName] = NewUIDList
  return true
end

function s_CSM_S_Friend:_ApplyDataChanges(ChangedProtocolDataList, RemovedUIDList, DataClass, MapFieldName, UIDListFieldName)
  local bChanged = self:_RemoveDataUIDList(RemovedUIDList, MapFieldName, UIDListFieldName)
  local AppliedUIDList = {}
  local AppliedUIDMap = {}
  if type(ChangedProtocolDataList) ~= "table" then
    return bChanged, AppliedUIDList
  end
  local DataMap = self[MapFieldName]
  local UIDList = self[UIDListFieldName]
  for _, ProtocolData in ipairs(ChangedProtocolDataList) do
    local Data = self:_MakeDataFromSource(ProtocolData, DataClass)
    local UID = self:_GetDataUID(Data)
    if nil == UID then
      _SP.Logger.LogWarn("s_CSM_S_Friend:_ApplyDataChanges: Invalid data entry")
    else
      if nil == DataMap[UID] then
        UIDList[#UIDList + 1] = UID
      end
      DataMap[UID] = Data
      bChanged = true
      if not AppliedUIDMap[UID] then
        AppliedUIDMap[UID] = true
        AppliedUIDList[#AppliedUIDList + 1] = UID
      end
    end
  end
  return bChanged, AppliedUIDList
end

function s_CSM_S_Friend:_MakeConstDataList(DataMap, UIDList)
  local Result = {}
  for _, UID in ipairs(UIDList) do
    local Data = DataMap[UID]
    if nil ~= Data then
      Result[#Result + 1] = Data:Const()
    end
  end
  return _SP.SPUtil.MakeConst(Result)
end

function s_CSM_S_Friend:_MakeConstUIDList(UIDList)
  local Result = {}
  if type(UIDList) == "table" then
    local UIDMap = {}
    for _, UID in ipairs(UIDList) do
      if self:_IsValidUID(UID) and not UIDMap[UID] then
        UIDMap[UID] = true
        Result[#Result + 1] = UID
      end
    end
  end
  return _SP.SPUtil.MakeConst(Result)
end

function s_CSM_S_Friend:_RemoveApplications(UIDList)
  local bReceivedChanged = self:_RemoveDataUIDList(UIDList, "_ReceivedFriendApplyDataMap", "_ReceivedFriendApplyUIDList")
  local bSentChanged = self:_RemoveDataUIDList(UIDList, "_SentFriendApplyDataMap", "_SentFriendApplyUIDList")
  return bReceivedChanged, bSentChanged
end

function s_CSM_S_Friend:_PruneApplicationListConflicts(MapFieldName, UIDListFieldName)
  local DataMap = self[MapFieldName]
  local ConflictUIDList = {}
  for _, UID in ipairs(self[UIDListFieldName]) do
    if self._FriendDataMap[UID] ~= nil or nil ~= self._BlacklistDataMap[UID] or self:_IsCandidateInPSBlacklist(DataMap[UID]) then
      ConflictUIDList[#ConflictUIDList + 1] = UID
    end
  end
  return self:_RemoveDataUIDList(ConflictUIDList, MapFieldName, UIDListFieldName)
end

function s_CSM_S_Friend:_PruneApplicationConflicts()
  local bReceivedChanged = self:_PruneApplicationListConflicts("_ReceivedFriendApplyDataMap", "_ReceivedFriendApplyUIDList")
  local bSentChanged = self:_PruneApplicationListConflicts("_SentFriendApplyDataMap", "_SentFriendApplyUIDList")
  return bReceivedChanged, bSentChanged
end

function s_CSM_S_Friend:_ApplyFriendRelationshipExclusion(FriendUIDList)
  local bReceivedChanged, bSentChanged = self:_RemoveApplications(FriendUIDList)
  local bBlacklistChanged = self:_RemoveDataUIDList(FriendUIDList, "_BlacklistDataMap", "_BlacklistUIDList")
  local bRecommendedChanged = self:_RemoveDataUIDList(FriendUIDList, "_RecommendedFriendDataMap", "_RecommendedFriendUIDList")
  return bReceivedChanged, bSentChanged, bBlacklistChanged, bRecommendedChanged
end

function s_CSM_S_Friend:_ApplyBlacklistRelationshipExclusion(BlacklistUIDList)
  local bFriendChanged = self:_RemoveDataUIDList(BlacklistUIDList, "_FriendDataMap", "_FriendUIDList")
  local bReceivedChanged, bSentChanged = self:_RemoveApplications(BlacklistUIDList)
  local bSearchResultChanged = self:_RemoveDataUIDList(BlacklistUIDList, "_FriendSearchResultDataMap", "_FriendSearchResultUIDList")
  local bRecommendedChanged = self:_RemoveDataUIDList(BlacklistUIDList, "_RecommendedFriendDataMap", "_RecommendedFriendUIDList")
  return bFriendChanged, bReceivedChanged, bSentChanged, bSearchResultChanged, bRecommendedChanged
end

function s_CSM_S_Friend:_NormalizeFriendKeyword(Keyword)
  if type(Keyword) ~= "string" then
    return nil
  end
  return (string.gsub(Keyword, "%s", ""))
end

function s_CSM_S_Friend:_CalculateInputTextLength(InputText)
  local GetUtf8CharLength = _SP.SPUtil.GetUtf8CharLength
  local Length = 0
  local Index = 1
  while Index <= #InputText do
    local CharLength = GetUtf8CharLength(string.byte(InputText, Index))
    if type(CharLength) ~= "number" or CharLength < 1 or 0 ~= CharLength % 1 then
      _SP.Logger.LogWarn("s_CSM_S_Friend:_CalculateInputTextLength: Invalid UTF-8 char length = %s", tostring(CharLength))
      return nil
    end
    Length = Length + (CharLength > 1 and 2 or 1)
    Index = Index + CharLength
  end
  return Length
end

function s_CSM_S_Friend:_CheckValidFriendInputCharacters(InputText)
  local SensitiveWordModule = self._sensitive_word_module
  if nil == SensitiveWordModule then
    _SP.Logger.LogWarn("s_CSM_S_Friend:_CheckValidFriendInputCharacters: SensitiveWord module not found")
    return false
  end
  local CodePointRanges = SensitiveWordModule:GetValidCodePointRanges()
  if type(CodePointRanges) ~= "table" then
    _SP.Logger.LogWarn("s_CSM_S_Friend:_CheckValidFriendInputCharacters: Valid code point ranges not found")
    return false
  end
  local GetUtf8CharLength = _SP.SPUtil.GetUtf8CharLength
  local GetUtf8CodePoint = _SP.SPUtil.GetUtf8CodePoint
  local Index = 1
  while Index <= #InputText do
    local CharLength = GetUtf8CharLength(string.byte(InputText, Index))
    if type(CharLength) ~= "number" or CharLength < 1 or 0 ~= CharLength % 1 then
      _SP.Logger.LogWarn("s_CSM_S_Friend:_CheckValidFriendInputCharacters: Invalid UTF-8 char length = %s", tostring(CharLength))
      return false
    end
    local Utf8Char = string.sub(InputText, Index, Index + CharLength - 1)
    local CodePoint = GetUtf8CodePoint(Utf8Char)
    if type(CodePoint) ~= "number" then
      _SP.Logger.LogWarn("s_CSM_S_Friend:_CheckValidFriendInputCharacters: Invalid UTF-8 code point")
      return false
    end
    local bFound = false
    for _, CodePointRange in ipairs(CodePointRanges) do
      if CodePoint < CodePointRange[1] then
        break
      end
      if CodePoint <= CodePointRange[2] then
        bFound = true
        break
      end
    end
    if not bFound then
      _SP.Logger.LogWarn("s_CSM_S_Friend:_CheckValidFriendInputCharacters: Invalid char %s(%s)", Utf8Char, tostring(CodePoint))
      return false
    end
    Index = Index + CharLength
  end
  return true
end

function s_CSM_S_Friend:_RequestSearchFriendAfterSensitiveWordCheck(Keyword)
  if self._PendingRequestMap.Friend_SearchFriend ~= nil then
    _SP.Logger.LogWarn("s_CSM_S_Friend:Request_SearchFriend: Search request already pending")
    return
  end
  _SP.Logger.LogFormat("[FriendData] Request_SearchFriend: Keyword = %s", Keyword)
  self._SearchGeneration = self._SearchGeneration + 1
  self._SearchKeyword = Keyword
  self._SearchNextCursor = ""
  self._SearchPageIndex = -1
  self._SearchHasMore = false
  self._FriendSearchResultDataMap = {}
  self._FriendSearchResultUIDList = {}
  if not self:_SendSearchFriendPage(Keyword, "") then
    self:_CompleteOrphanFriendPendingWaiting("Friend_SearchFriend")
  end
end

function s_CSM_S_Friend:_SendSearchFriendPage(Keyword, Cursor)
  local Pending = self:_RegisterPendingRequest("Friend_SearchFriend", _SP.MsgInfo.MsgType.CS_FRIEND_SEARCH_REQ, {
    keyword = Keyword,
    cursor = Cursor or ""
  })
  if nil == Pending then
    return false
  end
  Pending.search_generation = self._SearchGeneration
  Pending.search_keyword = Keyword
  Pending.search_cursor = Cursor or ""
  return self:_SendPendingRequest(Pending)
end

function s_CSM_S_Friend:_OnSearchFriendSensitiveWordCheck(_, Keyword, bSensitiveWord)
  if bSensitiveWord then
    _SP.Logger.LogWarn("s_CSM_S_Friend:Request_SearchFriend: Keyword contains sensitive word")
    self:_ShowSensitiveWordToast()
    self:_CompleteOrphanFriendPendingWaiting("Friend_SearchFriend")
    return
  end
  self:_RequestSearchFriendAfterSensitiveWordCheck(Keyword)
end

function s_CSM_S_Friend:_CheckSearchFriendSensitiveWord(Keyword)
  if not _SP.NetWork:IsNetMode() then
    self:_RequestSearchFriendAfterSensitiveWordCheck(Keyword)
    return
  end
  if self._sensitive_word_module == nil then
    _SP.Logger.LogWarn("s_CSM_S_Friend:Request_SearchFriend: SensitiveWord module not found")
    self:_CompleteOrphanFriendPendingWaiting("Friend_SearchFriend")
    return
  end
  self._sensitive_word_module:CheckSensitiveWord(_SP.MsgEnum.FenceEventType.ENM_FENCE_EVENT_NAME, Keyword, self, self._OnSearchFriendSensitiveWordCheck)
end

function s_CSM_S_Friend:_RequestUpdateFriendRemarkNameAfterSensitiveWordCheck(UID, RemarkName)
  _SP.Logger.LogFormat("[FriendData] Request_UpdateFriendRemarkName: UID = %s, RemarkName = %s", tostring(UID), RemarkName)
  local Pending = self:_RegisterPendingRequest("Friend_UpdateRemarkName:" .. tostring(UID), _SP.MsgInfo.MsgType.CS_FRIEND_UPDATE_REMARK_NAME_REQ, {uid = UID, remark_name = RemarkName})
  if nil == Pending then
    return
  end
  self:_SendPendingRequest(Pending)
end

function s_CSM_S_Friend:_OnUpdateFriendRemarkNameSensitiveWordCheck(_, RemarkName, bSensitiveWord)
  local Request = self._PendingRemarkNameRequest
  if nil == Request or Request.RemarkName ~= RemarkName then
    _SP.Logger.LogWarn("s_CSM_S_Friend:Request_UpdateFriendRemarkName: Pending request not found")
    return
  end
  self._PendingRemarkNameRequest = nil
  if bSensitiveWord then
    _SP.Logger.LogWarn("s_CSM_S_Friend:Request_UpdateFriendRemarkName: RemarkName contains sensitive word")
    self:_ShowSensitiveWordToast()
    return
  end
  self:_RequestUpdateFriendRemarkNameAfterSensitiveWordCheck(Request.UID, Request.RemarkName)
end

function s_CSM_S_Friend:_CheckUpdateFriendRemarkNameSensitiveWord(UID, RemarkName)
  if not _SP.NetWork:IsNetMode() then
    self:_RequestUpdateFriendRemarkNameAfterSensitiveWordCheck(UID, RemarkName)
    return
  end
  if self._sensitive_word_module == nil then
    _SP.Logger.LogWarn("s_CSM_S_Friend:Request_UpdateFriendRemarkName: SensitiveWord module not found")
    self.OnUpdateFriendRemarkNameResult:Broadcast(UID, false)
    return
  end
  if nil ~= self._PendingRemarkNameRequest then
    _SP.Logger.LogWarn("s_CSM_S_Friend:Request_UpdateFriendRemarkName: SensitiveWord check already pending")
    return
  end
  self._PendingRemarkNameRequest = {UID = UID, RemarkName = RemarkName}
  self._sensitive_word_module:CheckSensitiveWord(_SP.MsgEnum.FenceEventType.ENM_FENCE_EVENT_NAME, RemarkName, self, self._OnUpdateFriendRemarkNameSensitiveWordCheck)
end

local function _PSNResultOK(Result)
  return nil == Result or true == Result or 0 == Result
end

local function _CopyPSNArray(Source)
  local Result = {}
  if type(Source) ~= "table" then
    return Result
  end
  for Index, Value in ipairs(Source) do
    Result[Index] = Value
  end
  return Result
end

local function _CopyPSNMap(Source)
  local Result = {}
  if type(Source) ~= "table" then
    return Result
  end
  for Key, Value in pairs(Source) do
    Result[Key] = Value
  end
  return Result
end

local function _MakePSNVisibleUIDList(UIDList, VisibleCount)
  local Result = {}
  for Index = 1, math.min(VisibleCount, #UIDList) do
    Result[Index] = UIDList[Index]
  end
  return Result
end

local function _GetPSNMockPageResult(ResultConfig, PageIndex)
  if nil == ResultConfig then
    return 0
  end
  if type(ResultConfig) ~= "table" then
    return ResultConfig
  end
  local Result = ResultConfig[PageIndex]
  if nil == Result then
    Result = ResultConfig.default
  end
  if nil == Result then
    return 0
  end
  return Result
end

local function _CopyPSNMockChannelUIDList(List)
  local Result = {}
  if type(List) ~= "table" then
    return Result
  end
  for _, ChannelUID in ipairs(List) do
    ChannelUID = tostring(ChannelUID or "")
    if "" ~= ChannelUID then
      Result[#Result + 1] = ChannelUID
    end
  end
  return Result
end

function s_CSM_S_Friend:_ToastPSErrorCode(Code)
  if type(Code) ~= "number" or self.ParentSubModule == nil then
    return
  end
  self.ParentSubModule:OnProtocolErrorCode(Code)
end

function s_CSM_S_Friend:_StartPSTimeoutTimer(Timer)
  if nil == Timer then
    return
  end
  local TimeoutSeconds = self._PSRequestTimeoutSeconds
  if type(TimeoutSeconds) ~= "number" or TimeoutSeconds <= 0 then
    TimeoutSeconds = 10
  end
  Timer:Reset()
  Timer:Start(false, TimeoutSeconds)
end

function s_CSM_S_Friend:_ResetPSTimeoutTimer(Timer)
  if nil == Timer then
    return
  end
  Timer:Reset()
end

function s_CSM_S_Friend:_ToastPSTimeout()
  local SubModuleConfig = self.ParentSubModule and self.ParentSubModule.SubModuleConfig
  local ToastID = SubModuleConfig and SubModuleConfig.PSRequestTimeoutToastID
  if type(ToastID) == "number" and ToastID > 0 then
    local PopupModule = self.ParentSubModule and self.ParentSubModule.PopupModule
    if nil ~= PopupModule then
      PopupModule:ShowToastWidgetByID(ToastID)
    end
    return
  end
  self:_ToastPSErrorCode(-10004)
end

function s_CSM_S_Friend:_AbandonPSFriendRound(Context, Stage, Result, bKeepWaiting)
  if nil == Context then
    return
  end
  self:_StopPSFriendRequest(Context.generation, Stage, Result, nil, bKeepWaiting)
end

function s_CSM_S_Friend:_OnPSFriendPlatformTimeout()
  local Context = self._PSFriendPageContext
  if nil == Context or Context.pending_stage ~= "platform" then
    return
  end
  _SP.Logger.LogError("[FriendData][PS][FriendList][PLATFORM_REQUEST] timeout generation=%s offset=%s timeout=%s", tostring(Context.generation), tostring(Context.current_offset), tostring(self._PSRequestTimeoutSeconds))
  self:_AbandonPSFriendRound(Context, "platform_timeout", -10004, false)
end

function s_CSM_S_Friend:_OnPSBlacklistPlatformTimeout()
  local Context = self._PSBlacklistPageContext
  if nil == Context or Context.pending_stage ~= "platform" then
    return
  end
  _SP.Logger.LogError("[FriendData][PS][Blacklist][PLATFORM_REQUEST] timeout generation=%s offset=%s timeout=%s", tostring(Context.generation), tostring(Context.current_offset), tostring(self._PSRequestTimeoutSeconds))
  self:_StopPSBlacklistRequest(Context.generation, "platform_timeout", -10004)
end

function s_CSM_S_Friend:_OnPSCommunicationRestrictionTimeout()
  if self._PSCommunicationRestrictionRequestId == nil then
    return
  end
  _SP.Logger.LogError("[FriendData][PS][SocialRestriction][PLATFORM_RESPONSE] timeout request=%s generation=%s timeout=%s", tostring(self._PSCommunicationRestrictionRequestId), tostring(self._PSCommunicationRestrictionGeneration), tostring(self._PSRequestTimeoutSeconds))
  self._PSCommunicationRestrictionGeneration = self._PSCommunicationRestrictionGeneration + 1
  self._PSCommunicationRestrictionRequestId = nil
  self._PSCommunicationRestrictionResponseReceived = true
  self:_ToastPSTimeout()
end

function s_CSM_S_Friend:_StopPSFriendRequest(Generation, Stage, Result, RequestId, bKeepWaiting)
  local Context = self._PSFriendPageContext
  if nil == Context or Context.generation ~= Generation then
    return
  end
  self._PSFriendPageContext = nil
  self._PSFriendDirty = true
  self._PSFriendSyncResetSent = false
  self:_CompletePendingRequest("Friend_PSFriendServerPage")
  self:_ResetPSTimeoutTimer(self._PSFriendTimeoutTimer)
  local LogFunc = "force_restart" == Stage and _SP.Logger.LogWarn or _SP.Logger.LogError
  LogFunc("[FriendData][PS][FriendList][STOP] generation=%s stage=%s result=%s request=%s dirty=true", tostring(Generation), tostring(Stage), tostring(Result), tostring(RequestId))
  if "platform_request_failed" == Stage or "platform_callback_failed" == Stage or "server_rsp_error" == Stage then
    self:_ToastPSErrorCode(Result)
  elseif "platform_timeout" == Stage then
    self:_ToastPSTimeout()
  end
  if true ~= bKeepWaiting then
    self:_CompleteOrphanFriendPendingWaiting("Friend_PSFriendList")
  end
end

function s_CSM_S_Friend:_AppendPSFriendChannelUIDs(Context, ChannelUIDList)
  local PageUIDList = {}
  local MaxCount = self:GetPSMaxFriendCount()
  for _, ChannelUID in ipairs(ChannelUIDList) do
    ChannelUID = tostring(ChannelUID or "")
    if "" ~= ChannelUID and not Context.channel_uid_set[ChannelUID] and MaxCount > #Context.channel_uid_list then
      Context.channel_uid_set[ChannelUID] = true
      Context.channel_uid_list[#Context.channel_uid_list + 1] = ChannelUID
      PageUIDList[#PageUIDList + 1] = ChannelUID
    end
  end
  return PageUIDList
end

function s_CSM_S_Friend:_AppendPSFriendData(Context, DataList)
  local DataClass = self.ParentSubModule.SubModuleConfig.FriendDataClass
  local AcceptedCount = 0
  for _, SourceData in ipairs(DataList) do
    local Data = self:_MakeDataFromSource(SourceData, DataClass)
    local UID = self:_GetDataUID(Data)
    if nil ~= UID and nil == Context.data_map[UID] then
      local PlatformData = Data.Profile and Data.Profile.PlatformData
      local ChannelUID = PlatformData and PlatformData.ChannelUID
      if (nil == ChannelUID or "" == ChannelUID) and type(SourceData) == "table" then
        ChannelUID = SourceData.channel_uid
        local ProfileData = SourceData.profile_data
        local SourcePlatformData = ProfileData and ProfileData.platform_data
        if nil ~= SourcePlatformData then
          ChannelUID = SourcePlatformData.channel_uid
        end
      end
      Context.data_map[UID] = Data
      Context.all_uid_list[#Context.all_uid_list + 1] = UID
      Context.channel_map[UID] = tostring(ChannelUID or "")
      AcceptedCount = AcceptedCount + 1
    end
  end
  return AcceptedCount
end

function s_CSM_S_Friend:_OnPSFriendPlatformApiResponse(Code, Json, RequestId)
  local Context = self._PSFriendPageContext
  if nil == Context or Context.pending_stage ~= "platform" or nil ~= Context.platform_request_id and Context.platform_request_id ~= RequestId then
    return
  end
  local Data, _, DecodeError = json.decode(type(Json) == "string" and Json or "")
  if 0 ~= Code or nil ~= DecodeError or type(Data) ~= "table" or "table" ~= type(Data.friends) then
    self:_OnPSFriendPlatformPage(Context.generation, 0 ~= Code and Code or -10002, nil, -1, RequestId)
    return
  end
  local TotalItemCount = tonumber(Data.totalItemCount)
  if nil == TotalItemCount then
    TotalItemCount = #Data.friends < Context.current_limit and Context.current_offset + #Data.friends or self:GetPSMaxFriendCount()
  end
  self:_OnPSFriendPlatformPage(Context.generation, 0, Data.friends, TotalItemCount, RequestId)
end

function s_CSM_S_Friend:_OnPSBlacklistPlatformApiResponse(Code, Json, RequestId)
  local Context = self._PSBlacklistPageContext
  if nil == Context or Context.pending_stage ~= "platform" or nil ~= Context.platform_request_id and Context.platform_request_id ~= RequestId then
    return
  end
  local Data, _, DecodeError = json.decode(type(Json) == "string" and Json or "")
  if 0 ~= Code or nil ~= DecodeError or type(Data) ~= "table" or "table" ~= type(Data.blocks) then
    self:_OnPSBlacklistPlatformPage(Context.generation, 0 ~= Code and Code or -10002, nil, -1, RequestId)
    return
  end
  local TotalItemCount = tonumber(Data.totalItemCount)
  if nil == TotalItemCount then
    TotalItemCount = #Data.blocks < Context.current_limit and Context.current_offset + #Data.blocks or self:GetPSMaxBlacklistCount()
  end
  self:_OnPSBlacklistPlatformPage(Context.generation, 0, Data.blocks, TotalItemCount, RequestId)
end

function s_CSM_S_Friend:_RequestPSFriendPlatformPage(Generation)
  local Context = self._PSFriendPageContext
  if nil == Context or Context.generation ~= Generation or nil ~= Context.pending_stage then
    return false
  end
  local RemainingCount = self:GetPSMaxFriendCount() - Context.platform_offset
  if RemainingCount <= 0 then
    Context.platform_finished = true
    return self:_CommitPSFriendDisplayPage(Generation)
  end
  local Limit = math.min(self:GetPSFriendRequestPageSize(), RemainingCount)
  Context.platform_page_index = Context.platform_page_index + 1
  Context.current_offset = Context.platform_offset
  Context.current_limit = Limit
  Context.pending_stage = "platform"
  _SP.Logger.LogFormat("[FriendData][PS][FriendList][PLATFORM_REQUEST] generation=%s page=%s offset=%s limit=%s display=%s target=%s", tostring(Generation), tostring(Context.platform_page_index), tostring(Context.current_offset), tostring(Limit), tostring(#Context.all_uid_list), tostring(Context.target_visible_count))
  self:_StartPSTimeoutTimer(self._PSFriendTimeoutTimer)
  local Result = _GetPSNMockPageResult(self._MockPSFriendPlatformResults, Context.platform_page_index)
  local PageUIDList = {}
  local SourceList = self._MockServerPSFriendChannelUIDList or {}
  if _PSNResultOK(Result) then
    local EndIndex = math.min(Context.current_offset + Limit, #SourceList)
    for Index = Context.current_offset + 1, EndIndex do
      PageUIDList[#PageUIDList + 1] = SourceList[Index]
    end
  end
  self:_OnPSFriendPlatformPage(Generation, Result, PageUIDList, #SourceList, string.format("mock-friend-%d", Context.platform_page_index))
  return true
end

function s_CSM_S_Friend:_OnPSFriendPlatformPage(Generation, Result, ChannelUIDList, TotalItemCount, RequestId)
  local Context = self._PSFriendPageContext
  if nil == Context or Context.generation ~= Generation or Context.pending_stage ~= "platform" then
    return
  end
  Context.pending_stage = nil
  self:_ResetPSTimeoutTimer(self._PSFriendTimeoutTimer)
  TotalItemCount = math.floor(tonumber(TotalItemCount) or -1)
  if not _PSNResultOK(Result) or type(ChannelUIDList) ~= "table" or TotalItemCount < 0 then
    self:_StopPSFriendRequest(Generation, "platform_callback_failed", Result, RequestId)
    return
  end
  local RawCount = #ChannelUIDList
  Context.platform_total_count = TotalItemCount
  Context.current_page_finished = TotalItemCount <= Context.current_offset + RawCount or Context.current_offset + Context.current_limit >= self:GetPSMaxFriendCount()
  local PageUIDList = self:_AppendPSFriendChannelUIDs(Context, ChannelUIDList)
  _SP.Logger.LogFormat("[FriendData][PS][FriendList][PLATFORM_RESPONSE] generation=%s page=%s request_id=%s result=%s offset=%s limit=%s raw=%s unique=%s total=%s finished=%s", tostring(Generation), tostring(Context.platform_page_index), tostring(RequestId), tostring(Result), tostring(Context.current_offset), tostring(Context.current_limit), tostring(RawCount), tostring(#PageUIDList), tostring(TotalItemCount), tostring(Context.current_page_finished))
  self:_RequestPSFriendServerPage(Generation, PageUIDList)
end

function s_CSM_S_Friend:_RequestPSFriendServerPage(Generation, ChannelUIDList)
  local Context = self._PSFriendPageContext
  if nil == Context or Context.generation ~= Generation or nil ~= Context.pending_stage then
    return false
  end
  Context.server_page_index = Context.platform_page_index
  Context.pending_stage = "server"
  _SP.Logger.LogFormat("[FriendData][PS][FriendList][SERVER_REQUEST] generation=%s page=%s count=%s mock=true", tostring(Generation), tostring(Context.server_page_index), tostring(#ChannelUIDList))
  local DataList = {}
  for _, ChannelUID in ipairs(ChannelUIDList) do
    local Data = self._MockServerPSFriendDataMap and self._MockServerPSFriendDataMap[ChannelUID]
    if nil ~= Data then
      DataList[#DataList + 1] = Data
    end
  end
  local Result = _GetPSNMockPageResult(self._MockPSFriendServerResults, Context.server_page_index)
  self:_OnPSFriendServerPage(Generation, Result, DataList)
  return true
end

function s_CSM_S_Friend:_OnPSFriendServerPage(Generation, Result, DataList)
  local Context = self._PSFriendPageContext
  if nil == Context or Context.generation ~= Generation or Context.pending_stage ~= "server" then
    return
  end
  Context.pending_stage = nil
  local bSuccess = _PSNResultOK(Result) and type(DataList) == "table"
  local AcceptedCount = 0
  if bSuccess then
    AcceptedCount = self:_AppendPSFriendData(Context, DataList)
  end
  _SP.Logger.LogFormat("[FriendData][PS][FriendList][SERVER_RESPONSE] generation=%s page=%s result=%s op=%s request_op=%s returned=%s accepted=%s cached=%s target=%s", tostring(Generation), tostring(Context.server_page_index), tostring(Result), tostring(Context.server_response_op), tostring(Context.server_request_op), tostring(type(DataList) == "table" and #DataList or 0), tostring(AcceptedCount), tostring(#Context.all_uid_list), tostring(Context.target_visible_count))
  if not bSuccess then
    self:_StopPSFriendRequest(Generation, "server_rsp_error", Result)
    return
  end
  Context.platform_offset = Context.current_offset + Context.current_limit
  Context.platform_finished = Context.current_page_finished
  local bDisplayReady = #Context.all_uid_list >= Context.target_visible_count
  if bDisplayReady or Context.platform_finished then
    self:_CommitPSFriendDisplayPage(Generation)
  else
    self:_RequestPSFriendPlatformPage(Generation)
  end
end

function s_CSM_S_Friend:_CommitPSFriendDisplayPage(Generation)
  local Context = self._PSFriendPageContext
  if nil == Context or Context.generation ~= Generation then
    return false
  end
  local VisibleCount = math.min(Context.target_visible_count, #Context.all_uid_list)
  self._PSFriendDataMap = Context.data_map
  self._PSFriendAllUIDList = Context.all_uid_list
  self._PSFriendUIDList = _MakePSNVisibleUIDList(Context.all_uid_list, VisibleCount)
  self._PSFriendChannelUIDMap = Context.channel_map
  self._PSFriendChannelUIDList = Context.channel_uid_list
  self._PSFriendChannelUIDSet = Context.channel_uid_set
  self._PSFriendVisibleCount = VisibleCount
  self._PSFriendPlatformOffset = Context.platform_offset
  self._PSFriendPlatformTotalCount = Context.platform_total_count
  self._PSFriendPlatformFinished = Context.platform_finished
  self._PSFriendPlatformPageIndex = Context.platform_page_index
  self._PSFriendReady = true
  self._PSFriendDirty = self._PSFriendChangeVersion ~= Context.change_version
  self._PSFriendPageContext = nil
  self:_ResetPSTimeoutTimer(self._PSFriendTimeoutTimer)
  _SP.Logger.LogFormat("[FriendData][PS][FriendList][COMMIT] generation=%s visible=%s cached=%s next_offset=%s total=%s source_finished=%s dirty=%s", tostring(Generation), tostring(VisibleCount), tostring(#Context.all_uid_list), tostring(Context.platform_offset), tostring(Context.platform_total_count), tostring(Context.platform_finished), tostring(self._PSFriendDirty))
  self.OnPSFriendListChanged:Broadcast()
  self:_CompleteOrphanFriendPendingWaiting("Friend_PSFriendList")
  return true
end

function s_CSM_S_Friend:_StartPSFriendRequest(bRefresh)
  if self._PSFriendPageContext ~= nil then
    return false
  end
  if bRefresh then
    self._PSFriendSyncResetSent = false
  end
  self._RequestGeneration = (self._RequestGeneration or 0) + 1
  local Generation = self._RequestGeneration
  local CurrentVisibleCount = bRefresh and 0 or self._PSFriendVisibleCount
  self._PSFriendPageContext = {
    generation = Generation,
    pending_stage = nil,
    platform_page_index = bRefresh and 0 or self._PSFriendPlatformPageIndex,
    server_page_index = 0,
    platform_offset = bRefresh and 0 or self._PSFriendPlatformOffset,
    platform_total_count = bRefresh and 0 or self._PSFriendPlatformTotalCount,
    platform_finished = not bRefresh and self._PSFriendPlatformFinished == true,
    data_map = bRefresh and {} or _CopyPSNMap(self._PSFriendDataMap),
    all_uid_list = bRefresh and {} or _CopyPSNArray(self._PSFriendAllUIDList),
    channel_map = bRefresh and {} or _CopyPSNMap(self._PSFriendChannelUIDMap),
    channel_uid_list = bRefresh and {} or _CopyPSNArray(self._PSFriendChannelUIDList),
    channel_uid_set = bRefresh and {} or _CopyPSNMap(self._PSFriendChannelUIDSet),
    target_visible_count = CurrentVisibleCount + self:GetPSFriendDisplayPageSize(),
    change_version = self._PSFriendChangeVersion
  }
  if #self._PSFriendPageContext.all_uid_list >= self._PSFriendPageContext.target_visible_count or self._PSFriendPageContext.platform_finished then
    _SP.Logger.LogFormat("[FriendData][PS][FriendList][COMMIT] generation=%s cached=%s target=%s platform_finished=%s", tostring(Generation), tostring(#self._PSFriendPageContext.all_uid_list), tostring(self._PSFriendPageContext.target_visible_count), tostring(self._PSFriendPageContext.platform_finished))
    return self:_CommitPSFriendDisplayPage(Generation)
  end
  return self:_RequestPSFriendPlatformPage(Generation)
end

local function _CollectProfileTableIDList(TableName)
  local IDList = {}
  local TableType = _SP.DataManager.DBConfig.TableType[TableName]
  local ConfigTable = nil ~= TableType and _SP.DataManager:GetTable(TableType) or nil
  if nil == ConfigTable then
    return IDList
  end
  for TableKey, Row in pairs(ConfigTable) do
    IDList[#IDList + 1] = Row.ID or TableKey
  end
  return IDList
end

local function _RandomProfileTableID(IDList, DefaultValue)
  if nil == IDList or 0 == #IDList then
    return DefaultValue
  end
  return IDList[math.random(1, #IDList)]
end

function s_CSM_S_Friend:_EnsureDefaultPSNMockData()
  if self._MockPSNDefaultLoaded then
    return
  end
  local HeadIconIDList = _CollectProfileTableIDList("P_HeadIconTable")
  local HeadFrameIDList = _CollectProfileTableIDList("P_HeadFrameTable")
  local TitleIDList = _CollectProfileTableIDList("P_TitleTable")
  local DecorationIDList = _CollectProfileTableIDList("P_ProfileDecorationTable")
  local FriendChannelUIDList, BlacklistChannelUIDList = {}, {}
  local FriendDataMap, BlacklistDataMap = {}, {}
  for Index = 1, 230 do
    local GameUID = Index <= 3 and 900100 + Index or 910000 + Index
    local ChannelUID = tostring(GameUID * 10000)
    FriendChannelUIDList[#FriendChannelUIDList + 1] = ChannelUID
    if Index <= 3 or 0 == Index % 7 then
      FriendDataMap[ChannelUID] = {
        profile_data = {
          uid = GameUID,
          name = string.format("Mio%02d", Index),
          name_code = 1000 + Index,
          level = 10 + Index,
          head_icon_id = _RandomProfileTableID(HeadIconIDList, 0),
          head_frame_id = _RandomProfileTableID(HeadFrameIDList, 0),
          title_id = _RandomProfileTableID(TitleIDList, 0),
          decoration_id = _RandomProfileTableID(DecorationIDList, 0),
          platform_data = {
            plat_id = 4,
            channel_name = "PSN",
            channel_uid = ChannelUID,
            channel_username = string.format("mio%02d", Index)
          }
        },
        is_online = 0 == Index % 2
      }
    end
  end
  for Index = 1, 305 do
    local GameUID = Index <= 3 and 900100 + Index or 920000 + Index
    local ChannelUID = tostring(GameUID * 10000)
    BlacklistChannelUIDList[#BlacklistChannelUIDList + 1] = ChannelUID
    if Index <= 3 or Index <= 80 and 0 == Index % 4 or Index >= 201 and Index <= 205 or Index >= 301 then
      BlacklistDataMap[ChannelUID] = {
        profile_data = {
          uid = GameUID,
          name = string.format("Rin%02d", Index),
          name_code = 2000 + Index,
          level = 20 + Index,
          head_icon_id = _RandomProfileTableID(HeadIconIDList, 0),
          head_frame_id = _RandomProfileTableID(HeadFrameIDList, 0),
          title_id = _RandomProfileTableID(TitleIDList, 0),
          decoration_id = _RandomProfileTableID(DecorationIDList, 0),
          platform_data = {
            plat_id = 4,
            channel_name = "PSN",
            channel_uid = ChannelUID,
            channel_username = string.format("rin%02d", Index)
          }
        },
        is_online = false
      }
    end
  end
  local PSNFriendTest = {
    {
      910401,
      "HiddenProfile06",
      2,
      4001,
      40
    },
    {
      910402,
      "FriendOnly05",
      1,
      4002,
      40
    }
  }
  for _, Item in ipairs(PSNFriendTest) do
    local ChannelUID = tostring(Item[1] * 10000)
    FriendChannelUIDList[#FriendChannelUIDList + 1] = ChannelUID
    FriendDataMap[ChannelUID] = {
      profile_data = self:_BuildPSNVisibilityProfile(Item[1], Item[2], Item[3], Item[4], Item[5]),
      is_online = false
    }
  end
  local PSNBlacklistTest = {
    {
      920401,
      "HiddenProfile07",
      2,
      5001,
      50
    },
    {
      920402,
      "FriendOnly06",
      1,
      5002,
      50
    }
  }
  for _, Item in ipairs(PSNBlacklistTest) do
    local ChannelUID = tostring(Item[1] * 10000)
    BlacklistChannelUIDList[#BlacklistChannelUIDList + 1] = ChannelUID
    BlacklistDataMap[ChannelUID] = {
      profile_data = self:_BuildPSNVisibilityProfile(Item[1], Item[2], Item[3], Item[4], Item[5]),
      is_online = false
    }
  end
  self:SetMockPSNData(FriendChannelUIDList, BlacklistChannelUIDList, FriendDataMap, BlacklistDataMap)
  self._MockPSNDefaultLoaded = true
end

function s_CSM_S_Friend:_BuildPSNVisibilityProfile(UID, Name, Visibility, NameCode, Level)
  local ChannelUID = tostring(UID * 10000)
  return {
    uid = UID,
    name = Name,
    name_code = NameCode,
    level = Level,
    head_icon_id = 22200001,
    head_frame_id = 22010001,
    title_id = 22030001,
    decoration_id = 22020001,
    platform_data = {
      plat_id = 4,
      channel_name = "PSN",
      channel_uid = ChannelUID,
      channel_username = string.lower(Name)
    },
    profile_visibility = Visibility
  }
end

function s_CSM_S_Friend:Request_PSFriendList(bForceRefresh)
  _SP.Logger.LogFormat("[FriendData][PS][FriendList][REQUEST] bForceRefresh=%s ready=%s dirty=%s", tostring(bForceRefresh), tostring(self._PSFriendReady), tostring(self._PSFriendDirty))
  self:_EnsureDefaultPSNMockData()
  local Context = self._PSFriendPageContext
  if nil ~= Context then
    if true == bForceRefresh then
      self:_AbandonPSFriendRound(Context, "force_restart", nil, true)
    else
      return false
    end
  end
  if not self._PSFriendReady or self._PSFriendDirty then
    return self:_StartPSFriendRequest(true)
  end
  if self._PSFriendVisibleCount >= #self._PSFriendAllUIDList and self._PSFriendPlatformFinished then
    self:_CompleteOrphanFriendPendingWaiting("Friend_PSFriendList")
    return false
  end
  return self:_StartPSFriendRequest(false)
end

function s_CSM_S_Friend:_StopPSBlacklistRequest(Generation, Stage, Result, RequestId)
  local Context = self._PSBlacklistPageContext
  if nil == Context or Context.generation ~= Generation then
    return
  end
  self._PSBlacklistPageContext = nil
  self._PSBlacklistDirty = true
  self._PSBlacklistSyncResetSent = false
  self:_CompletePendingRequest("Friend_PSBlacklistServerPage")
  self:_ResetPSTimeoutTimer(self._PSBlacklistTimeoutTimer)
  local LogFunc = "force_restart" == Stage and _SP.Logger.LogWarn or _SP.Logger.LogError
  LogFunc("[FriendData][PS][Blacklist][STOP] generation=%s stage=%s result=%s request=%s dirty=true", tostring(Generation), tostring(Stage), tostring(Result), tostring(RequestId))
  if "platform_request_failed" == Stage or "platform_callback_failed" == Stage or "server_rsp_error" == Stage then
    self:_ToastPSErrorCode(Result)
  elseif "platform_timeout" == Stage then
    self:_ToastPSTimeout()
  end
  if "force_restart" ~= Stage then
    self:_TryStartPSBlacklistRefreshAfterRound(Context)
  end
end

function s_CSM_S_Friend:_TryStartPSBlacklistRefreshAfterRound(Context)
  if nil == Context or self._PSListSyncOnBlacklistChanged ~= true or self._PSBlacklistChangeVersion == Context.change_version or nil ~= self._PSBlacklistPageContext then
    return false
  end
  return self:_StartPSBlacklistRefresh()
end

function s_CSM_S_Friend:_AppendPSBlacklistChannelUIDs(Context, ChannelUIDList)
  local PageUIDList = {}
  local MaxCount = self:GetPSMaxBlacklistCount()
  for _, ChannelUID in ipairs(ChannelUIDList) do
    ChannelUID = tostring(ChannelUID or "")
    if "" ~= ChannelUID and not Context.channel_uid_set[ChannelUID] and MaxCount > #Context.channel_uid_list then
      Context.channel_uid_set[ChannelUID] = true
      Context.channel_uid_list[#Context.channel_uid_list + 1] = ChannelUID
      PageUIDList[#PageUIDList + 1] = ChannelUID
    end
  end
  return PageUIDList
end

function s_CSM_S_Friend:_AppendPSBlacklistData(Context, DataList)
  local DataClass = self.ParentSubModule.SubModuleConfig.BlacklistDataClass
  local AcceptedCount = 0
  for _, SourceData in ipairs(DataList) do
    local Data = self:_MakeDataFromSource(SourceData, DataClass)
    local UID = self:_GetDataUID(Data)
    if nil ~= UID and nil == Context.data_map[UID] then
      local PlatformData = Data.Profile and Data.Profile.PlatformData
      local ChannelUID = PlatformData and PlatformData.ChannelUID
      if (nil == ChannelUID or "" == ChannelUID) and type(SourceData) == "table" then
        ChannelUID = SourceData.channel_uid
        local ProfileData = SourceData.profile_data
        local SourcePlatformData = ProfileData and ProfileData.platform_data
        if nil ~= SourcePlatformData then
          ChannelUID = SourcePlatformData.channel_uid
        end
      end
      Context.data_map[UID] = Data
      Context.all_uid_list[#Context.all_uid_list + 1] = UID
      Context.channel_map[UID] = tostring(ChannelUID or "")
      AcceptedCount = AcceptedCount + 1
    end
  end
  return AcceptedCount
end

function s_CSM_S_Friend:_RequestPSBlacklistPlatformPage(Generation)
  local Context = self._PSBlacklistPageContext
  if nil == Context or Context.generation ~= Generation or nil ~= Context.pending_stage then
    return false
  end
  local RemainingCount = self:GetPSMaxBlacklistCount() - Context.platform_offset
  if RemainingCount <= 0 then
    return self:_FinishPSBlacklistRefresh(Generation)
  end
  local Limit = math.min(self:GetPSBlacklistRequestPageSize(), RemainingCount)
  Context.platform_page_index = Context.platform_page_index + 1
  Context.current_offset = Context.platform_offset
  Context.current_limit = Limit
  Context.pending_stage = "platform"
  _SP.Logger.LogFormat("[FriendData][PS][Blacklist][PLATFORM_REQUEST] generation=%s page=%s offset=%s limit=%s", tostring(Generation), tostring(Context.platform_page_index), tostring(Context.current_offset), tostring(Limit))
  self:_StartPSTimeoutTimer(self._PSBlacklistTimeoutTimer)
  local Result = _GetPSNMockPageResult(self._MockPSBlacklistPlatformResults, Context.platform_page_index)
  local PageUIDList = {}
  local SourceList = self._MockServerPSBlacklistChannelUIDList or {}
  if _PSNResultOK(Result) then
    local EndIndex = math.min(Context.current_offset + Limit, #SourceList)
    for Index = Context.current_offset + 1, EndIndex do
      PageUIDList[#PageUIDList + 1] = SourceList[Index]
    end
  end
  self:_OnPSBlacklistPlatformPage(Generation, Result, PageUIDList, #SourceList, string.format("mock-blacklist-%d", Context.platform_page_index))
  return true
end

function s_CSM_S_Friend:_OnPSBlacklistPlatformPage(Generation, Result, ChannelUIDList, TotalItemCount, RequestId)
  local Context = self._PSBlacklistPageContext
  if nil == Context or Context.generation ~= Generation or Context.pending_stage ~= "platform" then
    return
  end
  Context.pending_stage = nil
  self:_ResetPSTimeoutTimer(self._PSBlacklistTimeoutTimer)
  TotalItemCount = math.floor(tonumber(TotalItemCount) or -1)
  if not _PSNResultOK(Result) or type(ChannelUIDList) ~= "table" or TotalItemCount < 0 then
    self:_StopPSBlacklistRequest(Generation, "platform_callback_failed", Result, RequestId)
    return
  end
  local RawCount = #ChannelUIDList
  Context.platform_total_count = TotalItemCount
  Context.current_page_finished = TotalItemCount <= Context.current_offset + RawCount or Context.current_offset + Context.current_limit >= self:GetPSMaxBlacklistCount()
  local PageUIDList = self:_AppendPSBlacklistChannelUIDs(Context, ChannelUIDList)
  _SP.Logger.LogFormat("[FriendData][PS][Blacklist][PLATFORM_RESPONSE] generation=%s page=%s request_id=%s result=%s offset=%s limit=%s raw=%s unique=%s total=%s finished=%s", tostring(Generation), tostring(Context.platform_page_index), tostring(RequestId), tostring(Result), tostring(Context.current_offset), tostring(Context.current_limit), tostring(RawCount), tostring(#PageUIDList), tostring(TotalItemCount), tostring(Context.current_page_finished))
  self:_RequestPSBlacklistServerPage(Generation, PageUIDList)
end

function s_CSM_S_Friend:_RequestPSBlacklistServerPage(Generation, ChannelUIDList)
  local Context = self._PSBlacklistPageContext
  if nil == Context or Context.generation ~= Generation or nil ~= Context.pending_stage then
    return false
  end
  Context.server_page_index = Context.platform_page_index
  Context.pending_stage = "server"
  _SP.Logger.LogFormat("[FriendData][PS][Blacklist][SERVER_REQUEST] generation=%s page=%s count=%s mock=true", tostring(Generation), tostring(Context.server_page_index), tostring(#ChannelUIDList))
  local DataList = {}
  for _, ChannelUID in ipairs(ChannelUIDList) do
    local Data = self._MockServerPSBlacklistDataMap and self._MockServerPSBlacklistDataMap[ChannelUID]
    if nil ~= Data then
      DataList[#DataList + 1] = Data
    end
  end
  local Result = _GetPSNMockPageResult(self._MockPSBlacklistServerResults, Context.server_page_index)
  self:_OnPSBlacklistServerPage(Generation, Result, DataList)
  return true
end

function s_CSM_S_Friend:_OnPSBlacklistServerPage(Generation, Result, DataList)
  local Context = self._PSBlacklistPageContext
  if nil == Context or Context.generation ~= Generation or Context.pending_stage ~= "server" then
    return
  end
  Context.pending_stage = nil
  local bSuccess = _PSNResultOK(Result) and type(DataList) == "table"
  local AcceptedCount = 0
  if bSuccess then
    AcceptedCount = self:_AppendPSBlacklistData(Context, DataList)
  else
    Context.has_server_error = true
    Context.server_error_result = Context.server_error_result or Result
  end
  Context.platform_offset = Context.current_offset + Context.current_limit
  local LogFunc = bSuccess and _SP.Logger.LogFormat or _SP.Logger.LogError
  LogFunc("[FriendData][PS][Blacklist][SERVER_RESPONSE] generation=%s page=%s result=%s op=%s request_op=%s returned=%s accepted=%s cached=%s next_offset=%s source_finished=%s page_error=%s round_error=%s", tostring(Generation), tostring(Context.server_page_index), tostring(Result), tostring(Context.server_response_op), tostring(Context.server_request_op), tostring(type(DataList) == "table" and #DataList or 0), tostring(AcceptedCount), tostring(#Context.all_uid_list), tostring(Context.platform_offset), tostring(Context.current_page_finished), tostring(not bSuccess), tostring(Context.has_server_error))
  if Context.current_page_finished then
    self:_FinishPSBlacklistRefresh(Generation)
  else
    self:_RequestPSBlacklistPlatformPage(Generation)
  end
end

function s_CSM_S_Friend:_FinishPSBlacklistRefresh(Generation)
  local Context = self._PSBlacklistPageContext
  if nil == Context or Context.generation ~= Generation then
    return false
  end
  if Context.has_server_error then
    self._PSBlacklistPageContext = nil
    self._PSBlacklistDirty = true
    self:_ResetPSTimeoutTimer(self._PSBlacklistTimeoutTimer)
    _SP.Logger.LogError("[FriendData][PS][Blacklist][FINISH] generation=%s committed=false raw=%s cached=%s dirty=true reason=server_error", tostring(Generation), tostring(#Context.channel_uid_list), tostring(#Context.all_uid_list))
    self:_ToastPSErrorCode(Context.server_error_result)
    self:_TryStartPSBlacklistRefreshAfterRound(Context)
    return false
  end
  local VisibleCount = math.min(self:GetPSBlacklistDisplayPageSize(), #Context.all_uid_list)
  self._PSBlacklistDataMap = Context.data_map
  self._PSBlacklistAllUIDList = Context.all_uid_list
  self._PSBlacklistUIDList = _MakePSNVisibleUIDList(Context.all_uid_list, VisibleCount)
  self._PSBlacklistChannelUIDMap = Context.channel_map
  self._PSBlacklistChannelUIDList = Context.channel_uid_list
  self._PSBlacklistChannelUIDSet = Context.channel_uid_set
  self._PSBlacklistVisibleCount = VisibleCount
  self._PSBlacklistReady = true
  self._PSBlacklistDirty = self._PSBlacklistChangeVersion ~= Context.change_version
  self._PSBlacklistPageContext = nil
  self:_ResetPSTimeoutTimer(self._PSBlacklistTimeoutTimer)
  _SP.Logger.LogFormat("[FriendData][PS][Blacklist][FINISH] generation=%s committed=true raw=%s cached=%s visible=%s total=%s dirty=%s", tostring(Generation), tostring(#Context.channel_uid_list), tostring(#Context.all_uid_list), tostring(VisibleCount), tostring(Context.platform_total_count), tostring(self._PSBlacklistDirty))
  self.OnPSBlacklistChanged:Broadcast()
  self:_PrunePSFriendsByBlacklist()
  local bSearchChanged, bRecommendedChanged = self:_PruneCandidatesByPSBlacklist()
  local bReceivedApplyChanged, bSentApplyChanged = self:_PruneApplicationConflicts()
  if bSearchChanged then
    self.OnFriendSearchResultChanged:Broadcast()
  end
  if bRecommendedChanged then
    self.OnRecommendedFriendListChanged:Broadcast()
  end
  if bReceivedApplyChanged then
    self.OnReceivedFriendApplyListChanged:Broadcast()
  end
  if bSentApplyChanged then
    self.OnSentFriendApplyListChanged:Broadcast()
  end
  self:_TryStartPSBlacklistRefreshAfterRound(Context)
  return true
end

function s_CSM_S_Friend:_StartPSBlacklistRefresh()
  if self._PSBlacklistPageContext ~= nil then
    return false
  end
  self._PSBlacklistSyncResetSent = false
  self._RequestGeneration = (self._RequestGeneration or 0) + 1
  local Generation = self._RequestGeneration
  self._PSBlacklistPageContext = {
    generation = Generation,
    pending_stage = nil,
    platform_page_index = 0,
    server_page_index = 0,
    platform_offset = 0,
    platform_total_count = 0,
    has_server_error = false,
    server_error_result = nil,
    data_map = {},
    all_uid_list = {},
    channel_map = {},
    channel_uid_list = {},
    channel_uid_set = {},
    change_version = self._PSBlacklistChangeVersion
  }
  return self:_RequestPSBlacklistPlatformPage(Generation)
end

function s_CSM_S_Friend:Request_PSBlacklist(bForceRefresh)
  self:_EnsureDefaultPSNMockData()
  local Context = self._PSBlacklistPageContext
  if nil ~= Context then
    if true == bForceRefresh then
      self:_StopPSBlacklistRequest(Context.generation, "force_restart", nil, nil)
    else
      return false
    end
  end
  if not self._PSBlacklistReady or self._PSBlacklistDirty then
    return self:_StartPSBlacklistRefresh()
  end
  if self._PSBlacklistVisibleCount >= #self._PSBlacklistAllUIDList then
    return false
  end
  self._PSBlacklistVisibleCount = math.min(self._PSBlacklistVisibleCount + self:GetPSBlacklistDisplayPageSize(), #self._PSBlacklistAllUIDList)
  self._PSBlacklistUIDList = _MakePSNVisibleUIDList(self._PSBlacklistAllUIDList, self._PSBlacklistVisibleCount)
  _SP.Logger.LogFormat("[FriendData][PS][Blacklist][DISPLAY] visible=%s cached=%s", tostring(self._PSBlacklistVisibleCount), tostring(#self._PSBlacklistAllUIDList))
  self.OnPSBlacklistChanged:Broadcast()
  return true
end

function s_CSM_S_Friend:GetPSFriendList()
  return self:_MakeConstDataList(self._PSFriendDataMap, self._PSFriendUIDList)
end

function s_CSM_S_Friend:GetPSBlacklist()
  return self:_MakeConstDataList(self._PSBlacklistDataMap, self._PSBlacklistUIDList)
end

function s_CSM_S_Friend:IsPSFriendListReady()
  return self._PSFriendReady == true
end

function s_CSM_S_Friend:IsPSBlacklistReady()
  return self._PSBlacklistReady == true
end

function s_CSM_S_Friend:IsPSFriendListDirty()
  return self._PSFriendDirty == true
end

function s_CSM_S_Friend:GetPSFriendListHasMore()
  if self._PSFriendPageContext ~= nil then
    return true
  end
  if not self._PSFriendReady or self._PSFriendDirty then
    return true
  end
  if self._PSFriendVisibleCount < #self._PSFriendAllUIDList then
    return true
  end
  return self._PSFriendPlatformFinished ~= true
end

function s_CSM_S_Friend:IsPSFriendListRequestPending()
  return self._PSFriendPageContext ~= nil
end

function s_CSM_S_Friend:IsPSBlacklistDirty()
  return self._PSBlacklistDirty == true
end

function s_CSM_S_Friend:_IsCandidateInPSBlacklist(Data)
  local Profile = type(Data) == "table" and Data.Profile or nil
  if type(Profile) ~= "table" then
    return false
  end
  local UID = Profile.UID
  if nil ~= UID and nil ~= self._PSBlacklistDataMap[UID] then
    return true
  end
  local PlatformData = Profile.PlatformData
  local ChannelUID = type(PlatformData) == "table" and PlatformData.ChannelUID or nil
  if type(ChannelUID) == "string" and "" ~= ChannelUID and self._PSBlacklistChannelUIDSet[ChannelUID] == true then
    return true
  end
  return false
end

function s_CSM_S_Friend:_CollectPSBlacklistedCandidateUIDs(MapFieldName, UIDListFieldName)
  local Result = {}
  local DataMap = self[MapFieldName]
  for _, UID in ipairs(self[UIDListFieldName]) do
    if self:_IsCandidateInPSBlacklist(DataMap[UID]) then
      Result[#Result + 1] = UID
    end
  end
  return Result
end

function s_CSM_S_Friend:_PruneCandidatesByPSBlacklist()
  local bSearchChanged = self:_RemoveDataUIDList(self:_CollectPSBlacklistedCandidateUIDs("_FriendSearchResultDataMap", "_FriendSearchResultUIDList"), "_FriendSearchResultDataMap", "_FriendSearchResultUIDList")
  local bRecommendedChanged = self:_RemoveDataUIDList(self:_CollectPSBlacklistedCandidateUIDs("_RecommendedFriendDataMap", "_RecommendedFriendUIDList"), "_RecommendedFriendDataMap", "_RecommendedFriendUIDList")
  return bSearchChanged, bRecommendedChanged
end

function s_CSM_S_Friend:_PrunePSFriendsByBlacklist()
  local Removed = {}
  local RemovedVisibleCount = 0
  local VisibleUIDMap = {}
  for _, UID in ipairs(self._PSFriendUIDList) do
    VisibleUIDMap[UID] = true
  end
  for _, UID in ipairs(self._PSFriendAllUIDList) do
    local ChannelUID = self._PSFriendChannelUIDMap[UID]
    if "" ~= ChannelUID and self._PSBlacklistChannelUIDSet[ChannelUID] then
      Removed[UID] = true
      if VisibleUIDMap[UID] then
        RemovedVisibleCount = RemovedVisibleCount + 1
      end
    end
  end
  if next(Removed) == nil then
    return
  end
  local NewList, NewMap, NewChannelMap = {}, {}, {}
  for _, UID in ipairs(self._PSFriendAllUIDList) do
    if not Removed[UID] then
      NewList[#NewList + 1] = UID
      NewMap[UID] = self._PSFriendDataMap[UID]
      NewChannelMap[UID] = self._PSFriendChannelUIDMap[UID]
    end
  end
  self._PSFriendAllUIDList = NewList
  self._PSFriendDataMap = NewMap
  self._PSFriendChannelUIDMap = NewChannelMap
  self._PSFriendVisibleCount = math.max(self._PSFriendVisibleCount - RemovedVisibleCount, 0)
  self._PSFriendUIDList = _MakePSNVisibleUIDList(NewList, self._PSFriendVisibleCount)
  self.OnPSFriendListChanged:Broadcast()
end

function s_CSM_S_Friend:IsInPSBlacklist(UID)
  if type(UID) == "number" then
    return self._PSBlacklistDataMap[UID] ~= nil
  end
  if type(UID) == "string" then
    return "" ~= UID and self._PSBlacklistChannelUIDSet[UID] == true
  end
  return false
end

function s_CSM_S_Friend:SetPSListSyncOnBlacklistChanged(bEnabled)
  if type(bEnabled) ~= "boolean" then
    _SP.Logger.LogError("s_CSM_S_Friend:SetPSListSyncOnBlacklistChanged: invalid value = %s", tostring(bEnabled))
    return false
  end
  self._PSListSyncOnBlacklistChanged = bEnabled
  _SP.Logger.LogFormat("[FriendData][PS][Blacklist][GM] PSListSyncOnBlacklistChanged override=%s", tostring(bEnabled))
  return true
end

function s_CSM_S_Friend:GetPSListSyncOnBlacklistChanged()
  return self._PSListSyncOnBlacklistChanged == true
end

function s_CSM_S_Friend:_NotifyPSFriendChanged()
  self._PSFriendChangeVersion = self._PSFriendChangeVersion + 1
  self._PSFriendDirty = true
  _SP.Logger.LogFormat("[FriendData][PS][FriendList][PLATFORM_NOTIFY] dirty=true version=%s", tostring(self._PSFriendChangeVersion))
end

function s_CSM_S_Friend:_NotifyPSBlacklistChanged()
  self._PSBlacklistChangeVersion = self._PSBlacklistChangeVersion + 1
  self._PSFriendChangeVersion = self._PSFriendChangeVersion + 1
  self._PSBlacklistDirty = true
  self._PSFriendDirty = true
  _SP.Logger.LogFormat("[FriendData][PS][Blacklist][PLATFORM_NOTIFY] blacklist_dirty=true friend_dirty=true version=%s", tostring(self._PSBlacklistChangeVersion))
  if self._PSListSyncOnBlacklistChanged then
    self:_StartPSBlacklistRefresh()
  end
end

function s_CSM_S_Friend:_OnPSCommunicationRestrictionResponse(Status, bRestricted, ErrorCode, RequestId, Generation)
  if Generation ~= self._PSCommunicationRestrictionGeneration or self._PSCommunicationRestrictionRequestId ~= nil and RequestId ~= self._PSCommunicationRestrictionRequestId then
    _SP.Logger.LogWarn("[FriendData][PS][SocialRestriction][PLATFORM_RESPONSE] ignore stale request=%s generation=%s current=%s", tostring(RequestId), tostring(Generation), tostring(self._PSCommunicationRestrictionGeneration))
    return
  end
  self._PSCommunicationRestrictionRequestId = nil
  self._PSCommunicationRestrictionResponseReceived = true
  self:_ResetPSTimeoutTimer(self._PSRestrictionTimeoutTimer)
  _SP.Logger.LogFormat("[FriendData][PS][SocialRestriction][PLATFORM_RESPONSE] request=%s status=%s error=%s restricted=%s", tostring(RequestId), tostring(Status), tostring(ErrorCode), tostring(bRestricted))
  if 0 ~= Status or 0 ~= ErrorCode or type(bRestricted) ~= "boolean" then
    _SP.Logger.LogError("[FriendData][PS][SocialRestriction][PLATFORM_RESPONSE] query failed; keep current state and skip server update")
    local ErrorToastCode = -10002
    if type(ErrorCode) == "number" and 0 ~= ErrorCode then
      ErrorToastCode = ErrorCode
    elseif type(Status) == "number" and 0 ~= Status then
      ErrorToastCode = Status
    end
    self:_ToastPSErrorCode(ErrorToastCode)
    return
  end
  self:ApplyPSCommunicationRestrictedState(bRestricted)
  local bAccepted = self:Request_SetPSCommunicationRestricted(bRestricted)
  _SP.Logger.LogFormat("[FriendData][PS][SocialRestriction][SERVER_REQUEST] update setting restricted=%s accepted=%s", tostring(bRestricted), tostring(bAccepted))
end

function s_CSM_S_Friend:Request_PSCommunicationRestrictionStatus(bShowRestrictionDialog)
  return false
end

function s_CSM_S_Friend:_InitializePSPlatformSocial()
end

function s_CSM_S_Friend:RegisterOnPSFriendListChangedDelegate(LuaObject, Callback, ...)
  return self.OnPSFriendListChanged:Register(LuaObject, Callback, ...)
end

function s_CSM_S_Friend:UnRegisterOnPSFriendListChangedDelegate(BindID)
  self.OnPSFriendListChanged:UnRegister(BindID)
end

function s_CSM_S_Friend:RegisterOnPSBlacklistChangedDelegate(LuaObject, Callback, ...)
  return self.OnPSBlacklistChanged:Register(LuaObject, Callback, ...)
end

function s_CSM_S_Friend:UnRegisterOnPSBlacklistChangedDelegate(BindID)
  self.OnPSBlacklistChanged:UnRegister(BindID)
end

function s_CSM_S_Friend:SetMockPSNData(FriendChannelUIDList, BlacklistChannelUIDList, FriendDataMap, BlacklistDataMap, FriendResult, BlacklistResult, Options)
  self._PSFriendPageContext = nil
  self._PSBlacklistPageContext = nil
  self._PSFriendDataMap = {}
  self._PSFriendUIDList = {}
  self._PSFriendAllUIDList = {}
  self._PSFriendChannelUIDList = {}
  self._PSFriendChannelUIDSet = {}
  self._PSFriendChannelUIDMap = {}
  self._PSFriendVisibleCount = 0
  self._PSFriendPlatformOffset = 0
  self._PSFriendPlatformTotalCount = 0
  self._PSFriendPlatformFinished = false
  self._PSFriendPlatformPageIndex = 0
  self._PSFriendChangeVersion = 0
  self._PSBlacklistDataMap = {}
  self._PSBlacklistUIDList = {}
  self._PSBlacklistAllUIDList = {}
  self._PSBlacklistChannelUIDList = {}
  self._PSBlacklistChannelUIDSet = {}
  self._PSBlacklistChannelUIDMap = {}
  self._PSBlacklistVisibleCount = 0
  self._PSBlacklistChangeVersion = 0
  self._PSFriendReady = false
  self._PSBlacklistReady = false
  self._PSFriendDirty = false
  self._PSBlacklistDirty = false
  self._MockServerPSFriendChannelUIDList = _CopyPSNMockChannelUIDList(FriendChannelUIDList)
  self._MockServerPSBlacklistChannelUIDList = _CopyPSNMockChannelUIDList(BlacklistChannelUIDList)
  self._MockServerPSFriendDataMap = FriendDataMap
  self._MockServerPSBlacklistDataMap = BlacklistDataMap
  Options = type(Options) == "table" and Options or {}
  self._MockPSFriendPlatformResults = Options.FriendPlatformResults
  if nil == self._MockPSFriendPlatformResults then
    self._MockPSFriendPlatformResults = FriendResult
  end
  if nil == self._MockPSFriendPlatformResults then
    self._MockPSFriendPlatformResults = 0
  end
  self._MockPSFriendServerResults = Options.FriendServerResults
  if nil == self._MockPSFriendServerResults then
    self._MockPSFriendServerResults = FriendResult
  end
  if nil == self._MockPSFriendServerResults then
    self._MockPSFriendServerResults = 0
  end
  self._MockPSBlacklistPlatformResults = Options.BlacklistPlatformResults
  if nil == self._MockPSBlacklistPlatformResults then
    self._MockPSBlacklistPlatformResults = BlacklistResult
  end
  if nil == self._MockPSBlacklistPlatformResults then
    self._MockPSBlacklistPlatformResults = 0
  end
  self._MockPSBlacklistServerResults = Options.BlacklistServerResults
  if nil == self._MockPSBlacklistServerResults then
    self._MockPSBlacklistServerResults = BlacklistResult
  end
  if nil == self._MockPSBlacklistServerResults then
    self._MockPSBlacklistServerResults = 0
  end
  self._MockPSNDefaultLoaded = true
  return true
end

function s_CSM_S_Friend:Mock_LoadDefaultPSNData()
  self:_EnsureDefaultPSNMockData()
  return true
end

function s_CSM_S_Friend:NotifyMockPSNChanged(Kind)
  if "friend" ~= Kind and "blacklist" ~= Kind then
    return false
  end
  self:_EnsureDefaultPSNMockData()
  if "friend" == Kind then
    self:_NotifyPSFriendChanged()
  else
    self:_NotifyPSBlacklistChanged()
  end
  return true
end

function s_CSM_S_Friend:IsPSCrossPlayRestricted()
  return false
end

function s_CSM_S_Friend:IsPSCommunicationRestricted()
  return false
end

function s_CSM_S_Friend:ApplyPSCommunicationRestrictedState(bRestricted)
  if type(bRestricted) ~= "boolean" then
    _SP.Logger.LogError("s_CSM_S_Friend:ApplyPSCommunicationRestrictedState: invalid value = %s", tostring(bRestricted))
    return false
  end
  if self._PSCommunicationRestricted == bRestricted then
    return true
  end
  self._PSCommunicationRestricted = bRestricted
  _SP.Logger.LogFormat("[FriendData][Setting][PS_COMMUNICATION_RESTRICTED_CHANGED] restricted=%s broadcast=true", tostring(bRestricted))
  self.OnPSCommunicationRestrictedChanged:Broadcast(bRestricted)
  return true
end

function s_CSM_S_Friend:ApplyPSCrossPlayRestrictedSetting(bRestricted)
  bRestricted = bRestricted or false
  if self._PSCrossPlayRestricted == bRestricted then
    return true
  end
  self._PSCrossPlayRestricted = bRestricted
  _SP.Logger.LogFormat("[FriendData][Setting][PS_CROSS_PLAY_RESTRICTED_CHANGED] restricted=%s broadcast=true", tostring(bRestricted))
  self.OnPSCrossPlayRestrictedChanged:Broadcast(bRestricted)
  return true
end

function s_CSM_S_Friend:_GetFriendSettingType(Name)
  local EnumTable = _SP.MsgEnum and _SP.MsgEnum.EnmFriendSettingType
  if type(EnumTable) ~= "table" then
    return nil
  end
  return EnumTable[Name] or EnumTable["ENM_" .. Name] or EnumTable[string.gsub(Name, "^FRIEND_SETTING_", "")]
end

function s_CSM_S_Friend:GetFriendSettingValue(SettingType)
  if type(SettingType) ~= "number" then
    return nil
  end
  return self._FriendSettingValueMap[SettingType]
end

function s_CSM_S_Friend:GetFriendSettingList()
  local Result = {}
  for SettingType, Value in pairs(self._FriendSettingValueMap) do
    Result[#Result + 1] = {setting_type = SettingType, value = Value}
  end
  table.sort(Result, function(A, B)
    return A.setting_type < B.setting_type
  end)
  return _SP.SPUtil.MakeConst(Result)
end

function s_CSM_S_Friend:GetPSCrossPlayRestrictedSettingType()
  return self:_GetFriendSettingType("FRIEND_SETTING_PS_CROSS_PLAY_RESTRICTED")
end

function s_CSM_S_Friend:GetPSCommunicationRestrictedSettingType()
  return self:_GetFriendSettingType("FRIEND_SETTING_PS_COMMUNICATION_RESTRICTED")
end

function s_CSM_S_Friend:_ApplyFriendSettingData(SettingData)
  if type(SettingData) ~= "table" or type(SettingData.setting_type) ~= "number" or "number" ~= type(SettingData.value) then
    return false
  end
  local SettingType = SettingData.setting_type
  local Value = SettingData.value
  self._FriendSettingValueMap[SettingType] = Value
  if SettingType == self:GetPSCrossPlayRestrictedSettingType() then
    self:ApplyPSCrossPlayRestrictedSetting(0 ~= Value)
  elseif SettingType == self:GetPSCommunicationRestrictedSettingType() then
    self:ApplyPSCommunicationRestrictedState(0 ~= Value)
  elseif SettingType == self:_GetFriendSettingType("FRIEND_SETTING_RECV_SYS_RECOMMEND") and 0 == Value then
    self:_ClearRecommendedFriendList()
  end
  self.OnFriendSettingsChanged:Broadcast(SettingType, Value)
  return true
end

function s_CSM_S_Friend:_ClearRecommendedFriendList()
  if 0 == #self._RecommendedFriendUIDList then
    return
  end
  self._RecommendedFriendDataMap = {}
  self._RecommendedFriendUIDList = {}
  self.OnRecommendedFriendListChanged:Broadcast()
end

function s_CSM_S_Friend:IsPSProfile(ProfileData)
  if type(ProfileData) ~= "table" or "table" ~= type(ProfileData.PlatformData) then
    return false
  end
  local PlatformData = ProfileData.PlatformData
  return string.lower(tostring(PlatformData.ChannelName or "")) == "psn"
end

function s_CSM_S_Friend:_IsInGameFriendVisible(FriendData)
  local bRestricted = self:IsPSCrossPlayRestricted()
  if not bRestricted then
    return true
  end
  local Profile = nil ~= FriendData and FriendData.Profile or nil
  local PlatformData = type(Profile) == "table" and Profile.PlatformData or nil
  local bPSProfile = self:IsPSProfile(Profile)
  if not bPSProfile then
    _SP.Logger.LogFormat("[FriendData][PS][CrossPlay][FRIEND_FILTER] restricted=true visible=false uid=%s plat_id=%s channel=%s channel_uid=%s", tostring(type(Profile) == "table" and Profile.UID or nil), tostring(type(PlatformData) == "table" and PlatformData.PlatID or nil), tostring(type(PlatformData) == "table" and PlatformData.ChannelName or nil), tostring(type(PlatformData) == "table" and PlatformData.ChannelUID or nil))
  end
  return nil ~= FriendData and bPSProfile
end

function s_CSM_S_Friend:_IsInGameBlacklistVisible(BlacklistData)
  if not self:IsPSCrossPlayRestricted() then
    return true
  end
  return nil ~= BlacklistData and self:IsPSProfile(BlacklistData.Profile)
end

function s_CSM_S_Friend:GetInGameFriendList()
  local Result = {}
  for _, UID in ipairs(self._FriendUIDList) do
    local FriendData = self._FriendDataMap[UID]
    if nil ~= FriendData and self:_IsInGameFriendVisible(FriendData) then
      Result[#Result + 1] = FriendData:Const()
    end
  end
  _SP.Logger.LogFormat("[FriendData][PS][CrossPlay][FRIEND_LIST_FILTER] restricted=%s raw_count=%s visible_count=%s hidden_count=%s", tostring(self:IsPSCrossPlayRestricted()), tostring(#self._FriendUIDList), tostring(#Result), tostring(math.max(#self._FriendUIDList - #Result, 0)))
  return _SP.SPUtil.MakeConst(Result)
end

function s_CSM_S_Friend:GetFriendRelationCount()
  return #self._FriendUIDList
end

function s_CSM_S_Friend:GetInGameBlacklist()
  local Result = {}
  for _, UID in ipairs(self._BlacklistUIDList) do
    local BlacklistData = self._BlacklistDataMap[UID]
    if nil ~= BlacklistData and self:_IsInGameBlacklistVisible(BlacklistData) then
      Result[#Result + 1] = BlacklistData:Const()
    end
  end
  return _SP.SPUtil.MakeConst(Result)
end

function s_CSM_S_Friend:GetBlacklistRelationCount()
  return #self._BlacklistUIDList
end

function s_CSM_S_Friend:CanSendFriendApply(TargetData)
  if not self:IsPSCrossPlayRestricted() then
    return true
  end
  local ProfileData = TargetData
  if type(TargetData) == "table" and "table" == type(TargetData.Profile) then
    ProfileData = TargetData.Profile
  end
  return self:IsPSProfile(ProfileData)
end

function s_CSM_S_Friend:CanAddFriend()
  local SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.AddFriend
  return _SP.SystemFunctionController:IsSystemFunctionUnlock(SystemFunctionType) and _SP.SystemFunctionController:IsSystemFunctionEnable(SystemFunctionType)
end

function s_CSM_S_Friend:GetFriendList()
  _SP.Logger.LogFormat("[FriendData][PS][CrossPlay][FRIEND_LIST_RAW] restricted=%s count=%s", tostring(self:IsPSCrossPlayRestricted()), tostring(#self._FriendUIDList))
  return self:_MakeConstDataList(self._FriendDataMap, self._FriendUIDList)
end

function s_CSM_S_Friend:FilterFriendList(Keyword)
  local NormalizedKeyword = self:_NormalizeFriendKeyword(Keyword)
  if nil == NormalizedKeyword then
    return _SP.SPUtil.MakeConst({})
  end
  if "" == NormalizedKeyword then
    return self:GetInGameFriendList()
  end
  if not self:_CheckValidFriendInputCharacters(NormalizedKeyword) then
    return _SP.SPUtil.MakeConst({})
  end
  local KeywordLength = self:_CalculateInputTextLength(NormalizedKeyword)
  if nil == KeywordLength then
    return _SP.SPUtil.MakeConst({})
  end
  local MaxKeywordLength = self:GetFilterFriendKeywordLength()
  if KeywordLength > MaxKeywordLength then
    _SP.Logger.LogWarn("s_CSM_S_Friend:FilterFriendList: Keyword length exceeds limit, Length = %s, Limit = %s", tostring(KeywordLength), tostring(MaxKeywordLength))
    return _SP.SPUtil.MakeConst({})
  end
  NormalizedKeyword = string.lower(NormalizedKeyword)
  local Result = {}
  for _, UID in ipairs(self._FriendUIDList) do
    local Data = self._FriendDataMap[UID]
    if nil ~= Data and self:_IsInGameFriendVisible(Data) then
      local PlayerName = "string" == type(Data.Profile.Name) and Data.Profile.Name or ""
      local RemarkName = "string" == type(Data.RemarkName) and Data.RemarkName or ""
      if nil ~= string.find(string.lower(PlayerName), NormalizedKeyword, 1, true) or nil ~= string.find(string.lower(RemarkName), NormalizedKeyword, 1, true) then
        Result[#Result + 1] = Data:Const()
      end
    end
  end
  return _SP.SPUtil.MakeConst(Result)
end

function s_CSM_S_Friend:GetFriendData(UID)
  local Data = self._FriendDataMap[UID]
  return nil ~= Data and Data:Const() or nil
end

function s_CSM_S_Friend:GetCachedProfileVisibility(UID)
  if type(UID) ~= "number" then
    return nil
  end
  local Data = self._FriendDataMap[UID] or self._ReceivedFriendApplyDataMap[UID] or self._SentFriendApplyDataMap[UID] or self._BlacklistDataMap[UID] or self._FriendSearchResultDataMap[UID] or self._RecommendedFriendDataMap[UID] or self._PSFriendDataMap[UID] or self._PSBlacklistDataMap[UID]
  if nil ~= Data and nil ~= Data.Profile then
    return Data.Profile.ProfileVisibility
  end
  return nil
end

function s_CSM_S_Friend:CanViewProfile(UID, Visibility)
  local EnumProfile = _SP.MsgEnum and _SP.MsgEnum.EnmProfileVisibility
  if nil == EnumProfile then
    return true
  end
  if Visibility == EnumProfile.PROFILE_VISIBILITY_NONE then
    return false
  end
  if Visibility == EnumProfile.PROFILE_VISIBILITY_FRIENDS_ONLY then
    if not self:IsFriendListReady() then
      return true
    end
    return nil ~= self._FriendDataMap[UID]
  end
  return true
end

function s_CSM_S_Friend:GetReceivedFriendApplyList()
  return self:_MakeConstDataList(self._ReceivedFriendApplyDataMap, self._ReceivedFriendApplyUIDList)
end

function s_CSM_S_Friend:GetSentFriendApplyList()
  return self:_MakeConstDataList(self._SentFriendApplyDataMap, self._SentFriendApplyUIDList)
end

function s_CSM_S_Friend:HasSentFriendApply(UID)
  return self._SentFriendApplyDataMap[UID] ~= nil
end

function s_CSM_S_Friend:GetBlacklist()
  return self:_MakeConstDataList(self._BlacklistDataMap, self._BlacklistUIDList)
end

function s_CSM_S_Friend:GetFriendSearchResultList()
  return self:_MakeConstDataList(self._FriendSearchResultDataMap, self._FriendSearchResultUIDList)
end

function s_CSM_S_Friend:GetRecommendedFriendList()
  return self:_MakeConstDataList(self._RecommendedFriendDataMap, self._RecommendedFriendUIDList)
end

function s_CSM_S_Friend:IsFriendListReady()
  return self.bFriendListReady
end

function s_CSM_S_Friend:_ReadFriendConstConfig(Key, DefaultValue)
  local TableType = _SP.DataManager.DBConfig.TableType.P_FriendConstConfig
  local RawValue = _SP.DataManager:GetTablePairValue(TableType, Key)
  local Value = tonumber(RawValue)
  if nil == Value or Value ~= math.floor(Value) then
    _SP.Logger.LogError("s_CSM_S_Friend:_ReadFriendConstConfig: Invalid P_FriendConstConfig value, Key = %s, Value = %s, Default = %s", tostring(Key), tostring(RawValue), tostring(DefaultValue))
    return DefaultValue
  end
  return Value
end

function s_CSM_S_Friend:_ReadPositiveFriendConfig(Key, DefaultValue)
  local Value = self:_ReadFriendConstConfig(Key, DefaultValue)
  if nil == Value or Value <= 0 then
    _SP.Logger.LogError("s_CSM_S_Friend:_ReadPositiveFriendConfig: Invalid value, Key = %s, Value = %s, Default = %s", tostring(Key), tostring(Value), tostring(DefaultValue))
    return DefaultValue
  end
  return Value
end

function s_CSM_S_Friend:GetPSMaxFriendCount()
  return self._PSMaxFriendCount or 2000
end

function s_CSM_S_Friend:GetPSMaxBlacklistCount()
  return self._PSMaxBlacklistCount or 2000
end

function s_CSM_S_Friend:GetPSFriendRequestPageSize()
  return self._PSFriendRequestPageSize or 100
end

function s_CSM_S_Friend:GetPSFriendDisplayPageSize()
  return self._PSFriendDisplayPageSize or 20
end

function s_CSM_S_Friend:GetPSBlacklistRequestPageSize()
  return self._PSBlacklistRequestPageSize or 100
end

function s_CSM_S_Friend:GetPSBlacklistDisplayPageSize()
  return self._PSBlacklistDisplayPageSize or 20
end

function s_CSM_S_Friend:GetPSListSyncOnBlacklistChanged()
  return self._PSListSyncOnBlacklistChanged == true
end

function s_CSM_S_Friend:GetMaxFriendCount()
  return self._MaxFriendCount
end

function s_CSM_S_Friend:GetRemarkNameLength()
  return self._RemarkNameLength
end

function s_CSM_S_Friend:GetFilterFriendKeywordLength()
  return self._FilterFriendKeywordLength
end

function s_CSM_S_Friend:GetSearchFriendKeywordLength()
  return self._SearchFriendKeywordLength
end

function s_CSM_S_Friend:GetMaxFriendApplyCount()
  return self._MaxFriendApplyCount
end

function s_CSM_S_Friend:GetFriendApplyExpireDuration()
  return self._FriendApplyExpireDuration
end

function s_CSM_S_Friend:GetMaxBlacklistCount()
  return self._MaxBlacklistCount
end

function s_CSM_S_Friend:GetRecommendFriendCount()
  return self._RecommendFriendCount
end

function s_CSM_S_Friend:_GetRecommendCurrentTime()
  local GameTimeClockSystem = _SP.GameTimeClockSystem
  local CurrentTime
  if GameTimeClockSystem:IsServerTimeValid() then
    CurrentTime = GameTimeClockSystem:GetGameServerTimeInSeconds()
  else
    CurrentTime = GameTimeClockSystem:GetCurrentTimeInSeconds()
  end
  return tonumber(CurrentTime) or 0
end

function s_CSM_S_Friend:_GetListRequestCurrentTime()
  local GameTimeClockSystem = _SP.GameTimeClockSystem
  if GameTimeClockSystem:IsServerTimeValid() then
    local _, RawServerTime = GameTimeClockSystem:GetGameServerTimeInSeconds()
    if type(RawServerTime) == "number" and RawServerTime > 0 then
      return RawServerTime
    end
  end
  local CurrentTime = GameTimeClockSystem:GetCurrentTimeInSeconds()
  CurrentTime = tonumber(CurrentTime)
  if type(CurrentTime) ~= "number" or CurrentTime <= 0 then
    return nil
  end
  return CurrentTime
end

function s_CSM_S_Friend:_ShowSensitiveWordToast()
  local PopupModule = self.ParentSubModule and self.ParentSubModule.PopupModule
  if nil ~= PopupModule then
    PopupModule:ShowToastWidgetByID(self.ParentSubModule.SubModuleConfig.SensitiveWordToastID)
  else
    _SP.Logger.LogWarn("s_CSM_S_Friend:_ShowSensitiveWordToast: Popup module not found")
  end
end

function s_CSM_S_Friend:_ShowRemarkNameInvalidToast()
  local PopupModule = self.ParentSubModule and self.ParentSubModule.PopupModule
  if nil ~= PopupModule then
    PopupModule:ShowToastWidgetByID(self.ParentSubModule.SubModuleConfig.LocIDs.RemarkNameInvalidToast)
  else
    _SP.Logger.LogWarn("s_CSM_S_Friend:_ShowRemarkNameInvalidToast: Popup module not found")
  end
end

function s_CSM_S_Friend:GetRecommendRefreshCD()
  return self._RecommendRefreshCD
end

function s_CSM_S_Friend:GetRecommendRefreshRemaining()
  local RecommendRefreshCD = tonumber(self._RecommendRefreshCD) or 0
  if RecommendRefreshCD <= 0 or self._LastRecommendRequestTime == nil then
    return 0
  end
  local Remaining = RecommendRefreshCD - (self:_GetRecommendCurrentTime() - self._LastRecommendRequestTime)
  if Remaining <= 0 then
    return 0
  end
  return math.ceil(Remaining)
end

function s_CSM_S_Friend:GetRecommendRepeatCD()
  return self._RecommendRepeatCD
end

function s_CSM_S_Friend:_CheckReadOnlyListRequestCD(Key)
  if self._PendingRequestMap[Key] ~= nil then
    return true
  end
  local RepeatCD = tonumber(self._FriendListRequestRepeatCD) or 0
  if RepeatCD <= 0 then
    return true
  end
  local LastTime = self._LastListRequestTimeMap[Key]
  if nil == LastTime then
    return true
  end
  local Now = self:_GetListRequestCurrentTime()
  if nil == Now then
    return true
  end
  local Remaining = RepeatCD - (Now - LastTime)
  if Remaining <= 0 then
    return true
  end
  _SP.Logger.LogWarn("[FriendData] %s blocked by repeat CD, remaining = %s", tostring(Key), tostring(Remaining))
  self:_CompleteOrphanFriendPendingWaiting(Key)
  return false
end

function s_CSM_S_Friend:_RegisterPendingRequest(Key, MsgType, Payload)
  if self._PendingRequestMap[Key] ~= nil then
    return nil
  end
  self._RequestGeneration = self._RequestGeneration + 1
  local Pending = {
    key = Key,
    msg_type = MsgType,
    payload = Payload or {},
    generation = self._RequestGeneration,
    waiting_handle = self._PendingWaitingHandleMap[Key]
  }
  self._PendingRequestMap[Key] = Pending
  return Pending
end

function s_CSM_S_Friend:RegisterFriendPendingWaiting(Key, Handle)
  if type(Key) ~= "string" or nil == Handle then
    return false
  end
  self._PendingWaitingHandleMap[Key] = Handle
  local Pending = self._PendingRequestMap[Key]
  if nil ~= Pending then
    Pending.waiting_handle = Handle
  end
  return true
end

function s_CSM_S_Friend:UnregisterFriendPendingWaiting(Key, Handle)
  if type(Key) ~= "string" or nil == Handle then
    return false
  end
  if self._PendingWaitingHandleMap[Key] ~= Handle then
    return false
  end
  self._PendingWaitingHandleMap[Key] = nil
  local Pending = self._PendingRequestMap[Key]
  if nil ~= Pending and Pending.waiting_handle == Handle then
    Pending.waiting_handle = nil
  end
  return true
end

function s_CSM_S_Friend:IsFriendInitialRequestPending(Key)
  return self._PendingRequestMap[Key] ~= nil
end

function s_CSM_S_Friend:_CompletePendingRequest(Key, Generation)
  local Pending = self._PendingRequestMap[Key]
  if nil == Pending or nil ~= Generation and Pending.generation ~= Generation then
    return false
  end
  self._PendingRequestMap[Key] = nil
  self._PendingWaitingHandleMap[Key] = nil
  if nil ~= Pending.waiting_handle then
    Pending.waiting_handle:OnWaitingOver()
  end
  return true
end

function s_CSM_S_Friend:_CompleteOrphanFriendPendingWaiting(Key)
  if type(Key) ~= "string" or self._PendingRequestMap[Key] ~= nil then
    return
  end
  local Handle = self._PendingWaitingHandleMap[Key]
  if nil == Handle then
    return
  end
  self._PendingWaitingHandleMap[Key] = nil
  Handle:OnWaitingOver()
end

function s_CSM_S_Friend:_SendPendingRequest(Pending)
  if nil == Pending or nil == _SP.NetWork then
    return false
  end
  Pending.send_count = (Pending.send_count or 0) + 1
  local MsgName = type(Pending.msg_type) == "table" and Pending.msg_type.message or Pending.msg_type
  local MsgCmd = type(Pending.msg_type) == "table" and Pending.msg_type.cmd or nil
  if string.sub(tostring(Pending.key), 1, 14) == "Friend_Setting" then
    local SettingType = "table" == type(Pending.payload) and Pending.payload.setting_type or nil
    local Value = "table" == type(Pending.payload) and Pending.payload.value or nil
    _SP.Logger.LogFormat("[FriendData][Setting][SERVER_REQUEST] message=%s cmd=%s setting_type=%s value=%s generation=%s send_count=%s", tostring(MsgName), tostring(MsgCmd), tostring(SettingType), tostring(Value), tostring(Pending.generation), tostring(Pending.send_count))
  else
    _SP.Logger.LogFormat("[FriendData] SendAttempt: Key = %s, Msg = %s, Cmd = %s, Generation = %s, SendCount = %s", tostring(Pending.key), tostring(MsgName), tostring(MsgCmd), tostring(Pending.generation), tostring(Pending.send_count))
  end
  _SP.NetWork:SendPak(Pending.msg_type, Pending.payload, false)
  return true
end

function s_CSM_S_Friend:_OnEstablished()
  for _, Pending in pairs(self._PendingRequestMap) do
    self:_SendPendingRequest(Pending)
  end
  self:Request_FriendSettingList()
end

function s_CSM_S_Friend:GetFriendSearchPageIndex()
  return self._SearchPageIndex
end

function s_CSM_S_Friend:GetFriendSearchHasMore()
  return self._SearchHasMore == true
end

function s_CSM_S_Friend:GetFriendSearchPageSize()
  return 20
end

function s_CSM_S_Friend:GetAllowRecommend()
  return self._AllowRecommend == true
end

function s_CSM_S_Friend:CanReceiveFriendApply()
  local SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.FriendApplyUI
  return _SP.SystemFunctionController:IsSystemFunctionUnlock(SystemFunctionType) and _SP.SystemFunctionController:IsSystemFunctionEnable(SystemFunctionType)
end

function s_CSM_S_Friend:CanReceiveFriendRecommend()
  local SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.FriendRecommendSystem
  return _SP.SystemFunctionController:IsSystemFunctionUnlock(SystemFunctionType) and _SP.SystemFunctionController:IsSystemFunctionEnable(SystemFunctionType)
end

function s_CSM_S_Friend:GetProfileVisibility()
  local SettingType = self:_GetFriendSettingType("FRIEND_SETTING_PROFILE_VISIBILITY")
  if nil == SettingType then
    return 0
  end
  local Value = self:GetFriendSettingValue(SettingType)
  if nil == Value then
    return 0
  end
  return Value
end

function s_CSM_S_Friend:ApplyFriendSetting(SettingType, Value)
  if type(SettingType) ~= "number" or type(Value) ~= "number" then
    return false
  end
  return self:_ApplyFriendSettingData({setting_type = SettingType, value = Value})
end

function s_CSM_S_Friend:_ValidateRequestUID(RequestName, UID)
  if self:_IsValidUID(UID) then
    return true
  end
  _SP.Logger.LogWarn("s_CSM_S_Friend:%s: Invalid UID = %s", tostring(RequestName), tostring(UID))
  return false
end

function s_CSM_S_Friend:Request_FriendList()
  _SP.Logger.Log("[FriendData] Request_FriendList")
  if not self:_CheckReadOnlyListRequestCD("Friend_FriendList") then
    return
  end
  local Pending = self:_RegisterPendingRequest("Friend_FriendList", _SP.MsgInfo.MsgType.CS_FRIEND_LIST_REQ, {})
  if nil == Pending then
    return
  end
  local Now = self:_GetListRequestCurrentTime()
  if nil ~= Now then
    self._LastListRequestTimeMap.Friend_FriendList = Now
  end
  self:_SendPendingRequest(Pending)
end

function s_CSM_S_Friend:Request_ReceivedFriendApplyList()
  if not self:CanReceiveFriendApply() then
    self.ParentSubModule:ShowSystemFunctionDisableToast(_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.FriendApplyUI)
    _SP.Logger.LogWarn("s_CSM_S_Friend:Request_ReceivedFriendApplyList: friend apply disabled")
    self:_CompleteOrphanFriendPendingWaiting("Friend_ReceivedFriendApplyList")
    return
  end
  _SP.Logger.Log("[FriendData] Request_ReceivedFriendApplyList")
  if not self:_CheckReadOnlyListRequestCD("Friend_ReceivedFriendApplyList") then
    return
  end
  local Pending = self:_RegisterPendingRequest("Friend_ReceivedFriendApplyList", _SP.MsgInfo.MsgType.CS_FRIEND_RECEIVED_APPLY_LIST_REQ, {})
  if nil == Pending then
    return
  end
  local Now = self:_GetListRequestCurrentTime()
  if nil ~= Now then
    self._LastListRequestTimeMap.Friend_ReceivedFriendApplyList = Now
  end
  self:_SendPendingRequest(Pending)
end

function s_CSM_S_Friend:Request_SentFriendApplyList()
  _SP.Logger.Log("[FriendData] Request_SentFriendApplyList")
  local Pending = self:_RegisterPendingRequest("Friend_SentFriendApplyList", _SP.MsgInfo.MsgType.CS_FRIEND_SENT_APPLY_LIST_REQ, {})
  if nil == Pending then
    return
  end
  self:_SendPendingRequest(Pending)
end

function s_CSM_S_Friend:Request_Blacklist()
  _SP.Logger.Log("[FriendData] Request_Blacklist")
  if not self:_CheckReadOnlyListRequestCD("Friend_Blacklist") then
    return
  end
  local Pending = self:_RegisterPendingRequest("Friend_Blacklist", _SP.MsgInfo.MsgType.CS_FRIEND_BLACKLIST_REQ, {})
  if nil == Pending then
    return
  end
  local Now = self:_GetListRequestCurrentTime()
  if nil ~= Now then
    self._LastListRequestTimeMap.Friend_Blacklist = Now
  end
  self:_SendPendingRequest(Pending)
end

function s_CSM_S_Friend:Request_SearchFriend(Keyword)
  local NormalizedKeyword = self:_NormalizeFriendKeyword(Keyword)
  if nil == NormalizedKeyword or "" == NormalizedKeyword then
    _SP.Logger.LogWarn("s_CSM_S_Friend:Request_SearchFriend: Invalid Keyword")
    self:_CompleteOrphanFriendPendingWaiting("Friend_SearchFriend")
    return
  end
  if not self:_CheckValidFriendInputCharacters(NormalizedKeyword) then
    self:_CompleteOrphanFriendPendingWaiting("Friend_SearchFriend")
    return
  end
  local KeywordLength = self:_CalculateInputTextLength(NormalizedKeyword)
  if nil == KeywordLength then
    self:_CompleteOrphanFriendPendingWaiting("Friend_SearchFriend")
    return
  end
  local MaxKeywordLength = self:GetSearchFriendKeywordLength()
  if KeywordLength > MaxKeywordLength then
    _SP.Logger.LogWarn("s_CSM_S_Friend:Request_SearchFriend: Keyword length exceeds limit, Length = %s, Limit = %s", tostring(KeywordLength), tostring(MaxKeywordLength))
    self:_CompleteOrphanFriendPendingWaiting("Friend_SearchFriend")
    return
  end
  self:_CheckSearchFriendSensitiveWord(NormalizedKeyword)
end

function s_CSM_S_Friend:Request_NextSearchFriendPage()
  if self._SearchKeyword == nil or not self._SearchHasMore then
    return false
  end
  if nil ~= self._PendingRequestMap.Friend_SearchFriend then
    return false
  end
  return self:_SendSearchFriendPage(self._SearchKeyword, self._SearchNextCursor)
end

function s_CSM_S_Friend:Request_RecommendFriendList(bInitialRequest)
  if not self:CanReceiveFriendRecommend() then
    self.ParentSubModule:ShowSystemFunctionDisableToast(_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.FriendRecommendSystem)
    _SP.Logger.LogWarn("s_CSM_S_Friend:Request_RecommendFriendList: recommend disabled")
    self:_CompleteOrphanFriendPendingWaiting("Friend_RecommendFriendList")
    return
  end
  local bCountRefreshCD = true ~= bInitialRequest
  if bCountRefreshCD then
    local Remaining = self:GetRecommendRefreshRemaining()
    if Remaining > 0 then
      _SP.Logger.LogWarn("s_CSM_S_Friend:Request_RecommendFriendList blocked by cooldown, remaining = %s", tostring(Remaining))
      self:_CompleteOrphanFriendPendingWaiting("Friend_RecommendFriendList")
      return
    end
  end
  _SP.Logger.Log("[FriendData] Request_RecommendFriendList")
  local Pending = self:_RegisterPendingRequest("Friend_RecommendFriendList", _SP.MsgInfo.MsgType.CS_FRIEND_RECOMMEND_LIST_REQ, {})
  if nil == Pending then
    return
  end
  if bCountRefreshCD then
    self._LastRecommendRequestTime = self:_GetRecommendCurrentTime()
  end
  self:_SendPendingRequest(Pending)
end

function s_CSM_S_Friend:Request_ApplyFriend(UID)
  if not self:_ValidateRequestUID("Request_ApplyFriend", UID) then
    return
  end
  if not self:CanAddFriend() then
    _SP.Logger.LogWarn("s_CSM_S_Friend:Request_ApplyFriend: add friend disabled")
    return
  end
  _SP.Logger.LogFormat("[FriendData] Request_ApplyFriend: UID = %s", tostring(UID))
  local Pending = self:_RegisterPendingRequest("Friend_ApplyFriend:" .. tostring(UID), _SP.MsgInfo.MsgType.CS_FRIEND_APPLY_REQ, {uid = UID})
  if nil == Pending then
    return
  end
  self:_SendPendingRequest(Pending)
end

function s_CSM_S_Friend:Request_HandleFriendApply(UIDList, bAccept)
  if type(UIDList) ~= "table" or 0 == #UIDList then
    _SP.Logger.LogWarn("s_CSM_S_Friend:Request_HandleFriendApply: Invalid or empty UIDList")
    return
  end
  local UIDTextList = {}
  for _, UID in ipairs(UIDList) do
    if not self:_ValidateRequestUID("Request_HandleFriendApply", UID) then
      return
    end
    UIDTextList[#UIDTextList + 1] = tostring(UID)
  end
  if type(bAccept) ~= "boolean" then
    _SP.Logger.LogWarn("s_CSM_S_Friend:Request_HandleFriendApply: Invalid bAccept = %s", tostring(bAccept))
    return
  end
  if not self:CanAddFriend() then
    _SP.Logger.LogWarn("s_CSM_S_Friend:Request_HandleFriendApply: add friend disabled")
    return
  end
  _SP.Logger.LogFormat("[FriendData] Request_HandleFriendApply: UIDList = %s, bAccept = %s", table.concat(UIDTextList, ","), tostring(bAccept))
  local Pending = self:_RegisterPendingRequest("Friend_HandleFriendApply", _SP.MsgInfo.MsgType.CS_FRIEND_HANDLE_APPLY_REQ, {uid_list = UIDList, accept = bAccept})
  if nil == Pending then
    return
  end
  self:_SendPendingRequest(Pending)
end

function s_CSM_S_Friend:Request_RemoveFriend(UID)
  if not self:_ValidateRequestUID("Request_RemoveFriend", UID) then
    return
  end
  _SP.Logger.LogFormat("[FriendData] Request_RemoveFriend: UID = %s", tostring(UID))
  local Pending = self:_RegisterPendingRequest("Friend_RemoveFriend:" .. tostring(UID), _SP.MsgInfo.MsgType.CS_FRIEND_REMOVE_REQ, {uid = UID})
  if nil == Pending then
    return
  end
  self:_SendPendingRequest(Pending)
end

function s_CSM_S_Friend:Request_UpdateFriendRemarkName(UID, RemarkName)
  if not self:_ValidateRequestUID("Request_UpdateFriendRemarkName", UID) then
    self.OnUpdateFriendRemarkNameResult:Broadcast(0, false)
    return
  end
  local NormalizedRemarkName = self:_NormalizeFriendKeyword(RemarkName)
  if nil == NormalizedRemarkName then
    _SP.Logger.LogWarn("s_CSM_S_Friend:Request_UpdateFriendRemarkName: Invalid RemarkName")
    self:_ShowRemarkNameInvalidToast()
    self.OnUpdateFriendRemarkNameResult:Broadcast(UID, false)
    return
  end
  RemarkName = NormalizedRemarkName
  if not self:_CheckValidFriendInputCharacters(RemarkName) then
    self:_ShowRemarkNameInvalidToast()
    self.OnUpdateFriendRemarkNameResult:Broadcast(UID, false)
    return
  end
  local RemarkNameLength = self:_CalculateInputTextLength(RemarkName)
  if nil == RemarkNameLength then
    self:_ShowRemarkNameInvalidToast()
    self.OnUpdateFriendRemarkNameResult:Broadcast(UID, false)
    return
  end
  local MaxRemarkNameLength = self:GetRemarkNameLength()
  if RemarkNameLength > MaxRemarkNameLength then
    _SP.Logger.LogWarn("s_CSM_S_Friend:Request_UpdateFriendRemarkName: RemarkName length exceeds limit, Length = %s, Limit = %s", tostring(RemarkNameLength), tostring(MaxRemarkNameLength))
    self.OnUpdateFriendRemarkNameResult:Broadcast(UID, false)
    return
  end
  self:_CheckUpdateFriendRemarkNameSensitiveWord(UID, RemarkName)
end

function s_CSM_S_Friend:Request_AddToBlacklist(UID)
  if not self:_ValidateRequestUID("Request_AddToBlacklist", UID) then
    return
  end
  _SP.Logger.LogFormat("[FriendData] Request_AddToBlacklist: UID = %s", tostring(UID))
  local Pending = self:_RegisterPendingRequest("Friend_AddToBlacklist:" .. tostring(UID), _SP.MsgInfo.MsgType.CS_FRIEND_ADD_TO_BLACKLIST_REQ, {uid = UID})
  if nil == Pending then
    return
  end
  self:_SendPendingRequest(Pending)
end

function s_CSM_S_Friend:Request_RemoveFromBlacklist(UID)
  if not self:_ValidateRequestUID("Request_RemoveFromBlacklist", UID) then
    return
  end
  _SP.Logger.LogFormat("[FriendData] Request_RemoveFromBlacklist: UID = %s", tostring(UID))
  local Pending = self:_RegisterPendingRequest("Friend_RemoveFromBlacklist:" .. tostring(UID), _SP.MsgInfo.MsgType.CS_FRIEND_REMOVE_FROM_BLACKLIST_REQ, {uid = UID})
  if nil == Pending then
    return
  end
  self:_SendPendingRequest(Pending)
end

function s_CSM_S_Friend:Request_QueryFriendRelation(UIDList)
  if type(UIDList) ~= "table" or 0 == #UIDList then
    _SP.Logger.LogWarn("s_CSM_S_Friend:Request_QueryFriendRelation: Invalid UIDList")
    return false
  end
  local RequestUIDList = {}
  local UIDTextList = {}
  for _, UID in ipairs(UIDList) do
    if not self:_ValidateRequestUID("Request_QueryFriendRelation", UID) then
      return false
    end
    RequestUIDList[#RequestUIDList + 1] = UID
    UIDTextList[#UIDTextList + 1] = tostring(UID)
  end
  local Pending = self:_RegisterPendingRequest("Friend_QueryFriendRelation", _SP.MsgInfo.MsgType.CS_FRIEND_RELATION_QUERY_REQ, {uid_list = RequestUIDList})
  if nil == Pending then
    return false
  end
  Pending.query_uid_list = RequestUIDList
  _SP.Logger.LogFormat("[FriendData] Request_QueryFriendRelation: UIDList = %s", table.concat(UIDTextList, ","))
  self:_SendPendingRequest(Pending)
  return true
end

function s_CSM_S_Friend:Request_FriendSettingList()
  local MsgType = _SP.MsgInfo.MsgType.CS_FRIEND_SETTING_LIST_REQ
  if type(MsgType) ~= "table" then
    _SP.Logger.LogWarn("s_CSM_S_Friend:Request_FriendSettingList: setting protocol is unavailable")
    return false
  end
  local Pending = self:_RegisterPendingRequest("Friend_SettingList", MsgType, {})
  if nil == Pending then
    return false
  end
  self:_SendPendingRequest(Pending)
  return true
end

function s_CSM_S_Friend:Request_FriendSettingGet(SettingType)
  local MsgType = _SP.MsgInfo.MsgType.CS_FRIEND_SETTING_GET_REQ
  if type(MsgType) ~= "table" or type(SettingType) ~= "number" then
    return false
  end
  local Key = "Friend_SettingGet:" .. tostring(SettingType)
  local Pending = self:_RegisterPendingRequest(Key, MsgType, {setting_type = SettingType})
  if nil == Pending then
    return false
  end
  self:_SendPendingRequest(Pending)
  return true
end

function s_CSM_S_Friend:Request_FriendSettingUpdate(SettingType, Value)
  local MsgType = _SP.MsgInfo.MsgType.CS_FRIEND_UPDATE_SETTING_REQ
  if type(MsgType) ~= "table" or type(SettingType) ~= "number" or type(Value) ~= "number" or Value ~= math.floor(Value) then
    return false
  end
  local PSCrossPlaySettingType = self:GetPSCrossPlayRestrictedSettingType()
  local PSCommunicationSettingType = self:GetPSCommunicationRestrictedSettingType()
  if SettingType == PSCrossPlaySettingType or SettingType == PSCommunicationSettingType then
    _SP.Logger.LogWarn("[FriendData] Request_FriendSettingUpdate: reject PS-only setting on non-PS platform, setting_type=%s", tostring(SettingType))
    return false
  end
  local Key = "Friend_SettingUpdate:" .. tostring(SettingType)
  local Pending = self:_RegisterPendingRequest(Key, MsgType, {setting_type = SettingType, value = Value})
  if nil == Pending then
    return false
  end
  self:_SendPendingRequest(Pending)
  return true
end

function s_CSM_S_Friend:Request_SetPSCrossPlayRestrictedSetting(bRestricted)
  if type(bRestricted) ~= "boolean" then
    return false
  end
  _SP.Logger.LogWarn("[FriendData] Request_SetPSCrossPlayRestrictedSetting: reject PS-only setting on non-PS platform")
  return false
end

function s_CSM_S_Friend:Request_SetPSCommunicationRestricted(bRestricted)
  if type(bRestricted) ~= "boolean" then
    return false
  end
  _SP.Logger.LogWarn("[FriendData] Request_SetPSCommunicationRestricted: reject PS-only setting on non-PS platform")
  return false
end

function s_CSM_S_Friend:_IsResponseSuccess(CallbackName, msg)
  if type(msg) ~= "table" then
    _SP.Logger.LogError("s_CSM_S_Friend:%s: Invalid response", tostring(CallbackName))
    return false
  end
  if 0 ~= msg.result then
    _SP.Logger.LogWarn("s_CSM_S_Friend:%s: Failed, result = %s", tostring(CallbackName), tostring(msg.result))
    if type(msg.result) == "number" and self.ParentSubModule ~= nil then
      self.ParentSubModule:OnProtocolErrorCode(msg.result)
    end
    return false
  end
  return true
end

function s_CSM_S_Friend:_FinishResponsePending(Key, msg)
  local Pending = self._PendingRequestMap[Key]
  if nil == Pending then
    local Prefix = string.match(Key or "", "^(.-):")
    local ResponseUID = type(msg) == "table" and msg.uid or nil
    if nil ~= Prefix and self:_IsValidUID(ResponseUID) then
      for PendingKey, Candidate in pairs(self._PendingRequestMap) do
        local CandidateUID = "table" == type(Candidate.payload) and Candidate.payload.uid or nil
        if string.sub(PendingKey, 1, #Prefix) == Prefix and self:_IsValidUID(CandidateUID) and CandidateUID == ResponseUID then
          self:_CompletePendingRequest(PendingKey, Candidate.generation)
          Pending = Candidate
          break
        end
      end
    end
  end
  if nil == Pending then
    _SP.Logger.LogWarn("s_CSM_S_Friend: late or duplicate response, key = %s", tostring(Key))
    return nil
  end
  if self._PendingRequestMap[Key] ~= nil then
    self:_CompletePendingRequest(Key, Pending.generation)
  end
  return Pending
end

function s_CSM_S_Friend:_FinishFriendSettingPending(Prefix, SettingType, msg)
  if type(SettingType) == "number" then
    return self:_FinishResponsePending(Prefix .. ":" .. tostring(SettingType), msg)
  end
  for PendingKey, Pending in pairs(self._PendingRequestMap) do
    if string.sub(PendingKey, 1, #Prefix + 1) == Prefix .. ":" then
      self:_CompletePendingRequest(PendingKey, Pending.generation)
      return Pending
    end
  end
  _SP.Logger.LogWarn("s_CSM_S_Friend: late or duplicate response, key prefix = %s", tostring(Prefix))
  return nil
end

function s_CSM_S_Friend:_Response_PSFriendList(msg)
  self:_FinishResponsePending("Friend_PSFriendServerPage", msg)
  local Context = self._PSFriendPageContext
  local Result = type(msg) == "table" and msg.result or nil
  local Op = type(msg) == "table" and msg.op or nil
  local DataList = type(msg) == "table" and msg.friend_list or nil
  if nil == Context or Context.pending_stage ~= "server" then
    _SP.Logger.LogError("[FriendData][PS][FriendList][SERVER_RESPONSE] dropped: no pending server page, result=%s op=%s count=%s", tostring(Result), tostring(Op), tostring(type(DataList) == "table" and #DataList or 0))
    return
  end
  if type(Op) == "number" and "number" == type(Context.server_request_op) and Op ~= Context.server_request_op then
    _SP.Logger.LogError("[FriendData][PS][FriendList][SERVER_RESPONSE] dropped: op mismatch op=%s request_op=%s", tostring(Op), tostring(Context.server_request_op))
    return
  end
  Context.server_response_op = Op
  self:_OnPSFriendServerPage(Context.generation, type(Result) == "number" and Result or -10002, DataList)
end

function s_CSM_S_Friend:_Response_PSBlacklist(msg)
  self:_FinishResponsePending("Friend_PSBlacklistServerPage", msg)
  local Context = self._PSBlacklistPageContext
  local Result = type(msg) == "table" and msg.result or nil
  local Op = type(msg) == "table" and msg.op or nil
  local DataList = type(msg) == "table" and msg.blacklist or nil
  if nil == Context or Context.pending_stage ~= "server" then
    _SP.Logger.LogError("[FriendData][PS][Blacklist][SERVER_RESPONSE] dropped: no pending server page, result=%s op=%s count=%s", tostring(Result), tostring(Op), tostring(type(DataList) == "table" and #DataList or 0))
    return
  end
  if type(Op) == "number" and "number" == type(Context.server_request_op) and Op ~= Context.server_request_op then
    _SP.Logger.LogError("[FriendData][PS][Blacklist][SERVER_RESPONSE] dropped: op mismatch op=%s request_op=%s", tostring(Op), tostring(Context.server_request_op))
    return
  end
  Context.server_response_op = Op
  self:_OnPSBlacklistServerPage(Context.generation, type(Result) == "number" and Result or -10002, DataList)
end

function s_CSM_S_Friend:_Response_FriendSettingList(msg)
  self:_FinishResponsePending("Friend_SettingList", msg)
  local SettingList = type(msg) == "table" and msg.setting_list or nil
  _SP.Logger.LogFormat("[FriendData][Setting][SERVER_RESPONSE] SC_FRIEND_SETTING_LIST_RSP result=%s count=%s", tostring(type(msg) == "table" and msg.result or nil), tostring(type(SettingList) == "table" and #SettingList or nil))
  if not self:_IsResponseSuccess("_Response_FriendSettingList", msg) then
    return
  end
  if type(SettingList) ~= "table" then
    _SP.Logger.LogWarn("[FriendData][Setting][SERVER_RESPONSE] SC_FRIEND_SETTING_LIST_RSP invalid setting_list")
    return
  end
  for _, SettingData in ipairs(SettingList) do
    if type(SettingData) == "table" then
      _SP.Logger.LogFormat("[FriendData][Setting][SERVER_RESPONSE] list setting_type=%s value=%s", tostring(SettingData.setting_type), tostring(SettingData.value))
    end
    if not self:_ApplyFriendSettingData(SettingData) then
      _SP.Logger.LogWarn("[FriendData][Setting][SERVER_RESPONSE] ignore invalid list entry")
    end
  end
end

function s_CSM_S_Friend:_Response_FriendSettingGet(msg)
  local SettingData = type(msg) == "table" and msg.setting_data or nil
  local SettingType = type(SettingData) == "table" and SettingData.setting_type or nil
  local Pending = self:_FinishFriendSettingPending("Friend_SettingGet", SettingType, msg)
  if nil == SettingType and nil ~= Pending and "table" == type(Pending.payload) then
    SettingType = Pending.payload.setting_type
  end
  _SP.Logger.LogFormat("[FriendData][Setting][SERVER_RESPONSE] SC_FRIEND_SETTING_GET_RSP result=%s setting_type=%s value=%s", tostring(type(msg) == "table" and msg.result or nil), tostring(SettingType), tostring(type(SettingData) == "table" and SettingData.value or nil))
  if not self:_IsResponseSuccess("_Response_FriendSettingGet", msg) then
    return
  end
  if not self:_ApplyFriendSettingData(SettingData) then
    _SP.Logger.LogWarn("[FriendData][Setting][SERVER_RESPONSE] SC_FRIEND_SETTING_GET_RSP invalid setting_data")
  end
end

function s_CSM_S_Friend:_Response_FriendSettingUpdate(msg)
  local SettingData = type(msg) == "table" and msg.setting_data or nil
  local SettingType = type(SettingData) == "table" and SettingData.setting_type or nil
  local Pending = self:_FinishFriendSettingPending("Friend_SettingUpdate", SettingType, msg)
  local RequestedValue = type(Pending) == "table" and "table" == type(Pending.payload) and Pending.payload.value or nil
  if nil == SettingType and nil ~= Pending and "table" == type(Pending.payload) then
    SettingType = Pending.payload.setting_type
  end
  _SP.Logger.LogFormat("[FriendData][Setting][SERVER_RESPONSE] SC_FRIEND_UPDATE_SETTING_RSP result=%s setting_type=%s value=%s requested_value=%s", tostring(type(msg) == "table" and msg.result or nil), tostring(SettingType), tostring(type(SettingData) == "table" and SettingData.value or nil), tostring(RequestedValue))
  local bSuccess = self:_IsResponseSuccess("_Response_FriendSettingUpdate", msg)
  if type(SettingData) == "table" then
    if not self:_ApplyFriendSettingData(SettingData) then
      _SP.Logger.LogWarn("[FriendData][Setting][SERVER_RESPONSE] SC_FRIEND_UPDATE_SETTING_RSP invalid setting_data")
    end
    SettingType = SettingData.setting_type
  end
  local Value = nil ~= SettingType and self._FriendSettingValueMap[SettingType] or nil
  self.OnFriendSettingUpdateResult:Broadcast(bSuccess, SettingType, Value, type(msg) == "table" and msg.result or nil)
end

function s_CSM_S_Friend:_Notify_FriendSettingChanged(msg)
  if type(msg) ~= "table" then
    _SP.Logger.LogWarn("[FriendData][Setting][SERVER_NOTIFY] SC_FRIEND_SETTING_CHANGED_NTF invalid message")
    return
  end
  if "table" ~= type(msg.setting_list) then
    _SP.Logger.LogWarn("[FriendData][Setting][SERVER_NOTIFY] SC_FRIEND_SETTING_CHANGED_NTF invalid setting_list")
    return
  end
  local SettingList = msg.setting_list
  _SP.Logger.LogFormat("[FriendData][Setting][SERVER_NOTIFY] SC_FRIEND_SETTING_CHANGED_NTF count=%d", #SettingList)
  for _, SettingData in ipairs(SettingList) do
    if type(SettingData) == "table" then
      _SP.Logger.LogFormat("[FriendData][Setting][SERVER_NOTIFY] setting_type=%s value=%s", tostring(SettingData.setting_type), tostring(SettingData.value))
    end
    if not self:_ApplyFriendSettingData(SettingData) then
      _SP.Logger.LogWarn("[FriendData][Setting][SERVER_NOTIFY] ignore invalid entry")
    end
  end
end

function s_CSM_S_Friend:_Response_FriendList(msg)
  self:_FinishResponsePending("Friend_FriendList", msg)
  _SP.Logger.LogFormat("[FriendData] _Response_FriendList: result = %s", tostring(type(msg) == "table" and msg.result or nil))
  if not self:_IsResponseSuccess("_Response_FriendList", msg) then
    return
  end
  local FriendUIDList = self:_ReplaceDataList(msg.friend_list or {}, self.ParentSubModule.SubModuleConfig.FriendDataClass, "_FriendDataMap", "_FriendUIDList")
  self.bFriendListReady = true
  local bReceivedApplyChanged, bSentApplyChanged, bBlacklistChanged, bRecommendedChanged = self:_ApplyFriendRelationshipExclusion(FriendUIDList)
  self.OnFriendListChanged:Broadcast()
  if bReceivedApplyChanged then
    self.OnReceivedFriendApplyListChanged:Broadcast()
  end
  if bSentApplyChanged then
    self.OnSentFriendApplyListChanged:Broadcast()
  end
  if bBlacklistChanged then
    self.OnBlacklistChanged:Broadcast()
  end
  if bRecommendedChanged then
    self.OnRecommendedFriendListChanged:Broadcast()
  end
end

function s_CSM_S_Friend:_Response_ReceivedFriendApplyList(msg)
  self:_FinishResponsePending("Friend_ReceivedFriendApplyList", msg)
  _SP.Logger.LogFormat("[FriendData] _Response_ReceivedFriendApplyList: result = %s", tostring(type(msg) == "table" and msg.result or nil))
  if not self:_IsResponseSuccess("_Response_ReceivedFriendApplyList", msg) then
    return
  end
  self:_ReplaceDataList(msg.received_apply_list or {}, self.ParentSubModule.SubModuleConfig.FriendApplyDataClass, "_ReceivedFriendApplyDataMap", "_ReceivedFriendApplyUIDList")
  self:_PruneApplicationListConflicts("_ReceivedFriendApplyDataMap", "_ReceivedFriendApplyUIDList")
  self.OnReceivedFriendApplyListChanged:Broadcast()
end

function s_CSM_S_Friend:_Response_SentFriendApplyList(msg)
  self:_FinishResponsePending("Friend_SentFriendApplyList", msg)
  _SP.Logger.LogFormat("[FriendData] _Response_SentFriendApplyList: result = %s", tostring(type(msg) == "table" and msg.result or nil))
  if not self:_IsResponseSuccess("_Response_SentFriendApplyList", msg) then
    return
  end
  self:_ReplaceDataList(msg.sent_apply_list or {}, self.ParentSubModule.SubModuleConfig.FriendApplyDataClass, "_SentFriendApplyDataMap", "_SentFriendApplyUIDList")
  self:_PruneApplicationListConflicts("_SentFriendApplyDataMap", "_SentFriendApplyUIDList")
  self.OnSentFriendApplyListChanged:Broadcast()
end

function s_CSM_S_Friend:_Response_Blacklist(msg)
  self:_FinishResponsePending("Friend_Blacklist", msg)
  _SP.Logger.LogFormat("[FriendData] _Response_Blacklist: result = %s", tostring(type(msg) == "table" and msg.result or nil))
  if not self:_IsResponseSuccess("_Response_Blacklist", msg) then
    return
  end
  local BlacklistUIDList = self:_ReplaceDataList(msg.blacklist or {}, self.ParentSubModule.SubModuleConfig.BlacklistDataClass, "_BlacklistDataMap", "_BlacklistUIDList")
  local bFriendChanged, bReceivedApplyChanged, bSentApplyChanged, bSearchResultChanged, bRecommendedChanged = self:_ApplyBlacklistRelationshipExclusion(BlacklistUIDList)
  if bFriendChanged then
    self.OnFriendListChanged:Broadcast()
  end
  if bReceivedApplyChanged then
    self.OnReceivedFriendApplyListChanged:Broadcast()
  end
  if bSentApplyChanged then
    self.OnSentFriendApplyListChanged:Broadcast()
  end
  if bSearchResultChanged then
    self.OnFriendSearchResultChanged:Broadcast()
  end
  if bRecommendedChanged then
    self.OnRecommendedFriendListChanged:Broadcast()
  end
  self.OnBlacklistChanged:Broadcast()
end

function s_CSM_S_Friend:_Response_SearchFriend(msg)
  local SearchPending = self:_FinishResponsePending("Friend_SearchFriend", msg)
  _SP.Logger.LogFormat("[FriendData] _Response_SearchFriend: result = %s", tostring(type(msg) == "table" and msg.result or nil))
  local bSuccess = self:_IsResponseSuccess("_Response_SearchFriend", msg)
  if bSuccess and nil ~= SearchPending and SearchPending.search_generation == self._SearchGeneration and SearchPending.search_keyword == self._SearchKeyword then
    local PageList = "table" == type(msg.search_result_list) and msg.search_result_list or {}
    local PageSize = self:GetFriendSearchPageSize()
    if PageSize < #PageList then
      _SP.Logger.LogError("s_CSM_S_Friend:_Response_SearchFriend: Result count exceeds page size, Count = %s, Limit = %s", tostring(#PageList), tostring(PageSize))
      local LimitedPageList = {}
      for Index = 1, PageSize do
        LimitedPageList[Index] = PageList[Index]
      end
      PageList = LimitedPageList
    end
    self:_ApplyDataChanges(PageList, {}, self.ParentSubModule.SubModuleConfig.FriendSearchResultDataClass, "_FriendSearchResultDataMap", "_FriendSearchResultUIDList")
    self:_RemoveDataUIDList(self._BlacklistUIDList, "_FriendSearchResultDataMap", "_FriendSearchResultUIDList")
    self:_RemoveDataUIDList(self:_CollectPSBlacklistedCandidateUIDs("_FriendSearchResultDataMap", "_FriendSearchResultUIDList"), "_FriendSearchResultDataMap", "_FriendSearchResultUIDList")
    self._SearchPageIndex = self._SearchPageIndex + 1
    self._SearchNextCursor = msg.next_cursor or ""
    self._SearchHasMore = msg.has_more == true
    self.OnFriendSearchResultChanged:Broadcast()
  end
end

function s_CSM_S_Friend:_Response_RecommendFriendList(msg)
  self:_FinishResponsePending("Friend_RecommendFriendList", msg)
  _SP.Logger.LogFormat("[FriendData] _Response_RecommendFriendList: result = %s", tostring(type(msg) == "table" and msg.result or nil))
  local bSuccess = self:_IsResponseSuccess("_Response_RecommendFriendList", msg)
  if bSuccess then
    self:_ReplaceDataList(msg.recommend_friend_list or {}, self.ParentSubModule.SubModuleConfig.FriendSearchResultDataClass, "_RecommendedFriendDataMap", "_RecommendedFriendUIDList")
    self:_RemoveDataUIDList(self._BlacklistUIDList, "_RecommendedFriendDataMap", "_RecommendedFriendUIDList")
    self:_RemoveDataUIDList(self:_CollectPSBlacklistedCandidateUIDs("_RecommendedFriendDataMap", "_RecommendedFriendUIDList"), "_RecommendedFriendDataMap", "_RecommendedFriendUIDList")
    self._AllowRecommend = msg.allow_recommend ~= false
    self.OnRecommendedFriendListChanged:Broadcast()
  end
  self.OnRecommendFriendListResult:Broadcast(bSuccess)
end

function s_CSM_S_Friend:_Response_ApplyFriend(msg)
  local ApplyUID = type(msg) == "table" and msg.uid or 0
  local ApplyPending = self:_FinishResponsePending("Friend_ApplyFriend:" .. tostring(ApplyUID), msg)
  _SP.Logger.LogFormat("[FriendData] _Response_ApplyFriend: result = %s", tostring(type(msg) == "table" and msg.result or nil))
  local bSuccess = self:_IsResponseSuccess("_Response_ApplyFriend", msg)
  local UID = type(msg) == "table" and msg.uid or 0
  if bSuccess and not self:_ValidateRequestUID("_Response_ApplyFriend", UID) then
    bSuccess = false
  end
  if bSuccess and msg.sent_apply_data ~= nil and self:_GetProtocolDataUID(msg.sent_apply_data) ~= UID then
    _SP.Logger.LogError("s_CSM_S_Friend:_Response_ApplyFriend: Invalid sent_apply_data")
    bSuccess = false
  end
  if bSuccess and msg.sent_apply_data ~= nil then
    local bSentApplyChanged = self:_ApplyDataChanges({
      msg.sent_apply_data
    }, {}, self.ParentSubModule.SubModuleConfig.FriendApplyDataClass, "_SentFriendApplyDataMap", "_SentFriendApplyUIDList")
    bSentApplyChanged = (nil ~= self._FriendDataMap[UID] or nil ~= self._BlacklistDataMap[UID]) and self:_RemoveDataUIDList({UID}, "_SentFriendApplyDataMap", "_SentFriendApplyUIDList") or bSentApplyChanged
    if bSentApplyChanged then
      self.OnSentFriendApplyListChanged:Broadcast()
    end
  end
  self.OnApplyFriendResult:Broadcast(UID, bSuccess)
end

function s_CSM_S_Friend:_Response_HandleFriendApply(msg)
  self:_FinishResponsePending("Friend_HandleFriendApply", msg)
  _SP.Logger.LogFormat("[FriendData] _Response_HandleFriendApply: result = %s", tostring(type(msg) == "table" and msg.result or nil))
  local bSuccess = self:_IsResponseSuccess("_Response_HandleFriendApply", msg)
  local UIDList = type(msg) == "table" and self:_MakeConstUIDList(msg.uid_list) or _SP.SPUtil.MakeConst({})
  local bAccept = type(msg) == "table" and msg.accept == true or false
  local AppliedFriendUIDList = {}
  if bSuccess then
    local bReceivedApplyChanged = self:_RemoveDataUIDList(UIDList, "_ReceivedFriendApplyDataMap", "_ReceivedFriendApplyUIDList")
    local bSentApplyChanged = false
    local bFriendChanged = false
    local bBlacklistChanged = false
    local bRecommendedChanged = false
    if bAccept then
      bSentApplyChanged = self:_RemoveDataUIDList(UIDList, "_SentFriendApplyDataMap", "_SentFriendApplyUIDList")
      bFriendChanged, AppliedFriendUIDList = self:_ApplyDataChanges(msg.added_friend_list or {}, {}, self.ParentSubModule.SubModuleConfig.FriendDataClass, "_FriendDataMap", "_FriendUIDList")
      local bExcludedReceived, bExcludedSent, bExcludedBlacklist, bExcludedRecommended = self:_ApplyFriendRelationshipExclusion(AppliedFriendUIDList)
      bReceivedApplyChanged = bReceivedApplyChanged or bExcludedReceived
      bSentApplyChanged = bSentApplyChanged or bExcludedSent
      bBlacklistChanged = bExcludedBlacklist
      bRecommendedChanged = bExcludedRecommended
    end
    if bFriendChanged then
      self.OnFriendListChanged:Broadcast()
    end
    if bReceivedApplyChanged then
      self.OnReceivedFriendApplyListChanged:Broadcast()
    end
    if bSentApplyChanged then
      self.OnSentFriendApplyListChanged:Broadcast()
    end
    if bBlacklistChanged then
      self.OnBlacklistChanged:Broadcast()
    end
    if bRecommendedChanged then
      self.OnRecommendedFriendListChanged:Broadcast()
    end
  end
  self.OnHandleFriendApplyResult:Broadcast(AppliedFriendUIDList, bAccept, bSuccess)
end

function s_CSM_S_Friend:_Response_RemoveFriend(msg)
  local RemoveUID = type(msg) == "table" and msg.uid or 0
  self:_FinishResponsePending("Friend_RemoveFriend:" .. tostring(RemoveUID), msg)
  _SP.Logger.LogFormat("[FriendData] _Response_RemoveFriend: result = %s", tostring(type(msg) == "table" and msg.result or nil))
  local bSuccess = self:_IsResponseSuccess("_Response_RemoveFriend", msg)
  local UID = type(msg) == "table" and msg.uid or 0
  if bSuccess and not self:_ValidateRequestUID("_Response_RemoveFriend", UID) then
    bSuccess = false
  end
  if bSuccess and self:_RemoveDataUIDList({UID}, "_FriendDataMap", "_FriendUIDList") then
    self.OnFriendListChanged:Broadcast()
  end
  self.OnRemoveFriendResult:Broadcast(UID, bSuccess)
end

function s_CSM_S_Friend:_Response_UpdateFriendRemarkName(msg)
  local RemarkUID = type(msg) == "table" and msg.uid or 0
  self:_FinishResponsePending("Friend_UpdateRemarkName:" .. tostring(RemarkUID), msg)
  _SP.Logger.LogFormat("[FriendData] _Response_UpdateFriendRemarkName: result = %s", tostring(type(msg) == "table" and msg.result or nil))
  local bSuccess = self:_IsResponseSuccess("_Response_UpdateFriendRemarkName", msg)
  local UID = type(msg) == "table" and msg.uid or 0
  if bSuccess and (not self:_ValidateRequestUID("_Response_UpdateFriendRemarkName", UID) or type(msg.remark_name) ~= "string") then
    _SP.Logger.LogError("s_CSM_S_Friend:_Response_UpdateFriendRemarkName: Invalid response data")
    bSuccess = false
  end
  if bSuccess then
    local Data = self._FriendDataMap[UID]
    if nil ~= Data then
      Data.RemarkName = msg.remark_name
      self.OnFriendListChanged:Broadcast()
    end
  end
  self.OnUpdateFriendRemarkNameResult:Broadcast(UID, bSuccess)
end

function s_CSM_S_Friend:_Response_AddToBlacklist(msg)
  local AddBlacklistUID = type(msg) == "table" and msg.uid or 0
  self:_FinishResponsePending("Friend_AddToBlacklist:" .. tostring(AddBlacklistUID), msg)
  _SP.Logger.LogFormat("[FriendData] _Response_AddToBlacklist: result = %s", tostring(type(msg) == "table" and msg.result or nil))
  local bSuccess = self:_IsResponseSuccess("_Response_AddToBlacklist", msg)
  local UID = type(msg) == "table" and msg.uid or 0
  if bSuccess and not self:_ValidateRequestUID("_Response_AddToBlacklist", UID) then
    bSuccess = false
  end
  if bSuccess and self:_GetProtocolDataUID(msg.blacklist_data) ~= UID then
    _SP.Logger.LogError("s_CSM_S_Friend:_Response_AddToBlacklist: Invalid blacklist_data")
    bSuccess = false
  end
  if bSuccess then
    local bBlacklistChanged, AppliedUIDList = self:_ApplyDataChanges({
      msg.blacklist_data
    }, {}, self.ParentSubModule.SubModuleConfig.BlacklistDataClass, "_BlacklistDataMap", "_BlacklistUIDList")
    local bFriendChanged, bReceivedApplyChanged, bSentApplyChanged, bSearchResultChanged, bRecommendedChanged = self:_ApplyBlacklistRelationshipExclusion(AppliedUIDList)
    _SP.Logger.LogFormat("[FriendData] _Response_AddToBlacklist: bFriendChanged = %s, bReceivedApplyChanged = %s, bSentApplyChanged = %s, bSearchResultChanged = %s, bRecommendedChanged = %s", tostring(bFriendChanged), tostring(bReceivedApplyChanged), tostring(bSentApplyChanged), tostring(bSearchResultChanged), tostring(bRecommendedChanged))
    if bFriendChanged then
      self.OnFriendListChanged:Broadcast()
    end
    if bReceivedApplyChanged then
      self.OnReceivedFriendApplyListChanged:Broadcast()
    end
    if bSentApplyChanged then
      self.OnSentFriendApplyListChanged:Broadcast()
    end
    if bSearchResultChanged then
      self.OnFriendSearchResultChanged:Broadcast()
    end
    if bRecommendedChanged then
      self.OnRecommendedFriendListChanged:Broadcast()
    end
    if bBlacklistChanged then
      self.OnBlacklistChanged:Broadcast()
    end
  end
  self.OnAddToBlacklistResult:Broadcast(UID, bSuccess)
end

function s_CSM_S_Friend:_Response_RemoveFromBlacklist(msg)
  local RemoveBlacklistUID = type(msg) == "table" and msg.uid or 0
  self:_FinishResponsePending("Friend_RemoveFromBlacklist:" .. tostring(RemoveBlacklistUID), msg)
  _SP.Logger.LogFormat("[FriendData] _Response_RemoveFromBlacklist: result = %s", tostring(type(msg) == "table" and msg.result or nil))
  local bSuccess = self:_IsResponseSuccess("_Response_RemoveFromBlacklist", msg)
  local UID = type(msg) == "table" and msg.uid or 0
  if bSuccess and not self:_ValidateRequestUID("_Response_RemoveFromBlacklist", UID) then
    bSuccess = false
  end
  if bSuccess and self:_RemoveDataUIDList({UID}, "_BlacklistDataMap", "_BlacklistUIDList") then
    self.OnBlacklistChanged:Broadcast()
  end
  self.OnRemoveFromBlacklistResult:Broadcast(UID, bSuccess)
end

function s_CSM_S_Friend:_Response_FriendRelationQuery(msg)
  local Pending = self:_FinishResponsePending("Friend_QueryFriendRelation", msg)
  _SP.Logger.LogFormat("[FriendData] _Response_FriendRelationQuery: result = %s", tostring(type(msg) == "table" and msg.result or nil))
  if nil == Pending then
    return
  end
  local bSuccess = self:_IsResponseSuccess("_Response_FriendRelationQuery", msg)
  local RelationList = {}
  if bSuccess then
    local ProtocolList = "table" == type(msg.relation_list) and msg.relation_list or {}
    for _, RelationData in ipairs(ProtocolList) do
      if type(RelationData) == "table" then
        local UID = RelationData.uid or RelationData.role_id or RelationData.target_uid
        local Flag = RelationData.flag or RelationData.relation or RelationData.relation_flag or RelationData.relation_flags
        if self:_IsValidUID(UID) and type(Flag) == "number" then
          RelationList[#RelationList + 1] = {uid = UID, flag = Flag}
        else
          _SP.Logger.LogWarn("[FriendData] _Response_FriendRelationQuery: Invalid relation item")
          bSuccess = false
          RelationList = {}
          break
        end
      else
        _SP.Logger.LogWarn("[FriendData] _Response_FriendRelationQuery: Invalid relation item type")
        bSuccess = false
        RelationList = {}
        break
      end
    end
  end
  self.OnFriendRelationQueryResult:Broadcast(bSuccess, RelationList, type(msg) == "table" and msg.result or nil)
end

function s_CSM_S_Friend:_Notify_FriendListChanged(msg)
  _SP.Logger.LogFormat("[FriendData] _Notify_FriendListChanged: friend_count = %s", tostring(type(msg) == "table" and "table" == type(msg.friend_list) and #msg.friend_list or nil))
  if type(msg) ~= "table" then
    _SP.Logger.LogError("s_CSM_S_Friend:_Notify_FriendListChanged: Invalid notify")
    return
  end
  local AppliedUIDList = self:_ReplaceDataList(msg.friend_list or {}, self.ParentSubModule.SubModuleConfig.FriendDataClass, "_FriendDataMap", "_FriendUIDList")
  self.bFriendListReady = true
  local bReceivedApplyChanged, bSentApplyChanged, bBlacklistChanged, bRecommendedChanged = self:_ApplyFriendRelationshipExclusion(AppliedUIDList)
  self.OnFriendListChanged:Broadcast()
  if bReceivedApplyChanged then
    self.OnReceivedFriendApplyListChanged:Broadcast()
  end
  if bSentApplyChanged then
    self.OnSentFriendApplyListChanged:Broadcast()
  end
  if bBlacklistChanged then
    self.OnBlacklistChanged:Broadcast()
  end
  if bRecommendedChanged then
    self.OnRecommendedFriendListChanged:Broadcast()
  end
end

function s_CSM_S_Friend:_Notify_ReceivedFriendApplyListChanged(msg)
  _SP.Logger.LogFormat("[FriendData] _Notify_ReceivedFriendApplyListChanged: apply_count = %s", tostring(type(msg) == "table" and "table" == type(msg.received_apply_list) and #msg.received_apply_list or nil))
  if type(msg) ~= "table" then
    _SP.Logger.LogError("s_CSM_S_Friend:_Notify_ReceivedFriendApplyListChanged: Invalid notify")
    return
  end
  self:_ReplaceDataList(msg.received_apply_list or {}, self.ParentSubModule.SubModuleConfig.FriendApplyDataClass, "_ReceivedFriendApplyDataMap", "_ReceivedFriendApplyUIDList")
  self:_PruneApplicationListConflicts("_ReceivedFriendApplyDataMap", "_ReceivedFriendApplyUIDList")
  self.OnReceivedFriendApplyListChanged:Broadcast()
end

function s_CSM_S_Friend:_Notify_SentFriendApplyListChanged(msg)
  _SP.Logger.LogFormat("[FriendData] _Notify_SentFriendApplyListChanged: apply_count = %s", tostring(type(msg) == "table" and "table" == type(msg.sent_apply_list) and #msg.sent_apply_list or nil))
  if type(msg) ~= "table" then
    _SP.Logger.LogError("s_CSM_S_Friend:_Notify_SentFriendApplyListChanged: Invalid notify")
    return
  end
  self:_ReplaceDataList(msg.sent_apply_list or {}, self.ParentSubModule.SubModuleConfig.FriendApplyDataClass, "_SentFriendApplyDataMap", "_SentFriendApplyUIDList")
  self:_PruneApplicationListConflicts("_SentFriendApplyDataMap", "_SentFriendApplyUIDList")
  self.OnSentFriendApplyListChanged:Broadcast()
end

function s_CSM_S_Friend:_Notify_BlacklistChanged(msg)
  _SP.Logger.LogFormat("[FriendData] _Notify_BlacklistChanged: blacklist_count = %s", tostring(type(msg) == "table" and "table" == type(msg.blacklist) and #msg.blacklist or nil))
  if type(msg) ~= "table" then
    _SP.Logger.LogError("s_CSM_S_Friend:_Notify_BlacklistChanged: Invalid notify")
    return
  end
  local AppliedUIDList = self:_ReplaceDataList(msg.blacklist or {}, self.ParentSubModule.SubModuleConfig.BlacklistDataClass, "_BlacklistDataMap", "_BlacklistUIDList")
  local bFriendChanged, bReceivedApplyChanged, bSentApplyChanged, bSearchResultChanged, bRecommendedChanged = self:_ApplyBlacklistRelationshipExclusion(AppliedUIDList)
  if bFriendChanged then
    self.OnFriendListChanged:Broadcast()
  end
  if bReceivedApplyChanged then
    self.OnReceivedFriendApplyListChanged:Broadcast()
  end
  if bSentApplyChanged then
    self.OnSentFriendApplyListChanged:Broadcast()
  end
  if bSearchResultChanged then
    self.OnFriendSearchResultChanged:Broadcast()
  end
  if bRecommendedChanged then
    self.OnRecommendedFriendListChanged:Broadcast()
  end
  self.OnBlacklistChanged:Broadcast()
end

function s_CSM_S_Friend:RegisterOnFriendListChangedDelegate(LuaObject, Callback, ...)
  return self.OnFriendListChanged:Register(LuaObject, Callback, ...)
end

function s_CSM_S_Friend:UnRegisterOnFriendListChangedDelegate(BindID)
  self.OnFriendListChanged:UnRegister(BindID)
end

function s_CSM_S_Friend:RegisterOnReceivedFriendApplyListChangedDelegate(LuaObject, Callback, ...)
  return self.OnReceivedFriendApplyListChanged:Register(LuaObject, Callback, ...)
end

function s_CSM_S_Friend:UnRegisterOnReceivedFriendApplyListChangedDelegate(BindID)
  self.OnReceivedFriendApplyListChanged:UnRegister(BindID)
end

function s_CSM_S_Friend:RegisterOnSentFriendApplyListChangedDelegate(LuaObject, Callback, ...)
  return self.OnSentFriendApplyListChanged:Register(LuaObject, Callback, ...)
end

function s_CSM_S_Friend:UnRegisterOnSentFriendApplyListChangedDelegate(BindID)
  self.OnSentFriendApplyListChanged:UnRegister(BindID)
end

function s_CSM_S_Friend:RegisterOnBlacklistChangedDelegate(LuaObject, Callback, ...)
  return self.OnBlacklistChanged:Register(LuaObject, Callback, ...)
end

function s_CSM_S_Friend:UnRegisterOnBlacklistChangedDelegate(BindID)
  self.OnBlacklistChanged:UnRegister(BindID)
end

function s_CSM_S_Friend:RegisterOnFriendSearchResultChangedDelegate(LuaObject, Callback, ...)
  return self.OnFriendSearchResultChanged:Register(LuaObject, Callback, ...)
end

function s_CSM_S_Friend:UnRegisterOnFriendSearchResultChangedDelegate(BindID)
  self.OnFriendSearchResultChanged:UnRegister(BindID)
end

function s_CSM_S_Friend:RegisterOnRecommendedFriendListChangedDelegate(LuaObject, Callback, ...)
  return self.OnRecommendedFriendListChanged:Register(LuaObject, Callback, ...)
end

function s_CSM_S_Friend:UnRegisterOnRecommendedFriendListChangedDelegate(BindID)
  self.OnRecommendedFriendListChanged:UnRegister(BindID)
end

function s_CSM_S_Friend:RegisterOnRecommendFriendListResultDelegate(LuaObject, Callback, ...)
  return self.OnRecommendFriendListResult:Register(LuaObject, Callback, ...)
end

function s_CSM_S_Friend:UnRegisterOnRecommendFriendListResultDelegate(BindID)
  self.OnRecommendFriendListResult:UnRegister(BindID)
end

function s_CSM_S_Friend:RegisterOnApplyFriendResultDelegate(LuaObject, Callback, ...)
  return self.OnApplyFriendResult:Register(LuaObject, Callback, ...)
end

function s_CSM_S_Friend:UnRegisterOnApplyFriendResultDelegate(BindID)
  self.OnApplyFriendResult:UnRegister(BindID)
end

function s_CSM_S_Friend:RegisterOnHandleFriendApplyResultDelegate(LuaObject, Callback, ...)
  return self.OnHandleFriendApplyResult:Register(LuaObject, Callback, ...)
end

function s_CSM_S_Friend:UnRegisterOnHandleFriendApplyResultDelegate(BindID)
  self.OnHandleFriendApplyResult:UnRegister(BindID)
end

function s_CSM_S_Friend:RegisterOnRemoveFriendResultDelegate(LuaObject, Callback, ...)
  return self.OnRemoveFriendResult:Register(LuaObject, Callback, ...)
end

function s_CSM_S_Friend:UnRegisterOnRemoveFriendResultDelegate(BindID)
  self.OnRemoveFriendResult:UnRegister(BindID)
end

function s_CSM_S_Friend:RegisterOnUpdateFriendRemarkNameResultDelegate(LuaObject, Callback, ...)
  return self.OnUpdateFriendRemarkNameResult:Register(LuaObject, Callback, ...)
end

function s_CSM_S_Friend:UnRegisterOnUpdateFriendRemarkNameResultDelegate(BindID)
  self.OnUpdateFriendRemarkNameResult:UnRegister(BindID)
end

function s_CSM_S_Friend:RegisterOnAddToBlacklistResultDelegate(LuaObject, Callback, ...)
  return self.OnAddToBlacklistResult:Register(LuaObject, Callback, ...)
end

function s_CSM_S_Friend:UnRegisterOnAddToBlacklistResultDelegate(BindID)
  self.OnAddToBlacklistResult:UnRegister(BindID)
end

function s_CSM_S_Friend:RegisterOnRemoveFromBlacklistResultDelegate(LuaObject, Callback, ...)
  return self.OnRemoveFromBlacklistResult:Register(LuaObject, Callback, ...)
end

function s_CSM_S_Friend:UnRegisterOnRemoveFromBlacklistResultDelegate(BindID)
  self.OnRemoveFromBlacklistResult:UnRegister(BindID)
end

function s_CSM_S_Friend:RegisterOnFriendRelationQueryResultDelegate(LuaObject, Callback, ...)
  return self.OnFriendRelationQueryResult:Register(LuaObject, Callback, ...)
end

function s_CSM_S_Friend:UnRegisterOnFriendRelationQueryResultDelegate(BindID)
  self.OnFriendRelationQueryResult:UnRegister(BindID)
end

function s_CSM_S_Friend:RegisterOnPSCrossPlayRestrictedChangedDelegate(LuaObject, Callback, ...)
  return self.OnPSCrossPlayRestrictedChanged:Register(LuaObject, Callback, ...)
end

function s_CSM_S_Friend:UnRegisterOnPSCrossPlayRestrictedChangedDelegate(BindID)
  self.OnPSCrossPlayRestrictedChanged:UnRegister(BindID)
end

function s_CSM_S_Friend:RegisterOnPSCommunicationRestrictedChangedDelegate(LuaObject, Callback, ...)
  return self.OnPSCommunicationRestrictedChanged:Register(LuaObject, Callback, ...)
end

function s_CSM_S_Friend:UnRegisterOnPSCommunicationRestrictedChangedDelegate(BindID)
  self.OnPSCommunicationRestrictedChanged:UnRegister(BindID)
end

function s_CSM_S_Friend:RegisterOnFriendSettingsChangedDelegate(LuaObject, Callback, ...)
  return self.OnFriendSettingsChanged:Register(LuaObject, Callback, ...)
end

function s_CSM_S_Friend:UnRegisterOnFriendSettingsChangedDelegate(BindID)
  self.OnFriendSettingsChanged:UnRegister(BindID)
end

function s_CSM_S_Friend:RegisterOnFriendSettingUpdateResultDelegate(LuaObject, Callback, ...)
  return self.OnFriendSettingUpdateResult:Register(LuaObject, Callback, ...)
end

function s_CSM_S_Friend:UnRegisterOnFriendSettingUpdateResultDelegate(BindID)
  self.OnFriendSettingUpdateResult:UnRegister(BindID)
end

return s_CSM_S_Friend
