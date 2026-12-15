local s_CSM_FC_CommonList = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_FC_CommonList:OnConstruct(waitingList)
end

function s_CSM_FC_CommonList:OnInitialize(waitingList)
end

function s_CSM_FC_CommonList:OnInitializeNetworkData(waitingList)
end

function s_CSM_FC_CommonList:OnActive()
end

function s_CSM_FC_CommonList:OnClear(waitingList)
end

function s_CSM_FC_CommonList:OnUnInitialize()
end

function s_CSM_FC_CommonList:BuildFriendDisplayName(Data)
  local Profile = Data and Data.Profile
  local Nickname = tostring(Profile and Profile.Name or "")
  local NameCodeText = string.format("%04d", tonumber(Profile and Profile.NameCode) or 0)
  local RemarkName = Data and Data.RemarkName
  if nil ~= RemarkName and "" ~= RemarkName then
    local NameWithCode = string.format("(%s#%s)", Nickname, NameCodeText)
    NameWithCode = string.format("<%s>%s</>", "H_Grey36_A", NameWithCode)
    return string.format("<%s>%s</>%s", "H_Blue36_A", tostring(RemarkName), NameWithCode)
  end
  local PlainName = string.format("%s#%s", Nickname, NameCodeText)
  return string.format("<%s>%s</>", "H_Grey36_A", PlainName)
end

function s_CSM_FC_CommonList:OnEditRemarkSelected(Data, ViewModelID)
  local ViewModel
  if _SP.UIManager and _SP.UIManager.GetViewModel then
    ViewModel = _SP.UIManager:GetViewModel(ViewModelID)
  end
  if not ViewModel or not ViewModel.OpenWidget then
    _SP.Logger.LogWarn("[s_CSM_FC_CommonList:OnEditRemarkSelected] ViewModel missing")
    return
  end
  local NotePopup = ViewModel:GetWidgetLuaObject("UMG_Friend_NotePopup")
  if NotePopup and NotePopup.SetFriendData then
    NotePopup:SetFriendData(Data)
  end
  ViewModel:OpenWidget("UMG_Friend_NotePopup")
end

function s_CSM_FC_CommonList:GetFriendBlackAddChannel(SourceType)
  return self.SubModuleConfig.FriendBlackAddChannelBySource[SourceType]
end

function s_CSM_FC_CommonList:OnAddBlacklistSelected(Data, AddChannel)
  local FriendUID = Data and Data.Profile and Data.Profile.UID
  local Popup = self:GetOtherSubModule("Popup")
  local Socialization = self:GetOtherSubModule("Socialization")
  if not (nil ~= FriendUID and Popup and Popup.OnOpenDialog and Socialization) or not Socialization.Request_AddToBlacklist then
    _SP.Logger.LogWarn("[s_CSM_FC_CommonList:OnAddBlacklistSelected] dependency or FriendUID missing")
    return
  end
  local FriendDisplayName = self:BuildFriendDisplayName(Data)
  local Title = _SP.MultiLanguageManager:GetLanguageTransData(1011200043)
  local Description = _SP.MultiLanguageManager:GetLanguageTransData(1011200047)
  Popup:OnOpenDialog({
    title = Title,
    content = table.concat({
      Description,
      "\n",
      FriendDisplayName or ""
    }),
    luaObject = self,
    confirmCallBack = function()
      self:TrackDataReport_Friend_FriendBlack(FriendUID, Socialization, AddChannel)
      Socialization:Request_AddToBlacklist(FriendUID)
    end,
    cancelCallBack = function()
    end
  })
end

function s_CSM_FC_CommonList:TrackDataReport_Friend_FriendBlack(FriendUID, Socialization, AddChannel)
  if type(FriendUID) ~= "number" or FriendUID <= 0 or nil == Socialization or nil == Socialization.GetFriendData then
    return
  end
  local TrackSystem = _SP.TrackSystem
  if nil == TrackSystem then
    return
  end
  local EventData = TrackSystem:GetEventDataFromPool()
  EventData.friend_role_id = tostring(FriendUID)
  EventData.is_friend = nil ~= Socialization:GetFriendData(FriendUID) and 1 or 0
  if nil ~= AddChannel then
    EventData.add_channel = AddChannel
  end
  _SP.Logger.Log(string.format("[s_CSM_FC_CommonList:TrackDataReport_Friend_FriendBlack] friend_role_id=%s, is_friend=%s, add_channel=%s", tostring(EventData.friend_role_id), tostring(EventData.is_friend), tostring(EventData.add_channel)))
  local Config = TrackSystem.Config
  TrackSystem:ActiveFunctionalTrack(Config.Event_ID.User_Event, Config.CategoryType.Friend, Config.SubCategoryType.Friend_Black, EventData)
end

function s_CSM_FC_CommonList:OnRemoveFriendSelected(Data)
  local FriendUID = Data and Data.Profile and Data.Profile.UID
  local Popup = self:GetOtherSubModule("Popup")
  local Socialization = self:GetOtherSubModule("Socialization")
  if not (nil ~= FriendUID and Popup and Popup.OnOpenDialog and Socialization) or not Socialization.Request_RemoveFriend then
    _SP.Logger.LogWarn("[s_CSM_FC_CommonList:OnRemoveFriendSelected] dependency or FriendUID missing")
    return
  end
  local FriendDisplayName = self:BuildFriendDisplayName(Data)
  local Title = _SP.MultiLanguageManager:GetLanguageTransData(1011200105)
  local Description = _SP.MultiLanguageManager:GetLanguageTransData(1011200086)
  Popup:OnOpenDialog({
    title = Title,
    content = table.concat({
      Description,
      "\n",
      FriendDisplayName or ""
    }),
    luaObject = self,
    confirmCallBack = function()
      Socialization:Request_RemoveFriend(FriendUID)
    end,
    cancelCallBack = function()
    end
  })
end

function s_CSM_FC_CommonList:OnViewCardSelected(Data, SourceType, SearchKeyword)
  local PlayerUID = Data and Data.Profile and Data.Profile.UID
  if nil == PlayerUID then
    _SP.Logger.LogWarn("[s_CSM_FC_CommonList:OnViewCardSelected] PlayerUID missing")
    return
  end
  local Socialization = self:GetOtherSubModule("Socialization")
  if nil ~= Socialization and Data.Profile ~= nil and not Socialization:CanViewProfile(PlayerUID, Data.Profile.ProfileVisibility) then
    _SP.Logger.LogWarn("[s_CSM_FC_CommonList:OnViewCardSelected] profile not visible, uid=%s visibility=%s", tostring(PlayerUID), tostring(Data.Profile.ProfileVisibility))
    local Popup = self:GetOtherSubModule("Popup")
    if Popup and Popup.ShowToastWidgetByID then
      Popup:ShowToastWidgetByID(1011220085)
    end
    return
  end
  local LoadParams = {PlayerUID = PlayerUID}
  local BlacklistAddChannel = self:GetFriendBlackAddChannel(SourceType)
  if nil ~= BlacklistAddChannel then
    LoadParams.BlacklistAddChannel = BlacklistAddChannel
  end
  if "FriendSearchResultList" == SourceType and type(SearchKeyword) == "string" then
    local NormalizedKeyword = string.gsub(SearchKeyword, "%s", "")
    if "" ~= NormalizedKeyword then
      LoadParams.AddChannel = nil ~= string.match(NormalizedKeyword, "^%d+$") and "1" or "2"
    end
  end
  _SP.SystemFunctionController:SwitchMutexGroup("ProfileUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "ProfileUI", LoadParams, false)
end

function s_CSM_FC_CommonList:OnViewPSCardSelected(Data)
  local PlatformData = Data and Data.Profile and Data.Profile.PlatformData
  local TargetAccountId = PlatformData and PlatformData.ChannelUID
  local Socialization = self:GetOtherSubModule("Socialization")
  if not (type(TargetAccountId) == "string" and "" ~= TargetAccountId and Socialization) or not Socialization.ShowPSPlayerProfile then
    _SP.Logger.LogWarn("[s_CSM_FC_CommonList:OnViewPSCardSelected] dependency or ChannelUID missing, AccountId=%s", tostring(TargetAccountId))
    return
  end
  Socialization:ShowPSPlayerProfile(TargetAccountId)
end

function s_CSM_FC_CommonList:OnCloseChatSelected(Data)
  local PeerRoleID = Data and Data.Profile and Data.Profile.UID
  local Socialization = self:GetOtherSubModule("Socialization")
  if not (nil ~= PeerRoleID and Socialization) or not Socialization.Request_DeleteChatConversation then
    _SP.Logger.LogWarn("[s_CSM_FC_CommonList:OnCloseChatSelected] dependency or PeerRoleID missing")
    return
  end
  Socialization:Request_DeleteChatConversation(PeerRoleID)
end

function s_CSM_FC_CommonList:OnReportPopupSelected(Data, ViewModelID)
  if self:GetReportInCD() then
    return
  end
  local ViewModel
  if _SP.UIManager and _SP.UIManager.GetViewModel then
    ViewModel = _SP.UIManager:GetViewModel(ViewModelID)
  end
  if not ViewModel or not ViewModel.OpenWidget then
    _SP.Logger.LogWarn("[s_CSM_FC_CommonList:OnReportPopupSelected] ViewModel missing")
    return
  end
  local ReportMain = ViewModel:GetWidgetLuaObject("UMG_Friend_ReportMain")
  if ReportMain and ReportMain.SetFriendData then
    ReportMain:SetFriendData(Data)
  end
  ViewModel:OpenWidget("UMG_Friend_ReportMain")
end

function s_CSM_FC_CommonList:OnReportChatPopup(ViewModelID)
  if self:GetReportInCD() then
    return
  end
  local ViewModel
  if _SP.UIManager and _SP.UIManager.GetViewModel then
    ViewModel = _SP.UIManager:GetViewModel(ViewModelID)
  end
  if not ViewModel or not ViewModel.OpenWidget then
    _SP.Logger.LogWarn("[s_CSM_FC_CommonList:OnReportChatPopup] ViewModel missing")
    return
  end
  ViewModel:OpenWidget("UMG_Friend_ReportChat_Popup")
end

function s_CSM_FC_CommonList:GetReportInCD()
  local Socialization = self:GetOtherSubModule("Socialization")
  if not Socialization then
    _SP.Logger.LogWarn("[s_CSM_FC_CommonList:OnReportPopupSelected] Socialization missing")
    return false
  end
  if Socialization:GetReportCooldownRemaining() > 0 then
    local Popup = self:GetOtherSubModule("Popup")
    if Popup and Popup.ShowToastWidgetByID then
      Popup:ShowToastWidgetByID(1011300028)
    end
    return true
  end
  return false
end

return s_CSM_FC_CommonList
