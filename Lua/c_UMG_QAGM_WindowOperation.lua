local Roles = require("Module/CommonSubModule/SubModule_QAGM/QAGMControlRoles")
local c_UMG_QAGM_WindowOperation = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_QAGM_WindowOperation:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Button_Close_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Close_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Close_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Close_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_Restore_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Restore_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Restore_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Restore_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Restore_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    HorizontalBox_Operations_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    HorizontalBox_Operations_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    HorizontalBox_Operations_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    HorizontalBox_Operations_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  Roles.ApplyButton(self.WidgetBP and self.WidgetBP.Button_Restore, "action", "normal", true)
  Roles.ApplyButton(self.WidgetBP and self.WidgetBP.Button_Close, "action", "normal", true)
end

local function Invoke(self, name, ...)
  local callback = self[name]
  if type(callback) == "function" then
    return callback(self, ...)
  end
end

function c_UMG_QAGM_WindowOperation:BindEvent_Button_Restore_OnClicked()
  return Invoke(self, "OnRestore")
end

function c_UMG_QAGM_WindowOperation:BindEvent_Button_Close_OnClicked()
  return Invoke(self, "OnClose")
end

function c_UMG_QAGM_WindowOperation:BindEvent_Button_Restore_OnHovered()
  Roles.ApplyButton(self.WidgetBP and self.WidgetBP.Button_Restore, "action", "hovered", true)
end

function c_UMG_QAGM_WindowOperation:BindEvent_Button_Restore_OnUnhovered()
  Roles.ApplyButton(self.WidgetBP and self.WidgetBP.Button_Restore, "action", "normal", true)
end

function c_UMG_QAGM_WindowOperation:BindEvent_Button_Close_OnHovered()
  Roles.ApplyButton(self.WidgetBP and self.WidgetBP.Button_Close, "action", "hovered", true)
end

function c_UMG_QAGM_WindowOperation:BindEvent_Button_Close_OnUnhovered()
  Roles.ApplyButton(self.WidgetBP and self.WidgetBP.Button_Close, "action", "normal", true)
end

function c_UMG_QAGM_WindowOperation:OnUnInitialize()
end

function c_UMG_QAGM_WindowOperation:OnShow()
end

function c_UMG_QAGM_WindowOperation:OnHidden()
end

return c_UMG_QAGM_WindowOperation
