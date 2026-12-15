local c_UMG_Friend_ReportChat_Popup = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Friend_ReportChat_Popup:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Popup_Top_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    WidgetSwitcher_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Number_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EmptyPlaceHolder_TextBlock_NoItemTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_3_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_2_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.ChatSelect = {}
  self.ChatEvidenceCandidates = {}
  self.UniFallViewBindEvents = {}
  self.ChatHistoryResultBindID = nil
  self._ChatHistoryPullState = nil
  self._ChatHistoryPullTickHandle = nil
  self.Socialization = self:GetOtherSubModule("Socialization")
  self.Profile = {}
end

function c_UMG_Friend_ReportChat_Popup:OnUnInitialize()
  self:_StopChatHistoryPull()
  if self.ChatHistoryResultBindID ~= nil and self.Socialization and self.Socialization.UnRegisterOnChatHistoryResultDelegate then
    self.Socialization:UnRegisterOnChatHistoryResultDelegate(self.ChatHistoryResultBindID)
    self.ChatHistoryResultBindID = nil
  end
  for _, BindID in pairs(self.UniFallViewBindEvents) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BindID)
  end
  self.UniFallViewBindEvents = {}
  self.ChatSelect = {}
end

function c_UMG_Friend_ReportChat_Popup:OnShow()
  self:_StopChatHistoryPull()
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_2_Text_Info_Text", 1951000029)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_3_Text_Info_Text", 1951000030)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Top_TextBlock_Title_Text", 1011230014)
  self:SetWidgetLuaBindingLocalizedText("Text_Title_Text", 1011230015)
  self:SetWidgetLuaBindingLocalizedText("EmptyPlaceHolder_TextBlock_NoItemTips_Text", 1011230017)
  self.ReportMain = self.ViewModel:GetWidgetLuaObject("UMG_Friend_ReportMain")
  if self.ReportMain and self.ReportMain.GetProfile then
    local SelectList = self.ReportMain:GetSelectList()
    local ChatSelect = _SP.DeepCopyTable(SelectList, {})
    self.ChatSelect = ChatSelect
    local Profile = self.ReportMain:GetProfile()
    if self.Profile ~= Profile then
      self.Profile = Profile
      self.ChatSelect = {}
    end
  end
  if self.Socialization == nil then
    _SP.Logger.LogWarn("c_UMG_Friend_ReportChat_Popup:OnShow: socialization module is unavailable")
    return
  end
  if nil == self.ChatHistoryResultBindID and self.Socialization.RegisterOnChatHistoryResultDelegate then
    self.ChatHistoryResultBindID = self.Socialization:RegisterOnChatHistoryResultDelegate(self, self.OnChatHistoryResult)
  end
  if nil == self.UniFallViewBindEvents.ListScrolled then
    self.UniFallViewBindEvents.ListScrolled = _SP.DelegateEntry:RegisterCPPDelegate_DragSurface(self.WidgetBP.UniFallView_List.BP_OnListViewScrolled, self, self._OnChatListScrolled)
    self.UniFallViewBindEvents.MouseWheel = _SP.DelegateEntry:RegisterCPPDelegate_DragSurface(self.WidgetBP.UniFallView_List.BP_OnMouseWheel, self, self._OnChatListMouseWheel)
  end
  self:RefreshTextNumber()
  self:RefreshUniFallView(true)
  if self.Profile and self.Profile.UID and self.Socialization.Request_ChatEvidenceCandidates then
    self._ChatHistoryPullState = {FromSeq = 0, bWaitingForResponse = false}
    self:_QueueChatHistoryPull()
    self:_TryPullChatHistory()
  else
    _SP.Logger.LogWarn("c_UMG_Friend_ReportChat_Popup:OnShow: target profile uid is unavailable")
  end
end

function c_UMG_Friend_ReportChat_Popup:OnHidden()
  self:_StopChatHistoryPull()
  if self.ChatHistoryResultBindID ~= nil and self.Socialization and self.Socialization.UnRegisterOnChatHistoryResultDelegate then
    self.Socialization:UnRegisterOnChatHistoryResultDelegate(self.ChatHistoryResultBindID)
    self.ChatHistoryResultBindID = nil
  end
  for _, v in pairs(self.UniFallViewBindEvents) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
  end
  self.UniFallViewBindEvents = {}
end

function c_UMG_Friend_ReportChat_Popup:OnChatHistoryResult(Result, PeerRoleID)
  if self.Profile == nil or tonumber(PeerRoleID) ~= tonumber(self.Profile.UID) then
    return
  end
  _SP.Logger.LogFormat("c_UMG_Friend_ReportChat_Popup:OnChatHistoryResult result=%s peer_role_id=%s", tostring(Result), tostring(PeerRoleID))
  local PreviousCandidateCount = #self.ChatEvidenceCandidates
  if 0 == Result then
    self:RefreshUniFallView()
  end
  local PullState = self._ChatHistoryPullState
  if nil == PullState or not PullState.bWaitingForResponse then
    return
  end
  PullState.bWaitingForResponse = false
  if 0 ~= Result then
    return
  end
  if #self.ChatEvidenceCandidates >= self.Socialization:GetReportConfigValue("ChatEvidenceMaxCandidateCount") or self.Socialization:GetChatHistoryHasMore(self.Profile.UID) ~= true then
    self:_StopChatHistoryPull()
    return
  end
  local MessageList = self.Socialization:GetChatMessageList(self.Profile.UID)
  local OldestMessage = MessageList[1]
  if nil == OldestMessage then
    self:_StopChatHistoryPull()
    return
  end
  if PullState.FromSeq > 0 and OldestMessage.Seq >= PullState.FromSeq then
    _SP.Logger.LogWarn("c_UMG_Friend_ReportChat_Popup:OnChatHistoryResult: history cursor did not advance, from_seq=%s oldest_seq=%s", tostring(PullState.FromSeq), tostring(OldestMessage.Seq))
    self:_StopChatHistoryPull()
    return
  end
  local Clock = _SP.GameTimeClockSystem
  local CurrentTime = math.floor(Clock:IsServerTimeValid() and Clock:GetGameServerTimeInSeconds() or Clock:GetCurrentTimeInSeconds())
  if OldestMessage.SendTime < CurrentTime - self.Socialization:GetReportConfigValue("ChatEvidenceHistoryDays") * 86400 then
    self:_StopChatHistoryPull()
    return
  end
  PullState.FromSeq = OldestMessage.Seq
  if PreviousCandidateCount >= #self.ChatEvidenceCandidates or not self.WidgetBP.UniFallView_List:IsScrollable() then
    self:_QueueChatHistoryPull()
  end
end

function c_UMG_Friend_ReportChat_Popup:_OnChatListScrolled()
  self:_QueueChatHistoryPull()
end

function c_UMG_Friend_ReportChat_Popup:_OnChatListMouseWheel(DelegateID, WheelDelta)
  if WheelDelta < 0 then
    self:_QueueChatHistoryPull()
  end
end

function c_UMG_Friend_ReportChat_Popup:_QueueChatHistoryPull()
  if self._ChatHistoryPullState ~= nil and not self._ChatHistoryPullState.bWaitingForResponse and nil == self._ChatHistoryPullTickHandle then
    self._ChatHistoryPullTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self._TryPullChatHistory)
  end
end

function c_UMG_Friend_ReportChat_Popup:_TryPullChatHistory()
  local PullState = self._ChatHistoryPullState
  if nil == PullState or PullState.bWaitingForResponse then
    return
  end
  if PullState.FromSeq > 0 then
    local List = self.WidgetBP.UniFallView_List
    if List:IsRefreshPending() then
      return
    end
    if List:IsScrollable() and not List:BP_IsItemVisible(#self.ChatEvidenceCandidates - 1) then
      self:_StopChatHistoryPullTick()
      return
    end
  end
  if self.Socialization:GetPullMessageCooldownRemaining(self.Profile.UID) > 0 then
    return
  end
  PullState.bWaitingForResponse = true
  self:_StopChatHistoryPullTick()
  local bAccepted
  if 0 == PullState.FromSeq then
    bAccepted = self.Socialization:Request_ChatEvidenceCandidates(self.Profile.UID)
  else
    local MessageList = self.Socialization:GetChatMessageList(self.Profile.UID)
    if nil == MessageList[1] then
      self:_StopChatHistoryPull()
      return
    end
    PullState.FromSeq = MessageList[1].Seq
    bAccepted = self.Socialization:Request_OlderChatMessageList(self.Profile.UID)
  end
  if not bAccepted then
    PullState.bWaitingForResponse = false
  end
end

function c_UMG_Friend_ReportChat_Popup:_StopChatHistoryPull()
  self._ChatHistoryPullState = nil
  self:_StopChatHistoryPullTick()
end

function c_UMG_Friend_ReportChat_Popup:_StopChatHistoryPullTick()
  if self._ChatHistoryPullTickHandle ~= nil then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self._ChatHistoryPullTickHandle)
    self._ChatHistoryPullTickHandle = nil
  end
end

function c_UMG_Friend_ReportChat_Popup:RefreshUniFallView(bResetList)
  if self.Socialization == nil or nil == self.Profile or nil == self.Profile.UID then
    return
  end
  local ChatEvidenceCandidates = self.Socialization:GetChatEvidenceCandidates(self.Profile.UID)
  local PreviousCandidates = self.ChatEvidenceCandidates
  local bAppend = not bResetList and #PreviousCandidates <= #ChatEvidenceCandidates
  if bAppend then
    for Index, ChatInfo in ipairs(PreviousCandidates) do
      if ChatInfo.Seq ~= ChatEvidenceCandidates[Index].Seq then
        bAppend = false
        break
      end
    end
  end
  self.ChatEvidenceCandidates = ChatEvidenceCandidates
  if not bAppend then
    self.WidgetBP.UniFallView_List:ClearItems()
  end
  if 0 == #ChatEvidenceCandidates then
    self.WidgetBP.UMG_Popup_Bottom_Button:SetVisibility(UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("WidgetSwitcher_State_ActiveWidgetIndex", 1)
    return
  else
    self.WidgetBP.UMG_Popup_Bottom_Button:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("WidgetSwitcher_State_ActiveWidgetIndex", 0)
  end
  if bAppend then
    if #ChatEvidenceCandidates > #PreviousCandidates then
      self.WidgetBP.UniFallView_List:AddItems(#ChatEvidenceCandidates - #PreviousCandidates)
    end
  else
    self.WidgetBP.UniFallView_List:BP_SetListItems(#ChatEvidenceCandidates)
  end
end

function c_UMG_Friend_ReportChat_Popup:BindEvent_UniFallView_List_BP_OnEntryInitialized(Index, Widget)
  Index = Index + 1
  local ChatInfo = self.ChatEvidenceCandidates[Index]
  Widget.Text_Content:SetText(ChatInfo.Content)
  local Name = self.Profile and self.Profile.GetNameWithCode and self.Profile:GetNameWithCode() or ""
  Widget.Text_Name:SetText(Name)
  if self.UniFallViewBindEvents[Index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.UniFallViewBindEvents[Index])
    self.UniFallViewBindEvents[Index] = nil
  end
  self.UniFallViewBindEvents[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnChatBtnClicked, Index, Widget)
  local State = self.ChatSelect[Index] or false
  Widget.UMG_Common_CheckBox:WBPSetActive(State)
  Widget.UMG_Common_CheckBox.Btn_ClickArea:SetIsEnabled(false)
end

function c_UMG_Friend_ReportChat_Popup:BindEvent_UniFallView_List_BP_OnEntryReleased(EntryIndex, EntryWidget, EntryControllerID)
  if self.UniFallViewBindEvents[EntryIndex + 1] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.UniFallViewBindEvents[EntryIndex + 1])
    self.UniFallViewBindEvents[EntryIndex + 1] = nil
  end
end

function c_UMG_Friend_ReportChat_Popup:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_Friend_ReportChat_Popup:BindEvent_UMG_Popup_Bottom_Button_Btn_2_ButtonClickedEvent()
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_Friend_ReportChat_Popup:BindEvent_UMG_Popup_Bottom_Button_Btn_1_ButtonClickedEvent()
  if self.ReportMain and self.ReportMain.SetSelectList then
    self.ReportMain:SetSelectList(self.ChatSelect)
  end
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_Friend_ReportChat_Popup:GetSelectChatNum()
  local SelectNum = 0
  for _, state in pairs(self.ChatSelect) do
    if state then
      SelectNum = SelectNum + 1
    end
  end
  return SelectNum
end

function c_UMG_Friend_ReportChat_Popup:RefreshTextNumber()
  local ChatEvidenceLimit = self.Socialization:GetReportConfigValue("ChatEvidenceMaxSelectCount")
  ChatEvidenceLimit = tostring(ChatEvidenceLimit)
  local SelectNum = self:GetSelectChatNum()
  local Text = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1011230016), SelectNum)
  self:SetWidgetLuaBindingValue("Text_Number_Text", Text)
end

function c_UMG_Friend_ReportChat_Popup:OnChatBtnClicked(DelegateID, Index, Widget)
  local ChatEvidenceLimit = tonumber(self.Socialization:GetReportConfigValue("ChatEvidenceMaxSelectCount")) or 10
  local State = self.ChatSelect[Index] or false
  if not State then
    local selectNum = self:GetSelectChatNum()
    if ChatEvidenceLimit <= selectNum then
      self:ShowToastByID(1011300027)
      return
    end
  end
  Widget.UMG_Common_CheckBox:WBPSetActive(not State)
  self.ChatSelect[Index] = not State
  self:RefreshTextNumber()
end

function c_UMG_Friend_ReportChat_Popup:ShowToastByID(ToastID, ...)
  if not ToastID or ToastID <= 0 then
    return
  end
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    return
  end
  local PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  if PopupSystem then
    PopupSystem:ShowToastWidgetByID(ToastID, nil, ...)
  end
end

return c_UMG_Friend_ReportChat_Popup
