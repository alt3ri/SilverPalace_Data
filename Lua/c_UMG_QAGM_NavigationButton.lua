local Roles = require("Module/CommonSubModule/SubModule_QAGM/QAGMControlRoles")
local c_UMG_QAGM_NavigationButton = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicControllerBase)

function c_UMG_QAGM_NavigationButton:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_NavigationLabel_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_NavigationLabel_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_NavigationLabel_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_NavigationLabel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_NavigationLabel_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_NavigationLabel_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_NavigationLabel_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Image_SelectedSurface_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Image_SelectedSurface_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Image_SelectedSurface_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Image_SelectedSurface_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Image_SelectedSurface_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Image_SelectedSurface_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_SelectNavigation_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_SelectNavigation_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_SelectNavigation_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_SelectNavigation_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_SelectNavigation_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool
  }
  self.Selected = self.Selected == true
  self.NavigationKey = self.NavigationKey
  Roles.ApplyNavigation(self.WidgetBP, self.Selected, true)
end

function c_UMG_QAGM_NavigationButton:SetSelected(selected)
  self.Selected = true == selected
  Roles.ApplyNavigation(self.WidgetBP, self.Selected, true)
end

function c_UMG_QAGM_NavigationButton:SetLabel(text)
  local label = self.WidgetBP and self.WidgetBP.Text_NavigationLabel
  if nil ~= label and type(label.SetText) == "function" then
    label:SetText(tostring(text or ""))
  end
end

function c_UMG_QAGM_NavigationButton:BindEvent_Button_SelectNavigation_OnClicked()
  if type(self.OnSelectNavigation) == "function" then
    return self:OnSelectNavigation(self.NavigationKey)
  end
end

function c_UMG_QAGM_NavigationButton:BindEvent_Button_SelectNavigation_OnPressed()
  Roles.ApplyNavigation(self.WidgetBP, self.Selected, true)
end

function c_UMG_QAGM_NavigationButton:BindEvent_Button_SelectNavigation_OnReleased()
  Roles.ApplyNavigation(self.WidgetBP, self.Selected, true)
end

function c_UMG_QAGM_NavigationButton:BindEvent_Button_SelectNavigation_OnHovered()
  Roles.ApplyButton(self.WidgetBP and self.WidgetBP.Button_SelectNavigation, "action", self.Selected and "selected" or "hovered", true)
end

function c_UMG_QAGM_NavigationButton:BindEvent_Button_SelectNavigation_OnUnhovered()
  Roles.ApplyNavigation(self.WidgetBP, self.Selected, true)
end

function c_UMG_QAGM_NavigationButton:OnUnInitialize()
end

function c_UMG_QAGM_NavigationButton:OnShow()
end

function c_UMG_QAGM_NavigationButton:OnHidden()
end

return c_UMG_QAGM_NavigationButton
