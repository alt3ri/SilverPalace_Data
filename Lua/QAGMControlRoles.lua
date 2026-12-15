local Style = require("Module/CommonSubModule/SubModule_QAGM/QAGMStyle")
local Visuals = require("Module/CommonSubModule/SubModule_QAGM/QAGMVisuals")
local Roles = {}

local function Color(values)
  if UE ~= nil and nil ~= UE.FLinearColor then
    return UE.FLinearColor(values[1], values[2], values[3], values[4])
  end
  return values
end

local function SetTextColor(widget, values)
  Visuals.SetTextFont(widget)
  if nil == widget or type(widget.SetColorAndOpacity) ~= "function" then
    return
  end
  local color = Color(values)
  if nil ~= UE and nil ~= UE.FSlateColor then
    local slate = UE.FSlateColor()
    slate.SpecifiedColor = color
    widget:SetColorAndOpacity(slate)
  else
    widget:SetColorAndOpacity(color)
  end
end

local function SetForegroundColor(widget, values)
  if nil == widget or type(widget.SetForegroundColor) ~= "function" then
    return
  end
  local color = Color(values)
  if nil ~= UE and nil ~= UE.FSlateColor then
    local slate = UE.FSlateColor()
    slate.SpecifiedColor = color
    widget:SetForegroundColor(slate)
  else
    widget:SetForegroundColor(color)
  end
end

local function SetSurface(widget, values)
  if nil == widget then
    return
  end
  local color = Color(values)
  if type(widget.SetBackgroundColor) == "function" then
    widget:SetBackgroundColor(color)
  elseif "function" == type(widget.SetBrushColor) then
    widget:SetBrushColor(color)
  elseif "function" == type(widget.SetColorAndOpacity) then
    widget:SetColorAndOpacity(color)
  end
end

function Roles.ApplySurface(widget, values)
  SetSurface(widget, values)
end

local function SetVisibility(widget, visibility)
  if nil ~= widget and type(widget.SetVisibility) == "function" then
    widget:SetVisibility(visibility)
  end
end

local function SetEnabled(widget, enabled)
  if nil ~= widget and type(widget.SetIsEnabled) == "function" then
    widget:SetIsEnabled(true == enabled)
  end
end

local function ApplyTextLayout(widget)
  if nil == widget then
    return
  end
  if type(widget.SetAutoWrapText) == "function" then
    pcall(widget.SetAutoWrapText, widget, true)
  end
  if "function" == type(widget.SetTextOverflowPolicy) and nil ~= UE and nil ~= UE.ETextOverflowPolicy then
    local policy = UE.ETextOverflowPolicy.MultilineEllipsis or UE.ETextOverflowPolicy.Ellipsis
    if nil ~= policy then
      pcall(widget.SetTextOverflowPolicy, widget, policy)
    end
  end
  if "function" == type(widget.ForceLayoutPrepass) then
    pcall(widget.ForceLayoutPrepass, widget)
  end
end

local function Visibility(name)
  if UE ~= nil and nil ~= UE.ESlateVisibility then
    return UE.ESlateVisibility[name]
  end
  return name
end

local function SurfaceFor(role, state)
  state = string.lower(tostring(state or "normal"))
  if "disabled" == state then
    return Style.DisabledSurface
  end
  if "parameter" == role then
    if "pressed" == state then
      return Style.AccentSelected
    end
    if "hovered" == state then
      return Style.Accent
    end
    return Style.ParameterActionSurface
  end
  if "pressed" == state then
    return Style.AccentSelected
  end
  if "hovered" == state then
    return Style.ControlSurface
  end
  return Style.ActionSurface
end

local function TextFor(role, state)
  if string.lower(tostring(state or "normal")) == "disabled" then
    return Style.DisabledText
  end
  if "parameter" == role then
    return Style.ParameterActionText
  end
  return Style.ActionText
end

function Roles.ApplyNavigation(widget, selected, enabled)
  local button = widget and widget.Button_SelectNavigation or widget
  local image = widget and widget.Image_SelectedSurface or nil
  local text = widget and widget.Text_NavigationLabel or nil
  SetSurface(button, selected and Style.NavigationSelectedSurface or Style.Transparent)
  SetSurface(image, Style.NavigationSelectedSurface)
  SetVisibility(image, selected and Visibility("SelfHitTestInvisible") or Visibility("Collapsed"))
  SetTextColor(text, selected and Style.Text or Style.Muted)
  SetEnabled(button, false ~= enabled)
end

function Roles.ApplyTab(widget, selected, enabled)
  local button = widget and widget.Button_SelectTab or widget
  local image = widget and widget.Image_SelectedSurface or nil
  local text = widget and widget.Text_TabName or nil
  SetSurface(button, selected and Style.TabSelectedSurface or Style.Transparent)
  SetVisibility(image, selected and Visibility("SelfHitTestInvisible") or Visibility("Collapsed"))
  SetTextColor(text, selected and Style.SelectedText or Style.Muted)
  SetEnabled(button, false ~= enabled)
end

function Roles.ApplyText(widget, role, state)
  local normalizedRole = string.lower(tostring(role or "description"))
  local disabled = string.lower(tostring(state or "normal")) == "disabled"
  local color
  if disabled then
    color = Style.DisabledText
  elseif "title" == normalizedRole then
    color = Style.Text
  elseif "parameter" == normalizedRole then
    color = Style.ParameterActionText
  elseif "action" == normalizedRole then
    color = Style.ActionText
  else
    color = Style.Muted
  end
  SetTextColor(widget, color)
  SetEnabled(widget, not disabled)
  ApplyTextLayout(widget)
end

function Roles.ApplyButton(widget, role, state, visible)
  Visuals.ApplyFonts(widget)
  if false == visible then
    SetVisibility(widget, Visibility("Collapsed"))
    SetEnabled(widget, false)
    return
  end
  SetVisibility(widget, Visibility("Visible"))
  SetSurface(widget, SurfaceFor(role, state))
  SetEnabled(widget, string.lower(tostring(state or "normal")) ~= "disabled")
end

function Roles.ApplyCheckbox(widget, label, checked, declared, enabled)
  if not declared then
    SetVisibility(widget, Visibility("Collapsed"))
    SetVisibility(label, Visibility("Collapsed"))
    SetEnabled(widget, false)
    return
  end
  SetVisibility(widget, Visibility("Visible"))
  SetVisibility(label, Visibility("SelfHitTestInvisible"))
  SetEnabled(widget, false ~= enabled)
  SetForegroundColor(widget, checked and Style.Accent or Style.Muted)
  if type(widget.SetCheckedState) == "function" and UE ~= nil and nil ~= UE.ECheckBoxState then
    widget:SetCheckedState(checked and UE.ECheckBoxState.Checked or UE.ECheckBoxState.Unchecked)
  elseif "function" == type(widget.SetIsChecked) then
    widget:SetIsChecked(true == checked)
  end
  SetTextColor(label, checked and Style.Text or Style.Muted)
end

function Roles.ApplyCompactWindow(widget, enabled)
  local handles = {
    widget and widget.DragSurface_Title
  }
  for _, target in ipairs(handles) do
    SetEnabled(target, false ~= enabled)
  end
  for _, direction in ipairs({
    "Left",
    "Right",
    "Top",
    "Bottom",
    "TopLeft",
    "TopRight",
    "BottomLeft",
    "BottomRight"
  }) do
    SetEnabled(widget and widget["ResizeHandle_" .. direction], false ~= enabled)
  end
end

return Roles
