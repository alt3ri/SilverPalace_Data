local Step_CSM_CM_Grind = _SP.MakeClass("Module/CommonSubModule/SubModule_CoffeeMake/ModuleSystem/ProcessState/Step_CSM_CM_Base")

function Step_CSM_CM_Grind:OnConstruct(OwnerProcess)
  self.OwnerProcess = OwnerProcess
  self.StepType = OwnerProcess.SubModuleConfig.CoffeeMakeProcessStepType.Grind
  self.Delegate = _SP.DeclarationUtil.LuaDelegate()
  self.Delegate:Bind(self, self._OnNotifyConfirmFromUI)
end

function Step_CSM_CM_Grind:OnEnter()
  local CoffeeMakeHUDModule = self.OwnerProcess:GetOtherSubModule("CoffeeMakeHUD")
  if CoffeeMakeHUDModule then
    local Params = {
      Delegate = self.Delegate
    }
    CoffeeMakeHUDModule:CreateAndOpenStepWidget(self.StepType, Params)
    CoffeeMakeHUDModule:PlayMovieByName(CoffeeMakeHUDModule.SubModuleConfig.MoviewNameMap.Step_QTE_Loop, true)
  end
  self.OwnerProcess:OnStepEnterFinished()
end

function Step_CSM_CM_Grind:_OnNotifyConfirmFromUI(Result)
  if 3 == Result then
    local ProcessData = self.OwnerProcess.ProcessData
    if ProcessData then
      if ProcessData.FeverMultiplier and ProcessData.FeverMultiplier > 0 then
        ProcessData.FeverMultiplier = ProcessData.FeverMultiplier + 0.2
        _SP.Logger.LogFormat("[CoffeeMake]Step_CSM_CM_Grind: Add FeverMultiplier=%f", ProcessData.FeverMultiplier)
      else
        _SP.Logger.Log("[CoffeeMake]Step_CSM_CM_Grind: FeverMultiplier is nil or less than 0")
      end
    end
  end
  _SP.Logger.LogFormat("[CoffeeMake]Step_CSM_CM_Grind: Result=%q", self.Result)
  self:CompleteStep()
end

function Step_CSM_CM_Grind:InsertStepResultIntoProcessData()
  self.OwnerProcess:AppendStepResult({
    StepType = self.StepType,
    StepResult = {
      Result = self.Result
    }
  })
end

function Step_CSM_CM_Grind:CompleteStep()
  local CoffeeMakeHUDModule = self.OwnerProcess:GetOtherSubModule("CoffeeMakeHUD")
  if CoffeeMakeHUDModule then
    CoffeeMakeHUDModule:CloseStepWidget(self.StepType)
  end
  self.OwnerProcess:OnStepCompleted()
end

function Step_CSM_CM_Grind:PrintStepInfo()
  _SP.Logger.LogFormat("[CoffeeMake]Step Info: StepType=%s, Result=%s", self.OwnerProcess:_GetStepTypeName(self.StepType), self.Result or "nil")
end

function Step_CSM_CM_Grind:SetStepPaused(bPaused)
  self.bIsPaused = bPaused
  _SP.Logger.LogFormat("[CoffeeMake][Step_CSM_CM_Grind] SetStepPaused bPaused=%s", tostring(bPaused))
  local CoffeeMakeHUDModule = self.OwnerProcess:GetOtherSubModule("CoffeeMakeHUD")
  if CoffeeMakeHUDModule then
    CoffeeMakeHUDModule:SetStepPaused(self.StepType, bPaused)
  end
end

return Step_CSM_CM_Grind
