local c_UMG_CompositeOptions_Slider_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CompositeOptions_Slider_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Btn_Compose_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Compose_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Function_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Function_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Text_Text_Limited_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Text_WidgetSwitcher_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Switcher_SynthesizedType_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    RichTxtComposesizedCost_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HorizontalBox_LimitCount_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RichTxt_ComposeNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    VB_CompositeNumSelected_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Compose_Text_Currency_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Compose_Icon_Currency_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Btn_Compose_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Compose_NoMoney_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Compose_NoMoney_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Compose_NoMoney_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool
  }
  _SP.Logger.LogWarn("c_UMG_CompositeOptions_Slider_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_CompositeOptions_Slider_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_CompositeOptions_Slider_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_CompositeOptions_Slider_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_CompositeOptions_Slider_Base:OnShow Please override this function on Controller")
end

function c_UMG_CompositeOptions_Slider_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_CompositeOptions_Slider_Base:OnHidden Please override this function on Controller")
end

function c_UMG_CompositeOptions_Slider_Base:BindEvent_Btn_Compose_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_CompositeOptions_Slider_Base:BindEvent_Btn_Compose_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_CompositeOptions_Slider_Base:BindEvent_Btn_Function_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_CompositeOptions_Slider_Base:BindEvent_Btn_Function_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_CompositeOptions_Slider_Base:BindEvent_Btn_Compose_NoMoney_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_CompositeOptions_Slider_Base:BindEvent_Btn_Compose_NoMoney_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_CompositeOptions_Slider_Base
