local c_asePopup_Basic = _SP.MakeClass("Module/CommonSubModule/SubModule_GoodsClickPopup/Controller/c_UMG_PurchasePopup_Base")

function c_asePopup_Basic:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Popup_Bottom_Button_Btn_2_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_1_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Popup_Top_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemPopup_Icon_Icon_Prop_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ItemPopup_Icon_CornerTag_Discount_Text_Discount_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemPopup_Icon_CornerTag_Discount_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Common_Function_Tip_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Common_Function_Tip_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Common_Function_Tip_Text_Limit_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemPopup_Title_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemPopup_Title_Text_Desc_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemInfo_Text_Description_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemDesc_Text_PropDescription_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemDesc_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    VerticalBox_Slider_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    PurchasePopup_ExchangeCount_Text_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    PurchasePopup_ExchangeCount_Text_Price_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Common_ChangeQuantity_TextNum1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Common_ChangeQuantity_ProgressBar_ChangeCount_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    Common_ChangeQuantity_Slider_ChangeCount_Value = _SP.CommonDefine.WidgetLuaBindingType.float,
    Common_ChangeQuantity_Slider_ChangeCount_MinValue = _SP.CommonDefine.WidgetLuaBindingType.float,
    Common_ChangeQuantity_Slider_ChangeCount_MaxValue = _SP.CommonDefine.WidgetLuaBindingType.float,
    Common_ChangeQuantity_TextBlock_MaxNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_1_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Popup_Bottom_Button_Btn_2_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool
  }
  self:OnInitialize_Base()
end

function c_asePopup_Basic:OnUnInitialize()
  self:OnUnInitialize_Base()
end

function c_asePopup_Basic:OnShow()
  self:OnShow_Base()
  self:InitGoodsCommonUI()
  self:InitItemDesc()
  self:RegisterTick_Base()
end

function c_asePopup_Basic:OnHidden()
  self:OnHidden_Base()
end

return c_asePopup_Basic
