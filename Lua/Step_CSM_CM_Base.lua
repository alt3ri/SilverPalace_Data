local Step_CSM_CM_Base = {}

function Step_CSM_CM_Base:OnConstruct(OwnerProcess)
  self.OwnerProcess = OwnerProcess
  self.StepType = OwnerProcess.SubModuleConfig.CoffeeMakeProcessStepType.None
  self.bIsPaused = false
end

function Step_CSM_CM_Base:OnEnter()
end

function Step_CSM_CM_Base:OnTick(DeltaTime)
  if self.bIsPaused then
    return
  end
end

function Step_CSM_CM_Base:OnDestroy()
  self.OwnerProcess = nil
end

function Step_CSM_CM_Base:SetStepPaused(bPaused)
  self.bIsPaused = bPaused
  _SP.Logger.LogFormat("[CoffeeMake][Step_CSM_CM_Base] SetStepPaused bPaused=%s", tostring(bPaused))
end

function Step_CSM_CM_Base:InsertStepResultIntoProcessData()
end

function Step_CSM_CM_Base:CompleteStep()
  self.OwnerProcess:OnStepCompleted()
end

function Step_CSM_CM_Base:PrintStepInfo()
  _SP.Logger.LogFormat("[CoffeeMake][Step_CSM_CM_Base] DebugInfo: StepType=%s, OwnerProcess=%s", self.OwnerProcess:_GetStepTypeName(self.StepType), tostring(self.OwnerProcess))
end

return Step_CSM_CM_Base
