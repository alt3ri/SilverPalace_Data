local c_UMG_SpecialShopUI_Main_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_SpecialShopUI_Main_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    ItemName = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemOwnedNum = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemDes = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemDetailDes = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ExchangeItemNum = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemExchangeMaxNum = _SP.CommonDefine.WidgetLuaBindingType.FText,
    BuyText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    BoxRightVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Percent_Exchange = _SP.CommonDefine.WidgetLuaBindingType.float,
    ExchangeItemCost = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemTypeText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    BoxLimitInfoVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ImgLimitTimeVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    LimitInfoRichText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    LimitInfoBgSwit = _SP.CommonDefine.WidgetLuaBindingType.int32,
    BuyBtnState = _SP.CommonDefine.WidgetLuaBindingType.bool,
    SliderState = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ReduceBtnState = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddBtnState = _SP.CommonDefine.WidgetLuaBindingType.bool,
    MaxBtnState = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ItemDesVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ItemDetailDesVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    BoxUniFallViewBuffVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    PCVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_SpecialShopUI_Main_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_SpecialShopUI_Main_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_SpecialShopUI_Main_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_SpecialShopUI_Main_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_SpecialShopUI_Main_Base:OnShow Please override this function on Controller")
end

function c_UMG_SpecialShopUI_Main_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_SpecialShopUI_Main_Base:OnHidden Please override this function on Controller")
end

function c_UMG_SpecialShopUI_Main_Base:BindEvent_Slider_ExchangeCount_OnValueChanged()
  _SP.Logger.LogWarn("c_UMG_SpecialShopUI_Main_Base:BindEvent_Slider_ExchangeCount_OnValueChanged Please override this function on Controller")
end

function c_UMG_SpecialShopUI_Main_Base:BindEvent_BtnClose_OnClicked()
  _SP.Logger.LogWarn("c_UMG_SpecialShopUI_Main_Base:BindEvent_BtnClose_OnClicked Please override this function on Controller")
end

function c_UMG_SpecialShopUI_Main_Base:BindEvent_Btn_Reduce_OnClicked()
  _SP.Logger.LogWarn("c_UMG_SpecialShopUI_Main_Base:BindEvent_Btn_Reduce_OnClicked Please override this function on Controller")
end

function c_UMG_SpecialShopUI_Main_Base:BindEvent_Btn_Add_OnClicked()
  _SP.Logger.LogWarn("c_UMG_SpecialShopUI_Main_Base:BindEvent_Btn_Add_OnClicked Please override this function on Controller")
end

function c_UMG_SpecialShopUI_Main_Base:BindEvent_Btn_ToMaxNum_OnClicked()
  _SP.Logger.LogWarn("c_UMG_SpecialShopUI_Main_Base:BindEvent_Btn_ToMaxNum_OnClicked Please override this function on Controller")
end

function c_UMG_SpecialShopUI_Main_Base:BindEvent_Button_Buy_OnClicked()
  _SP.Logger.LogWarn("c_UMG_SpecialShopUI_Main_Base:BindEvent_Button_Buy_OnClicked Please override this function on Controller")
end

return c_UMG_SpecialShopUI_Main_Base
