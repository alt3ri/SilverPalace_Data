local c_UMG_QAGM_CheckBox_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_QAGM_CheckBox_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CheckBox_Continuous_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    CheckBox_Continuous_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CheckBox_Continuous_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    CheckBox_Continuous_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CheckBox_Continuous_CheckedState = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SizeBox_HitTarget_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    SizeBox_HitTarget_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    SizeBox_HitTarget_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_HitTarget_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SizeBox_HitTarget_HeightOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_HitTarget_WidthOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_CheckboxLabel_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_CheckboxLabel_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_CheckboxLabel_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_CheckboxLabel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_CheckboxLabel_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_CheckboxLabel_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_CheckboxLabel_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HorizontalBox_Row_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    HorizontalBox_Row_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    HorizontalBox_Row_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    HorizontalBox_Row_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_QAGM_CheckBox_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_QAGM_CheckBox_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_QAGM_CheckBox_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_QAGM_CheckBox_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_QAGM_CheckBox_Base:OnShow Please override this function on Controller")
end

function c_UMG_QAGM_CheckBox_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_QAGM_CheckBox_Base:OnHidden Please override this function on Controller")
end

function c_UMG_QAGM_CheckBox_Base:BindEvent_CheckBox_Continuous_OnCheckStateChanged()
  _SP.Logger.LogWarn("c_UMG_QAGM_CheckBox_Base:BindEvent_CheckBox_Continuous_OnCheckStateChanged Please override this function on Controller")
end

return c_UMG_QAGM_CheckBox_Base
