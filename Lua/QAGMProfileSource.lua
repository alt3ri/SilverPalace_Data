local Json = require("Util/Json/dkjson")
local Support = require("Module/CommonSubModule/SubModule_QAGM/QAGMSupport")
local Copy = Support.Copy
local StrictJson = require("Module/CommonSubModule/SubModule_QAGM/ModuleSystem/Profile/QAGMProfileJson")
local PROFILE_DIR = "QAGM/Profiles/"
local PROFILE_EXTENSION = "*.json"
local Source = {}

local function GetParameterMap(container)
  return Support.ReadTable(container, "Parameters", "parameters")
end

local function GetCommandMap(container)
  return Support.ReadTable(container, "Commands", "commands")
end

local function GetButtonMap(container)
  return Support.ReadTable(container, "Buttons", "buttons")
end

local function Log(level, message)
  if _SP ~= nil and nil ~= _SP.Logger and type(_SP.Logger[level]) == "function" then
    _SP.Logger[level]("[QAGM] " .. tostring(message))
  end
end

local function AddDiagnostic(self, message)
  self.Diagnostics = self.Diagnostics or {}
  for _, existing in ipairs(self.Diagnostics) do
    if existing == tostring(message) then
      return
    end
  end
  self.Diagnostics[#self.Diagnostics + 1] = tostring(message)
  Log("LogWarn", message)
end

local function IsSafeId(value)
  return type(value) == "string" and "" ~= value and string.match(value, "^[%w%._%-]+$") ~= nil
end

local function ToSavedRelativePath(path)
  local normalized = tostring(path or ""):gsub("\\", "/")
  local lower = string.lower(normalized)
  local savedMarker = "/saved/"
  local savedIndex = string.find(lower, savedMarker, 1, true)
  if nil ~= savedIndex then
    normalized = string.sub(normalized, savedIndex + #savedMarker)
  end
  local profileIndex = string.find(string.lower(normalized), "qagm/profiles/", 1, true)
  if nil ~= profileIndex then
    normalized = string.sub(normalized, profileIndex)
  end
  local result = normalized:gsub("^/+", "")
  return result
end

local function CollectFilePaths(rawResult)
  local paths = {}
  if type(rawResult) == "table" then
    for i = 1, #rawResult do
      if tostring(rawResult[i]) ~= "" then
        paths[#paths + 1] = ToSavedRelativePath(rawResult[i])
      end
    end
  elseif type(rawResult) == "string" then
    for path in string.gmatch(rawResult, "[^*\r\n]+") do
      local relative = ToSavedRelativePath(path)
      if "" ~= relative then
        paths[#paths + 1] = relative
      end
    end
  end
  table.sort(paths, function(left, right)
    if string.lower(left) == string.lower(right) then
      return left < right
    end
    return string.lower(left) < string.lower(right)
  end)
  return paths
end

local Decode = StrictJson.Decode

local function GetFileName(path)
  local normalized = tostring(path or ""):gsub("\\", "/")
  return string.match(normalized, "([^/]+)$") or normalized
end

local function BuildValueSummary(values)
  if type(values) ~= "table" then
    return ""
  end
  local names = {}
  for name, _ in pairs(values) do
    names[#names + 1] = tostring(name)
  end
  table.sort(names)
  local parts = {}
  for i = 1, math.min(#names, 4) do
    local name = names[i]
    parts[#parts + 1] = name .. "=" .. tostring(values[name])
  end
  if #names > 4 then
    parts[#parts + 1] = "..."
  end
  return table.concat(parts, " ")
end

local function NormalizeProfile(raw, filePath)
  if type(raw) ~= "table" then
    return nil, "root must be an object"
  end
  local id = raw.ProfileId or raw.profileId or raw.Id or raw.id
  for _, field in ipairs({
    "Parameters",
    "parameters",
    "Commands",
    "commands",
    "Buttons",
    "buttons"
  }) do
    if nil ~= raw[field] and (type(raw[field]) ~= "table" or raw[field] == Json.null) then
      return nil, field .. " must be an object or command array"
    end
  end
  local displayName = raw.DisplayName or raw.displayName or raw.Name or raw.name
  if not IsSafeId(id) then
    return nil, "Id must contain only letters, digits, '.', '_' or '-'"
  end
  if type(displayName) ~= "string" or "" == displayName then
    return nil, "DisplayName is required"
  end
  return {
    Id = id,
    DisplayName = displayName,
    Default = raw.default == true or raw.Default == true,
    Parameters = GetParameterMap(raw),
    Buttons = GetButtonMap(raw),
    Commands = GetCommandMap(raw),
    MinimapPositions = raw.MinimapPositions or raw.minimapPositions,
    FilePath = filePath,
    FileName = GetFileName(filePath)
  }, nil
end

local function GetCommandSpecs(command)
  local specs = {}
  for i = 1, #(command and command.ParameterSpecs or {}) do
    local spec = command.ParameterSpecs[i]
    if type(spec) == "table" and type(spec.Name) == "string" then
      specs[spec.Name] = spec
    end
  end
  return specs
end

local NormalizeValue = require("Global/GlobalSystem/AutomationSystem/QAGM/Core/QAGMParameterSchema").NormalizeValue

local function ResolvePresetCommand(owner, command)
  if type(command) ~= "table" then
    return command
  end
  local key = command.Key or command.ProfileKey
  local indexed = key and owner.CommandByRuntimeKey and owner.CommandByRuntimeKey[key] or nil
  if type(indexed) ~= "table" or indexed == command then
    return command
  end
  local presetTable = command.Presets or command.presets
  local hasPresets = type(presetTable) == "table" and #presetTable > 0
  local hasSpecs = "table" == type(command.ParameterSpecs) and #command.ParameterSpecs > 0
  if not hasPresets or not hasSpecs then
    local resolved = Copy(indexed)
    for field, value in pairs(command) do
      if "Presets" ~= field and "presets" ~= field and "ParameterSpecs" ~= field then
        resolved[field] = value
      end
    end
    if hasPresets then
      resolved.Presets = command.Presets or command.presets
    end
    if hasSpecs then
      resolved.ParameterSpecs = command.ParameterSpecs
    end
    return resolved
  end
  return command
end

local function GetPresetEntries(profile, command)
  if type(profile) ~= "table" or type(command) ~= "table" then
    return {}
  end
  local entries, commandMap = {}, profile.Commands or {}
  
  local function Add(config)
    if type(config) ~= "table" then
      return
    end
    local presets = config.Presets or config.presets
    if type(presets) == "table" then
      for _, preset in ipairs(presets) do
        entries[#entries + 1] = Copy(preset)
      end
    elseif config.Parameters ~= nil or nil ~= config.parameters then
      entries[#entries + 1] = Copy(config)
    else
      local values, hasValue = {}, false
      for name, value in pairs(config) do
        if "DisplayName" ~= name and "displayName" ~= name and "Summary" ~= name and "summary" ~= name and "Buttons" ~= name and "buttons" ~= name and "CommandKey" ~= name and "commandKey" ~= name and "Positions" ~= name and "positions" ~= name and "MinimapPositions" ~= name and "minimapPositions" ~= name then
          values[name], hasValue = value, true
        end
      end
      if hasValue then
        entries[#entries + 1] = {Parameters = values}
      end
    end
  end
  
  local commandKey = command.Key or command.ProfileKey
  if nil ~= commandKey then
    Add(commandMap[commandKey])
  end
  if 0 == #entries and "table" == type(profile.Parameters) then
    Add(profile.Parameters[commandKey])
  end
  return entries
end

local function NormalizePreset(preset, profile, index)
  if type(preset) ~= "table" or preset == Json.null or (getmetatable(preset) or {}).__jsontype == "array" then
    return nil
  end
  local presetId = Support.Read(preset, "Id", "id")
  if nil == presetId then
    presetId = "preset-" .. tostring(index)
  elseif not IsSafeId(presetId) then
    return nil
  end
  local displayName = preset.DisplayName or preset.displayName or preset.Name or preset.name
  if type(displayName) ~= "string" or "" == displayName then
    displayName = tostring(profile.DisplayName) .. " " .. tostring(index)
  end
  if nil ~= preset.Parameters and ("table" ~= type(preset.Parameters) or preset.Parameters == Json.null or "array" == (getmetatable(preset.Parameters) or {}).__jsontype) then
    return nil
  end
  if nil ~= preset.parameters and ("table" ~= type(preset.parameters) or preset.parameters == Json.null or "array" == (getmetatable(preset.parameters) or {}).__jsontype) then
    return nil
  end
  local parameters = GetParameterMap(preset)
  local summary = preset.Summary or preset.summary
  if nil == summary or "" == summary then
    summary = BuildValueSummary(parameters)
  end
  return {
    Id = presetId,
    DisplayName = displayName,
    IsDefault = preset.Default == true or true == preset.default,
    Summary = tostring(summary),
    Parameters = Copy(parameters)
  }
end

function Source.BuildCommandPresets(owner, command)
  if type(command) ~= "table" then
    return {}
  end
  command = ResolvePresetCommand(owner, command)
  owner.PresetCache = owner.PresetCache or {}
  local cacheKey = command.Key or command.ProfileKey
  if cacheKey and owner.PresetCache[cacheKey] then
    return owner.PresetCache[cacheKey]
  end
  local presets = {}
  local seenIds = {}
  local defaultPresetByProfile = {}
  local specs = GetCommandSpecs(command)
  local profileCount = #(owner.Profiles or {})
  for profileIndex = 0, profileCount do
    local profile = 0 == profileIndex and {
      Id = "__code__",
      DisplayName = "\228\187\163\231\160\129\233\187\152\232\174\164",
      FilePath = "\228\187\163\231\160\129\229\163\176\230\152\142"
    } or owner.Profiles[profileIndex]
    local entries = 0 == profileIndex and (command.Presets or command.presets) or GetPresetEntries(profile, command)
    if type(entries) ~= "table" then
      entries = {}
    end
    for presetIndex = 1, #entries do
      local preset = NormalizePreset(entries[presetIndex], profile, presetIndex)
      if nil ~= preset then
        local values = {}
        local invalid = false
        for name, value in pairs(preset.Parameters or {}) do
          local spec = specs[name]
          if nil == spec then
            AddDiagnostic(owner, "Profile " .. profile.Id .. "\233\162\132\232\174\190\229\140\133\229\144\171\230\156\170\231\159\165\229\143\130\230\149\176 " .. tostring(name) .. " Command=" .. tostring(command.Key) .. " File=" .. tostring(profile.FilePath) .. "; remove unknown field or declare a ParameterSpec")
            invalid = true
          else
            local normalizedValue, valid = NormalizeValue(spec, value)
            if not valid then
              AddDiagnostic(owner, "Profile " .. profile.Id .. "\233\162\132\232\174\190\229\143\130\230\149\176\230\151\160\230\149\136 " .. tostring(name) .. " Command=" .. tostring(command.Key) .. " File=" .. tostring(profile.FilePath) .. "; expected " .. tostring(spec.Type) .. " Min=" .. tostring(spec.Min) .. " Max=" .. tostring(spec.Max))
              invalid = true
            else
              values[name] = normalizedValue
            end
          end
        end
        for name, spec in pairs(specs) do
          if spec.Required == true and nil == values[name] and nil == spec.Default then
            AddDiagnostic(owner, tostring(profile.FilePath) .. " Commands[" .. tostring(command.Key) .. "].Presets[" .. presetIndex .. "].Parameters." .. name .. ": supply required " .. tostring(spec.Type))
            invalid = true
          end
        end
        if not invalid then
          local uniqueId = profile.Id .. "::" .. preset.Id
          if seenIds[uniqueId] then
            AddDiagnostic(owner, "Profile " .. profile.Id .. "\233\162\132\232\174\190Id\233\135\141\229\164\141: " .. preset.Id .. " File=" .. tostring(profile.FilePath) .. " Command=" .. tostring(command.Key) .. "; use a unique preset Id")
          else
            seenIds[uniqueId] = true
            if true == preset.IsDefault then
              if defaultPresetByProfile[profile.Id] ~= nil then
                AddDiagnostic(owner, "Profile " .. profile.Id .. "\233\187\152\232\174\164\233\162\132\232\174\190\232\182\133\232\191\135\228\184\128\228\184\170\239\188\140\229\183\178\228\191\157\231\149\153\231\172\172\228\184\128\228\184\170: " .. tostring(defaultPresetByProfile[profile.Id]) .. "\239\188\140\229\191\189\231\149\165 " .. tostring(preset.Id) .. " Command=" .. tostring(command.Key))
                preset.IsDefault = false
              else
                defaultPresetByProfile[profile.Id] = preset.Id
              end
            end
            preset.Id = uniqueId
            preset.ProfileId = profile.Id
            preset.ProfileKey = command.ProfileKey
            preset.CommandKey = command.Key
            preset.SourceFileName = profile.FileName or profile.FilePath
            preset.Parameters = values
            if preset.Summary == "" then
              preset.Summary = BuildValueSummary(values)
            end
            presets[#presets + 1] = preset
          end
        end
      else
        AddDiagnostic(owner, tostring(profile.FilePath) .. " Commands[" .. tostring(command.Key) .. "].Presets[" .. presetIndex .. "]: invalid Id or Parameters; use a safe Id and parameter object")
      end
    end
  end
  if 0 == #presets then
    presets[1] = {
      Id = "__command_default__",
      DisplayName = "\233\187\152\232\174\164\229\143\130\230\149\176",
      Summary = BuildValueSummary(command.ParameterSpecs and (function()
        local defaults = {}
        for i = 1, #command.ParameterSpecs do
          local spec = command.ParameterSpecs[i]
          if spec.Default ~= nil then
            defaults[spec.Name] = spec.Default
          end
        end
        return defaults
      end)() or {}),
      Parameters = {},
      IsDefault = true,
      SourceFileName = "\229\145\189\228\187\164\233\187\152\232\174\164\229\128\188"
    }
  end
  if cacheKey then
    owner.PresetCache[cacheKey] = presets
  end
  return presets
end

function Source.FindCommand(owner, commandKey)
  if owner.IsActive == false then
    return nil
  end
  if owner.CommandByRuntimeKey == nil then
    Source.RefreshCommandIndex(owner)
  end
  local command = owner.CommandByRuntimeKey and owner.CommandByRuntimeKey[commandKey] or nil
  if nil ~= command then
    return command
  end
  local commands = owner.CommandByProfileKey and owner.CommandByProfileKey[commandKey] or nil
  return nil ~= commands and 1 == #commands and commands[1] or nil
end

function Source.RefreshCommandIndex(owner, catalog)
  owner.PresetCache = nil
  owner.CommandByProfileKey = {}
  owner.AmbiguousProfileKeys = {}
  owner.CommandByRuntimeKey = {}
  local system = _SP and _SP.QAGMSystem
  catalog = catalog or system and system.GetCatalog and system:GetCatalog()
  for _, provider in ipairs(catalog and catalog.Providers or {}) do
    for _, command in ipairs(provider.Commands or {}) do
      local runtimeKey = command.Key or command.ProfileKey
      if nil ~= runtimeKey then
        owner.CommandByRuntimeKey[runtimeKey] = command
      end
      local profileKey = command.ProfileKey or runtimeKey
      if type(profileKey) == "string" and "" ~= profileKey then
        local list = owner.CommandByProfileKey[profileKey]
        if nil == list then
          list = {}
          owner.CommandByProfileKey[profileKey] = list
        end
        list[#list + 1] = command
        if #list > 1 then
          owner.AmbiguousProfileKeys[profileKey] = true
        end
      end
    end
  end
end

local function IsObject(value)
  return type(value) == "table" and value ~= Json.null and (getmetatable(value) or {}).__jsontype ~= "array"
end

local function IsArray(value)
  if type(value) ~= "table" or value == Json.null or (getmetatable(value) or {}).__jsontype == "object" then
    return false
  end
  local count = 0
  for key in pairs(value) do
    if type(key) ~= "number" or key < 1 or 0 ~= key % 1 then
      return false
    end
    count = count + 1
  end
  return count == #value
end

function Source.ResolveCommandReference(owner, key)
  if owner.CommandByRuntimeKey == nil then
    Source.RefreshCommandIndex(owner)
  end
  if owner.CommandByRuntimeKey[key] then
    return Copy(owner.CommandByRuntimeKey[key]), nil
  end
  local list = owner.CommandByProfileKey[key]
  if nil == list or 0 == #list then
    return nil, Support.Result(false, "NotFound", "QAGM CommandKey/ProfileKey\228\184\141\229\173\152\229\156\168: " .. tostring(key))
  end
  if 1 ~= #list then
    return nil, Support.Result(false, "Ambiguous", "QAGM ProfileKey\230\173\167\228\185\137: " .. tostring(key))
  end
  return Copy(list[1]), nil
end

local function GetButtonParameterSpecs(command, button)
  local declared, ambiguous
  for _, candidate in ipairs(command.Buttons or {}) do
    if candidate.Action == button.Action then
      if candidate.ActionPath == button.ActionPath then
        declared, ambiguous = candidate, false
        break
      elseif nil == declared then
        declared = candidate
      else
        ambiguous = true
      end
    end
  end
  if not ambiguous and nil ~= declared and nil ~= declared.ParameterSpecs then
    return declared.ParameterSpecs
  end
  for _, step in ipairs(command.Steps or {}) do
    if step.Action == button.Action then
      return step.ParameterSpecs
    end
  end
end

local function ValidateButtons(owner, profile, command, buttons, field)
  if not IsArray(buttons) then
    AddDiagnostic(owner, profile.FilePath .. " " .. field .. ": Buttons must be an array")
    return {}
  end
  local result, paths, allowed = {}, {}, {execute = true, edit_parameters = true}
  for _, button in ipairs(command.Buttons or {}) do
    if button.Action then
      allowed[button.Action] = true
    end
  end
  for index = 1, #buttons do
    local button, reason = buttons[index]
    if IsObject(button) then
      button = Copy(button)
      button.ActionPath = button.ActionPath or button.actionPath or button.Path or button.path or type(button.Action) == "string" and "string" == type(button.Text) and button.Action .. "/" .. button.Text or nil
    end
    if index > 3 then
      reason = "only slots 1-3 are supported"
    elseif not IsObject(button) then
      reason = "button must be an object"
    elseif "string" ~= type(button.Text) or button.Text == "" then
      reason = "Text is required"
    elseif type(button.ActionPath) ~= "string" or button.ActionPath == "" or paths[button.ActionPath] then
      reason = "ActionPath must be unique and non-empty"
    elseif not allowed[button.Action] then
      reason = "Action must reference an action declared by this command"
    elseif button.CommandKey ~= nil and button.CommandKey ~= command.Key and button.CommandKey ~= command.ProfileKey then
      reason = "CommandKey must match the owning command"
    elseif nil ~= button.Enabled and type(button.Enabled) ~= "boolean" or nil ~= button.Visible and "boolean" ~= type(button.Visible) then
      reason = "Enabled/Visible must be boolean"
    elseif nil ~= button.Callback or nil ~= button.OnExecute or nil ~= button.ActionId then
      reason = "JSON cannot declare callbacks or ActionId"
    else
      button.ParameterSpecs = Copy(GetButtonParameterSpecs(command, button))
      local valid, message = Source.ValidateTemporaryValues(owner, command, button.Parameters, button.ParameterSpecs)
      if not valid then
        reason = message
      end
    end
    if reason then
      AddDiagnostic(owner, profile.FilePath .. " " .. field .. "[" .. index .. "]: " .. reason)
    else
      local item = Copy(button)
      item.DeclaredSlot = index
      result[index] = item
      paths[button.ActionPath] = true
    end
  end
  return result
end

function Source.ValidateProfileReferences(owner)
  owner.PresetCache = nil
  
  local function normalizeMap(profile, map, field)
    local result, keys = {}, {}
    for key in pairs(map or {}) do
      keys[#keys + 1] = key
    end
    table.sort(keys, function(a, b)
      return tostring(a) < tostring(b)
    end)
    for _, key in ipairs(keys) do
      local item = map[key]
      local explicit = IsObject(item) and (item.CommandKey or item.commandKey) or nil
      local reference = type(key) == "number" and explicit or key
      local command, failure = Source.ResolveCommandReference(owner, reference)
      local location = tostring(profile.FilePath) .. " " .. field .. "[" .. tostring(key) .. "]"
      local reason
      if not command then
        reason = failure.Message
      elseif nil ~= explicit and explicit ~= command.Key and explicit ~= command.ProfileKey then
        reason = "CommandKey does not match entry key"
      elseif "Buttons" ~= field and not IsObject(item) then
        reason = "entry must be an object"
      end
      if reason then
        AddDiagnostic(owner, location .. ": " .. reason)
      elseif "Buttons" == field then
        if nil == result[command.Key] then
          result[command.Key] = ValidateButtons(owner, profile, command, item, field .. "[" .. tostring(key) .. "]")
        end
      else
        local entry = Copy(item)
        entry.CommandKey = command.Key
        if "Commands" == field then
          local presets = item.Presets or item.presets
          if nil ~= presets and not IsArray(presets) then
            AddDiagnostic(owner, location .. ".Presets: use an ordered array")
            entry = nil
          elseif nil ~= item.Parameters and not IsObject(item.Parameters) then
            AddDiagnostic(owner, location .. ".Parameters: use a parameter object")
            entry = nil
          end
          local buttons = entry and (item.Buttons or item.buttons)
          if entry and nil ~= buttons then
            entry.Buttons = ValidateButtons(owner, profile, command, buttons, field .. "[" .. tostring(key) .. "].Buttons")
          end
        end
        if nil ~= entry and nil == result[command.Key] then
          result[command.Key] = entry
        end
      end
    end
    return result
  end
  
  for _, profile in ipairs(owner.Profiles or {}) do
    profile.Parameters = normalizeMap(profile, profile.Parameters, "Parameters")
    profile.Buttons = normalizeMap(profile, profile.Buttons, "Buttons")
    profile.Commands = normalizeMap(profile, profile.Commands, "Commands")
  end
  local keys = {}
  for key in pairs(owner.CommandByRuntimeKey or {}) do
    keys[#keys + 1] = key
  end
  table.sort(keys)
  local Positions = require("Module/CommonSubModule/SubModule_QAGM/ModuleSystem/Profile/QAGMMinimapPosition")
  for _, key in ipairs(keys) do
    local command = owner.CommandByRuntimeKey[key]
    Source.BuildCommandPresets(owner, command)
    if command.Minimap then
      for _, profile in ipairs(owner.Profiles) do
        Positions.ReadProfile(profile, owner.Diagnostics, command)
      end
    end
  end
end

function Source.ValidateTemporaryValues(owner, command, temporaryValues, actionParameterSpecs)
  if nil == temporaryValues then
    return true, nil
  end
  if not IsObject(temporaryValues) then
    return false, "\230\140\137\233\146\174\228\184\180\230\151\182\232\166\134\231\155\150\229\191\133\233\161\187\230\152\175table"
  end
  local specs = GetCommandSpecs(command)
  for _, spec in ipairs(actionParameterSpecs or {}) do
    specs[spec.Name] = spec
  end
  for name, value in pairs(temporaryValues) do
    local spec = specs[name]
    if nil == spec then
      return false, "\230\140\137\233\146\174\228\184\180\230\151\182\232\166\134\231\155\150\229\140\133\229\144\171\230\156\170\231\159\165\229\143\130\230\149\176: " .. tostring(name)
    end
    local _, valid = NormalizeValue(spec, value)
    if not valid then
      return false, "\230\140\137\233\146\174\228\184\180\230\151\182\232\166\134\231\155\150\229\143\130\230\149\176\230\151\160\230\149\136: " .. tostring(name)
    end
  end
  return true, nil
end

function Source.ReadProfiles(owner)
  local loadManager = not owner.LoadManager and _SP and _SP.LoadManager
  local pathUtil = not owner.PathUtil and _SP and _SP.PathUtil
  if nil == loadManager or nil == pathUtil or nil == pathUtil.DirectoryType or type(loadManager.FindFiles) ~= "function" or "function" ~= type(loadManager.LoadFileToString) then
    AddDiagnostic(owner, "Profile\230\137\171\230\143\143\228\184\141\229\143\175\231\148\168")
    return false
  end
  local scanOk, found = pcall(loadManager.FindFiles, loadManager, PROFILE_DIR, PROFILE_EXTENSION, pathUtil.DirectoryType.Saved)
  if not scanOk then
    AddDiagnostic(owner, "Profile\230\137\171\230\143\143\229\164\177\232\180\165: " .. tostring(found))
    return false
  end
  local filePaths = CollectFilePaths(found)
  for i = 1, #filePaths do
    local path = filePaths[i]
    local readOk, content = pcall(loadManager.LoadFileToString, loadManager, path, "QAGMProfile:" .. path, pathUtil.DirectoryType.Saved)
    local raw, decodeError
    if readOk then
      raw, decodeError = Decode(content)
    else
      decodeError = tostring(content)
    end
    if nil == raw then
      AddDiagnostic(owner, path .. " JSON\230\151\160\230\149\136: " .. tostring(decodeError))
    else
      local profile, schemaError = NormalizeProfile(raw, path)
      if nil == profile then
        AddDiagnostic(owner, path .. " Schema\230\151\160\230\149\136: " .. tostring(schemaError))
      elseif nil ~= owner.ProfileById[profile.Id] then
        AddDiagnostic(owner, path .. " Id\233\135\141\229\164\141: " .. profile.Id)
      else
        owner.Profiles[#owner.Profiles + 1] = profile
        owner.ProfileById[profile.Id] = profile
      end
    end
  end
  return true
end

Source.AddDiagnostic = AddDiagnostic
Source.Decode = Decode
Source.NormalizeProfile = NormalizeProfile
Source.CollectFilePaths = CollectFilePaths
Source.GetCommandSpecs = GetCommandSpecs
Source.NormalizeValue = NormalizeValue

function Source.NormalizeParameterValues(command, values)
  if type(values) ~= "table" then
    return nil, {
      _form = "Parameters must be a table"
    }
  end
  local normalized, errors = {}, {}
  local specs = GetCommandSpecs(command)
  for name in pairs(values) do
    if nil == specs[name] then
      errors[name] = "Unknown parameter: " .. tostring(name)
    end
  end
  for name, spec in pairs(specs) do
    local value = values[name]
    local missing = nil == value or "" == value and spec.AllowEmpty ~= true
    if missing then
      if true == spec.Required then
        errors[name] = "Required parameter: " .. name
      end
    else
      local converted, valid = NormalizeValue(spec, value)
      if valid then
        normalized[name] = converted
      else
        errors[name] = "Invalid " .. tostring(spec.Type) .. " parameter: " .. name
      end
    end
  end
  if nil ~= next(errors) then
    return nil, errors
  end
  return normalized, nil
end

function Source.ValidateFiles(catalog, files)
  local owner = {
    Profiles = {},
    ProfileById = {},
    Diagnostics = {}
  }
  Source.RefreshCommandIndex(owner, catalog or {})
  local entries = {}
  for sourcePath in pairs(files or {}) do
    local relativePath = ToSavedRelativePath(sourcePath)
    entries[#entries + 1] = {SourcePath = sourcePath, RelativePath = relativePath}
  end
  table.sort(entries, function(leftEntry, rightEntry)
    local leftPath, rightPath = leftEntry.RelativePath, rightEntry.RelativePath
    if type(leftPath) ~= "string" or type(rightPath) ~= "string" then
      return false
    end
    local leftLower, rightLower = string.lower(leftPath), string.lower(rightPath)
    if leftLower == rightLower then
      return leftPath < rightPath
    end
    return leftLower < rightLower
  end)
  for _, entry in ipairs(entries) do
    local path, relativePath = entry.SourcePath, entry.RelativePath
    local raw, failure = Decode(files[path])
    local profile
    if raw then
      profile, failure = NormalizeProfile(raw, relativePath)
    end
    if profile and owner.ProfileById[profile.Id] then
      failure, profile = "duplicate ProfileId", nil
    end
    if profile then
      owner.Profiles[#owner.Profiles + 1], owner.ProfileById[profile.Id] = profile, profile
    else
      AddDiagnostic(owner, path .. ": " .. tostring(failure))
    end
  end
  Source.ValidateProfileReferences(owner)
  return {
    Accepted = 0 == #owner.Diagnostics,
    Profiles = owner.Profiles,
    Diagnostics = owner.Diagnostics,
    PresetsByCommand = owner.PresetCache
  }
end

return Source
