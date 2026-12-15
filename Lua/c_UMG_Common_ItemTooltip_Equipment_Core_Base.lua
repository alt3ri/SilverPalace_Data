local c_UMG_Common_ItemTooltip_Equipment_Core_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Common_ItemTooltip_Equipment_Core_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    MainPanel_Image_Quality_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    MainPanel_Image_ItemIcon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    MainPanel_Text_ItemName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    AttrUniFallView_UniFallView_AttrText_P_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    EquipSkill_Text_EffectName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EquipSkill_Text_EffectDesc_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EquipEnchant_Text_EffectName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    GetMethod_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    EquipEnchant_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    GetMethod_Text_GetMethod_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemDesc_Text_PropDescription_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemDesc_Img_Line_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Part_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    VerticalBox_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_EquipState_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_EquipState_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EquipEnchant_Text_EffectDesc_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EquipEnchant_Text_EffectDesc_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    EquipEnchant_Text_EffectDesc_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EquipEnchant_Text_EffectDesc_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    EquipEnchant_Text_EffectDesc_3_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EquipEnchant_Text_EffectDesc_3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    EquipEnchant_Text_EffectDesc_4_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EquipEnchant_Text_EffectDesc_4_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_Common_ItemTooltip_Equipment_Core_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Common_ItemTooltip_Equipment_Core_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Common_ItemTooltip_Equipment_Core_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Common_ItemTooltip_Equipment_Core_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Common_ItemTooltip_Equipment_Core_Base:OnShow Please override this function on Controller")
end

function c_UMG_Common_ItemTooltip_Equipment_Core_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Common_ItemTooltip_Equipment_Core_Base:OnHidden Please override this function on Controller")
end

return c_UMG_Common_ItemTooltip_Equipment_Core_Base
