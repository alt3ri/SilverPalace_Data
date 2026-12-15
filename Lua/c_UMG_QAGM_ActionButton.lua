local Roles = require("Module/CommonSubModule/SubModule_QAGM/QAGMControlRoles")
local c_UMG_QAGM_ActionButton = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_QAGM_ActionButton:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Button_Action3_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Action3_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Action3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Action3_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Action3_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_Action2_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Action2_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Action2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Action2_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Action2_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_Action1_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Action1_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Action1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Action1_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Action1_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_Parameter_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Parameter_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Parameter_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Parameter_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Parameter_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    HorizontalBox_Actions_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    HorizontalBox_Actions_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    HorizontalBox_Actions_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    HorizontalBox_Actions_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  for _, role in ipairs({
    "Parameter",
    "Action1",
    "Action2",
    "Action3"
  }) do
    local widget = self.WidgetBP and self.WidgetBP["Button_" .. role]
    self["Declared" .. role] = self["Declared" .. role] == true
    Roles.ApplyButton(widget, "Parameter" == role and "parameter" or "action", "normal", self["Declared" .. role])
  end
end

function c_UMG_QAGM_ActionButton:SetDeclared(slot, declared)
  local role = "Parameter" == slot and "Parameter" or "Action" .. tostring(slot)
  local widget = self.WidgetBP and self.WidgetBP["Button_" .. role]
  self["Declared" .. role] = true == declared
  Roles.ApplyButton(widget, "Parameter" == slot and "parameter" or "action", "normal", true == declared)
end

function c_UMG_QAGM_ActionButton:SetState(slot, state)
  local role = "Parameter" == slot and "Parameter" or "Action" .. tostring(slot)
  local widget = self.WidgetBP and self.WidgetBP["Button_" .. role]
  Roles.ApplyButton(widget, "Parameter" == slot and "parameter" or "action", state, self["Declared" .. role] ~= false)
end

local function Invoke(self, name, ...)
  local callback = self[name]
  if type(callback) == "function" then
    return callback(self, ...)
  end
end

function c_UMG_QAGM_ActionButton:BindEvent_Button_Parameter_OnClicked()
  return Invoke(self, "OnParameter")
end

function c_UMG_QAGM_ActionButton:BindEvent_Button_Action1_OnClicked()
  return Invoke(self, "OnAction", 1)
end

function c_UMG_QAGM_ActionButton:BindEvent_Button_Action2_OnClicked()
  return Invoke(self, "OnAction", 2)
end

function c_UMG_QAGM_ActionButton:BindEvent_Button_Action3_OnClicked()
  return Invoke(self, "OnAction", 3)
end

function c_UMG_QAGM_ActionButton:BindEvent_Button_Parameter_OnHovered()
  self:SetState("Parameter", "hovered")
end

function c_UMG_QAGM_ActionButton:BindEvent_Button_Action1_OnHovered()
  self:SetState(1, "hovered")
end

function c_UMG_QAGM_ActionButton:BindEvent_Button_Action2_OnHovered()
  self:SetState(2, "hovered")
end

function c_UMG_QAGM_ActionButton:BindEvent_Button_Action3_OnHovered()
  self:SetState(3, "hovered")
end

function c_UMG_QAGM_ActionButton:BindEvent_Button_Parameter_OnUnhovered()
  self:SetState("Parameter", "normal")
end

function c_UMG_QAGM_ActionButton:BindEvent_Button_Action1_OnUnhovered()
  self:SetState(1, "normal")
end

function c_UMG_QAGM_ActionButton:BindEvent_Button_Action2_OnUnhovered()
  self:SetState(2, "normal")
end

function c_UMG_QAGM_ActionButton:BindEvent_Button_Action3_OnUnhovered()
  self:SetState(3, "normal")
end

for _, slot in ipairs({
  "Parameter",
  "Action1",
  "Action2",
  "Action3"
}) do
  local boundSlot = slot
  local buttonName = "Button_" .. slot
  c_UMG_QAGM_ActionButton["BindEvent_" .. buttonName .. "_OnPressed"] = function(self)
    self:SetState("Parameter" == boundSlot and "Parameter" or tonumber(string.match(boundSlot, "%d+")), "pressed")
  end
  c_UMG_QAGM_ActionButton["BindEvent_" .. buttonName .. "_OnReleased"] = function(self)
    self:SetState("Parameter" == boundSlot and "Parameter" or tonumber(string.match(boundSlot, "%d+")), "normal")
  end
end

function c_UMG_QAGM_ActionButton:OnUnInitialize()
end

function c_UMG_QAGM_ActionButton:OnShow()
end

function c_UMG_QAGM_ActionButton:OnHidden()
end

return c_UMG_QAGM_ActionButton
