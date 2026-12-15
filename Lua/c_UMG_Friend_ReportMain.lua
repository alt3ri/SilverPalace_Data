local c_UMG_Friend_ReportMain = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Friend_ReportMain:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Description_Text_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Description_Text_Number_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Confirm_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Confirm_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Confirm_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.ReportType = 0
  self.PlayerID = 0
  self.Profile = {}
  self.ReportReason = {}
  self.Description = ""
  self.ChatSelect = {}
  self.SelectList = {}
  local titleController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Common_Top.WBP_Common_Title)
  if titleController then
    titleController:SetCommonTitle(nil, nil, 1011200044)
  end
  local FilterCommon = self:GetOtherSubModule("FilterCommon")
  self.CommonListSystem = FilterCommon and FilterCommon.GetSubModuleSystem and FilterCommon:GetSubModuleSystem("CommonList")
  self.FriendUI = self.ParentSubModule:GetSubModuleSystem("FriendUI")
  self.Socialization = self:GetOtherSubModule("Socialization")
  self.TabList = self.WidgetBP.Tab_LeftText_List.UniFallView_Tab
  self.PlayerInfoList = self.WidgetBP.UniFallView_PlayerInfo
  self.BindTab_ReportTabListChild = {}
  self.GridPanelBindEvents = {}
  self.RecordBindEvents = nil
  self.GridPanel_ReasonList = {
    [1] = self.WidgetBP.Reason01,
    [2] = self.WidgetBP.Reason02,
    [3] = self.WidgetBP.Reason03,
    [4] = self.WidgetBP.Reason04,
    [5] = self.WidgetBP.Reason05
  }
  self.SelectTableIndex = 0
  self:SetWidgetLuaBindingLocalizedText("Btn_Confirm_Text_Info_Text", 1951000030)
end

function c_UMG_Friend_ReportMain:OnUnInitialize()
end

function c_UMG_Friend_ReportMain:OnShow()
  self:SetWidgetLuaBindingValue("Description_Text_Content_Text", "")
  self:RefreshReportTab()
  self.ReportType = 1
  self:RefreshLayout(1)
  self.SelectTableIndex = 0
  self:UpdateInputNum()
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
end

function c_UMG_Friend_ReportMain:OnHidden()
  for _, v in pairs(self.BindTab_ReportTabListChild) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.BindTab_ReportTabListChild = {}
  if self.TabList ~= nil then
    self.TabList:ClearItems()
  end
  for _, v in pairs(self.GridPanelBindEvents) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.GridPanelBindEvents = {}
  if nil ~= self.RecordBindEvents then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.RecordBindEvents)
  end
  self.RecordBindEvents = nil
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
  end
  self.InputDeviceChangedHandle = nil
end

function c_UMG_Friend_ReportMain:SetFriendData(Friend)
  self.PlayerID = Friend and Friend.Profile and Friend.Profile.UID or nil
  self.Profile = Friend.Profile
end

function c_UMG_Friend_ReportMain:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_Friend_ReportMain:RefreshReportTab()
  local ReportTab = self.Socialization:GetReportTypeList()
  local ReportTabLen = #ReportTab
  self.TabList:ClearItems()
  self.TabList:BP_SetListItems(ReportTabLen)
end

function c_UMG_Friend_ReportMain:BindEvent_Tab_LeftText_List_UniFallView_Tab_BP_OnEntryInitialized(Index, Widget)
  local IndexNum = Index + 1
  local ReportTab = self.Socialization:GetReportTypeList()
  local ReportConfig = ReportTab[IndexNum]
  local groupTitle = _SP.MultiLanguageManager:GetLanguageTransData(ReportConfig.NameTextID)
  Widget.Text_Tab:SetText(groupTitle)
  self.BindTab_ReportTabListChild[IndexNum] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Click.OnClicked, self, self.OnClicked_ReportTabListChild, Index)
  Widget:WBPSetSelect(0 == Index)
end

function c_UMG_Friend_ReportMain:BindEvent_Tab_LeftText_List_UniFallView_Tab_BP_OnEntryReleased(Index, Widget)
  local IndexNum = Index + 1
  if self.BindTab_ReportTabListChild[IndexNum] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindTab_ReportTabListChild[IndexNum])
    self.BindTab_ReportTabListChild[IndexNum] = nil
  end
end

function c_UMG_Friend_ReportMain:OnClicked_ReportTabListChild(delegateID, itemIndex)
  local IndexNum = itemIndex + 1
  if self.SelectTableIndex == itemIndex then
    return
  end
  local ReportTab = self.Socialization:GetReportTypeList()
  local ReportConfig = ReportTab[IndexNum]
  self.ReportType = ReportConfig.ID
  self:RefreshLayout(ReportConfig.ID)
  self:UpdateBtnConfirm()
  local CurWidget = self.TabList:GetEntryWidgetFromItem(itemIndex)
  CurWidget:WBPSetSelect(true)
  self.WidgetBP:StopAnimation(self.WidgetBP.Switch_In)
  self.WidgetBP:PlayAnimation(self.WidgetBP.Switch_In)
  if self.SelectTableIndex then
    local PrevWidget = self.TabList:GetEntryWidgetFromItem(self.SelectTableIndex)
    PrevWidget:WBPSetSelect(false)
  end
  self.SelectTableIndex = itemIndex
end

function c_UMG_Friend_ReportMain:RefreshLayout(ReportID)
  if self.PlayerInfoList ~= nil then
    self.PlayerInfoList:ClearItems()
  end
  if 2 == ReportID or 3 == ReportID then
    self.PlayerInfoList:BP_SetListItems(2)
  else
    self.PlayerInfoList:BP_SetListItems(1)
  end
  self.WidgetBP.ReportTitle_PlayerInfo.Txt_Title:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1011230008))
  self:RefreshGridPanel(ReportID)
end

function c_UMG_Friend_ReportMain:RefreshGridPanel(ReportID)
  local ReportTab = self.Socialization:GetReportReasonList(ReportID)
  for index, Widget in pairs(self.GridPanel_ReasonList) do
    Widget:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.CheckBox_Single:WBPSetActive(false)
    Widget.Btn_ClickArea:SetIsEnabled(true)
    self.ReportReason = {}
  end
  self.WidgetBP.ReportTitle_Reason.Txt_Title:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1011230011))
  for index, ReporInfo in pairs(ReportTab) do
    local ID = ReporInfo.ID
    if ID > 5 then
      ID = ID - 5
    end
    local Widget = self.GridPanel_ReasonList[ID]
    if Widget then
      Widget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      Widget.Text_Content:SetText(_SP.MultiLanguageManager:GetLanguageTransData(ReporInfo.NameTextID))
      self.GridPanelBindEvents[index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnReasonBtnClicked, index)
    end
  end
end

function c_UMG_Friend_ReportMain:BindEvent_UniFallView_PlayerInfo_BP_OnEntryInitialized(Index, Widget)
  Widget.Btn_Record:SetVisibility(UE.ESlateVisibility.Collapsed)
  if 0 == Index then
    local PlayerName = tostring(self.Profile.Name or "")
    PlayerName = "<Title>" .. PlayerName .. "</>"
    local Text = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1011230009), PlayerName)
    Widget.Text_Content:SetText(Text .. PlayerName)
  elseif 2 == self.ReportType then
    local Introduction = tostring(self.Profile.Introduction)
    if nil == Introduction or "" == Introduction then
      Introduction = _SP.MultiLanguageManager:GetLanguageTransData(1011200057)
    end
    Introduction = "<Title>" .. Introduction .. "</>"
    local Text = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1011230010), Introduction)
    Widget.Text_Content:SetText(Text .. Introduction)
  else
    self.RecordBindEvents = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Record.Btn_ClickArea.OnClicked, self, self.OnRecordBtnClicked)
    Widget.Btn_Record:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Btn_Record.Text_Info:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1011230013))
    Widget.Btn_Record.Key_Console:WBPSetText("<img id=\"Gamepad_Special_Right\"/>")
    self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
    self:UpdateChatSelect()
  end
end

function c_UMG_Friend_ReportMain:BindEvent_Btn_Confirm_ButtonClickedEvent()
  local ReportType = self.ReportType
  local ReportReason = self.ReportReason
  local Request = {
    TargetUID = self.PlayerID,
    ReportType = ReportType,
    ReasonIDs = {
      ReportReason.ID
    },
    Description = self.Description
  }
  if 3 == ReportType then
    if not self.ChatSelect or 0 == #self.ChatSelect then
      return
    end
    Request.ChatEvidence = self.ChatSelect
  end
  local bAccepted = self.Socialization:Request_Report(Request)
  if bAccepted then
    self.ViewModel:CloseWidget(self.WidgetName)
  end
end

function c_UMG_Friend_ReportMain:BindEvent_Description_Text_Content_OnTextChanged()
  self:UpdateInputNum()
end

function c_UMG_Friend_ReportMain:UpdateInputNum()
  self.WidgetBP.Description.Text_Content:SetHintText(_SP.MultiLanguageManager:GetLanguageTransData(1011200052))
  local DescriptionStr = self.WidgetBP.Description.Text_Content:GetText() or ""
  self.Description = DescriptionStr
  local TextNum = self.Socialization:GetStringLength(DescriptionStr)
  local DescriptionLengthMinLimit = self.Socialization:GetReportConfigValue("DescriptionMinLength")
  local DescriptionLengthLimit = self.Socialization:GetReportConfigValue("DescriptionMaxLength")
  local NumStr = tostring(TextNum)
  if TextNum > DescriptionLengthLimit or TextNum < DescriptionLengthMinLimit then
    NumStr = "<H_Red36_B>" .. NumStr .. "</>"
  end
  self:SetWidgetLuaBindingValue("Description_Text_Content_Text", DescriptionStr)
  self:SetWidgetLuaBindingValue("Description_Text_Number_Text", NumStr .. "/" .. DescriptionLengthLimit)
  self:UpdateBtnConfirm()
end

function c_UMG_Friend_ReportMain:OnReasonBtnClicked(DelegateID, ItemIndex)
  for index, Widget in pairs(self.GridPanel_ReasonList) do
    local IsSelected = ItemIndex == index
    Widget.CheckBox_Single:WBPSetActive(IsSelected)
    Widget.Btn_ClickArea:SetIsEnabled(not IsSelected)
  end
  self.ReportReason = {}
  local ReportTab = self.Socialization:GetReportReasonList(self.ReportType)
  for index, ReporInfo in pairs(ReportTab) do
    local ID = ReporInfo.ID
    if ID > 5 then
      ID = ID - 5
    end
    if ItemIndex == index then
      self.ReportReason = ReporInfo
    end
  end
  self:UpdateBtnConfirm()
end

function c_UMG_Friend_ReportMain:OnRecordBtnClicked(DelegateID)
  local CommonListSystem = self.CommonListSystem
  if CommonListSystem and CommonListSystem.OnReportChatPopup then
    local ViewModel = self.ViewModel
    local ViewModelID = ViewModel and ViewModel.ViewModelID
    CommonListSystem:OnReportChatPopup(ViewModelID)
  end
end

function c_UMG_Friend_ReportMain:SetSelectList(SelectList)
  self.SelectList = SelectList
  self.ChatSelect = {}
  local ChatEvidenceCandidates = self.Socialization:GetChatEvidenceCandidates(self.PlayerID)
  for index, state in pairs(SelectList) do
    if state then
      self.ChatSelect[#self.ChatSelect + 1] = ChatEvidenceCandidates[index]
    end
  end
  self:UpdateChatSelect()
  self:UpdateBtnConfirm()
end

function c_UMG_Friend_ReportMain:GetProfile()
  return self.Profile
end

function c_UMG_Friend_ReportMain:GetSelectList()
  return self.SelectList
end

function c_UMG_Friend_ReportMain:UpdateBtnConfirm()
  self.WidgetBinding.Btn_Confirm_bDisable = true
  self.WidgetBinding.Btn_Confirm_Btn_ClickArea_bIsEnabled = false
  local DescriptionStr = self.WidgetBP.Description.Text_Content:GetText() or ""
  self.Description = DescriptionStr
  local TextNum = self.Socialization:GetStringLength(DescriptionStr)
  local DescriptionLengthMinLimit = self.Socialization:GetReportConfigValue("DescriptionMinLength")
  local DescriptionLengthLimit = self.Socialization:GetReportConfigValue("DescriptionMaxLength")
  if TextNum > DescriptionLengthLimit or TextNum < DescriptionLengthMinLimit then
    return
  end
  if not self.ReportReason or not self.ReportReason.ID then
    return
  end
  if 3 == self.ReportType and (not self.ChatSelect or 0 == #self.ChatSelect) then
    return
  end
  self.WidgetBinding.Btn_Confirm_bDisable = false
  self.WidgetBinding.Btn_Confirm_Btn_ClickArea_bIsEnabled = true
end

function c_UMG_Friend_ReportMain:UpdateChatSelect()
  local Widget = self.PlayerInfoList:GetEntryWidgetFromItem(1)
  local ChatEvidenceLimit = self.Socialization:GetReportConfigValue("ChatEvidenceMaxSelectCount")
  ChatEvidenceLimit = tostring(ChatEvidenceLimit)
  local SelectNum = #self.ChatSelect
  local Text = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1011230012), SelectNum)
  Widget.Text_Content:SetText(Text)
end

function c_UMG_Friend_ReportMain:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if bIsTrigger and UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_Menu and 3 == self.ReportType then
    _SP.AudioUtil.PlayAudioAt2DSync(14007)
    self:OnRecordBtnClicked()
    return true
  end
  return false
end

function c_UMG_Friend_ReportMain:OnInputDeviceChanged(InputDeviceType)
  local Widget = self.PlayerInfoList:GetEntryWidgetFromItem(1)
  if not Widget then
    return
  end
  if 2 == InputDeviceType then
    Widget.Btn_Record.Key_Console:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    Widget.Btn_Record.Key_Console:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

return c_UMG_Friend_ReportMain
