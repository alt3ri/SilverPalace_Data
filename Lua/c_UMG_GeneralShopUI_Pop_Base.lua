local c_UMG_GeneralShopUI_Pop_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_GeneralShopUI_Pop_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    ItemIcon2K_Overlay_Discount_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ItemIcon2K_Text_Discount_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Attribute_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Identity_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ItemTitleName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    PropsType_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemDes_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemDes_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Item_Entry_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    BoxDetailDesc_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RichTextExchangeItemNumDesc_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CoinIcon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    RichTextExchangeItemCost_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Button_ReduceNum_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Percent_ExchangeCount_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    Slider_ExchangeCountShow_Value = _SP.CommonDefine.WidgetLuaBindingType.float,
    Slider_ExchangeCount_Value = _SP.CommonDefine.WidgetLuaBindingType.float,
    Slider_ExchangeCount_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    TextBlock_MaxNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Button_AddNum_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_ToMaxNum_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    BoxLimitInfo_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    LimitInfoBgSwit_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    ImgLimitTime_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ImgLimitTime_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    SPRichTextLimit_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Button_Cancel_ButtonText_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Button_Add_Button_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Button_Add_ButtonText_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RichText_ItemDetailDes_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Popup_2_Button_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Btn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_GeneralShopUI_Pop_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_GeneralShopUI_Pop_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_GeneralShopUI_Pop_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_GeneralShopUI_Pop_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_GeneralShopUI_Pop_Base:OnShow Please override this function on Controller")
end

function c_UMG_GeneralShopUI_Pop_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_GeneralShopUI_Pop_Base:OnHidden Please override this function on Controller")
end

function c_UMG_GeneralShopUI_Pop_Base:BindEvent_UMG_Common_Popup_2_Button_Close_Close_Btn_OnClicked()
  _SP.Logger.LogWarn("c_UMG_GeneralShopUI_Pop_Base:BindEvent_UMG_Common_Popup_2_Button_Close_Close_Btn_OnClicked Please override this function on Controller")
end

function c_UMG_GeneralShopUI_Pop_Base:BindEvent_Button_ReduceNum_OnClicked()
  _SP.Logger.LogWarn("c_UMG_GeneralShopUI_Pop_Base:BindEvent_Button_ReduceNum_OnClicked Please override this function on Controller")
end

function c_UMG_GeneralShopUI_Pop_Base:BindEvent_Button_AddNum_OnClicked()
  _SP.Logger.LogWarn("c_UMG_GeneralShopUI_Pop_Base:BindEvent_Button_AddNum_OnClicked Please override this function on Controller")
end

function c_UMG_GeneralShopUI_Pop_Base:BindEvent_Btn_ToMaxNum_OnClicked()
  _SP.Logger.LogWarn("c_UMG_GeneralShopUI_Pop_Base:BindEvent_Btn_ToMaxNum_OnClicked Please override this function on Controller")
end

function c_UMG_GeneralShopUI_Pop_Base:BindEvent_UMG_Common_Button_Cancel_Button_OnClicked()
  _SP.Logger.LogWarn("c_UMG_GeneralShopUI_Pop_Base:BindEvent_UMG_Common_Button_Cancel_Button_OnClicked Please override this function on Controller")
end

function c_UMG_GeneralShopUI_Pop_Base:BindEvent_UMG_Common_Button_Add_Button_OnClicked()
  _SP.Logger.LogWarn("c_UMG_GeneralShopUI_Pop_Base:BindEvent_UMG_Common_Button_Add_Button_OnClicked Please override this function on Controller")
end

return c_UMG_GeneralShopUI_Pop_Base
