local Layout = {}
local ContainerSlots = {
  scrollbox = "UScrollBoxSlot",
  wrapbox = "UWrapBoxSlot",
  horizontalbox = "UHorizontalBoxSlot",
  verticalbox = "UVerticalBoxSlot",
  overlay = "UOverlaySlot",
  border = "UBorderSlot",
  sizebox = "USizeBoxSlot",
  button = "UButtonSlot"
}
local SingleChild = {
  button = true,
  border = true,
  sizebox = true
}

local function IsFinite(value)
  return type(value) == "number" and value == value and value > -math.huge and value < math.huge
end

function Layout.IsEnabled(context)
  return nil ~= context and 1 == context.LayoutVersion
end

function Layout.Begin(panelData, tabName)
  local context = {}
  for key, value in pairs(panelData) do
    context[key] = value
  end
  panelData.Resources = panelData.Resources or {}
  local resources = panelData.Resources
  if type(resources) ~= "table" then
    error("WidgetParser[$root]: Resources must be a table", 0)
  end
  resources.Widgets = resources.Widgets or {}
  resources.Handlers = resources.Handlers or {}
  if "table" ~= type(resources.Widgets) or "table" ~= type(resources.Handlers) then
    error("WidgetParser[$root]: resource lists must be tables", 0)
  end
  context.Resources = resources
  context.ParseName = tabName
  context.NodePaths = {}
  context.WidgetTypes = {}
  context.CreatedNodes = {}
  context.VisitedNodes = {}
  context.FirstWidget = #resources.Widgets + 1
  context.FirstHandler = #resources.Handlers + 1
  return context
end

function Layout.Fail(context, message)
  error("WidgetParser[" .. tostring(context.CurrentPath or "$root") .. "]: " .. message, 0)
end

function Layout.ValidateNode(node, context)
  context.CurrentPath = type(node) == "table" and (node.path or context.NodePaths[node]) or "$root"
  if type(node) ~= "table" or type(node.type) ~= "string" or "table" ~= type(node.params) then
    Layout.Fail(context, "node requires a type and params table")
  end
  local params = node.params
  if context.VisitedNodes[node] then
    Layout.Fail(context, "node is reused or cyclic")
  end
  context.VisitedNodes[node] = true
  if node.childs ~= nil and params.childs ~= nil and node.childs ~= params.childs then
    Layout.Fail(context, "childs and params.childs must reference the same table")
  end
  local children = node.childs or params.childs
  if nil ~= children and type(children) ~= "table" then
    Layout.Fail(context, "children must be a table")
  end
  if nil ~= children then
    local count = 0
    for key in pairs(children) do
      if type(key) ~= "number" or key < 1 or key > #children or 0 ~= key % 1 then
        Layout.Fail(context, "children must be a dense array")
      end
      count = count + 1
    end
    if count ~= #children then
      Layout.Fail(context, "children must be a dense array")
    end
  end
  if nil ~= children and ContainerSlots[node.type] == nil then
    Layout.Fail(context, "non-container node cannot have children")
  end
  if SingleChild[node.type] and children and #children > 1 then
    Layout.Fail(context, "single-child container received multiple children")
  end
  if nil ~= params.contents then
    Layout.Fail(context, "contents is not supported by LayoutVersion=1; declare child nodes")
  end
  if node.type == "scrollbox" and nil ~= params.orientation and params.orientation ~= "vertical" and params.orientation ~= "horizontal" then
    Layout.Fail(context, "orientation must be vertical or horizontal")
  end
  node.childs = children
  params.childs = children
end

function Layout.TrackWidget(widget, node, context)
  if nil == widget then
    Layout.Fail(context, "factory could not create " .. tostring(node.type))
  end
  context.Resources.Widgets[#context.Resources.Widgets + 1] = widget
  context.WidgetTypes[widget] = node.type
  context.CreatedNodes[#context.CreatedNodes + 1] = {Node = node, Widget = widget}
  node.widget = widget
end

function Layout.Rollback(context, failure)
  local failures = {}
  local retainedWidgets = {}
  local resources = context.Resources
  for index = #resources.Handlers, context.FirstHandler, -1 do
    local ok, message = pcall(_SP.DelegateEntry.UnRegisterCppMulticastDelegate, _SP.DelegateEntry, resources.Handlers[index])
    if ok then
      table.remove(resources.Handlers, index)
    else
      failures[#failures + 1] = tostring(message)
    end
  end
  for index = #resources.Widgets, context.FirstWidget, -1 do
    local widget = resources.Widgets[index]
    local ok, message = pcall(function()
      widget:RemoveFromParent()
      if widget.ClearChildren then
        widget:ClearChildren()
      end
    end)
    if ok then
      table.remove(resources.Widgets, index)
    else
      retainedWidgets[widget] = true
      failures[#failures + 1] = tostring(message)
    end
  end
  for _, entry in ipairs(context.CreatedNodes) do
    if not retainedWidgets[entry.Widget] and entry.Node.widget == entry.Widget then
      entry.Node.widget = nil
    end
  end
  local result = "WidgetParser[" .. tostring(context.CurrentPath or "$root") .. "]: " .. tostring(failure)
  if #failures > 0 then
    result = result .. "; cleanup failed: " .. table.concat(failures, "; ")
  end
  return result
end

local function Field(node, key, default)
  local value = node[key]
  if nil == value then
    value = node.params[key]
  end
  if nil == value then
    return default
  end
  return value
end

local function Alignment(value, horizontal, context)
  local names = horizontal and {
    left = "HAlign_Left",
    center = "HAlign_Center",
    right = "HAlign_Right",
    fill = "HAlign_Fill"
  } or {
    top = "VAlign_Top",
    center = "VAlign_Center",
    bottom = "VAlign_Bottom",
    fill = "VAlign_Fill"
  }
  local name = names[string.lower(tostring(value))]
  if nil == name then
    Layout.Fail(context, "invalid alignment " .. tostring(value))
  end
  local enum = horizontal and UE.EHorizontalAlignment or UE.EVerticalAlignment
  return enum[name]
end

function Layout.ApplySlot(slot, parentType, node, context)
  context.CurrentPath = node.path or context.NodePaths[node]
  local expected = ContainerSlots[parentType]
  if not (slot and expected and UE[expected]) or not slot:IsA(UE[expected]) then
    Layout.Fail(context, "expected " .. tostring(expected) .. " from " .. tostring(parentType))
  end
  slot:SetHorizontalAlignment(Alignment(Field(node, "alignment_h", "Fill"), true, context))
  slot:SetVerticalAlignment(Alignment(Field(node, "alignment_v", "Top"), false, context))
  local padding = UE.FMargin()
  padding.Left = Field(node, "padding_left", 0)
  padding.Right = Field(node, "padding_right", 0)
  padding.Top = Field(node, "padding_top", 0)
  padding.Bottom = Field(node, "padding_bottom", 0)
  if not (IsFinite(padding.Left) and IsFinite(padding.Right) and IsFinite(padding.Top)) or not IsFinite(padding.Bottom) then
    Layout.Fail(context, "padding must contain finite numbers")
  end
  slot:SetPadding(padding)
  local slotSize = Field(node, "slotsize")
  if nil ~= slotSize then
    if "horizontalbox" ~= parentType and "verticalbox" ~= parentType then
      Layout.Fail(context, "slotsize is only supported by horizontalbox/verticalbox")
    end
    local rule = string.lower(tostring(slotSize))
    if "auto" ~= rule and "fill" ~= rule then
      Layout.Fail(context, "slotsize must be Auto or Fill")
    end
    local size = UE.FSlateChildSize("fill" == rule and UE.ESlateSizeRule.Fill or UE.ESlateSizeRule.Automatic)
    size.Value = Field(node, "fillweight", 1)
    if not IsFinite(size.Value) or size.Value <= 0 then
      Layout.Fail(context, "fillweight must be finite and positive")
    end
    slot:SetSize(size)
  end
end

local function Color(value)
  if type(value) == "string" then
    return _SP.UIUtil.HexToFLinearColor(value)
  end
  if type(value) == "table" then
    return UE.FLinearColor(value.R or value[1] or 0, value.G or value[2] or 0, value.B or value[3] or 0, value.A or value[4] or 1)
  end
  return value
end

local function SlateColor(value)
  local color = UE.FSlateColor()
  color.SpecifiedColor = Color(value)
  return color
end

function Layout.ApplyStyle(widget, node, context)
  context.CurrentPath = node.path or context.NodePaths[node]
  local params, widgetType = node.params, node.type
  if params.visibility ~= nil then
    local names = {
      visible = "Visible",
      hidden = "Hidden",
      collapsed = "Collapsed",
      hittestinvisible = "HitTestInvisible",
      selfhittestinvisible = "SelfHitTestInvisible"
    }
    local name = names[string.lower(tostring(params.visibility))]
    if not name then
      Layout.Fail(context, "invalid visibility " .. tostring(params.visibility))
    end
    widget:SetVisibility(UE.ESlateVisibility[name])
  elseif ContainerSlots[widgetType] and "button" ~= widgetType then
    widget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
  if nil ~= params.enabled then
    if type(params.enabled) ~= "boolean" then
      Layout.Fail(context, "enabled must be boolean")
    end
    widget:SetIsEnabled(params.enabled)
  end
  if nil ~= params.opacity then
    if not IsFinite(params.opacity) or params.opacity < 0 or params.opacity > 1 then
      Layout.Fail(context, "opacity must be between zero and one")
    end
    widget:SetRenderOpacity(params.opacity)
  end
  if "sizebox" == widgetType then
    local setters = {
      width = "SetWidthOverride",
      height = "SetHeightOverride",
      minwidth = "SetMinDesiredWidth",
      minheight = "SetMinDesiredHeight",
      maxwidth = "SetMaxDesiredWidth",
      maxheight = "SetMaxDesiredHeight"
    }
    for key, setter in pairs(setters) do
      if nil ~= params[key] then
        if not IsFinite(params[key]) or params[key] < 0 then
          Layout.Fail(context, key .. " must be finite and nonnegative")
        end
        widget[setter](widget, params[key])
      end
    end
  elseif "border" == widgetType then
    if params.brush then
      widget:SetBrush(params.brush)
    end
    if params.backgroundcolor then
      widget:SetBrushColor(Color(params.backgroundcolor))
    end
    if params.contentcolor then
      widget:SetContentColorAndOpacity(Color(params.contentcolor))
    end
  elseif "text" == widgetType then
    local font = widget.Font
    if params.fontfamily then
      font.FontObject = params.fontfamily
    end
    if params.typeface then
      font.TypefaceFontName = params.typeface
    end
    if params.fontsize then
      font.Size = params.fontsize
    end
    widget:SetFont(font)
    if params.fontcolor then
      widget:SetColorAndOpacity(SlateColor(params.fontcolor))
    end
  elseif "richtext" == widgetType then
    local style = widget.DefaultTextStyleOverride
    if params.fontfamily then
      style.Font.FontObject = params.fontfamily
    end
    if params.typeface then
      style.Font.TypefaceFontName = params.typeface
    end
    if params.fontcolor then
      style.ColorAndOpacity = SlateColor(params.fontcolor)
    end
    widget:SetDefaultTextStyle(style)
  elseif "button" == widgetType then
    if params.buttonstyle then
      widget:SetStyle(params.buttonstyle)
    end
    if params.buttoncolors then
      local style = widget.WidgetStyle
      for key, field in pairs({
        normal = "Normal",
        hovered = "Hovered",
        pressed = "Pressed",
        disabled = "Disabled"
      }) do
        if nil ~= params.buttoncolors[key] then
          style[field].TintColor = SlateColor(params.buttoncolors[key])
        end
      end
      widget:SetStyle(style)
    end
  elseif "wrapbox" == widgetType then
    if nil ~= params.wrapsize then
      if not IsFinite(params.wrapsize) or params.wrapsize < 0 then
        Layout.Fail(context, "wrapsize must be finite and nonnegative")
      end
      widget.WrapSize = params.wrapsize
    end
    if nil ~= params.explicitwrapsize then
      if "boolean" ~= type(params.explicitwrapsize) then
        Layout.Fail(context, "explicitwrapsize must be boolean")
      end
      widget.bExplicitWrapSize = params.explicitwrapsize
    end
  end
  if ("text" == widgetType or "richtext" == widgetType) and nil ~= params.justification then
    local names = {
      left = "Left",
      center = "Center",
      right = "Right"
    }
    local name = names[string.lower(tostring(params.justification))]
    if not name then
      Layout.Fail(context, "invalid text justification")
    end
    widget:SetJustification(UE.ETextJustify[name])
  end
end

function Layout.RootNode(tab, context)
  local rootType = context.RootType or "scrollbox"
  if not ContainerSlots[rootType] or "button" == rootType then
    Layout.Fail(context, "invalid RootType " .. tostring(rootType))
  end
  if context.ContentWidgetClass then
    Layout.Fail(context, "ContentWidgetClass is only supported by the legacy layout")
  end
  local params = {}
  for key, value in pairs(context.RootParams or {}) do
    params[key] = value
  end
  params.childs = tab.content or {}
  if "scrollbox" == rootType then
    params.orientation = params.orientation or tab.contenttype or "vertical"
    params.thickness = params.thickness or {30, 10}
  end
  return {
    type = rootType,
    params = params,
    childs = params.childs,
    path = "$root"
  }
end

return Layout
