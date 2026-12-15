local Json = require("Util/Json/dkjson")
local Support = require("Module/CommonSubModule/SubModule_QAGM/QAGMSupport")
local Copy = Support.Copy
local Source = require("Module/CommonSubModule/SubModule_QAGM/ModuleSystem/Profile/QAGMProfileSource")
local DRAFT_DIR = "QAGM/ProfileDrafts/"
local LEGACY_DRAFT_PATH = "QAGM/ParameterDrafts.json"
local DRAFT_SCHEMA_VERSION = 4
local DraftState = {}
local AddDiagnostic = Source.AddDiagnostic
local Decode = Source.Decode
local GetCommandSpecs = Source.GetCommandSpecs
local NormalizeValue = Source.NormalizeValue

function DraftState.EnsureWritableDraft(draft)
  if type(draft) == "table" and tonumber(draft.schemaVersion) ~= nil and tonumber(draft.schemaVersion) > DRAFT_SCHEMA_VERSION then
    return Support.Result(false, "UnknownSchema", "Profile Draft\231\137\136\230\156\172\233\171\152\228\186\142\229\189\147\229\137\141\230\148\175\230\140\129\231\137\136\230\156\172\239\188\140\231\166\129\230\173\162\228\191\174\230\148\185")
  end
  return nil
end

local function GetParameterMap(container)
  return Support.ReadTable(container, "Parameters", "parameters")
end

local function GetDraftPath(profileId)
  return DRAFT_DIR .. tostring(profileId) .. ".json"
end

function DraftState.GetSelectedCommandPreset(owner, command)
  local presets = owner:BuildCommandPresets(command)
  if 0 == #presets then
    return nil
  end
  local commandKey = command.Key or command.ProfileKey
  local selectedId = owner.SelectedPresetByCommand and owner.SelectedPresetByCommand[commandKey] or nil
  if nil ~= selectedId then
    for i = 1, #presets do
      if presets[i].Id == selectedId then
        return presets[i]
      end
    end
  end
  for i = 1, #presets do
    if presets[i].IsDefault == true then
      owner.SelectedPresetByCommand[commandKey] = presets[i].Id
      return presets[i]
    end
  end
  local activeId = owner.ActiveProfileId
  for i = 1, #presets do
    if presets[i].ProfileId == activeId then
      owner.SelectedPresetByCommand[commandKey] = presets[i].Id
      return presets[i]
    end
  end
  owner.SelectedPresetByCommand[commandKey] = presets[1].Id
  return presets[1]
end

function DraftState.SelectCommandPreset(owner, commandKey, presetId, save)
  local command = owner:FindCommand(commandKey)
  if nil == command then
    return Support.Result(false, "NotFound", "QAGM\229\145\189\228\187\164\228\184\141\229\173\152\229\156\168")
  end
  local presets = owner:BuildCommandPresets(command)
  local selected
  for i = 1, #presets do
    if presets[i].Id == presetId then
      selected = presets[i]
      break
    end
  end
  if nil == selected then
    return Support.Result(false, "NotFound", "\229\143\130\230\149\176\233\162\132\232\174\190\228\184\141\229\173\152\229\156\168")
  end
  local runtimeKey = command.Key or command.ProfileKey
  local draft = owner:GetActiveDraft()
  if nil == draft then
    return Support.Result(false, "Unavailable", "\230\178\161\230\156\137\229\143\175\231\148\168Profile")
  end
  local writable = DraftState.EnsureWritableDraft(draft)
  if nil ~= writable then
    return writable
  end
  local candidate = Copy(draft)
  candidate.SelectedPresets[runtimeKey] = selected.Id
  candidate.Parameters[runtimeKey] = nil
  local stable = command.ProfileKey and owner.CommandByProfileKey[command.ProfileKey]
  if stable and 1 == #stable then
    candidate.Parameters[command.ProfileKey] = nil
  end
  if false ~= save then
    local result = owner:SaveDraft(owner.ActiveProfileId, candidate)
    if not result or result.Accepted ~= true then
      result = result or Support.Result(false, "SaveFailed", "\233\162\132\232\174\190\228\191\157\229\173\152\229\164\177\232\180\165")
      result.SessionApplied = false
      return result
    end
  else
    owner.Drafts[owner.ActiveProfileId] = candidate
  end
  owner.SelectedPresetByCommand[runtimeKey] = selected.Id
  owner.DraftRevision = (owner.DraftRevision or 0) + 1
  return {
    Accepted = true,
    Code = "PresetSelected",
    Message = "\229\183\178\229\136\135\230\141\162\229\143\130\230\149\176\233\162\132\232\174\190",
    PresetId = selected.Id,
    ProfileId = owner.ActiveProfileId,
    SourceProfileId = selected.ProfileId
  }
end

function DraftState.LoadDraft(owner, profileId)
  local profile = owner.ProfileById[profileId]
  local draft = {
    schemaVersion = DRAFT_SCHEMA_VERSION,
    Parameters = {},
    SelectedPresets = {},
    ActionOrderByGm = {},
    ContinuousCheckedByGm = {},
    TriggerCheckedByCommand = {},
    TriggerStateVersion = 1,
    FloatingLayouts = {},
    MinimapPositions = nil,
    Navigation = {}
  }
  local loadManager = not owner.LoadManager and _SP and _SP.LoadManager
  local pathUtil = not owner.PathUtil and _SP and _SP.PathUtil
  if nil == loadManager or nil == pathUtil or nil == pathUtil.DirectoryType or type(loadManager.LoadFileToString) ~= "function" then
    owner.Drafts[profileId] = draft
    return draft
  end
  local readOk, content = pcall(loadManager.LoadFileToString, loadManager, GetDraftPath(profileId), "QAGMProfileDraft:" .. tostring(profileId), pathUtil.DirectoryType.Saved)
  if not readOk then
    AddDiagnostic(owner, "ProfileDraft " .. tostring(profileId) .. "\232\175\187\229\143\150\229\164\177\232\180\165: " .. tostring(content))
    owner.Drafts[profileId] = draft
    return draft
  end
  if nil ~= content and "" ~= content then
    local raw, decodeError = Decode(content)
    if nil == raw then
      AddDiagnostic(owner, "ProfileDraft " .. tostring(profileId) .. " JSON\230\151\160\230\149\136: " .. tostring(decodeError))
    else
      local rawVersion = tonumber(raw.schemaVersion or raw.SchemaVersion)
      if nil ~= rawVersion and rawVersion > DRAFT_SCHEMA_VERSION then
        AddDiagnostic(owner, "ProfileDraft " .. tostring(profileId) .. "\231\137\136\230\156\172\230\156\170\231\159\165\239\188\140\228\187\133\229\133\188\229\174\185\232\175\187\229\143\150\239\188\140\231\166\129\230\173\162\231\148\168\230\151\167\231\137\136\230\156\172\232\166\134\231\155\150")
      end
      draft.schemaVersion = nil ~= rawVersion and rawVersion > DRAFT_SCHEMA_VERSION and rawVersion or DRAFT_SCHEMA_VERSION
      
      local function map(upper, lower, optional)
        local value = Support.Read(raw, upper, lower)
        if nil == value then
          if optional then
            return nil
          end
          return {}
        end
        if type(value) ~= "table" or value == Json.null then
          AddDiagnostic(owner, "ProfileDraft " .. tostring(profileId) .. "." .. upper .. "\229\191\133\233\161\187\230\152\175\229\175\185\232\177\161/\230\149\176\231\187\132\239\188\140\229\183\178\233\154\148\231\166\187")
          if optional then
            return nil
          end
          return {}
        end
        return Copy(value)
      end
      
      draft.Parameters = map("Parameters", "parameters")
      draft.SelectedPresets = map("SelectedPresets", "selectedPresets")
      draft.ActionOrderByGm = map("ActionOrderByGm", "actionOrderByGm")
      draft.ContinuousCheckedByGm = map("ContinuousCheckedByGm", "continuousCheckedByGm")
      if 1 == tonumber(raw.TriggerStateVersion or raw.triggerStateVersion) then
        draft.TriggerCheckedByCommand = map("TriggerCheckedByCommand", "triggerCheckedByCommand")
      end
      draft.FloatingLayouts = map("FloatingLayouts", "floatingLayouts")
      draft.MinimapPositions = map("MinimapPositions", "minimapPositions", true)
      draft.MinimapPositionsByCommand = map("MinimapPositionsByCommand", "minimapPositionsByCommand")
      draft.MinimapCursorByCommand = map("MinimapCursorByCommand", "minimapCursorByCommand")
      draft.Navigation = map("Navigation", "navigation")
    end
  elseif not owner.LegacyMigrationAttempted and #owner.Profiles > 0 and profileId == owner.ActiveProfileId then
    owner:TryMigrateLegacyDraft(profileId, draft)
  end
  owner.Drafts[profileId] = draft
  return draft
end

function DraftState.TryMigrateLegacyDraft(owner, profileId, draft)
  owner.LegacyMigrationAttempted = true
  local loadManager = not owner.LoadManager and _SP and _SP.LoadManager
  local pathUtil = not owner.PathUtil and _SP and _SP.PathUtil
  if nil == loadManager or nil == pathUtil or nil == pathUtil.DirectoryType then
    return
  end
  local readOk, content = pcall(loadManager.LoadFileToString, loadManager, LEGACY_DRAFT_PATH, "QAGMLegacyDraft", pathUtil.DirectoryType.Saved)
  if not readOk then
    AddDiagnostic(owner, "\230\151\167Draft\232\175\187\229\143\150\229\164\177\232\180\165: " .. tostring(content))
    return
  end
  local raw = Decode(content)
  if type(raw) ~= "table" then
    return
  end
  for runtimeKey, values in pairs(raw) do
    if type(values) == "table" then
      local commands = owner.CommandByRuntimeKey and owner.CommandByRuntimeKey[runtimeKey] or nil
      if nil ~= commands and nil ~= commands.ProfileKey then
        draft.Parameters[commands.ProfileKey] = Copy(values)
      end
    end
  end
  local result = owner:SaveDraft(profileId, draft)
  if "Saved" == result.Code then
    AddDiagnostic(owner, "\229\183\178\229\176\134\230\151\167ParameterDrafts.json\232\191\129\231\167\187\229\136\176\233\187\152\232\174\164Profile Draft\239\188\140\230\151\167\230\150\135\228\187\182\228\191\157\231\149\153")
  elseif result.Code == "SaveFailed" then
    AddDiagnostic(owner, "\230\151\167ParameterDrafts.json\232\191\129\231\167\187\229\164\177\232\180\165\239\188\140\230\151\167\230\150\135\228\187\182\228\191\157\231\149\153")
  end
end

function DraftState.SaveDraft(owner, profileId, draftOverride)
  if type(profileId) ~= "string" or "" == profileId or owner.ProfileById == nil or owner.ProfileById[profileId] == nil then
    return Support.Result(false, "InvalidProfile", "Profile\228\184\141\229\173\152\229\156\168\239\188\140\228\184\141\232\131\189\228\191\157\229\173\152Draft")
  end
  if profileId ~= owner.ActiveProfileId then
    return Support.Result(false, "InvalidProfile", "\229\143\170\232\131\189\228\191\157\229\173\152\229\189\147\229\137\141Profile Draft")
  end
  local loadedDraft = owner.Drafts and owner.Drafts[profileId]
  local loadedVersion = loadedDraft and tonumber(loadedDraft.schemaVersion)
  local overrideVersion = draftOverride and tonumber(draftOverride.schemaVersion)
  if nil ~= loadedVersion and loadedVersion > DRAFT_SCHEMA_VERSION or nil ~= overrideVersion and overrideVersion > DRAFT_SCHEMA_VERSION then
    return Support.Result(false, "UnknownSchema", "Profile Draft\231\137\136\230\156\172\233\171\152\228\186\142\229\189\147\229\137\141\230\148\175\230\140\129\231\137\136\230\156\172\239\188\140\231\166\129\230\173\162\232\166\134\231\155\150")
  end
  local draft = Copy(draftOverride or owner.Drafts[profileId])
  if nil == draft then
    draft = {
      schemaVersion = DRAFT_SCHEMA_VERSION,
      Parameters = {},
      SelectedPresets = {},
      ActionOrderByGm = {},
      ContinuousCheckedByGm = {},
      TriggerCheckedByCommand = {},
      TriggerStateVersion = 1,
      FloatingLayouts = {},
      MinimapPositions = nil,
      Navigation = {}
    }
  end
  draft.schemaVersion = DRAFT_SCHEMA_VERSION
  draft.Parameters = draft.Parameters or {}
  draft.SelectedPresets = draft.SelectedPresets or {}
  draft.ActionOrderByGm = draft.ActionOrderByGm or {}
  draft.ContinuousCheckedByGm = draft.ContinuousCheckedByGm or {}
  draft.TriggerCheckedByCommand = draft.TriggerCheckedByCommand or {}
  draft.TriggerStateVersion = 1
  draft.TriggerConditionByCommand = nil
  draft.triggerConditionByCommand = nil
  draft.FloatingLayouts = draft.FloatingLayouts or {}
  if nil ~= draft.MinimapPositions and type(draft.MinimapPositions) ~= "table" then
    draft.MinimapPositions = nil
  end
  draft.Navigation = draft.Navigation or {}
  local loadManager = not owner.LoadManager and _SP and _SP.LoadManager
  local pathUtil = not owner.PathUtil and _SP and _SP.PathUtil
  if nil == loadManager or nil == pathUtil or nil == pathUtil.DirectoryType or type(loadManager.SaveStringToFile) ~= "function" then
    return Support.Result(false, "SaveFailed", "QAGM Draft\228\191\157\229\173\152\230\142\165\229\143\163\228\184\141\229\143\175\231\148\168")
  end
  if "function" ~= type(Json.encode) then
    return Support.Result(false, "SaveFailed", "QAGM JSON\231\188\150\231\160\129\228\184\141\229\143\175\231\148\168")
  end
  local ok, content = pcall(Json.encode, draft, {indent = true})
  if not ok or type(content) ~= "string" then
    return Support.Result(false, "SaveFailed", "QAGM Draft\231\188\150\231\160\129\229\164\177\232\180\165: " .. tostring(content))
  end
  local encoding = loadManager.EncodingOptions and loadManager.EncodingOptions.ForceUTF8WithoutBOM or nil
  local writeOk, saved = pcall(loadManager.SaveStringToFile, loadManager, GetDraftPath(profileId), content, pathUtil.DirectoryType.Saved, encoding)
  if not writeOk or true ~= saved then
    return Support.Result(false, "SaveFailed", "QAGM Draft\229\134\153\229\133\165\229\164\177\232\180\165: Saved/" .. GetDraftPath(profileId))
  end
  owner.Drafts[profileId] = draft
  owner.PendingNavigationSave = nil
  return {
    Accepted = true,
    Code = "Saved",
    Message = "\229\183\178\228\191\157\229\173\152\229\136\176Saved/" .. GetDraftPath(profileId),
    Path = GetDraftPath(profileId)
  }
end

function DraftState.FlushPendingNavigation(owner)
  if owner.PendingNavigationSave ~= true then
    return Support.Result(true, "AlreadySaved", "\229\175\188\232\136\170\231\138\182\230\128\129\230\178\161\230\156\137\229\190\133\228\191\157\229\173\152\229\143\152\230\155\180")
  end
  local profileId = owner.ActiveProfileId
  if nil == profileId then
    return Support.Result(false, "Unavailable", "\230\178\161\230\156\137\229\143\175\231\148\168Profile")
  end
  local result = owner:SaveDraft(profileId)
  if nil == result or true ~= result.Accepted then
    return result or Support.Result(false, "SaveFailed", "\229\175\188\232\136\170\231\138\182\230\128\129\228\191\157\229\173\152\229\164\177\232\180\165")
  end
  return result
end

function DraftState.SetDraftParameters(owner, profileKey, values, save, presetId)
  local draft = owner:GetActiveDraft()
  if nil == draft then
    return Support.Result(false, "Unavailable", "\230\178\161\230\156\137\229\143\175\231\148\168Profile")
  end
  if type(profileKey) ~= "string" or "" == profileKey then
    return Support.Result(false, "InvalidParameter", "\229\145\189\228\187\164\231\188\186\229\176\145\229\143\175\231\148\168ProfileKey")
  end
  if type(values) ~= "table" then
    return Support.Result(false, "InvalidParameter", "\229\143\130\230\149\176\232\141\137\231\168\191\229\191\133\233\161\187\230\152\175table")
  end
  if nil == owner.CommandByRuntimeKey then
    owner:RefreshCommandIndex()
  end
  local command = owner.CommandByRuntimeKey and owner.CommandByRuntimeKey[profileKey] or nil
  local stableCommands = owner.CommandByProfileKey and owner.CommandByProfileKey[profileKey] or nil
  if nil == command and nil ~= stableCommands then
    if 1 ~= #stableCommands then
      return Support.Result(false, "Ambiguous", "QAGM ProfileKey\230\173\167\228\185\137: " .. profileKey)
    end
    command = stableCommands[1]
  end
  if nil == command then
    local system = _SP and _SP.QAGMSystem
    if nil ~= system and type(system.GetAutomationCommand) == "function" then
      local detail = system:GetAutomationCommand(profileKey)
      command = detail and detail.Success == true and detail.Command or nil
    end
  end
  if nil == command then
    return Support.Result(false, "NotFound", "QAGM\229\145\189\228\187\164\228\184\141\229\173\152\229\156\168")
  end
  local selectedPreset = owner:GetSelectedCommandPreset(command)
  local targetProfileId = owner.ActiveProfileId
  if nil ~= targetProfileId and nil == owner.Drafts[targetProfileId] then
    draft = owner:LoadDraft(targetProfileId)
  elseif nil ~= targetProfileId then
    draft = owner.Drafts[targetProfileId]
  end
  local writable = DraftState.EnsureWritableDraft(draft)
  if nil ~= writable then
    return writable
  end
  local normalized = {}
  if nil ~= command then
    local specs = GetCommandSpecs(command)
    for name, value in pairs(values) do
      local spec = specs[name]
      if nil == spec then
        return Support.Result(false, "InvalidParameter", "\230\156\170\231\159\165\229\143\130\230\149\176: " .. tostring(name))
      end
      local normalizedValue, valid = NormalizeValue(spec, value)
      if not valid then
        return Support.Result(false, "InvalidParameter", "\229\143\130\230\149\176\230\151\160\230\149\136: " .. tostring(name))
      end
      normalized[name] = normalizedValue
    end
  else
    normalized = Copy(values)
  end
  local overlayKey = profileKey
  if nil ~= command then
    local stableKey = command.ProfileKey
    local stableList = nil ~= stableKey and owner.CommandByProfileKey and owner.CommandByProfileKey[stableKey] or nil
    overlayKey = nil ~= stableKey and nil ~= stableList and 1 == #stableList and stableKey or command.Key or command.Id or profileKey
  end
  local previousParameters = Copy(draft.Parameters[overlayKey])
  local hadParameters = nil ~= draft.Parameters[overlayKey]
  local previousPresets = Copy(draft.SelectedPresets or {})
  local presetKey = command.Key or command.ProfileKey
  local previousSelectedPreset = owner.SelectedPresetByCommand and owner.SelectedPresetByCommand[presetKey] or nil
  local selectedPresetId = presetId or selectedPreset and selectedPreset.Id
  local previousRevision = owner.DraftRevision or 0
  draft.Parameters[overlayKey] = normalized
  draft.SelectedPresets = draft.SelectedPresets or {}
  if nil ~= selectedPresetId then
    draft.SelectedPresets[presetKey] = selectedPresetId
  end
  owner.DraftRevision = previousRevision + 1
  local saveResult
  if false ~= save then
    saveResult = owner:SaveDraft(targetProfileId)
    if nil == saveResult or true ~= saveResult.Accepted then
      draft.Parameters[overlayKey] = hadParameters and previousParameters or nil
      draft.SelectedPresets = previousPresets
      owner.DraftRevision = previousRevision
      if nil ~= owner.SelectedPresetByCommand then
        owner.SelectedPresetByCommand[presetKey] = previousSelectedPreset
      end
      if nil ~= saveResult then
        saveResult.SessionApplied = false
      end
      return saveResult
    end
  end
  if nil ~= selectedPresetId then
    owner.SelectedPresetByCommand = owner.SelectedPresetByCommand or {}
    owner.SelectedPresetByCommand[presetKey] = selectedPresetId
  end
  return saveResult or Support.Result(true, "Updated", "\229\143\130\230\149\176\232\141\137\231\168\191\229\183\178\230\155\180\230\150\176")
end

function DraftState.GetEffectiveValues(owner, command, temporaryValues)
  local cache
  if nil == temporaryValues and type(command) == "table" then
    local profileId = owner.ActiveProfileId
    local revision = owner.DraftRevision or 0
    cache = owner.EffectiveValuesCache
    if type(cache) ~= "table" or cache.ProfileId ~= profileId or cache.Revision ~= revision or cache.PresetToken ~= owner.PresetCache then
      cache = {
        ProfileId = profileId,
        Revision = revision,
        PresetToken = owner.PresetCache,
        ValuesByCommand = setmetatable({}, {__mode = "k"})
      }
      owner.EffectiveValuesCache = cache
    end
    if nil ~= cache.ValuesByCommand[command] then
      return Copy(cache.ValuesByCommand[command])
    end
  end
  local specs = GetCommandSpecs(command)
  local selectedPreset = owner:GetSelectedCommandPreset(command)
  local values = {}
  for name, spec in pairs(specs) do
    if nil ~= spec.Default then
      values[name] = spec.Default
    end
  end
  local profile = owner:GetActiveProfile()
  local draft = owner:GetActiveDraft()
  local stableKey = command and command.ProfileKey or nil
  local stableCommands = type(stableKey) == "string" and owner.CommandByProfileKey and owner.CommandByProfileKey[stableKey] or nil
  local hasUniqueStableKey = nil ~= stableCommands and 1 == #stableCommands
  
  local function apply(source, sourceName)
    if type(source) ~= "table" then
      return
    end
    for name, value in pairs(source) do
      local spec = specs[name]
      if nil == spec then
        AddDiagnostic(owner, sourceName .. "\229\140\133\229\144\171\230\156\170\231\159\165\229\143\130\230\149\176 " .. tostring(name) .. " Command=" .. tostring(command.ProfileKey))
      else
        local normalizedValue, valid = NormalizeValue(spec, value)
        if not valid then
          AddDiagnostic(owner, sourceName .. "\229\143\130\230\149\176\230\151\160\230\149\136 " .. tostring(name) .. " Command=" .. tostring(command.ProfileKey))
        else
          values[name] = normalizedValue
        end
      end
    end
  end
  
  local overlayKey = hasUniqueStableKey and stableKey or command and (command.Key or command.Id) or nil
  local presetProfile = nil ~= selectedPreset and selectedPreset.ProfileId ~= nil and owner.ProfileById[selectedPreset.ProfileId] or profile
  local profileValues = nil ~= selectedPreset and selectedPreset.Parameters or nil
  if nil == profileValues and nil ~= presetProfile then
    local profileParameters = presetProfile.Parameters or {}
    profileValues = hasUniqueStableKey and profileParameters[stableKey] or nil == stableKey and nil ~= overlayKey and profileParameters[overlayKey]
  end
  apply(profileValues, nil ~= selectedPreset and "ProfilePreset" or "Profile")
  local draftValues = draft and (draft.Parameters[command.Key] or overlayKey and draft.Parameters[overlayKey]) or nil
  apply(draftValues, "ProfileDraft")
  apply(temporaryValues, "Button\228\184\180\230\151\182\232\166\134\231\155\150")
  if nil ~= cache then
    cache.PresetToken = owner.PresetCache
    cache.ValuesByCommand[command] = Copy(values)
  end
  return values
end

function DraftState.GetNavigationState(owner)
  local draft = owner:GetActiveDraft()
  return nil ~= draft and Copy(draft.Navigation or {}) or {}
end

function DraftState.SetNavigationState(owner, state, save)
  local draft = owner:GetActiveDraft()
  if nil == draft or type(state) ~= "table" then
    return Support.Result(false, "Unavailable", "\230\178\161\230\156\137\229\143\175\231\148\168Profile")
  end
  local writable = DraftState.EnsureWritableDraft(draft)
  if nil ~= writable then
    return writable
  end
  if nil ~= state.categoryKey and type(state.categoryKey) ~= "string" or nil ~= state.tabKey and "string" ~= type(state.tabKey) then
    return Support.Result(false, "InvalidNavigation", "\229\175\188\232\136\170\233\148\174\229\191\133\233\161\187\230\152\175\229\173\151\231\172\166\228\184\178")
  end
  local previous = Copy(draft.Navigation or {})
  local previousRevision = owner.DraftRevision or 0
  local previousPending = owner.PendingNavigationSave
  draft.Navigation = {
    categoryKey = state.categoryKey,
    tabKey = state.tabKey
  }
  owner.DraftRevision = (owner.DraftRevision or 0) + 1
  owner.PendingNavigationSave = true
  if false ~= save then
    local result = owner:SaveDraft(owner.ActiveProfileId)
    if nil == result or true ~= result.Accepted then
      draft.Navigation = previous
      owner.DraftRevision = previousRevision
      owner.PendingNavigationSave = previousPending
      if nil ~= result then
        result.SessionApplied = false
      end
    end
    return result
  end
  return Support.Result(true, "Updated", "\229\175\188\232\136\170\231\138\182\230\128\129\229\183\178\230\155\180\230\150\176")
end

function DraftState.GetFloatingLayout(owner, key)
  local draft = owner:GetActiveDraft()
  local layout = draft and draft.FloatingLayouts and draft.FloatingLayouts[tostring(key)] or nil
  return type(layout) == "table" and Copy(layout) or nil
end

function DraftState.SetFloatingLayout(owner, key, layout, save)
  local draft = owner:GetActiveDraft()
  if nil == draft or nil == key or type(layout) ~= "table" then
    return Support.Result(false, "InvalidLayout", "\230\181\174\231\170\151\229\184\131\229\177\128\229\143\130\230\149\176\230\151\160\230\149\136")
  end
  local writable = DraftState.EnsureWritableDraft(draft)
  if nil ~= writable then
    return writable
  end
  local layoutKey = tostring(key)
  local previousLayout = draft.FloatingLayouts[layoutKey]
  local hadLayout = nil ~= previousLayout
  local previousRevision = owner.DraftRevision or 0
  draft.FloatingLayouts[layoutKey] = Copy(layout)
  owner.DraftRevision = previousRevision + 1
  if false ~= save then
    local result = owner:SaveDraft(owner.ActiveProfileId)
    if nil == result or result.Accepted ~= true then
      draft.FloatingLayouts[layoutKey] = hadLayout and previousLayout or nil
      owner.DraftRevision = previousRevision
      if nil ~= result then
        result.SessionApplied = false
      end
    end
    return result
  end
  return Support.Result(true, "Updated", "\230\181\174\231\170\151\229\184\131\229\177\128\229\183\178\230\155\180\230\150\176")
end

return DraftState
