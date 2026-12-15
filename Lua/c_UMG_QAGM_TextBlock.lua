local Roles = require("Module/CommonSubModule/SubModule_QAGM/QAGMControlRoles")
local c_UMG_QAGM_TextBlock = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

local function TextWidget(widget, role)
  if nil == widget then
    return nil
  end
  if string.lower(tostring(role or "title")) == "description" and nil ~= widget.Text_Description then
    return widget.Text_Description
  end
  return widget.Text_Title or widget.Text_Description
end

function c_UMG_QAGM_TextBlock:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Description_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_Description_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Description_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Description_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Description_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Description_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_Description_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Title_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_Title_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Title_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Title_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Title_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.TextRole = self.TextRole or "description"
  Roles.ApplyText(TextWidget(self.WidgetBP, self.TextRole), self.TextRole, "normal")
end

function c_UMG_QAGM_TextBlock:SetText(value, role)
  if nil ~= role then
    self.TextRole = role
  end
  local widget = TextWidget(self.WidgetBP, self.TextRole)
  if nil ~= widget and type(widget.SetText) == "function" then
    widget:SetText(tostring(value or ""))
  end
  Roles.ApplyText(widget, self.TextRole, "normal")
end

function c_UMG_QAGM_TextBlock:SetState(state)
  local widget = TextWidget(self.WidgetBP, self.TextRole)
  Roles.ApplyText(widget, self.TextRole, state)
end

function c_UMG_QAGM_TextBlock:OnUnInitialize()
end

function c_UMG_QAGM_TextBlock:OnShow()
end

function c_UMG_QAGM_TextBlock:OnHidden()
end

return c_UMG_QAGM_TextBlock
