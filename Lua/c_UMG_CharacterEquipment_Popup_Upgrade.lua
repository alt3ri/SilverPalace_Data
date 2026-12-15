local c_UMG_CharacterEquipment_Popup_Upgrade = _SP.MakeClass("Module/CommonSubModule/SubModule_CharacterTraining/ModuleBase/CharacterTrainingControllerBase")

function c_UMG_CharacterEquipment_Popup_Upgrade:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CanvasPanel_Reinforcement_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Reinforcement_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Reinforcement_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InputPrompt_TIps_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogWarn("c_UMG_CharacterEquipment_Popup_Upgrade:OnInitialize() PlayerDetailDataModule is nil")
    return
  end
  self.EquipCEDataSystem = self.ParentSubModule:GetSubModuleSystem("CEData")
  if not self.EquipCEDataSystem then
    _SP.Logger.LogWarn("c_UMG_CharacterEquipment_Popup_Upgrade:OnInitialize() EquipCEDataSystem is nil")
    return
  end
  self.AttrsInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView.BP_OnEntryInitialized, self, self.OnAttrsEntryInitialized)
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
end

function c_UMG_CharacterEquipment_Popup_Upgrade:OnUnInitialize()
  if self.AttrsInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.AttrsInitHandle)
    self.AttrsInitHandle = nil
  end
  if self.EquipFillAttrHandle then
    self.PlayerDetailDataModule:UnRegisterEquipmentFillAttributeDelegate(self.EquipFillAttrHandle)
    self.EquipFillAttrHandle = nil
  end
  if self.EquipLevelUpHandle then
    self.PlayerDetailDataModule:UnRegisterEquipmentLevelUpDelegate(self.EquipLevelUpHandle)
    self.EquipLevelUpHandle = nil
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_CharacterEquipment_Popup_Upgrade:OnShow()
  self:SetWidgetLuaBindingLocalizedText("Tips_Text", 1900999014)
  self:SetWidgetLuaBindingLocalizedText("InputPrompt_TIps_Text", 1900999014)
end

function c_UMG_CharacterEquipment_Popup_Upgrade:OnHidden()
end

function c_UMG_CharacterEquipment_Popup_Upgrade:UpdateEquipFillAttrUI(Index, Widget)
  Widget.UMG_RedDot_New:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget.Overlay_ReinforcemenTimes:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget.WidgetSwitcher_Text:SetActiveWidgetIndex(0)
  local LinearColorList = Widget.ImgColor:ToTable()
  if 0 == Index then
    if not self.EquipmentData then
      return
    end
    local EquipMainAttr = self.EquipmentData.MainAttribute
    local AttributeData = self.EquipCEDataSystem:OnBuildAttributeData(EquipMainAttr)
    local Icon = self.ParentSubModule.SubModuleConfig.IconPath.AttributeIconPath .. AttributeData.Icon .. "." .. AttributeData.Icon
    self.IconLoader:LoadIcon(Icon, self, self.OnLoadIcon, Widget.Icon_Attribute)
    Widget.Text_Attribute:SetText(AttributeData.ShowName)
    Widget.Text_AttributeValue:SetText(AttributeData.Value)
    local ElementColor = LinearColorList[1]
    if ElementColor then
      Widget.Img_Bg:SetColorAndOpacity(ElementColor)
    end
  else
    local EquipSubAttr = self.SubAttributes[Index]
    if EquipSubAttr then
      local AttributeData = EquipSubAttr.AttributeData
      if AttributeData then
        local SubAttributeData = self.EquipCEDataSystem:OnBuildAttributeData(AttributeData)
        local Icon = self.ParentSubModule.SubModuleConfig.IconPath.AttributeIconPath .. SubAttributeData.Icon .. "." .. SubAttributeData.Icon
        self.IconLoader:LoadIcon(Icon, self, self.OnLoadIcon, Widget.Icon_Attribute)
        Widget.Text_Attribute:SetText(SubAttributeData.ShowName)
        if #self.SubAttributes == Index then
          Widget.UMG_RedDot_New:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
          Widget.WidgetSwitcher_Text:SetActiveWidgetIndex(1)
          Widget.Text_AttributePreValue:SetText(0)
          Widget.Text_AttributeNextValue:SetText(SubAttributeData.Value)
        else
          Widget.Text_AttributeValue:SetText(SubAttributeData.Value)
        end
      end
      local ElementColor = LinearColorList[2]
      if ElementColor then
        Widget.Img_Bg:SetColorAndOpacity(ElementColor)
      end
    end
  end
end

function c_UMG_CharacterEquipment_Popup_Upgrade:UpdateEquipEnhanceUI(Index, Widget)
  if not (Widget and self.ParentSubModule) or not self.ParentSubModule.SubModuleConfig then
    return
  end
  local AttrIconRootPath = self.ParentSubModule.SubModuleConfig.IconPath.AttributeIconPath
  local BgColorList = Widget.ImgColor:ToTable()
  local EquipCEDataSys = self.EquipCEDataSystem
  Widget.UMG_RedDot_New:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget.Overlay_ReinforcemenTimes:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget.WidgetSwitcher_Text:SetActiveWidgetIndex(0)
  if 0 == Index then
    if not self.MainAttrBefore or not self.MainAttrAfter then
      return
    end
    local AttrBefore = EquipCEDataSys:OnBuildAttributeData(self.MainAttrBefore)
    local AttrAfter = EquipCEDataSys:OnBuildAttributeData(self.MainAttrAfter)
    if not (AttrBefore and AttrAfter) or not AttrBefore.Icon then
      return
    end
    local AttrIconPath = string.format("%s%s.%s", AttrIconRootPath, AttrBefore.Icon, AttrBefore.Icon)
    self.IconLoader:LoadIcon(AttrIconPath, self, self.OnLoadIcon, Widget.Icon_Attribute)
    Widget.Text_Attribute:SetText(AttrBefore.ShowName)
    Widget.Text_AttributePreValue:SetText(AttrBefore.Value)
    Widget.Text_AttributeNextValue:SetText(AttrAfter.Value)
    Widget.WidgetSwitcher_Text:SetActiveWidgetIndex(1)
    local MainBgColor = BgColorList[1]
    if MainBgColor then
      Widget.Img_Bg:SetColorAndOpacity(MainBgColor)
    end
    return
  end
  local SubAttrBefore = self.SubAttrBefore and self.SubAttrBefore[Index]
  local SubAttrAfter = self.SubAttrAfter and self.SubAttrAfter[Index]
  if not SubAttrAfter then
    return
  end
  local SubAttrAfterData = EquipCEDataSys:OnBuildAttributeData(SubAttrAfter.AttributeData)
  if not SubAttrAfterData or not SubAttrAfterData.Icon then
    return
  end
  local AttrIconPath = string.format("%s%s.%s", AttrIconRootPath, SubAttrAfterData.Icon, SubAttrAfterData.Icon)
  self.IconLoader:LoadIcon(AttrIconPath, self, self.OnLoadIcon, Widget.Icon_Attribute)
  Widget.Text_Attribute:SetText(SubAttrAfterData.ShowName)
  local GrowthCountAfter = SubAttrAfter.GrowthCount or 0
  Widget.Text_ReinforcemenTimes:SetText(GrowthCountAfter)
  local SubBgColor = BgColorList[2]
  if SubBgColor then
    Widget.Img_Bg:SetColorAndOpacity(SubBgColor)
  end
  if not SubAttrBefore and SubAttrAfter then
    Widget.UMG_RedDot_New:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.WidgetSwitcher_Text:SetActiveWidgetIndex(1)
    Widget.Text_AttributePreValue:SetText(0)
    Widget.Text_AttributeNextValue:SetText(SubAttrAfterData.Value)
  else
    local SubAttrBeforeData = EquipCEDataSys:OnBuildAttributeData(SubAttrBefore.AttributeData)
    if not SubAttrBeforeData then
      return
    end
    local GrowthCountBefore = SubAttrBefore.GrowthCount or 0
    if GrowthCountBefore ~= GrowthCountAfter then
      Widget.WidgetSwitcher_Text:SetActiveWidgetIndex(1)
      Widget.Text_AttributePreValue:SetText(SubAttrBeforeData.Value)
      Widget.Text_AttributeNextValue:SetText(SubAttrAfterData.Value)
      Widget.Overlay_ReinforcemenTimes:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    else
      Widget.Text_AttributeValue:SetText(SubAttrAfterData.Value)
      if GrowthCountAfter > 0 then
        Widget.Overlay_ReinforcemenTimes:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      end
    end
  end
end

function c_UMG_CharacterEquipment_Popup_Upgrade:OnAttrsEntryInitialized(DelegateID, Index, Widget)
  if 1 == self.DataType then
    self:UpdateEquipFillAttrUI(Index, Widget)
  elseif 2 == self.DataType then
    self:UpdateEquipEnhanceUI(Index, Widget)
  end
end

function c_UMG_CharacterEquipment_Popup_Upgrade:EquipFillAttrCallBack()
  self.ViewModel:OpenWidget(self.WidgetName)
  self:SetWidgetLuaBindingLocalizedText("Title_Text", 1011900006)
  self.WidgetBinding.CanvasPanel_Reinforcement_Visibility = UE.ESlateVisibility.Collapsed
  local EquipUid = self.EquipCEDataSystem:GetSelectEquipmentUid()
  self.EquipmentData = self.PlayerDetailDataModule:GetEquipmentData(EquipUid)
  if self.EquipmentData then
    self.SubAttributes = self.EquipmentData.SubAttributes
    if self.SubAttributes then
      self.WidgetBP.UniFallView:BP_SetListItems(#self.SubAttributes + 1)
    end
  end
  self.DataType = 1
end

function c_UMG_CharacterEquipment_Popup_Upgrade:EquipLevelUpCallBack(EquipmentData, level_before, level_after, main_attribute_before, main_attribute_after, sub_attributes_before, sub_attributes_after)
  self.ViewModel:OpenWidget(self.WidgetName)
  self:SetWidgetLuaBindingLocalizedText("Title_Text", 1011900012)
  self.WidgetBinding.CanvasPanel_Reinforcement_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBinding.Reinforcement_1_Text = level_before
  self.WidgetBinding.Reinforcement_2_Text = level_after
  self.DataType = 2
  self.MainAttrBefore = main_attribute_before
  self.MainAttrAfter = main_attribute_after
  self.SubAttrBefore = sub_attributes_before
  self.SubAttrAfter = sub_attributes_after
  self.WidgetBP.UniFallView:BP_SetListItems(#self.SubAttrAfter + 1)
end

function c_UMG_CharacterEquipment_Popup_Upgrade:OnClickedClose()
  self.ViewModel:CloseWidget(self.WidgetName)
  if 1 == self.DataType then
    local ReforgeLuaObj = self.ViewModel:GetWidgetLuaObject("UMG_CharacterEquipment_Reforge")
    if ReforgeLuaObj then
      ReforgeLuaObj:PlayFillAttrAnim()
    end
  end
end

return c_UMG_CharacterEquipment_Popup_Upgrade
