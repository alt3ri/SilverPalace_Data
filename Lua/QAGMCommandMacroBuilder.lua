local Projection = require("Module/CommonSubModule/SubModule_QAGM/QAGMMacroProjection")
local Tree = require("Module/CommonSubModule/SubModule_QAGM/QAGMMacroTree")
local MacroStyle = require("Module/CommonSubModule/SubModule_QAGM/QAGMMacroStyle")
local Builder = {}

local function IsMobilePlatform()
  local cppUtil = _SP and _SP.CPPUtil
  if nil == cppUtil or type(cppUtil.IsMobilePlatform) ~= "function" then
    return false
  end
  local ok, mobile = pcall(cppUtil.IsMobilePlatform)
  return ok and true == mobile
end

local MOBILE = IsMobilePlatform()
local BUTTON_SCALE = MOBILE and 1.2 or 1
local COMPACT_BUTTON_SCALE = MOBILE and 1.5 or 1
local BUTTON_GAP_SCALE = MOBILE and 1.2 or 1
local COMPACT_BUTTON_GAP_SCALE = MOBILE and 2 or 1

local function ButtonValue(value, scale)
  return (tonumber(value) or 0) * (scale or 1)
end

local function TrimText(value)
  if type(value) ~= "string" then
    return ""
  end
  return value:gsub("^%s+", ""):gsub("%s+$", "")
end

local function RuntimeFieldName(value)
  return tostring(value):gsub("^%s+", ""):gsub("%s+$", ""):lower()
end

local function Declaration(value, seen, omit)
  if type(value) ~= "table" then
    return value
  end
  seen = seen or {}
  if seen[value] then
    return seen[value]
  end
  local copy = {}
  seen[value] = copy
  for key, child in pairs(value) do
    local lower = RuntimeFieldName(key)
    if (not omit or true ~= omit[lower]) and "gmid" ~= lower and "widgetid" ~= lower and "actionid" ~= lower and "generation" ~= lower then
      copy[key] = Declaration(child, seen)
    end
  end
  return copy
end

local function Add(builder, method, payload)
  payload.Builder = builder
  local result
  if "AddBox" == method then
    result = require("Module/CommonSubModule/SubModule_QAGM/QAGMMacroFacade"):AddOrEditBox(payload)
  elseif "AddText" == method then
    result = require("Module/CommonSubModule/SubModule_QAGM/QAGMMacroFacade"):AddOrEditText(payload)
  elseif "AddButton" == method then
    result = require("Module/CommonSubModule/SubModule_QAGM/QAGMMacroFacade"):AddButton(payload)
  elseif "AddComboBox" == method then
    result = require("Module/CommonSubModule/SubModule_QAGM/QAGMMacroFacade"):AddOrEditComboBox(payload)
  elseif "AddCheckBox" == method then
    result = require("Module/CommonSubModule/SubModule_QAGM/QAGMMacroFacade"):AddCheckBox(payload)
  end
  if nil == result or result.Accepted ~= true then
    error(result and result.Message or method .. " rejected")
  end
end

local function SearchDeclaration(source)
  source = source or {}
  local command = {
    Key = source.Key,
    Id = source.Id,
    CommandId = source.CommandId,
    ProfileKey = source.ProfileKey,
    DisplayName = source.DisplayName,
    Name = source.Name,
    Description = source.Description,
    ParameterButtonText = source.ParameterButtonText,
    ParameterSpecs = source.ParameterSpecs,
    Minimap = source.Minimap,
    Enabled = source.Enabled,
    Trigger = source.Trigger and Declaration(source.Trigger),
    trigger = source.trigger and Declaration(source.trigger),
    Continuous = source.Continuous and Declaration(source.Continuous),
    continuous = source.continuous and Declaration(source.continuous)
  }
  local buttons = source.DeclaredButtons or source.Buttons or {}
  command.Buttons = {}
  for index = 1, math.min(#buttons, 3) do
    local action = buttons[index]
    if type(action) == "table" then
      command.Buttons[index] = {
        ActionPath = action.ActionPath or action.actionPath,
        Action = action.Action,
        Text = action.Text,
        Primary = action.Primary == true,
        Visible = action.Visible,
        visible = action.visible,
        Enabled = action.Enabled,
        DeclaredSlot = action.DeclaredSlot
      }
    end
  end
  command.DeclaredButtons = command.Buttons
  command._qagmLightweight = true
  return command
end

local function PrepareCommand(original, definition)
  local state = definition.State
  local source = original
  if state and definition.SearchQuery ~= nil and type(state.ApplySearchItemState) == "function" then
    source = state:ApplySearchItemState(original)
  elseif state and "function" == type(state.ApplyItemState) then
    source = state:ApplyItemState(original)
  end
  local command = definition.SearchQuery ~= nil and SearchDeclaration(source) or Declaration(source, nil, type(source.DeclaredButtons) == "table" and {buttons = true} or nil)
  command.Buttons = command.DeclaredButtons or command.Buttons
  return command
end

local function AddCard(builder, rootPath, original, definition)
  local command = PrepareCommand(original, definition)
  local state = definition.State
  local style = MacroStyle.Resolve(definition.Style)
  local compact = definition.Mode == "compact"
  local buttonScale = compact and COMPACT_BUTTON_SCALE or BUTTON_SCALE
  local buttonGapScale = compact and COMPACT_BUTTON_GAP_SCALE or BUTTON_GAP_SCALE
  local commandKey = command.Key or command.Id
  if nil == commandKey then
    error("QAGM command requires Key")
  end
  local path = rootPath .. "/gm/" .. tostring(commandKey)
  if state and type(state.ApplyItemState) ~= "function" and "function" ~= type(state.ApplySearchItemState) then
    if "function" == type(state.GetCommandButtons) then
      command.Buttons = Declaration(state:GetCommandButtons(original))
    end
    if type(command.Continuous) == "table" and "function" == type(state.GetContinuousChecked) then
      command.Continuous.defaultChecked = state:GetContinuousChecked(original.GmId or commandKey) == true
    end
  end
  local actionGmKey = command.ProfileKey or commandKey
  local hasParameterData = #(command.ParameterSpecs or {}) > 0 or true == command.Minimap
  local declaredParameterText = TrimText(command.ParameterButtonText)
  local parameterButtonText = "" ~= declaredParameterText and declaredParameterText or "Params"
  Add(builder, "AddBox", {
    Path = path,
    ParentPath = rootPath,
    BoxType = "qagmcard",
    Params = {
      command = command,
      actionGmKey = actionGmKey,
      width = definition.CardWidth,
      height = definition.PageHeight,
      minheight = style.CardMinHeight,
      backgroundcolor = style.CardSurface,
      bodypadding = style.BodyPadding,
      mainbuttoncolors = style.MainButtonColors
    }
  })
  Add(builder, "AddText", {
    Path = path .. "/name",
    ParentPath = path,
    Text = command.DisplayName,
    Params = {
      role = "name",
      wraptext = true,
      fontsize = style.NameFontSize,
      fontcolor = style.Text
    }
  })
  if nil ~= definition.SearchQuery or nil ~= command.Description and "" ~= command.Description then
    Add(builder, "AddText", {
      Path = path .. "/description",
      ParentPath = path,
      Text = command.Description,
      Params = {
        role = "description",
        wraptext = true,
        fontsize = style.DescriptionFontSize,
        fontcolor = style.MutedText
      }
    })
  end
  local trigger = command.Trigger or command.trigger
  local triggerArea = path .. "/trigger-area"
  local hasTrigger = type(trigger) == "table"
  local checkbox = hasTrigger and trigger or command.Continuous or command.continuous
  if nil ~= definition.SearchQuery or type(checkbox) == "table" and checkbox.Visible ~= false and false ~= checkbox.visible then
    local declared = nil == definition.SearchQuery and type(checkbox) == "table" and checkbox.Visible ~= false and false ~= checkbox.visible
    Add(builder, "AddBox", {
      Path = triggerArea,
      ParentPath = path,
      BoxType = "horizontalbox",
      Params = {
        role = "trigger_area"
      }
    })
    Add(builder, "AddCheckBox", {
      Path = path .. "/continuous",
      ParentPath = triggerArea,
      Text = declared and (hasTrigger and trigger.DisplayName or checkbox.DisplayName or checkbox.Text or checkbox.text or "\230\140\129\231\187\173\230\137\167\232\161\140") or "",
      Value = declared and checkbox.defaultChecked == true or false,
      Event = hasTrigger and "trigger_changed" or "continuous_changed",
      AlignmentV = "Center",
      PaddingRight = ButtonValue(8, buttonGapScale),
      Params = {
        role = "continuous",
        fontsize = ButtonValue(style.TriggerFontSize, buttonScale),
        declared = declared,
        enabled = declared,
        visibility = declared and "visible" or "collapsed"
      }
    })
  end
  if nil ~= definition.SearchQuery or hasParameterData and "" ~= declaredParameterText then
    Add(builder, "AddButton", {
      Path = path .. "/parameters",
      ParentPath = path,
      Text = parameterButtonText,
      Event = "edit_parameters",
      ActionPath = "edit_parameters",
      PaddingRight = ButtonValue(12, buttonGapScale),
      Params = {
        role = "parameters",
        actionGmKey = actionGmKey,
        visibility = hasParameterData and (nil ~= definition.SearchQuery or "" ~= declaredParameterText) and "visible" or "collapsed",
        enabled = hasParameterData,
        buttoncolors = style.ParameterButtonColors,
        labelparams = {
          fontsize = ButtonValue(style.ActionFontSize, buttonScale),
          fontcolor = style.Text,
          padding_left = ButtonValue(16, buttonScale),
          padding_right = ButtonValue(16, buttonScale),
          padding_top = ButtonValue(10, buttonScale),
          padding_bottom = ButtonValue(10, buttonScale)
        }
      }
    })
  end
  for index, spec in ipairs(command.ParameterSpecs or {}) do
    if nil == definition.SearchQuery and true == spec.InlineCard and spec.Type == "Enum" then
      local labels, values = {}, {}
      for _, option in ipairs(spec.Options or {}) do
        if type(option) == "table" then
          values[#values + 1] = option.Value
          labels[#labels + 1] = option.Label or tostring(option.Value)
        else
          values[#values + 1] = option
          labels[#labels + 1] = tostring(option)
        end
      end
      local selected = command.InlineValues and command.InlineValues[spec.Name]
      if nil == selected then
        selected = spec.Default
      end
      Add(builder, "AddComboBox", {
        Path = path .. "/inline/" .. tostring(index),
        ParentPath = path,
        Elements = labels,
        Options = spec.Options,
        Value = selected,
        GM = false,
        Event = "inline_parameter_changed",
        Params = {
          role = "inline_parameter",
          parameterName = spec.Name,
          parameterType = spec.Type,
          actionGmKey = actionGmKey,
          label = spec.DisplayName,
          fontsize = ButtonValue(style.ActionFontSize, buttonScale),
          fontcolor = style.Text,
          padding_right = ButtonValue(12, buttonGapScale)
        }
      })
    end
  end
  local actionCount = nil ~= definition.SearchQuery and 3 or math.min(#(command.Buttons or {}), 3)
  for index = 1, actionCount do
    local action = command.Buttons[index]
    local actionPath = action and (action.ActionPath or action.actionPath) or nil
    if nil ~= definition.SearchQuery and (type(actionPath) ~= "string" or "" == actionPath) then
      actionPath = "__qagm_search_slot_" .. tostring(index)
    end
    if type(actionPath) ~= "string" or "" == actionPath then
      error("QAGM action requires ActionPath")
    end
    local visible = nil ~= action and action.Visible ~= false and false ~= action.visible
    Add(builder, "AddButton", {
      Path = path .. "/action/" .. actionPath,
      ParentPath = path,
      Text = action and action.Text or "",
      Event = "custom_action",
      ActionPath = actionPath,
      PaddingRight = ButtonValue(12, buttonGapScale),
      Params = {
        role = "custom_action",
        slot = index,
        declaredSlot = action and (action.DeclaredSlot or index) or index,
        actionGmKey = actionGmKey,
        enabled = visible and false ~= action.Enabled,
        visibility = visible and "visible" or "collapsed",
        buttoncolors = style.ActionButtonColors,
        labelparams = {
          fontsize = ButtonValue(style.ActionFontSize, buttonScale),
          fontcolor = {
            R = 0.025,
            G = 0.035,
            B = 0.05,
            A = 1
          },
          padding_left = ButtonValue(16, buttonScale),
          padding_right = ButtonValue(16, buttonScale),
          padding_top = ButtonValue(10, buttonScale),
          padding_bottom = ButtonValue(10, buttonScale)
        }
      }
    })
  end
end

local function HasDescription(command)
  return command.Description ~= nil and command.Description ~= ""
end

local function HasTrigger(command)
  local trigger = command.Trigger or command.trigger
  local checkbox = trigger or command.Continuous or command.continuous
  return type(checkbox) == "table" and checkbox.Visible ~= false and false ~= checkbox.visible
end

local function HasParameterButton(command)
  return (#(command.ParameterSpecs or {}) > 0 or command.Minimap == true) and TrimText(command.ParameterButtonText) ~= ""
end

local function HasParameterData(command)
  return #(command.ParameterSpecs or {}) > 0 or command.Minimap == true
end

local function CardShapeFromCommand(command, definition)
  if definition.SearchQuery ~= nil then
    return {
      Description = true,
      Trigger = true,
      Parameters = true,
      Inline = 0,
      InlineSignature = "",
      Actions = 3
    }
  end
  local inline = 0
  local inlineSignature = {}
  for _, spec in ipairs(command.ParameterSpecs or {}) do
    if true == spec.InlineCard and spec.Type == "Enum" then
      inline = inline + 1
      inlineSignature[#inlineSignature + 1] = tostring(spec.Name or "") .. ":" .. tostring(spec.Type or "")
    end
  end
  return {
    Description = HasDescription(command),
    Trigger = HasTrigger(command),
    Parameters = HasParameterButton(command),
    Inline = inline,
    InlineSignature = table.concat(inlineSignature, "\n"),
    Actions = math.min(#(command.DeclaredButtons or command.Buttons or {}), 3)
  }
end

local function CardShape(node)
  local result = {
    Description = false,
    Trigger = false,
    Parameters = false,
    Inline = 0,
    InlineSignature = {},
    Actions = 0
  }
  Tree.Visit(node and node.childs, function(child)
    local role = child.params and child.params.role
    if "description" == role then
      result.Description = true
    elseif "continuous" == role then
      result.Trigger = true
    elseif "parameters" == role then
      result.Parameters = true
    elseif "inline_parameter" == role then
      result.Inline = result.Inline + 1
      result.InlineSignature[#result.InlineSignature + 1] = tostring(child.params and child.params.parameterName or "") .. ":" .. tostring(child.params and child.params.parameterType or "Enum")
    elseif "custom_action" == role then
      result.Actions = result.Actions + 1
    end
  end)
  result.InlineSignature = table.concat(result.InlineSignature, "\n")
  return result
end

local function SameShape(left, right)
  return left.Description == right.Description and left.Trigger == right.Trigger and left.Parameters == right.Parameters and left.Inline == right.Inline and left.InlineSignature == right.InlineSignature and left.Actions == right.Actions
end

local function SetVisibility(widget, visible)
  if nil == widget or type(widget.SetVisibility) ~= "function" then
    return
  end
  widget:SetVisibility(visible and UE.ESlateVisibility.Visible or UE.ESlateVisibility.Collapsed)
end

local function SetEnabled(widget, enabled)
  if nil ~= widget and type(widget.SetIsEnabled) == "function" then
    widget:SetIsEnabled(false ~= enabled)
  end
end

local function SetNodeText(node, value, visible)
  if nil == node then
    return
  end
  node.params = node.params or {}
  node.params.context = tostring(value or "")
  if nil ~= node.widget and type(node.widget.SetText) == "function" then
    node.widget:SetText(node.params.context)
  end
  if nil ~= visible then
    SetVisibility(node.widget, visible)
  end
end

local function SetCheckboxText(node, value)
  node.params = node.params or {}
  node.params.context = tostring(value or "")
  local widget = node.widget
  local label = widget and (widget.TextBlock_RecentCommand or widget.Text_RecentCommand)
  if nil ~= label and type(label.SetText) == "function" then
    label:SetText(node.params.context)
  end
end

local function SetComboData(node, command)
  if nil == node or nil == node.params or node.params.role ~= "inline_parameter" then
    return
  end
  local name = node.params.parameterName
  local selected
  for _, spec in ipairs(command.ParameterSpecs or {}) do
    if spec.Name == name then
      local labels, values = {}, {}
      for _, option in ipairs(spec.Options or {}) do
        if type(option) == "table" then
          values[#values + 1] = option.Value
          labels[#labels + 1] = option.Label or tostring(option.Value)
        else
          values[#values + 1] = option
          labels[#labels + 1] = tostring(option)
        end
      end
      node.params.elements, node.params.optionvalues = labels, values
      selected = command.InlineValues and command.InlineValues[name]
      if nil == selected then
        selected = spec.Default
      end
      local combo = node.type == "gmcombobox" and node.widget and node.widget.ComboBox or node.widget
      if nil ~= combo and type(combo.ClearOptions) == "function" then
        combo:ClearOptions()
        for _, label in ipairs(labels) do
          combo:AddOption(label)
        end
        if nil ~= selected and "function" == type(combo.SetSelectedOption) then
          combo:SetSelectedOption(tostring(selected))
        end
      end
      node.params.value = selected
      break
    end
  end
end

local function RebindCard(card, command, definition)
  local commandKey = command.Key or command.Id
  if nil == commandKey then
    return false
  end
  card.params = card.params or {}
  card.params.command = command
  card.params.gmKey, card.params.actionGmKey = commandKey, command.ProfileKey or commandKey
  local declaredButtons = command.DeclaredButtons or command.Buttons or {}
  Tree.Visit(card.childs, function(node)
    node.params = node.params or {}
    local role = node.params.role
    node.params.gmKey, node.params.actionGmKey = commandKey, command.ProfileKey or commandKey
    if "name" == role then
      SetNodeText(node, command.DisplayName, true)
    elseif "description" == role then
      SetNodeText(node, command.Description, HasDescription(command))
    elseif "continuous" == role then
      local declaration = command.Trigger or command.trigger or command.Continuous or command.continuous
      node.params.event = type(command.Trigger or command.trigger) == "table" and "trigger_changed" or "continuous_changed"
      local declared = type(declaration) == "table" and declaration.Visible ~= false and false ~= declaration.visible
      local checked = declared and declaration.defaultChecked == true or false
      SetCheckboxText(node, type(declaration) == "table" and (declaration.DisplayName or declaration.Text or declaration.text or "\230\140\129\231\187\173\230\137\167\232\161\140") or "")
      node.params.value = checked
      SetVisibility(node.widget, declared)
      if node.widget ~= nil and type(node.widget.SetIsChecked) == "function" then
        node.widget:SetIsChecked(checked)
      end
      SetEnabled(node.widget, declared)
    elseif "parameters" == role then
      local declared = HasParameterButton(command)
      if nil ~= definition.SearchQuery then
        declared = HasParameterData(command)
      end
      local parameterText = type(command.ParameterButtonText) == "string" and command.ParameterButtonText:gsub("^%s+", ""):gsub("%s+$", "") or ""
      if "" == parameterText then
        parameterText = "Params"
      end
      node.params.visibility = declared and "visible" or "collapsed"
      SetVisibility(node.widget, declared)
      SetEnabled(node.widget, declared)
      Tree.Visit(node.childs, function(child)
        if child.type == "text" or child.type == "richtext" then
          SetNodeText(child, parameterText, declared)
        end
      end)
    elseif "custom_action" == role then
      local slot = tonumber(node.params.slot)
      local action = slot and declaredButtons[slot] or nil
      local actionPath = action and (action.ActionPath or action.actionPath) or nil
      if "string" ~= type(actionPath) or "" == actionPath then
        actionPath = nil ~= definition.SearchQuery and "__qagm_search_slot_" .. tostring(slot or 0) or "__qagm_hidden_action_slot_" .. tostring(slot or 0)
      end
      local visible = nil ~= action and action.Visible ~= false and false ~= action.visible
      node.actionPath = actionPath
      node.params.actionGmKey = command.ProfileKey or commandKey
      node.params.enabled = nil ~= action and false ~= action.Enabled
      node.params.visibility = visible and "visible" or "collapsed"
      SetVisibility(node.widget, visible)
      SetEnabled(node.widget, node.params.enabled)
      Tree.Visit(node.childs, function(child)
        if child.type == "text" or child.type == "richtext" then
          SetNodeText(child, action and action.Text or "", visible)
        end
      end)
    elseif "execute" == role then
      node.params.enabled = false ~= command.Enabled
      SetEnabled(node.widget, node.params.enabled)
    elseif "inline_parameter" == role then
      SetComboData(node, command)
    end
  end)
  SetVisibility(card.widget, true)
  return true
end

local function HideCard(card)
  card.params = card.params or {}
  card.params.command, card.params.gmKey, card.params.actionGmKey = nil, nil, nil
  Tree.Visit(card.childs, function(node)
    node.params = node.params or {}
    node.params.gmKey, node.params.actionGmKey = nil, nil
  end)
  SetVisibility(card.widget, false)
end

function Builder.RebindTab(registration, commands, definition)
  commands = commands or {}
  local entry = registration and registration.Entry
  local runtimeNodes = entry and entry.RuntimeLayout and entry.RuntimeLayout.content or entry and entry.nodes
  if nil == entry or type(runtimeNodes) ~= "table" or entry.IsGroup == true then
    return nil, "QAGM card pool requires a single mounted entry"
  end
  local cards = {}
  Tree.Visit(runtimeNodes, function(node)
    if node.params and node.params.qagmCard then
      cards[#cards + 1] = node
    end
  end)
  if #commands > #cards then
    return nil, "QAGM card pool capacity exhausted"
  end
  local prepared = {}
  for index, original in ipairs(commands or {}) do
    local command = PrepareCommand(original, definition)
    if not SameShape(CardShape(cards[index]), CardShapeFromCommand(command, definition)) then
      return nil, "QAGM card pool shape changed"
    end
    prepared[index] = command
  end
  for index, card in ipairs(cards) do
    if nil ~= prepared[index] then
      RebindCard(card, prepared[index], definition)
    else
      HideCard(card)
    end
  end
  local templateNodes = entry.layout and entry.layout.content
  if nil ~= templateNodes then
    local templateCards = {}
    Tree.Visit(templateNodes, function(node)
      if node.params and node.params.qagmCard then
        templateCards[#templateCards + 1] = node
      end
    end)
    for index, card in ipairs(templateCards) do
      if nil ~= prepared[index] then
        RebindCard(card, prepared[index], definition)
      else
        HideCard(card)
      end
    end
  end
  entry.UpdateNodeIndex, entry.UpdateEntriesByCommand = nil, nil
  entry.context = entry.context or {}
  entry.context.ProjectedItems = {}
  for index, card in ipairs(cards) do
    if nil ~= prepared[index] then
      local item, failure = Projection.BuildCard(card)
      if nil == item then
        return nil, failure
      end
      item.MacroOwnerId, item.MacroGmId = entry.ownerId, entry.gmId
      item.MacroGeneration, item.MacroCardWidgetId = entry.generation, card.widgetId
      entry.context.ProjectedItems[#entry.context.ProjectedItems + 1] = item
    end
  end
  entry.context.SearchQuery = definition.SearchQuery
  return entry.context.ProjectedItems
end

function Builder.RegisterTab(definition)
  if type(definition) ~= "table" or definition.Registry == nil then
    return nil, "QAGM macro definition requires Registry"
  end
  local context = {}
  for key, value in pairs(definition.Context or {}) do
    context[key] = value
  end
  context.ProjectedItems = definition.Commands or {}
  context.SearchQuery = definition.SearchQuery
  if nil == context.EventRouter and definition.State and type(definition.State.DispatchEvent) == "function" then
    function context.EventRouter(event, payload, registeredContext)
      return definition.State:DispatchEvent(event, payload, registeredContext)
    end
  end
  local macro, beginError = require("Module/CommonSubModule/SubModule_QAGM/QAGMMacroFacade"):Begin({
    SchemaVersion = 1,
    OwnerId = definition.OwnerId,
    GmKey = definition.GmKey,
    CategoryKey = definition.CategoryKey,
    CategoryName = definition.CategoryName,
    TabKey = definition.TabKey,
    TabName = definition.TabName,
    Registry = definition.Registry,
    Context = context,
    ContentType = "vertical",
    RootType = "scrollbox",
    RootParams = {orientation = "vertical"}
  })
  if nil == macro then
    return nil, beginError and beginError.Message or "Unavailable: QAGM macros disabled"
  end
  local rootPath = definition.Mode == "compact" and "compact-list" or "command-grid"
  local ok, failure = pcall(function()
    Add(macro, "AddBox", {
      Path = rootPath,
      BoxType = definition.Mode == "compact" and "verticalbox" or "wrapbox",
      Params = {
        role = definition.Mode == "compact" and "compact_list" or "command_grid",
        innerx = 24,
        innery = 16
      }
    })
    for _, command in ipairs(definition.Commands or {}) do
      AddCard(macro, rootPath, command, definition)
      if type(definition.Yield) == "function" then
        definition.Yield()
      end
    end
    if 0 == #(definition.Commands or {}) then
      local style = MacroStyle.Resolve(definition.Style)
      Add(macro, "AddText", {
        Path = rootPath .. "/empty",
        ParentPath = rootPath,
        Text = "\230\154\130\230\151\160\229\145\189\228\187\164",
        Params = {
          fontsize = style.DescriptionFontSize,
          fontcolor = style.MutedText
        }
      })
    end
    if definition.Mode == "compact" and definition.SearchQuery ~= nil and (definition.SearchPageCount or 1) > 1 then
      local pagePath = rootPath .. "/search-pages"
      local style = MacroStyle.Resolve(definition.Style)
      Add(macro, "AddBox", {
        Path = pagePath,
        ParentPath = rootPath,
        BoxType = "horizontalbox",
        Params = {
          role = "search_pages"
        }
      })
      if (definition.SearchPage or 1) > 1 then
        Add(macro, "AddButton", {
          Path = pagePath .. "/previous",
          ParentPath = pagePath,
          Text = "\228\184\138\228\184\128\233\161\181",
          Event = "search_page",
          ActionPath = "previous",
          Params = {
            role = "search_previous",
            buttoncolors = style.ActionButtonColors
          }
        })
      end
      Add(macro, "AddText", {
        Path = pagePath .. "/label",
        ParentPath = pagePath,
        Text = tostring(definition.SearchPage or 1) .. "/" .. tostring(definition.SearchPageCount),
        Params = {
          role = "search_page_label",
          fontsize = style.DescriptionFontSize,
          fontcolor = style.Text
        }
      })
      if (definition.SearchPage or 1) < definition.SearchPageCount then
        Add(macro, "AddButton", {
          Path = pagePath .. "/next",
          ParentPath = pagePath,
          Text = "\228\184\139\228\184\128\233\161\181",
          Event = "search_page",
          ActionPath = "next",
          Params = {
            role = "search_next",
            buttoncolors = style.ActionButtonColors
          }
        })
      end
    end
  end)
  if not ok then
    return nil, tostring(failure)
  end
  local committed = require("Module/CommonSubModule/SubModule_QAGM/QAGMMacroFacade"):Commit(macro)
  if nil == committed or committed.Accepted ~= true then
    return nil, committed and committed.Message or "QAGM macro commit failed"
  end
  local entry = committed.Entry or definition.Registry:Get(definition.OwnerId, definition.GmKey)
  local projection, projectionError = {}
  Tree.Visit(entry.nodes, function(node)
    if node.params.qagmCard then
      local item, failure = Projection.BuildCard(node)
      if nil == item then
        projectionError = failure
        return
      end
      item.MacroOwnerId, item.MacroGmId = entry.ownerId, entry.gmId
      item.MacroGeneration, item.MacroCardWidgetId = entry.generation, node.widgetId
      projection[#projection + 1] = item
      if type(definition.Yield) == "function" then
        definition.Yield()
      end
    end
  end)
  if projectionError then
    require("Module/CommonSubModule/SubModule_QAGM/QAGMMacroFacade"):Unregister(committed.RegistrationHandle)
    return nil, projectionError
  end
  entry.context.ProjectedItems = projection
  return {
    Handle = committed.RegistrationHandle,
    Projection = projection,
    GmKey = definition.GmKey,
    Generation = committed.Generation,
    Result = committed,
    Entry = entry,
    OwnerId = entry.ownerId,
    GmId = entry.gmId
  }
end

function Builder.Unregister(registration)
  local handle = registration and registration.Handle or registration
  return require("Module/CommonSubModule/SubModule_QAGM/QAGMMacroFacade"):Unregister(handle)
end

return Builder
