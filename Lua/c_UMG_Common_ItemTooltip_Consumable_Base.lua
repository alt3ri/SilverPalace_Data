local c_UMG_Common_ItemTooltip_Consumable_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Common_ItemTooltip_Consumable_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    MainPanel_Image_Quality_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    MainPanel_Image_ItemIcon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    MainPanel_Text_ItemName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    FoodEffect_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ItemInfo_Text_Description_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemInfo_Text_Description_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ItemDesc_Text_PropDescription_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemDesc_Img_Line_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    GetMethod_Text_GetMethod_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    GetMethod_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_ItemType_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemCollection_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_Common_ItemTooltip_Consumable_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Common_ItemTooltip_Consumable_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Common_ItemTooltip_Consumable_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Common_ItemTooltip_Consumable_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Common_ItemTooltip_Consumable_Base:OnShow Please override this function on Controller")
end

function c_UMG_Common_ItemTooltip_Consumable_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Common_ItemTooltip_Consumable_Base:OnHidden Please override this function on Controller")
end

return c_UMG_Common_ItemTooltip_Consumable_Base
