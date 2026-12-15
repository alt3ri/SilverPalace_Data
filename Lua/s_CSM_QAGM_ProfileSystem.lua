local Support = require("Module/CommonSubModule/SubModule_QAGM/QAGMSupport")
local Copy = Support.Copy
local Source = require("Module/CommonSubModule/SubModule_QAGM/ModuleSystem/Profile/QAGMProfileSource")
local DraftState = require("Module/CommonSubModule/SubModule_QAGM/ModuleSystem/Profile/QAGMProfileDraftState")
local CommandState = require("Module/CommonSubModule/SubModule_QAGM/ModuleSystem/Profile/QAGMProfileCommandState")
local MinimapPosition = require("Module/CommonSubModule/SubModule_QAGM/ModuleSystem/Profile/QAGMMinimapPosition")
local AddDiagnostic = Source.AddDiagnostic
local QAGMProfileSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function QAGMProfileSystem:BuildCommandPresets(command)
  return Source.BuildCommandPresets(self, command)
end

function QAGMProfileSystem:GetCommandPresets(command)
  return Copy(self:BuildCommandPresets(command))
end

function QAGMProfileSystem:FindCommand(commandKey)
  return Source.FindCommand(self, commandKey)
end

function QAGMProfileSystem:GetSelectedCommandPreset(command)
  return Copy(DraftState.GetSelectedCommandPreset(self, command))
end

function QAGMProfileSystem:SelectCommandPreset(commandKey, presetId, save)
  return DraftState.SelectCommandPreset(self, commandKey, presetId, save)
end

function QAGMProfileSystem:OnInitialize()
  self.IsActive = true
  self.Profiles = {}
  self.ProfileById = {}
  self.Drafts = {}
  self.Diagnostics = {}
  self.ActiveProfileId = nil
  self.SelectedPresetByCommand = {}
  self.LegacyMigrationAttempted = false
  self.DraftRevision = 0
  self:RefreshCommandIndex()
  self:ScanProfiles()
end

function QAGMProfileSystem:OnUnInitialize()
  if self.IsActive then
    local persisted = DraftState.FlushPendingNavigation(self)
    if nil == persisted or persisted.Accepted ~= true then
      AddDiagnostic(self, persisted and persisted.Message or "\229\175\188\232\136\170\231\138\182\230\128\129\228\191\157\229\173\152\229\164\177\232\180\165")
    end
  end
  self.IsActive = false
  self.Profiles = nil
  self.ProfileById = nil
  self.Drafts = nil
  self.Diagnostics = nil
  self.CommandByRuntimeKey = nil
  self.PresetCache = nil
  self.CommandByProfileKey = nil
  self.AmbiguousProfileKeys = nil
  self.ActiveProfileId = nil
  self.SelectedPresetByCommand = nil
  self.DraftRevision = nil
end

function QAGMProfileSystem:GetStableIdAllocator()
  return self.ParentSubModule and self.ParentSubModule:GetSubModuleSystem("QAGMStableIdAllocator") or nil
end

function QAGMProfileSystem:GetCommandGmId(command)
  return CommandState.GetCommandGmId(self, command)
end

function QAGMProfileSystem:ReloadProfiles()
  if not self.IsActive then
    return false, "QAGM ProfileSystem\230\156\170\230\191\128\230\180\187"
  end
  local persisted = DraftState.FlushPendingNavigation(self)
  if nil == persisted or persisted.Accepted ~= true then
    return false, persisted and persisted.Message or "\229\175\188\232\136\170\231\138\182\230\128\129\228\191\157\229\173\152\229\164\177\232\180\165"
  end
  local previous = {
    Profiles = self.Profiles,
    ProfileById = self.ProfileById,
    Drafts = self.Drafts,
    ActiveProfileId = self.ActiveProfileId,
    SelectedPresetByCommand = self.SelectedPresetByCommand,
    Diagnostics = self.Diagnostics,
    LegacyMigrationAttempted = self.LegacyMigrationAttempted,
    DraftRevision = self.DraftRevision,
    CommandByRuntimeKey = self.CommandByRuntimeKey,
    PresetCache = self.PresetCache,
    CommandByProfileKey = self.CommandByProfileKey,
    AmbiguousProfileKeys = self.AmbiguousProfileKeys
  }
  self.Profiles = {}
  self.ProfileById = {}
  self.Drafts = {}
  self.ActiveProfileId = nil
  self.SelectedPresetByCommand = {}
  self.Diagnostics = {}
  self.LegacyMigrationAttempted = false
  self.DraftRevision = 0
  local callOk, scanOk, scanError = xpcall(function()
    self:RefreshCommandIndex()
    return self:ScanProfiles(true)
  end, debug.traceback)
  if not callOk or true ~= scanOk then
    self.Profiles = previous.Profiles
    self.ProfileById = previous.ProfileById
    self.Drafts = previous.Drafts
    self.ActiveProfileId = previous.ActiveProfileId
    self.SelectedPresetByCommand = previous.SelectedPresetByCommand
    self.Diagnostics = previous.Diagnostics
    self.LegacyMigrationAttempted = previous.LegacyMigrationAttempted
    self.DraftRevision = previous.DraftRevision
    self.CommandByRuntimeKey = previous.CommandByRuntimeKey
    self.PresetCache = previous.PresetCache
    self.CommandByProfileKey = previous.CommandByProfileKey
    self.AmbiguousProfileKeys = previous.AmbiguousProfileKeys
    local failure = callOk and scanError or scanOk
    return false, failure or "Profile\230\137\171\230\143\143\229\164\177\232\180\165\239\188\140\229\183\178\228\191\157\231\149\153\229\189\147\229\137\141\233\133\141\231\189\174"
  end
  return true, nil
end

function QAGMProfileSystem:RefreshCommandIndex()
  return Source.RefreshCommandIndex(self)
end

function QAGMProfileSystem:ScanProfiles(strict)
  local readOk = Source.ReadProfiles(self)
  if false == readOk and true == strict then
    return false, "Profile\230\137\171\230\143\143\229\164\177\232\180\165"
  end
  if 0 == #self.Profiles then
    local profile = {
      Id = "default",
      DisplayName = "\233\187\152\232\174\164Profile",
      Default = true,
      Parameters = {},
      Commands = {},
      Buttons = {},
      BuiltIn = true,
      FileName = "\229\134\133\231\189\174\233\187\152\232\174\164\229\128\188",
      FilePath = "<built-in>"
    }
    self.Profiles[1], self.ProfileById.default = profile, profile
  end
  self:ValidateProfileReferences()
  local defaults = {}
  for i = 1, #self.Profiles do
    if self.Profiles[i].Default then
      defaults[#defaults + 1] = self.Profiles[i]
    end
  end
  local selected
  if 1 == #defaults then
    selected = defaults[1]
  else
    selected = self.Profiles[1]
    AddDiagnostic(self, 0 == #defaults and "\230\178\161\230\156\137\229\148\175\228\184\128default Profile\239\188\140\229\183\178\228\189\191\231\148\168\230\142\146\229\186\143\233\166\150\233\161\185" or "\229\173\152\229\156\168\229\164\154\228\184\170default Profile\239\188\140\229\183\178\228\189\191\231\148\168\230\142\146\229\186\143\233\166\150\233\161\185")
  end
  local selectedOk, selectedError = self:SelectProfile(selected.Id)
  if not selectedOk and true == strict then
    return false, selectedError or "Profile\233\128\137\230\139\169\229\164\177\232\180\165"
  end
  return true, nil
end

function QAGMProfileSystem:ValidateProfileReferences()
  return Source.ValidateProfileReferences(self)
end

function QAGMProfileSystem:GetProfiles()
  return Copy(self.Profiles or {})
end

function QAGMProfileSystem:GetDiagnostics()
  return Copy(self.Diagnostics or {})
end

function QAGMProfileSystem:GetActiveProfile()
  return self.ActiveProfileId and self.ProfileById[self.ActiveProfileId] or nil
end

function QAGMProfileSystem:GetActiveProfileId()
  return self.ActiveProfileId
end

function QAGMProfileSystem:LoadDraft(profileId)
  return DraftState.LoadDraft(self, profileId)
end

function QAGMProfileSystem:TryMigrateLegacyDraft(profileId, draft)
  return DraftState.TryMigrateLegacyDraft(self, profileId, draft)
end

function QAGMProfileSystem:SelectProfile(profileId)
  if profileId == self.ActiveProfileId then
    if self.Drafts[profileId] == nil then
      self:LoadDraft(profileId)
    end
    return true, nil
  end
  if nil == self.ProfileById[profileId] then
    return false, "Profile\228\184\141\229\173\152\229\156\168: " .. tostring(profileId)
  end
  if self.ActiveProfileId ~= profileId then
    local persisted = DraftState.FlushPendingNavigation(self)
    if nil == persisted or persisted.Accepted ~= true then
      return false, persisted and persisted.Message or "\229\175\188\232\136\170\231\138\182\230\128\129\228\191\157\229\173\152\229\164\177\232\180\165"
    end
  end
  self.ActiveProfileId = profileId
  local draft = self.Drafts[profileId] or self:LoadDraft(profileId)
  self.SelectedPresetByCommand = Copy(draft.SelectedPresets or {})
  self.DraftRevision = (self.DraftRevision or 0) + 1
  return true, nil
end

function QAGMProfileSystem:GetDraftRevision()
  return self.DraftRevision or 0
end

function QAGMProfileSystem:GetActiveDraft()
  if self.ActiveProfileId == nil then
    return nil
  end
  return self.Drafts[self.ActiveProfileId] or self:LoadDraft(self.ActiveProfileId)
end

function QAGMProfileSystem:SaveDraft(profileId, draftOverride)
  return DraftState.SaveDraft(self, profileId, draftOverride)
end

function QAGMProfileSystem:FlushPendingNavigation()
  return DraftState.FlushPendingNavigation(self)
end

function QAGMProfileSystem:SetDraftParameters(profileKey, values, save, presetId)
  return DraftState.SetDraftParameters(self, profileKey, values, save, presetId)
end

function QAGMProfileSystem:ResolveCommandReference(profileKey)
  return Source.ResolveCommandReference(self, profileKey)
end

function QAGMProfileSystem:GetEffectiveValues(command, temporaryValues)
  return DraftState.GetEffectiveValues(self, command, temporaryValues)
end

function QAGMProfileSystem:GetMinimapPositions(command)
  return MinimapPosition.GetEffective(self, command)
end

function QAGMProfileSystem:SaveMinimapPosition(position, index, command)
  return MinimapPosition.Save(self, position, index, command)
end

function QAGMProfileSystem:SaveMinimapPositions(positions, cursorId, command, reservedIds)
  return MinimapPosition.SaveList(self, positions, cursorId, command, reservedIds)
end

function QAGMProfileSystem:GetMinimapCursor(command)
  return MinimapPosition.GetCursor(self, command)
end

function QAGMProfileSystem:GetMinimapSelection(command)
  return MinimapPosition.GetSelection(self, command)
end

function QAGMProfileSystem:SetMinimapCursor(command, positionId)
  return MinimapPosition.SetCursor(self, command, positionId)
end

function QAGMProfileSystem:ValidateTemporaryValues(command, temporaryValues)
  return Source.ValidateTemporaryValues(self, command, temporaryValues)
end

function QAGMProfileSystem:GetActionOrder(command)
  return CommandState.GetActionOrder(self, command)
end

function QAGMProfileSystem:SetActionOrder(command, actionIds, save)
  return CommandState.SetActionOrder(self, command, actionIds, save)
end

function QAGMProfileSystem:MoveAction(command, actionId, direction, save)
  return CommandState.MoveAction(self, command, actionId, direction, save)
end

function QAGMProfileSystem:ResetActionOrder(command, save)
  return CommandState.ResetActionOrder(self, command, save)
end

function QAGMProfileSystem:MakeContinuousKey(profileId, gmId)
  return CommandState.MakeContinuousKey(self, profileId, gmId)
end

function QAGMProfileSystem:GetContinuousDraft(profileId)
  return CommandState.GetContinuousDraft(self, profileId)
end

function QAGMProfileSystem:GetContinuousChecked(gmId, declarationDefault, profileId)
  return CommandState.GetContinuousChecked(self, gmId, declarationDefault, profileId)
end

function QAGMProfileSystem:GetTriggerChecked(commandKey, declarationDefault, profileId)
  return CommandState.GetTriggerChecked(self, commandKey, declarationDefault, profileId)
end

function QAGMProfileSystem:HasContinuousCheckedOverride(gmId, profileId)
  return CommandState.HasContinuousCheckedOverride(self, gmId, profileId)
end

function QAGMProfileSystem:GetNavigationState()
  return DraftState.GetNavigationState(self)
end

function QAGMProfileSystem:SetNavigationState(state, save)
  return DraftState.SetNavigationState(self, state, save)
end

function QAGMProfileSystem:SetContinuousChecked(gmId, checked, save, profileId)
  return CommandState.SetContinuousChecked(self, gmId, checked, save, profileId)
end

local function SynchronizeTrigger(owner, commandKey)
  local system = owner.ParentSubModule and owner.ParentSubModule:GetSubModuleSystem("QAGMTriggerSystem")
  if nil == system or type(system.OnCommandChanged) ~= "function" then
    return Support.Result(false, "Unavailable", "QAGM\232\167\166\229\143\145\230\156\141\229\138\161\228\184\141\229\143\175\231\148\168")
  end
  local ok, result = pcall(system.OnCommandChanged, system, commandKey)
  if not ok then
    return Support.Result(false, "TriggerUpdateFailed", tostring(result))
  end
  return result or Support.Result(false, "TriggerUpdateFailed", "QAGM\232\167\166\229\143\145\230\156\141\229\138\161\230\156\170\232\191\148\229\155\158\231\187\147\230\158\156")
end

function QAGMProfileSystem:SetTriggerChecked(commandKey, checked, save, profileId)
  if false == save then
    return CommandState.SetTriggerChecked(self, commandKey, checked, false, profileId)
  end
  local targetProfileId = profileId or self.ActiveProfileId
  if nil == targetProfileId or targetProfileId ~= self.ActiveProfileId then
    return Support.Result(false, "InvalidProfile", "\229\143\170\232\131\189\228\191\157\229\173\152\229\189\147\229\137\141Profile\232\167\166\229\143\145\232\174\190\231\189\174")
  end
  if true ~= checked then
    local saved = CommandState.SetTriggerChecked(self, commandKey, false, true, targetProfileId)
    if not saved or true ~= saved.Accepted or saved.Code == "Unchanged" then
      return saved
    end
    local stopped = SynchronizeTrigger(self, commandKey)
    if true ~= stopped.Accepted then
      stopped.Persisted = true
      return stopped
    end
    return saved
  end
  local previous = Copy(self:GetActiveDraft())
  local revision = self.DraftRevision or 0
  local staged = CommandState.SetTriggerChecked(self, commandKey, true, false, targetProfileId)
  if not staged or true ~= staged.Accepted or staged.Code == "Unchanged" then
    return staged
  end
  local started = SynchronizeTrigger(self, commandKey)
  local result = started
  if true == started.Accepted then
    result = self:SaveDraft(targetProfileId)
  end
  if result and true == result.Accepted then
    return result
  end
  self.Drafts[targetProfileId] = previous
  self.DraftRevision = revision
  local rollback = SynchronizeTrigger(self, commandKey)
  result = result or Support.Result(false, "SaveFailed", "\232\167\166\229\143\145\232\174\190\231\189\174\228\191\157\229\173\152\229\164\177\232\180\165")
  result.SessionApplied = false
  if true ~= rollback.Accepted then
    result.RollbackError = rollback.Message
    result.Message = tostring(result.Message) .. "\239\188\155\232\167\166\229\143\145\228\187\187\229\138\161\229\155\158\230\187\154\229\164\177\232\180\165\239\188\154" .. tostring(rollback.Message)
  end
  return result
end

function QAGMProfileSystem:GetFloatingLayout(key)
  return DraftState.GetFloatingLayout(self, key)
end

function QAGMProfileSystem:SetFloatingLayout(key, layout, save)
  return DraftState.SetFloatingLayout(self, key, layout, save)
end

function QAGMProfileSystem:GetCommandButtons(command, options)
  return CommandState.GetCommandButtons(self, command, options)
end

return QAGMProfileSystem
