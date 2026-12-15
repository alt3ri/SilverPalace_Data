local c_UMG_CharacterEquipment_Popup_InsRules = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CharacterEquipment_Popup_InsRules:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    PopupTip_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    BtnCancel_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    BtnConfirm_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    PropRarity_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UpperLimit_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Filter_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Description_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    BtnSwitch_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    BtnCloseGroup_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.EquipUIDataSystem = self.ParentSubModule:GetSubModuleSystem("CEData")
  if not self.EquipUIDataSystem then
    _SP.Logger.LogWarn("c_UMG_CharacterEquipment_Popup_InsRules:OnInitialize() EquipUIDataSystem is nil")
    return
  end
  self.MatFilterInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView.BP_OnEntryInitialized, self, self.MatFilterEntryInitialized)
  self.MatFilterReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView.BP_OnEntryReleased, self, self.OnMatFilterEntryReleased)
  self.MatFilterInitFinishHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UniFallView.BP_OnListInitFinished, self, self.OnMatFilterInitFinished)
  self.MatRareFilter = self.ParentSubModule.SubModuleConfig.EquipEnhanceMatRareFilter
  self.MatFilterButtonBinds = {}
end

function c_UMG_CharacterEquipment_Popup_InsRules:OnUnInitialize()
  if self.MatFilterInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.MatFilterInitHandle)
    self.MatFilterInitHandle = nil
  end
  if self.MatFilterReleaseHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.MatFilterReleaseHandle)
    self.MatFilterReleaseHandle = nil
  end
  if self.MatFilterInitFinishHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.MatFilterInitFinishHandle)
    self.MatFilterInitFinishHandle = nil
  end
  for Index, v in pairs(self.MatFilterButtonBinds) do
    self:ClearButtonEvent(Index)
  end
  self.MatFilterButtonBinds = {}
end

function c_UMG_CharacterEquipment_Popup_InsRules:OnShow()
  self:SetWidgetLuaBindingLocalizedText("Title_Text", 1011900039)
  self:SetWidgetLuaBindingLocalizedText("PropRarity_Text", 1011900032)
  self:SetWidgetLuaBindingLocalizedText("UpperLimit_Text", 1011900036)
  self:SetWidgetLuaBindingLocalizedText("Filter_Text", 1011900037)
  self:SetWidgetLuaBindingLocalizedText("Description_Text", 1011900038)
  self:SetWidgetLuaBindingLocalizedText("BtnCancel_Text", 1700000030)
  self:SetWidgetLuaBindingLocalizedText("BtnConfirm_Text", 1700000029)
  self.WidgetBinding.PopupTip_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.BtnCloseGroup_Visibility = UE.ESlateVisibility.Collapsed
  self.FilterRareIndex = self.EquipUIDataSystem:GetFilterRareIndex()
  self.NextGrowthState = self.EquipUIDataSystem:GetNextGrowthState()
  self.WidgetBP.UniFallView:BP_SetListItems(#self.MatRareFilter)
end

function c_UMG_CharacterEquipment_Popup_InsRules:OnHidden()
end

function c_UMG_CharacterEquipment_Popup_InsRules:MatFilterEntryInitialized(DelegateID, Index, Widget)
  local TableIndex = Index + 1
  local MatFilterInfo = self.MatRareFilter[TableIndex]
  if MatFilterInfo then
    Widget.Text_Filter:SetText(_SP.MultiLanguageManager:GetLanguageTransData(MatFilterInfo.KeyTran))
    Widget:NativeSetState(1)
    Widget.UMG_Common_CheckBox_Single:NativeSetActive(false)
    if self.MatFilterButtonBinds[TableIndex] == nil then
      self.MatFilterButtonBinds[TableIndex] = {}
      self.MatFilterButtonBinds[TableIndex].OnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.UMG_Common_CheckBox_Single.Btn_ClickArea.OnClicked, self, function()
        self:OnClickedMatFilter(TableIndex)
      end)
    end
  end
end

function c_UMG_CharacterEquipment_Popup_InsRules:OnMatFilterEntryReleased(DelegateID, Index, Widget)
  self:ClearButtonEvent(Index + 1)
end

function c_UMG_CharacterEquipment_Popup_InsRules:OnMatFilterInitFinished()
  self:OnShowMatFilter(self.FilterRareIndex)
end

function c_UMG_CharacterEquipment_Popup_InsRules:ClearButtonEvent(Index)
  local BindInfo = self.MatFilterButtonBinds[Index]
  if not BindInfo then
    return
  end
  if BindInfo.OnClicked then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BindInfo.OnClicked)
  end
  self.MatFilterButtonBinds[Index] = nil
end

function c_UMG_CharacterEquipment_Popup_InsRules:OnShowMatFilter(TableIndex)
  local LastWidget = self.WidgetBP.UniFallView:GetEntryWidgetFromItem(self.FilterRareIndex - 1)
  local CurrentWidget = self.WidgetBP.UniFallView:GetEntryWidgetFromItem(TableIndex - 1)
  if LastWidget then
    LastWidget.UMG_Common_CheckBox_Single:NativeSetActive(false)
  end
  if CurrentWidget then
    CurrentWidget.UMG_Common_CheckBox_Single:NativeSetActive(true)
  end
  self.FilterRareIndex = TableIndex
end

function c_UMG_CharacterEquipment_Popup_InsRules:OnClickedMatFilter(TableIndex)
  if TableIndex == self.FilterRareIndex then
    return
  end
  self:OnShowMatFilter(TableIndex)
end

function c_UMG_CharacterEquipment_Popup_InsRules:OnClickedNextGrowth()
  self.WidgetBinding.BtnSwitch_bActive = not self.NextGrowthState
  self.NextGrowthState = not self.NextGrowthState
end

function c_UMG_CharacterEquipment_Popup_InsRules:OnClickedConfirm()
  self.FilterRareIndex = self.EquipUIDataSystem:SetFilterRareIndex(self.FilterRareIndex)
  self.NextGrowthState = self.EquipUIDataSystem:SetNextGrowthState(self.NextGrowthState)
  local WidgetLuaObject = self.ViewModel:GetWidgetLuaObject("UMG_CharacterEquipment_Enhance")
  WidgetLuaObject:UpdateMatFilterInfo()
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_CharacterEquipment_Popup_InsRules:OnClickedClose()
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_CharacterEquipment_Popup_InsRules:OnClickedBlankClose()
  self.ViewModel:CloseWidget(self.WidgetName)
end

return c_UMG_CharacterEquipment_Popup_InsRules
