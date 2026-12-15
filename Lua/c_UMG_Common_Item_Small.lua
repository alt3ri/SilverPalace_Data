local c_UMG_Common_Item_Small = _SP.MakeClass("Global/GlobalSystem/UIManager/SubDynamicController/Controller/CommonItem/c_UMG_Common_Item_Base")

function c_UMG_Common_Item_Small:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    ItemContent_Img_Bg_Quality_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    ItemContent_Img_Item_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    ItemContent_Overlay_Num_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ItemContent_Txt_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemContent_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Frame_Marked_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_ClickArea_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self:OnInitialize_Base(_SP.DataManager.DataEnumTypeConfig.ItemBgType.Small_Common)
end

function c_UMG_Common_Item_Small:OnUnInitialize()
  self:OnUnInitialize_Base()
end

function c_UMG_Common_Item_Small:OnShow()
  self:OnShow_Base()
end

function c_UMG_Common_Item_Small:OnHidden()
  self:OnHidden_Base()
end

return c_UMG_Common_Item_Small
