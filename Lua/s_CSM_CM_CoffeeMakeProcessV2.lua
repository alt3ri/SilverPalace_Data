local s_CSM_CM_CoffeeMakeProcessV2 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_CM_CoffeeMakeProcessV2:OnConstruct()
  self.GetActiveStageRspHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_RES_COFFEE_GET_ACTIVE_STAGE.cmd, self, self.OnGetActiveStageRsp)
  self.FinishStageRspHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_RES_COFFEE_FINISH_STAGE.cmd, self, self.OnFinishStageRsp)
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.NetOnEstablishEventID = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.OnEstablish)
  self.OnOrderAddDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnOrderTimeoutDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnOrderMatchDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnLeftTimeChangedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnScoreChangedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnFeverStateChangedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnStepEnterFinishedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnStepCompletedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnNewOrderStartDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnGameplayPausedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function s_CSM_CM_CoffeeMakeProcessV2:OnInitializeNetworkData(WaitingList)
  if _SP.ModuleManager.CurrentModuleType ~= _SP.CommonDefine.ModuleType.CoffeeMake then
    _SP.Logger.Log("[CoffeeMake]s_CSM_CM_CoffeeMakeProcessV2:OnInitializeNetworkData CurrentModuleType is not CoffeeMake")
    return
  end
  if not _SP.NetWork:IsNetMode() then
    return
  end
  if WaitingList then
    self.WaitingListHandle = WaitingList:RegisterWaitingList("InitNetData_" .. self.SubSystemName)
  end
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_REQ_COFFEE_GET_ACTIVE_STAGE, {}, false)
end

function s_CSM_CM_CoffeeMakeProcessV2:OnInitialize()
  self.CurrentStepInstance = nil
  self.bIsPaused = false
  self.ProcessData = nil
  self.ScoreCalculator = _SP.MakeClass("Module/CommonSubModule/SubModule_CoffeeMake/ModuleSystem/Util/It_CoffeeMakeScoreCalculatorV2").New(self)
end

function s_CSM_CM_CoffeeMakeProcessV2:OnActive()
  if self.StageID then
    self:StartGameplay(self.StageID)
  end
end

function s_CSM_CM_CoffeeMakeProcessV2:OnUnInitialize()
  if self.CoreTickHandle ~= nil then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
  if self.WaitingListHandle then
    self.WaitingListHandle:OnWaitingOver()
    self.WaitingListHandle = nil
  end
  _SP.NetWork:UnRegisterNetHandler(self.FinishStageRspHandle)
  _SP.NetWork:UnRegisterNetHandler(self.NetOnEstablishEventID)
  _SP.NetWork:UnRegisterNetHandler(self.GetActiveStageRspHandle)
  self:DestoryCurrentStepInstance()
  self.ProcessData = nil
  self:_SetTickEnable(false)
  _SP.SPUtil.ShowMouseCursor(false, self.SubSystemName)
  self.ScoreCalculator = nil
  self.UnlockIngreIDList = nil
  self.UnlockAddInsIDList = nil
end

function s_CSM_CM_CoffeeMakeProcessV2:OnEstablish()
  if not _SP.NetWork:IsNetMode() then
    return
  end
  if self.bWaitFinishStage == true then
    self:RequestFinishStage()
  end
end

function s_CSM_CM_CoffeeMakeProcessV2:OnGetActiveStageRsp(MsgInfo)
  if self.WaitingListHandle then
    self.WaitingListHandle:OnWaitingOver()
    self.WaitingListHandle = nil
  end
  _SP.Logger.LogFormat("[CoffeeMake]s_CSM_CM_CoffeeMakeProcessV2:OnRequestStageInfoRsp result=%q", MsgInfo.result)
  if 0 == MsgInfo.result then
    self.StageID = MsgInfo.stage_id
    self.UnlockIngreIDList = MsgInfo.unlock_ingre_ids or {}
    self.UnlockAddInsIDList = MsgInfo.unlock_add_ins_ids or {}
  else
    _SP.Logger.LogWarn("[CoffeeMake]s_CSM_CM_CoffeeMakeProcessV2:OnRequestStageInfoRsp failed, result=%q", _SP.NetWork:GetErrorMessage(MsgInfo.result))
    self:_ShowErrorToast(MsgInfo.result)
  end
end

function s_CSM_CM_CoffeeMakeProcessV2:ResetMakingOrder()
  _SP.Logger.Log("[CoffeeMake]s_CSM_CM_CoffeeMakeProcessV2:ResetMakingOrder")
  if not self.ProcessData then
    return
  end
  self.ProcessData.StepResultList = {}
  local CoffeeMakeHUDModule = self:GetOtherSubModule("CoffeeMakeHUD")
  if CoffeeMakeHUDModule and self.CurrentStepInstance then
    CoffeeMakeHUDModule:CloseStepWidget(self.CurrentStepInstance.StepType)
  end
  self:DestoryCurrentStepInstance()
  self:ChangeStep(self.SubModuleConfig.CoffeeMakeProcessStepType.SelectBeans)
end

function s_CSM_CM_CoffeeMakeProcessV2:StartGameplay(StageID)
  _SP.Logger.LogFormat("[CoffeeMake]s_CSM_CM_CoffeeMakeProcessV2:StartGameplay StageID=%q", StageID)
  local bSuccess = self:InitStage(StageID)
  if not bSuccess then
    _SP.Logger.LogWarn("[CoffeeMake]s_CSM_CM_CoffeeMakeProcessV2:StartGameplay InitStage failed, StageID=%q", StageID)
    return
  end
  _SP.Logger.LogFormat("[CoffeeMake]s_CSM_CM_CoffeeMakeProcessV2:OnGameSystemActiveStart")
  self:_SetTickEnable(true)
  self:SetPauseEnable(true)
  self:ChangeStep(self.SubModuleConfig.CoffeeMakeProcessStepType.PreCountDown)
  _SP.SPUtil.ShowMouseCursor(true, self.SubSystemName)
  self:_TrackPlayStart()
end

function s_CSM_CM_CoffeeMakeProcessV2:InitStage(StageID)
  self.QuitReason = nil
  _SP.Logger.LogFormat("[CoffeeMake]s_CSM_CM_CoffeeMakeProcessV2:InitStage StageID=%q", StageID)
  local StageData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CoffeeStage, StageID)
  if not StageData then
    _SP.Logger.LogCfgError("P_CoffeeStage", StageID, nil, "[CoffeeMake]s_CSM_CM_CoffeeMakeProcessV2:InitStage StageData is nil, StageID=%q", StageID)
    return false
  end
  local C_CoffeeOrderSpawnTemplateRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CoffeeOrderSpawnTemplate, StageData.OrderSpawnTemplate)
  if not C_CoffeeOrderSpawnTemplateRow then
    _SP.Logger.LogCfgError("C_CoffeeOrderSpawnTemplate", StageData.OrderSpawnTemplate, nil, "[CoffeeMake]s_CSM_CM_CoffeeMakeProcessV2:InitStage C_CoffeeOrderSpawnTemplateRow is nil, StageID=%q, OrderSpawnTemplate=%q", StageID, StageData.OrderSpawnTemplate)
    return false
  end
  self.ProcessData = {
    StageID = StageID,
    GameplayMode = StageData.CoffeeGameMode,
    SpawnTemplateID = StageData.OrderSpawnTemplate,
    TotalDurationMS = StageData.StageTime or 0,
    ElapsedMS = 0,
    ActiveOrderList = {},
    CompletedOrderList = {},
    MaxPendingNum = 4,
    MatchedOrderCount = 0,
    SpawnedOrderCount = 0,
    StepResultList = {},
    Score = 0,
    ConsecutiveMatchCount = 0,
    FeverMultiplier = 1.0,
    StarIndexes = {},
    ScoreReachTimeMS = nil,
    ScoreTarget = StageData.Condition1Value,
    SettlementResult = nil
  }
  if self.ProcessData.GameplayMode == _SP.DataManager.DataEnumTypeConfig.ECoffeeGameMode.Normal then
    local C_CoffeeOrderSpawnTimelineTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CoffeeOrderSpawnTimeline)
    local TimeLineDataList = {}
    for _, v in pairs(C_CoffeeOrderSpawnTimelineTable or {}) do
      if v.TimelineID == C_CoffeeOrderSpawnTemplateRow.TimelineID then
        table.insert(TimeLineDataList, v)
      end
    end
    if not next(TimeLineDataList) then
      _SP.Logger.LogWarn("[CoffeeMake]s_CSM_CM_CoffeeMakeProcessV2:InitStage not found TimelineDataList, StageID=%q", StageID)
      return false
    end
    table.sort(TimeLineDataList, function(A, B)
      return (A.SpawnTimeMS or 0) < (B.SpawnTimeMS or 0)
    end)
    self.ProcessData.NormalModeData = {
      TimeLineDataList = TimeLineDataList,
      EmptyPushDelayMS = C_CoffeeOrderSpawnTemplateRow.EmptyPushDelayMS or 0,
      EmptyDurationMS = 0,
      TimelineSpawnedSet = {}
    }
  elseif self.ProcessData.GameplayMode == _SP.DataManager.DataEnumTypeConfig.ECoffeeGameMode.Endless then
    local C_CoffeeOrderEndlessStageTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CoffeeOrderEndlessStage)
    local EndlessStageDataList = {}
    for _, v in pairs(C_CoffeeOrderEndlessStageTable or {}) do
      if v.Group == C_CoffeeOrderSpawnTemplateRow.EndlessStageGroupID then
        table.insert(EndlessStageDataList, v)
      end
    end
    self.ProcessData.EndlessModeData = {
      GroupID = C_CoffeeOrderSpawnTemplateRow.EndlessStageGroupID,
      GroupIndex = 1,
      EndlessStageDataList = EndlessStageDataList,
      EndlessPushAccumMS = 0,
      EndlessOrderPushMS = 0
    }
    if #EndlessStageDataList > 0 then
      self.ProcessData.EndlessModeData.EndlessOrderPushMS = EndlessStageDataList[1].OrderPushMS or 10000
    else
      _SP.Logger.LogWarn("[CoffeeMake]s_CSM_CM_CoffeeMakeProcessV2:InitStage EndlessStageDataList is empty, StageID=%q", StageID)
      return false
    end
  else
    _SP.Logger.LogWarn("[CoffeeMake]s_CSM_CM_CoffeeMakeProcessV2:_ApplySpawnTemplateToProcessData unknown GameplayMode=%s", self.ProcessData.GameplayMode)
    return false
  end
  _SP.Logger.LogFormat("[CoffeeMake]s_CSM_CM_CoffeeMakeProcessV2:InitStage InitStage success, StageID=%q GameplayMode=%s", StageID, self.ProcessData.GameplayMode)
  return true
end

function s_CSM_CM_CoffeeMakeProcessV2:OnCoreTick(DeltaTime)
  if not self.ProcessData then
    return
  end
  if self.CurrentStepInstance then
    self.CurrentStepInstance:OnTick(DeltaTime)
  end
  if self.EnterSettlementTimer then
    self.EnterSettlementTimer:TickEvent(DeltaTime)
  end
  if self.bIsPaused then
    return
  end
  local DeltaMS = DeltaTime * 1000
  self.ProcessData.ElapsedMS = self.ProcessData.ElapsedMS + DeltaMS
  if self.ProcessData.ElapsedMS >= self.ProcessData.TotalDurationMS then
    self:_TryFinishGameplay()
    return
  end
  self:_UpdateActiveOrders(DeltaMS)
  self:_UpdateOrderSpawning(DeltaMS)
  if self.ProcessData.GameplayMode == _SP.DataManager.DataEnumTypeConfig.ECoffeeGameMode.Normal and self:_IsNormalModeAllOrdersCleared() then
    _SP.Logger.Log("[CoffeeMake]s_CSM_CM_CoffeeMakeProcessV2:OnCoreTick all orders cleared in normal mode, trigger settlement")
    self.QuitReason = "2"
    self:_TryFinishGameplay()
  end
end

function s_CSM_CM_CoffeeMakeProcessV2:_UpdateActiveOrders(DeltaMS)
  local ToRemove
  for i, Order in pairs(self.ProcessData.ActiveOrderList) do
    Order.RemainingMS = Order.RemainingMS - DeltaMS
    if Order.RemainingMS <= 0 then
      ToRemove = ToRemove or {}
      table.insert(ToRemove, i)
    end
  end
  if ToRemove then
    for i = #ToRemove, 1, -1 do
      local Order = self.ProcessData.ActiveOrderList[ToRemove[i]]
      if Order then
        _SP.Logger.LogFormat("[CoffeeMake]s_CSM_CM_CoffeeMakeProcessV2:_UpdateActiveOrders removed order (timeout), ID=%q", Order.OrderID)
        self.OnOrderTimeoutDelegate:Broadcast(Order)
        table.insert(self.ProcessData.CompletedOrderList, {
          OrderID = Order.OrderID,
          bSuccess = false
        })
        table.remove(self.ProcessData.ActiveOrderList, ToRemove[i])
      end
    end
    self:_BreakFever("order_timeout")
  end
end

function s_CSM_CM_CoffeeMakeProcessV2:_UpdateOrderSpawning(DeltaMS)
  if self.ProcessData.GameplayMode == _SP.DataManager.DataEnumTypeConfig.ECoffeeGameMode.Normal then
    self:_UpdateNormalModeSpawning(DeltaMS)
  elseif self.ProcessData.GameplayMode == _SP.DataManager.DataEnumTypeConfig.ECoffeeGameMode.Endless then
    self:_UpdateEndlessModeSpawning(DeltaMS)
  end
end

function s_CSM_CM_CoffeeMakeProcessV2:_UpdateNormalModeSpawning(DeltaMS)
  if not self.ProcessData.NormalModeData then
    _SP.Logger.LogWarn("[CoffeeMake]s_CSM_CM_CoffeeMakeProcessV2:_UpdateNormalModeSpawning NormalModeData is nil")
    return
  end
  local PendingCount = _SP.SPUtil.CountTableNum(self.ProcessData.ActiveOrderList)
  if PendingCount <= 0 then
    self.ProcessData.NormalModeData.EmptyDurationMS = self.ProcessData.NormalModeData.EmptyDurationMS + DeltaMS
    if self.ProcessData.NormalModeData.EmptyDurationMS >= self.ProcessData.NormalModeData.EmptyPushDelayMS then
      self:_TriggerNextTimelineRowEarly()
      self.ProcessData.NormalModeData.EmptyDurationMS = 0
    end
  else
    self.ProcessData.NormalModeData.EmptyDurationMS = 0
  end
  self:_CheckAndTriggerTimelineByTime()
end

function s_CSM_CM_CoffeeMakeProcessV2:_CheckAndTriggerTimelineByTime()
  if not self.ProcessData.NormalModeData then
    return
  end
  local SpawnedSet = self.ProcessData.NormalModeData.TimelineSpawnedSet
  for _, v in ipairs(self.ProcessData.NormalModeData.TimeLineDataList) do
    if v.SpawnTimeMS <= self.ProcessData.ElapsedMS and not SpawnedSet[v.ID] then
      _SP.Logger.LogFormat("[CoffeeMake]s_CSM_CM_CoffeeMakeProcessV2:_CheckAndTriggerTimelineByTime trigger row RowID=%q SpawnTimeMS=%s TimelineID=%q ElapsedMS=%s OrderIDs=%s", tostring(v.ID), tostring(v.SpawnTimeMS), tostring(v.TimelineID), tostring(self.ProcessData.ElapsedMS), table.concat(v.OrderIDs or {}, ","))
      self:_TriggerTimelineRow(v)
      SpawnedSet[v.ID] = true
    end
  end
end

function s_CSM_CM_CoffeeMakeProcessV2:_IsNormalModeAllOrdersCleared()
  local NormalModeData = self.ProcessData.NormalModeData
  if not NormalModeData then
    return false
  end
  if #self.ProcessData.ActiveOrderList > 0 then
    return false
  end
  local SpawnedSet = NormalModeData.TimelineSpawnedSet
  for _, v in ipairs(NormalModeData.TimeLineDataList) do
    if not SpawnedSet[v.ID] then
      return false
    end
  end
  return true
end

function s_CSM_CM_CoffeeMakeProcessV2:_TriggerTimelineRow(TimelineRow)
  for _, OrderID in ipairs(TimelineRow.OrderIDs or {}) do
    self:_AddActiveOrder(OrderID)
  end
end

function s_CSM_CM_CoffeeMakeProcessV2:_TriggerNextTimelineRowEarly()
  if not self.ProcessData.NormalModeData then
    return
  end
  local NearestRow
  local SpawnedSet = self.ProcessData.NormalModeData.TimelineSpawnedSet
  for _, Row in ipairs(self.ProcessData.NormalModeData.TimeLineDataList) do
    if not SpawnedSet[Row.ID] then
      if Row.CanEmptyPush == false then
        _SP.Logger.LogFormat("[CoffeeMake]s_CSM_CM_CoffeeMakeProcessV2:_TriggerNextTimelineRowEarly skipped CanEmptyPush=false, RowID=%q", Row.ID)
      else
        NearestRow = Row
        break
      end
    end
  end
  if NearestRow then
    self:_TriggerTimelineRow(NearestRow)
    SpawnedSet[NearestRow.ID] = true
    _SP.Logger.LogFormat("[CoffeeMake]s_CSM_CM_CoffeeMakeProcessV2:_TriggerNextTimelineRowEarly triggered nearest row RowID=%q SpawnTimeMS=%s of TimelineID=%q", NearestRow.ID, NearestRow.SpawnTimeMS, NearestRow.TimelineID)
  else
    _SP.Logger.LogFormat("[CoffeeMake]s_CSM_CM_CoffeeMakeProcessV2:_TriggerNextTimelineRowEarly no nearest row found")
  end
end

function s_CSM_CM_CoffeeMakeProcessV2:_UpdateEndlessModeSpawning(DeltaMS)
  local EndlessData = self.ProcessData.EndlessModeData
  if not EndlessData then
    return
  end
  EndlessData.EndlessPushAccumMS = EndlessData.EndlessPushAccumMS + DeltaMS
  local PendingCount = #self.ProcessData.ActiveOrderList
  if PendingCount <= 0 then
    self:_UpdateEndlessDifficulty()
    self:_SpawnEndlessOrder()
    EndlessData.EndlessPushAccumMS = 0
  elseif EndlessData.EndlessPushAccumMS >= EndlessData.EndlessOrderPushMS and PendingCount < self.ProcessData.MaxPendingNum then
    self:_UpdateEndlessDifficulty()
    self:_SpawnEndlessOrder()
    EndlessData.EndlessPushAccumMS = 0
  end
end

function s_CSM_CM_CoffeeMakeProcessV2:_UpdateEndlessDifficulty()
  local EndlessData = self.ProcessData.EndlessModeData
  if not EndlessData then
    return
  end
  local StageDataList = EndlessData.EndlessStageDataList
  if not StageDataList or 0 == #StageDataList then
    _SP.Logger.LogWarn("[CoffeeMake]...StageDataList is empty")
    return
  end
  local SpawnedOrderCount = self.ProcessData.SpawnedOrderCount
  local NewIndex = EndlessData.GroupIndex
  while StageDataList[NewIndex + 1] and SpawnedOrderCount >= StageDataList[NewIndex + 1].StartOrderNum do
    NewIndex = NewIndex + 1
  end
  if NewIndex ~= EndlessData.GroupIndex then
    EndlessData.GroupIndex = NewIndex
    _SP.Logger.LogFormat("[CoffeeMake]...GroupIndex advanced to %s", tostring(NewIndex))
  end
  local CurrentStage = StageDataList[EndlessData.GroupIndex]
  if not CurrentStage then
    return
  end
  self.ProcessData.MaxPendingNum = CurrentStage.MaxPendingNum or 4
  EndlessData.EndlessOrderPushMS = CurrentStage.OrderPushMS or 10000
  EndlessData.PoolID = CurrentStage.PoolID
  _SP.Logger.LogFormat("[CoffeeMake]s_CSM_CM_CoffeeMakeProcessV2:_UpdateEndlessDifficulty GroupIndex=%s SpawnedOrderCount=%s MatchedCount=%s MaxPending=%s PushMS=%s PoolID=%s", EndlessData.GroupIndex, SpawnedOrderCount, self.ProcessData.MatchedOrderCount, self.ProcessData.MaxPendingNum, EndlessData.EndlessOrderPushMS, EndlessData.PoolID)
end

function s_CSM_CM_CoffeeMakeProcessV2:_SpawnEndlessOrder()
  local EndlessData = self.ProcessData.EndlessModeData
  if not EndlessData then
    return
  end
  local PoolItemTableRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CoffeeOrderPoolItem, EndlessData.PoolID)
  if not PoolItemTableRow then
    _SP.Logger.LogCfgError("C_CoffeeOrderPoolItem", EndlessData.PoolID, nil, "[CoffeeMake]s_CSM_CM_CoffeeMakeProcessV2:_SpawnEndlessOrder PoolItemTableRow is nil, PoolID=%q", EndlessData.PoolID)
    return
  end
  local IDList = PoolItemTableRow.OrderID
  local WeightList = PoolItemTableRow.Weight
  if not (IDList and WeightList) or #IDList ~= #WeightList or 0 == #IDList then
    _SP.Logger.LogWarn("[CoffeeMake]s_CSM_CM_CoffeeMakeProcessV2:_SpawnEndlessOrder invalid IDList or WeightList")
    return
  end
  local TotalWeight = 0
  for _, W in ipairs(WeightList) do
    TotalWeight = TotalWeight + (W or 0)
  end
  if 0 == TotalWeight then
    _SP.Logger.LogWarn("[CoffeeMake]s_CSM_CM_CoffeeMakeProcessV2:_SpawnEndlessOrder total weight is 0")
    return
  end
  local RandValue = math.random(1, TotalWeight)
  local AccumWeight = 0
  local SelectedOrderID = 1
  for i, W in ipairs(WeightList) do
    AccumWeight = AccumWeight + (W or 0)
    if RandValue <= AccumWeight then
      SelectedOrderID = IDList[i]
      break
    end
  end
  SelectedOrderID = SelectedOrderID or IDList[#IDList]
  _SP.Logger.LogFormat("[CoffeeMake]s_CSM_CM_CoffeeMakeProcessV2:_SpawnEndlessOrder SelectedOrderID=%s, PoolID=%s", tostring(SelectedOrderID), tostring(EndlessData.PoolID))
  self:_AddActiveOrder(SelectedOrderID)
end

function s_CSM_CM_CoffeeMakeProcessV2:_AddActiveOrder(OrderID)
  local OrderData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CoffeeOrder, OrderID)
  if not OrderData then
    _SP.Logger.LogCfgError("C_CoffeeOrder", OrderID, nil, "[CoffeeMake]s_CSM_CM_CoffeeMakeProcessV2:_AddActiveOrder OrderData is nil, OrderID=%q", OrderID)
    return
  end
  for _, ExistingOrder in ipairs(self.ProcessData.ActiveOrderList) do
    if ExistingOrder.OrderID == OrderID then
      _SP.Logger.LogFormat("[CoffeeMake]s_CSM_CM_CoffeeMakeProcessV2:_AddActiveOrder OrderID=%q already exists in active list, skipping", OrderID)
      return
    end
  end
  if #self.ProcessData.ActiveOrderList >= self.ProcessData.MaxPendingNum then
    _SP.Logger.LogFormat("[CoffeeMake]s_CSM_CM_CoffeeMakeProcessV2:_AddActiveOrder at max pending num=%s, skipping", self.ProcessData.MaxPendingNum)
    return
  end
  local OrderLimitMS = OrderData.OrderTime and OrderData.OrderTime or 30000
  local RemainingMS = OrderLimitMS
  local OrderID_Num = self.ProcessData.SpawnedOrderCount + 1
  local NewOrder = {
    ID = OrderID_Num,
    OrderID = OrderID,
    RemainingMS = RemainingMS,
    SpawnTime = self.ProcessData.ElapsedMS,
    OrderTimeMS = OrderLimitMS
  }
  table.insert(self.ProcessData.ActiveOrderList, NewOrder)
  self.ProcessData.SpawnedOrderCount = self.ProcessData.SpawnedOrderCount + 1
  _SP.Logger.LogFormat("[CoffeeMake]s_CSM_CM_CoffeeMakeProcessV2:_AddActiveOrder ID=%s OrderID=%q Remaining=%s SpawnedOrderCount=%s", OrderID_Num, OrderID, RemainingMS, self.ProcessData.SpawnedOrderCount)
  self.OnOrderAddDelegate:Broadcast(NewOrder)
end

function s_CSM_CM_CoffeeMakeProcessV2:AppendStepResult(StepResult)
  if not self.ProcessData then
    return
  end
  table.insert(self.ProcessData.StepResultList, StepResult)
end

function s_CSM_CM_CoffeeMakeProcessV2:CheckOrderMatch(IngreID, CupInt, AddInsList)
  if not self.ProcessData or not next(self.ProcessData.ActiveOrderList) then
    _SP.Logger.LogWarn("[CoffeeMake]s_CSM_CM_CoffeeMakeProcessV2:CheckOrderMatch no active orders")
    return nil
  end
  local SortedOrders = self:_GetOrdersSortedByRemainingTime()
  for _, Order in ipairs(SortedOrders) do
    if self:_IsOrderMatched(Order, IngreID, CupInt, AddInsList) then
      self:_RemoveActiveOrderByID(Order.ID)
      self:_OnOrderMatched(Order)
      _SP.Logger.LogFormat("[CoffeeMake]s_CSM_CM_CoffeeMakeProcessV2:CheckOrderMatch matched ID=%s OrderID=%q Remaining=%s", Order.ID, Order.OrderID, Order.RemainingMS)
      return Order
    end
  end
  self:_BreakFever("order_mismatch")
  _SP.Logger.LogFormat("[CoffeeMake]s_CSM_CM_CoffeeMakeProcessV2:CheckOrderMatch no match found, IngreID=%q CupInt=%q AddInsList=%s", IngreID, CupInt, table.concat(AddInsList or {}, ","))
  return nil
end

function s_CSM_CM_CoffeeMakeProcessV2:_BreakFever(Reason)
  if self.ProcessData.ConsecutiveMatchCount >= self.ScoreCalculator.Config.FeverTriggerCount then
    _SP.Logger.LogFormat("[CoffeeMake]s_CSM_CM_CoffeeMakeProcessV2:_BreakFever Reason=%q, ConsecutiveMatchCount was %s, now reset to 0", Reason, self.ProcessData.ConsecutiveMatchCount)
    self.OnFeverStateChangedDelegate:Broadcast(false)
  end
  self.ProcessData.ConsecutiveMatchCount = 0
end

function s_CSM_CM_CoffeeMakeProcessV2:_OnOrderMatched(Order)
  if not self.ProcessData or not self.ScoreCalculator then
    return nil
  end
  self.ProcessData.MatchedOrderCount = self.ProcessData.MatchedOrderCount + 1
  local WasFever = self.ProcessData.ConsecutiveMatchCount >= self.ScoreCalculator.Config.FeverTriggerCount
  self.ProcessData.ConsecutiveMatchCount = self.ProcessData.ConsecutiveMatchCount + 1
  local IsFever = self.ProcessData.ConsecutiveMatchCount >= self.ScoreCalculator.Config.FeverTriggerCount
  local OrderScore = self.ScoreCalculator:CalculateOrderScore(Order)
  self.ProcessData.Score = self.ProcessData.Score + OrderScore
  if self.ProcessData.ScoreTarget and not self.ProcessData.ScoreReachTimeMS and self.ProcessData.Score >= self.ProcessData.ScoreTarget then
    self.ProcessData.ScoreReachTimeMS = self.ProcessData.ElapsedMS
  end
  table.insert(self.ProcessData.CompletedOrderList, {
    OrderID = Order.OrderID,
    bSuccess = true
  })
  _SP.Logger.LogFormat("[CoffeeMake]s_CSM_CM_CoffeeMakeProcessV2:_OnOrderMatched Score=%s TotalScore=%s ConsecutiveMatch=%s", OrderScore, self.ProcessData.Score, self.ProcessData.ConsecutiveMatchCount)
  self.OnOrderMatchDelegate:Broadcast(Order, OrderScore)
  self:_ExtendDurationOnMatch(Order.OrderID)
  self.OnScoreChangedDelegate:Broadcast(self.ProcessData.Score, IsFever)
  if not WasFever and IsFever then
    self.OnFeverStateChangedDelegate:Broadcast(true)
  end
end

function s_CSM_CM_CoffeeMakeProcessV2:_GetOrdersSortedByRemainingTime()
  local Sorted = {}
  for _, Order in ipairs(self.ProcessData.ActiveOrderList) do
    table.insert(Sorted, Order)
  end
  table.sort(Sorted, function(a, b)
    return a.RemainingMS < b.RemainingMS
  end)
  return Sorted
end

function s_CSM_CM_CoffeeMakeProcessV2:_ExtendDurationOnMatch(OrderID)
  if self.ProcessData.GameplayMode ~= _SP.DataManager.DataEnumTypeConfig.ECoffeeGameMode.Endless then
    return
  end
  local OrderData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CoffeeOrder, OrderID)
  if not OrderData then
    return
  end
  local AddDurationMS = OrderData.AddTotalDurationMS
  if AddDurationMS and AddDurationMS > 0 then
    self.ProcessData.TotalDurationMS = self.ProcessData.TotalDurationMS + AddDurationMS
    _SP.Logger.LogFormat("[CoffeeMake]s_CSM_CM_CoffeeMakeProcessV2:_ExtendDurationOnMatch OrderID=%q AddDurationMS=%s TotalDurationMS=%s", OrderID, AddDurationMS, self.ProcessData.TotalDurationMS)
    self.OnLeftTimeChangedDelegate:Broadcast(AddDurationMS)
  end
end

function s_CSM_CM_CoffeeMakeProcessV2:_IsOrderMatched(Order, IngreID, CupInt, AddInsList)
  local OrderData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CoffeeOrder, Order.OrderID)
  if not OrderData then
    _SP.Logger.LogCfgError("C_CoffeeOrder", Order.OrderID, nil, "[CoffeeMake]s_CSM_CM_CoffeeMakeProcessV2:_IsOrderMatched OrderData is nil, OrderID=%q", Order.OrderID)
    return false
  end
  if OrderData.Cup and OrderData.Cup ~= CupInt then
    return false
  end
  if OrderData.IngreID and OrderData.IngreID ~= IngreID then
    return false
  end
  if not OrderData.AddInsList or not next(OrderData.AddInsList) then
    return true
  end
  if not AddInsList or not next(AddInsList) then
    return false
  end
  local PlayerAddInsSet = {}
  for _, v in ipairs(AddInsList) do
    PlayerAddInsSet[v] = true
  end
  for _, v in ipairs(OrderData.AddInsList) do
    if not PlayerAddInsSet[v] then
      return false
    end
  end
  return true
end

function s_CSM_CM_CoffeeMakeProcessV2:_RemoveActiveOrderByID(ID)
  for i, Order in ipairs(self.ProcessData.ActiveOrderList) do
    if Order.ID == ID then
      table.remove(self.ProcessData.ActiveOrderList, i)
      return
    end
  end
end

function s_CSM_CM_CoffeeMakeProcessV2:_TryFinishGameplay()
  self:OnGameplayPaused(true)
  self:SetPauseEnable(false)
  self:CheckAndPullTimeUp()
end

function s_CSM_CM_CoffeeMakeProcessV2:OnStepEnterFinished()
  if self.CurrentStepInstance then
    _SP.Logger.LogFormat("[CoffeeMake]s_CSM_CM_CoffeeMakeProcessV2:OnStepEnterFinished, CurrentStep=%q", self:_GetStepTypeName(self.CurrentStepInstance.StepType))
    self.OnStepEnterFinishedDelegate:Broadcast(self.CurrentStepInstance.StepType)
  end
end

function s_CSM_CM_CoffeeMakeProcessV2:OnStepCompleted()
  if not self.CurrentStepInstance then
    _SP.Logger.LogWarn("[CoffeeMake]s_CSM_CM_CoffeeMakeProcessV2:OnStepCompleted CurrentStepInstance is nil")
    return
  end
  self.OnStepCompletedDelegate:Broadcast(self.CurrentStepInstance.StepType)
  local NextStepType = self:_ResolveNextStepType(self.CurrentStepInstance.StepType)
  _SP.Logger.LogFormat("[CoffeeMake]s_CSM_CM_CoffeeMakeProcessV2:OnStepCompleted CurrentStepType=%s NextStepType=%s", self:_GetStepTypeName(self.CurrentStepInstance.StepType), self:_GetStepTypeName(NextStepType))
  self:ChangeStep(NextStepType)
end

function s_CSM_CM_CoffeeMakeProcessV2:CheckAndPullTimeUp()
  _SP.Logger.LogFormat("[CoffeeMake]s_CSM_CM_CoffeeMakeProcessV2:CheckAndPullTimeUp")
  local CoffeeMakeHUDModule = self:GetOtherSubModule("CoffeeMakeHUD")
  if CoffeeMakeHUDModule and self.CurrentStepInstance then
    CoffeeMakeHUDModule:CloseStepWidget(self.CurrentStepInstance.StepType)
  end
  if self.ProcessData.ElapsedMS >= self.ProcessData.TotalDurationMS then
    if CoffeeMakeHUDModule then
      CoffeeMakeHUDModule:ShowTimeUp(self, self.EnterSettlementStep)
    end
  elseif not self.EnterSettlementTimer then
    local CurrentStep = self.CurrentStepInstance
    if CurrentStep and CurrentStep.StepType == self.SubModuleConfig.CoffeeMakeProcessStepType.SelectBeans and CurrentStep.FinishTimer then
      self.EnterSettlementTimer = _SP.DeclarationUtil.LuaTimerEvent()
      self.EnterSettlementTimer:Bind(self, self.EnterSettlementStep)
      self.EnterSettlementTimer:Start(false, CurrentStep.FinishTimer:GetRemainingTime())
      _SP.Logger.LogFormat("[CoffeeMake]s_CSM_CM_CoffeeMakeProcessV2:CheckAndPullTimeUp EnterSettlementTimer start, remaining time=%s", CurrentStep.FinishTimer:GetRemainingTime())
    else
      self:EnterSettlementStep()
    end
  else
    _SP.Logger.LogWarn("[CoffeeMake]s_CSM_CM_CoffeeMakeProcessV2:CheckAndPullTimeUp EnterSettlementTimer is not nil")
  end
end

function s_CSM_CM_CoffeeMakeProcessV2:EnterSettlementStep()
  _SP.Logger.LogFormat("[CoffeeMake]s_CSM_CM_CoffeeMakeProcessV2:EnterSettlementStep")
  self.EnterSettlementTimer = nil
  self:ChangeStep(self.SubModuleConfig.CoffeeMakeProcessStepType.Settlement)
end

function s_CSM_CM_CoffeeMakeProcessV2:RequestFinishStage(MatchedCount, TotalScore)
  _SP.Logger.LogFormat("[CoffeeMake]s_CSM_CM_CoffeeMakeProcessV2:RequestFinishStage MatchedCount=%q TotalScore=%q", MatchedCount, TotalScore)
  local Count = MatchedCount
  Count = Count or self.ProcessData and self.ProcessData.MatchedOrderCount or 0
  local Score = TotalScore
  Score = Score or self.ProcessData and self.ProcessData.Score or 0
  local StageID = self.ProcessData and self.ProcessData.StageID or 0
  local IndexStar = self:_CalculateStageStar()
  local ReqBody = {
    stage_id = StageID,
    total_score = Score,
    index_star = IndexStar
  }
  self.bWaitFinishStage = true
  _SP.Logger.LogFormat("[CoffeeMake]s_CSM_CM_CoffeeMakeProcessV2:RequestFinishStage stage_id=%q total_score=%q", StageID, Score)
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_REQ_COFFEE_FINISH_STAGE, ReqBody, true)
end

function s_CSM_CM_CoffeeMakeProcessV2:OnFinishStageRsp(MsgInfo)
  _SP.Logger.LogFormat("[CoffeeMake]s_CSM_CM_CoffeeMakeProcessV2:OnFinishStageRsp result=%q", MsgInfo.result)
  self.bWaitFinishStage = nil
  if 0 == MsgInfo.result then
    _SP.Logger.Log("[CoffeeMake]s_CSM_CM_CoffeeMakeProcessV2:OnFinishStageRsp success")
    local SettlementResult = {
      StageID = MsgInfo.stage_id,
      TotalScore = MsgInfo.total_score,
      IndexStar = MsgInfo.index_star,
      RankRewards = MsgInfo.rank_rewards,
      IsNewBest = MsgInfo.is_new_best
    }
    self.ProcessData.SettlementResult = SettlementResult
    self:_TrackPlayEnd()
  else
    _SP.Logger.LogWarn("[CoffeeMake]s_CSM_CM_CoffeeMakeProcessV2:OnFinishStageRsp failed, result=%q", _SP.NetWork:GetErrorMessage(MsgInfo.result))
    self:_ShowErrorToast(MsgInfo.result)
  end
end

function s_CSM_CM_CoffeeMakeProcessV2:_CalculateStageStar()
  self.ProcessData.StarIndexes = {}
  local TempIndexStar = self.ProcessData.StarIndexes
  local StageData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CoffeeStage, self.ProcessData.StageID)
  if not StageData or StageData.CoffeeGameMode ~= _SP.DataManager.DataEnumTypeConfig.ECoffeeGameMode.Normal then
    _SP.Logger.LogCfgError("P_CoffeeStage", self.ProcessData.StageID, nil, "[CoffeeMake]s_CSM_CM_CoffeeMakeProcessV2:_CalculateStageStar StageData is nil or CoffeeGameMode is not Normal, StageID=%q", self.ProcessData.StageID)
    return TempIndexStar
  end
  local Index1 = self.ScoreCalculator:GetTotalScore()
  local Index2 = self.ScoreCalculator:GetScoreReachTime()
  local Index3 = self.ScoreCalculator:GetMaxComboCount()
  local TargetTotalScore = StageData.Condition1Value or 0
  local TimeLimitMS = StageData.Condition2Value or 0
  local TargetCombo = StageData.Condition3Value or 0
  if Index1 >= TargetTotalScore then
    _SP.Logger.LogFormat("[CoffeeMake]s_CSM_CM_CoffeeMakeProcessV2:_CalculateStageStar Index1 >= TargetTotalScore, Index1=%s TargetTotalScore=%s", tostring(Index1), tostring(TargetTotalScore))
    table.insert(TempIndexStar, 1)
  end
  if Index2 and Index2 <= TimeLimitMS then
    _SP.Logger.LogFormat("[CoffeeMake]s_CSM_CM_CoffeeMakeProcessV2:_CalculateStageStar Index2 <= TimeLimitMS, Index2=%s TimeLimitMS=%s", tostring(Index2), tostring(TimeLimitMS))
    table.insert(TempIndexStar, 2)
  end
  if Index3 >= TargetCombo then
    _SP.Logger.LogFormat("[CoffeeMake]s_CSM_CM_CoffeeMakeProcessV2:_CalculateStageStar Index3 >= TargetCombo, Index3=%s TargetCombo=%s", tostring(Index3), tostring(TargetCombo))
    table.insert(TempIndexStar, 3)
  end
  return TempIndexStar
end

function s_CSM_CM_CoffeeMakeProcessV2:ChangeStep(StepType)
  local Config = self.SubModuleConfig
  if StepType == Config.CoffeeMakeProcessStepType.None then
    _SP.Logger.LogWarn("[CoffeeMake]s_CSM_CM_CoffeeMakeProcessV2:ChangeStep invalid StepType")
    return
  end
  local NextStep = self:_CreateStep(StepType)
  if not NextStep then
    _SP.Logger.LogWarn("[CoffeeMake]s_CSM_CM_CoffeeMakeProcessV2:ChangeStep _CreateStep failed, StepType=" .. self:_GetStepTypeName(StepType))
    return
  end
  self:DestoryCurrentStepInstance()
  self.CurrentStepInstance = NextStep
  self.CurrentStepInstance:OnEnter()
  if StepType == Config.CoffeeMakeProcessStepType.SelectBeans then
    self.ProcessData.StepResultList = {}
    self.OnNewOrderStartDelegate:Broadcast()
  end
  _SP.Logger.LogFormat("[CoffeeMake]s_CSM_CM_CoffeeMakeProcessV2:ChangeStep to StepType=%s", self:_GetStepTypeName(StepType))
end

function s_CSM_CM_CoffeeMakeProcessV2:_ResolveNextStepType(CompletedStepType)
  local T = self.SubModuleConfig.CoffeeMakeProcessStepType
  local NextStepType = T.None
  if CompletedStepType == T.PreCountDown then
    NextStepType = T.SelectBeans
  elseif CompletedStepType == T.SelectBeans then
    NextStepType = T.AddIns
  elseif CompletedStepType == T.AddIns then
    local MatchedOrder = self:FindCurResultAnyOrderMatched()
    if not MatchedOrder then
      NextStepType = T.SelectBeans
    elseif self:GetHasGrindStep() then
      NextStepType = T.Grind
    elseif self:HasMilkInAddIns() then
      NextStepType = T.Foam
    else
      NextStepType = T.SelectBeans
    end
  elseif CompletedStepType == T.Grind then
    if self:HasMilkInAddIns() then
      NextStepType = T.Foam
    else
      NextStepType = T.SelectBeans
    end
  elseif CompletedStepType == T.Foam then
    NextStepType = T.SelectBeans
  end
  _SP.Logger.LogFormat("[CoffeeMake]s_CSM_CM_CoffeeMakeProcessV2:_ResolveNextStepType CompletedStep=%s NextStep=%s", self:_GetStepTypeName(CompletedStepType), self:_GetStepTypeName(NextStepType))
  return NextStepType
end

function s_CSM_CM_CoffeeMakeProcessV2:FindCurResultAnyOrderMatched()
  if not self.ProcessData then
    _SP.Logger.LogWarn("[CoffeeMake]s_CSM_CM_CoffeeMakeProcessV2:FindCurResultAnyOrderMatched ProcessData is nil")
    return
  end
  local IngreID, CupInt, AddInsIDList
  local StepResultList = self.ProcessData.StepResultList
  local T = self.SubModuleConfig.CoffeeMakeProcessStepType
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
  _SP.Logger.LogFormat("[CoffeeMake]s_CSM_CM_CoffeeMakeProcessV2:FindCurResultAnyOrderMatched IngreID=%q CupInt=%q AddInsIDList=%s", IngreID, CupInt, table.concat(AddInsIDList or {}, ","))
  local SortedOrders = self:_GetOrdersSortedByRemainingTime()
  for _, Order in ipairs(SortedOrders) do
    if self:_IsOrderMatched(Order, IngreID, CupInt, AddInsIDList) then
      _SP.Logger.LogFormat("[CoffeeMake]s_CSM_CM_CoffeeMakeProcessV2:FindCurResultAnyOrderMatched matched ID=%s OrderID=%q Remaining=%s", Order.ID, Order.OrderID, Order.RemainingMS)
      return Order
    end
  end
  _SP.Logger.LogFormat("[CoffeeMake]s_CSM_CM_CoffeeMakeProcessV2:FindCurResultAnyOrderMatched no matched")
end

function s_CSM_CM_CoffeeMakeProcessV2:HasMilkInAddIns()
  if not self.ProcessData then
    _SP.Logger.LogWarn("[CoffeeMake]s_CSM_CM_CoffeeMakeProcessV2:HasMilkInAddIns ProcessData is nil")
    return false
  end
  local T = self.SubModuleConfig.CoffeeMakeProcessStepType.AddIns
  for _, Result in pairs(self.ProcessData.StepResultList) do
    if Result.StepType == T then
      for _, AddInsID in pairs(Result.StepResult.AddInsIDList) do
        local InsData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CoffeeAddIns, AddInsID)
        if not InsData then
          _SP.Logger.LogCfgError("P_CoffeeAddIns", AddInsID, nil, "[CoffeeMake]s_CSM_CM_CoffeeMakeProcessV2:HasMilkInAddIns InsData is nil, ID=%q", AddInsID)
        elseif InsData.bNeedFoam == true then
          _SP.Logger.Log("[CoffeeMake]s_CSM_CM_CoffeeMakeProcessV2:HasMilkInAddIns true")
          return true
        end
      end
    end
  end
  return false
end

function s_CSM_CM_CoffeeMakeProcessV2:_SetTickEnable(bEnable)
  _SP.Logger.LogFormat("[CoffeeMake]s_CSM_CM_CoffeeMakeProcessV2:_SetTickEnable bEnable:%q", bEnable)
  if bEnable and not self.CoreTickHandle then
    self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnCoreTick)
  elseif not bEnable and self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
end

function s_CSM_CM_CoffeeMakeProcessV2:_CreateStep(StepType)
  local Path = self.SubModuleConfig.CoffeeMakeProcessStepPath[StepType]
  if not Path then
    _SP.Logger.LogWarn("[CoffeeMake]s_CSM_CM_CoffeeMakeProcessV2:_CreateStep Path is nil, StepType=" .. self:_GetStepTypeName(StepType))
    return nil
  end
  local StepInstance = _SP.MakeClass(Path).New(self)
  _SP.Logger.LogFormat("[CoffeeMake]s_CSM_CM_CoffeeMakeProcessV2:_CreateStep StepType=%s Path=%q", self:_GetStepTypeName(StepType), Path)
  return StepInstance
end

function s_CSM_CM_CoffeeMakeProcessV2:DestoryCurrentStepInstance()
  if self.CurrentStepInstance ~= nil then
    self.CurrentStepInstance:OnDestroy()
    self.CurrentStepInstance = nil
  end
end

function s_CSM_CM_CoffeeMakeProcessV2:GetHasGrindStep(StageID)
  if not StageID then
    if self.ProcessData then
      StageID = self.ProcessData.StageID
    else
      _SP.Logger.LogWarn("[CoffeeMake]s_CSM_CM_CoffeeMakeProcessV2:GetHasGrindStep ProcessData is nil")
      return false
    end
  end
  local StageData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CoffeeStage, StageID)
  if not StageData then
    _SP.Logger.LogCfgError("P_CoffeeStage", StageID, nil, "[CoffeeMake]s_CSM_CM_CoffeeMakeProcessV2:GetHasGrindStep StageData is nil, StageID=%q", StageID)
    return false
  end
  return StageData.NeedGrind == true
end

function s_CSM_CM_CoffeeMakeProcessV2:_GetStepTypeName(StepType)
  local TypeName = self.SubModuleConfig.CoffeeMakeProcessStepTypeName[StepType]
  if TypeName then
    return TypeName
  end
  return tostring(StepType)
end

function s_CSM_CM_CoffeeMakeProcessV2:_ShowErrorToast(ErrorCode)
  local PopupModule = self:GetOtherSubModule("Popup")
  if PopupModule then
    PopupModule:ShowErrorCodeToast(ErrorCode)
  end
end

function s_CSM_CM_CoffeeMakeProcessV2:SetPauseEnable(bEnable)
  local ConfirmAndPauseModule = self.ParentSubModule:GetOtherSubModule("ConfirmAndPause")
  if ConfirmAndPauseModule then
    if bEnable then
      local PopupDialogParams = {
        PauseType = _SP.DataManager.DataEnumTypeConfig.PauseType.Coffee,
        LuaObject = self,
        PauseButtonCallback = self._PauseButtonCallBack
      }
      self.PauseHandle = ConfirmAndPauseModule:SetPauseParam(PopupDialogParams)
      if not self.PauseBindID then
        self.PauseBindID = ConfirmAndPauseModule:RegisterPauseFunction(self, self.OnGameplayPaused)
      end
    else
      if self.PauseHandle then
        ConfirmAndPauseModule:ClearPauseParam(self.PauseHandle)
        self.PauseHandle = nil
      end
      if self.PauseBindID then
        ConfirmAndPauseModule:UnregisterPauseFunction(self.PauseBindID)
        self.PauseBindID = nil
      end
    end
  end
  local CoffeeMakeHUDModule = self:GetOtherSubModule("CoffeeMakeHUD")
  if CoffeeMakeHUDModule then
    CoffeeMakeHUDModule:SetLevelSelectQuitEnable(bEnable)
  end
end

function s_CSM_CM_CoffeeMakeProcessV2:_PauseButtonCallBack(PauseButtonEnum)
  if PauseButtonEnum == _SP.DataManager.DataEnumTypeConfig.PauseButton.Continue then
    _SP.Logger.Log("s_CSM_CM_CoffeeMakeProcessV2:PauseButtonCallBack, Continue")
  elseif PauseButtonEnum == _SP.DataManager.DataEnumTypeConfig.PauseButton.Quit then
    _SP.Logger.Log("s_CSM_CM_CoffeeMakeProcessV2:PauseButtonCallBack, Quit")
    self.QuitReason = "2"
    self:_TryFinishGameplay()
  else
    _SP.Logger.LogWarn("s_CSM_CM_CoffeeMakeProcessV2:PauseButtonCallBack, invalid PauseButtonEnum=%q", PauseButtonEnum)
  end
end

function s_CSM_CM_CoffeeMakeProcessV2:OnGameplayPaused(bPaused)
  self.bIsPaused = bPaused
  _SP.Logger.LogFormat("[CoffeeMake]s_CSM_CM_CoffeeMakeProcessV2:OnGameplayPaused bPaused=%s", tostring(bPaused))
  if self.CurrentStepInstance then
    self.CurrentStepInstance:SetStepPaused(bPaused)
  end
  self.OnGameplayPausedDelegate:Broadcast(bPaused)
end

function s_CSM_CM_CoffeeMakeProcessV2:_TrackPlayStart()
  if not self.ProcessData then
    return
  end
  self.ProcessData.TrackActionID = _SP.TrackSystem:UpdateActionID("game_coffee_making")
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = self.ProcessData.TrackActionID
  event_data.stage_id = self.ProcessData.StageID
  event_data.game_mode = self.ProcessData.GameplayMode
  _SP.TrackSystem:ActiveFunctionalTrack(_SP.TrackSystem.Config.Event_ID.User_Event, _SP.TrackSystem.Config.CategoryType.Game_Coffee_Making, _SP.TrackSystem.Config.SubCategoryType.Play_Start, event_data)
end

function s_CSM_CM_CoffeeMakeProcessV2:_TrackPlayEnd()
  if not self.ProcessData then
    return
  end
  local IsNormalMode = self.ProcessData.GameplayMode == _SP.DataManager.DataEnumTypeConfig.ECoffeeGameMode.Normal
  local ResultStr = "0"
  local IndexStars = self:_CalculateStageStar()
  if IsNormalMode then
    for _, v in ipairs(IndexStars) do
      ResultStr = "1"
    end
  end
  local temp = {}
  for _, Rec in ipairs(self.ProcessData.CompletedOrderList) do
    if Rec.bSuccess then
      temp[#temp + 1] = Rec.OrderID
    end
  end
  local SuccessOrderIDs = table.concat(temp, ",")
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = self.ProcessData.TrackActionID
  event_data.stage_id = self.ProcessData.StageID
  event_data.result = ResultStr
  event_data.reason = self.QuitReason or "1"
  event_data.score = self.ProcessData.Score
  event_data.progress_info = table.concat(IndexStars, ",")
  event_data.order_info = SuccessOrderIDs
  event_data.order_count = self.ProcessData.SpawnedOrderCount
  event_data.play_time = math.floor((self.ProcessData.ElapsedMS or 0) / 1000)
  _SP.TrackSystem:ActiveFunctionalTrack(_SP.TrackSystem.Config.Event_ID.User_Event, _SP.TrackSystem.Config.CategoryType.Game_Coffee_Making, _SP.TrackSystem.Config.SubCategoryType.Play_End, event_data)
end

return s_CSM_CM_CoffeeMakeProcessV2
