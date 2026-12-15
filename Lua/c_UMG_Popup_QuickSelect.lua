local c_UMG_Popup_QuickSelect = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Popup_QuickSelect:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    ClearAll = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ButtonConfirm = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SeleText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CommonPopup_Button_Cancel_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CommonPopup_Button_Confirm_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CommonPopup_Button_Confirm_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CommonPopup_Button_Cancel_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.BagShowSystem = self.ParentSubModule:GetSubModuleSystem("BagShow")
  self.btnBinds = {}
  self.checkBoxBinds = {}
  self.filterRuler = {}
  self.isChangeFilter = {}
  self.isShowNum = false
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
end

function c_UMG_Popup_QuickSelect:OnUnInitialize()
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
  end
end

function c_UMG_Popup_QuickSelect:OnShow()
  local prefixClear = "<RickTextImage_Input Key=\"Gamepad_X\">"
  local ClearText = prefixClear .. _SP.MultiLanguageManager:GetLanguageTransData(1010700068)
  self:SetWidgetLuaBindingValue("ClearAll", ClearText)
  self:SetWidgetLuaBindingLocalizedText("ButtonConfirm", 1010700087)
  self:SetWidgetLuaBindingLocalizedText("SeleText", 1010700064)
  local curFilter = self.BagShowSystem:OnGetMainFilterType()
  local filterData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ItemFilterTable, curFilter)
  if filterData.FilterType == _SP.DataManager.DataEnumTypeConfig.FilterType.ConsumMaterial then
    self.isShowNum = true
  else
    self.isShowNum = false
  end
  local filterTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ItemFilterRuleTable)
  for _, v in pairs(filterTable) do
    if v.FilterID == curFilter then
      self.filterRuler[#self.filterRuler + 1] = v
    end
  end
  local len = #self.filterRuler
  if len <= 0 then
    return
  end
  local curFilterRule = self.BagShowSystem:GetFilterByFilterType(self.BagShowSystem:OnGetMainFilterType())
  local curFilterRuleData = self.BagShowSystem:GetFilterRule(self.BagShowSystem:OnGetMainFilterType())
  for i = 1, len do
    self.isChangeFilter[i] = false
    for index, value in ipairs(curFilterRuleData) do
      if self.filterRuler[i].ID == value then
        self.isChangeFilter[i] = true
      end
    end
  end
  self.bind = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_Type.BP_OnEntryInitialized, self, self.OnEntryInitialized)
  self.WidgetBP.UniFallView_Type:BP_SetListItems(len)
end

function c_UMG_Popup_QuickSelect:OnEntryInitialized(DeleID, Index, Widget)
  Index = Index + 1
  if self.btnBinds[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.btnBinds[Index].OnClicked)
    _SP.DelegateEntry:UnRegisterCppDelegate(self.btnBinds[Index].OnHovered)
    _SP.DelegateEntry:UnRegisterCppDelegate(self.btnBinds[Index].OnUnhovered)
  end
  self.btnBinds[Index] = {}
  local filterData = self.filterRuler[Index]
  self.btnBinds[Index].OnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Select.OnClicked, self, function()
    self:OnClickedButtonOption(Index, filterData.ID, Widget)
  end)
  self.btnBinds[Index].OnHovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Select.OnHovered, self, function()
    self:OnHoveredSelectButton(Index, Widget, true)
  end)
  self.btnBinds[Index].OnUnhovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Select.OnUnhovered, self, function()
    self:OnHoveredSelectButton(Index, Widget, false)
  end)
  if self.checkBoxBinds[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.checkBoxBinds[Index])
  end
  self.checkBoxBinds[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.CheckBox_State.OnCheckStateChanged, self, function()
    self:OnClickedCheckBoxOption(Index, filterData.ID, Widget)
  end)
  Widget.SPRichTextBlock_Option:SetText(_SP.MultiLanguageManager:GetLanguageTransData(filterData.FilterName))
  if self.isShowNum then
    Widget.SPRichTextBlock_Count:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    local itemNum = self.BagShowSystem:GetRecoverItemNum(filterData.FilterTypeValue)
    Widget.SPRichTextBlock_Count:SetText(itemNum)
  else
    Widget.SPRichTextBlock_Count:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  Widget.CheckBox_State:SetIsChecked(self.isChangeFilter[Index])
  Widget.Overlay_Focus:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget.Image_Hover:SetVisibility(UE.ESlateVisibility.Collapsed)
end

function c_UMG_Popup_QuickSelect:OnClickedButtonOption(Index, ID, Widget)
  self.isChangeFilter[Index] = not self.isChangeFilter[Index]
  Widget.CheckBox_State:SetIsChecked(self.isChangeFilter[Index])
  Widget:ForceLayoutPrepass()
end

function c_UMG_Popup_QuickSelect:OnHoveredSelectButton(Index, Widget, bHovered)
  if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    if not bHovered then
      return
    end
    if self.FocusIndex then
      local LastFocusWidget = self.WidgetBP.UniFallView_Type:GetEntryWidgetFromItem(self.FocusIndex - 1)
      if LastFocusWidget then
        LastFocusWidget.Overlay_Focus:SetVisibility(UE.ESlateVisibility.Collapsed)
        LastFocusWidget.Image_Hover:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
    end
    Widget.Overlay_Focus:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  elseif 1 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    Widget.Overlay_Focus:SetVisibility(UE.ESlateVisibility.Collapsed)
    if self.FocusIndex then
      if bHovered then
        Widget.Image_Hover:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      else
        Widget.Image_Hover:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
    end
  end
  self.FocusIndex = Index
end

function c_UMG_Popup_QuickSelect:OnClickedCheckBoxOption(Index, ID, Widget)
  self.isChangeFilter[Index] = Widget.CheckBox_State:IsChecked()
end

function c_UMG_Popup_QuickSelect:Close_Btn_OnButtonClicked()
  self.WidgetBP.UniFallView_Type:ClearItems()
  self.ViewModel:CloseWidget(self.WidgetName)
  if self.BagShowSystem then
    self.BagShowSystem:TrackDataReport_Bag_BagFilter({
      button_name = "2",
      filter_content = "",
      filter_count = 0
    })
  end
end

function c_UMG_Popup_QuickSelect:OnButtonCancelOnClicked()
  for i = 1, #self.isChangeFilter do
    self.isChangeFilter[i] = false
    local Widget = self.WidgetBP.UniFallView_Type:GetEntryWidgetFromItem(i - 1)
    if Widget then
      Widget.CheckBox_State:SetIsChecked(false)
    end
  end
  if self.BagShowSystem then
    self.BagShowSystem:TrackDataReport_Bag_BagFilter({
      button_name = "1",
      filter_content = "",
      filter_count = 0
    })
  end
end

function c_UMG_Popup_QuickSelect:OnButtonConfirmOnClicked()
  local filterIDs = {}
  for i = 1, #self.isChangeFilter do
    if self.isChangeFilter[i] and self.filterRuler[i] and self.filterRuler[i].ID then
      filterIDs[#filterIDs + 1] = self.filterRuler[i].ID
    end
  end
  self.BagShowSystem:SetFilterRule(self.BagShowSystem:OnGetMainFilterType(), filterIDs)
  self.WidgetBP.UniFallView_Type:ClearItems()
  self.ViewModel:CloseWidget(self.WidgetName)
  if self.BagShowSystem then
    self.BagShowSystem:TrackDataReport_Bag_BagFilter({
      button_name = "3",
      filter_content = table.concat(filterIDs, ","),
      filter_count = #filterIDs
    })
  end
end

function c_UMG_Popup_QuickSelect:OnHidden()
  if _SP.SPUtil.CountTableNum(self.checkBoxBinds) >= 0 then
    for _, v in pairs(self.checkBoxBinds) do
      _SP.DelegateEntry:UnRegisterCppDelegate(v)
    end
    self.checkBoxBinds = {}
  end
  if _SP.SPUtil.CountTableNum(self.btnBinds) >= 0 then
    for _, v in pairs(self.btnBinds) do
      _SP.DelegateEntry:UnRegisterCppDelegate(v.OnClicked)
      _SP.DelegateEntry:UnRegisterCppDelegate(v.OnHovered)
      _SP.DelegateEntry:UnRegisterCppDelegate(v.OnUnhovered)
    end
  end
  self.btnBinds = {}
  if self.bind then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bind)
  end
  self.filterRuler = {}
  self.FocusIndex = nil
end

function c_UMG_Popup_QuickSelect:OnUINavigationHappened(WidgetPath, bIsTrigger, DirectionFor, CurrentNavigationInfo)
  if bIsTrigger then
  end
end

function c_UMG_Popup_QuickSelect:OnInputDeviceChanged(DeviceType)
  if 2 == DeviceType then
    self.FocusIndex = self.FocusIndex or 1
    local Widget = self.WidgetBP.UniFallView_Type:GetEntryWidgetFromItem(self.FocusIndex - 1)
    if not Widget then
      return
    end
    self:OnHoveredSelectButton(self.FocusIndex, Widget, true)
  elseif self.FocusIndex then
    local LastFocusWidget = self.WidgetBP.UniFallView_Type:GetEntryWidgetFromItem(self.FocusIndex - 1)
    if LastFocusWidget then
      LastFocusWidget.Overlay_Focus:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
end

function c_UMG_Popup_QuickSelect:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if bIsTrigger then
    if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_Y then
      self:OnButtonConfirmOnClicked()
      return true
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_X then
      self:OnButtonCancelOnClicked()
      return true
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_B then
      self:Close_Btn_OnButtonClicked()
      return true
    end
  end
  return false
end

return c_UMG_Popup_QuickSelect
