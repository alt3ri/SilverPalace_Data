local Step_CSM_CM_Match = _SP.MakeClass("Module/CommonSubModule/SubModule_CoffeeMake/ModuleSystem/ProcessState/Step_CSM_CM_Base")

function Step_CSM_CM_Match:OnConstruct(OwnerProcess)
  self.OwnerProcess = OwnerProcess
  self.StepType = OwnerProcess.SubModuleConfig.CoffeeMakeProcessStepType.Match
  self.Delegate = _SP.DeclarationUtil.LuaDelegate()
  self.Delegate:Bind(self, self._OnNotifyConfirmFromUI)
end

function Step_CSM_CM_Match:OnEnter()
  _SP.Logger.Log("[CoffeeMake]Step_CSM_CM_Match:OnEnter")
  if not self.OwnerProcess.ProcessData then
    _SP.Logger.LogWarn("[CoffeeMake]Step_CSM_CM_Match:OnEnter ProcessData is nil")
    self.OwnerProcess:OnStepEnterFinished()
    self:CompleteStep()
    return
  end
  local IngreID, CupInt, AddInsIDList
  local StepResultList = self.OwnerProcess.ProcessData.StepResultList
  local T = self.OwnerProcess.SubModuleConfig.CoffeeMakeProcessStepType
  for _, StepData in pairs(StepResultList or {}) do
    local StepType = StepData.StepType
    local StepResult = StepData.StepResult
    if StepType == T.SelectBeans then
      IngreID = StepResult.IngreID
      CupInt = StepResult.CupInt
    elseif StepType == T.AddIns then
      AddInsIDList = StepResult.AddInsIDList
    end
  end
  _SP.Logger.LogFormat("[CoffeeMake]Step_CSM_CM_Match:OnEnter IngreID=%q CupInt=%q AddInsIDList=%s", IngreID, CupInt, table.concat(AddInsIDList or {}, ","))
  local MatchedOrder = self.OwnerProcess:CheckOrderMatch(IngreID, CupInt, AddInsIDList)
  local bMatched = nil ~= MatchedOrder
  _SP.Logger.LogFormat("[CoffeeMake]Step_CSM_CM_Match:OnEnter bMatched=%s", tostring(bMatched))
  local CoffeeIcon
  if bMatched then
    local OrderData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CoffeeOrder, MatchedOrder.OrderID)
    if OrderData then
      CoffeeIcon = OrderData.FinishCoffeeIcon
    end
    _SP.Logger.LogFormat("[CoffeeMake]Step_CSM_CM_Match:OnEnter MatchedOrder.OrderID=%q CoffeeIcon=%q", MatchedOrder.OrderID, CoffeeIcon)
  end
  local CoffeeMakeHUDModule = self.OwnerProcess:GetOtherSubModule("CoffeeMakeHUD")
  if CoffeeMakeHUDModule then
    CoffeeMakeHUDModule:CreateAndOpenStepWidget(self.StepType, {
      bSuccess = bMatched,
      Delegate = self.Delegate,
      CoffeeIcon = CoffeeIcon
    })
    if bMatched then
      CoffeeMakeHUDModule:PlayMovieByName(CoffeeMakeHUDModule.SubModuleConfig.MoviewNameMap.Step_Match_Success, false)
    end
  end
  self.OwnerProcess:OnStepEnterFinished()
end

function Step_CSM_CM_Match:_OnNotifyConfirmFromUI()
  _SP.Logger.Log("[CoffeeMake]Step_CSM_CM_Match:_OnNotifyConfirmFromUI")
  local CoffeeMakeHUDModule = self.OwnerProcess:GetOtherSubModule("CoffeeMakeHUD")
  if CoffeeMakeHUDModule then
    CoffeeMakeHUDModule:CloseStepWidget(self.StepType)
  end
  self:CompleteStep()
end

function Step_CSM_CM_Match:PrintStepInfo()
  _SP.Logger.LogFormat("[CoffeeMake]Step Info: StepType=%s", self.OwnerProcess:_GetStepTypeName(self.StepType))
end

return Step_CSM_CM_Match
