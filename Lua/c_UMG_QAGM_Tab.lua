local Roles = require("Module/CommonSubModule/SubModule_QAGM/QAGMControlRoles")
local c_UMG_QAGM_Tab = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicControllerBase)

function c_UMG_QAGM_Tab:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_TabName_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_TabName_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_TabName_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_TabName_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_TabName_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_TabName_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_TabName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Image_SelectedSurface_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Image_SelectedSurface_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Image_SelectedSurface_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Image_SelectedSurface_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Image_SelectedSurface_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Image_SelectedSurface_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_SelectTab_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_SelectTab_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_SelectTab_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_SelectTab_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_SelectTab_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool
  }
  self.Selected = self.Selected == true
  Roles.ApplyTab(self.WidgetBP, self.Selected, true)
end

function c_UMG_QAGM_Tab:SetSelected(selected)
  self.Selected = true == selected
  Roles.ApplyTab(self.WidgetBP, self.Selected, true)
end

function c_UMG_QAGM_Tab:SetLabel(text)
  local label = self.WidgetBP and self.WidgetBP.Text_TabName
  if nil ~= label and type(label.SetText) == "function" then
    label:SetText(tostring(text or ""))
  end
end

function c_UMG_QAGM_Tab:BindEvent_Button_SelectTab_OnClicked()
  if type(self.OnSelectTab) == "function" then
    return self:OnSelectTab(self.TabKey)
  end
end

function c_UMG_QAGM_Tab:BindEvent_Button_SelectTab_OnPressed()
  Roles.ApplyTab(self.WidgetBP, self.Selected, true)
end

function c_UMG_QAGM_Tab:BindEvent_Button_SelectTab_OnReleased()
  Roles.ApplyTab(self.WidgetBP, self.Selected, true)
end

function c_UMG_QAGM_Tab:BindEvent_Button_SelectTab_OnHovered()
  Roles.ApplyButton(self.WidgetBP and self.WidgetBP.Button_SelectTab, "action", self.Selected and "selected" or "hovered", true)
end

function c_UMG_QAGM_Tab:BindEvent_Button_SelectTab_OnUnhovered()
  Roles.ApplyTab(self.WidgetBP, self.Selected, true)
end

function c_UMG_QAGM_Tab:OnUnInitialize()
end

function c_UMG_QAGM_Tab:OnShow()
end

function c_UMG_QAGM_Tab:OnHidden()
end

return c_UMG_QAGM_Tab
