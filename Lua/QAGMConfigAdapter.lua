local Support = require("Module/CommonSubModule/SubModule_QAGM/QAGMSupport")
local ParameterSchema = require("Global/GlobalSystem/AutomationSystem/QAGM/Core/QAGMParameterSchema")
local Adapter = {}
local Copy = Support.FrameworkCopyValue
local LoadCache = setmetatable({}, {__mode = "k"})

local function Fail(message)
  return nil, "QAGM Example Config: " .. tostring(message)
end

local function RequiredString(value, name)
  if type(value) ~= "string" or "" == value then
    return nil, name .. " is required"
  end
  return value
end

local function NormalizeContinuous(value, path)
  if nil == value then
    return nil
  end
  if type(value) ~= "table" then
    return Fail(path .. ".Continuous must be a table")
  end
  local label = value.DisplayName or value.displayName or value.Label or value.label
  if type(label) ~= "string" or nil == string.match(label, "%S") then
    return Fail(path .. ".Continuous.DisplayName is required")
  end
  local visible = value.visible
  if nil == visible then
    visible = value.Visible
  end
  if nil ~= visible and type(visible) ~= "boolean" then
    return Fail(path .. ".Continuous.visible must be boolean")
  end
  local continuous = Copy(value)
  continuous.DisplayName = label
  continuous.visible = false ~= visible
  continuous.defaultChecked = value.defaultChecked == true or true == value.default_checked
  return continuous
end

local function NormalizeButtons(value, path, parameterSpecs)
  if nil == value then
    return {}
  end
  if type(value) ~= "table" then
    return Fail(path .. ".Buttons must be a table")
  end
  if #value > 3 then
    return Fail(path .. ".Buttons may contain at most three entries")
  end
  local buttons = {}
  for index = 1, #value do
    local source = value[index]
    if type(source) ~= "table" then
      return Fail(path .. ".Buttons[" .. tostring(index) .. "] must be a table")
    end
    local text = source.Text or source.text
    local actionPath = source.ActionPath or source.actionPath or source.Path or source.path
    if type(text) ~= "string" or "" == text or type(actionPath) ~= "string" or "" == actionPath then
      return Fail(path .. ".Buttons[" .. tostring(index) .. "] requires Text and ActionPath")
    end
    local button = Copy(source)
    button.Text = text
    button.Action = source.Action or source.action
    button.ActionPath = actionPath
    button.Callback = source.Callback or source.callback
    if nil ~= button.Parameters then
      if "table" ~= type(button.Parameters) then
        return Fail(path .. ".Buttons[" .. tostring(index) .. "].Parameters must be a table")
      end
      local declaredSpecs = source.ParameterSpecs
      if nil == declaredSpecs then
        declaredSpecs = parameterSpecs
      end
      if type(declaredSpecs) ~= "table" then
        return Fail(path .. ".Buttons[" .. tostring(index) .. "].ParameterSpecs must be a table")
      end
      local specs = {}
      for _, parameter in ipairs(declaredSpecs) do
        if type(parameter) == "table" and parameter.Name then
          specs[parameter.Name] = parameter
        end
      end
      for name, parameterValue in pairs(button.Parameters) do
        local spec = specs[name]
        if nil == spec then
          return Fail(path .. ".Buttons[" .. tostring(index) .. "].Parameters contains unknown parameter: " .. tostring(name))
        end
        local _, valid = ParameterSchema.NormalizeValue(spec, parameterValue)
        if not valid then
          return Fail(path .. ".Buttons[" .. tostring(index) .. "].Parameters has invalid value: " .. tostring(name))
        end
      end
    end
    if ("string" ~= type(button.Action) or "" == button.Action) and type(button.Callback) ~= "function" then
      return Fail(path .. ".Buttons[" .. tostring(index) .. "] requires an Action")
    end
    buttons[index] = button
  end
  return buttons
end

local function NormalizeParameters(value, path)
  if nil == value then
    return {}
  end
  if type(value) ~= "table" then
    return Fail(path .. ".ParameterSpecs must be a table")
  end
  local parameters = {}
  local names = {}
  for index = 1, #value do
    local source = value[index]
    local name = type(source) == "table" and source.Name or nil
    local displayName = type(source) == "table" and (source.DisplayName or source.displayName) or nil
    if type(name) ~= "string" or "" == name or type(displayName) ~= "string" or "" == displayName then
      return Fail(path .. ".ParameterSpecs[" .. tostring(index) .. "] requires Name and DisplayName")
    end
    if names[name] then
      return Fail(path .. ".ParameterSpecs contains duplicate Name: " .. name)
    end
    names[name] = true
    local parameter = Copy(source)
    parameter.DisplayName = displayName
    parameter.Type = parameter.Type or parameter.type or "String"
    local typeAliases = {
      string = "String",
      integer = "Integer",
      number = "Number",
      boolean = "Boolean",
      enum = "Enum"
    }
    parameter.Type = typeAliases[string.lower(tostring(parameter.Type))] or parameter.Type
    parameter.Options = parameter.Options or parameter.options
    if "table" == type(parameter.Options) then
      local normalizedOptions = {}
      for optionIndex, option in ipairs(parameter.Options) do
        if type(option) == "table" then
          local optionValue = option.Value
          if nil == optionValue then
            optionValue = option.value
          end
          if nil == optionValue then
            optionValue = option.Id
          end
          if nil == optionValue then
            optionValue = option.id
          end
          local optionLabel = option.Label or option.label or option.DisplayName or option.displayName
          if nil == optionLabel then
            optionLabel = optionValue
          end
          normalizedOptions[optionIndex] = {Value = optionValue, Label = optionLabel}
        else
          normalizedOptions[optionIndex] = option
        end
      end
      parameter.Options = normalizedOptions
    end
    local schemaError = ParameterSchema.ValidateSpec(parameter)
    if nil ~= schemaError then
      return Fail(path .. ".ParameterSpecs[" .. tostring(index) .. "]: " .. schemaError)
    end
    parameters[index] = parameter
  end
  return parameters
end

local function NormalizeCommand(source, index)
  if type(source) ~= "table" then
    return Fail("command " .. tostring(index) .. " must be a table")
  end
  local names = {
    {
      "CategoryKey",
      source.CategoryKey
    },
    {
      "CategoryName",
      source.CategoryName
    },
    {
      "TabKey",
      source.TabKey
    },
    {
      "TabName",
      source.TabName
    },
    {
      "Key",
      source.Key
    },
    {
      "DisplayName",
      source.DisplayName
    },
    {
      "Description",
      source.Description
    }
  }
  for i = 1, #names do
    local value, errorMessage = RequiredString(names[i][2], names[i][1])
    if nil == value then
      return Fail(errorMessage)
    end
  end
  local parameters, parameterError = NormalizeParameters(source.ParameterSpecs, "command " .. tostring(source.Key))
  if nil == parameters then
    return nil, parameterError
  end
  local buttons, buttonError = NormalizeButtons(source.Buttons, "command " .. tostring(source.Key), parameters)
  if nil == buttons then
    return nil, buttonError
  end
  local continuous, continuousError = NormalizeContinuous(source.Continuous or source.continuous, "command " .. tostring(source.Key))
  if nil == continuous and nil ~= continuousError then
    return nil, continuousError
  end
  local command = Copy(source)
  command.ParameterSpecs = parameters
  command.Buttons = buttons
  command.Continuous = continuous
  command.continuous = nil
  return command
end

local function AddCategory(categories, byKey, command)
  local category = byKey[command.CategoryKey]
  if nil == category then
    local order = tonumber(command.CategoryOrder)
    local previous = categories[#categories]
    if nil == order or order < 1 or nil ~= previous and order <= previous.Order then
      return Fail("category order drift at " .. command.CategoryKey)
    end
    category = {
      Key = command.CategoryKey,
      DisplayName = command.CategoryName,
      Order = order,
      Tabs = {},
      TabByKey = {}
    }
    categories[#categories + 1] = category
    byKey[category.Key] = category
  elseif category.DisplayName ~= command.CategoryName or tonumber(command.CategoryOrder) ~= category.Order then
    return Fail("category declaration changed: " .. command.CategoryKey)
  end
  return category
end

local function AddTab(category, command)
  local tab = category.TabByKey[command.TabKey]
  if nil == tab then
    local order = tonumber(command.TabOrder)
    local previous = category.Tabs[#category.Tabs]
    if nil == order or order < 1 or nil ~= previous and order <= previous.Order then
      return Fail("tab order drift at " .. command.TabKey)
    end
    tab = {
      Key = command.TabKey,
      DisplayName = command.TabName,
      Order = order,
      Commands = {}
    }
    category.Tabs[#category.Tabs + 1] = tab
    category.TabByKey[tab.Key] = tab
  elseif tab.DisplayName ~= command.TabName or tonumber(command.TabOrder) ~= tab.Order then
    return Fail("tab declaration changed: " .. command.TabKey)
  end
  return tab
end

function Adapter.NormalizeCatalog(catalog)
  if type(catalog) ~= "table" or catalog.Success ~= true then
    return Fail(catalog and catalog.Message or "catalog is unavailable")
  end
  if "table" ~= type(catalog.Providers) then
    return Fail("catalog.Providers is required")
  end
  local snapshot = {
    SchemaVersion = 1,
    Categories = {},
    CategoryByKey = {},
    CommandByKey = {},
    Warnings = Copy(catalog.Warnings or {})
  }
  local commandCount = 0
  for providerIndex = 1, #catalog.Providers do
    local provider = catalog.Providers[providerIndex]
    if type(provider) ~= "table" or "table" ~= type(provider.Commands) then
      return Fail("provider " .. tostring(providerIndex) .. " has no Commands")
    end
    for commandIndex = 1, #provider.Commands do
      local command, commandError = NormalizeCommand(provider.Commands[commandIndex], commandIndex)
      if nil == command then
        return nil, commandError
      end
      if nil ~= snapshot.CommandByKey[command.Key] then
        return Fail("duplicate command key: " .. command.Key)
      end
      local category, categoryError = AddCategory(snapshot.Categories, snapshot.CategoryByKey, command)
      if nil == category then
        return nil, categoryError
      end
      local tab, tabError = AddTab(category, command)
      if nil == tab then
        return nil, tabError
      end
      local previousCommand = tab.Commands[#tab.Commands]
      local commandOrder = tonumber(command.Order)
      if nil == commandOrder or commandOrder < 1 or nil ~= previousCommand and commandOrder <= tonumber(previousCommand.Order) then
        return Fail("command order drift at " .. command.Key)
      end
      command.DeclarationOrder = commandOrder
      tab.Commands[#tab.Commands + 1] = command
      snapshot.CommandByKey[command.Key] = command
      commandCount = commandCount + 1
    end
  end
  for _, category in ipairs(snapshot.Categories) do
    if 0 == #category.Tabs then
      return Fail("empty category: " .. category.Key)
    end
    for _, tab in ipairs(category.Tabs) do
      if 0 == #tab.Commands then
        return Fail("empty tab: " .. tab.Key)
      end
    end
  end
  return snapshot
end

local function CloneSnapshot(snapshot)
  local clone = {
    SchemaVersion = snapshot.SchemaVersion,
    Categories = {},
    CategoryByKey = {},
    CommandByKey = {},
    Warnings = Copy(snapshot.Warnings or {})
  }
  for key, command in pairs(snapshot.CommandByKey) do
    clone.CommandByKey[key] = command
  end
  for _, sourceCategory in ipairs(snapshot.Categories) do
    local category = {
      Key = sourceCategory.Key,
      DisplayName = sourceCategory.DisplayName,
      Order = sourceCategory.Order,
      Tabs = {},
      TabByKey = {}
    }
    clone.Categories[#clone.Categories + 1] = category
    clone.CategoryByKey[category.Key] = category
    for _, sourceTab in ipairs(sourceCategory.Tabs) do
      local tab = {
        Key = sourceTab.Key,
        DisplayName = sourceTab.DisplayName,
        Order = sourceTab.Order,
        Commands = sourceTab.Commands
      }
      category.Tabs[#category.Tabs + 1] = tab
      category.TabByKey[tab.Key] = tab
    end
  end
  return clone
end

function Adapter.Load(system)
  system = system or _SP and _SP.QAGMSystem or nil
  if nil == system or type(system.GetCatalog) ~= "function" then
    return Fail("QAGMSystem:GetCatalog is unavailable")
  end
  local generation
  if "function" == type(system.GetCatalogGeneration) then
    local ok, value = pcall(system.GetCatalogGeneration, system)
    if ok then
      generation = value
    end
  end
  local cached = LoadCache[system]
  if nil ~= generation and nil ~= cached and cached.Generation == generation and nil ~= cached.Snapshot then
    return CloneSnapshot(cached.Snapshot)
  end
  local ok, catalog = pcall(system.GetCatalog, system)
  if not ok then
    return Fail(catalog)
  end
  local snapshot, failure = Adapter.NormalizeCatalog(catalog)
  if nil ~= snapshot and nil ~= generation then
    LoadCache[system] = {Generation = generation, Snapshot = snapshot}
    return CloneSnapshot(snapshot), failure
  end
  return snapshot, failure
end

function Adapter.ResolveSelection(snapshot, categoryKey, tabKey)
  local category = snapshot and snapshot.CategoryByKey and snapshot.CategoryByKey[categoryKey] or nil
  if nil == category then
    category = snapshot and snapshot.Categories[1]
  end
  if nil == category then
    return nil, nil
  end
  local tab = category.TabByKey and category.TabByKey[tabKey] or nil
  if nil == tab then
    tab = category.Tabs[1]
  end
  return category, tab
end

function Adapter.MergeRegistry(snapshot, registry, options)
  if nil == snapshot or nil == registry then
    return snapshot
  end
  for key in pairs(snapshot.RegistryCommandKeys or {}) do
    snapshot.CommandByKey[key] = nil
  end
  snapshot.RegistryCommandKeys = {}
  for categoryIndex = #snapshot.Categories, 1, -1 do
    local category = snapshot.Categories[categoryIndex]
    if category.RegistryDerived then
      snapshot.CategoryByKey[category.Key] = nil
      table.remove(snapshot.Categories, categoryIndex)
    else
      for tabIndex = #category.Tabs, 1, -1 do
        local tab = category.Tabs[tabIndex]
        tab.Declarations = nil
        if tab.RegistryDerived then
          category.TabByKey[tab.Key] = nil
          table.remove(category.Tabs, tabIndex)
        end
      end
    end
  end
  for _, source in ipairs(registry:GetCategories(options)) do
    local category = snapshot.CategoryByKey[source.Key]
    if nil == category then
      category = {
        Key = source.Key,
        DisplayName = source.DisplayName,
        Order = #snapshot.Categories + 1,
        Tabs = {},
        TabByKey = {},
        RegistryDerived = true
      }
      snapshot.CategoryByKey[category.Key] = category
      snapshot.Categories[#snapshot.Categories + 1] = category
    end
    for _, sourceTab in ipairs(source.Tabs) do
      local tab = category.TabByKey[sourceTab.Key]
      if nil == tab then
        tab = {
          Key = sourceTab.Key,
          DisplayName = sourceTab.DisplayName,
          Order = #category.Tabs + 1,
          Commands = {},
          RegistryDerived = true
        }
        category.TabByKey[tab.Key] = tab
        category.Tabs[#category.Tabs + 1] = tab
      end
      tab.Declarations = sourceTab.Declarations
      for _, declaration in ipairs(sourceTab.Declarations) do
        for _, command in ipairs(declaration.Context.ProjectedItems or {}) do
          if command.Key and nil == snapshot.CommandByKey[command.Key] then
            snapshot.CommandByKey[command.Key] = Copy(command)
            snapshot.RegistryCommandKeys[command.Key] = true
          end
        end
      end
    end
  end
  snapshot.RegistryRevision = registry:GetRevision()
  return snapshot
end

function Adapter.GetCommands(snapshot, categoryKey, tabKey)
  local category, tab = Adapter.ResolveSelection(snapshot, categoryKey, tabKey)
  return category, tab, tab and tab.Commands or {}
end

function Adapter.SemanticSnapshot(snapshot)
  local result = {
    Categories = {}
  }
  for _, category in ipairs(snapshot and snapshot.Categories or {}) do
    local categoryResult = {
      Key = category.Key,
      DisplayName = category.DisplayName,
      Tabs = {}
    }
    for _, tab in ipairs(category.Tabs or {}) do
      local tabResult = {
        Key = tab.Key,
        DisplayName = tab.DisplayName,
        Commands = {}
      }
      for _, command in ipairs(tab.Commands or {}) do
        local commandResult = {
          Key = command.Key,
          DisplayName = command.DisplayName,
          Description = command.Description,
          ProfileKey = command.ProfileKey,
          ContinuousKey = command.Continuous and command.Key or nil,
          TriggerCondition = command.Trigger and command.Trigger.Condition or nil,
          Parameters = {},
          Actions = {}
        }
        for _, parameter in ipairs(command.ParameterSpecs or {}) do
          local parameterValue = parameter.Value
          if nil == parameterValue then
            parameterValue = parameter.Default
          end
          commandResult.Parameters[#commandResult.Parameters + 1] = {
            Name = parameter.Name,
            DisplayName = parameter.DisplayName,
            Type = parameter.Type,
            Options = parameter.Options,
            Value = parameterValue,
            GM = parameter.GM == true,
            SearchBox = true == parameter.SearchBox or true == parameter.searchBox
          }
        end
        for _, action in ipairs(command.Buttons or {}) do
          commandResult.Actions[#commandResult.Actions + 1] = {
            ActionPath = action.ActionPath,
            Text = action.Text
          }
        end
        tabResult.Commands[#tabResult.Commands + 1] = commandResult
      end
      categoryResult.Tabs[#categoryResult.Tabs + 1] = tabResult
    end
    result.Categories[#result.Categories + 1] = categoryResult
  end
  return result
end

local function Equal(left, right, path)
  if type(left) ~= type(right) then
    return false, path
  end
  if type(left) ~= "table" then
    return left == right, path
  end
  for key, value in pairs(left) do
    local same, mismatch = Equal(value, right[key], path .. "." .. tostring(key))
    if not same then
      return false, mismatch
    end
  end
  for key in pairs(right) do
    if nil == left[key] then
      return false, path .. "." .. tostring(key)
    end
  end
  return true, nil
end

function Adapter.CompareSemantics(left, right)
  return Equal(left, right, "semantic")
end

return Adapter
