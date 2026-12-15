local c_UMG_Common_ChangeQuantity_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Common_ChangeQuantity_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Button_Reduce_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    TextNum1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ProgressBar_ChangeCount_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Add_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_Max_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    TextBlock_MaxNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Slider_ChangeCount_MaxValue = _SP.CommonDefine.WidgetLuaBindingType.float,
    Slider_ChangeCount_MinValue = _SP.CommonDefine.WidgetLuaBindingType.float
  }
  _SP.Logger.LogWarn("c_UMG_Common_ChangeQuantity_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Common_ChangeQuantity_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Common_ChangeQuantity_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Common_ChangeQuantity_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Common_ChangeQuantity_Base:OnShow Please override this function on Controller")
end

function c_UMG_Common_ChangeQuantity_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Common_ChangeQuantity_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Common_ChangeQuantity_Base:BindEvent_Button_Reduce_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Common_ChangeQuantity_Base:BindEvent_Button_Reduce_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Common_ChangeQuantity_Base:BindEvent_Slider_ChangeCount_OnValueChanged()
  _SP.Logger.LogWarn("c_UMG_Common_ChangeQuantity_Base:BindEvent_Slider_ChangeCount_OnValueChanged Please override this function on Controller")
end

function c_UMG_Common_ChangeQuantity_Base:BindEvent_Button_Add_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Common_ChangeQuantity_Base:BindEvent_Button_Add_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Common_ChangeQuantity_Base:BindEvent_Button_Max_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Common_ChangeQuantity_Base:BindEvent_Button_Max_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Common_ChangeQuantity_Base:BindEvent_Slider_ChangeCount_OnMouseCaptureBegin()
  _SP.Logger.LogWarn("c_UMG_Common_ChangeQuantity_Base:BindEvent_Slider_ChangeCount_OnMouseCaptureBegin Please override this function on Controller")
end

return c_UMG_Common_ChangeQuantity_Base
