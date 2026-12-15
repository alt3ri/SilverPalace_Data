local Step_CSM_CM_PreCountDown = _SP.MakeClass("Module/CommonSubModule/SubModule_CoffeeMake/ModuleSystem/ProcessState/Step_CSM_CM_Base")

function Step_CSM_CM_PreCountDown:OnConstruct(OwnerProcess)
  self.OwnerProcess = OwnerProcess
  self.StepType = OwnerProcess.SubModuleConfig.CoffeeMakeProcessStepType.PreCountDown
end

function Step_CSM_CM_PreCountDown:OnEnter()
  local CoffeeMakeHUDModule = self.OwnerProcess:GetOtherSubModule("CoffeeMakeHUD")
  if CoffeeMakeHUDModule then
    CoffeeMakeHUDModule:OpenMainWidget()
    CoffeeMakeHUDModule:ShowPreCountDown(self, self._OnNotifyConfirmFromUI)
    CoffeeMakeHUDModule:PlayMovieByName(CoffeeMakeHUDModule.SubModuleConfig.MoviewNameMap.Step_PreStart, false)
  end
  self.OwnerProcess:SetPauseEnable(false)
  self.OwnerProcess.bIsPaused = true
  self.OwnerProcess:OnStepEnterFinished()
end

function Step_CSM_CM_PreCountDown:_OnNotifyConfirmFromUI()
  _SP.Logger.Log("[CoffeeMake]Step_CSM_CM_PreCountDown:_OnNotifyConfirmFromUI")
  self:CompleteStep()
end

function Step_CSM_CM_PreCountDown:CompleteStep()
  self.OwnerProcess.bIsPaused = false
  self.OwnerProcess:SetPauseEnable(true)
  self.OwnerProcess:OnStepCompleted()
end

return Step_CSM_CM_PreCountDown
