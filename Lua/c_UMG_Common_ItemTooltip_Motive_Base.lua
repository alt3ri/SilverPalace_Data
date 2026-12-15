local c_UMG_Common_ItemTooltip_Motive_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Common_ItemTooltip_Motive_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    MainPanel_Image_Quality_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    MainPanel_Image_ItemIcon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    MainPanel_Text_ItemName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    AttrUniFallView_UniFallView_AttrText_P_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    MotiveId_Text_Target_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    MotiveEffect_Text_EffectName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    MotiveEffect_Text_EffectDesc_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemDesc_Text_PropDescription_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemDesc_Img_Line_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    GetMethod_Text_GetMethod_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    GetMethod_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_ItemType_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_MotiveStar_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_MotiveEffect_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Overlay_EquipState_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_EquipState_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_Common_ItemTooltip_Motive_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Common_ItemTooltip_Motive_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Common_ItemTooltip_Motive_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Common_ItemTooltip_Motive_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Common_ItemTooltip_Motive_Base:OnShow Please override this function on Controller")
end

function c_UMG_Common_ItemTooltip_Motive_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Common_ItemTooltip_Motive_Base:OnHidden Please override this function on Controller")
end

return c_UMG_Common_ItemTooltip_Motive_Base
