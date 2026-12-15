local Layout = require("Module/CommonSubModule/SubModule_WidgetParser/ModuleSystem/WidgetParserLayoutV1")
local Parser = {}
local Visuals = require("Module/CommonSubModule/SubModule_QAGM/QAGMVisuals")
local ComboOptions = require("Module/CommonSubModule/SubModule_QAGM/QAGMComboOptions")
local Support = require("Module/CommonSubModule/SubModule_QAGM/QAGMSupport")
local Containers = {
  scrollbox = true,
  wrapbox = true,
  horizontalbox = true,
  verticalbox = true,
  overlay = true,
  border = true,
  sizebox = true,
  qagmcard = true
}

local function NormalizeInputValue(value)
  return (tostring(value or ""):gsub("\r\n", "\n"):gsub("\r", "\n"))
end

local function Rollback(context, failure)
  local failures, retainedWidgets = {}, {}
  local resources = context.Resources
  for index = #resources.Handlers, context.FirstHandler, -1 do
    local ok, message = pcall(_SP.DelegateEntry.UnRegisterCppMulticastDelegate, _SP.DelegateEntry, resources.Handlers[index])
    if ok and false ~= message then
      table.remove(resources.Handlers, index)
    else
      failures[#failures + 1] = tostring(message)
    end
  end
  for index = #resources.Widgets, context.FirstWidget, -1 do
    local widget = resources.Widgets[index]
    local ok, message = pcall(function()
      if widget:RemoveFromParent() == false then
        return false
      end
      if widget.ClearChildren then
        return widget:ClearChildren()
      end
    end)
    if ok and false ~= message then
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

local function ApplySlot(slot, parentType, node, context)
  Layout.ApplySlot(slot, parentType, node, context)
  if "overlay" == parentType and node.params and node.params.role == "execute" and type(slot.SetZOrder) == "function" then
    slot:SetZOrder(-1)
  end
  local rule = node.slotsize or node.params.slotsize
  if nil ~= rule then
    local size = UE.FSlateChildSize()
    size.SizeRule = string.lower(rule) == "fill" and UE.ESlateSizeRule.Fill or UE.ESlateSizeRule.Automatic
    size.Value = node.fillweight or node.params.fillweight or 1
    slot:SetSize(size)
  end
end

local function InitializeButton(widget, params, context)
  if params.clickobject == nil or nil == params.clickcallback then
    return
  end
  local callback = params.clickcallback
  local callbackOwner = params.clickobject
  if nil ~= params.inputwidget then
    if type(callbackOwner) ~= "table" then
      callbackOwner = {callbackOwner}
    end
    
    function callback()
      local values = {}
      for _, input in ipairs(params.inputwidget) do
        if input.ComboBox ~= nil then
          if not Support.IsWidgetValid(input.ComboBox) then
            return
          end
          if nil ~= input.Params then
            local value, optionIndex = ComboOptions.ReadSelected(input.ComboBox, input.Params)
            if nil == optionIndex then
              return
            end
            if input.LegacyPipe and type(value) == "string" and value == input.Params.elements[optionIndex] then
              value = value:match("[^|]+")
            end
            values[#values + 1] = value
          else
            local selected = tostring(input.ComboBox:GetSelectedOption() or "")
            values[#values + 1] = selected:match("[^|]+")
          end
        elseif nil ~= input.EditableText_Para then
          if not Support.IsWidgetValid(input.EditableText_Para) then
            return
          end
          values[#values + 1] = input.EditableText_Para:GetText()
        end
      end
      for _, value in ipairs(params.extraparams or {}) do
        values[#values + 1] = value
      end
      return params.clickcallback(params.clickobject, table.unpack(values))
    end
  elseif params.buttonparamsnum ~= nil and 0 ~= params.buttonparamsnum then
    function callback()
      if context.ButtonFuncObject and context.GetParamsFunc then
        local values = context.GetParamsFunc(params.buttonparamsnum)
        
        return params.clickcallback(params.clickobject, table.unpack(values))
      end
    end
  end
  local handlers = context.Resources.Handlers
  handlers[#handlers + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(widget.OnClicked, callbackOwner, callback)
end

local function InitializeCheckbox(widget, params, context)
  local checkbox = widget and widget.CheckBox_RecentEntry
  local button = widget and widget.Button_RecentCommand
  if nil == checkbox or nil == button then
    return
  end
  if type(checkbox.SetVisibility) == "function" then
    checkbox:SetVisibility(UE.ESlateVisibility.HitTestInvisible)
  end
  local label = widget.TextBlock_RecentCommand
  if nil ~= label and type(label.SetVisibility) == "function" then
    label:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
  if nil == params.clickobject or nil == params.clickcallback then
    return
  end
  local handlers = context.Resources.Handlers
  handlers[#handlers + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(button.OnClicked, params.clickobject, function()
    if not Support.IsWidgetValid(checkbox) then
      return
    end
    local checked = not checkbox:IsChecked()
    checkbox:SetIsChecked(checked)
    return params.clickcallback(params.clickobject, checked)
  end)
end

local function InitializeCombo(combo, params, context, font)
  if params.optionvalues == nil then
    local labels, values, failure = ComboOptions.Normalize(params.options or params.elements or {})
    if nil == labels then
      Layout.Fail(context, failure)
    end
    params.elements, params.optionvalues = labels, values
  end
  params.alignment_v = params.alignment_v or "Fill"
  Visuals.Combo(combo, params, font)
  ComboOptions.Populate(combo, params)
  if params.clickobject and params.clickcallback then
    local handlers = context.Resources.Handlers
    handlers[#handlers + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(combo.OnSelectionChanged, params.clickobject, function()
      if params.comboUpdating or not Support.IsWidgetValid(combo) then
        return
      end
      local value, index = ComboOptions.ReadSelected(combo, params)
      if nil == index then
        return
      end
      params.value = value
      return params.clickcallback(params.clickobject, value, index)
    end)
  end
end

local function InitializeGMCombo(widget, params, parserSystem, context, font)
  Visuals.ApplyFonts(widget, font)
  local combo, edit = widget.ComboBox, widget.EditableText_Para
  InitializeCombo(combo, params, context, font)
  Visuals.SetTextFont(edit, params.fontsize or parserSystem.DefaultTextParam.FontSize, font)
  widget.SearchBox:SetVisibility(params.searchbox and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  if params.searchbox then
    edit:SetHintText("\230\144\156\231\180\162\233\128\137\233\161\185\229\144\141\231\167\176\230\136\150\229\128\188")
    local handlers = context.Resources.Handlers
    handlers[#handlers + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(edit.OnTextChanged, parserSystem, function()
      if not Support.IsWidgetValid(edit) or not Support.IsWidgetValid(combo) then
        return
      end
      ComboOptions.Populate(combo, params, edit:GetText())
    end)
  end
end

local function Build(parserSystem, node, context, textWidgets)
  Layout.ValidateNode(node, context)
  local font = context.QAGMFont
  local widget
  if Containers[node.type] then
    widget = parserSystem.CPPUIManager:CreateUWidgetByType(node.type)
    Layout.TrackWidget(widget, node, context)
    if node.type == "scrollbox" then
      local orientation = node.params.orientation == "horizontal" and UE.EOrientation.Orient_Horizontal or UE.EOrientation.Orient_Vertical
      widget:SetOrientation(orientation)
      local thickness = node.params.thickness
      if type(thickness) == "table" then
        local value = UE.FVector2D()
        value.X, value.Y = thickness[1] or 30, thickness[2] or 10
        widget:SetScrollbarThickness(value)
      end
    elseif node.type == "wrapbox" then
      local padding = UE.FVector2D()
      padding.X, padding.Y = node.params.innerx or 0, node.params.innery or 0
      widget:SetInnerSlotPadding(padding)
    end
  elseif node.type == "button" then
    widget = parserSystem.CPPUIManager:CreateUWidgetByType("button")
    Layout.TrackWidget(widget, node, context)
    InitializeButton(widget, node.params, context)
  elseif node.type == "gmcombobox" then
    widget = parserSystem.CPPUIManager:CreateUWidgetByType("gmcombobox")
    Layout.TrackWidget(widget, node, context)
    InitializeGMCombo(widget, node.params, parserSystem, context, font)
  elseif node.type == "input" and node.params.multiline ~= false then
    widget = parserSystem.CPPUIManager:CreateUWidgetByType("sizebox")
    Layout.TrackWidget(widget, node, context)
    local edit = UE.NewObject(UE.UMultiLineEditableTextBox, widget)
    if nil == edit then
      Layout.Fail(context, "could not create multiline input")
    end
    context.Resources.Widgets[#context.Resources.Widgets + 1] = edit
    widget:SetHeightOverride(node.params.height or 68)
    if node.params.width then
      widget:SetWidthOverride(node.params.width)
    end
    edit.AutoWrapText = false ~= node.params.wraptext
    edit:SetIsReadOnly(false)
    edit:SetHintText(tostring(node.params.hinttext or ""))
    edit:SetText(tostring(node.params.value or ""))
    local slot = widget:SetContent(edit)
    slot:SetHorizontalAlignment(UE.EHorizontalAlignment.HAlign_Fill)
    slot:SetVerticalAlignment(UE.EVerticalAlignment.VAlign_Fill)
    if node.params.onvaluechanged then
      local handlers = context.Resources.Handlers
      handlers[#handlers + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(edit.OnTextChanged, parserSystem, function()
        if not Support.IsWidgetValid(edit) then
          return
        end
        local value = NormalizeInputValue(edit:GetText())
        return node.params.onvaluechanged(value)
      end)
    end
  elseif node.type == "combobox" then
    widget = parserSystem.CPPUIManager:CreateUWidgetByType("combobox")
    Layout.TrackWidget(widget, node, context)
    InitializeCombo(widget, node.params, context, font)
  else
    local factoryNode = node
    if node.type == "input" and node.params.onvaluechanged then
      factoryNode = {}
      for key, value in pairs(node) do
        factoryNode[key] = value
      end
      factoryNode.params = {}
      for key, value in pairs(node.params) do
        factoryNode.params[key] = value
      end
      
      function factoryNode.params.onvaluechanged(value)
        local normalized = NormalizeInputValue(value)
        return node.params.onvaluechanged(normalized)
      end
    end
    widget = parserSystem:ParserContentWidget(factoryNode, context.Resources.Handlers, context, textWidgets)
    Layout.TrackWidget(widget, node, context)
    if node.type == "checkbox" then
      InitializeCheckbox(widget, node.params, context)
    end
  end
  for _, child in ipairs(node.childs or {}) do
    local childWidget = Build(parserSystem, child, context, textWidgets)
    if nil == childWidget then
      return nil
    end
    local slot = widget:AddChild(childWidget)
    ApplySlot(slot, node.type, child, context)
  end
  Layout.ApplyStyle(widget, node, context)
  Visuals.Apply(widget, node, font)
  return widget
end

function Parser.ParseContentBox(parser, tab, panelData)
  local context = Layout.Begin(panelData, type(tab) == "table" and tab.name)
  local textWidgets = {}
  local parserSystem = parser
  if nil ~= parserSystem and nil == parserSystem.CPPUIManager and type(parserSystem.GetSubModuleSystem) == "function" then
    parserSystem = parserSystem:GetSubModuleSystem("WidgetParserSystem")
  end
  local ok, content = pcall(function()
    if type(tab) ~= "table" then
      Layout.Fail(context, "tab must be a table")
    end
    if nil == parserSystem or nil == parserSystem.CPPUIManager then
      Layout.Fail(context, "CPPUIManager is nil")
    end
    context.QAGMFont = Visuals.Font()
    local root = Layout.RootNode(tab, context)
    
    local function Prepare(node)
      node.params = node.params or {}
      if node.type == "text" and node.params.richtext ~= false then
        node.type = "richtext"
      end
      node.params.fontfamily = node.params.fontfamily or context.QAGMFont
      node.params.typeface = node.params.typeface or "Default"
      for _, child in ipairs(node.childs or node.params.childs or {}) do
        Prepare(child)
      end
    end
    
    Prepare(root)
    return Build(parserSystem, root, context, textWidgets)
  end)
  if not ok or nil == content then
    error(Rollback(context, content or "layout build returned no widget"), 0)
  end
  return context.Resources.Handlers, textWidgets, content
end

return Parser
