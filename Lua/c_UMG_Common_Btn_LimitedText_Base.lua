local c_UMG_Common_Btn_LimitedText_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Common_Btn_LimitedText_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    WidgetSwitcher_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Text_Limited_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    WidgetSwitcher_State_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    WidgetSwitcher_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32
  }
  _SP.Logger.LogWarn("c_UMG_Common_Btn_LimitedText_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Common_Btn_LimitedText_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Common_Btn_LimitedText_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Common_Btn_LimitedText_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Common_Btn_LimitedText_Base:OnShow Please override this function on Controller")
end

function c_UMG_Common_Btn_LimitedText_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Common_Btn_LimitedText_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Common_Btn_LimitedText_Base:BindEvent_Btn_MultipleCheck_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Common_Btn_LimitedText_Base:BindEvent_Btn_MultipleCheck_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Common_Btn_LimitedText_Base:BindEvent_Btn_SingleCheck_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Common_Btn_LimitedText_Base:BindEvent_Btn_SingleCheck_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_Common_Btn_LimitedText_Base
