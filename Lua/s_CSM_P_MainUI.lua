local s_CSM_P_MainUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local ProtoCommMacroEnum = require("Global.GlobalSystem.NetWorkManager.ProtoCommMacroEnum")

function s_CSM_P_MainUI:OnConstruct()
  self._friend_apply_add_channel = nil
  self._friend_black_add_channel = nil
end

function s_CSM_P_MainUI:OnInitialize()
  self._handle_proxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.ProfileUI,
    WidgetName = "UMG_Profile_PlayerMain"
  })
  self.OnFriendRelationChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnPlayerProfileChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self:RegisterPlayerElementChangedDelegates()
  self:RegisterRelationQueryDelegates()
end

function s_CSM_P_MainUI:OnUnInitialize()
  self:_FinishFriendRelationQueryWaiting()
  self:CancelRequestLatestProfile()
  self:UnRegisterRelationQueryDelegate()
  self:ClearApplyFriendResultDelegate()
  self:ClearCreateConversationResultDelegate()
  self:UnRegisterPlayerElementChangedDelegates()
  if self.OnFriendRelationChanged ~= nil then
    self.OnFriendRelationChanged:RemoveAll()
  end
  if nil ~= self.OnPlayerProfileChanged then
    self.OnPlayerProfileChanged:RemoveAll()
  end
  self._relation_query_uid = nil
  self._relation_flag = nil
  self._friend_apply_add_channel = nil
  self._friend_black_add_channel = nil
end

function s_CSM_P_MainUI:OnSystemFunctionLoad(Params, WaitingList, SystemFunctionType)
  local profile_params = Params and Params.LoadParams and Params.LoadParams.ProfileUI
  self._friend_apply_add_channel = nil
  self._friend_black_add_channel = nil
  local AddChannel = profile_params and profile_params.AddChannel
  if "1" == AddChannel or "2" == AddChannel then
    self._friend_apply_add_channel = AddChannel
  end
  local BlacklistAddChannel = profile_params and profile_params.BlacklistAddChannel
  self._friend_black_add_channel = BlacklistAddChannel
  local player_uid = nil ~= profile_params and profile_params.PlayerUID or nil
  if type(player_uid) ~= "number" then
    return
  end
  self:RequestLatestProfile(player_uid, WaitingList:RegisterWaitingList("s_CSM_P_MainUI_QueryProfile.Request_ProfileData"))
  self:Request_QueryFriendRelation(player_uid, WaitingList:RegisterWaitingList("s_CSM_P_MainUI_QueryProfile.Request_FriendRelation"))
end

function s_CSM_P_MainUI:OnSystemFunctionActive(Params, SystemFunctionType)
  if self._profile_data == nil then
    self._handle_proxy:OnSystemFunctionActiveFinish()
    self:TryExitSystem()
    return
  end
  s_CSM_P_MainUI.Super.OnSystemFunctionActive(self, Params, SystemFunctionType)
end

function s_CSM_P_MainUI:OnSystemFunctionDeActive(Params, SystemFunctionType)
  self._profile_data = nil
  self._friend_apply_add_channel = nil
  self._friend_black_add_channel = nil
  self:ClearCreateConversationResultDelegate()
  self._relation_query_uid = nil
  self._relation_flag = nil
  s_CSM_P_MainUI.Super.OnSystemFunctionDeActive(self, Params, SystemFunctionType)
end

function s_CSM_P_MainUI:GetFriendBlackAddChannel()
  return self._friend_black_add_channel
end

function s_CSM_P_MainUI:TryExitSystem()
  return self._handle_proxy:TryExitSystem(self._handle_proxy.SwitchHandle.Context.DeActiveReason, self._handle_proxy.SwitchHandle.Context.DeActiveParams)
end

function s_CSM_P_MainUI:_FinishProfileQueryWaiting()
  if self._profile_query_waiting_handle ~= nil then
    self._profile_query_waiting_handle:OnWaitingOver()
    self._profile_query_waiting_handle = nil
  end
end

function s_CSM_P_MainUI:_OnQueryProfile(result, query_result_list)
  self:_FinishProfileQueryWaiting()
  if 0 ~= result then
    return
  end
  local query_result = nil ~= query_result_list and query_result_list[1] or nil
  if nil == query_result or 0 ~= query_result.result or nil == query_result.profile_data then
    return
  end
  self._profile_data = query_result.profile_data
  self:_TrackOpenOtherPlayerProfile()
end

function s_CSM_P_MainUI:RequestLatestProfile(player_uid, waiting_handle)
  self:CancelRequestLatestProfile()
  self._profile_data = nil
  self._profile_query_waiting_handle = waiting_handle
  local Socialization = self.ParentSubModule.Socialization
  if nil == Socialization then
    self:_FinishProfileQueryWaiting()
    return false
  end
  if type(player_uid) ~= "number" or player_uid <= 0 then
    self:_FinishProfileQueryWaiting()
    return false
  end
  local CachedVisibility = Socialization:GetCachedProfileVisibility(player_uid)
  if not Socialization:CanViewProfile(player_uid, CachedVisibility) then
    _SP.Logger.LogWarn("s_CSM_P_MainUI:RequestLatestProfile: profile not visible, uid=%s visibility=%s", tostring(player_uid), tostring(CachedVisibility))
    self:_FinishProfileQueryWaiting()
    return false
  end
  local requested = Socialization:Request_QueryProfile({player_uid}, self, self._OnQueryProfile, true)
  if not requested then
    self:_FinishProfileQueryWaiting()
  end
  return requested
end

function s_CSM_P_MainUI:CancelRequestLatestProfile()
  local Socialization = self.ParentSubModule.Socialization
  local canceled = nil ~= Socialization and Socialization:CancelRequest_QueryProfile(self, self._OnQueryProfile) or false
  self:_FinishProfileQueryWaiting()
  return canceled
end

function s_CSM_P_MainUI:GetProfileData()
  return self._profile_data
end

function s_CSM_P_MainUI:OpenProfileEditUI(TabKey)
  local TabIndex = self:GetTabIndexByKey(TabKey)
  if nil == TabIndex then
    _SP.Logger.LogWarn("[s_CSM_P_MainUI:OpenProfileEditUI] unknown TabKey=%s", tostring(TabKey))
    return nil
  end
  return _SP.SystemFunctionController:SwitchGroupByUserOperation("ProfileEditUI", {TabIndex = TabIndex})
end

function s_CSM_P_MainUI:OpenTitleItemDetail(TitleID)
  if type(TitleID) ~= "number" or TitleID <= 0 then
    return
  end
  local Popup = self:GetOtherSubModule("Popup")
  if nil == Popup or nil == Popup.OnShowPropsTips then
    _SP.Logger.LogWarn("[s_CSM_P_MainUI:OpenTitleItemDetail] Popup missing, TitleID=%s", tostring(TitleID))
    return
  end
  Popup:OnShowPropsTips({
    ItemListIds = {TitleID},
    CurClickIndex = 1
  })
end

function s_CSM_P_MainUI:OpenRenameSystem(RenameTarget)
  _SP.SystemFunctionController:SwitchDependentGroup("RenameUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "RenameUI", {RenameTargetParam = RenameTarget})
end

function s_CSM_P_MainUI:OpenChatUIWithPeer(peer_role_id)
  _SP.SystemFunctionController:SwitchMutexGroup("ChatUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "ChatUI", {SelectedPeerRoleID = peer_role_id}, false)
end

function s_CSM_P_MainUI:RequestInitiateChatWithFriend(peer_role_id)
  peer_role_id = tonumber(peer_role_id)
  if nil == peer_role_id or peer_role_id <= 0 then
    _SP.Logger.LogWarn("[s_CSM_P_MainUI:RequestInitiateChatWithFriend] invalid peer_role_id=%s", tostring(peer_role_id))
    return
  end
  peer_role_id = math.floor(peer_role_id)
  local Socialization = self.ParentSubModule.Socialization
  if nil == Socialization then
    _SP.Logger.LogWarn("[s_CSM_P_MainUI:RequestInitiateChatWithFriend] Socialization missing")
    return
  end
  if nil ~= Socialization.CanSendChat and not Socialization:CanSendChat() then
    local SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType
    Socialization:ShowSystemFunctionDisableToast(SystemFunctionType.ChatInitiateUI)
    return
  end
  if Socialization.GetChatConversationData and nil ~= Socialization:GetChatConversationData(peer_role_id) then
    self:OpenChatUIWithPeer(peer_role_id)
    return
  end
  if nil == Socialization.Request_CreateChatConversation then
    _SP.Logger.LogWarn("[s_CSM_P_MainUI:RequestInitiateChatWithFriend] Request_CreateChatConversation missing")
    return
  end
  self:ClearCreateConversationResultDelegate()
  if nil ~= Socialization.RegisterOnChatCreateConversationResultDelegate then
    self._create_conversation_result_bind_id = Socialization:RegisterOnChatCreateConversationResultDelegate(self, self._OnCreateConversationResult)
  end
  local bAccepted = Socialization:Request_CreateChatConversation(peer_role_id)
  if not bAccepted then
    _SP.Logger.LogWarn("[s_CSM_P_MainUI:RequestInitiateChatWithFriend] Request_CreateChatConversation rejected, peer_role_id=%s", tostring(peer_role_id))
    self:ClearCreateConversationResultDelegate()
  end
end

function s_CSM_P_MainUI:_OnCreateConversationResult(Result, PeerRoleID, ConversationData)
  self:ClearCreateConversationResultDelegate()
  local TargetPeerRoleID = PeerRoleID
  local ProfileUID = self._profile_data and self._profile_data.UID
  if nil == TargetPeerRoleID or nil == ProfileUID or TargetPeerRoleID ~= ProfileUID then
    return
  end
  local Socialization = self.ParentSubModule.Socialization
  local bSuccess = 0 == Result
  local bAlreadyInList = nil ~= ConversationData or nil ~= Socialization and nil ~= Socialization.GetChatConversationData and nil ~= Socialization:GetChatConversationData(TargetPeerRoleID)
  if not bSuccess and not bAlreadyInList then
    _SP.Logger.LogWarn("[s_CSM_P_MainUI:_OnCreateConversationResult] failed, Result=%s PeerRoleID=%s", tostring(Result), tostring(TargetPeerRoleID))
    return
  end
  self:OpenChatUIWithPeer(TargetPeerRoleID)
end

function s_CSM_P_MainUI:ClearCreateConversationResultDelegate()
  if self._create_conversation_result_bind_id == nil then
    return
  end
  local Socialization = self.ParentSubModule.Socialization
  if nil ~= Socialization and nil ~= Socialization.UnRegisterOnChatCreateConversationResultDelegate then
    Socialization:UnRegisterOnChatCreateConversationResultDelegate(self._create_conversation_result_bind_id)
  end
  self._create_conversation_result_bind_id = nil
end

function s_CSM_P_MainUI:GetTabIndexByKey(TabKey)
  for Index, TabConfig in ipairs(self.ParentSubModule.SubModuleConfig.EditTabList) do
    if TabConfig and TabConfig.TabKey == TabKey then
      return Index
    end
  end
  return nil
end

function s_CSM_P_MainUI:CopyPlayerUID()
  local Profile = self:GetProfileData()
  local UID = Profile and Profile.UID
  if nil == UID then
    _SP.Logger.LogWarn("[c_UMG_Profile_PlayerMain:CopyPlayerUID] UID missing")
    return
  end
  UE.USPFunctionLibrary.ClipboardCopy(tostring(UID))
  _SP.Logger.LogWithGFrameNumber("[c_UMG_Profile_PlayerMain:CopyPlayerUID] copied UID=%s", tostring(UID))
  self:ShowToastByID(self:localizationTextIDByKey("CopyUIDSuccessToast"))
end

function s_CSM_P_MainUI:localizationTextIDByKey(key)
  local PlayerInfoText = self.ParentSubModule.SubModuleConfig.PlayerInfoLocalizationText
  return PlayerInfoText and PlayerInfoText[key] or nil
end

function s_CSM_P_MainUI:ShowToastByID(toastID)
  if type(toastID) ~= "number" or toastID <= 0 then
    return
  end
  local Popup = self:GetOtherSubModule("Popup")
  if nil == Popup then
    return
  end
  local PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  if nil ~= PopupSystem then
    PopupSystem:ShowToastWidgetByID(toastID)
  end
end

function s_CSM_P_MainUI:CheckCanEditProfile()
  local Socialization = self.ParentSubModule.Socialization
  if nil == Socialization or nil == Socialization.CanEditProfile then
    _SP.Logger.LogWarn("[s_CSM_P_MainUI:CheckCanEditProfile] Socialization or CanEditProfile missing, block edit")
    return false
  end
  if Socialization:CanEditProfile() then
    return true
  end
  local ProfileEditUISystemType = self.ParentSubModule.SubModuleConfig.ProfileEditUISystemType or 314
  Socialization:ShowSystemFunctionDisableToast(ProfileEditUISystemType)
  return false
end

function s_CSM_P_MainUI:RegisterRelationQueryDelegates()
  local Socialization = self.ParentSubModule.Socialization
  if nil == Socialization then
    return
  end
  self._relation_query_bind_id = Socialization:RegisterOnFriendRelationQueryResultDelegate(self, self._OnFriendRelationQueryResult)
  self._blacklist_changed_bind_id = Socialization:RegisterOnBlacklistChangedDelegate(self, self._OnBlacklistChangedForRelation)
  self._friend_list_changed_bind_id = Socialization:RegisterOnFriendListChangedDelegate(self, self._OnFriendListChangedForRelation)
end

function s_CSM_P_MainUI:Request_QueryFriendRelation(player_uid, waiting_handle)
  self:_FinishFriendRelationQueryWaiting()
  if type(player_uid) ~= "number" or player_uid <= 0 then
    return false
  end
  self._relation_query_uid = player_uid
  self._relation_flag = nil
  self._relation_waiting_handle = waiting_handle
  local Socialization = self.ParentSubModule.Socialization
  if nil == Socialization then
    _SP.Logger.LogWarn("[s_CSM_P_MainUI:Request_QueryFriendRelation] Socialization missing")
    return false
  end
  return Socialization:Request_QueryFriendRelation({player_uid})
end

function s_CSM_P_MainUI:_FinishFriendRelationQueryWaiting()
  if self._relation_waiting_handle ~= nil then
    self._relation_waiting_handle:OnWaitingOver()
    self._relation_waiting_handle = nil
  end
end

function s_CSM_P_MainUI:_OnFriendRelationQueryResult(bSuccess, RelationList, ErrorCode)
  local during_loading = self._relation_waiting_handle ~= nil
  self:_FinishFriendRelationQueryWaiting()
  if not bSuccess or type(RelationList) ~= "table" then
    return
  end
  local TargetUID = self._relation_query_uid
  if type(TargetUID) ~= "number" then
    return
  end
  local bHasTarget = false
  local Flag
  for _, Item in ipairs(RelationList) do
    if type(Item) == "table" and Item.uid == TargetUID then
      bHasTarget = true
      Flag = Item.flag
      break
    end
  end
  if not bHasTarget then
    return
  end
  self._relation_flag = Flag
  if during_loading then
    self:_TrackOpenOtherPlayerProfile()
  end
  if nil ~= self.OnFriendRelationChanged then
    self.OnFriendRelationChanged:Broadcast(TargetUID, Flag)
  end
  local FriendRelationFlag = ProtoCommMacroEnum.EnmFriendRelationFlag
  if nil ~= FriendRelationFlag and type(Flag) == "number" and 0 ~= Flag & FriendRelationFlag.FRIEND_RELATION_IN_BLACKLIST then
    self:TryExitSystem()
  end
end

function s_CSM_P_MainUI:GetRelationFlag(player_uid)
  if nil ~= player_uid and player_uid == self._relation_query_uid then
    return self._relation_flag
  end
  return nil
end

function s_CSM_P_MainUI:GetPrimaryRelationFlag(player_uid)
  local FriendRelationFlag = ProtoCommMacroEnum.EnmFriendRelationFlag
  if nil == FriendRelationFlag then
    return nil
  end
  local Socialization = self.ParentSubModule.Socialization
  local LocalPlayerUID = nil ~= Socialization and nil ~= Socialization.GetPlayerUID and Socialization:GetPlayerUID() or nil
  if type(player_uid) == "number" and nil ~= LocalPlayerUID and player_uid == LocalPlayerUID then
    return FriendRelationFlag.FRIEND_RELATION_SELF
  end
  local Flag = self:GetRelationFlag(player_uid)
  if type(Flag) ~= "number" then
    return FriendRelationFlag.FRIEND_RELATION_NONE
  end
  if 0 ~= Flag & FriendRelationFlag.FRIEND_RELATION_SELF then
    return FriendRelationFlag.FRIEND_RELATION_SELF
  elseif 0 ~= Flag & FriendRelationFlag.FRIEND_RELATION_FRIEND then
    return FriendRelationFlag.FRIEND_RELATION_FRIEND
  elseif 0 ~= Flag & FriendRelationFlag.FRIEND_RELATION_IN_BLACKLIST then
    return FriendRelationFlag.FRIEND_RELATION_IN_BLACKLIST
  end
  return FriendRelationFlag.FRIEND_RELATION_NONE
end

function s_CSM_P_MainUI:GetFriendRemarkName(player_uid)
  if type(player_uid) ~= "number" then
    return nil
  end
  local Socialization = self.ParentSubModule.Socialization
  local FriendData = nil ~= Socialization and nil ~= Socialization.GetFriendData and Socialization:GetFriendData(player_uid) or nil
  local RemarkName = FriendData and FriendData.RemarkName or nil
  if type(RemarkName) == "string" and "" ~= RemarkName then
    return RemarkName
  end
  return nil
end

function s_CSM_P_MainUI:IsFriendOnline(player_uid)
  if type(player_uid) ~= "number" then
    return false
  end
  local Socialization = self.ParentSubModule.Socialization
  local FriendData = nil ~= Socialization and nil ~= Socialization.GetFriendData and Socialization:GetFriendData(player_uid) or nil
  return nil ~= FriendData and FriendData.bOnline == true
end

function s_CSM_P_MainUI:RegisterOnFriendRelationChangedDelegate(LuaObject, Callback, ...)
  if self.OnFriendRelationChanged ~= nil then
    return self.OnFriendRelationChanged:Register(LuaObject, Callback, ...)
  end
  return nil
end

function s_CSM_P_MainUI:UnRegisterOnFriendRelationChangedDelegate(BindID)
  if self.OnFriendRelationChanged ~= nil then
    self.OnFriendRelationChanged:UnRegister(BindID)
  end
end

function s_CSM_P_MainUI:_OnBlacklistChangedForRelation()
  self:_ReQueryTargetFriendRelation()
end

function s_CSM_P_MainUI:_OnFriendListChangedForRelation()
  self:_ReQueryTargetFriendRelation()
end

function s_CSM_P_MainUI:_ReQueryTargetFriendRelation()
  local TargetUID = self._relation_query_uid
  if type(TargetUID) == "number" and TargetUID > 0 then
    self:Request_QueryFriendRelation(TargetUID)
  end
end

function s_CSM_P_MainUI:UnRegisterRelationQueryDelegate()
  local Socialization = self.ParentSubModule.Socialization
  if nil ~= Socialization then
    if nil ~= self._relation_query_bind_id and nil ~= Socialization.UnRegisterOnFriendRelationQueryResultDelegate then
      Socialization:UnRegisterOnFriendRelationQueryResultDelegate(self._relation_query_bind_id)
    end
    if nil ~= self._blacklist_changed_bind_id and nil ~= Socialization.UnRegisterOnBlacklistChangedDelegate then
      Socialization:UnRegisterOnBlacklistChangedDelegate(self._blacklist_changed_bind_id)
    end
    if nil ~= self._friend_list_changed_bind_id and nil ~= Socialization.UnRegisterOnFriendListChangedDelegate then
      Socialization:UnRegisterOnFriendListChangedDelegate(self._friend_list_changed_bind_id)
    end
  end
  self._relation_query_bind_id = nil
  self._blacklist_changed_bind_id = nil
  self._friend_list_changed_bind_id = nil
end

function s_CSM_P_MainUI:Request_ApplyFriend(player_uid)
  if type(player_uid) ~= "number" or player_uid <= 0 then
    return
  end
  local Socialization = self.ParentSubModule.Socialization
  if nil == Socialization or nil == Socialization.Request_ApplyFriend then
    _SP.Logger.LogWarn("[s_CSM_P_MainUI:Request_ApplyFriend] Socialization or Request_ApplyFriend missing")
    return
  end
  if nil ~= Socialization.CanAddFriend and not Socialization:CanAddFriend() then
    local SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.AddFriend
    Socialization:ShowSystemFunctionDisableToast(SystemFunctionType)
    return
  end
  local LocalPlayerUID = nil ~= Socialization.GetPlayerUID and Socialization:GetPlayerUID() or nil
  if nil ~= LocalPlayerUID and player_uid == LocalPlayerUID then
    return
  end
  self:TrackDataReport_Friend_FriendApplySend(player_uid)
  self:ClearApplyFriendResultDelegate()
  if nil ~= Socialization.RegisterOnApplyFriendResultDelegate then
    self._apply_friend_result_bind_id = Socialization:RegisterOnApplyFriendResultDelegate(self, self._OnApplyFriendResult)
  end
  Socialization:Request_ApplyFriend(player_uid)
end

function s_CSM_P_MainUI:TrackDataReport_Friend_FriendApplySend(PlayerUID)
  local AddChannel = self._friend_apply_add_channel
  if type(PlayerUID) ~= "number" or PlayerUID <= 0 or "1" ~= AddChannel and "2" ~= AddChannel then
    return
  end
  local Socialization = self.ParentSubModule and self.ParentSubModule.Socialization
  local LocalPlayerUID = Socialization and Socialization.GetPlayerUID ~= nil and Socialization:GetPlayerUID() or nil
  if type(LocalPlayerUID) ~= "number" or PlayerUID == LocalPlayerUID then
    return
  end
  local TrackSystem = _SP.TrackSystem
  if nil == TrackSystem then
    return
  end
  local EventData = TrackSystem:GetEventDataFromPool()
  EventData.friend_role_id = tostring(PlayerUID)
  EventData.add_channel = AddChannel
  _SP.Logger.Log(string.format("[s_CSM_P_MainUI:TrackDataReport_Friend_FriendApplySend] friend_role_id=%s, add_channel=%s", tostring(EventData.friend_role_id), tostring(EventData.add_channel)))
  local Config = TrackSystem.Config
  TrackSystem:ActiveFunctionalTrack(Config.Event_ID.User_Event, Config.CategoryType.Friend, Config.SubCategoryType.Friend_Apply_Send, EventData)
end

function s_CSM_P_MainUI:_OnApplyFriendResult(UID, bSuccess)
  self:ClearApplyFriendResultDelegate()
  if not bSuccess or type(UID) ~= "number" then
    return
  end
  self:ShowToastByID(1011200110)
  self:Request_QueryFriendRelation(UID)
end

function s_CSM_P_MainUI:ClearApplyFriendResultDelegate()
  if self._apply_friend_result_bind_id == nil then
    return
  end
  local Socialization = self.ParentSubModule.Socialization
  if nil ~= Socialization and nil ~= Socialization.UnRegisterOnApplyFriendResultDelegate then
    Socialization:UnRegisterOnApplyFriendResultDelegate(self._apply_friend_result_bind_id)
  end
  self._apply_friend_result_bind_id = nil
end

function s_CSM_P_MainUI:RegisterPlayerElementChangedDelegates()
  local Socialization = self.ParentSubModule.Socialization
  if nil == Socialization then
    return
  end
  self._player_name_changed_bind_id = Socialization:RegisterPlayerNameChangedDelegate(self, self._OnPlayerNameChanged)
  self._player_head_icon_changed_bind_id = Socialization:RegisterPlayerHeadIconChangedDelegate(self, self._OnPlayerHeadIconChanged)
  self._player_head_frame_changed_bind_id = Socialization:RegisterPlayerHeadFrameChangedDelegate(self, self._OnPlayerHeadFrameChanged)
  self._player_title_changed_bind_id = Socialization:RegisterPlayerTitleChangedDelegate(self, self._OnPlayerTitleChanged)
  self._player_decoration_changed_bind_id = Socialization:RegisterPlayerDecorationChangedDelegate(self, self._OnPlayerDecorationChanged)
  self._player_introduction_changed_bind_id = Socialization:RegisterPlayerIntroductionChangedDelegate(self, self._OnPlayerIntroductionChanged)
  self._player_display_characters_changed_bind_id = Socialization:RegisterPlayerDisplayCharactersChangedDelegate(self, self._OnPlayerDisplayCharactersChanged)
end

function s_CSM_P_MainUI:UnRegisterPlayerElementChangedDelegates()
  local Socialization = self.ParentSubModule.Socialization
  if nil == Socialization then
    return
  end
  if nil ~= self._player_name_changed_bind_id then
    Socialization:UnRegisterPlayerNameChangedDelegate(self._player_name_changed_bind_id)
    self._player_name_changed_bind_id = nil
  end
  if nil ~= self._player_head_icon_changed_bind_id then
    Socialization:UnRegisterPlayerHeadIconChangedDelegate(self._player_head_icon_changed_bind_id)
    self._player_head_icon_changed_bind_id = nil
  end
  if nil ~= self._player_head_frame_changed_bind_id then
    Socialization:UnRegisterPlayerHeadFrameChangedDelegate(self._player_head_frame_changed_bind_id)
    self._player_head_frame_changed_bind_id = nil
  end
  if nil ~= self._player_title_changed_bind_id then
    Socialization:UnRegisterPlayerTitleChangedDelegate(self._player_title_changed_bind_id)
    self._player_title_changed_bind_id = nil
  end
  if nil ~= self._player_decoration_changed_bind_id then
    Socialization:UnRegisterPlayerDecorationChangedDelegate(self._player_decoration_changed_bind_id)
    self._player_decoration_changed_bind_id = nil
  end
  if nil ~= self._player_introduction_changed_bind_id then
    Socialization:UnRegisterPlayerIntroductionChangedDelegate(self._player_introduction_changed_bind_id)
    self._player_introduction_changed_bind_id = nil
  end
  if nil ~= self._player_display_characters_changed_bind_id then
    Socialization:UnRegisterPlayerDisplayCharactersChangedDelegate(self._player_display_characters_changed_bind_id)
    self._player_display_characters_changed_bind_id = nil
  end
end

function s_CSM_P_MainUI:_OnPlayerNameChanged(result, new_value, old_value)
  self:_RefreshElement("Name", new_value, old_value)
end

function s_CSM_P_MainUI:_OnPlayerHeadIconChanged(new_value, old_value)
  self:_RefreshElement("HeadIcon", new_value, old_value)
end

function s_CSM_P_MainUI:_OnPlayerHeadFrameChanged(new_value, old_value)
  self:_RefreshElement("HeadFrame", new_value, old_value)
end

function s_CSM_P_MainUI:_OnPlayerTitleChanged(new_value, old_value)
  self:_RefreshElement("Title", new_value, old_value)
end

function s_CSM_P_MainUI:_OnPlayerDecorationChanged(new_value, old_value)
  self:_RefreshElement("Decoration", new_value, old_value)
end

function s_CSM_P_MainUI:_OnPlayerIntroductionChanged(new_value, old_value)
  self:_RefreshElement("Introduction", new_value, old_value)
end

function s_CSM_P_MainUI:_OnPlayerDisplayCharactersChanged(display_character_list)
  self:_RefreshElement("DisplayCharacters", display_character_list, nil)
end

function s_CSM_P_MainUI:_RefreshElement(element_key, new_value, old_value)
  local Socialization = self.ParentSubModule.Socialization
  if nil == Socialization then
    return
  end
  if nil == self._profile_data or self._profile_data.UID ~= Socialization:GetPlayerUID() then
    return
  end
  if nil ~= old_value and new_value == old_value then
    return
  end
  if nil ~= self.OnPlayerProfileChanged then
    self.OnPlayerProfileChanged:Broadcast(element_key, new_value)
  end
end

function s_CSM_P_MainUI:RegisterOnPlayerProfileChangedDelegate(LuaObject, Callback, ...)
  if self.OnPlayerProfileChanged ~= nil then
    return self.OnPlayerProfileChanged:Register(LuaObject, Callback, ...)
  end
  return nil
end

function s_CSM_P_MainUI:UnRegisterOnPlayerProfileChangedDelegate(BindID)
  if self.OnPlayerProfileChanged ~= nil then
    self.OnPlayerProfileChanged:UnRegister(BindID)
  end
end

local json = require("Util/Json/dkjson")

function s_CSM_P_MainUI:_TrackOpenOtherPlayerProfile()
  local socialization_module = self.ParentSubModule.Socialization
  if nil == socialization_module or nil ~= self._relation_waiting_handle or nil == self._relation_flag or nil ~= self._profile_query_waiting_handle or nil == self._profile_data or self._profile_data.UID == socialization_module:GetPlayerUID() then
    return
  end
  local char_collect_list = {}
  for _, display_character in ipairs(self._profile_data.DisplayCharacterList or {}) do
    char_collect_list[#char_collect_list + 1] = display_character:GetCharacterID()
  end
  local track_params = {}
  track_params.friend_role_id = string.format("%d", self._profile_data.UID)
  track_params.friend_role_json = json.encode({
    is_friend = self._relation_flag & ProtoCommMacroEnum.EnmFriendRelationFlag.FRIEND_RELATION_FRIEND,
    signature_id = self._profile_data.Introduction,
    title_id = self._profile_data.TitleID,
    profile_theme_id = self._profile_data.DecorationID,
    avatar_id = self._profile_data.HeadIconID,
    frame_id = self._profile_data.HeadFrameID,
    role_name = self._profile_data.Name,
    user_level = self._profile_data.Level,
    danger_level = self._profile_data.WorldLevel,
    low_progress = self._profile_data.AchievementLowCount,
    mid_progress = self._profile_data.AchievementMiddleCount,
    high_progress = self._profile_data.AchievementHighCount,
    char_collect = self._profile_data.CharacterUnlockCount,
    char_collect_list = table.concat(char_collect_list, "_"),
    weapon_collect = self._profile_data.MotiveUnlockCount,
    intel_center_level = self._profile_data.IntelCenterLevel,
    house_level = self._profile_data.RealtyLevel,
    user_platform = nil ~= self._profile_data.PlatformData and self._profile_data.PlatformData.PlatID or "",
    sub_platform = nil ~= self._profile_data.PlatformData and self._profile_data.PlatformData.ChannelName or ""
  })
  self._handle_proxy:SetTrackActiveParams(track_params)
end

return s_CSM_P_MainUI
