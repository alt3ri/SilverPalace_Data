local Step_CSM_CM_AddIns = _SP.MakeClass("Module/CommonSubModule/SubModule_CoffeeMake/ModuleSystem/ProcessState/Step_CSM_CM_Base")

function Step_CSM_CM_AddIns:OnConstruct(OwnerProcess)
  self.OwnerProcess = OwnerProcess
  self.StepType = OwnerProcess.SubModuleConfig.CoffeeMakeProcessStepType.AddIns
  self.Delegate = _SP.DeclarationUtil.LuaDelegate()
  self.Delegate:Bind(self, self._OnNotifyConfirmFromUI)
end

function Step_CSM_CM_AddIns:OnEnter()
  local CoffeeMakeHUDModule = self.OwnerProcess:GetOtherSubModule("CoffeeMakeHUD")
  if CoffeeMakeHUDModule then
    CoffeeMakeHUDModule:CreateAndOpenStepWidget(self.StepType, {
      Delegate = self.Delegate
    })
    CoffeeMakeHUDModule:PlayMovieByName(CoffeeMakeHUDModule.SubModuleConfig.MoviewNameMap.Step_Select_Loop, true)
  end
  self.OwnerProcess:OnStepEnterFinished()
end

function Step_CSM_CM_AddIns:_OnNotifyConfirmFromUI(AddInsIDList)
  _SP.Logger.LogFormat("[CoffeeMake]Step_CSM_CM_AddIns:_OnNotifyConfirmFromUI AddInsIDList=%s", table.concat(AddInsIDList, ","))
  self.AddInsIDList = AddInsIDList
  self:InsertStepResultIntoProcessData()
  self:CompleteStep()
end

function Step_CSM_CM_AddIns:InsertStepResultIntoProcessData()
  self.OwnerProcess:AppendStepResult({
    StepType = self.StepType,
    StepResult = {
      AddInsIDList = self.AddInsIDList
    }
  })
end

function Step_CSM_CM_AddIns:CompleteStep()
  local CoffeeMakeHUDModule = self.OwnerProcess:GetOtherSubModule("CoffeeMakeHUD")
  if CoffeeMakeHUDModule then
    CoffeeMakeHUDModule:CloseStepWidget(self.StepType)
  end
  self.OwnerProcess:OnStepCompleted()
end

function Step_CSM_CM_AddIns:PrintStepInfo()
  _SP.Logger.LogFormat("[CoffeeMake]Step Info: StepType=%s, AddInsIDList=%s", self.OwnerProcess:_GetStepTypeName(self.StepType), self.AddInsIDList and table.concat(self.AddInsIDList, ",") or "nil")
end

return Step_CSM_CM_AddIns
