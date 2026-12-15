local QAGMOperator = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local BUILTIN_MACRO_MODULE = "Global/GlobalSystem/AutomationSystem/QAGM/Config/QAGMBuiltInMacro"
local BUILTIN_MACRO_OWNER = "qagm"
local Support = require("Module/CommonSubModule/SubModule_QAGM/QAGMSupport")
local ParameterSource = require("Module/CommonSubModule/SubModule_QAGM/ModuleSystem/Profile/QAGMProfileSource")
local RequestGate = require("Module/CommonSubModule/SubModule_QAGM/QAGMRequestGate")
local CommandRunner = require("Global/GlobalSystem/AutomationSystem/QAGM/Core/QAGMCommandRunner").New()

function QAGMOperator:OnInitialize()
  self.IsActive = true
  self.LastResult = nil
  self.StateListeners = {}
  self.ResultListeners = {}
  self.RestoredContinuous = {}
  self.RequestGateResetPending = false
  self:ResetRequestGate()
end

function QAGMOperator:ResetRequestGate()
  if self.RequestGate ~= nil then
    local ok, destroyed = pcall(self.RequestGate.Destroy, self.RequestGate)
    if not ok or false == destroyed then
      self.RequestGateResetPending = true
      return false
    end
    self.RequestGate = nil
  end
  self.RequestGate = RequestGate.New(function(result, source)
    if self.IsActive then
      self:ReportResult(result, source)
    end
  end)
  self.RequestGateResetPending = false
  return true
end

function QAGMOperator:OnActive()
  if self.IsActive ~= true or self.ParentSubModule == nil then
    return
  end
  self.ParentSubModule:OpenEntrance()
  self:RestoreContinuousForActiveProfile()
end

function QAGMOperator:OnUnInitialize()
  self.IsActive = false
  local gateDestroyed = true
  if self.RequestGate ~= nil then
    local ok, destroyed = pcall(self.RequestGate.Destroy, self.RequestGate)
    gateDestroyed = ok and false ~= destroyed
    if gateDestroyed then
      self.RequestGate = nil
    end
  end
  self.StateListeners = {}
  self.ResultListeners = {}
  local trigger = self.ParentSubModule and self.ParentSubModule:GetSubModuleSystem("QAGMTriggerSystem") or nil
  if nil ~= trigger and type(trigger.Unregister) == "function" then
    trigger:Unregister()
  end
  local profiles = self:GetProfileSystem()
  local execution = self:GetExecutionService()
  if nil ~= profiles and nil ~= execution and "function" == type(execution.StopAllForProfile) then
    execution:StopAllForProfile(profiles:GetActiveProfileId(), "operator_destroyed")
  end
  local registry = self:GetMacroRegistry()
  if nil ~= registry and "function" == type(registry.UnregisterOwner) then
    registry:UnregisterOwner(BUILTIN_MACRO_OWNER)
  end
  self.IsActive = false
  self.LastResult = nil
  return gateDestroyed
end

function QAGMOperator:RegisterBuiltInMacros(panelContext)
  local registry = self:GetMacroRegistry()
  local system = _SP.QAGMSystem
  if nil == registry or nil == system or type(system.GetCatalog) ~= "function" then
    return {
      Accepted = false,
      Code = "Unavailable",
      Message = "QAGM\229\174\143\230\179\168\229\134\140\230\156\141\229\138\161\228\184\141\229\143\175\231\148\168"
    }
  end
  local catalog = system:GetCatalog()
  if nil == catalog or catalog.Success ~= true then
    return {
      Accepted = false,
      Code = "Unavailable",
      Message = "QAGM\231\155\174\229\189\149\228\184\141\229\143\175\231\148\168"
    }
  end
  local automationCatalog = "function" == type(system.GetAutomationCommands) and system:GetAutomationCommands() or nil
  registry:UnregisterOwner(BUILTIN_MACRO_OWNER)
  local macro = require(BUILTIN_MACRO_MODULE)
  return macro.RegisterAll({
    Registry = registry,
    Catalog = catalog,
    AutomationCatalog = automationCatalog,
    Panel = panelContext and panelContext.Panel or nil,
    Operator = self,
    State = panelContext and (panelContext.State or panelContext.ProductionState),
    Context = panelContext and {
      EventRouter = panelContext.EventRouter
    }
  })
end

function QAGMOperator:GetProfileSystem()
  return self.ParentSubModule and self.ParentSubModule:GetSubModuleSystem("QAGMProfileSystem") or nil
end

function QAGMOperator:GetStableIdAllocator()
  return self.ParentSubModule and self.ParentSubModule:GetSubModuleSystem("QAGMStableIdAllocator") or nil
end

function QAGMOperator:GetMacroRegistry()
  return self.ParentSubModule and self.ParentSubModule:GetSubModuleSystem("QAGMMacroRegistry") or nil
end

function QAGMOperator:GetExecutionService()
  return self.ParentSubModule and self.ParentSubModule:GetSubModuleSystem("QAGMExecutionService") or nil
end

function QAGMOperator:GetTriggerSystem()
  return self.ParentSubModule and self.ParentSubModule:GetSubModuleSystem("QAGMTriggerSystem") or nil
end

function QAGMOperator:GetProfiles()
  local profiles = self:GetProfileSystem()
  return profiles and profiles:GetProfiles() or {}
end

function QAGMOperator:ReloadProfiles()
  local profiles = self:GetProfileSystem()
  if nil == profiles or type(profiles.ReloadProfiles) ~= "function" then
    return {
      Accepted = false,
      Code = "Unavailable",
      Message = "QAGM ProfileSystem\228\184\141\229\143\175\231\148\168"
    }
  end
  local execution = self:GetExecutionService()
  local previousProfileId = profiles:GetActiveProfileId()
  local ok, reason = profiles:ReloadProfiles()
  if not ok then
    return {
      Accepted = false,
      Code = "Unavailable",
      Message = reason or "QAGM\229\143\130\230\149\176\233\133\141\231\189\174\232\175\187\229\143\150\229\164\177\232\180\165"
    }
  end
  if nil ~= execution and "function" == type(execution.StopAllForProfile) then
    execution:StopAllForProfile(previousProfileId, "profile_reload")
  end
  local gateReset = self:ResetRequestGate()
  if false == gateReset then
    return {
      Accepted = false,
      Code = "CleanupFailed",
      Message = "QAGM\232\175\183\230\177\130\233\151\168\230\184\133\231\144\134\229\164\177\232\180\165\239\188\140\232\175\183\231\168\141\229\144\142\233\135\141\232\175\149"
    }
  end
  self.RestoredContinuous = {}
  self:RestoreContinuousForActiveProfile()
  local trigger = self.ParentSubModule and self.ParentSubModule:GetSubModuleSystem("QAGMTriggerSystem") or nil
  if nil ~= trigger and "function" == type(trigger.OnProfileChanged) then
    trigger:OnProfileChanged()
  end
  self:NotifyStateChanged({Kind = "profile"})
  return {
    Accepted = true,
    Code = "ProfilesReloaded",
    Message = "QAGM\229\143\130\230\149\176\233\133\141\231\189\174\229\183\178\233\135\141\230\150\176\232\175\187\229\143\150"
  }
end

function QAGMOperator:GetActiveProfileId()
  local profiles = self:GetProfileSystem()
  return profiles and profiles:GetActiveProfileId() or nil
end

function QAGMOperator:SelectProfile(profileId)
  local profiles = self:GetProfileSystem()
  if nil == profiles then
    return {
      Accepted = false,
      Code = "Unavailable",
      Message = "QAGM ProfileSystem\228\184\141\229\143\175\231\148\168"
    }
  end
  local known = false
  for _, profile in ipairs(profiles:GetProfiles() or {}) do
    if profile.Id == profileId then
      known = true
      break
    end
  end
  if not known then
    return {
      Accepted = false,
      Code = "NotFound",
      Message = "Profile\228\184\141\229\173\152\229\156\168: " .. tostring(profileId)
    }
  end
  local previousProfileId = profiles:GetActiveProfileId()
  local execution = self:GetExecutionService()
  local selected, reason = profiles:SelectProfile(profileId)
  if not selected then
    return {
      Accepted = false,
      Code = "NotFound",
      Message = reason
    }
  end
  if previousProfileId ~= profileId or self.RequestGateResetPending == true then
    if nil ~= previousProfileId and nil ~= execution and type(execution.StopAllForProfile) == "function" then
      execution:StopAllForProfile(previousProfileId, "profile_changed")
    end
    self.RestoredContinuous = {}
    local gateReset = self:ResetRequestGate()
    if false == gateReset then
      return {
        Accepted = false,
        Code = "CleanupFailed",
        Message = "QAGM\232\175\183\230\177\130\233\151\168\230\184\133\231\144\134\229\164\177\232\180\165\239\188\140\232\175\183\231\168\141\229\144\142\233\135\141\232\175\149"
      }
    end
  end
  self:RestoreContinuousForActiveProfile()
  local trigger = self.ParentSubModule and self.ParentSubModule:GetSubModuleSystem("QAGMTriggerSystem") or nil
  if previousProfileId ~= profileId and nil ~= trigger then
    trigger:OnProfileChanged()
  end
  self:NotifyStateChanged({Kind = "profile"})
  return {
    Accepted = true,
    Code = "Selected",
    Message = "Profile\229\183\178\229\136\135\230\141\162"
  }
end

function QAGMOperator:SaveParameters(profileKey, values, presetId)
  local profiles = self:GetProfileSystem()
  if nil == profiles then
    return {
      Accepted = false,
      Code = "Unavailable",
      Message = "QAGM ProfileSystem\228\184\141\229\143\175\231\148\168"
    }
  end
  return profiles:SetDraftParameters(profileKey, values, true, presetId)
end

function QAGMOperator:GetEffectiveValues(command, temporaryValues)
  local profiles = self:GetProfileSystem()
  if nil == profiles then
    local values = {}
    for i = 1, #(command and command.ParameterSpecs or {}) do
      local spec = command.ParameterSpecs[i]
      if nil ~= spec.Default then
        values[spec.Name] = spec.Default
      end
    end
    for name, value in pairs(temporaryValues or {}) do
      values[name] = value
    end
    return values
  end
  return profiles:GetEffectiveValues(command, temporaryValues)
end

function QAGMOperator:GetCommandButtons(command, options)
  local profiles = self:GetProfileSystem()
  if nil ~= profiles and type(profiles.GetCommandButtons) == "function" then
    return profiles:GetCommandButtons(command, options)
  end
  return command and command.Buttons or {}
end

function QAGMOperator:GetCommandActionState(command, actionName, context)
  return CommandRunner:GetActionState(command, actionName, context) or {}
end

function QAGMOperator:GetActionOrder(command)
  local profiles = self:GetProfileSystem()
  return nil ~= profiles and profiles:GetActionOrder(command) or {}
end

function QAGMOperator:GetNavigationState()
  local profiles = self:GetProfileSystem()
  return nil ~= profiles and type(profiles.GetNavigationState) == "function" and profiles:GetNavigationState() or {}
end

function QAGMOperator:SetNavigationState(state)
  local profiles = self:GetProfileSystem()
  if nil == profiles or type(profiles.SetNavigationState) ~= "function" then
    return {
      Accepted = false,
      Code = "Unavailable",
      Message = "QAGM ProfileSystem\228\184\141\229\143\175\231\148\168"
    }
  end
  return profiles:SetNavigationState(state, true)
end

function QAGMOperator:MoveAction(command, actionId, direction)
  local profiles = self:GetProfileSystem()
  if nil == profiles then
    return {
      Accepted = false,
      Code = "Unavailable",
      Message = "QAGM ProfileSystem\228\184\141\229\143\175\231\148\168"
    }
  end
  return profiles:MoveAction(command, actionId, direction, true)
end

function QAGMOperator:ResetActionOrder(command)
  local profiles = self:GetProfileSystem()
  if nil == profiles then
    return {
      Accepted = false,
      Code = "Unavailable",
      Message = "QAGM ProfileSystem\228\184\141\229\143\175\231\148\168"
    }
  end
  return profiles:ResetActionOrder(command, true)
end

function QAGMOperator:GetContinuousChecked(gmId, defaultChecked)
  local profiles = self:GetProfileSystem()
  local service = self:GetExecutionService()
  if nil == profiles or nil == service then
    return false
  end
  local task = service:GetTask(profiles:GetActiveProfileId(), gmId)
  return nil ~= task and task.state == "Running"
end

function QAGMOperator:GetContinuousDeclaration(command)
  local declaration = command and (command.Continuous or command.continuous) or nil
  local profiles = self:GetProfileSystem()
  local gmId = profiles and profiles:GetCommandGmId(command) or nil
  return declaration, gmId
end

function QAGMOperator:_SetContinuousChecked(gmId, checked, declaration, context, restored)
  local profiles = self:GetProfileSystem()
  local service = self:GetExecutionService()
  if nil == profiles or nil == service then
    return {
      Accepted = false,
      Code = "Unavailable",
      Message = "QAGM\230\140\129\231\187\173\230\137\167\232\161\140\230\156\141\229\138\161\228\184\141\229\143\175\231\148\168"
    }
  end
  local profileId = profiles:GetActiveProfileId()
  if nil == profileId then
    return {
      Accepted = false,
      Code = "Unavailable",
      Message = "\230\178\161\230\156\137\229\143\175\231\148\168Profile"
    }
  end
  if type(profiles.MakeContinuousKey) == "function" and nil == profiles:MakeContinuousKey(profileId, gmId) then
    return {
      Accepted = false,
      Code = "InvalidGmId",
      Message = "\230\178\161\230\156\137\230\156\137\230\149\136gmId"
    }
  end
  local enabled = true == checked
  local normalized = service.ValidateDeclaration and select(1, service:ValidateDeclaration(declaration)) or nil
  local previousChecked = profiles.GetContinuousChecked and profiles:GetContinuousChecked(gmId, normalized and true == normalized.defaultChecked or false, profileId) or false
  local previousTask = service.GetTask and service:GetTask(profileId, gmId) or nil
  
  local function RestoreDraftState()
    return profiles:SetContinuousChecked(gmId, previousChecked, false, profileId)
  end
  
  local stateResult = profiles:SetContinuousChecked(gmId, enabled, false, profileId)
  if nil == stateResult or stateResult.Accepted ~= true then
    return stateResult
  end
  if enabled then
    local startResult = service:StartContinuous(profileId, gmId, declaration, context, true == restored)
    if nil == startResult or startResult.Accepted ~= true then
      RestoreDraftState()
      local rollback = profiles:SaveDraft(profileId)
      if nil == rollback or rollback.Accepted ~= true then
        startResult = startResult or {
          Accepted = false,
          Code = "Unavailable",
          Message = "\230\140\129\231\187\173\230\137\167\232\161\140\229\144\175\229\138\168\229\164\177\232\180\165"
        }
        startResult.RollbackSave = rollback
        startResult.RollbackSaveFailed = true
      else
        startResult.CheckedRolledBack = true
      end
      return startResult
    end
    local result = profiles:SaveDraft(profileId)
    if nil == result or result.Accepted ~= true then
      if nil == previousTask then
        service:StopContinuous(profileId, gmId, "save_failed")
      elseif previousTask.state == "Paused" and "function" == type(service.PauseContinuous) then
        service:PauseContinuous(profileId, gmId)
      end
      RestoreDraftState()
      if nil ~= result then
        result.SessionApplied = false
        result.CheckedRolledBack = true
      end
    end
    return result
  end
  local result = profiles:SaveDraft(profileId)
  if nil == result or result.Accepted ~= true then
    RestoreDraftState()
    if nil ~= result then
      result.SessionApplied = false
      result.CheckedRolledBack = true
    end
    return result
  end
  local stopResult = service:StopContinuous(profileId, gmId, "unchecked")
  if nil == stopResult or stopResult.Accepted ~= true then
    RestoreDraftState()
    local rollback = profiles:SaveDraft(profileId)
    stopResult = stopResult or {
      Accepted = false,
      Code = "Unavailable",
      Message = "\230\140\129\231\187\173\230\137\167\232\161\140\229\129\156\230\173\162\229\164\177\232\180\165"
    }
    stopResult.RollbackSave = rollback
    stopResult.CheckedRolledBack = nil ~= rollback and rollback.Accepted == true
    stopResult.RollbackSaveFailed = not stopResult.CheckedRolledBack
    return stopResult
  end
  return result
end

function QAGMOperator:SetContinuousChecked(gmId, checked, declaration, context, restored)
  local result = self:_SetContinuousChecked(gmId, checked, declaration, context, restored)
  self:NotifyStateChanged({
    Kind = "continuous",
    GmId = gmId,
    Result = result,
    Checked = self:GetContinuousChecked(gmId)
  })
  return result
end

function QAGMOperator:StopContinuousForProfile(profileId, reason)
  local service = self:GetExecutionService()
  if nil ~= service and type(service.StopAllForProfile) == "function" then
    service:StopAllForProfile(profileId, reason)
  end
end

function QAGMOperator:RestoreContinuous(command, context)
  local profiles = self:GetProfileSystem()
  local service = self:GetExecutionService()
  if nil == profiles or nil == service or type(command) ~= "table" then
    return {
      Accepted = false,
      Code = "Unavailable",
      Message = "QAGM\230\140\129\231\187\173\230\137\167\232\161\140\230\156\141\229\138\161\228\184\141\229\143\175\231\148\168"
    }
  end
  local declaration = command.Continuous or command.continuous
  local gmId = profiles:GetCommandGmId(command)
  local normalized = service.ValidateDeclaration and select(1, service:ValidateDeclaration(declaration)) or nil
  if nil == declaration or nil == gmId or nil == normalized or not profiles:GetContinuousChecked(gmId, normalized.defaultChecked, profiles:GetActiveProfileId()) then
    return {
      Accepted = true,
      Code = "Skipped",
      Message = "GM\230\156\170\233\133\141\231\189\174\230\140\129\231\187\173\230\137\167\232\161\140\230\136\150\230\156\170\229\139\190\233\128\137"
    }
  end
  local profileId = profiles:GetActiveProfileId()
  local key = service:MakeKey(profileId, gmId)
  self.RestoredContinuous = self.RestoredContinuous or {}
  if self.RestoredContinuous[key] then
    return {
      Accepted = true,
      Code = "AlreadyRestored"
    }
  end
  local result = self:SetContinuousChecked(gmId, true, declaration, context, true)
  if nil ~= result and result.Accepted == true then
    self.RestoredContinuous[key] = true
  end
  return result
end

function QAGMOperator:RestoreContinuousForActiveProfile()
  local profiles = self:GetProfileSystem()
  local system = _SP.QAGMSystem
  if nil == profiles or nil == system or type(system.GetCatalog) ~= "function" then
    return
  end
  local catalog = system:GetCatalog()
  for _, provider in ipairs(catalog and catalog.Providers or {}) do
    for _, command in ipairs(provider.Commands or {}) do
      if nil ~= command.Continuous or nil ~= command.continuous then
        self:RestoreContinuous(command, {
          source = "ProfileRestore"
        })
      end
    end
  end
end

function QAGMOperator:RegisterMacro(ownerId, gmKey, layout, context)
  local registry = self:GetMacroRegistry()
  if nil == registry then
    return {
      Accepted = false,
      Code = "Unavailable",
      Message = "QAGM\229\174\143\230\179\168\229\134\140\232\161\168\228\184\141\229\143\175\231\148\168"
    }
  end
  return registry:Register(ownerId, gmKey, layout, context)
end

function QAGMOperator:UpdateMacro(ownerId, gmId, widgetId, generation, updateType, payload)
  local registry = self:GetMacroRegistry()
  if nil == registry then
    return {
      Accepted = false,
      Code = "Unavailable",
      Message = "QAGM\229\174\143\230\179\168\229\134\140\232\161\168\228\184\141\229\143\175\231\148\168"
    }
  end
  return registry:Update(ownerId, gmId, widgetId, generation, updateType, payload)
end

function QAGMOperator:MountMacro(ownerId, gmId, generation, panelBaseData, host)
  local registry = self:GetMacroRegistry()
  if nil == registry or type(registry.Mount) ~= "function" then
    return {
      Accepted = false,
      Code = "Unavailable",
      Message = "QAGM\229\174\143\230\179\168\229\134\140\232\161\168\228\184\141\229\143\175\231\148\168"
    }
  end
  return registry:Mount(ownerId, gmId, generation, panelBaseData, host)
end

function QAGMOperator:UnmountMacro(ownerId, gmId, generation)
  local registry = self:GetMacroRegistry()
  if nil == registry or type(registry.Unmount) ~= "function" then
    return {
      Accepted = false,
      Code = "Unavailable",
      Message = "QAGM\229\174\143\230\179\168\229\134\140\232\161\168\228\184\141\229\143\175\231\148\168"
    }
  end
  return registry:Unmount(ownerId, gmId, generation)
end

function QAGMOperator:GetMountedContentBox()
  local registry = self:GetMacroRegistry()
  if nil == registry or type(registry.GetMountedContentBox) ~= "function" then
    return nil
  end
  return registry:GetMountedContentBox()
end

function QAGMOperator:GetMountedLayoutSpacing()
  local registry = self:GetMacroRegistry()
  if nil == registry or type(registry.GetMountedLayoutSpacing) ~= "function" then
    return 0, 0
  end
  return registry:GetMountedLayoutSpacing()
end

function QAGMOperator:GetMacroItems()
  local registry = self:GetMacroRegistry()
  if nil == registry or type(registry.GetProjectedItems) ~= "function" then
    return {}
  end
  return registry:GetProjectedItems()
end

function QAGMOperator:UnregisterMacros(ownerId)
  local registry = self:GetMacroRegistry()
  return nil ~= registry and registry:UnregisterOwner(ownerId) or {
    Accepted = false,
    Code = "Unavailable",
    Message = "QAGM\229\174\143\230\179\168\229\134\140\232\161\168\228\184\141\229\143\175\231\148\168"
  }
end

function QAGMOperator:GetCommandPresets(command)
  local profiles = self:GetProfileSystem()
  if nil ~= profiles and type(profiles.GetCommandPresets) == "function" then
    return profiles:GetCommandPresets(command)
  end
  return {}
end

function QAGMOperator:GetSelectedCommandPreset(command)
  local profiles = self:GetProfileSystem()
  if nil ~= profiles and type(profiles.GetSelectedCommandPreset) == "function" then
    return profiles:GetSelectedCommandPreset(command)
  end
  return nil
end

function QAGMOperator:SelectCommandPreset(commandKey, presetId)
  local profiles = self:GetProfileSystem()
  if nil == profiles or type(profiles.SelectCommandPreset) ~= "function" then
    return {
      Accepted = false,
      Code = "Unavailable",
      Message = "QAGM ProfileSystem\228\184\141\229\143\175\231\148\168"
    }
  end
  return profiles:SelectCommandPreset(commandKey, presetId, true)
end

function QAGMOperator:ExecuteCommandDefinition(command, temporaryValues, source)
  if not self.IsActive or nil == command then
    return {
      Accepted = false,
      Code = "Unavailable",
      Message = "QAGM Operator\228\184\141\229\143\175\231\148\168"
    }
  end
  local system = _SP.QAGMSystem
  if nil == system or type(system.ExecuteCommand) ~= "function" then
    return {
      Accepted = false,
      Code = "Unavailable",
      Message = "QAGMSystem\228\184\141\229\143\175\231\148\168"
    }
  end
  local profiles = self:GetProfileSystem()
  if nil ~= profiles and "function" == type(profiles.ValidateTemporaryValues) then
    local valid, validationError = profiles:ValidateTemporaryValues(command, temporaryValues)
    if not valid then
      return {
        Accepted = false,
        Code = "InvalidParameter",
        Message = validationError
      }
    end
  end
  local values = self:GetEffectiveValues(command, temporaryValues)
  local result = system:ExecuteCommand(command.Key, values)
  result = result or {
    Accepted = false,
    Code = "InvocationError",
    Message = "QAGM\230\137\167\232\161\140\230\151\160\232\191\148\229\155\158\231\187\147\230\158\156"
  }
  result.Source = source or "Panel"
  self.LastResult = result
  return result
end

function QAGMOperator:ExecuteRuntimeCommand(commandKey, temporaryValues, source)
  local system = _SP.QAGMSystem
  local detail = system and system.GetCommand and system:GetCommand(commandKey) or nil
  if nil == detail or detail.Success ~= true then
    return detail or {
      Accepted = false,
      Code = "NotFound",
      Message = "QAGM\229\145\189\228\187\164\228\184\141\229\173\152\229\156\168"
    }
  end
  return self:ExecuteCommandDefinition(detail.Command, temporaryValues, source)
end

function QAGMOperator:AddStateListener(owner, callback)
  self.StateListeners = self.StateListeners or {}
  self.StateListeners[owner] = callback
end

function QAGMOperator:RemoveStateListener(owner)
  if self.StateListeners then
    self.StateListeners[owner] = nil
  end
end

function QAGMOperator:AddResultListener(owner, callback)
  self.ResultListeners = self.ResultListeners or {}
  self.ResultListeners[owner] = callback
end

function QAGMOperator:RemoveResultListener(owner)
  if self.ResultListeners then
    self.ResultListeners[owner] = nil
  end
end

local function NotifyListeners(listeners, ...)
  local snapshot = {}
  for owner, callback in pairs(listeners or {}) do
    snapshot[#snapshot + 1] = {owner, callback}
  end
  for _, item in ipairs(snapshot) do
    if listeners[item[1]] == item[2] then
      local ok, err = pcall(item[2], item[1], ...)
      if not ok and _SP.Logger and _SP.Logger.LogWarn then
        _SP.Logger.LogWarn(tostring(err))
      end
    end
  end
end

local function MergeParameterSpecs(commandSpecs, actionSpecs)
  local merged, indexes = {}, {}
  
  local function apply(specs)
    for _, spec in ipairs(specs or {}) do
      if type(spec) == "table" and type(spec.Name) == "string" then
        local index = indexes[spec.Name]
        if nil == index then
          index = #merged + 1
          indexes[spec.Name] = index
        end
        merged[index] = Support.Copy(spec)
      end
    end
  end
  
  apply(commandSpecs)
  apply(actionSpecs)
  return merged
end

local function MergeValues(...)
  local merged = {}
  for index = 1, select("#", ...) do
    for name, value in pairs(select(index, ...) or {}) do
      merged[name] = value
    end
  end
  return merged
end

function QAGMOperator:NotifyStateChanged(change)
  NotifyListeners(self.StateListeners, change)
end

function QAGMOperator:RemoveCommandDeclaration(command)
  if type(command) ~= "table" then
    return
  end
  if self.RequestGate ~= nil then
    self.RequestGate:RemoveCommand(command.Key or command.ProfileKey)
  end
  local profiles, service = self:GetProfileSystem(), self:GetExecutionService()
  if nil ~= profiles and nil ~= service then
    local gmId, profileId = profiles:GetCommandGmId(command), profiles:GetActiveProfileId()
    if nil ~= gmId and nil ~= profileId then
      service:StopContinuous(profileId, gmId, "owner_unregistered")
      if nil ~= self.RestoredContinuous then
        self.RestoredContinuous[service:MakeKey(profileId, gmId)] = nil
      end
    end
  end
end

function QAGMOperator:ExecuteUIRequest(command, action, temporaryValues, context)
  if not self.IsActive or type(command) ~= "table" then
    return Support.Result(false, "Unavailable", "QAGM Operator is unavailable")
  end
  context = context or {}
  local requestCommand = command
  local requestValues = temporaryValues
  local isCommandAction = nil ~= action and nil == action.Callback and nil == action.OnExecute and action.Action ~= "execute"
  if isCommandAction then
    local actionParameterSpecs = action.ParameterSpecs
    if nil == actionParameterSpecs then
      for _, step in ipairs(command.Steps or {}) do
        if type(step) == "table" and step.Action == action.Action then
          actionParameterSpecs = step.ParameterSpecs or {}
          break
        end
      end
    end
    local parameterSpecs = MergeParameterSpecs(command.ParameterSpecs, actionParameterSpecs)
    requestCommand = Support.Copy(command)
    requestCommand.ParameterSpecs = parameterSpecs
    requestCommand.Steps = {
      {
        Action = action.Action,
        ParameterSpecs = parameterSpecs
      }
    }
    local overrides = MergeValues(action.Parameters, temporaryValues)
    local profiles = self:GetProfileSystem()
    local valid, reason = ParameterSource.ValidateTemporaryValues(profiles, requestCommand, overrides)
    if not valid then
      return Support.Result(false, "InvalidParameter", reason)
    end
    requestValues = self:GetEffectiveValues(requestCommand, overrides)
  elseif nil ~= temporaryValues then
    local profiles = self:GetProfileSystem()
    local valid, reason = ParameterSource.ValidateTemporaryValues(profiles, command, temporaryValues)
    if not valid then
      return Support.Result(false, "InvalidParameter", reason)
    end
  end
  local values = not isCommandAction and self:GetEffectiveValues(command, temporaryValues) or requestValues
  local resolvedValues, resolutionError = CommandRunner:ResolveCommandValues(requestCommand, values, context)
  if nil ~= resolutionError then
    return resolutionError
  end
  values = resolvedValues or {}
  local normalized, errors = ParameterSource.NormalizeParameterValues(requestCommand, values)
  if nil == normalized then
    return {
      Accepted = false,
      Code = "InvalidParameter",
      Errors = errors,
      Message = select(2, next(errors))
    }
  end
  local gate = self.RequestGate
  if nil == gate then
    return Support.Result(false, "Unavailable", "QAGM request gate is unavailable")
  end
  local declaration = action or command
  return gate:Execute(command.Key or command.ProfileKey, action and action.ActionPath or "execute", normalized, function(complete)
    local callback = declaration.Callback or declaration.OnExecute
    if nil == action and nil == callback then
      local dispatchContext = Support.Copy(context)
      dispatchContext.CommandKey = command.Key
      return CommandRunner:Dispatch(command, normalized, dispatchContext)
    end
    local precondition = CommandRunner:CheckPrecondition(command)
    if nil ~= precondition then
      return precondition
    end
    local actionContext = Support.Copy(context)
    actionContext.CommandKey = command.Key
    actionContext.ActionPath = action and action.ActionPath or "execute"
    actionContext.ProfileId = self:GetActiveProfileId()
    actionContext.Complete = complete
    if type(callback) == "function" then
      return callback(normalized, actionContext)
    end
    if "execute" == action.Action then
      return CommandRunner:Dispatch(command, normalized, actionContext)
    end
    return CommandRunner:Dispatch(requestCommand, normalized, actionContext)
  end, {
    Async = declaration.Async == true,
    TimeoutSeconds = declaration.TimeoutSeconds,
    LegacyDebounceSeconds = declaration.LegacyDebounceSeconds,
    Source = context.Source or "QAGM",
    UIOwnerToken = context.UIOwnerToken,
    StateGeneration = context.StateGeneration,
    RequestOwnerToken = context.RequestOwnerToken
  })
end

function QAGMOperator:CancelUIRequests(ownerToken)
  if self.RequestGate then
    self.RequestGate:RemoveOwner(ownerToken)
  end
end

function QAGMOperator:CancelOwnedRequests(ownerToken)
  if self.RequestGate then
    self.RequestGate:RemoveRequestOwner(ownerToken)
  end
end

function QAGMOperator:ReportResult(result, source)
  self.LastResult = result
  NotifyListeners(self.ResultListeners, result, source)
end

return QAGMOperator
