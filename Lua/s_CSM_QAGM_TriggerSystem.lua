local QAGMTriggerSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local Runner = require("Global/GlobalSystem/AutomationSystem/QAGM/Core/QAGMCommandRunner").New()
local Support = require("Module/CommonSubModule/SubModule_QAGM/QAGMSupport")

function QAGMTriggerSystem:OnInitialize()
  self.IsActive = true
  self.Registered = false
  self.Epoch = 0
end

function QAGMTriggerSystem:GetProfileSystem()
  return self.ParentSubModule and self.ParentSubModule:GetSubModuleSystem("QAGMProfileSystem")
end

function QAGMTriggerSystem:GetOperator()
  return self.ParentSubModule and self.ParentSubModule:GetSubModuleSystem("QAGMOperator")
end

function QAGMTriggerSystem:GetExecutionService()
  return self.ParentSubModule and self.ParentSubModule:GetSubModuleSystem("QAGMExecutionService")
end

function QAGMTriggerSystem:OnActive()
  self:Register()
end

function QAGMTriggerSystem:Register()
  if not self.IsActive or self.Registered then
    return
  end
  self.System = _SP.QAGMSystem
  if self.System == nil then
    return
  end
  self.Registered = self.System:AddCatalogListener(self, self.OnCatalogChanged)
  if self.Registered then
    self:OnProfileChanged()
  end
end

function QAGMTriggerSystem:Unregister()
  self.Registered = false
  self.Epoch = self.Epoch + 1
  if self.System then
    self.System:RemoveCatalogListener(self)
  end
  local service = self:GetExecutionService()
  if service then
    service:StopAllTriggers()
  end
  self.System = nil
end

function QAGMTriggerSystem:OnUnInitialize()
  self.IsActive = false
  self:Unregister()
end

function QAGMTriggerSystem:OnCatalogChanged()
  local profiles = self:GetProfileSystem()
  if profiles and profiles.IsActive then
    profiles:RefreshCommandIndex()
  end
  return self:OnProfileChanged()
end

function QAGMTriggerSystem:IsCurrent(task, epoch, catalogGeneration)
  local profiles, operator = self:GetProfileSystem(), self:GetOperator()
  return self.IsActive and self.Registered and self.Epoch == epoch and self.ParentSubModule.IsTearingDown ~= true and self.ParentSubModule.bIsActive ~= false and self.System == _SP.QAGMSystem and self.System.CatalogGeneration == catalogGeneration and nil ~= profiles and profiles.IsActive and nil ~= operator and operator.IsActive and profiles:GetActiveProfileId() == task.ProfileId and true == profiles:GetTriggerChecked(task.CommandKey, false, task.ProfileId)
end

function QAGMTriggerSystem:Publish(task)
  local operator = self:GetOperator()
  if nil == operator or not operator.IsActive then
    return
  end
  local state = self:GetCommandState(task.CommandKey)
  if nil == state then
    return
  end
  local result = Support.Copy(task.LastResult)
  if nil ~= result then
    result.CommandKey = task.CommandKey
    result.TriggerState = state
    result.Source = "trigger"
  end
  operator:NotifyStateChanged({
    Kind = "trigger",
    CommandKey = task.CommandKey,
    ProfileId = task.ProfileId,
    TriggerState = state,
    Result = result
  })
  local service = self:GetExecutionService()
  if nil ~= result and operator.IsActive and nil ~= service and service:IsCurrentTrigger(task) then
    operator:ReportResult(result, "trigger")
  end
end

function QAGMTriggerSystem:StartCommand(command, profileId)
  local service = self:GetExecutionService()
  local epoch, catalogGeneration = self.Epoch, self.System.CatalogGeneration
  return service:StartTrigger(profileId, command, {
    IsCurrent = function(task)
      return self:IsCurrent(task, epoch, catalogGeneration)
    end,
    Evaluate = function(task, deltaTime)
      local profiles = self:GetProfileSystem()
      local revision = nil ~= profiles and (type(profiles.GetDraftRevision) == "function" and profiles:GetDraftRevision() or profiles.DraftRevision) or 0
      if task.EffectiveValuesRevision ~= revision then
        task.EffectiveValues = self:GetOperator():GetEffectiveValues(task.Command) or {}
        task.EffectiveValuesRevision = revision
      end
      local context = {
        ProfileId = task.ProfileId,
        CommandKey = task.CommandKey,
        Source = "trigger",
        DeltaTime = deltaTime,
        RequestOwnerToken = task.RequestOwnerToken,
        Values = Support.Copy(task.EffectiveValues)
      }
      
      function context.IsCurrent()
        return service:IsCurrentTrigger(task)
      end
      
      local passed, failure = Runner:EvaluateTriggerCondition(task.Command, context)
      if nil ~= failure then
        error(failure.Message, 0)
      end
      return passed, context
    end,
    Dispatch = function(task, context)
      return self:GetOperator():ExecuteUIRequest(task.Command, nil, context.Values, context)
    end,
    Publish = function(task)
      self:Publish(task)
    end,
    Stop = function(task)
      local operator = self:GetOperator()
      if operator then
        operator:CancelOwnedRequests(task.RequestOwnerToken)
      end
    end
  })
end

function QAGMTriggerSystem:OnProfileChanged()
  local service, profiles = self:GetExecutionService(), self:GetProfileSystem()
  self.Epoch = self.Epoch + 1
  if service then
    service:StopAllTriggers()
  end
  if not (self.IsActive and self.Registered and nil ~= service and service.IsActive) or nil == profiles or not profiles.IsActive then
    return true
  end
  local profileId = profiles:GetActiveProfileId()
  if nil == profileId then
    return true
  end
  local catalog = self.System:GetCatalog()
  for _, provider in ipairs(catalog.Providers or {}) do
    for _, command in ipairs(provider.Commands or {}) do
      if nil ~= command.Trigger and profiles:GetTriggerChecked(command.Key, false, profileId) then
        local result = self:StartCommand(command, profileId)
        if result.Accepted ~= true then
          self:GetOperator():ReportResult(result, "trigger")
          return false
        end
      end
    end
  end
  return true
end

function QAGMTriggerSystem:OnCommandChanged(commandKey)
  local service, profiles = self:GetExecutionService(), self:GetProfileSystem()
  if not (self.Registered and nil ~= service and service.IsActive) or nil == profiles then
    return Support.Result(false, "Unavailable", "QAGM\232\167\166\229\143\145\230\156\141\229\138\161\228\184\141\229\143\175\231\148\168")
  end
  local profileId = profiles:GetActiveProfileId()
  if nil == profileId then
    return Support.Result(false, "Unavailable", "\230\178\161\230\156\137\229\143\175\231\148\168Profile")
  end
  local detail = self.System:GetCommand(commandKey)
  local command = detail and detail.Command
  if nil == command or nil == command.Trigger or not profiles:GetTriggerChecked(commandKey, false, profileId) then
    service:StopTrigger(profileId, commandKey)
    return Support.Result(true, "Stopped", "\230\157\161\228\187\182\228\187\187\229\138\161\229\183\178\229\129\156\230\173\162")
  end
  return self:StartCommand(command, profileId)
end

function QAGMTriggerSystem:GetCommandState(commandKey)
  local service, profiles = self:GetExecutionService(), self:GetProfileSystem()
  local profileId = profiles and profiles:GetActiveProfileId()
  return service and profileId and service:GetTriggerState(profileId, commandKey) or nil
end

return QAGMTriggerSystem
