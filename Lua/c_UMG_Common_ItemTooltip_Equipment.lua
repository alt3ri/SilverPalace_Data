local c_UMG_Common_ItemTooltip_Equipment = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Common_ItemTooltip_Equipment:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    MainPanel_Text_ItemName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemDesc_Text_PropDescription_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    GetMethod_Text_GetMethod_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    GetMethod_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Part_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemState_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ItemState_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_EquipState_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_EquipState_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogWarn("c_UMG_Common_ItemTooltip_Equipment:OnInitialize() PlayerDetailDataModule is nil")
    return
  end
  self.EquipLockHandle = self.PlayerDetailDataModule:RegisterEquipmentLockDelegate(self, self.EquipLockCallBack)
  self.SubAttrsInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.AttrUniFallView.UniFallView_AttrText_S.BP_OnEntryInitialized, self, self.OnSubAttrsEntryInitialized)
  self.SuitListInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.EquipEffect.UniFallView.BP_OnEntryInitialized, self, self.OnSuitListEntryInitialized)
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
end

function c_UMG_Common_ItemTooltip_Equipment:OnUnInitialize()
  if self.EquipLockHandle then
    self.PlayerDetailDataModule:UnRegisterEquipmentLockDelegate(self.EquipLockHandle)
    self.EquipLockHandle = nil
  end
  if self.SubAttrsInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.SubAttrsInitHandle)
    self.SubAttrsInitHandle = nil
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_Common_ItemTooltip_Equipment:OnShow()
end

function c_UMG_Common_ItemTooltip_Equipment:OnHidden()
end

function c_UMG_Common_ItemTooltip_Equipment:SetToolTipData(ItemID, UID)
  self.EquipUid = UID
  self.WidgetBinding.Overlay_EquipState_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.ItemDesc_Text_PropDescription_Text = 1
  self:SetWidgetLuaBindingLocalizedText("GetMethod_Text_GetMethod_Text", 1700000016)
  self:UpdateEquipmentUIData()
  self.WidgetBinding.ItemState_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.UMG_InputPrompt_Visibility = UE.ESlateVisibility.Collapsed
end

function c_UMG_Common_ItemTooltip_Equipment:UpdateEquipmentUIData()
  local EquipmentData = self.PlayerDetailDataModule:GetEquipmentData(self.EquipUid)
  if not EquipmentData then
    _SP.Logger.LogWarn("c_UMG_Common_ItemTooltip_Equipment:UpdateEquipmentUIData - EquipmentData is nil, EquipUid: " .. tostring(self.EquipUid))
    return
  end
  local EquipName = EquipmentData:GetName() or ""
  self.WidgetBinding.MainPanel_Text_ItemName_Text = EquipName
  self.EquipLockState = EquipmentData.LockState or false
  self.WidgetBinding.ItemState_bActive = self.EquipLockState
  local ClientSlotConfig = self.PlayerDetailDataModule:GetEquipmentSlotConfig(EquipmentData.Slot) or {}
  local EquipSlotName = ClientSlotConfig.Name or ""
  self:SetWidgetLuaBindingLocalizedText("Text_Part_Text", EquipSlotName)
  local EquipLevel = EquipmentData.Level or 0
  self.WidgetBinding.Text_Level_Text = "+" .. EquipLevel
  local EquipMainAttr = EquipmentData.MainAttribute
  if EquipMainAttr then
    local Icon = EquipMainAttr:GetIcon()
    local ShowName = EquipMainAttr:GetShowName()
    local IconValueString = EquipMainAttr:GetValueString()
    self.IconLoader:LoadIcon(Icon, self, self.OnLoadIcon, self.WidgetBP.AttrUniFallView.UMG_AttrText_P.Icon_Attribute)
    self.WidgetBinding.Attribute_Text = ShowName
    self.WidgetBinding.AttributeValue_Text = IconValueString
  end
  self.EquipSubAttrs = EquipmentData.SubAttributes or {}
  self.WidgetBP.AttrUniFallView.UniFallView_AttrText_S:BP_SetListItems(#self.EquipSubAttrs)
end

function c_UMG_Common_ItemTooltip_Equipment:OnSubAttrsEntryInitialized(DelegateID, Index, Widget)
  local TableIndex = Index + 1
  local EquipSubAttr = self.EquipSubAttrs[TableIndex]
  if EquipSubAttr then
    local AttributeData = EquipSubAttr.AttributeData
    if AttributeData then
      local Icon = AttributeData:GetIcon()
      local ShowName = AttributeData:GetShowName()
      local IconValueString = AttributeData:GetValueString()
      self.IconLoader:LoadIcon(Icon, self, self.OnLoadIcon, Widget.Icon_Attribute)
      local AttrShowName = ShowName
      Widget.Text_Attribute:SetText(AttrShowName)
      local AttrValueString = IconValueString
      Widget.Text_AttributeValue:SetText(AttrValueString)
    end
  end
end

function c_UMG_Common_ItemTooltip_Equipment:OnSuitListEntryInitialized(DelegateID, Index, Widget)
end

function c_UMG_Common_ItemTooltip_Equipment:OnLoadIcon(Texture, Widget)
  if not Texture or not Widget then
    return
  end
  Widget:SetBrushFromTexture(Texture)
end

function c_UMG_Common_ItemTooltip_Equipment:EquipLockCallBack()
  local EquipmentData = self.PlayerDetailDataModule:GetEquipmentData(self.EquipUid)
  if nil == EquipmentData then
    return
  end
  self.EquipLockState = EquipmentData.LockState
  self.WidgetBinding.ItemState_bActive = self.EquipLockState
end

function c_UMG_Common_ItemTooltip_Equipment:OnClickedLock()
  self.PlayerDetailDataModule:Request_EquipmentLock(self.EquipUid, not self.EquipLockState)
end

function c_UMG_Common_ItemTooltip_Equipment:ShowGetMethod(bHidden)
  local Vis_GetMethod = bHidden and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.Visible
  self.WidgetBinding.GetMethod_Visibility = Vis_GetMethod
end

return c_UMG_Common_ItemTooltip_Equipment
