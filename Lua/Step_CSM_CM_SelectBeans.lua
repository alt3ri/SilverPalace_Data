local Step_CSM_CM_SelectBeans = _SP.MakeClass("Module/CommonSubModule/SubModule_CoffeeMake/ModuleSystem/ProcessState/Step_CSM_CM_Base")

function Step_CSM_CM_SelectBeans:OnConstruct(OwnerProcess)
  self.OwnerProcess = OwnerProcess
  self.StepType = OwnerProcess.SubModuleConfig.CoffeeMakeProcessStepType.SelectBeans
  self.Delegate = _SP.DeclarationUtil.LuaDelegate()
  self.Delegate:Bind(self, self._OnNotifyConfirmFromUI)
end

function Step_CSM_CM_SelectBeans:OnEnter()
  local MatchedOrder
  local ProcessData = self.OwnerProcess.ProcessData
  if ProcessData and ProcessData.StepResultList and next(ProcessData.StepResultList) then
    local IngreID, CupInt, AddInsIDList
    local StepResultList = ProcessData.StepResultList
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
    MatchedOrder = self.OwnerProcess:CheckOrderMatch(IngreID, CupInt, AddInsIDList)
    _SP.Logger.LogFormat("[CoffeeMake]Step_CSM_CM_SelectBeans:OnEnter bMatched=%s", tostring(nil ~= MatchedOrder))
    local CoffeeIcon
    if MatchedOrder then
      local OrderData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CoffeeOrder, MatchedOrder.OrderID)
      if OrderData then
        CoffeeIcon = OrderData.FinishCoffeeIcon
      end
      _SP.Logger.LogFormat("[CoffeeMake]Step_CSM_CM_SelectBeans:OnEnter MatchedOrder.OrderID=%q CoffeeIcon=%q", MatchedOrder.OrderID, CoffeeIcon)
    end
    local CoffeeMakeHUDModule = self.OwnerProcess:GetOtherSubModule("CoffeeMakeHUD")
    if CoffeeMakeHUDModule then
      CoffeeMakeHUDModule:ShowMatch(nil ~= MatchedOrder, CoffeeIcon, self, self._OnMatchAnimFinish)
      if nil ~= MatchedOrder then
        CoffeeMakeHUDModule:PlayMovieByName(CoffeeMakeHUDModule.SubModuleConfig.MoviewNameMap.Step_Match_Success, true)
        self.FinishTimer = _SP.DeclarationUtil.LuaTimerEvent()
        self.FinishTimer:Bind(self, self._OnMatchAnimFinish)
        self.FinishTimer:Start(false, 2.5)
      end
    end
  end
  if not MatchedOrder then
    local CoffeeMakeHUDModule = self.OwnerProcess:GetOtherSubModule("CoffeeMakeHUD")
    if CoffeeMakeHUDModule then
      CoffeeMakeHUDModule:PlayMovieByName(CoffeeMakeHUDModule.SubModuleConfig.MoviewNameMap.Step_Select_Loop, true)
    end
  end
  local CoffeeMakeHUDModule = self.OwnerProcess:GetOtherSubModule("CoffeeMakeHUD")
  if CoffeeMakeHUDModule then
    local Params = {
      Delegate = self.Delegate
    }
    CoffeeMakeHUDModule:CreateAndOpenStepWidget(self.StepType, Params)
  end
  self.OwnerProcess:OnStepEnterFinished()
end

function Step_CSM_CM_SelectBeans:OnTick(DeltaTime)
  if self.FinishTimer then
    self.FinishTimer:TickEvent(DeltaTime)
  end
end

function Step_CSM_CM_SelectBeans:_OnMatchAnimFinish()
  self.FinishTimer = nil
  if self.OwnerProcess.EnterSettlementTimer then
    _SP.Logger.LogWarn("[CoffeeMake]Step_CSM_CM_SelectBeans:_OnMatchAnimFinish EnterSettlementTimer is not nil, skip play loop movie")
    return
  end
  local CoffeeMakeHUDModule = self.OwnerProcess:GetOtherSubModule("CoffeeMakeHUD")
  if CoffeeMakeHUDModule then
    CoffeeMakeHUDModule:PlayMovieByName(CoffeeMakeHUDModule.SubModuleConfig.MoviewNameMap.Step_Select_Loop, true)
  end
end

function Step_CSM_CM_SelectBeans:_OnNotifyConfirmFromUI(IngreID, CupInt)
  if self.OwnerProcess and self.OwnerProcess.CurrentStepInstance.StepType == self.OwnerProcess.SubModuleConfig.CoffeeMakeProcessStepType.Settlement then
    return
  end
  _SP.Logger.LogFormat("[CoffeeMake]Step_CSM_CM_SelectBeans:_OnNotifyConfirmFromUI IngreID=%s, CupInt=%s", tostring(IngreID), tostring(CupInt))
  if self.OwnerProcess then
    self.IngreID = IngreID
    self.CupInt = CupInt
    self:InsertStepResultIntoProcessData()
    self:CompleteStep()
  end
end

function Step_CSM_CM_SelectBeans:InsertStepResultIntoProcessData()
  self.OwnerProcess:AppendStepResult({
    StepType = self.StepType,
    StepResult = {
      IngreID = self.IngreID,
      CupInt = self.CupInt
    }
  })
end

function Step_CSM_CM_SelectBeans:CompleteStep()
  local CoffeeMakeHUDModule = self.OwnerProcess:GetOtherSubModule("CoffeeMakeHUD")
  if CoffeeMakeHUDModule then
    CoffeeMakeHUDModule:CloseStepWidget(self.StepType)
  end
  self.OwnerProcess:OnStepCompleted()
end

function Step_CSM_CM_SelectBeans:OnDestroy()
  self.FinishTimer = nil
end

function Step_CSM_CM_SelectBeans:PrintStepInfo()
  _SP.Logger.LogFormat("[CoffeeMake]Step Info: StepType=%s, IngreID=%s, CupInt=%s", self.OwnerProcess:_GetStepTypeName(self.StepType), self.IngreID or "nil", self.CupInt or "nil")
end

return Step_CSM_CM_SelectBeans
