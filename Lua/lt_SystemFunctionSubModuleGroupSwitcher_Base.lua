local lt_SystemFunctionSubModuleGroupSwitcher_Base = {}

function lt_SystemFunctionSubModuleGroupSwitcher_Base:Initialize_Base(SystemFunctionSwitchController)
  self.ParentSystem = SystemFunctionSwitchController
  self.CurrentStep = 0
  self.Context_From = nil
  self.Context_To = nil
  self.FailureReason = nil
  self.VerboseLog = false
  self:Initialize()
end

function lt_SystemFunctionSubModuleGroupSwitcher_Base:Initialize()
end

function lt_SystemFunctionSubModuleGroupSwitcher_Base:GetSwitchSteps_Base()
  return self.SwitchSteps or self:GetSwitchSteps()
end

function lt_SystemFunctionSubModuleGroupSwitcher_Base:GetSwitchSteps()
  return {}
end

function lt_SystemFunctionSubModuleGroupSwitcher_Base:IsStart()
  return self.SwitchSteps ~= nil and self.CurrentStep > 0
end

function lt_SystemFunctionSubModuleGroupSwitcher_Base:StartSwitch_Base(Context_From, Context_To)
  _SP.Logger.LogWithGFrameNumber("[SystemFunctionController] %s: StartSwitch_Base: SwitchFrom: %s SwitchTo: %s", self:SwitchType(), nil ~= Context_From and Context_From.SystemFunctionGroup or "None", nil ~= Context_To and Context_To.SystemFunctionGroup or "None")
  self.Context_From = Context_From
  self.Context_To = Context_To
  self:StartSwitch()
  self.SwitchSteps = self:GetSwitchSteps_Base()
  self.ParentSystem:OnSwitchStart(self)
  self:MoveToNextStep_Base()
  self:DoCurrentStep()
end

function lt_SystemFunctionSubModuleGroupSwitcher_Base:SwitchType()
  return "lt_SystemFunctionSubModuleGroupSwitcher_Base"
end

function lt_SystemFunctionSubModuleGroupSwitcher_Base:LogWithGFrameNumber(...)
  _SP.Logger.LogWithGFrameNumber(string.format("[SystemFunctionController] %s(%s => %s): %s", self:SwitchType(), self.Context_From ~= nil and self.Context_From.SystemFunctionGroup or "None", nil ~= self.Context_To and self.Context_To.SystemFunctionGroup or "None", string.format(...)))
end

function lt_SystemFunctionSubModuleGroupSwitcher_Base:StartSwitch()
end

function lt_SystemFunctionSubModuleGroupSwitcher_Base:GetCurrentStep()
  return self.CurrentStep, self.SwitchSteps[self.CurrentStep]
end

function lt_SystemFunctionSubModuleGroupSwitcher_Base:DoCurrentStep()
  local CurrentStep = self.CurrentStep
  local StepName = self.SwitchSteps ~= nil and self.SwitchSteps[CurrentStep] or nil
  if nil == StepName then
    _SP.Logger.LogWarn("DoCurrentStep: Step %d not found in step list: %s", CurrentStep, _SP.TableToString(self.SwitchSteps, 1))
    return false
  end
  local Method = self[StepName]
  if type(Method) ~= "function" then
    _SP.Logger.LogWarn("DoCurrentStep: Method %s not found", StepName)
    return false
  end
  if not self.ParentSystem.Initialized then
    self:LogWithGFrameNumber("Interrupt process in step %s after s_CSM_SFC_SystemFunctionSwitchController:OnUnInitialize", StepName)
    return false
  end
  if self.VerboseLog then
    self:LogWithGFrameNumber("DoCurrentStep: %s", StepName)
  end
  self.ParentSystem:OnSwitchBeforeStep(self, StepName)
  Method(self)
  return true
end

function lt_SystemFunctionSubModuleGroupSwitcher_Base:MoveToNextStep_Base()
  local StepName = self.SwitchSteps ~= nil and self.SwitchSteps[self.CurrentStep] or nil
  if nil ~= StepName then
    self.ParentSystem:OnSwitchAfterStep(self, StepName)
  end
  self.CurrentStep = self.CurrentStep + 1
  self:MoveToNextStep()
end

function lt_SystemFunctionSubModuleGroupSwitcher_Base:MoveToNextStep()
end

function lt_SystemFunctionSubModuleGroupSwitcher_Base:IsSwitching()
  return self:IsStart() and not self:IsFinish()
end

function lt_SystemFunctionSubModuleGroupSwitcher_Base:IsFinish()
  return self.SwitchSteps == nil or self.CurrentStep > #self.SwitchSteps
end

function lt_SystemFunctionSubModuleGroupSwitcher_Base:SetFailureReason(FailureReason)
  _SP.Logger.LogWarn("SetFailureReason: %s", tostring(FailureReason))
  self.FailureReason = FailureReason
end

function lt_SystemFunctionSubModuleGroupSwitcher_Base:IsAlreadyFailed()
  return self.FailureReason ~= nil
end

function lt_SystemFunctionSubModuleGroupSwitcher_Base:FinishSwitch(Result)
  if nil == Result then
    Result = _SP.SystemFunctionController.Config.SwitchResult.Success
  end
  if nil ~= self.FailureReason and Result == _SP.SystemFunctionController.Config.SwitchResult.Success then
    Result = self.FailureReason
  end
  _SP.CheckGarbageCollection("lt_SystemFunctionSubModuleGroupSwitcher_Base:FinishSwitch")
  self:LogWithGFrameNumber("FinishSwitch: SwitchFrom: %s SwitchTo: %s Result: %s", nil ~= self.Context_From and self.Context_From.SystemFunctionGroup or "None", nil ~= self.Context_To and self.Context_To.SystemFunctionGroup or "None", Result)
  self.CurrentStep = 0
  self.ParentSystem:OnSwitchFinish(self, Result)
end

function lt_SystemFunctionSubModuleGroupSwitcher_Base:CoreTick_Base(DeltaTime)
  self:CoreTick(DeltaTime)
end

function lt_SystemFunctionSubModuleGroupSwitcher_Base:CoreTick(DeltaTime)
  if self:IsStart() then
    if self:IsFinish() then
      self:FinishSwitch(_SP.SystemFunctionController.Config.SwitchResult.Success)
    else
      self:DoCurrentStep()
    end
  end
end

function lt_SystemFunctionSubModuleGroupSwitcher_Base:OnSubModuleLoadFinished(sub_module_name)
  self:LogWithGFrameNumber("OnSubModuleLoadFinished: %s", sub_module_name)
end

function lt_SystemFunctionSubModuleGroupSwitcher_Base:OnSubModuleUnLoadFinished(sub_module_name)
  self:LogWithGFrameNumber("OnSubModuleUnLoadFinished: %s", sub_module_name)
end

function lt_SystemFunctionSubModuleGroupSwitcher_Base:Track_PreSystemEnter()
  if self.Context_To == nil then
    return
  end
  self.Context_To:PreTrackActive()
end

function lt_SystemFunctionSubModuleGroupSwitcher_Base:Track_PostSystemEnter()
  if self.Context_To == nil then
    return
  end
  self.Context_To:PostTrackActive()
end

function lt_SystemFunctionSubModuleGroupSwitcher_Base:Track_SystemLeave()
  if self.Context_From == nil then
    return
  end
  self.Context_From:OnTrackDeActive()
end

return lt_SystemFunctionSubModuleGroupSwitcher_Base
