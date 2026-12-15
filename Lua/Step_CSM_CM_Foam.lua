local Step_CSM_CM_Foam = _SP.MakeClass("Module/CommonSubModule/SubModule_CoffeeMake/ModuleSystem/ProcessState/Step_CSM_CM_Base")

function Step_CSM_CM_Foam:OnConstruct(OwnerProcess)
  self.OwnerProcess = OwnerProcess
  self.StepType = OwnerProcess.SubModuleConfig.CoffeeMakeProcessStepType.Foam
  self.Delegate = _SP.DeclarationUtil.LuaDelegate()
  self.Delegate:Bind(self, self._OnNotifyConfirmFromUI)
end

function Step_CSM_CM_Foam:OnEnter()
  local FoamID = self:_GetFoamID()
  local CoffeeMakeHUDModule = self.OwnerProcess:GetOtherSubModule("CoffeeMakeHUD")
  if CoffeeMakeHUDModule then
    CoffeeMakeHUDModule:CreateAndOpenStepWidget(self.StepType, {
      FoamID = FoamID,
      Delegate = self.Delegate
    })
    CoffeeMakeHUDModule:PlayMovieByName(CoffeeMakeHUDModule.SubModuleConfig.MoviewNameMap.Step_QTE_Loop, true)
  end
  self.OwnerProcess:OnStepEnterFinished()
end

function Step_CSM_CM_Foam:_GetFoamID()
  return 33640001
end

function Step_CSM_CM_Foam:_OnNotifyConfirmFromUI(FinalProgress)
  _SP.Logger.LogFormat("[CoffeeMake]Step_CSM_CM_Foam:_OnNotifyConfirmFromUI FinalProgress=%s", FinalProgress)
  self.Percent = FinalProgress
  self:InsertStepResultIntoProcessData()
  self:CompleteStep()
end

function Step_CSM_CM_Foam:InsertStepResultIntoProcessData()
  self.OwnerProcess:AppendStepResult({
    StepType = self.StepType,
    StepResult = {
      Percent = self.Percent
    }
  })
end

function Step_CSM_CM_Foam:CompleteStep()
  local CoffeeMakeHUDModule = self.OwnerProcess:GetOtherSubModule("CoffeeMakeHUD")
  if CoffeeMakeHUDModule then
    CoffeeMakeHUDModule:CloseStepWidget(self.StepType)
  end
  self.OwnerProcess:OnStepCompleted()
end

function Step_CSM_CM_Foam:PrintStepInfo()
  _SP.Logger.LogFormat("[CoffeeMake]Step Info: StepType=%s, Percent=%s", self.OwnerProcess:_GetStepTypeName(self.StepType), self.Percent or "nil")
end

function Step_CSM_CM_Foam:SetStepPaused(bPaused)
  self.bIsPaused = bPaused
  _SP.Logger.LogFormat("[CoffeeMake][Step_CSM_CM_Foam] SetStepPaused bPaused=%s", tostring(bPaused))
  local CoffeeMakeHUDModule = self.OwnerProcess:GetOtherSubModule("CoffeeMakeHUD")
  if CoffeeMakeHUDModule then
    CoffeeMakeHUDModule:SetStepPaused(self.StepType, bPaused)
  end
end

return Step_CSM_CM_Foam
