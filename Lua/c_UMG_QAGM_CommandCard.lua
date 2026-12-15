local Visuals = require("Module/CommonSubModule/SubModule_QAGM/QAGMVisuals")
local ResultPresentation = require("Module/CommonSubModule/SubModule_QAGM/QAGMResultPresentation")
local Roles = require("Module/CommonSubModule/SubModule_QAGM/QAGMControlRoles")
local c_UMG_QAGM_CommandCard = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicControllerBase)

function c_UMG_QAGM_CommandCard:OnInitialize()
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
    HorizontalBox_ActionSlots_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    HorizontalBox_ActionSlots_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    HorizontalBox_ActionSlots_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    HorizontalBox_ActionSlots_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_EditParameters_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_EditParameters_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_EditParameters_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_EditParameters_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_EditParameters_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CheckBox_Continuous_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    CheckBox_Continuous_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CheckBox_Continuous_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    CheckBox_Continuous_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CheckBox_Continuous_CheckedState = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_CommandDescription_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_CommandDescription_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_CommandDescription_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_CommandDescription_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_CommandDescription_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_CommandDescription_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_CommandDescription_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_CommandName_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_CommandName_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_CommandName_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_CommandName_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_CommandName_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_CommandName_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_CommandName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    VerticalBox_Content_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    VerticalBox_Content_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    VerticalBox_Content_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    VerticalBox_Content_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_CardExecute_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_CardExecute_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_CardExecute_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_CardExecute_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_CardExecute_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Border_CardSurface_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Border_CardSurface_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Border_CardSurface_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Border_CardSurface_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self:NormalizeCardHitTestLayer()
end

function c_UMG_QAGM_CommandCard:NormalizeCardHitTestLayer()
  local button = self.WidgetBP and self.WidgetBP.Button_CardExecute
  local slot = button and button.Slot
  if nil ~= slot and type(slot.SetZOrder) == "function" then
    pcall(slot.SetZOrder, slot, -1)
  end
  local surface = self.WidgetBP and self.WidgetBP.Border_CardSurface
  if nil ~= surface and "function" == type(surface.SetVisibility) then
    surface:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
  local content = self.WidgetBP and self.WidgetBP.VerticalBox_Content
  if nil ~= content and "function" == type(content.SetVisibility) then
    content:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

local function ResolveButtonText(widget, buttonName, textName)
  local direct = widget and widget[textName]
  if nil ~= direct then
    return direct
  end
  local button = widget and widget[buttonName]
  if nil ~= button and type(button.GetContent) == "function" then
    local ok, content = pcall(button.GetContent, button)
    if ok then
      return content
    end
  end
  return nil
end

local function SetText(widget, value)
  if nil ~= widget and type(widget.SetText) == "function" then
    widget:SetText(tostring(value or ""))
  end
end

function c_UMG_QAGM_CommandCard:SetProjection(item)
  self:ApplyProjection(item)
  return self.ProjectedItem ~= nil
end

function c_UMG_QAGM_CommandCard:ApplyProjection(item)
  item = type(item) == "table" and item or {}
  local widget = self.WidgetBP or {}
  local title = widget.Text_CommandName
  local description = widget.Text_CommandDescription
  if nil ~= title and type(title.SetText) == "function" then
    title:SetText(tostring(item.DisplayName or ""))
  end
  if nil ~= description and type(description.SetText) == "function" then
    description:SetText(tostring(item.Description or ""))
  end
  Roles.ApplyText(title, "title", "normal")
  Roles.ApplyText(description, "description", "normal")
  local trigger = item.Trigger or item.trigger
  local declaration = trigger or item.Continuous or item.continuous
  local checked = type(declaration) == "table" and declaration.defaultChecked == true
  if nil ~= self.ViewModel and "function" == type(self.ViewModel.GetCheckedOrDefault) then
    checked = self.ViewModel:GetCheckedOrDefault(item.Key, checked)
  end
  local triggerLabel = widget.Text_ContinuousLabel
  SetText(triggerLabel, type(trigger) == "table" and trigger.DisplayName or type(declaration) == "table" and (declaration.DisplayName or declaration.Text or declaration.text or "\230\140\129\231\187\173\230\137\167\232\161\140"))
  local declared = type(declaration) == "table" and declaration.Visible ~= false and false ~= declaration.visible
  Roles.ApplyCheckbox(widget.CheckBox_Continuous, triggerLabel, checked, declared, declared)
  local tooltip = ResultPresentation.BuildTriggerTooltip(item, item.TriggerState)
  for _, target in pairs({
    widget.CheckBox_Continuous,
    triggerLabel
  }) do
    if target then
      Visuals.SetTooltip(target, tooltip)
    end
  end
  local buttons = item.Buttons or {}
  Roles.ApplyButton(widget.Button_EditParameters, "parameter", "normal", true == item.MacroParameterButtonDeclared)
  local parameterText = ResolveButtonText(widget, "Button_EditParameters", "Text_EditParameters")
  SetText(parameterText, item.ParameterButtonText)
  Roles.ApplyText(parameterText, "parameter", true == item.MacroParameterButtonDeclared and "normal" or "disabled")
  for slot = 1, 3 do
    local action = buttons[slot]
    local button = widget["Button_Action" .. tostring(slot)]
    Roles.ApplyButton(button, "action", "normal", type(action) == "table")
    local text = ResolveButtonText(widget, "Button_Action" .. tostring(slot), "Text_Action" .. tostring(slot))
    SetText(text, action and action.Text or "")
    Roles.ApplyText(text, type(action) == "table" and "action" or "description", type(action) == "table" and "normal" or "disabled")
  end
  self.ProjectedItem = item
  self:NormalizeCardHitTestLayer()
end

local function Invoke(self, name, ...)
  local callback = self[name]
  if type(callback) == "function" then
    return callback(self, ...)
  end
end

local function Intent(self, kind, item, extra)
  if self.ViewModel ~= nil and type(self.ViewModel.MakeIntent) == "function" then
    return self.ViewModel:MakeIntent(kind, item, extra)
  end
  item = type(item) == "table" and item or {}
  extra = type(extra) == "table" and extra or {}
  return {
    Kind = kind,
    GmKey = item.Key,
    CommandKey = item.Key,
    ProfileKey = item.ProfileKey,
    ActionPath = extra.ActionPath,
    Checked = extra.Checked,
    Values = extra.Values,
    Source = "QAGM"
  }
end

function c_UMG_QAGM_CommandCard:BindEvent_Button_CardExecute_OnClicked()
  local intent = Intent(self, "execute", self.ProjectedItem, {ActionPath = "execute"})
  return Invoke(self, "OnCardExecute", intent, self.ProjectedItem) or intent
end

function c_UMG_QAGM_CommandCard:BindEvent_Button_CardExecute_OnPressed()
  Roles.ApplyButton(self.WidgetBP and self.WidgetBP.Button_CardExecute, "action", "pressed", true)
end

function c_UMG_QAGM_CommandCard:BindEvent_Button_CardExecute_OnReleased()
  Roles.ApplyButton(self.WidgetBP and self.WidgetBP.Button_CardExecute, "action", "normal", true)
end

function c_UMG_QAGM_CommandCard:BindEvent_Button_EditParameters_OnClicked()
  local intent
  if self.ViewModel ~= nil and type(self.ViewModel.BeginParameterEdit) == "function" then
    intent = self.ViewModel:BeginParameterEdit(self.ProjectedItem)
  else
    intent = Intent(self, "open_parameters", self.ProjectedItem, {ActionPath = "parameters"})
  end
  return Invoke(self, "OnEditParameters", intent, self.ProjectedItem) or intent
end

function c_UMG_QAGM_CommandCard:BindEvent_CheckBox_Continuous_OnCheckStateChanged(checked)
  local item = self.ProjectedItem or {}
  local hasTrigger = type(item.Trigger or item.trigger) == "table"
  local intent = Intent(self, hasTrigger and "trigger_changed" or "continuous_changed", item, {
    ActionPath = "continuous",
    Checked = true == checked
  })
  local callback = hasTrigger and self.OnTriggerChanged or self.OnContinuousChanged
  if type(callback) == "function" then
    return callback(self, intent, true == checked, self.ProjectedItem)
  end
  return intent
end

for slot = 1, 3 do
  local boundSlot = slot
  local slotName = tostring(slot)
  c_UMG_QAGM_CommandCard["BindEvent_Button_Action" .. slotName .. "_OnClicked"] = function(self)
    local item = self.ProjectedItem
    local action = item and item.Buttons and item.Buttons[boundSlot] or nil
    if type(action) ~= "table" then
      return false
    end
    local intent = Intent(self, "execute", item, {
      ActionPath = action.ActionPath,
      Action = action.Action
    })
    return Invoke(self, "OnAction", intent, boundSlot, item) or intent
  end
end

function c_UMG_QAGM_CommandCard:OnUnInitialize()
  self.OnCardExecute = nil
  self.OnEditParameters = nil
  self.OnAction = nil
  self.OnContinuousChanged = nil
  self.OnTriggerChanged = nil
  self.ProjectedItem = nil
end

function c_UMG_QAGM_CommandCard:OnShow()
end

function c_UMG_QAGM_CommandCard:OnHidden()
end

return c_UMG_QAGM_CommandCard
