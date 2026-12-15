local c_UMG_Chat_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local ENTRY_TYPE_LOADING = 0
local ENTRY_TYPE_TIME = 1
local ENTRY_TYPE_PLAYER_LEFT = 2
local ENTRY_TYPE_PLAYER_RIGHT = 3
local ENTRY_TYPE_ALL_HISTORY_LOADED = 4
local MESSAGE_TYPE_TEXT = 1
local MESSAGE_TYPE_EMOJI = 2
local MOCK_OLDER_HISTORY_REQUEST_DELAY_SECONDS = 0.2
local HISTORY_LOADING_INDICATOR_DELAY_SECONDS = 0.5
local SUPPRESS_MESSAGE_LIST_SCROLL_CALLBACK_RESTORE_SECONDS = 0.2

function c_UMG_Chat_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Btn_InitiateEmpty_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Send_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Key_Expression_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    VerticalBox_Tab_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    EditableText_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Initiate_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Overlay_Normal_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_PlayerName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Key_Action_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Overlay_Tips_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EditableText_Text_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EditableText_Text_Content_HintText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Initiate_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Send_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    VerticalBox_Empty_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    EmptyPlaceHolder_TextBlock_NoItemTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_InitiateEmpty_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Friend_OnlineID_Text_Online_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Friend_OnlineID_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.ChatMainUI = self:GetSubModuleSystem("ChatMainUI")
  self.Socialization = self:GetOtherSubModule("Socialization")
  self.DisplayConversationList = {}
  self.DisplayMessageList = {}
  self.CachedMessageList = nil
  self.CachedMessageListPeerRoleID = nil
  self.ConversationListChangedBindID = nil
  self.ConversationSelectedBindID = nil
  self.ChatConnectionUnavailableBindID = nil
  self.MessageListChangedBindID = nil
  self.MessageListHistoryResultBindID = nil
  self.UpdateFriendRemarkNameResultBindID = nil
  self.MessageListInitBindID = nil
  self.MessageListReleaseBindID = nil
  self.MessageListScrolledBindID = nil
  self.ChatInputFocusReceivedBindID = nil
  self.LK_Key_Enter_Handle = nil
  self.MockOlderHistoryRequestTimerHandleID = nil
  self.HistoryLoadingIndicatorTimerHandleID = nil
  self.SuppressMessageListScrollCallbackTimerHandleID = nil
  self.LastMarkCurrentConversationReadTime = 0
  self.bHistoryLoading = false
  self.bHasLoadedOlderHistory = false
  self.bSuppressMessageListScrollCallback = false
  self:BindMessageListEntryDelegates()
end

function c_UMG_Chat_Main:OnUnInitialize()
  self:CloseChatListMenu()
  self:CloseExpressionPanel()
  self:UnBindChatDelegates()
  self:UnBindMessageListEntryDelegates()
  self:ClearDisplayMessageList()
  self:ClearDisplayList()
  if self.MockOlderHistoryRequestTimerHandleID ~= nil and nil ~= self.ViewModel then
    self.ViewModel:ClearTimer(self.MockOlderHistoryRequestTimerHandleID)
  end
  self.MockOlderHistoryRequestTimerHandleID = nil
  self:ClearHistoryLoadingIndicatorTimer()
  self:ClearSuppressMessageListScrollCallbackTimer()
  self.bHistoryLoading = false
  self.bHasLoadedOlderHistory = false
  self.bSuppressMessageListScrollCallback = false
  self.DisplayMessageList = nil
  self.DisplayConversationList = nil
  self.bShowOnlineId = nil
  self.Socialization = nil
  self.ChatMainUI = nil
end

function c_UMG_Chat_Main:OnShow()
  local TextID = self.ParentSubModule and self.ParentSubModule.SubModuleConfig and self.ParentSubModule.SubModuleConfig.TextID
  if nil ~= TextID then
    self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_System_Text", TextID.Title)
    self:SetWidgetLuaBindingLocalizedText("Btn_Initiate_Text_Info_Text", TextID.StartConversation)
    self:SetWidgetLuaBindingLocalizedText("EditableText_Text_Content_HintText", TextID.InputHint)
    self:SetWidgetLuaBindingLocalizedText("Btn_Send_Text_Info_Text", TextID.Send)
    self:SetWidgetLuaBindingLocalizedText("Text_Tips_Text", TextID.MessageTooLong)
    self:SetWidgetLuaBindingLocalizedText("EmptyPlaceHolder_TextBlock_NoItemTips_Text", TextID.EmptyChat)
    self:SetWidgetLuaBindingLocalizedText("Btn_InitiateEmpty_Text_Info_Text", TextID.StartChat)
  end
  self:SetWidgetLuaBindingLocalizedText("Btn_Initiate_Key_Console_Txt_Key_Text", 1000001003)
  self:SetWidgetLuaBindingLocalizedText("EditableText_UMG_InputPrompt_Txt_Key_Text", 1000001004)
  self:SetWidgetLuaBindingLocalizedText("Key_Expression_Txt_Key_Text", 1000001010)
  self:SetWidgetLuaBindingLocalizedText("Key_Action_Txt_Key_Text", 1000001009)
  self:SetWidgetLuaBindingLocalizedText("Btn_Send_Key_Console_Txt_Key_Text", 1000001001)
  self:SetWidgetLuaBindingLocalizedText("Btn_InitiateEmpty_Key_Console_Txt_Key_Text", 1000001003)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.Btn_Initiate, 2, false)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.Btn_Send, 2, false)
  self:BindChatDelegates()
  self:BindEnterKeyInput()
  self:UpdateMessageTooLongTips()
  self:RefreshConversationList(true)
  _SP.UIManager:SwitchFocus(self.WidgetBP)
end

function c_UMG_Chat_Main:Common_Out_OnAnimationEnd()
  self:CloseChatListMenu()
  self:CloseExpressionPanel()
  self:UnBindChatDelegates()
  self:ClearDisplayMessageList()
  self:ClearDisplayList()
  if self.MockOlderHistoryRequestTimerHandleID ~= nil and nil ~= self.ViewModel then
    self.ViewModel:ClearTimer(self.MockOlderHistoryRequestTimerHandleID)
  end
  self.MockOlderHistoryRequestTimerHandleID = nil
  self:ClearHistoryLoadingIndicatorTimer()
  self:ClearSuppressMessageListScrollCallbackTimer()
  c_UMG_Chat_Main.Super.Common_Out_OnAnimationEnd(self)
end

function c_UMG_Chat_Main:BindChatDelegates()
  local TextContent = self:GetChatInputTextWidget()
  if nil == TextContent then
    _SP.Logger.LogWarn("[c_UMG_Chat_Main:BindChatDelegates] Text_Content missing")
  elseif nil == self.ChatInputFocusReceivedBindID and TextContent.OnFocusReceived then
    self.ChatInputFocusReceivedBindID = _SP.DelegateEntry:RegisterMulticastCPPDelegate(TextContent.OnFocusReceived, self, self.OnChatInputFocusReceived)
  end
  local List = self.WidgetBP and self.WidgetBP.CustomView_List
  if nil == List then
    _SP.Logger.LogWarn("[c_UMG_Chat_Main:BindChatDelegates] CustomView_List missing")
  elseif nil == self.MessageListMouseButtonBindID and List.BP_OnMouseButtonDownOrUp then
    self.MessageListMouseButtonBindID = _SP.DelegateEntry:RegisterCPPDelegate_IntParam(List.BP_OnMouseButtonDownOrUp, self, self.OnListMouseButtonDownOrUp)
  end
  local Socialization = self.Socialization
  if nil == Socialization then
    _SP.Logger.LogWarn("[c_UMG_Chat_Main:BindChatDelegates] Socialization missing")
  else
    if nil == self.ConversationListChangedBindID and Socialization.RegisterOnChatConversationListChangedDelegate then
      self.ConversationListChangedBindID = Socialization:RegisterOnChatConversationListChangedDelegate(self, self.OnConversationListChanged)
    end
    if nil == self.MessageListChangedBindID and Socialization.RegisterOnChatMessageListChangedDelegate then
      self.MessageListChangedBindID = Socialization:RegisterOnChatMessageListChangedDelegate(self, self.OnChatMessageListChanged)
    end
    if nil == self.MessageListHistoryResultBindID and Socialization.RegisterOnChatHistoryResultDelegate then
      self.MessageListHistoryResultBindID = Socialization:RegisterOnChatHistoryResultDelegate(self, self.OnChatHistoryResult)
    end
    if nil == self.UpdateFriendRemarkNameResultBindID and Socialization.RegisterOnUpdateFriendRemarkNameResultDelegate then
      self.UpdateFriendRemarkNameResultBindID = Socialization:RegisterOnUpdateFriendRemarkNameResultDelegate(self, self.OnUpdateFriendRemarkNameResult)
    end
  end
  local ChatMainUI = self.ChatMainUI
  if ChatMainUI and ChatMainUI.RegisterOnChatConversationSelectedDelegate and nil == self.ConversationSelectedBindID then
    self.ConversationSelectedBindID = ChatMainUI:RegisterOnChatConversationSelectedDelegate(self, self.OnChatConversationSelected)
  end
  if ChatMainUI and ChatMainUI.RegisterOnChatConnectionUnavailableDelegate and nil == self.ChatConnectionUnavailableBindID then
    self.ChatConnectionUnavailableBindID = ChatMainUI:RegisterOnChatConnectionUnavailableDelegate(self, self.OnChatConnectionUnavailable)
  end
end

function c_UMG_Chat_Main:UnBindChatDelegates()
  if self.ChatConnectionUnavailableBindID ~= nil then
    if self.ChatMainUI and self.ChatMainUI.UnRegisterOnChatConnectionUnavailableDelegate then
      self.ChatMainUI:UnRegisterOnChatConnectionUnavailableDelegate(self.ChatConnectionUnavailableBindID)
    end
    self.ChatConnectionUnavailableBindID = nil
  end
  if nil ~= self.ConversationSelectedBindID then
    if self.ChatMainUI and self.ChatMainUI.UnRegisterOnChatConversationSelectedDelegate then
      self.ChatMainUI:UnRegisterOnChatConversationSelectedDelegate(self.ConversationSelectedBindID)
    end
    self.ConversationSelectedBindID = nil
  end
  local Socialization = self.Socialization
  if nil ~= self.ConversationListChangedBindID then
    if Socialization and Socialization.UnRegisterOnChatConversationListChangedDelegate then
      Socialization:UnRegisterOnChatConversationListChangedDelegate(self.ConversationListChangedBindID)
    end
    self.ConversationListChangedBindID = nil
  end
  if nil ~= self.MessageListChangedBindID then
    if Socialization and Socialization.UnRegisterOnChatMessageListChangedDelegate then
      Socialization:UnRegisterOnChatMessageListChangedDelegate(self.MessageListChangedBindID)
    end
    self.MessageListChangedBindID = nil
  end
  if nil ~= self.MessageListHistoryResultBindID then
    if Socialization and Socialization.UnRegisterOnChatHistoryResultDelegate then
      Socialization:UnRegisterOnChatHistoryResultDelegate(self.MessageListHistoryResultBindID)
    end
    self.MessageListHistoryResultBindID = nil
  end
  if nil ~= self.UpdateFriendRemarkNameResultBindID then
    if Socialization and Socialization.UnRegisterOnUpdateFriendRemarkNameResultDelegate then
      Socialization:UnRegisterOnUpdateFriendRemarkNameResultDelegate(self.UpdateFriendRemarkNameResultBindID)
    end
    self.UpdateFriendRemarkNameResultBindID = nil
  end
  if nil ~= self.ChatInputFocusReceivedBindID then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ChatInputFocusReceivedBindID)
    self.ChatInputFocusReceivedBindID = nil
  end
  if nil ~= self.MessageListMouseButtonBindID then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.MessageListMouseButtonBindID)
    self.MessageListMouseButtonBindID = nil
  end
  self:UnBindEnterKeyInput()
end

function c_UMG_Chat_Main:OnListMouseButtonDownOrUp(DelegateID, State)
  _SP.Logger.LogFormat("[c_UMG_Chat_Main:OnListMouseButtonDownOrUp] State=%s", tostring(State))
  self:MarkCurrentConversationRead()
end

function c_UMG_Chat_Main:BindEnterKeyInput()
  local InputSys = self:GetOtherSubModule("InputSystem")
  if nil == InputSys then
    return
  end
  if not self.LK_Key_Enter_Handle then
    self.LK_Key_Enter_Handle = InputSys:BindLogicKeyClickEvent(_SP.DataManager.DataEnumTypeConfig.InputState.UISystem, _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_Enter, UE.ESPInputTriggerType.Pressed, self, self.OnEnterKeyPressed)
  end
end

function c_UMG_Chat_Main:UnBindEnterKeyInput()
  local InputSys = self:GetOtherSubModule("InputSystem")
  if nil == InputSys then
    return
  end
  if self.LK_Key_Enter_Handle then
    InputSys:UnBindLogicKeyEvent(self.LK_Key_Enter_Handle)
    self.LK_Key_Enter_Handle = nil
  end
end

function c_UMG_Chat_Main:OnEnterKeyPressed()
  local TextContent = self:GetChatInputTextWidget()
  if TextContent and TextContent.SetFocus then
    TextContent:SetFocus()
  end
end

function c_UMG_Chat_Main:OnConversationListChanged()
  self:RefreshConversationList(false)
end

function c_UMG_Chat_Main:OnChatConnectionUnavailable()
  if not self.bHistoryLoading then
    return
  end
  self.bHistoryLoading = false
  self:ClearHistoryLoadingIndicatorTimer()
  local PeerRoleID = self:GetSelectedPeerRoleID()
  if nil ~= PeerRoleID then
    self:RebuildMessageListWithHistoryStatus(PeerRoleID)
  end
end

function c_UMG_Chat_Main:OnChatConversationSelected(OldPeerRoleID, NewPeerRoleID)
  self:RefreshSelectedConversationUI(NewPeerRoleID)
end

function c_UMG_Chat_Main:RefreshSelectedConversationUI(PeerRoleID)
  self:ClearDisplayMessageList()
  self:SetChatInputText("")
  self:UpdateMessageTooLongTips("")
  local TargetPeerRoleID = tonumber(PeerRoleID)
  if nil == TargetPeerRoleID or TargetPeerRoleID <= 0 then
    return
  end
  self:ApplyConversationNameText(TargetPeerRoleID)
  self:FormatPlatformInfo(TargetPeerRoleID)
  self:RefreshMessageList(TargetPeerRoleID)
  local List = self.WidgetBP and self.WidgetBP.UniFallView_Tab
  local Index = self:GetSelectedConversationListIndex()
  if List and nil ~= Index and List.BP_SetSelectedItem then
    List:BP_SetSelectedItem(Index)
  end
end

function c_UMG_Chat_Main:ApplyConversationNameText(PeerRoleID)
  local TargetPeerRoleID = tonumber(PeerRoleID)
  if nil == TargetPeerRoleID or TargetPeerRoleID <= 0 then
    self:SetWidgetLuaBindingValue("Text_PlayerName_Text", "")
    return
  end
  local Socialization = self.Socialization
  local FriendData = Socialization and Socialization.GetFriendData and Socialization:GetFriendData(TargetPeerRoleID) or nil
  local Profile = FriendData and FriendData.Profile or nil
  local Nickname = tostring(Profile and Profile.Name or "")
  local NameWithCode = "" ~= Nickname and Profile and Profile.GetNameWithCode and Profile:GetNameWithCode() or ""
  local RemarkName = FriendData and FriendData.RemarkName
  if nil ~= RemarkName and "" ~= RemarkName then
    self:SetWidgetLuaBindingValue("Text_PlayerName_Text", string.format("<S_Blue46_A>%s</>(%s)", tostring(RemarkName), NameWithCode))
  elseif "" ~= NameWithCode then
    self:SetWidgetLuaBindingValue("Text_PlayerName_Text", NameWithCode)
  else
    self:SetWidgetLuaBindingValue("Text_PlayerName_Text", tostring(TargetPeerRoleID))
  end
end

function c_UMG_Chat_Main:FormatPlatformInfo(PeerRoleID)
  self.bShowOnlineId = false
  self:SetWidgetLuaBindingValue("UMG_Friend_OnlineID_Visibility", UE.ESlateVisibility.Collapsed)
end

function c_UMG_Chat_Main:OnUpdateFriendRemarkNameResult(UID, bSuccess)
  local SelectedPeerRoleID = self:GetSelectedPeerRoleID()
  if nil == SelectedPeerRoleID then
    return
  end
  local TargetUID = tonumber(UID)
  if nil == TargetUID or tonumber(SelectedPeerRoleID) ~= TargetUID then
    return
  end
  local bOk = true == bSuccess or 1 == tonumber(bSuccess)
  if true ~= bOk then
    return
  end
  self:ApplyConversationNameText(TargetUID)
end

function c_UMG_Chat_Main:BindMessageListEntryDelegates()
  local List = self.WidgetBP and self.WidgetBP.CustomView_List
  if nil == List then
    _SP.Logger.LogWarn("[c_UMG_Chat_Main:BindMessageListEntryDelegates] CustomView_List missing")
    return
  end
  if nil == self.MessageListInitBindID and List.BP_OnEntryInitialized then
    self.MessageListInitBindID = _SP.DelegateEntry:RegisterEntryInitializedDelegate(List.BP_OnEntryInitialized, self, self.OnMessageListEntryInitialized)
  end
  if nil == self.MessageListReleaseBindID and List.BP_OnEntryReleased then
    self.MessageListReleaseBindID = _SP.DelegateEntry:RegisterEntryInitializedDelegate(List.BP_OnEntryReleased, self, self.OnMessageListEntryReleased)
  end
  if nil == self.MessageListScrolledBindID and List.BP_OnListViewScrolled then
    self.MessageListScrolledBindID = _SP.DelegateEntry:RegisterCPPDelegate_DragSurface(List.BP_OnListViewScrolled, self, self.OnMessageListScrolled)
  end
end

function c_UMG_Chat_Main:UnBindMessageListEntryDelegates()
  if self.MessageListInitBindID ~= nil then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.MessageListInitBindID)
    self.MessageListInitBindID = nil
  end
  if nil ~= self.MessageListReleaseBindID then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.MessageListReleaseBindID)
    self.MessageListReleaseBindID = nil
  end
  if nil ~= self.MessageListScrolledBindID then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.MessageListScrolledBindID)
    self.MessageListScrolledBindID = nil
  end
end

function c_UMG_Chat_Main:OnChatMessageListChanged(PeerRoleID)
  local SelectedPeerRoleID = self:GetSelectedPeerRoleID()
  if nil == SelectedPeerRoleID or tonumber(PeerRoleID) ~= SelectedPeerRoleID then
    return
  end
  self:RefreshMessageList(SelectedPeerRoleID, true)
end

function c_UMG_Chat_Main:OnChatHistoryResult(Result, PeerRoleID, AddedCount)
  local SelectedPeerRoleID = self:GetSelectedPeerRoleID()
  if nil == SelectedPeerRoleID or tonumber(PeerRoleID) ~= SelectedPeerRoleID then
    return
  end
  self.bHistoryLoading = false
  self:ClearHistoryLoadingIndicatorTimer()
  local ResultCode = tonumber(Result) or -1
  if 0 ~= ResultCode then
    self:RebuildMessageListWithHistoryStatus(SelectedPeerRoleID)
    return
  end
  if (tonumber(AddedCount) or 0) <= 0 then
    self:RebuildMessageListWithHistoryStatus(SelectedPeerRoleID)
  end
end

function c_UMG_Chat_Main:RefreshMessageList(PeerRoleID, bSkipRequest)
  local TargetPeerRoleID = tonumber(PeerRoleID)
  if nil == TargetPeerRoleID or TargetPeerRoleID <= 0 then
    self:ClearDisplayMessageList()
    return
  end
  local Socialization = self.Socialization
  if nil == Socialization then
    self:ClearDisplayMessageList()
    return
  end
  self:BindMessageListEntryDelegates()
  if true ~= bSkipRequest and Socialization.Request_InitialChatMessageList then
    Socialization:Request_InitialChatMessageList(TargetPeerRoleID)
  end
  local MessageList = Socialization.GetChatMessageList and Socialization:GetChatMessageList(TargetPeerRoleID) or {}
  local LocalRoleID = tonumber(Socialization.GetPlayerUID and Socialization:GetPlayerUID()) or 0
  local List = self.WidgetBP and self.WidgetBP.CustomView_List
  if nil == List then
    _SP.Logger.LogWarn("[c_UMG_Chat_Main:RefreshMessageList] CustomView_List missing")
    return
  end
  local bWasAtBottom = nil ~= List.IsScrollToBottom and true == List:IsScrollToBottom()
  local MessageDiff = self:TryDiffCachedMessageList(TargetPeerRoleID, MessageList)
  self:BeginSuppressMessageListScrollCallback()
  if nil == MessageDiff then
    self:StripHistoryStatusFromDisplayList()
    self:ApplyFullMessageListRefresh(List, MessageList, LocalRoleID)
    self:ApplyHistoryStatusToDisplayList(TargetPeerRoleID)
    self:ApplyDisplayMessageListToWidget(List)
  elseif (MessageDiff.HeadCount or 0) > 0 then
    self.bHistoryLoading = false
    self:ClearHistoryLoadingIndicatorTimer()
    local StatusRemovedCount = self:StripHistoryStatusFromDisplayList()
    if StatusRemovedCount > 0 and List.RemoveItemByIndex then
      List:RemoveItemByIndex(0)
    end
    self:ApplyIncrementalMessageListRefresh(List, MessageList, LocalRoleID, MessageDiff)
  else
    self:ApplyIncrementalMessageListRefresh(List, MessageList, LocalRoleID, MessageDiff, bWasAtBottom)
  end
  self.CachedMessageList = MessageList
  self.CachedMessageListPeerRoleID = TargetPeerRoleID
  if (nil == MessageDiff or (MessageDiff.TailCount or 0) > 0) and self:ShouldScrollMessageListToBottom(MessageDiff, MessageList, LocalRoleID, bWasAtBottom) then
    self:ScrollMessageListToBottom()
  end
  self:EndSuppressMessageListScrollCallback()
end

function c_UMG_Chat_Main:ShouldScrollMessageListToBottom(MessageDiff, MessageList, LocalRoleID, bWasAtBottom)
  if nil == MessageDiff then
    return true
  end
  local TailCount = MessageDiff.TailCount or 0
  if TailCount <= 0 then
    return false
  end
  local TailStart = MessageDiff.TailStart
  if type(MessageList) == "table" and LocalRoleID > 0 and nil ~= TailStart then
    for Index = 0, TailCount - 1 do
      local Message = MessageList[TailStart + Index]
      local SenderRoleID = tonumber(Message and Message.SenderRoleID) or 0
      if SenderRoleID == LocalRoleID then
        return true
      end
    end
  end
  return true == bWasAtBottom
end

function c_UMG_Chat_Main:IsHistoryStatusEntry(Entry)
  if nil == Entry then
    return false
  end
  local EntryType = Entry.EntryType
  return EntryType == ENTRY_TYPE_LOADING or EntryType == ENTRY_TYPE_ALL_HISTORY_LOADED
end

function c_UMG_Chat_Main:StripHistoryStatusFromDisplayList()
  local DisplayList = self.DisplayMessageList
  if type(DisplayList) ~= "table" or #DisplayList <= 0 then
    return 0
  end
  if not self:IsHistoryStatusEntry(DisplayList[1]) then
    return 0
  end
  table.remove(DisplayList, 1)
  return 1
end

function c_UMG_Chat_Main:MakeHistoryStatusEntry(EntryType)
  local TextID = self.ParentSubModule and self.ParentSubModule.SubModuleConfig and self.ParentSubModule.SubModuleConfig.TextID
  local LocalizedTextID = TextID and TextID.Loading or 1011210002
  if EntryType == ENTRY_TYPE_ALL_HISTORY_LOADED then
    LocalizedTextID = TextID and TextID.AllHistoryLoaded or 1011210007
  end
  return {EntryType = EntryType, LocalizedTextID = LocalizedTextID}
end

function c_UMG_Chat_Main:ApplyHistoryStatusToDisplayList(PeerRoleID)
  local DisplayList = self.DisplayMessageList
  if type(DisplayList) ~= "table" then
    self.DisplayMessageList = {}
    DisplayList = self.DisplayMessageList
  end
  if self:IsHistoryStatusEntry(DisplayList[1]) then
    return 0, nil
  end
  local EntryType
  if self.bHistoryLoading then
    EntryType = ENTRY_TYPE_LOADING
  elseif self:IsAtChatHistoryHead(PeerRoleID) and self.bHasLoadedOlderHistory then
    EntryType = ENTRY_TYPE_ALL_HISTORY_LOADED
  end
  if nil == EntryType then
    return 0, nil
  end
  table.insert(DisplayList, 1, self:MakeHistoryStatusEntry(EntryType))
  return 1, EntryType
end

function c_UMG_Chat_Main:IsAtChatHistoryHead(PeerRoleID)
  local TargetPeerRoleID = tonumber(PeerRoleID) or self:GetSelectedPeerRoleID()
  if nil == TargetPeerRoleID or TargetPeerRoleID <= 0 then
    return false
  end
  local Socialization = self.Socialization
  if nil == Socialization or nil == Socialization.GetChatHistoryHasMore then
    return false
  end
  return Socialization:GetChatHistoryHasMore(TargetPeerRoleID) == false
end

function c_UMG_Chat_Main:ApplyDisplayMessageListToWidget(List)
  if nil == List then
    return
  end
  local EntryTypeList = self:BuildEntryTypeListFromDisplayMessageList(self.DisplayMessageList)
  if #EntryTypeList <= 0 then
    if List.ClearItems then
      List:ClearItems()
    end
    return
  end
  if List.SetEntryList then
    List:SetEntryList(EntryTypeList)
  else
    _SP.Logger.LogWarn("[c_UMG_Chat_Main:ApplyDisplayMessageListToWidget] SetEntryList missing")
  end
end

function c_UMG_Chat_Main:RebuildMessageListWithHistoryStatus(PeerRoleID)
  local List = self.WidgetBP and self.WidgetBP.CustomView_List
  if nil == List then
    return
  end
  local StatusRemovedCount = self:StripHistoryStatusFromDisplayList()
  local StatusAddedCount = self:ApplyHistoryStatusToDisplayList(PeerRoleID)
  if StatusRemovedCount <= 0 and StatusAddedCount <= 0 then
    return
  end
  self:BeginSuppressMessageListScrollCallback()
  if StatusRemovedCount > 0 and List.RemoveItemByIndex then
    List:RemoveItemByIndex(0)
  end
  if StatusAddedCount > 0 then
    self:InsertHistoryStatusItemToWidget(List)
  end
  self:EndSuppressMessageListScrollCallback()
end

function c_UMG_Chat_Main:InsertHistoryStatusItemToWidget(List)
  local Entry = self.DisplayMessageList and self.DisplayMessageList[1]
  if nil == List or nil == Entry or nil == Entry.EntryType then
    return
  end
  if List.InsertItem then
    List:InsertItem(Entry.EntryType)
  else
    _SP.Logger.LogWarn("[c_UMG_Chat_Main:InsertHistoryStatusItemToWidget] InsertItem missing")
  end
end

function c_UMG_Chat_Main:BeginSuppressMessageListScrollCallback()
  self:ClearSuppressMessageListScrollCallbackTimer()
  self.bSuppressMessageListScrollCallback = true
end

function c_UMG_Chat_Main:EndSuppressMessageListScrollCallback()
  self:ClearSuppressMessageListScrollCallbackTimer()
  if self.ViewModel ~= nil and nil ~= self.ViewModel.StartTimer_Callback then
    self.SuppressMessageListScrollCallbackTimerHandleID = self.ViewModel:StartTimer_Callback(SUPPRESS_MESSAGE_LIST_SCROLL_CALLBACK_RESTORE_SECONDS, self, self.OnSuppressMessageListScrollCallbackRestore, {})
    return
  end
  self.bSuppressMessageListScrollCallback = false
end

function c_UMG_Chat_Main:OnSuppressMessageListScrollCallbackRestore()
  self.SuppressMessageListScrollCallbackTimerHandleID = nil
  self.bSuppressMessageListScrollCallback = false
end

function c_UMG_Chat_Main:ClearSuppressMessageListScrollCallbackTimer()
  if self.SuppressMessageListScrollCallbackTimerHandleID ~= nil and nil ~= self.ViewModel then
    self.ViewModel:ClearTimer(self.SuppressMessageListScrollCallbackTimerHandleID)
  end
  self.SuppressMessageListScrollCallbackTimerHandleID = nil
end

function c_UMG_Chat_Main:IsMockChatRequestEnabled()
  local Socialization = self.Socialization
  if nil == Socialization or nil == Socialization.GetSubModuleSystem then
    return false
  end
  local ChatSystem = Socialization:GetSubModuleSystem("Chat")
  if nil == ChatSystem or nil == ChatSystem._Mock_IsRequestEnabled then
    return false
  end
  return ChatSystem:_Mock_IsRequestEnabled() == true
end

function c_UMG_Chat_Main:RequestOlderHistoryMessagesNow(PeerRoleID)
  self.MockOlderHistoryRequestTimerHandleID = nil
  if not self.bHistoryLoading then
    return
  end
  if self:GetSelectedPeerRoleID() ~= PeerRoleID then
    self.bHistoryLoading = false
    self:ClearHistoryLoadingIndicatorTimer()
    self:RebuildMessageListWithHistoryStatus(PeerRoleID)
    return
  end
  local Socialization = self.Socialization
  if nil == Socialization or nil == Socialization.Request_OlderChatMessageList then
    self.bHistoryLoading = false
    self:ClearHistoryLoadingIndicatorTimer()
    self:RebuildMessageListWithHistoryStatus(PeerRoleID)
    return
  end
  local bAccepted = Socialization:Request_OlderChatMessageList(PeerRoleID)
  if bAccepted then
    self.bHasLoadedOlderHistory = true
  else
    self.bHistoryLoading = false
    self:ClearHistoryLoadingIndicatorTimer()
    self:RebuildMessageListWithHistoryStatus(PeerRoleID)
  end
end

function c_UMG_Chat_Main:ClearHistoryLoadingIndicatorTimer()
  if self.HistoryLoadingIndicatorTimerHandleID ~= nil and nil ~= self.ViewModel then
    self.ViewModel:ClearTimer(self.HistoryLoadingIndicatorTimerHandleID)
  end
  self.HistoryLoadingIndicatorTimerHandleID = nil
end

function c_UMG_Chat_Main:OnHistoryLoadingIndicatorDelayElapsed(PeerRoleID)
  self.HistoryLoadingIndicatorTimerHandleID = nil
  if not self.bHistoryLoading then
    return
  end
  if self:GetSelectedPeerRoleID() ~= PeerRoleID then
    return
  end
  local List = self.WidgetBP and self.WidgetBP.CustomView_List
  if nil == List then
    return
  end
  self:BeginSuppressMessageListScrollCallback()
  local StatusRemovedCount = self:StripHistoryStatusFromDisplayList()
  if StatusRemovedCount > 0 and List.RemoveItemByIndex then
    List:RemoveItemByIndex(0)
  end
  local StatusAddedCount = self:ApplyHistoryStatusToDisplayList(PeerRoleID)
  if StatusAddedCount > 0 then
    self:ApplyDisplayMessageListToWidget(List)
  end
  self:EndSuppressMessageListScrollCallback()
end

function c_UMG_Chat_Main:TryLoadOlderHistoryMessages()
  if self.bHistoryLoading or self.bSuppressMessageListScrollCallback then
    return
  end
  local PeerRoleID = self:GetSelectedPeerRoleID()
  if nil == PeerRoleID or PeerRoleID <= 0 then
    return
  end
  local Socialization = self.Socialization
  if nil == Socialization or nil == Socialization.Request_OlderChatMessageList then
    return
  end
  if not Socialization.GetChatHistoryHasMore or Socialization:GetChatHistoryHasMore(PeerRoleID) ~= true then
    return
  end
  local List = self.WidgetBP and self.WidgetBP.CustomView_List
  if nil == List then
    return
  end
  self.bHistoryLoading = true
  self:ClearHistoryLoadingIndicatorTimer()
  if nil ~= self.ViewModel and nil ~= self.ViewModel.StartTimer_Callback then
    self.HistoryLoadingIndicatorTimerHandleID = self.ViewModel:StartTimer_Callback(HISTORY_LOADING_INDICATOR_DELAY_SECONDS, self, self.OnHistoryLoadingIndicatorDelayElapsed, {PeerRoleID})
  else
    self:OnHistoryLoadingIndicatorDelayElapsed(PeerRoleID)
  end
  if nil ~= self.MockOlderHistoryRequestTimerHandleID and nil ~= self.ViewModel then
    self.ViewModel:ClearTimer(self.MockOlderHistoryRequestTimerHandleID)
    self.MockOlderHistoryRequestTimerHandleID = nil
  end
  if self:IsMockChatRequestEnabled() and nil ~= self.ViewModel and nil ~= self.ViewModel.StartTimer_Callback then
    self.MockOlderHistoryRequestTimerHandleID = self.ViewModel:StartTimer_Callback(MOCK_OLDER_HISTORY_REQUEST_DELAY_SECONDS, self, self.RequestOlderHistoryMessagesNow, {PeerRoleID})
    return
  end
  self:RequestOlderHistoryMessagesNow(PeerRoleID)
end

function c_UMG_Chat_Main:OnMessageListScrolled(_, ItemOffset, _DistanceRemaining)
  if self.bSuppressMessageListScrollCallback or self.bHistoryLoading then
    return
  end
  self:MarkCurrentConversationRead()
  local Offset = tonumber(ItemOffset)
  if nil == Offset then
    return
  end
  if Offset >= 0.01 then
    return
  end
  self:TryLoadOlderHistoryMessages()
end

function c_UMG_Chat_Main:TryDiffCachedMessageList(PeerRoleID, NewMessageList)
  local CachedMessageList = self.CachedMessageList
  if nil == CachedMessageList or #CachedMessageList <= 0 then
    return nil
  end
  if nil == self.CachedMessageListPeerRoleID or self.CachedMessageListPeerRoleID ~= PeerRoleID then
    return nil
  end
  if type(NewMessageList) ~= "table" or #NewMessageList <= 0 then
    return nil
  end
  local OldLen = #CachedMessageList
  local NewLen = #NewMessageList
  local OldFirstSeq = tonumber(CachedMessageList[1] and CachedMessageList[1].Seq)
  if nil == OldFirstSeq then
    return nil
  end
  local StartInNew
  for Index = 1, NewLen do
    local Message = NewMessageList[Index]
    if nil ~= Message and tonumber(Message.Seq) == OldFirstSeq then
      StartInNew = Index
      break
    end
  end
  if nil == StartInNew or NewLen < StartInNew + OldLen - 1 then
    return nil
  end
  local TailStart = StartInNew + OldLen
  return {
    HeadCount = StartInNew - 1,
    TailStart = TailStart,
    TailCount = NewLen - TailStart + 1
  }
end

function c_UMG_Chat_Main:ApplyFullMessageListRefresh(List, MessageList, LocalRoleID)
  local LastMessageSendTime
  if not self:IsAtChatHistoryHead() then
    local FirstMessage = type(MessageList) == "table" and MessageList[1] or nil
    LastMessageSendTime = FirstMessage and math.max(0, math.floor(tonumber(FirstMessage.SendTime) or 0)) or nil
  end
  local DisplayList, EntryTypeList = self:BuildDisplayMessageList(MessageList, LocalRoleID, LastMessageSendTime)
  self.DisplayMessageList = DisplayList
  if #EntryTypeList <= 0 then
    if List.ClearItems then
      List:ClearItems()
    end
    return
  end
end

function c_UMG_Chat_Main:ApplyIncrementalMessageListRefresh(List, MessageList, LocalRoleID, MessageDiff, bMarkCommonIn)
  local HeadCount = MessageDiff.HeadCount or 0
  local TailCount = MessageDiff.TailCount or 0
  if HeadCount <= 0 and TailCount <= 0 then
    return 0
  end
  local OldDisplayList = self.DisplayMessageList or {}
  local NewDisplayList = OldDisplayList
  local HeadDisplayAdded = 0
  local HeadEntryTypeList
  if HeadCount > 0 then
    local HeadMessageList = {}
    for Index = 1, HeadCount do
      HeadMessageList[#HeadMessageList + 1] = MessageList[Index]
    end
    local LastMessageSendTime
    if not self:IsAtChatHistoryHead() then
      local FirstMessage = HeadMessageList[1]
      LastMessageSendTime = FirstMessage and math.max(0, math.floor(tonumber(FirstMessage.SendTime) or 0)) or nil
    end
    local NextMessage = MessageList[HeadCount + 1]
    local NextMessageSendTime = NextMessage and math.max(0, math.floor(tonumber(NextMessage.SendTime) or 0)) or nil
    local HeadDisplayList
    HeadDisplayList, HeadEntryTypeList = self:BuildDisplayMessageList(HeadMessageList, LocalRoleID, LastMessageSendTime, NextMessageSendTime)
    local StatusEntryType
    if self.bHistoryLoading then
      StatusEntryType = ENTRY_TYPE_LOADING
    elseif self:IsAtChatHistoryHead() and self.bHasLoadedOlderHistory then
      StatusEntryType = ENTRY_TYPE_ALL_HISTORY_LOADED
    end
    if nil ~= StatusEntryType then
      table.insert(HeadDisplayList, 1, self:MakeHistoryStatusEntry(StatusEntryType))
      table.insert(HeadEntryTypeList, 1, StatusEntryType)
    end
    HeadDisplayAdded = #HeadDisplayList
    NewDisplayList = {}
    for _, Entry in ipairs(HeadDisplayList) do
      NewDisplayList[#NewDisplayList + 1] = Entry
    end
    for _, Entry in ipairs(OldDisplayList) do
      NewDisplayList[#NewDisplayList + 1] = Entry
    end
  end
  local TailDisplayList, TailEntryTypeList
  if TailCount > 0 then
    local TailMessageList = {}
    local TailStart = MessageDiff.TailStart
    for Index = 0, TailCount - 1 do
      TailMessageList[#TailMessageList + 1] = MessageList[TailStart + Index]
    end
    local PrevMessage = MessageList[TailStart - 1]
    local LastMessageSendTime = PrevMessage and math.max(0, math.floor(tonumber(PrevMessage.SendTime) or 0)) or nil
    TailDisplayList, TailEntryTypeList = self:BuildDisplayMessageList(TailMessageList, LocalRoleID, LastMessageSendTime)
    for _, Entry in ipairs(TailDisplayList) do
      NewDisplayList[#NewDisplayList + 1] = Entry
    end
  end
  self.DisplayMessageList = NewDisplayList
  if HeadCount > 0 and nil ~= HeadEntryTypeList and #HeadEntryTypeList > 0 then
    if List.InsertItems then
      List:InsertItems(HeadEntryTypeList)
    elseif List.InsertItem then
      for Index = #HeadEntryTypeList, 1, -1 do
        List:InsertItem(HeadEntryTypeList[Index])
      end
    else
      _SP.Logger.LogWarn("[c_UMG_Chat_Main:ApplyIncrementalMessageListRefresh] InsertItems/InsertItem missing")
    end
  end
  if nil == TailEntryTypeList or #TailEntryTypeList <= 0 then
    return HeadDisplayAdded
  end
  if TailDisplayList then
    local bHasSelfMessage = false
    if not bMarkCommonIn then
      for _, Entry in ipairs(TailDisplayList) do
        local Msg = Entry.Message
        if Msg and tonumber(Msg.SenderRoleID) == LocalRoleID then
          bHasSelfMessage = true
          break
        end
      end
    end
    if bMarkCommonIn or bHasSelfMessage then
      for _, Entry in ipairs(TailDisplayList) do
        if Entry.EntryType == ENTRY_TYPE_PLAYER_LEFT or Entry.EntryType == ENTRY_TYPE_PLAYER_RIGHT then
          Entry.bPlayCommonIn = true
        end
      end
    end
  end
  if 1 == #TailEntryTypeList and List.AddItem then
    List:AddItem(TailEntryTypeList[1])
  elseif List.AddItems then
    List:AddItems(TailEntryTypeList)
  elseif List.AddItem then
    for _, EntryType in ipairs(TailEntryTypeList) do
      List:AddItem(EntryType)
    end
  else
    _SP.Logger.LogWarn("[c_UMG_Chat_Main:ApplyIncrementalMessageListRefresh] AddItem/AddItems missing")
  end
  return HeadDisplayAdded
end

function c_UMG_Chat_Main:BuildEntryTypeListFromDisplayMessageList(DisplayList)
  local EntryTypeList = {}
  if type(DisplayList) ~= "table" then
    return EntryTypeList
  end
  for _, Entry in ipairs(DisplayList) do
    if nil ~= Entry and nil ~= Entry.EntryType then
      EntryTypeList[#EntryTypeList + 1] = Entry.EntryType
    end
  end
  return EntryTypeList
end

function c_UMG_Chat_Main:ScrollMessageListToBottom()
  local List = self.WidgetBP and self.WidgetBP.CustomView_List
  if nil == List then
    return
  end
  if List.ScrollToBottom then
    List:ScrollToBottom(true)
    return
  end
  local Count = self.DisplayMessageList and #self.DisplayMessageList or 0
  if Count > 0 and List.BP_ScrollItemIntoView then
    List:BP_ScrollItemIntoView(Count - 1)
  end
end

function c_UMG_Chat_Main:GetTimeSeparatorIntervalSeconds()
  local RawValue = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_ChatConstConfig, "TimeSeparatorIntervalSeconds")
  local Value = tonumber(RawValue)
  if nil == Value or Value < 0 then
    return 300
  end
  return math.floor(Value)
end

function c_UMG_Chat_Main:BuildDisplayMessageList(MessageList, LocalRoleID, LastMessageSendTime, NextMessageSendTime)
  local DisplayList = {}
  local EntryTypeList = {}
  if type(MessageList) ~= "table" then
    return DisplayList, EntryTypeList
  end
  local IntervalSeconds = self:GetTimeSeparatorIntervalSeconds()
  local PrevSendTime = LastMessageSendTime
  local MessageCount = #MessageList
  for Index, Message in ipairs(MessageList) do
    if nil ~= Message then
      local SendTime = math.max(0, math.floor(tonumber(Message.SendTime) or 0))
      local bNeedTimeSeparator = nil == PrevSendTime or IntervalSeconds < SendTime - PrevSendTime
      if bNeedTimeSeparator then
        DisplayList[#DisplayList + 1] = {EntryType = ENTRY_TYPE_TIME, SendTime = SendTime}
        EntryTypeList[#EntryTypeList + 1] = ENTRY_TYPE_TIME
      end
      local SenderRoleID = tonumber(Message.SenderRoleID) or 0
      local EntryType = LocalRoleID > 0 and SenderRoleID == LocalRoleID and ENTRY_TYPE_PLAYER_RIGHT or ENTRY_TYPE_PLAYER_LEFT
      DisplayList[#DisplayList + 1] = {EntryType = EntryType, Message = Message}
      EntryTypeList[#EntryTypeList + 1] = EntryType
      PrevSendTime = SendTime
      if Index == MessageCount and nil ~= NextMessageSendTime then
        local NextTime = math.max(0, math.floor(tonumber(NextMessageSendTime) or 0))
        if IntervalSeconds < NextTime - SendTime then
          DisplayList[#DisplayList + 1] = {EntryType = ENTRY_TYPE_TIME, SendTime = NextTime}
          EntryTypeList[#EntryTypeList + 1] = ENTRY_TYPE_TIME
        end
      end
    end
  end
  return DisplayList, EntryTypeList
end

function c_UMG_Chat_Main:FormatChatTimeSeparatorText(SendTime)
  local Clock = _SP.GameTimeClockSystem
  local Timestamp = math.max(0, math.floor(tonumber(SendTime) or 0))
  local Now = Clock:GetCurrentTimeInSeconds() or os.time()
  local TodayMidnight = Clock:GetMidnightTimestamp(Now)
  local YesterdayMidnight = TodayMidnight - 86400
  local TimeZoneOffset = Clock:GetTimeZoneOffset() or 0
  local Date = Clock:GetNewTimeData(Timestamp + TimeZoneOffset)
  local TimeText = string.format("%02d:%02d", Date.hour, Date.min)
  local TextID = self.ParentSubModule and self.ParentSubModule.SubModuleConfig and self.ParentSubModule.SubModuleConfig.TextID
  local TimeFormatID = TextID and TextID.TimeFormat or 1011210009
  local TimeYesterdayID = TextID and TextID.TimeYesterday or 1011210010
  if Timestamp >= TodayMidnight then
    return _SP.MultiLanguageManager:TryGetLocalizedText(TimeFormatID, nil, TimeText)
  end
  if Timestamp >= YesterdayMidnight then
    return _SP.MultiLanguageManager:TryGetLocalizedText(TimeYesterdayID, nil, TimeText)
  end
  local NowDate = Clock:GetNewTimeData(Now + TimeZoneOffset)
  local Content
  if Date.year == NowDate.year then
    Content = string.format("%02d/%02d %s", Date.month, Date.day, TimeText)
  else
    Content = string.format("%04d/%02d/%02d %s", Date.year, Date.month, Date.day, TimeText)
  end
  return _SP.MultiLanguageManager:TryGetLocalizedText(TimeFormatID, nil, Content)
end

function c_UMG_Chat_Main:OnMessageListEntryInitialized(_, Index, Widget)
  if nil == Widget then
    return
  end
  local EntryIndex = tonumber(Index) or 0
  local Entry = self.DisplayMessageList and self.DisplayMessageList[EntryIndex + 1]
  if nil == Entry then
    _SP.Logger.LogWarn("[c_UMG_Chat_Main:OnMessageListEntryInitialized] Entry missing, Index=%s", tostring(EntryIndex))
    return
  end
  local EntryType = Entry.EntryType
  if EntryType == ENTRY_TYPE_TIME then
    self:RefreshMessageTimeEntry(Widget, Entry)
  elseif EntryType == ENTRY_TYPE_PLAYER_LEFT or EntryType == ENTRY_TYPE_PLAYER_RIGHT then
    self:RefreshMessagePlayerEntry(Widget, Entry, EntryIndex)
  elseif EntryType == ENTRY_TYPE_LOADING then
    self:RefreshMessageLoadingEntry(Widget, Entry)
  elseif EntryType == ENTRY_TYPE_ALL_HISTORY_LOADED then
    self:RefreshMessageAllHistoryLoadedEntry(Widget, Entry)
  end
end

function c_UMG_Chat_Main:RefreshMessageLoadingEntry(Widget, Entry)
  local TextLoading = Widget and Widget.Text_Loading
  if nil == TextLoading or nil == TextLoading.SetText then
    _SP.Logger.LogWarn("[c_UMG_Chat_Main:RefreshMessageLoadingEntry] Text_Loading missing")
    return
  end
  local LocalizedTextID = Entry and Entry.LocalizedTextID
  if nil == LocalizedTextID then
    _SP.Logger.LogWarn("[c_UMG_Chat_Main:RefreshMessageLoadingEntry] LocalizedTextID missing")
    return
  end
  TextLoading:SetText(_SP.MultiLanguageManager:TryGetLocalizedText(LocalizedTextID))
  self:StopUserWidgetAnimation(Widget, "Common_In")
  self:StopUserWidgetAnimation(Widget, "Common_Loop")
  local args = {
    WidgetBP = Widget,
    AnimationName = "Common_In",
    LuaObject = self,
    Callback = function()
      self:PlayUserWidgetAnimation({
        WidgetBP = Widget,
        AnimationName = "Common_Loop",
        AnimationParams = {NumLoopsToPlay = 0}
      })
    end
  }
  self:PlayUserWidgetAnimation(args)
end

function c_UMG_Chat_Main:RefreshMessageAllHistoryLoadedEntry(Widget, Entry)
  local TextTips = Widget and Widget.Text_Tips
  if nil == TextTips or nil == TextTips.SetText then
    _SP.Logger.LogWarn("[c_UMG_Chat_Main:RefreshMessageAllHistoryLoadedEntry] Text_Tips missing")
    return
  end
  local LocalizedTextID = Entry and Entry.LocalizedTextID
  if nil == LocalizedTextID then
    _SP.Logger.LogWarn("[c_UMG_Chat_Main:RefreshMessageAllHistoryLoadedEntry] LocalizedTextID missing")
    return
  end
  TextTips:SetText(_SP.MultiLanguageManager:TryGetLocalizedText(LocalizedTextID))
end

function c_UMG_Chat_Main:OnMessageListEntryReleased(_, Index, Widget)
  if nil ~= Widget then
    self:StopUserWidgetAnimation(Widget, "Common_In")
    self:StopUserWidgetAnimation(Widget, "Common_Loop")
  end
end

function c_UMG_Chat_Main:RefreshMessageTimeEntry(Widget, Entry)
  local TextTime = Widget.Text_Time
  if nil == TextTime or nil == TextTime.SetText then
    _SP.Logger.LogWarn("[c_UMG_Chat_Main:RefreshMessageTimeEntry] Text_Time missing")
    return
  end
  TextTime:SetText(self:FormatChatTimeSeparatorText(Entry.SendTime))
end

function c_UMG_Chat_Main:RefreshMessagePlayerEntry(Widget, Entry, EntryIndex)
  local Message = Entry and Entry.Message
  if nil == Message then
    return
  end
  local SenderRoleID = tonumber(Message.SenderRoleID) or 0
  local Profile, RemarkName = self:ResolveMessageSenderDisplay(SenderRoleID, Entry.EntryType == ENTRY_TYPE_PLAYER_RIGHT)
  self:RefreshMessagePlayerName(Widget, Profile, RemarkName)
  self:RefreshMessagePlayerHead(Widget, Profile, EntryIndex)
  self:RefreshMessageBubble(Widget, Message, EntryIndex)
  if Entry.bPlayCommonIn then
    Entry.bPlayCommonIn = nil
    self:PlayUserWidgetAnimation({WidgetBP = Widget, AnimationName = "Common_In"})
    if Widget.Chat_Bubble then
      self:PlayUserWidgetAnimation({
        WidgetBP = Widget.Chat_Bubble,
        AnimationName = "Common_In"
      })
    end
  end
end

function c_UMG_Chat_Main:ResolveMessageSenderDisplay(SenderRoleID, bSelf)
  local Socialization = self.Socialization
  if nil == Socialization then
    return nil, nil
  end
  if bSelf then
    local Profile = Socialization.GetPlayerProfile and Socialization:GetPlayerProfile() or nil
    return Profile, nil
  end
  local FriendData = Socialization.GetFriendData and Socialization:GetFriendData(SenderRoleID) or nil
  local Profile = FriendData and FriendData.Profile or nil
  if nil == Profile and Socialization.GetOtherPlayerProfile then
    Profile = Socialization:GetOtherPlayerProfile(SenderRoleID)
  end
  local RemarkName = FriendData and FriendData.RemarkName or nil
  if "" == RemarkName then
    RemarkName = nil
  end
  return Profile, RemarkName
end

function c_UMG_Chat_Main:RefreshMessagePlayerName(Widget, Profile, RemarkName)
  local TextPlayerName = Widget.Text_PlayerName
  if nil == TextPlayerName or nil == TextPlayerName.SetText then
    return
  end
  local Nickname = tostring(Profile and Profile.Name or "")
  local NameWithCode = "" ~= Nickname and Profile and Profile.GetNameWithCode and Profile:GetNameWithCode() or ""
  local DisplayName
  if nil ~= RemarkName and "" ~= RemarkName then
    DisplayName = string.format("<%s>%s</>(%s)", "H_Blue34_C", tostring(RemarkName), NameWithCode)
  elseif "" ~= NameWithCode then
    DisplayName = NameWithCode
  else
    DisplayName = ""
  end
  TextPlayerName:SetText(DisplayName)
end

function c_UMG_Chat_Main:RefreshMessagePlayerHead(Widget, Profile, EntryIndex)
  local PlayerHead = Widget.PlayerHead
  if nil == PlayerHead then
    return
  end
  if PlayerHead.WBPSetDisableNotHit then
    PlayerHead:WBPSetDisableNotHit(true)
  end
  local LevelOverlay = PlayerHead.Overlay_Level or PlayerHead.Text_Level
  if LevelOverlay and LevelOverlay.SetVisibility then
    LevelOverlay:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  local IconLoader = self:GetIconLoader()
  if nil == IconLoader then
    return
  end
  local HeadIconID = tonumber(Profile and Profile.HeadIconID) or 0
  local HeadIconRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HeadIconTable, HeadIconID)
  local HeadIconPath = HeadIconRow and HeadIconRow.AssetPath
  if type(HeadIconPath) == "string" and "" ~= HeadIconPath then
    IconLoader:LoadIcon(HeadIconPath, self, self.OnMessageEntryTextureLoaded, EntryIndex, "PlayerHead", "Img_PlayerHead")
  end
  local HeadFrameID = tonumber(Profile and Profile.HeadFrameID) or 0
  local HeadFrameRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HeadFrameTable, HeadFrameID)
  local HeadFramePath = HeadFrameRow and HeadFrameRow.AssetPath
  if type(HeadFramePath) == "string" and "" ~= HeadFramePath then
    IconLoader:LoadIcon(HeadFramePath, self, self.OnMessageEntryTextureLoaded, EntryIndex, "PlayerHead", "Img_Frame")
  end
end

function c_UMG_Chat_Main:RefreshMessageBubble(Widget, Message, EntryIndex)
  local Bubble = Widget.Chat_Bubble
  if nil == Bubble then
    return
  end
  local Visible = UE.ESlateVisibility.SelfHitTestInvisible
  local Collapsed = UE.ESlateVisibility.Collapsed
  local MessageType = math.floor(tonumber(Message.MessageType) or 0)
  local bEmoji = MessageType == MESSAGE_TYPE_EMOJI
  local TextContent = Bubble.Text_Content
  if nil ~= TextContent then
    if TextContent.SetVisibility then
      TextContent:SetVisibility(bEmoji and Collapsed or Visible)
    end
    if not bEmoji and TextContent.SetText then
      TextContent:SetText(tostring(Message.Content or ""))
    end
  end
  local SizeBoxExpression = Bubble.SizeBox_Expression
  if nil ~= SizeBoxExpression and SizeBoxExpression.SetVisibility then
    SizeBoxExpression:SetVisibility(bEmoji and Visible or Collapsed)
  end
  if not bEmoji then
    return
  end
  local EmojiID = math.floor(tonumber(Message.EmojiID) or 0)
  local EmojiRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ChatEmojiTable, EmojiID)
  local ResourcePath = EmojiRow and EmojiRow.ResourcePath
  if type(ResourcePath) ~= "string" or "" == ResourcePath then
    _SP.Logger.LogWarn("[c_UMG_Chat_Main:RefreshMessageBubble] Emoji path missing, ID=%s", tostring(EmojiID))
    return
  end
  local IconLoader = self:GetIconLoader()
  if nil == IconLoader then
    return
  end
  IconLoader:LoadIcon(ResourcePath, self, self.OnMessageEntryTextureLoaded, EntryIndex, "Chat_Bubble", "Img_Expression")
end

function c_UMG_Chat_Main:OnMessageEntryTextureLoaded(Texture, EntryIndex, ParentName, ImgName)
  if nil == Texture or type(ParentName) ~= "string" or type(ImgName) ~= "string" then
    return
  end
  local List = self.WidgetBP and self.WidgetBP.CustomView_List
  local Widget = List and List.GetEntryWidgetFromItem and List:GetEntryWidgetFromItem(EntryIndex)
  local Parent = Widget and Widget[ParentName]
  local Image = Parent and Parent[ImgName]
  if nil == Image and "Chat_Bubble" == ParentName then
    local SizeBox = Parent and Parent.SizeBox_Expression
    Image = SizeBox and SizeBox[ImgName]
  end
  if Image and Image.SetBrushFromTexture then
    Image:SetBrushFromTexture(Texture)
  end
end

function c_UMG_Chat_Main:ClearDisplayMessageList()
  self.DisplayMessageList = {}
  self.CachedMessageList = nil
  self.CachedMessageListPeerRoleID = nil
  self.bHistoryLoading = false
  self.bHasLoadedOlderHistory = false
  self:ClearHistoryLoadingIndicatorTimer()
  self:ClearSuppressMessageListScrollCallbackTimer()
  self.bSuppressMessageListScrollCallback = false
  local List = self.WidgetBP and self.WidgetBP.CustomView_List
  if List and List.ClearItems then
    List:ClearItems()
  end
end

function c_UMG_Chat_Main:ClearDisplayList()
  self.DisplayConversationList = {}
  local List = self.WidgetBP and self.WidgetBP.UniFallView_Tab
  if List and List.ClearItems then
    List:ClearItems()
  end
  self:UpdateConversationEmptyState(false)
  self:UpdateRedDotIndicator()
end

function c_UMG_Chat_Main:IsConversationListOrderEqual(OldList, NewList)
  if type(OldList) ~= "table" or type(NewList) ~= "table" then
    return false
  end
  local Count = #NewList
  if #OldList ~= Count then
    return false
  end
  for Index = 1, Count do
    local OldConversation = OldList[Index]
    local NewConversation = NewList[Index]
    local OldID = OldConversation and tonumber(OldConversation.PeerRoleID)
    local NewID = NewConversation and tonumber(NewConversation.PeerRoleID)
    if OldID ~= NewID then
      return false
    end
  end
  return true
end

function c_UMG_Chat_Main:RefreshConversationList(bInit)
  local List = self.WidgetBP and self.WidgetBP.UniFallView_Tab
  if not List or not List.BP_SetListItems then
    _SP.Logger.LogWarn("[c_UMG_Chat_Main:RefreshConversationList] UniFallView_Tab missing")
    return
  end
  local Socialization = self.Socialization
  local NewList = Socialization and Socialization.GetChatConversationList and (Socialization:GetChatConversationList() or {}) or {}
  if not bInit and self:IsConversationListOrderEqual(self.DisplayConversationList, NewList) then
    return
  end
  self.DisplayConversationList = NewList
  if self.ChatMainUI and self.ChatMainUI.EnsureDefaultSelectedConversation then
    self.ChatMainUI:EnsureDefaultSelectedConversation(self.DisplayConversationList, bInit)
  end
  local Count = #self.DisplayConversationList
  local ListLen = List.GetListItems and List:GetListItems() or 0
  if ListLen <= 0 then
    List:BP_SetListItems(Count)
  elseif Count ~= ListLen then
    List:BP_ResetItems(Count)
  elseif List.ResetAllItems then
    List:ResetAllItems()
  end
  local SelectedIndex = self:GetSelectedConversationListIndex()
  if nil ~= SelectedIndex and List.BP_ScrollItemIntoView then
    List:BP_ScrollItemIntoView(SelectedIndex)
  elseif List.ScrollToTop then
    List:ScrollToTop()
  end
  if nil ~= SelectedIndex and List.BP_SetSelectedItem then
    List:BP_SetSelectedItem(SelectedIndex)
  end
  self:UpdateConversationEmptyState(Count > 0)
  self:UpdateRedDotIndicator()
  if bInit then
    List:PlayAnimationByOrder(0.02)
  end
end

function c_UMG_Chat_Main:GetRedDotIndicatorController()
  if self.ViewModel == nil then
    return nil
  end
  local Widget = self.WidgetBP and self.WidgetBP.RedDotIndicator
  if nil ~= Widget and self.ViewModel.GetWidgetLuaObjectByUserWidget then
    local Controller = self.ViewModel:GetWidgetLuaObjectByUserWidget(Widget)
    if nil ~= Controller then
      return Controller
    end
  end
  return nil
end

function c_UMG_Chat_Main:UpdateRedDotIndicator()
  local Controller = self:GetRedDotIndicatorController()
  if nil == Controller then
    return
  end
  Controller.WidgetRedDotInfo = {}
  local List = self.DisplayConversationList
  if type(List) ~= "table" or #List <= 0 then
    Controller:CleanRedDot()
    return
  end
  local RedDotCfg = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Socialization_Chat_ConversationTab
  for Index, Conversation in ipairs(List) do
    local PeerRoleID = Conversation and tonumber(Conversation.PeerRoleID)
    if nil ~= PeerRoleID and PeerRoleID > 0 then
      Controller:AddEntryRedDotInfo(RedDotCfg, Index - 1, PeerRoleID)
    end
  end
  Controller:UpdateRedDot()
end

function c_UMG_Chat_Main:GetSelectedConversationListIndex()
  local SelectedPeerRoleID = self:GetSelectedPeerRoleID()
  if nil == SelectedPeerRoleID or nil == self.DisplayConversationList then
    return nil
  end
  for Index, Conversation in ipairs(self.DisplayConversationList) do
    if nil ~= Conversation and tonumber(Conversation.PeerRoleID) == SelectedPeerRoleID then
      return Index - 1
    end
  end
  return nil
end

function c_UMG_Chat_Main:UpdateConversationEmptyState(bHasConversation)
  local Visible = UE.ESlateVisibility.SelfHitTestInvisible
  local Collapsed = UE.ESlateVisibility.Collapsed
  self:SetWidgetLuaBindingValue("Overlay_Normal_Visibility", bHasConversation and Visible or Collapsed)
  self:SetWidgetLuaBindingValue("VerticalBox_Tab_Visibility", bHasConversation and Visible or Collapsed)
  self:SetWidgetLuaBindingValue("VerticalBox_Empty_Visibility", bHasConversation and Collapsed or Visible)
  if self.WidgetBP then
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, bHasConversation and 1 or 2, false)
  end
end

function c_UMG_Chat_Main:GetConversationDataByIndex(Index)
  if nil == Index then
    return nil
  end
  local Entry = self.DisplayConversationList and self.DisplayConversationList[Index + 1]
  if nil == Entry then
    return nil
  end
  return {Data = Entry}
end

function c_UMG_Chat_Main:GetSelectedPeerRoleID()
  return self.ChatMainUI and self.ChatMainUI.GetSelectedPeerRoleID and self.ChatMainUI:GetSelectedPeerRoleID() or nil
end

function c_UMG_Chat_Main:GetChatInputText()
  local TextContent = self:GetChatInputTextWidget()
  if TextContent and TextContent.GetText then
    return tostring(TextContent:GetText()) or ""
  end
  return ""
end

function c_UMG_Chat_Main:GetChatInputTextWidget()
  local EditableText = self.WidgetBP and self.WidgetBP.EditableText
  return EditableText and EditableText.Text_Content or nil
end

function c_UMG_Chat_Main:SetChatInputText(Text)
  local TextContent = self:GetChatInputTextWidget()
  if TextContent and TextContent.SetText then
    TextContent:SetText(Text and tostring(Text) or "")
    return
  end
  self:SetWidgetLuaBindingValue("EditableText_Text_Content_Text", Text and tostring(Text) or "")
end

function c_UMG_Chat_Main:MarkCurrentConversationRead()
  local Now = _SP.GameTimeClockSystem:GetCurrentTimeInSeconds()
  Now = tonumber(Now) or 0
  local LastTime = tonumber(self.LastMarkCurrentConversationReadTime) or 0
  if Now - LastTime < 1 then
    return
  end
  local ChatMainUI = self.ChatMainUI
  if nil == ChatMainUI or nil == ChatMainUI.RequestClearChatUnread then
    return
  end
  local PeerRoleID = ChatMainUI.GetSelectedPeerRoleID and ChatMainUI:GetSelectedPeerRoleID() or nil
  if ChatMainUI:RequestClearChatUnread(PeerRoleID) then
    self.LastMarkCurrentConversationReadTime = Now
  end
end

function c_UMG_Chat_Main:OnChatInputFocusReceived(_)
  self:MarkCurrentConversationRead()
end

function c_UMG_Chat_Main:BindEvent_EditableText_Text_Content_OnTextChanged(Text)
  _SP.Logger.Log("[c_UMG_Chat_Main:BindEvent_EditableText_Text_Content_OnTextChanged] TextChanged, Text=%s", tostring(Text))
  local TextContent = self:GetChatInputTextWidget()
  if TextContent and TextContent.IsComposing and TextContent:IsComposing() then
    return
  end
  self:MarkCurrentConversationRead()
  local NewText = self:TrySanitizeChatInput(Text)
  self:UpdateMessageTooLongTips(NewText)
end

function c_UMG_Chat_Main:BindEvent_EditableText_Text_Content_OnTextCommitted(Text, CommitMethod)
  _SP.Logger.Log("[c_UMG_Chat_Main:BindEvent_EditableText_Text_Content_OnTextCommitted] TextCommitted, Text=%s, CommitMethod=%s", tostring(Text), tostring(CommitMethod))
  self:MarkCurrentConversationRead()
  local NewText = self:TrySanitizeChatInput(Text)
  self:UpdateMessageTooLongTips(NewText)
  if CommitMethod == UE.ETextCommit.OnEnter then
    self:BindEvent_Btn_Send_ButtonClickedEvent()
  end
end

function c_UMG_Chat_Main:SanitizeChatInputText(Text)
  if nil == Text or "" == Text then
    return ""
  end
  local Result = {}
  for _, Code in utf8.codes(tostring(Text)) do
    if Code <= 65535 and 8205 ~= Code and 65039 ~= Code and 65038 ~= Code and (not (Code >= 127995) or not (Code <= 127999)) then
      Result[#Result + 1] = utf8.char(Code)
    end
  end
  return table.concat(Result)
end

function c_UMG_Chat_Main:TrySanitizeChatInput(Text)
  local InText = nil ~= Text and tostring(Text) or self:GetChatInputText()
  local NewText = self:SanitizeChatInputText(InText)
  if NewText ~= InText then
    self:SetChatInputText(NewText)
  end
  return NewText
end

function c_UMG_Chat_Main:UpdateMessageTooLongTips(Text)
  local Content = nil ~= Text and tostring(Text) or self:GetChatInputText()
  local Socialization = self.Socialization
  local bTooLong = Socialization and Socialization.CheckChatTextTooLong and Socialization:CheckChatTextTooLong(Content) or false
  local bDisableSend = nil ~= Content:match("^%s*$") or bTooLong
  local BtnSend = self.WidgetBP and self.WidgetBP.Btn_Send
  if BtnSend and BtnSend.WBPSetDisableNotHit then
    BtnSend:WBPSetDisableNotHit(bDisableSend)
  end
  local NewVisibility = bTooLong and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  local PrevVisibility = self.WidgetBinding and self.WidgetBinding.Overlay_Tips_Visibility
  if PrevVisibility == NewVisibility then
    return
  end
  self:SetWidgetLuaBindingValue("Overlay_Tips_Visibility", NewVisibility)
  if bTooLong then
    self:PlayAnimation("Tips_In")
  end
end

function c_UMG_Chat_Main:TrySendChatText()
  local PeerRoleID = self:GetSelectedPeerRoleID()
  if nil == PeerRoleID or PeerRoleID <= 0 then
    _SP.Logger.LogWarn("[c_UMG_Chat_Main:TrySendChatText] no selected conversation")
    return false
  end
  self:MarkCurrentConversationRead()
  local Content = self:GetChatInputText()
  if nil ~= Content:match("^%s*$") then
    return false
  end
  local Socialization = self.Socialization
  if nil == Socialization or nil == Socialization.Request_SendChatText then
    _SP.Logger.LogWarn("[c_UMG_Chat_Main:TrySendChatText] Socialization.Request_SendChatText missing")
    return false
  end
  if Socialization.CheckChatTextTooLong and Socialization:CheckChatTextTooLong(Content) then
    return false
  end
  local bAccepted = Socialization:Request_SendChatText(PeerRoleID, Content)
  if not bAccepted then
    _SP.Logger.LogWarn("[c_UMG_Chat_Main:TrySendChatText] Request_SendChatText rejected, PeerRoleID=%s", tostring(PeerRoleID))
    return false
  end
  self:SetChatInputText("")
  self:UpdateMessageTooLongTips("")
  return true
end

function c_UMG_Chat_Main:OpenChatListMenu()
  local Anchor = self.WidgetBP and self.WidgetBP.Btn_Action
  local FilterCommon = self:GetOtherSubModule("FilterCommon")
  local CommonListMenuAction = FilterCommon and FilterCommon.SubModuleConfig and FilterCommon.SubModuleConfig.CommonListMenuAction
  if type(CommonListMenuAction) ~= "table" then
    _SP.Logger.LogWarn("[c_UMG_Chat_Main:OpenChatListMenu] CommonListMenuAction missing")
    return
  end
  local PeerRoleID = self:GetSelectedPeerRoleID()
  if nil == PeerRoleID then
    _SP.Logger.LogWarn("[c_UMG_Chat_Main:OpenChatListMenu] PeerRoleID missing")
    return
  end
  self:MarkCurrentConversationRead()
  local Socialization = self.Socialization
  local FriendData = Socialization and Socialization.GetFriendData and Socialization:GetFriendData(PeerRoleID) or nil
  if nil == FriendData then
    _SP.Logger.LogWarn("[c_UMG_Chat_Main:OpenChatListMenu] FriendData missing, PeerRoleID=%s", tostring(PeerRoleID))
    return
  end
  local OptionList = {
    CommonListMenuAction.ViewCard,
    CommonListMenuAction.EditRemark,
    CommonListMenuAction.AddBlacklist,
    CommonListMenuAction.Report
  }
  if self.bShowOnlineId and nil ~= CommonListMenuAction.ViewPSCard then
    OptionList[#OptionList + 1] = CommonListMenuAction.ViewPSCard
  end
  OptionList[#OptionList + 1] = CommonListMenuAction.RemoveFriend
  OptionList[#OptionList + 1] = CommonListMenuAction.CloseChat
  local GFP = self:GetOtherSubModule("GlobalFloatingPrompt")
  if not (GFP and GFP.AddFloatingWindowToTarget) or not Anchor then
    _SP.Logger.LogWarn("[c_UMG_Chat_Main:OpenChatListMenu] GFP or anchor missing")
    return
  end
  self:CloseExpressionPanel()
  self:CloseChatListMenu()
  self.MenuGFP = GFP
  local CommonListSystem = FilterCommon and FilterCommon.GetSubModuleSystem and FilterCommon:GetSubModuleSystem("CommonList")
  if GFP.RegisterFloatingWindowCloseCallBack then
    self.MenuCloseBindID = GFP:RegisterFloatingWindowCloseCallBack(self, self.OnChatListMenuClosed)
  end
  GFP:AddFloatingWindowToTarget(Anchor, 10004, {
    DisplayDirectionType = _SP.DataManager.DataEnumTypeConfig.DisplayDirectionType.BelowRight
  }, {
    OptionList = OptionList,
    OnOptionSelected = function(ConfigID)
      if not CommonListSystem then
        return
      end
      if ConfigID == CommonListMenuAction.ViewCard then
        if CommonListSystem.OnViewCardSelected then
          CommonListSystem:OnViewCardSelected(FriendData, "Chat")
        end
      elseif ConfigID == CommonListMenuAction.ViewPSCard then
        if CommonListSystem.OnViewPSCardSelected then
          CommonListSystem:OnViewPSCardSelected(FriendData)
        end
      elseif ConfigID == CommonListMenuAction.EditRemark then
        if CommonListSystem.OnEditRemarkSelected then
          CommonListSystem:OnEditRemarkSelected(FriendData, self.ViewModelID)
        end
      elseif ConfigID == CommonListMenuAction.AddBlacklist then
        if CommonListSystem.OnAddBlacklistSelected then
          local AddChannel = CommonListSystem.GetFriendBlackAddChannel and CommonListSystem:GetFriendBlackAddChannel("Chat") or nil
          CommonListSystem:OnAddBlacklistSelected(FriendData, AddChannel)
        end
      elseif ConfigID == CommonListMenuAction.RemoveFriend then
        if CommonListSystem.OnRemoveFriendSelected then
          CommonListSystem:OnRemoveFriendSelected(FriendData)
        end
      elseif ConfigID == CommonListMenuAction.CloseChat then
        if CommonListSystem.OnCloseChatSelected then
          CommonListSystem:OnCloseChatSelected(FriendData)
        end
      elseif ConfigID == CommonListMenuAction.Report and CommonListSystem.OnReportPopupSelected then
        CommonListSystem:OnReportPopupSelected(FriendData, self.ViewModelID)
      end
    end
  })
end

function c_UMG_Chat_Main:CloseChatListMenu()
  local GFP = self.MenuGFP
  if GFP and GFP.CloseFloatingWindow then
    GFP:CloseFloatingWindow()
  end
  self:ClearChatListMenuCloseCallback()
  self.MenuGFP = nil
end

function c_UMG_Chat_Main:ClearChatListMenuCloseCallback()
  if self.MenuCloseBindID and self.MenuGFP and self.MenuGFP.UnRegisterFloatingWindowCloseCallBack then
    self.MenuGFP:UnRegisterFloatingWindowCloseCallBack(self.MenuCloseBindID)
  end
  self.MenuCloseBindID = nil
end

function c_UMG_Chat_Main:OnChatListMenuClosed()
  self:ClearChatListMenuCloseCallback()
  self.MenuGFP = nil
end

function c_UMG_Chat_Main:OpenExpressionPanel()
  local Anchor = self.WidgetBP and self.WidgetBP.Canvas_Expression
  local GFP = self:GetOtherSubModule("GlobalFloatingPrompt")
  if not (GFP and GFP.AddFloatingWindowToTarget) or not Anchor then
    _SP.Logger.LogWarn("[c_UMG_Chat_Main:OpenExpressionPanel] GFP or anchor missing")
    return
  end
  self:MarkCurrentConversationRead()
  self:CloseChatListMenu()
  self:CloseExpressionPanel()
  self.ExpressionGFP = GFP
  if GFP.RegisterFloatingWindowCloseCallBack then
    self.ExpressionCloseBindID = GFP:RegisterFloatingWindowCloseCallBack(self, self.OnExpressionPanelClosed)
  end
  GFP:AddFloatingWindowToTarget(Anchor, 10005, {
    DisplayDirectionType = _SP.DataManager.DataEnumTypeConfig.DisplayDirectionType.AboveRight
  }, {
    OnExpressionSelected = function(ExpressionID)
      self:OnExpressionSelected(ExpressionID)
    end
  })
end

function c_UMG_Chat_Main:CloseExpressionPanel()
  local GFP = self.ExpressionGFP
  if GFP and GFP.CloseFloatingWindow then
    GFP:CloseFloatingWindow()
  end
  self:ClearExpressionPanelCloseCallback()
  self.ExpressionGFP = nil
end

function c_UMG_Chat_Main:ClearExpressionPanelCloseCallback()
  if self.ExpressionCloseBindID and self.ExpressionGFP and self.ExpressionGFP.UnRegisterFloatingWindowCloseCallBack then
    self.ExpressionGFP:UnRegisterFloatingWindowCloseCallBack(self.ExpressionCloseBindID)
  end
  self.ExpressionCloseBindID = nil
end

function c_UMG_Chat_Main:OnExpressionPanelClosed()
  self:ClearExpressionPanelCloseCallback()
  self.ExpressionGFP = nil
end

function c_UMG_Chat_Main:TrySendChatEmoji(ExpressionID)
  local PeerRoleID = self:GetSelectedPeerRoleID()
  if nil == PeerRoleID or PeerRoleID <= 0 then
    _SP.Logger.LogWarn("[c_UMG_Chat_Main:TrySendChatEmoji] no selected conversation")
    return false
  end
  self:MarkCurrentConversationRead()
  local EmojiID = math.floor(tonumber(ExpressionID) or 0)
  if EmojiID <= 0 then
    _SP.Logger.LogWarn("[c_UMG_Chat_Main:TrySendChatEmoji] invalid ExpressionID=%s", tostring(ExpressionID))
    return false
  end
  local Socialization = self.Socialization
  if nil == Socialization or nil == Socialization.Request_SendChatEmoji then
    _SP.Logger.LogWarn("[c_UMG_Chat_Main:TrySendChatEmoji] Socialization.Request_SendChatEmoji missing")
    return false
  end
  local bAccepted = Socialization:Request_SendChatEmoji(PeerRoleID, EmojiID)
  if not bAccepted then
    _SP.Logger.LogWarn("[c_UMG_Chat_Main:TrySendChatEmoji] Request_SendChatEmoji rejected, PeerRoleID=%s EmojiID=%s", tostring(PeerRoleID), tostring(EmojiID))
    return false
  end
  return true
end

function c_UMG_Chat_Main:OnExpressionSelected(ExpressionID)
  self:TrySendChatEmoji(ExpressionID)
end

function c_UMG_Chat_Main:OpenInitiateMain()
  _SP.SystemFunctionController:SwitchMutexGroup("ChatInitiateUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "ChatInitiateUI", {}, false)
end

function c_UMG_Chat_Main:BindEvent_UniFallView_Tab_BP_OnEntryInitialized(_, _, _)
end

function c_UMG_Chat_Main:BindEvent_UniFallView_Tab_BP_OnEntryReleased(_, _, _)
end

function c_UMG_Chat_Main:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  self:MarkCurrentConversationRead()
  if self.ChatMainUI and self.ChatMainUI.TryExitSystem then
    self.ChatMainUI:TryExitSystem()
  else
    _SP.Logger.LogWarn("[c_UMG_Chat_Main:CloseGroup] ChatMainUI.TryExitSystem missing")
  end
end

function c_UMG_Chat_Main:BindEvent_Btn_Initiate_ButtonClickedEvent()
  self:OpenInitiateMain()
end

function c_UMG_Chat_Main:BindEvent_Btn_InitiateEmpty_ButtonClickedEvent()
  self:OpenInitiateMain()
end

function c_UMG_Chat_Main:BindEvent_Btn_Send_ButtonClickedEvent()
  self:TrySendChatText()
end

function c_UMG_Chat_Main:BindEvent_Btn_Action_ButtonClickedEvent()
  self:OpenChatListMenu()
end

function c_UMG_Chat_Main:BindEvent_Btn_Expression_ButtonClickedEvent()
  self:OpenExpressionPanel()
end

return c_UMG_Chat_Main
