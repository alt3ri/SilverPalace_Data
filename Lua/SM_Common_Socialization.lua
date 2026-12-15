local SM_Common_Socialization = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_Socialization.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_Socialization/SMC_Common_Socialization"):New()
SM_Common_Socialization.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_Socialization/SL_Common_Socialization"):New()

function SM_Common_Socialization:GetFriendSettingType(SettingTypeName)
  local EnumTable = _SP.MsgEnum and _SP.MsgEnum.EnmFriendSettingType
  return type(EnumTable) == "table" and EnumTable[SettingTypeName] or nil
end

function SM_Common_Socialization:OnConstruct(MainModuleConfig)
  self._profile_system = self:GetSubModuleSystem("Profile")
  self._friend_system = self:GetSubModuleSystem("Friend")
  self._chat_system = self:GetSubModuleSystem("Chat")
  self._report_system = self:GetSubModuleSystem("Report")
end

function SM_Common_Socialization:OnInitialize(MainModuleConfig)
  self.PopupModule = self:GetOtherSubModule("Popup")
  self._FriendSettingsChangedHandle = self:RegisterOnFriendSettingsChangedDelegate(self, self._OnFriendSettingsChanged)
  self._FriendSettingUpdateResultHandle = self:RegisterOnFriendSettingUpdateResultDelegate(self, self._OnFriendSettingUpdateResult)
end

function SM_Common_Socialization:OnUnInitialize()
  if self._FriendSettingsChangedHandle ~= nil then
    self:UnRegisterOnFriendSettingsChangedDelegate(self._FriendSettingsChangedHandle)
    self._FriendSettingsChangedHandle = nil
  end
  if nil ~= self._FriendSettingUpdateResultHandle then
    self:UnRegisterOnFriendSettingUpdateResultDelegate(self._FriendSettingUpdateResultHandle)
    self._FriendSettingUpdateResultHandle = nil
  end
end

function SM_Common_Socialization:NeedAutoTickSystem()
  return true
end

function SM_Common_Socialization:IsPlayerHeadIconUnlocked(head_icon_id)
  return self._profile_system:IsPlayerHeadIconUnlocked(head_icon_id)
end

function SM_Common_Socialization:IsPlayerHeadFrameUnlocked(head_frame_id)
  return self._profile_system:IsPlayerHeadFrameUnlocked(head_frame_id)
end

function SM_Common_Socialization:IsPlayerTitleUnlocked(title_id)
  return self._profile_system:IsPlayerTitleUnlocked(title_id)
end

function SM_Common_Socialization:IsPlayerDecorationUnlocked(decoration_id)
  return self._profile_system:IsPlayerDecorationUnlocked(decoration_id)
end

function SM_Common_Socialization:GetPlayerProfile()
  return self._profile_system:GetPlayerProfile()
end

function SM_Common_Socialization:GetPlayerProfileCopy()
  return self._profile_system:GetPlayerProfileCopy()
end

function SM_Common_Socialization:GetPlayerUID()
  return self._profile_system:GetPlayerUID()
end

function SM_Common_Socialization:GetPlayerNameCode()
  return self._profile_system:GetPlayerNameCode()
end

function SM_Common_Socialization:GetPlayerNextRenameTime()
  return self._profile_system:GetPlayerNextRenameTime()
end

function SM_Common_Socialization:GetPlayerRenameRemainingSeconds()
  return self._profile_system:GetPlayerRenameRemainingSeconds()
end

function SM_Common_Socialization:GetPlayerRenameRemainingTimeString()
  return self._profile_system:GetPlayerRenameRemainingTimeString()
end

function SM_Common_Socialization:GetPlayerFamilyRoleName()
  return self._profile_system:GetPlayerFamilyRoleName()
end

function SM_Common_Socialization:GetPlayerNextFamilyRenameTime()
  return self._profile_system:GetPlayerNextFamilyRenameTime()
end

function SM_Common_Socialization:GetPlayerFamilyRenameRemainingSeconds()
  return self._profile_system:GetPlayerFamilyRenameRemainingSeconds()
end

function SM_Common_Socialization:GetPlayerFamilyRenameRemainingTimeString()
  return self._profile_system:GetPlayerFamilyRenameRemainingTimeString()
end

function SM_Common_Socialization:GetPlayerName()
  return self._profile_system:GetPlayerName()
end

function SM_Common_Socialization:GetPlayerLevel()
  return self._profile_system:GetPlayerLevel()
end

function SM_Common_Socialization:GetPlayerHeadIconID()
  return self._profile_system:GetPlayerHeadIconID()
end

function SM_Common_Socialization:GetPlayerHeadFrameID()
  return self._profile_system:GetPlayerHeadFrameID()
end

function SM_Common_Socialization:GetPlayerTitleID()
  return self._profile_system:GetPlayerTitleID()
end

function SM_Common_Socialization:GetPlayerDecorationID()
  return self._profile_system:GetPlayerDecorationID()
end

function SM_Common_Socialization:GetPlayerIntroduction()
  return self._profile_system:GetPlayerIntroduction()
end

function SM_Common_Socialization:GetPlayerDisplayCharacterList()
  return self._profile_system:GetPlayerDisplayCharacterList()
end

function SM_Common_Socialization:GetOtherPlayerProfile(uid)
  return self._profile_system:GetOtherPlayerProfile(uid)
end

function SM_Common_Socialization:AddOtherPlayerProfile(protocol_data)
  return self._profile_system:AddOtherPlayerProfile(protocol_data)
end

function SM_Common_Socialization:RemoveOtherPlayerProfile(uid)
  return self._profile_system:RemoveOtherPlayerProfile(uid)
end

function SM_Common_Socialization:Request_QueryProfile(uid_list, lua_object, callback, force, local_resp)
  return self._profile_system:Request_QueryProfile(uid_list, lua_object, callback, force, local_resp)
end

function SM_Common_Socialization:CancelRequest_QueryProfile(lua_object, callback)
  return self._profile_system:CancelRequest_QueryProfile(lua_object, callback)
end

function SM_Common_Socialization:Request_QueryDisplayCharacters(player_uid, inst_id_list, lua_object, callback, force, local_resp)
  return self._profile_system:Request_QueryDisplayCharacters(player_uid, inst_id_list, lua_object, callback, force, local_resp)
end

function SM_Common_Socialization:CancelRequest_QueryDisplayCharacters(lua_object, callback)
  return self._profile_system:CancelRequest_QueryDisplayCharacters(lua_object, callback)
end

function SM_Common_Socialization:GetNameLengthLimit()
  return self._profile_system:GetNameLengthLimit()
end

function SM_Common_Socialization:GetNameByteLengthLimit()
  return self._profile_system:GetNameByteLengthLimit()
end

function SM_Common_Socialization:GetIntroductionLengthLimit()
  return self._profile_system:GetIntroductionLengthLimit()
end

function SM_Common_Socialization:GetIntroductionNumberLengthLimit()
  return self._profile_system:GetIntroductionNumberLengthLimit()
end

function SM_Common_Socialization:GetIntroductionByteLengthLimit()
  return self._profile_system:GetIntroductionByteLengthLimit()
end

function SM_Common_Socialization:GetDisplayCharacterCountLimit()
  return self._profile_system:GetDisplayCharacterCountLimit()
end

function SM_Common_Socialization:GetChangeNameIntervalSeconds()
  return self._profile_system:GetChangeNameIntervalSeconds()
end

function SM_Common_Socialization:GetChangeFamilyNameIntervalSeconds()
  return self._profile_system:GetChangeFamilyNameIntervalSeconds()
end

function SM_Common_Socialization:GetProfileCacheSeconds()
  return self._profile_system:GetProfileCacheSeconds()
end

function SM_Common_Socialization:GetDefaultHeadIconID(gender)
  return self._profile_system:GetDefaultHeadIconID(gender)
end

function SM_Common_Socialization:GetDefaultHeadFrameID()
  return self._profile_system:GetDefaultHeadFrameID()
end

function SM_Common_Socialization:GetDefaultTitleID()
  return self._profile_system:GetDefaultTitleID()
end

function SM_Common_Socialization:GetDefaultDecorationID()
  return self._profile_system:GetDefaultDecorationID()
end

function SM_Common_Socialization:Request_Rename(new_name, local_resp)
  return self._profile_system:Request_Rename(new_name, local_resp)
end

function SM_Common_Socialization:Request_RenameFamilyRole(new_name, local_resp)
  return self._profile_system:Request_RenameFamilyRole(new_name, local_resp)
end

function SM_Common_Socialization:Request_ChangeHeadIcon(head_icon_id, local_resp)
  return self._profile_system:Request_ChangeHeadIcon(head_icon_id, local_resp)
end

function SM_Common_Socialization:Request_ChangeHeadFrame(head_frame_id, local_resp)
  return self._profile_system:Request_ChangeHeadFrame(head_frame_id, local_resp)
end

function SM_Common_Socialization:Request_ChangeTitle(title_id, local_resp)
  return self._profile_system:Request_ChangeTitle(title_id, local_resp)
end

function SM_Common_Socialization:Request_ChangeDecoration(decoration_id, local_resp)
  return self._profile_system:Request_ChangeDecoration(decoration_id, local_resp)
end

function SM_Common_Socialization:Request_ChangeIntroduction(introduction, local_resp)
  return self._profile_system:Request_ChangeIntroduction(introduction, local_resp)
end

function SM_Common_Socialization:Request_ChangeDisplayCharacters(inst_id_list, local_resp)
  return self._profile_system:Request_ChangeDisplayCharacters(inst_id_list, local_resp)
end

function SM_Common_Socialization:RegisterPlayerNameChangedDelegate(lua_object, callback, ...)
  return self._profile_system:RegisterPlayerNameChangedDelegate(lua_object, callback, ...)
end

function SM_Common_Socialization:UnRegisterPlayerNameChangedDelegate(bind_id)
  self._profile_system:UnRegisterPlayerNameChangedDelegate(bind_id)
end

function SM_Common_Socialization:RegisterPlayerFamilyRoleNameChangedDelegate(lua_object, callback, ...)
  return self._profile_system:RegisterPlayerFamilyRoleNameChangedDelegate(lua_object, callback, ...)
end

function SM_Common_Socialization:UnRegisterPlayerFamilyRoleNameChangedDelegate(bind_id)
  self._profile_system:UnRegisterPlayerFamilyRoleNameChangedDelegate(bind_id)
end

function SM_Common_Socialization:RegisterPlayerHeadIconChangedDelegate(lua_object, callback, ...)
  return self._profile_system:RegisterPlayerHeadIconChangedDelegate(lua_object, callback, ...)
end

function SM_Common_Socialization:UnRegisterPlayerHeadIconChangedDelegate(bind_id)
  self._profile_system:UnRegisterPlayerHeadIconChangedDelegate(bind_id)
end

function SM_Common_Socialization:RegisterPlayerHeadFrameChangedDelegate(lua_object, callback, ...)
  return self._profile_system:RegisterPlayerHeadFrameChangedDelegate(lua_object, callback, ...)
end

function SM_Common_Socialization:UnRegisterPlayerHeadFrameChangedDelegate(bind_id)
  self._profile_system:UnRegisterPlayerHeadFrameChangedDelegate(bind_id)
end

function SM_Common_Socialization:RegisterPlayerTitleChangedDelegate(lua_object, callback, ...)
  return self._profile_system:RegisterPlayerTitleChangedDelegate(lua_object, callback, ...)
end

function SM_Common_Socialization:UnRegisterPlayerTitleChangedDelegate(bind_id)
  self._profile_system:UnRegisterPlayerTitleChangedDelegate(bind_id)
end

function SM_Common_Socialization:RegisterPlayerDecorationChangedDelegate(lua_object, callback, ...)
  return self._profile_system:RegisterPlayerDecorationChangedDelegate(lua_object, callback, ...)
end

function SM_Common_Socialization:UnRegisterPlayerDecorationChangedDelegate(bind_id)
  self._profile_system:UnRegisterPlayerDecorationChangedDelegate(bind_id)
end

function SM_Common_Socialization:RegisterPlayerIntroductionChangedDelegate(lua_object, callback, ...)
  return self._profile_system:RegisterPlayerIntroductionChangedDelegate(lua_object, callback, ...)
end

function SM_Common_Socialization:UnRegisterPlayerIntroductionChangedDelegate(bind_id)
  self._profile_system:UnRegisterPlayerIntroductionChangedDelegate(bind_id)
end

function SM_Common_Socialization:RegisterPlayerDisplayCharactersChangedDelegate(lua_object, callback, ...)
  return self._profile_system:RegisterPlayerDisplayCharactersChangedDelegate(lua_object, callback, ...)
end

function SM_Common_Socialization:UnRegisterPlayerDisplayCharactersChangedDelegate(bind_id)
  self._profile_system:UnRegisterPlayerDisplayCharactersChangedDelegate(bind_id)
end

function SM_Common_Socialization:RegisterPlayerHeadIconUnlockedDelegate(lua_object, callback, ...)
  return self._profile_system:RegisterPlayerHeadIconUnlockedDelegate(lua_object, callback, ...)
end

function SM_Common_Socialization:UnRegisterPlayerHeadIconUnlockedDelegate(bind_id)
  self._profile_system:UnRegisterPlayerHeadIconUnlockedDelegate(bind_id)
end

function SM_Common_Socialization:RegisterPlayerHeadFrameUnlockedDelegate(lua_object, callback, ...)
  return self._profile_system:RegisterPlayerHeadFrameUnlockedDelegate(lua_object, callback, ...)
end

function SM_Common_Socialization:UnRegisterPlayerHeadFrameUnlockedDelegate(bind_id)
  self._profile_system:UnRegisterPlayerHeadFrameUnlockedDelegate(bind_id)
end

function SM_Common_Socialization:RegisterPlayerTitleUnlockedDelegate(lua_object, callback, ...)
  return self._profile_system:RegisterPlayerTitleUnlockedDelegate(lua_object, callback, ...)
end

function SM_Common_Socialization:UnRegisterPlayerTitleUnlockedDelegate(bind_id)
  self._profile_system:UnRegisterPlayerTitleUnlockedDelegate(bind_id)
end

function SM_Common_Socialization:RegisterPlayerDecorationUnlockedDelegate(lua_object, callback, ...)
  return self._profile_system:RegisterPlayerDecorationUnlockedDelegate(lua_object, callback, ...)
end

function SM_Common_Socialization:UnRegisterPlayerDecorationUnlockedDelegate(bind_id)
  self._profile_system:UnRegisterPlayerDecorationUnlockedDelegate(bind_id)
end

function SM_Common_Socialization:_OnFriendSettingsChanged()
  _SP.OtherSettingSystem:OnSyncSocialSettings()
end

function SM_Common_Socialization:_OnFriendSettingUpdateResult()
  _SP.OtherSettingSystem:OnSyncSocialSettings()
end

function SM_Common_Socialization:IsPSCrossPlayRestricted()
  return self._friend_system:IsPSCrossPlayRestricted()
end

function SM_Common_Socialization:IsPSCommunicationRestricted()
  return self._friend_system:IsPSCommunicationRestricted()
end

function SM_Common_Socialization:IsFriendSettingModificationRestricted()
  local UserEligibilitySystem = _SP.UserEligibilitySystem
  local bSDKSocialRestricted = nil ~= UserEligibilitySystem and type(UserEligibilitySystem.IsSocialRestricted) == "function" and UserEligibilitySystem:IsSocialRestricted() == true
  return bSDKSocialRestricted or true == self:IsPSCommunicationRestricted()
end

function SM_Common_Socialization:ApplyPSCommunicationRestrictedState(bRestricted)
  return self._friend_system:ApplyPSCommunicationRestrictedState(bRestricted)
end

function SM_Common_Socialization:ApplyPSCrossPlayRestrictedSetting(bRestricted)
  return self._friend_system:ApplyPSCrossPlayRestrictedSetting(bRestricted)
end

function SM_Common_Socialization:GetFriendSettingList()
  return self._friend_system:GetFriendSettingList()
end

function SM_Common_Socialization:GetFriendSettingValue(SettingType)
  return self._friend_system:GetFriendSettingValue(SettingType)
end

function SM_Common_Socialization:Request_FriendSettingList()
  return self._friend_system:Request_FriendSettingList()
end

function SM_Common_Socialization:Request_FriendSettingGet(SettingType)
  return self._friend_system:Request_FriendSettingGet(SettingType)
end

function SM_Common_Socialization:Request_FriendSettingUpdate(SettingType, Value)
  return self._friend_system:Request_FriendSettingUpdate(SettingType, Value)
end

function SM_Common_Socialization:Request_SetPSCrossPlayRestrictedSetting(bRestricted)
  return self._friend_system:Request_SetPSCrossPlayRestrictedSetting(bRestricted)
end

function SM_Common_Socialization:Request_SetPSCommunicationRestricted(bRestricted)
  return self._friend_system:Request_SetPSCommunicationRestricted(bRestricted)
end

function SM_Common_Socialization:Request_PSCommunicationRestrictionStatus(bShowRestrictionDialog)
  return self._friend_system:Request_PSCommunicationRestrictionStatus(bShowRestrictionDialog)
end

function SM_Common_Socialization:IsPSProfile(ProfileData)
  return self._friend_system:IsPSProfile(ProfileData)
end

function SM_Common_Socialization:GetInGameFriendList()
  return self._friend_system:GetInGameFriendList()
end

function SM_Common_Socialization:GetFriendRelationCount()
  return self._friend_system:GetFriendRelationCount()
end

function SM_Common_Socialization:GetInGameBlacklist()
  return self._friend_system:GetInGameBlacklist()
end

function SM_Common_Socialization:GetBlacklistRelationCount()
  return self._friend_system:GetBlacklistRelationCount()
end

function SM_Common_Socialization:CanSendFriendApply(TargetData)
  return self._friend_system:CanSendFriendApply(TargetData)
end

function SM_Common_Socialization:CanAddFriend()
  return self._friend_system:CanAddFriend()
end

function SM_Common_Socialization:CanEditProfile()
  return self._profile_system:CanEditProfile()
end

function SM_Common_Socialization:CanRename()
  return self._profile_system:CanRename()
end

function SM_Common_Socialization:CanRenameFamilyRole()
  return self._profile_system:CanRenameFamilyRole()
end

function SM_Common_Socialization:CanSendChat()
  return self._chat_system:CanSendChat()
end

function SM_Common_Socialization:RegisterOnPSCrossPlayRestrictedChangedDelegate(LuaObject, Callback, ...)
  return self._friend_system:RegisterOnPSCrossPlayRestrictedChangedDelegate(LuaObject, Callback, ...)
end

function SM_Common_Socialization:UnRegisterOnPSCrossPlayRestrictedChangedDelegate(BindID)
  self._friend_system:UnRegisterOnPSCrossPlayRestrictedChangedDelegate(BindID)
end

function SM_Common_Socialization:RegisterOnPSCommunicationRestrictedChangedDelegate(LuaObject, Callback, ...)
  return self._friend_system:RegisterOnPSCommunicationRestrictedChangedDelegate(LuaObject, Callback, ...)
end

function SM_Common_Socialization:UnRegisterOnPSCommunicationRestrictedChangedDelegate(BindID)
  self._friend_system:UnRegisterOnPSCommunicationRestrictedChangedDelegate(BindID)
end

function SM_Common_Socialization:GetFriendList()
  return self._friend_system:GetFriendList()
end

function SM_Common_Socialization:FilterFriendList(Keyword)
  return self._friend_system:FilterFriendList(Keyword)
end

function SM_Common_Socialization:GetFriendData(UID)
  return self._friend_system:GetFriendData(UID)
end

function SM_Common_Socialization:GetCachedProfileVisibility(UID)
  return self._friend_system:GetCachedProfileVisibility(UID)
end

function SM_Common_Socialization:CanViewProfile(UID, Visibility)
  return self._friend_system:CanViewProfile(UID, Visibility)
end

function SM_Common_Socialization:GetReceivedFriendApplyList()
  return self._friend_system:GetReceivedFriendApplyList()
end

function SM_Common_Socialization:GetSentFriendApplyList()
  return self._friend_system:GetSentFriendApplyList()
end

function SM_Common_Socialization:HasSentFriendApply(UID)
  return self._friend_system:HasSentFriendApply(UID)
end

function SM_Common_Socialization:GetBlacklist()
  return self._friend_system:GetBlacklist()
end

function SM_Common_Socialization:GetPSFriendList()
  return self._friend_system:GetPSFriendList()
end

function SM_Common_Socialization:ShowPSPlayerProfile(TargetAccountId)
  local PSApiSystem = _SP.PSApiSystem
  if nil == PSApiSystem or type(PSApiSystem.ShowPlayerProfile) ~= "function" then
    _SP.Logger.LogWarn("[Socialization][PS][Profile][PLATFORM_REQUEST] PSApiSystem.ShowPlayerProfile is unavailable result=-1")
    return -1
  end
  _SP.Logger.LogFormat("[Socialization][PS][Profile][PLATFORM_REQUEST] ShowPlayerProfile")
  local Result = PSApiSystem:ShowPlayerProfile(TargetAccountId)
  if 0 == Result then
    _SP.Logger.LogFormat("[Socialization][PS][Profile][PLATFORM_RESPONSE] result=%s", tostring(Result))
  else
    _SP.Logger.LogWarn("[Socialization][PS][Profile][PLATFORM_RESPONSE] result=%s", tostring(Result))
  end
  return Result
end

function SM_Common_Socialization:GetPSBlacklist()
  return self._friend_system:GetPSBlacklist()
end

function SM_Common_Socialization:Request_PSFriendList(bForceRefresh)
  return self._friend_system:Request_PSFriendList(bForceRefresh)
end

function SM_Common_Socialization:Request_PSBlacklist(bForceRefresh)
  return self._friend_system:Request_PSBlacklist(bForceRefresh)
end

function SM_Common_Socialization:Mock_LoadDefaultPSNData()
  return self._friend_system:Mock_LoadDefaultPSNData()
end

function SM_Common_Socialization:Mock_SetPSNData(FriendChannelUIDList, BlacklistChannelUIDList, FriendDataMap, BlacklistDataMap, FriendResult, BlacklistResult, Options)
  return self._friend_system:SetMockPSNData(FriendChannelUIDList, BlacklistChannelUIDList, FriendDataMap, BlacklistDataMap, FriendResult, BlacklistResult, Options)
end

function SM_Common_Socialization:Mock_NotifyPSNChanged(Kind)
  return self._friend_system:NotifyMockPSNChanged(Kind)
end

function SM_Common_Socialization:IsPSFriendListReady()
  return self._friend_system:IsPSFriendListReady()
end

function SM_Common_Socialization:IsPSBlacklistReady()
  return self._friend_system:IsPSBlacklistReady()
end

function SM_Common_Socialization:IsPSFriendListDirty()
  return self._friend_system:IsPSFriendListDirty()
end

function SM_Common_Socialization:GetPSFriendListHasMore()
  return self._friend_system:GetPSFriendListHasMore()
end

function SM_Common_Socialization:IsPSFriendListRequestPending()
  return self._friend_system:IsPSFriendListRequestPending()
end

function SM_Common_Socialization:IsPSBlacklistDirty()
  return self._friend_system:IsPSBlacklistDirty()
end

function SM_Common_Socialization:SetPSListSyncOnBlacklistChanged(bEnabled)
  return self._friend_system:SetPSListSyncOnBlacklistChanged(bEnabled)
end

function SM_Common_Socialization:GetPSListSyncOnBlacklistChanged()
  return self._friend_system:GetPSListSyncOnBlacklistChanged()
end

function SM_Common_Socialization:IsInPSBlacklist(UID)
  return self._friend_system:IsInPSBlacklist(UID)
end

function SM_Common_Socialization:GetPSMaxFriendCount()
  return self._friend_system:GetPSMaxFriendCount()
end

function SM_Common_Socialization:GetPSMaxBlacklistCount()
  return self._friend_system:GetPSMaxBlacklistCount()
end

function SM_Common_Socialization:GetFriendSearchResultList()
  return self._friend_system:GetFriendSearchResultList()
end

function SM_Common_Socialization:GetFriendSearchPageIndex()
  return self._friend_system:GetFriendSearchPageIndex()
end

function SM_Common_Socialization:GetFriendSearchHasMore()
  return self._friend_system:GetFriendSearchHasMore()
end

function SM_Common_Socialization:GetFriendSearchPageSize()
  return self._friend_system:GetFriendSearchPageSize()
end

function SM_Common_Socialization:GetAllowRecommend()
  return self._friend_system:GetAllowRecommend()
end

function SM_Common_Socialization:CanReceiveFriendApply()
  return self._friend_system:CanReceiveFriendApply()
end

function SM_Common_Socialization:CanReceiveFriendRecommend()
  return self._friend_system:CanReceiveFriendRecommend()
end

function SM_Common_Socialization:GetProfileVisibility()
  return self._friend_system:GetProfileVisibility()
end

function SM_Common_Socialization:ApplyFriendSetting(SettingType, Value)
  return self._friend_system:ApplyFriendSetting(SettingType, Value)
end

function SM_Common_Socialization:RegisterFriendPendingWaiting(Key, Handle)
  return self._friend_system:RegisterFriendPendingWaiting(Key, Handle)
end

function SM_Common_Socialization:IsFriendInitialRequestPending(Key)
  return self._friend_system:IsFriendInitialRequestPending(Key)
end

function SM_Common_Socialization:GetRecommendedFriendList()
  return self._friend_system:GetRecommendedFriendList()
end

function SM_Common_Socialization:IsFriendListReady()
  return self._friend_system:IsFriendListReady()
end

function SM_Common_Socialization:GetMaxFriendCount()
  return self._friend_system:GetMaxFriendCount()
end

function SM_Common_Socialization:GetRemarkNameLength()
  return self._friend_system:GetRemarkNameLength()
end

function SM_Common_Socialization:GetFilterFriendKeywordLength()
  return self._friend_system:GetFilterFriendKeywordLength()
end

function SM_Common_Socialization:GetSearchFriendKeywordLength()
  return self._friend_system:GetSearchFriendKeywordLength()
end

function SM_Common_Socialization:GetMaxFriendApplyCount()
  return self._friend_system:GetMaxFriendApplyCount()
end

function SM_Common_Socialization:GetFriendApplyExpireDuration()
  return self._friend_system:GetFriendApplyExpireDuration()
end

function SM_Common_Socialization:GetMaxBlacklistCount()
  return self._friend_system:GetMaxBlacklistCount()
end

function SM_Common_Socialization:GetRecommendFriendCount()
  return self._friend_system:GetRecommendFriendCount()
end

function SM_Common_Socialization:GetRecommendRefreshCD()
  return self._friend_system:GetRecommendRefreshCD()
end

function SM_Common_Socialization:GetRecommendRefreshRemaining()
  return self._friend_system:GetRecommendRefreshRemaining()
end

function SM_Common_Socialization:GetRecommendRepeatCD()
  return self._friend_system:GetRecommendRepeatCD()
end

function SM_Common_Socialization:Request_FriendList()
  self._friend_system:Request_FriendList()
end

function SM_Common_Socialization:Request_ReceivedFriendApplyList()
  self._friend_system:Request_ReceivedFriendApplyList()
end

function SM_Common_Socialization:Request_SentFriendApplyList()
  self._friend_system:Request_SentFriendApplyList()
end

function SM_Common_Socialization:Request_Blacklist()
  self._friend_system:Request_Blacklist()
end

function SM_Common_Socialization:Request_SearchFriend(Keyword)
  self._friend_system:Request_SearchFriend(Keyword)
end

function SM_Common_Socialization:Request_NextSearchFriendPage()
  return self._friend_system:Request_NextSearchFriendPage()
end

function SM_Common_Socialization:Request_RecommendFriendList(bInitialRequest)
  self._friend_system:Request_RecommendFriendList(bInitialRequest)
end

function SM_Common_Socialization:Request_ApplyFriend(UID)
  self._friend_system:Request_ApplyFriend(UID)
end

function SM_Common_Socialization:Request_HandleFriendApply(UIDList, bAccept)
  self._friend_system:Request_HandleFriendApply(UIDList, bAccept)
end

function SM_Common_Socialization:Request_RemoveFriend(UID)
  self._friend_system:Request_RemoveFriend(UID)
end

function SM_Common_Socialization:Request_UpdateFriendRemarkName(UID, RemarkName)
  self._friend_system:Request_UpdateFriendRemarkName(UID, RemarkName)
end

function SM_Common_Socialization:Request_AddToBlacklist(UID)
  self._friend_system:Request_AddToBlacklist(UID)
end

function SM_Common_Socialization:Request_RemoveFromBlacklist(UID)
  self._friend_system:Request_RemoveFromBlacklist(UID)
end

function SM_Common_Socialization:Request_QueryFriendRelation(UIDList)
  return self._friend_system:Request_QueryFriendRelation(UIDList)
end

function SM_Common_Socialization:RegisterOnFriendListChangedDelegate(LuaObject, Callback, ...)
  return self._friend_system:RegisterOnFriendListChangedDelegate(LuaObject, Callback, ...)
end

function SM_Common_Socialization:UnRegisterOnFriendListChangedDelegate(BindID)
  self._friend_system:UnRegisterOnFriendListChangedDelegate(BindID)
end

function SM_Common_Socialization:RegisterOnReceivedFriendApplyListChangedDelegate(LuaObject, Callback, ...)
  return self._friend_system:RegisterOnReceivedFriendApplyListChangedDelegate(LuaObject, Callback, ...)
end

function SM_Common_Socialization:UnRegisterOnReceivedFriendApplyListChangedDelegate(BindID)
  self._friend_system:UnRegisterOnReceivedFriendApplyListChangedDelegate(BindID)
end

function SM_Common_Socialization:RegisterOnSentFriendApplyListChangedDelegate(LuaObject, Callback, ...)
  return self._friend_system:RegisterOnSentFriendApplyListChangedDelegate(LuaObject, Callback, ...)
end

function SM_Common_Socialization:UnRegisterOnSentFriendApplyListChangedDelegate(BindID)
  self._friend_system:UnRegisterOnSentFriendApplyListChangedDelegate(BindID)
end

function SM_Common_Socialization:RegisterOnBlacklistChangedDelegate(LuaObject, Callback, ...)
  return self._friend_system:RegisterOnBlacklistChangedDelegate(LuaObject, Callback, ...)
end

function SM_Common_Socialization:UnRegisterOnBlacklistChangedDelegate(BindID)
  self._friend_system:UnRegisterOnBlacklistChangedDelegate(BindID)
end

function SM_Common_Socialization:RegisterOnPSFriendListChangedDelegate(LuaObject, Callback, ...)
  return self._friend_system:RegisterOnPSFriendListChangedDelegate(LuaObject, Callback, ...)
end

function SM_Common_Socialization:UnRegisterOnPSFriendListChangedDelegate(BindID)
  self._friend_system:UnRegisterOnPSFriendListChangedDelegate(BindID)
end

function SM_Common_Socialization:RegisterOnPSBlacklistChangedDelegate(LuaObject, Callback, ...)
  return self._friend_system:RegisterOnPSBlacklistChangedDelegate(LuaObject, Callback, ...)
end

function SM_Common_Socialization:UnRegisterOnPSBlacklistChangedDelegate(BindID)
  self._friend_system:UnRegisterOnPSBlacklistChangedDelegate(BindID)
end

function SM_Common_Socialization:RegisterOnFriendSearchResultChangedDelegate(LuaObject, Callback, ...)
  return self._friend_system:RegisterOnFriendSearchResultChangedDelegate(LuaObject, Callback, ...)
end

function SM_Common_Socialization:UnRegisterOnFriendSearchResultChangedDelegate(BindID)
  self._friend_system:UnRegisterOnFriendSearchResultChangedDelegate(BindID)
end

function SM_Common_Socialization:RegisterOnRecommendedFriendListChangedDelegate(LuaObject, Callback, ...)
  return self._friend_system:RegisterOnRecommendedFriendListChangedDelegate(LuaObject, Callback, ...)
end

function SM_Common_Socialization:UnRegisterOnRecommendedFriendListChangedDelegate(BindID)
  self._friend_system:UnRegisterOnRecommendedFriendListChangedDelegate(BindID)
end

function SM_Common_Socialization:RegisterOnRecommendFriendListResultDelegate(LuaObject, Callback, ...)
  return self._friend_system:RegisterOnRecommendFriendListResultDelegate(LuaObject, Callback, ...)
end

function SM_Common_Socialization:UnRegisterOnRecommendFriendListResultDelegate(BindID)
  self._friend_system:UnRegisterOnRecommendFriendListResultDelegate(BindID)
end

function SM_Common_Socialization:RegisterOnApplyFriendResultDelegate(LuaObject, Callback, ...)
  return self._friend_system:RegisterOnApplyFriendResultDelegate(LuaObject, Callback, ...)
end

function SM_Common_Socialization:UnRegisterOnApplyFriendResultDelegate(BindID)
  self._friend_system:UnRegisterOnApplyFriendResultDelegate(BindID)
end

function SM_Common_Socialization:RegisterOnHandleFriendApplyResultDelegate(LuaObject, Callback, ...)
  return self._friend_system:RegisterOnHandleFriendApplyResultDelegate(LuaObject, Callback, ...)
end

function SM_Common_Socialization:UnRegisterOnHandleFriendApplyResultDelegate(BindID)
  self._friend_system:UnRegisterOnHandleFriendApplyResultDelegate(BindID)
end

function SM_Common_Socialization:RegisterOnRemoveFriendResultDelegate(LuaObject, Callback, ...)
  return self._friend_system:RegisterOnRemoveFriendResultDelegate(LuaObject, Callback, ...)
end

function SM_Common_Socialization:UnRegisterOnRemoveFriendResultDelegate(BindID)
  self._friend_system:UnRegisterOnRemoveFriendResultDelegate(BindID)
end

function SM_Common_Socialization:RegisterOnUpdateFriendRemarkNameResultDelegate(LuaObject, Callback, ...)
  return self._friend_system:RegisterOnUpdateFriendRemarkNameResultDelegate(LuaObject, Callback, ...)
end

function SM_Common_Socialization:UnRegisterOnUpdateFriendRemarkNameResultDelegate(BindID)
  self._friend_system:UnRegisterOnUpdateFriendRemarkNameResultDelegate(BindID)
end

function SM_Common_Socialization:RegisterOnAddToBlacklistResultDelegate(LuaObject, Callback, ...)
  return self._friend_system:RegisterOnAddToBlacklistResultDelegate(LuaObject, Callback, ...)
end

function SM_Common_Socialization:UnRegisterOnAddToBlacklistResultDelegate(BindID)
  self._friend_system:UnRegisterOnAddToBlacklistResultDelegate(BindID)
end

function SM_Common_Socialization:RegisterOnRemoveFromBlacklistResultDelegate(LuaObject, Callback, ...)
  return self._friend_system:RegisterOnRemoveFromBlacklistResultDelegate(LuaObject, Callback, ...)
end

function SM_Common_Socialization:UnRegisterOnRemoveFromBlacklistResultDelegate(BindID)
  self._friend_system:UnRegisterOnRemoveFromBlacklistResultDelegate(BindID)
end

function SM_Common_Socialization:RegisterOnFriendRelationQueryResultDelegate(LuaObject, Callback, ...)
  return self._friend_system:RegisterOnFriendRelationQueryResultDelegate(LuaObject, Callback, ...)
end

function SM_Common_Socialization:UnRegisterOnFriendRelationQueryResultDelegate(BindID)
  self._friend_system:UnRegisterOnFriendRelationQueryResultDelegate(BindID)
end

function SM_Common_Socialization:RegisterOnFriendSettingsChangedDelegate(LuaObject, Callback, ...)
  return self._friend_system:RegisterOnFriendSettingsChangedDelegate(LuaObject, Callback, ...)
end

function SM_Common_Socialization:UnRegisterOnFriendSettingsChangedDelegate(BindID)
  self._friend_system:UnRegisterOnFriendSettingsChangedDelegate(BindID)
end

function SM_Common_Socialization:RegisterOnFriendSettingUpdateResultDelegate(LuaObject, Callback, ...)
  return self._friend_system:RegisterOnFriendSettingUpdateResultDelegate(LuaObject, Callback, ...)
end

function SM_Common_Socialization:UnRegisterOnFriendSettingUpdateResultDelegate(BindID)
  self._friend_system:UnRegisterOnFriendSettingUpdateResultDelegate(BindID)
end

function SM_Common_Socialization:GetChatConversationList()
  return self._chat_system:GetChatConversationList()
end

function SM_Common_Socialization:GetChatConversationData(peer_role_id)
  return self._chat_system:GetChatConversationData(peer_role_id)
end

function SM_Common_Socialization:GetChatMessageList(peer_role_id)
  return self._chat_system:GetChatMessageList(peer_role_id)
end

function SM_Common_Socialization:GetChatHistoryHasMore(peer_role_id)
  return self._chat_system:GetChatHistoryHasMore(peer_role_id)
end

function SM_Common_Socialization:IsChatConversationListReady()
  return self._chat_system:IsChatConversationListReady()
end

function SM_Common_Socialization:GetChatTextLengthLimit()
  return self._chat_system:GetChatTextLengthLimit()
end

function SM_Common_Socialization:CheckChatTextTooLong(text)
  return self._chat_system:CheckChatTextTooLong(text)
end

function SM_Common_Socialization:GetInitialHistoryMessageCount()
  return self._chat_system:GetInitialHistoryMessageCount()
end

function SM_Common_Socialization:GetHistoryPageMessageCount()
  return self._chat_system:GetHistoryPageMessageCount()
end

function SM_Common_Socialization:GetSendMessageCooldownSeconds()
  return self._chat_system:GetSendMessageCooldownSeconds()
end

function SM_Common_Socialization:GetPullMessageCooldownSeconds()
  return self._chat_system:GetPullMessageCooldownSeconds()
end

function SM_Common_Socialization:GetSendMessageCooldownRemaining(peer_role_id)
  return self._chat_system:GetSendMessageCooldownRemaining(peer_role_id)
end

function SM_Common_Socialization:GetPullMessageCooldownRemaining(peer_role_id)
  return self._chat_system:GetPullMessageCooldownRemaining(peer_role_id)
end

function SM_Common_Socialization:Request_ChatConversationList()
  return self._chat_system:Request_ChatConversationList()
end

function SM_Common_Socialization:Request_CreateChatConversation(peer_role_id)
  return self._chat_system:Request_CreateChatConversation(peer_role_id)
end

function SM_Common_Socialization:Request_DeleteChatConversation(peer_role_id)
  return self._chat_system:Request_DeleteChatConversation(peer_role_id)
end

function SM_Common_Socialization:Request_ChatMessageList(peer_role_id, from_seq, count)
  return self._chat_system:Request_ChatMessageList(peer_role_id, from_seq, count)
end

function SM_Common_Socialization:Request_InitialChatMessageList(peer_role_id)
  return self._chat_system:Request_InitialChatMessageList(peer_role_id)
end

function SM_Common_Socialization:Request_OlderChatMessageList(peer_role_id)
  return self._chat_system:Request_OlderChatMessageList(peer_role_id)
end

function SM_Common_Socialization:Request_SendChatText(peer_role_id, content)
  return self._chat_system:Request_SendChatText(peer_role_id, content)
end

function SM_Common_Socialization:GM_BatchSendChatText(peer_role_id, content, count)
  return self._chat_system:GM_BatchSendChatText(peer_role_id, content, count)
end

function SM_Common_Socialization:Request_SendChatEmoji(peer_role_id, emoji_id)
  return self._chat_system:Request_SendChatEmoji(peer_role_id, emoji_id)
end

function SM_Common_Socialization:Request_ClearChatUnread(peer_role_id)
  return self._chat_system:Request_ClearChatUnread(peer_role_id)
end

function SM_Common_Socialization:ApplyChatConversationListResponse(msg)
  return self._chat_system:ApplyChatConversationListResponse(msg)
end

function SM_Common_Socialization:ApplyCreateChatConversationResponse(msg, request_peer_role_id)
  return self._chat_system:ApplyCreateChatConversationResponse(msg, request_peer_role_id)
end

function SM_Common_Socialization:ApplyDeleteChatConversationResponse(msg)
  return self._chat_system:ApplyDeleteChatConversationResponse(msg)
end

function SM_Common_Socialization:ApplyChatMessageListResponse(msg)
  return self._chat_system:ApplyChatMessageListResponse(msg)
end

function SM_Common_Socialization:ApplySendChatMessageResponse(msg, request_peer_role_id)
  return self._chat_system:ApplySendChatMessageResponse(msg, request_peer_role_id)
end

function SM_Common_Socialization:ApplyDeleteChatConversationNotify(msg)
  return self._chat_system:ApplyDeleteChatConversationNotify(msg)
end

function SM_Common_Socialization:ApplyChatMessageNotify(msg)
  return self._chat_system:ApplyChatMessageNotify(msg)
end

function SM_Common_Socialization:ApplyClearChatUnreadResponse(msg)
  return self._chat_system:ApplyClearChatUnreadResponse(msg)
end

function SM_Common_Socialization:RegisterOnChatConversationListChangedDelegate(LuaObject, Callback, ...)
  return self._chat_system:RegisterOnChatConversationListChangedDelegate(LuaObject, Callback, ...)
end

function SM_Common_Socialization:UnRegisterOnChatConversationListChangedDelegate(BindID)
  self._chat_system:UnRegisterOnChatConversationListChangedDelegate(BindID)
end

function SM_Common_Socialization:RegisterOnChatMessageListChangedDelegate(LuaObject, Callback, ...)
  return self._chat_system:RegisterOnChatMessageListChangedDelegate(LuaObject, Callback, ...)
end

function SM_Common_Socialization:UnRegisterOnChatMessageListChangedDelegate(BindID)
  self._chat_system:UnRegisterOnChatMessageListChangedDelegate(BindID)
end

function SM_Common_Socialization:RegisterOnChatCreateConversationResultDelegate(LuaObject, Callback, ...)
  return self._chat_system:RegisterOnChatCreateConversationResultDelegate(LuaObject, Callback, ...)
end

function SM_Common_Socialization:UnRegisterOnChatCreateConversationResultDelegate(BindID)
  self._chat_system:UnRegisterOnChatCreateConversationResultDelegate(BindID)
end

function SM_Common_Socialization:RegisterOnChatDeleteConversationResultDelegate(LuaObject, Callback, ...)
  return self._chat_system:RegisterOnChatDeleteConversationResultDelegate(LuaObject, Callback, ...)
end

function SM_Common_Socialization:UnRegisterOnChatDeleteConversationResultDelegate(BindID)
  self._chat_system:UnRegisterOnChatDeleteConversationResultDelegate(BindID)
end

function SM_Common_Socialization:RegisterOnChatHistoryResultDelegate(LuaObject, Callback, ...)
  return self._chat_system:RegisterOnChatHistoryResultDelegate(LuaObject, Callback, ...)
end

function SM_Common_Socialization:UnRegisterOnChatHistoryResultDelegate(BindID)
  self._chat_system:UnRegisterOnChatHistoryResultDelegate(BindID)
end

function SM_Common_Socialization:RegisterOnChatSendMessageResultDelegate(LuaObject, Callback, ...)
  return self._chat_system:RegisterOnChatSendMessageResultDelegate(LuaObject, Callback, ...)
end

function SM_Common_Socialization:UnRegisterOnChatSendMessageResultDelegate(BindID)
  self._chat_system:UnRegisterOnChatSendMessageResultDelegate(BindID)
end

function SM_Common_Socialization:Mock_LoadDefaultChatData(base_peer_role_id)
  return self._chat_system:Mock_LoadDefaultChatData(base_peer_role_id)
end

function SM_Common_Socialization:Mock_NotifyIncomingChatText(peer_role_id, content)
  return self._chat_system:Mock_NotifyIncomingChatText(peer_role_id, content)
end

function SM_Common_Socialization:Mock_NotifyIncomingChatEmoji(peer_role_id, emoji_id)
  return self._chat_system:Mock_NotifyIncomingChatEmoji(peer_role_id, emoji_id)
end

function SM_Common_Socialization:Mock_ClearChatData()
  return self._chat_system:Mock_ClearChatData()
end

function SM_Common_Socialization:GetReportTypeList()
  return self._report_system:GetReportTypeList()
end

function SM_Common_Socialization:GetReportReasonList(ReportTypeID)
  return self._report_system:GetReportReasonList(ReportTypeID)
end

function SM_Common_Socialization:GetReportConfigValue(Key)
  return self._report_system:GetReportConfigValue(Key)
end

function SM_Common_Socialization:GetChatEvidenceCandidates(TargetUID)
  return self._report_system:GetChatEvidenceCandidates(TargetUID)
end

function SM_Common_Socialization:Request_ChatEvidenceCandidates(TargetUID)
  return self._report_system:RequestChatEvidenceCandidates(TargetUID)
end

function SM_Common_Socialization:SetReportTransport(Transport)
  return self._report_system:SetReportTransport(Transport)
end

function SM_Common_Socialization:Request_Report(Request)
  return self._report_system:Request_Report(Request)
end

function SM_Common_Socialization:GetReportCooldownRemaining()
  return self._report_system:GetReportCooldownRemaining()
end

function SM_Common_Socialization:IsReportRequestInFlight()
  return self._report_system:IsReportRequestInFlight()
end

function SM_Common_Socialization:GM_PrintReportConfig()
  self._report_system:GM_PrintConfig()
end

function SM_Common_Socialization:GM_PrintReportState()
  self._report_system:GM_PrintState()
end

function SM_Common_Socialization:GM_PrintReportEvidenceCandidates(Param1)
  self._report_system:GM_PrintEvidenceCandidates(Param1)
end

function SM_Common_Socialization:GM_SetReportMockTransport(Param1)
  self._report_system:GM_SetMockTransport(Param1)
end

function SM_Common_Socialization:GM_SubmitReport(Param1)
  self._report_system:GM_Submit(Param1)
end

function SM_Common_Socialization:RegisterOnReportResultDelegate(LuaObject, Callback, ...)
  return self._report_system.OnReportResult:Register(LuaObject, Callback, ...)
end

function SM_Common_Socialization:UnRegisterOnReportResultDelegate(BindID)
  self._report_system.OnReportResult:UnRegister(BindID)
end

function SM_Common_Socialization:GetStringLength(Text)
  if type(Text) ~= "string" then
    return 0
  end
  local GetUtf8CharLength = _SP.SPUtil.GetUtf8CharLength
  local Length = 0
  local Index = 1
  while Index <= #Text do
    local CharLength = GetUtf8CharLength(string.byte(Text, Index))
    if CharLength > 1 then
      Length = Length + 2
    else
      Length = Length + 1
    end
    Index = Index + CharLength
  end
  return Length
end

function SM_Common_Socialization:BorrowTempTable(no_log)
  if self.TempTablePool == nil then
    self.TempTablePool = require("Util/BusinessUtil/TempTablePool").New("Socialization")
  end
  return self.TempTablePool:BorrowTempTable(not self:GetEnableDebug() or no_log)
end

function SM_Common_Socialization:ReturnTempTable(temp_table, no_log)
  if self.TempTablePool == nil then
    return
  end
  self.TempTablePool:ReturnTempTable(temp_table, not self:GetEnableDebug() or no_log)
end

function SM_Common_Socialization:RecursiveReturnTempTable(temp_table, no_log)
  if self.TempTablePool == nil then
    return
  end
  self.TempTablePool:RecursiveReturnTempTable(temp_table, not self:GetEnableDebug() or no_log)
end

function SM_Common_Socialization:OnProtocolErrorCode(error_code)
  if self.PopupModule ~= nil then
    self.PopupModule:ShowErrorCodeToast(error_code)
  else
    _SP.Logger.LogError("SM_Common_Socialization:OnProtocolErrorCode: %s", tostring(error_code))
  end
end

function SM_Common_Socialization:ShowNameCheckUnavailableToast()
  if self.PopupModule ~= nil then
    self.PopupModule:ShowToastWidgetByID(self.SubModuleConfig.NameCheckUnavailableToastID)
  else
    _SP.Logger.LogError("SM_Common_Socialization:ShowNameCheckUnavailableToast: Popup module not found")
  end
end

function SM_Common_Socialization:ShowSystemFunctionDisableToast(SystemFunctionType)
  local SystemStateObserver = self:GetOtherSubModule("SystemStateObserver")
  if nil ~= SystemStateObserver then
    SystemStateObserver:TryShowSystemFunctionDisableToast(SystemFunctionType)
  end
end

return SM_Common_Socialization
