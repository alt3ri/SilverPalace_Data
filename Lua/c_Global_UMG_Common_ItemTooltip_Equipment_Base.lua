local c_Global_UMG_Common_ItemTooltip_Equipment_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_Global_UMG_Common_ItemTooltip_Equipment_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    MainPanel_Text_ItemName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    VerticalBox_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ItemDesc_Text_PropDescription_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemDesc_Img_Line_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    GetMethod_Text_GetMethod_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EquipEffect_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    GetMethod_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Part_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemState_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ItemState_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    AttrUniFallView_UniFallView_AttrText_P_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    MainPanel_Image_ItemIcon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Overlay_EquipState_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_EquipState_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    MainPanel_Image_Quality_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture
  }
  _SP.Logger.LogWarn("c_Global_UMG_Common_ItemTooltip_Equipment_Base:OnInitialize Please override this function on Controller")
end

function c_Global_UMG_Common_ItemTooltip_Equipment_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_Global_UMG_Common_ItemTooltip_Equipment_Base:OnUnInitialize Please override this function on Controller")
end

function c_Global_UMG_Common_ItemTooltip_Equipment_Base:OnShow()
  _SP.Logger.LogWarn("c_Global_UMG_Common_ItemTooltip_Equipment_Base:OnShow Please override this function on Controller")
end

function c_Global_UMG_Common_ItemTooltip_Equipment_Base:OnHidden()
  _SP.Logger.LogWarn("c_Global_UMG_Common_ItemTooltip_Equipment_Base:OnHidden Please override this function on Controller")
end

return c_Global_UMG_Common_ItemTooltip_Equipment_Base
