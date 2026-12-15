local c_UMG_CharacterEquipment_Entry = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicControllerBase)

function c_UMG_CharacterEquipment_Entry:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Smear_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Content_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Divider_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SW_Bg_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    SW_Bg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Deco_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
end

function c_UMG_CharacterEquipment_Entry:OnUnInitialize()
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindUniFallViewDotID)
end

function c_UMG_CharacterEquipment_Entry:SetEnchantData(EnchantData, IsFullLevel, NoShowBg, NoShowDivider, IsUpLevel)
  if EnchantData and EnchantData.EnchantID and EnchantData.EnchantID > 0 then
    self:ShowEnchantLevel(EnchantData.CurLevel, EnchantData.MaxLevel, IsUpLevel)
    self:SetWidgetLuaBindingValue("Text_Content_Text", EnchantData.desc)
    self:SetWidgetLuaBindingValue("Img_Deco_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Content_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Smear_Visibility", UE.ESlateVisibility.Collapsed)
  else
    self:SetWidgetLuaBindingValue("Content_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Img_Deco_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Smear_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  end
  self:SetWidgetLuaBindingValue("SW_Bg_Visibility", NoShowBg and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("Img_Divider_Visibility", NoShowDivider and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("SW_Bg_ActiveWidgetIndex", IsFullLevel and 1 or 0)
end

function c_UMG_CharacterEquipment_Entry:ShowEnchantLevel(CurLevel, MaxLevel, IsUpLevel)
  local MaxDotCount = 5
  CurLevel = math.max(0, math.min(CurLevel or 0, MaxLevel or 0))
  MaxLevel = math.max(0, math.min(MaxLevel or 0, MaxDotCount))
  for Index = 1, MaxDotCount do
    local DotWidget = self.WidgetBP["CharEquipment_Dot_" .. Index]
    if DotWidget then
      if Index <= MaxLevel then
        DotWidget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
        DotWidget.SW_State:SetActiveWidgetIndex(CurLevel >= Index and 1 or 0)
      else
        DotWidget:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
      if Index == CurLevel and IsUpLevel then
        DotWidget:PlayAnimation(DotWidget.Up)
      else
        DotWidget:PlayAnimation(DotWidget.Common_Reset)
      end
    end
  end
end

function c_UMG_CharacterEquipment_Entry:PlayAnimationByName(AnimationName)
  if self.WidgetBP[AnimationName] == nil then
    return
  end
  self:PlayAnimation(AnimationName)
end

return c_UMG_CharacterEquipment_Entry
