local s_WP_WPHUD_ReactorSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_WP_WPHUD_ReactorSystem:OnConstruct()
  self.OnElementChange = _SP.DeclarationUtil.LuaDelegate()
  self.OnPredictValueChange = _SP.DeclarationUtil.LuaDelegate()
  self.OnReactorMaxChange = _SP.DeclarationUtil.LuaDelegate()
  self.OnSetReactorLevelDelegate = _SP.DeclarationUtil.LuaDelegate()
  self.OnShowReactorMix = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnReactorTypeChange = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnReactorEnergyFull = _SP.DeclarationUtil.LuaDelegate()
  self.LastRut = {}
  self.curReactorType = 0
  self.max = 1
  self.lastCurHp = 0
  self.predictValue = 0
  self.nowStep = -1
  self.curSumValue = 50
  self.reactorSecondLevel = 0
  self.reactorThirdLevel = 0
  self.isReactorMax = false
  self.isPlayMixedBoomStart = false
  self.isShowReactorMaxAnim = false
  self.sumElementValue = {}
  self.UpdateCurSumValue = false
  self.bIsEnergyFull = false
end

function s_WP_WPHUD_ReactorSystem:OnInitialize(WaitingList)
  self.characterInfo = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  self.bindid_EnterState = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnEnterWorldState)
  self.bindid_LeaveState = _SP.WorldStateSystem:RegisterOnWorldStateLeave(self, self.OnLeaveWorldState)
  self.WantedPosterGameplayModule = self:GetOtherSubModule("WantedPosterGameplay")
  if self.WantedPosterGameplayModule then
    self.WantedPosterState = self.WantedPosterGameplayModule.SubModuleConfig.EState
    self.OnWantedPosterStateChangeHandle = self.WantedPosterGameplayModule:RegisterStateChangedEvent(self, self.OnWantedPosterStateChange)
    self.curSumValue = self:GetSubModule().SubModuleConfig.InitReactorEnergyPercentage * 0.5
  end
end

function s_WP_WPHUD_ReactorSystem:OnActive()
  local WorldState = _SP.WorldStateSystem:GetCurrentWorldState()
  self:OnSetReactorLevel()
  self:ShowByWorldState(WorldState)
end

function s_WP_WPHUD_ReactorSystem:OnUnInitialize()
  self.LastRut = {}
  self.curReactorType = 0
  self.lastCurHp = 0
  self.predictValue = 0
  self.nowStep = -1
  self.reactorSecondLevel = 0
  self.reactorThirdLevel = 0
  self.characterInfo = nil
  _SP.WorldStateSystem:UnRegisterOnWorldStateLeave(self.bindid_LeaveState)
  _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.bindid_EnterState)
end

function s_WP_WPHUD_ReactorSystem:RegisterOnShowReactorMix(luaobject, callback, ...)
  return self.OnShowReactorMix:Register(luaobject, callback, ...)
end

function s_WP_WPHUD_ReactorSystem:UnRegisterOnShowReactorMix(bindId)
  self.OnShowReactorMix:UnRegister(bindId)
end

function s_WP_WPHUD_ReactorSystem:RegisterOnReactorTypeChange(luaobject, callback, ...)
  return self.OnReactorTypeChange:Register(luaobject, callback, ...)
end

function s_WP_WPHUD_ReactorSystem:UnRegisterOnReactorTypeChange(bindId)
  self.OnReactorTypeChange:UnRegister(bindId)
end

function s_WP_WPHUD_ReactorSystem:OnEnterWorldState(fromState, toState)
  self:ShowByWorldState(toState.EWS)
end

function s_WP_WPHUD_ReactorSystem:OnLeaveWorldState(fromState, toState)
  self:ShowByWorldState(toState.EWS)
end

function s_WP_WPHUD_ReactorSystem:OnWantedPosterStateChange(OldState, NewState)
  if NewState == self.WantedPosterGameplayModule.SubModuleConfig.EState.InRequestQuitBattle then
    self.UpdateCurSumValue = false
  elseif NewState == self.WantedPosterGameplayModule.SubModuleConfig.EState.InRequestEnterBattle then
    self.UpdateCurSumValue = true
  end
end

function s_WP_WPHUD_ReactorSystem:ShowByWorldState(WorldState)
  if not self.characterInfo then
    self.characterInfo = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  end
  local showtbl = {
    [UE.EWorldState.EWS_Normal] = 2,
    [UE.EWorldState.EWS_Fight] = 2
  }
  if 1 == showtbl[WorldState] then
    self.curWorldState = false
  elseif 2 == showtbl[WorldState] then
    self.curWorldState = true
  else
    self.curWorldState = false
  end
  self:OnGetReactor()
end

function s_WP_WPHUD_ReactorSystem:OnGetCurReactorType()
  return self.curReactorType
end

function s_WP_WPHUD_ReactorSystem:OnSetReactorLevel()
  if not self.characterInfo then
    _SP.Logger.LogWarn("s_WP_WPHUD_ReactorSystem:OnCoreTick CharacterInfo is nil")
    return
  end
  local isAlive, reactorTemp, reactorResult, reactorStatic = self.characterInfo:GetElementTemporalParams_CPP()
  if not isAlive then
    return
  end
  self.reactorSecondLevel = reactorStatic.ChargeSecondStepThreshold
  self.reactorThirdLevel = reactorStatic.ChargeThirdStepThreshold
  self.max = reactorTemp.CONST_MAX
  self.OnSetReactorLevelDelegate:ExecuteIfBind(self.reactorSecondLevel, self.reactorThirdLevel, self.max)
end

function s_WP_WPHUD_ReactorSystem:OnGetReactorLevel()
  return self.reactorSecondLevel, self.reactorThirdLevel, self.max
end

function s_WP_WPHUD_ReactorSystem:GetReactorPredictValueAndReactorThirdLevel()
  return self.reactorThirdLevel, self.predictValue, self.isShowReactorMaxAnim
end

function s_WP_WPHUD_ReactorSystem:OnGetReactorCurSumValue()
  return self.curSumValue, self.max
end

function s_WP_WPHUD_ReactorSystem:OnGetReactor()
  if not self.UpdateCurSumValue then
    return
  end
  if not self.characterInfo then
    _SP.Logger.LogWarn("s_WP_WPHUD_ReactorSystem:OnCoreTick CharacterInfo is nil")
    return
  end
  local isAlive, reactorTemp, reactorResult, reactorStatic = self.characterInfo:GetElementTemporalParams_CPP()
  if not isAlive then
    return
  end
  local max = reactorTemp.CONST_MAX
  local value1, value2 = reactorTemp.Value_1, reactorTemp.Value_2
  local predictValue = reactorTemp.RTP_PredictValue
  local reactorType = reactorTemp.RTP_ChargeState
  local nowStep = reactorResult.RRP_ChargeStep
  if 0 == self.reactorSecondLevel or 0 == self.reactorThirdLevel then
    self.reactorSecondLevel = reactorStatic.ChargeSecondStepThreshold
    self.reactorThirdLevel = reactorStatic.ChargeThirdStepThreshold
  end
  local sumValue = 0
  for i = 1, 7 do
    local e1 = value1:Get(i) or 0
    local e2 = value2:Get(i) or 0
    self.sumElementValue[i] = e1 + e2
    sumValue = sumValue + self.sumElementValue[i]
  end
  if max <= 0 then
    return
  end
  local newPredictValue = predictValue + sumValue
  if newPredictValue ~= self.predictValue then
    self.OnPredictValueChange:ExecuteIfBind(newPredictValue, max, reactorType)
    self.predictValue = newPredictValue
  end
  if sumValue ~= self.curSumValue then
    self.OnElementChange:ExecuteIfBind(sumValue, max)
    self.curSumValue = sumValue
  end
  nowStep = sumValue >= max - 0.01 and nowStep or nowStep - 1
  self:updateReactorType(nowStep, sumValue, max)
  if sumValue >= max - 0.01 and not self.bIsEnergyFull then
    self.bIsEnergyFull = true
    self.OnReactorEnergyFull:ExecuteIfBind()
  elseif sumValue < max - 0.01 and self.bIsEnergyFull then
    self.bIsEnergyFull = false
  end
end

function s_WP_WPHUD_ReactorSystem:OnCoreTick()
  if not self.curWorldState then
    return
  end
  self:OnGetReactor()
end

function s_WP_WPHUD_ReactorSystem:updateReactorType(newStep, sumValue)
  if newStep ~= self.nowStep then
    self.OnReactorTypeChange:Broadcast(0, 0, newStep, sumValue)
    self.nowStep = newStep
  end
end

return s_WP_WPHUD_ReactorSystem
