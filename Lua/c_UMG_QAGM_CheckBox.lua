local Roles = require("Module/CommonSubModule/SubModule_QAGM/QAGMControlRoles")
local c_UMG_QAGM_CheckBox = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_QAGM_CheckBox:OnInitialize()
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
  self.Declared = self.Declared ~= false
  self.Checked = self.Checked == true
  Roles.ApplyCheckbox(self.WidgetBP and self.WidgetBP.CheckBox_Continuous, self.WidgetBP and self.WidgetBP.Text_CheckboxLabel, self.Checked, self.Declared, true)
end

function c_UMG_QAGM_CheckBox:SetDeclared(declared)
  self.Declared = true == declared
  Roles.ApplyCheckbox(self.WidgetBP and self.WidgetBP.CheckBox_Continuous, self.WidgetBP and self.WidgetBP.Text_CheckboxLabel, self.Checked, self.Declared, true)
end

function c_UMG_QAGM_CheckBox:SetChecked(checked)
  self.Checked = true == checked
  if self.ViewModel ~= nil and type(self.ViewModel.SetChecked) == "function" then
    self.ViewModel:SetChecked(self.GmKey, self.Checked)
  end
  Roles.ApplyCheckbox(self.WidgetBP and self.WidgetBP.CheckBox_Continuous, self.WidgetBP and self.WidgetBP.Text_CheckboxLabel, self.Checked, self.Declared, true)
end

function c_UMG_QAGM_CheckBox:BindEvent_CheckBox_Continuous_OnCheckStateChanged(checked)
  self:SetChecked(true == checked)
  if type(self.OnCheckStateChanged) == "function" then
    return self:OnCheckStateChanged(self.Checked, self.GmKey)
  end
end

function c_UMG_QAGM_CheckBox:OnUnInitialize()
end

function c_UMG_QAGM_CheckBox:OnShow()
end

function c_UMG_QAGM_CheckBox:OnHidden()
end

return c_UMG_QAGM_CheckBox
