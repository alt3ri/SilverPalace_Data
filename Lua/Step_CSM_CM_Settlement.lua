local Step_CSM_CM_Settlement = _SP.MakeClass("Module/CommonSubModule/SubModule_CoffeeMake/ModuleSystem/ProcessState/Step_CSM_CM_Base")

function Step_CSM_CM_Settlement:OnConstruct(OwnerProcess)
  self.OwnerProcess = OwnerProcess
  self.StepType = OwnerProcess.SubModuleConfig.CoffeeMakeProcessStepType.Settlement
end

function Step_CSM_CM_Settlement:OnEnter()
  self.bWaitingSettlementRsp = false
  local ProcessData = self.OwnerProcess.ProcessData
  if not ProcessData then
    _SP.Logger.LogWarn("[CoffeeMake]Step_CSM_CM_Settlement:OnEnter ProcessData is nil")
    self.OwnerProcess:OnStepEnterFinished()
    self:CompleteStep()
    return
  end
  local MatchedCount = ProcessData.MatchedOrderCount or 0
  self.OwnerProcess:RequestFinishStage(MatchedCount)
  if self:_GetIsWin() then
    local CoffeeMakeHUDModule = self.OwnerProcess:GetOtherSubModule("CoffeeMakeHUD")
    if CoffeeMakeHUDModule then
      CoffeeMakeHUDModule:PlayMovieByName(CoffeeMakeHUDModule.SubModuleConfig.MoviewNameMap.Step_Settlement, false)
    end
    self.FinishTimer = _SP.DeclarationUtil.LuaTimerEvent()
    self.FinishTimer:Bind(self, self.OnSettlementAnimFinish)
    self.FinishTimer:Start(false, 3.0)
  else
    self.bWaitingSettlementRsp = true
  end
  self.OwnerProcess:OnStepEnterFinished()
end

function Step_CSM_CM_Settlement:OnDestroy()
  self.FinishTimer = nil
end

function Step_CSM_CM_Settlement:OnTick(DeltaTime)
  if self.FinishTimer then
    self.FinishTimer:TickEvent(DeltaTime)
  end
  if self.OwnerProcess.ProcessData and self.bWaitingSettlementRsp and self.OwnerProcess.ProcessData.SettlementResult then
    self.bWaitingSettlementRsp = false
    self:OnSettlementAnimFinish()
  end
end

function Step_CSM_CM_Settlement:OnSettlementAnimFinish()
  self.FinishTimer = nil
  _SP.Logger.Log("[CoffeeMake]Step_CSM_CM_Settlement:OnSettlementFinish")
  if not self.OwnerProcess.ProcessData.SettlementResult then
    _SP.Logger.LogWarn("[CoffeeMake]Step_CSM_CM_Settlement:OnSettlementFinish SettlementResult is empty")
    self.bWaitingSettlementRsp = true
    return
  end
  self:RealOpenSettlementUI(self.OwnerProcess.ProcessData.SettlementResult)
end

function Step_CSM_CM_Settlement:RealOpenSettlementUI(SettlementResult)
  if not SettlementResult then
    _SP.Logger.LogWarn("[CoffeeMake]Step_CSM_CM_Settlement:RealOpenSettlementUI SettlementResult is empty")
    self.OwnerProcess:OnStepEnterFinished()
    self:CompleteStep()
    return
  end
  self.SettlementResult = SettlementResult
  local FirstRewardList
  if SettlementResult.RankRewards and #SettlementResult.RankRewards > 0 then
    FirstRewardList = {}
    for _, v in ipairs(SettlementResult.RankRewards) do
      FirstRewardList[#FirstRewardList + 1] = {
        itemId = v.item_id,
        itemNum = v.count
      }
    end
  end
  local StarIndexes = {}
  local bSuccess = self:_GetIsWin()
  local TotalScore = SettlementResult.TotalScore or 0
  local OrderCount = 0
  local CostSeconds = 0
  local bSkipFirstPage = true
  local ProcessData = self.OwnerProcess.ProcessData
  if ProcessData then
    OrderCount = ProcessData.MatchedOrderCount
    CostSeconds = math.floor((ProcessData.ElapsedMS or 0) / 1000)
    StarIndexes = ProcessData.StarIndexes
    if ProcessData.GameplayMode == _SP.DataManager.DataEnumTypeConfig.ECoffeeGameMode.Endless then
      bSkipFirstPage = false
    end
  end
  local activeParams = {
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.GinkgoCafe,
    LevelID = SettlementResult.StageID,
    StarIndexes = StarIndexes,
    bSuccess = true == bSuccess,
    bWin = true == bSuccess,
    TotalScore = TotalScore,
    OrderCount = OrderCount,
    CostSeconds = CostSeconds,
    FirstRewardList = FirstRewardList,
    bSkipFirstPage = bSkipFirstPage
  }
  _SP.SystemFunctionController:SwitchGroupBySystemLogic("IntelSettlementUI", activeParams, "GinkgoCafe")
end

function Step_CSM_CM_Settlement:_GetIsWin()
  local ProcessData = self.OwnerProcess.ProcessData
  if not ProcessData then
    return false
  end
  if ProcessData.GameplayMode == _SP.DataManager.DataEnumTypeConfig.ECoffeeGameMode.Endless then
    local StageData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CoffeeStage, ProcessData.StageID)
    if not StageData then
      _SP.Logger.LogCfgError("P_CoffeeStage", ProcessData.StageID, "ID", "[CoffeeMake]s_CSM_CM_CoffeeMakeProcessV2:GetHasGrindStep StageData is nil, StageID=%q", ProcessData.StageID)
      return false
    end
    local ScoreRewardNum = StageData.ScoreRewardNum
    if not ScoreRewardNum or 0 == #ScoreRewardNum then
      return false
    end
    local MaxNum = 0
    for _, ScoreRewardNumStr in pairs(ScoreRewardNum) do
      local RequireScore, Num = ScoreRewardNumStr:match("^%s*(%d+)%s*=%s*(%d+)%s*$")
      RequireScore = tonumber(RequireScore)
      Num = tonumber(Num)
      if RequireScore <= ProcessData.Score then
        MaxNum = Num
      end
    end
    return MaxNum > 0
  else
    for _, v in pairs(ProcessData.StarIndexes or {}) do
      if v > 0 then
        return true
      end
    end
  end
  return false
end

function Step_CSM_CM_Settlement:PrintStepInfo()
  _SP.Logger.LogFormat("[CoffeeMake]Step Info: StepType=%s", self.OwnerProcess:_GetStepTypeName(self.StepType))
end

return Step_CSM_CM_Settlement
