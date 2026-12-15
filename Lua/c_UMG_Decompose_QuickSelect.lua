local c_UMG_Decompose_QuickSelect = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Decompose_QuickSelect:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    ClearAll = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ButtonConfirm = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SeleText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SPTextBlock_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SPTextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CommonPopup_Button_Confirm_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CommonPopup_Button_Confirm_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CommonPopup_Button_Cancel_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CommonPopup_Button_Cancel_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.DecomposeModule = self:GetOtherSubModule("DecomposeUI")
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.CommonPopup.Button_Cancel, 2)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.CommonPopup.Button_Confirm, 1)
end

function c_UMG_Decompose_QuickSelect:OnUnInitialize()
end

function c_UMG_Decompose_QuickSelect:OnShow()
  self:SetWidgetLuaBindingLocalizedText("ClearAll", 1010700068)
  self:SetWidgetLuaBindingLocalizedText("ButtonConfirm", 1010700087)
  self:SetWidgetLuaBindingLocalizedText("SeleText", 1010700064)
  self:SetWidgetLuaBindingLocalizedText("SPTextBlock_Title_Text", 1010700060)
  self:SetWidgetLuaBindingLocalizedText("CommonPopup_Button_Confirm_UMG_InputPrompt_WBPText", 1000001004)
  self:SetWidgetLuaBindingLocalizedText("CommonPopup_Button_Cancel_UMG_InputPrompt_WBPText", 1000001003)
  self.WidgetBinding.SPTextBlock_Title_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  local FilterState = self.DecomposeModule:GetFilterState()
  self.isChangeFilter = {}
  self.btnBinds = {}
  self.checkBoxBinds = {}
  if next(FilterState) ~= nil then
    _SP.CopyTable(FilterState, self.isChangeFilter)
  else
    self.isChangeFilter = {false, false}
    self.DecomposeModule:UpdateFilterState(self.isChangeFilter)
  end
  self.filterText = {
    [1] = 1010900054,
    [2] = 1010900055
  }
  self.bind = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_Type.BP_OnEntryInitialized, self, self.OnEntryInitialized)
  self.WidgetBP.UniFallView_Type:BP_SetListItems(2)
end

function c_UMG_Decompose_QuickSelect:OnEntryInitialized(DeleID, Index, Widget)
  Index = Index + 1
  if self.btnBinds[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.btnBinds[Index].OnClicked)
    _SP.DelegateEntry:UnRegisterCppDelegate(self.btnBinds[Index].OnHovered)
    _SP.DelegateEntry:UnRegisterCppDelegate(self.btnBinds[Index].OnUnhovered)
  end
  self.btnBinds[Index] = {}
  self.btnBinds[Index].OnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Select.OnClicked, self, function()
    self:OnClickedButtonOption(Index, Widget)
  end)
  self.btnBinds[Index].OnHovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Select.OnHovered, self, function()
    self:OnHoveredSelectButton(Index, Widget, true)
  end)
  self.btnBinds[Index].OnUnhovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Select.OnUnhovered, self, function()
    self:OnHoveredSelectButton(Index, Widget, false)
  end)
  if self.checkBoxBinds[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.checkBoxBinds[Index])
    self.checkBoxBinds[Index] = nil
  end
  self.checkBoxBinds[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.CheckBox_State.OnCheckStateChanged, self, function()
    self:OnClickedCheckBoxOption(Index, Widget)
  end)
  Widget.SPRichTextBlock_Option:SetText(_SP.MultiLanguageManager:GetLanguageTransData(self.filterText[Index]))
  Widget.SPRichTextBlock_Count:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget.CheckBox_State:SetIsChecked(self.isChangeFilter[Index])
  Widget.Overlay_Focus:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget.Image_Hover:SetVisibility(UE.ESlateVisibility.Collapsed)
end

function c_UMG_Decompose_QuickSelect:OnClickedCheckBoxOption(Index, Widget)
  self.isChangeFilter[Index] = Widget.CheckBox_State:IsChecked()
end

function c_UMG_Decompose_QuickSelect:OnClickedButtonOption(Index, Widget)
  self.isChangeFilter[Index] = not self.isChangeFilter[Index]
  Widget.CheckBox_State:SetIsChecked(self.isChangeFilter[Index])
end

function c_UMG_Decompose_QuickSelect:OnHoveredSelectButton(Index, Widget, bHovered)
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
    if bHovered then
      Widget.Image_Hover:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    else
      Widget.Image_Hover:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
  self.FocusIndex = Index
end

function c_UMG_Decompose_QuickSelect:OnHidden()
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
end

function c_UMG_Decompose_QuickSelect:OnButtonCancelOnClicked()
  for i = 1, #self.isChangeFilter do
    self.isChangeFilter[i] = false
    local Widget = self.WidgetBP.UniFallView_Type:GetEntryWidgetFromItem(i - 1)
    if Widget then
      Widget.CheckBox_State:SetIsChecked(false)
    end
  end
end

function c_UMG_Decompose_QuickSelect:OnButtonConfirmOnClicked()
  local UMG_Bag_DecomposeWeapon = self.ViewModel:GetWidgetLuaObject("UMG_Bag_Decompose_Main")
  if not UMG_Bag_DecomposeWeapon then
    _SP.Logger.LogError("c_UMG_Decompose_QuickSelect:OnButtonConfirmOnClicked UMG_Bag_DecomposeWeapon is nil")
    return
  end
  UMG_Bag_DecomposeWeapon:OnSetChooseMotiveList(self.isChangeFilter)
  self.DecomposeModule:UpdateFilterState(self.isChangeFilter)
  self.WidgetBP.UniFallView_Type:ClearItems()
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_Decompose_QuickSelect:Close_Btn_OnButtonClicked()
  local UMG_Bag_DecomposeWeapon = self.ViewModel:GetWidgetLuaObject("UMG_Bag_Decompose_Main")
  if not UMG_Bag_DecomposeWeapon then
    _SP.Logger.LogError("c_UMG_Decompose_QuickSelect:OnButtonConfirmOnClicked UMG_Bag_DecomposeWeapon is nil")
    return
  end
  local FilterState = self.DecomposeModule:GetFilterState()
  UMG_Bag_DecomposeWeapon:OnSetChooseMotiveList(FilterState)
  self.WidgetBP.UniFallView_Type:ClearItems()
  self.ViewModel:CloseWidget(self.WidgetName)
end

return c_UMG_Decompose_QuickSelect
