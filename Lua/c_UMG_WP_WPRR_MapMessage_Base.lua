local c_UMG_WP_WPRR_MapMessage_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_WP_WPRR_MapMessage_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Zoom0 = _SP.CommonDefine.WidgetLuaBindingType.float,
    Zoom = _SP.CommonDefine.WidgetLuaBindingType.float,
    CurStepStr = _SP.CommonDefine.WidgetLuaBindingType.FText,
    StepCountStr = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Schedule = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_WP_WPRR_MapMessage_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_WP_WPRR_MapMessage_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_WP_WPRR_MapMessage_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_WP_WPRR_MapMessage_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_WP_WPRR_MapMessage_Base:OnShow Please override this function on Controller")
end

function c_UMG_WP_WPRR_MapMessage_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_WP_WPRR_MapMessage_Base:OnHidden Please override this function on Controller")
end

function c_UMG_WP_WPRR_MapMessage_Base:BindEvent_Slider_Map_OnValueChanged()
  _SP.Logger.LogWarn("c_UMG_WP_WPRR_MapMessage_Base:BindEvent_Slider_Map_OnValueChanged Please override this function on Controller")
end

function c_UMG_WP_WPRR_MapMessage_Base:BindEvent_Btn_Add_OnClicked()
  _SP.Logger.LogWarn("c_UMG_WP_WPRR_MapMessage_Base:BindEvent_Btn_Add_OnClicked Please override this function on Controller")
end

function c_UMG_WP_WPRR_MapMessage_Base:BindEvent_Btn_Minus_OnClicked()
  _SP.Logger.LogWarn("c_UMG_WP_WPRR_MapMessage_Base:BindEvent_Btn_Minus_OnClicked Please override this function on Controller")
end

return c_UMG_WP_WPRR_MapMessage_Base
