local Step_CSM_CM_Extraction = _SP.MakeClass("Module/CommonSubModule/SubModule_CoffeeMake/ModuleSystem/ProcessState/Step_CSM_CM_Base")

function Step_CSM_CM_Extraction:OnConstruct(OwnerProcess)
  self.OwnerProcess = OwnerProcess
  self.StepType = OwnerProcess.SubModuleConfig.CoffeeMakeProcessStepType.Extraction
  self.Delegate = _SP.DeclarationUtil.LuaDelegate()
  self.Delegate:Bind(self, self._OnNotifyConfirmFromUI)
end

function Step_CSM_CM_Extraction:OnEnter()
  local CoffeeMakeHUDModule = self.OwnerProcess:GetOtherSubModule("CoffeeMakeHUD")
  if CoffeeMakeHUDModule then
    local Params = {
      Delegate = self.Delegate
    }
    CoffeeMakeHUDModule:CreateAndOpenStepWidget(self.StepType, Params)
  end
  self.OwnerProcess:OnStepEnterFinished()
end

function Step_CSM_CM_Extraction:_OnNotifyConfirmFromUI(CoffeeNum)
  _SP.Logger.LogFormat("[CoffeeMake]Step_CSM_CM_Extraction:_OnNotifyConfirmFromUI CoffeeNum=%s", CoffeeNum)
  local CupInt = 1
  if CoffeeNum >= 0 and CoffeeNum < 33 then
    CupInt = 1
  elseif CoffeeNum >= 33 and CoffeeNum < 66 then
    CupInt = 2
  elseif CoffeeNum >= 66 and CoffeeNum <= 100 then
    CupInt = 3
  end
  self.CupInt = CupInt
  self:InsertStepResultIntoProcessData()
  self:CompleteStep()
end

function Step_CSM_CM_Extraction:InsertStepResultIntoProcessData()
  self.OwnerProcess:AppendStepResult({
    StepType = self.StepType,
    StepResult = {
      CupInt = self.CupInt
    }
  })
end

function Step_CSM_CM_Extraction:CompleteStep()
  local CoffeeMakeHUDModule = self.OwnerProcess:GetOtherSubModule("CoffeeMakeHUD")
  if CoffeeMakeHUDModule then
    CoffeeMakeHUDModule:CloseStepWidget(self.StepType)
  end
  self.OwnerProcess:OnStepCompleted()
end

function Step_CSM_CM_Extraction:PrintStepInfo()
  _SP.Logger.LogFormat("[CoffeeMake]Step Info: StepType=%s, CupInt=%s", self.OwnerProcess:_GetStepTypeName(self.StepType), self.CupInt or "nil")
end

function Step_CSM_CM_Extraction:SetStepPaused(bPaused)
  self.bIsPaused = bPaused
  _SP.Logger.LogFormat("[CoffeeMake][Step_CSM_CM_Extraction] SetStepPaused bPaused=%s", tostring(bPaused))
  local CoffeeMakeHUDModule = self.OwnerProcess:GetOtherSubModule("CoffeeMakeHUD")
  if CoffeeMakeHUDModule then
    CoffeeMakeHUDModule:SetStepPaused(self.StepType, bPaused)
  end
end

return Step_CSM_CM_Extraction
