local ProtoCommMacroEnum = require("Global.GlobalSystem.NetWorkManager.ProtoCommMacroEnum")
local RunStatusMap = ProtoCommMacroEnum.EnmBalatroRunStatus
local BlindStatusMap = ProtoCommMacroEnum.EnmBalatroBlindStatus
local s_CSM_B_Data = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local CardTypes = {
  PokerCard = 1,
  JokerCard = 2,
  TarotCard = 3
}

function s_CSM_B_Data:OnConstruct(waitingList)
end

function s_CSM_B_Data:OnInitialize(waitingList)
  self.handCfgs = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_BalatroHandsTable)
  self.ShopTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_BalatroShopDropTable)
  self.JokerTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_BalatroJokersTable)
  self.TarotTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_BalatroTarotsTable)
  self.PlanetsTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_BalatroPlanetsTable)
  self.ConstTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_BalatroConstConfig)
  self.EditionConstConfig = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_BalatroEditionConstConfig)
  self.CharacterSTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CharacterClientTable)
  self.CharacterBTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_BalatroPlayerDisplayTable)
  self.GameController = nil
  self.CurTarotIndex = nil
  self.isShowHandLvUP = false
  self.LogicDriver = self.ParentSubModule:GetLogicDriver()
  self.IconLoader = _SP.UIManager:CreateIconLoader("s_CSM_B_Data")
  self.EffectName = {}
  self.PokerIconName = {}
  self.CardIconName = {}
  self.HandIconList = {}
  self.BGMaterialName = {}
  self.CurJokerIDs = {}
  self.JokerWidget = {}
  self.HandLevelUpCache = {}
  self.PokerBuffTable = {}
  self:OnSetConstCardPath()
  self:OnSetPokerIconName()
  self:OnSetConstJokerEffectName()
  self:SetCardBGMaterial()
  self:OnSetPokerBuffTable()
  self.HideCardInfoDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.BindSellCard = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.PlaySellAnimationDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.UpdateCardsDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.BindGameStart = self.LogicDriver.OnGameStarted:Register(self, self.OnGameStart)
  self.BlindGameStartShop = self.LogicDriver.OnGameStartShop:Register(self, self.OnGameStartShop)
  self.BindGameEnd = self.LogicDriver.OnGameEnded:Register(self, self.OnGameEnd)
  self.BindBlindEnd = self.LogicDriver.OnBlindEnd:Register(self, self.OnBlindEnd)
  self.BindRunStart = self.LogicDriver.OnRunStart:Register(self, self.OnRunStart)
  self.BlindHellContinued = self.LogicDriver.OnHellContinued:Register(self, self.OnHellContinued)
  self.longPressBtns = {}
  self.LongPressBtnClass = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/lc_B_LongPressBtn")
  self.ScoreAnimDirector = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/lc_B_ScoreAnimDirector").New(self)
  self.BlindEndAnimDirector = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/lc_B_BlindEndAnimDirector").New()
  self._pendingBlindRewardEvents = nil
  self.EditionValue = {
    self:_NumberFormat(self.ParentSubModule.SubModuleConfig.GameConstants.FoilChips),
    self:_NumberFormat(self.ParentSubModule.SubModuleConfig.GameConstants.HolographicMult),
    self:_NumberFormat(self.ParentSubModule.SubModuleConfig.GameConstants.PolychromeMult),
    self:_NumberFormat(self.ParentSubModule.SubModuleConfig.GameConstants.NegativeSlot)
  }
  self.RoundResultCache = nil
  self._pendingPlayResult = nil
  self._pendingEndRoundResult = nil
  self._pendingGoldDelta = nil
  self._activeFlow = nil
  local FlowBuilder = require("Module/CommonSubModule/SubModule_Balatro/Flows/lc_B_PlayHandFlowBuilder")
  local FlowDispatcher = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Flows/lc_B_PlayHandFlowDispatcher")
  self.PlayHandFlows = FlowBuilder.BuildAll(self)
  self.PlayHandDispatcher = FlowDispatcher.New(self, self.PlayHandFlows)
  self:_InitDispatchers()
  self._dealCardTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self._dealCardTimer:Bind(self, self._OnDealCardTimerTick)
  self._dealCardTimerRemainCount = 0
  self._dealerInteractCooldown = false
  self._dealerInteractTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self._dealerInteractTimer:Bind(self, self._OnDealerInteractTimerEnd)
  if nil == self.FastTickHandle then
    self.FastTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnFastTick)
  end
  self.ShowShopClick = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self:BuildBalatroDiscardFlow()
  self:BuildBalatroTarotFlow()
  self:BuildBalatroHandLevelUpFlow()
  self:BuildBalatroSellCardFlow()
  local RSPerfSteps = require("Module/CommonSubModule/SubModule_Balatro/Flows/lc_B_RoundStartPerformanceSteps")
  self.RoundStartPerformanceFlow = RSPerfSteps.Build(self)
  self._performanceMode = false
  self.FlowAnimationScale = nil
end

function s_CSM_B_Data:OnInitializeNetworkData(waitingList)
end

function s_CSM_B_Data:OnActive()
end

function s_CSM_B_Data:OnFastTick(DeltaTime)
  if self._dealCardTimer then
    self._dealCardTimer:TickEvent(DeltaTime)
  end
  if self._dealerInteractTimer then
    self._dealerInteractTimer:TickEvent(DeltaTime)
  end
end

function s_CSM_B_Data:OnCoreTick(delta_time)
  if self.PlayHandFlows then
    if self.PlayHandFlows.Normal then
      self.PlayHandFlows.Normal:Tick(delta_time)
    end
    if self.PlayHandFlows.Win then
      self.PlayHandFlows.Win:Tick(delta_time)
    end
    if self.PlayHandFlows.Lose then
      self.PlayHandFlows.Lose:Tick(delta_time)
    end
    if self.PlayHandFlows.DirectLose then
      self.PlayHandFlows.DirectLose:Tick(delta_time)
    end
  end
  UE.USPUIFunctionLibrary.TriggerInvalidate()
  if self.DiscardUIFlow ~= nil then
    self.DiscardUIFlow:Tick(delta_time)
  end
  if nil ~= self.TarotUIFlow then
    self.TarotUIFlow:Tick(delta_time)
  end
  if nil ~= self.HandLevelUPFlow then
    self.HandLevelUPFlow:Tick(delta_time)
  end
  if self.RoundStartPerformanceFlow and self.RoundStartPerformanceFlow:IsRunning() then
    self.RoundStartPerformanceFlow:Tick(delta_time)
  end
  if nil ~= self.SellCardFlow then
    self.SellCardFlow:Tick(delta_time)
  end
  for btn, _ in pairs(self.longPressBtns) do
    btn:OnTick(delta_time)
  end
  if self.ScoreAnimDirector then
    self.ScoreAnimDirector:Tick(delta_time)
  end
  if self.BlindEndAnimDirector then
    self.BlindEndAnimDirector:Tick(delta_time)
  end
  local viewModel = self.ParentSubModule and self.ParentSubModule.ViewModel
  if viewModel then
    local controller = viewModel:GetWidgetLuaObject("UMG_Balatro_Run")
    if controller and controller.OnScoreLerpTick then
      controller:OnScoreLerpTick(delta_time)
    end
  end
  if self.IsPhoneUI and self.LogicDriver then
    self.LogicDriver:Dealer_SetMoveAxis(nil)
  end
end

function s_CSM_B_Data:SetIsPhoneUI(IsPhoneUI)
  self.IsPhoneUI = IsPhoneUI
end

function s_CSM_B_Data:OnClear(waitingList)
end

function s_CSM_B_Data:OnUnInitialize()
  if self.ScoreAnimDirector then
    self.ScoreAnimDirector:Reset()
  end
  if self.BlindEndAnimDirector then
    self.BlindEndAnimDirector:Reset()
  end
  if self.BindGameStart then
    self.LogicDriver.OnGameStarted:UnRegister(self.BindGameStart)
    self.BindGameStart = nil
  end
  if self.BlindGameStartShop then
    self.LogicDriver.OnGameStartShop:UnRegister(self.BlindGameStartShop)
    self.BlindGameStartShop = nil
  end
  if self.BindGameEnd then
    self.LogicDriver.OnGameEnded:UnRegister(self.BindGameEnd)
    self.BindGameEnd = nil
  end
  if self.BindBlindEnd then
    self.LogicDriver.OnBlindEnd:UnRegister(self.BindBlindEnd)
    self.BindBlindEnd = nil
  end
  if self.BindRunStart then
    self.LogicDriver.OnRunStart:UnRegister(self.BindRunStart)
    self.BindRunStart = nil
  end
  if self.BlindHellContinued then
    self.LogicDriver.OnHellContinued:UnRegister(self.BlindHellContinued)
    self.BlindHellContinued = nil
  end
  if nil ~= self.FastTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.FastTickHandle)
    self.FastTickHandle = nil
  end
  if self.GameController then
    if self.BindPlayHandResult then
      self.GameController.OnPlayHandResult:UnRegister(self.BindPlayHandResult)
      self.BindPlayHandResult = nil
    end
    if self.BindHandCardsChanged then
      self.GameController.OnHandCardsChanged:UnRegister(self.BindHandCardsChanged)
      self.BindHandCardsChanged = nil
    end
    if self.BindHandLevelUp then
      self.GameController.OnHandLevelUpgrade:UnRegister(self.BindHandLevelUp)
      self.BindHandLevelUp = nil
    end
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  self.HandIconList = {}
  self._pendingPlayResult = nil
  self._pendingEndRoundResult = nil
  self._pendingGoldDelta = nil
  self._activeFlow = nil
  self.PlayHandFlows = nil
  self.PlayHandDispatcher = nil
  self._POST_BLIND_END_MAP = nil
  self._POST_VICTORY_UI_MAP = nil
  self.RoundStartPerformanceFlow = nil
  self._performanceMode = false
  self.FlowAnimationScale = nil
  if self._dealCardTimer then
    self._dealCardTimer:Reset()
    self._dealCardTimer:UnBind()
    self._dealCardTimer = nil
  end
  if self._dealerInteractTimer then
    self._dealerInteractTimer:Reset()
    self._dealerInteractTimer:UnBind()
    self._dealerInteractTimer = nil
  end
  self._dealerInteractCooldown = false
  self.PlaySellAnimationDelegate = nil
  self.UpdateCardsDelegate = nil
end

function s_CSM_B_Data:OnGameStart(Controller)
  if not Controller then
    _SP.Logger.LogError("s_CSM_B_Data:OnGameStart Controller is nil")
    return
  end
  self.GameController = Controller
  self.HandLevels = self.GameController:GetHandLevels()
  if self.BindPlayHandResult then
    self.GameController.OnPlayHandResult:UnRegister(self.BindPlayHandResult)
    self.BindPlayHandResult = nil
  end
  self.BindPlayHandResult = self.GameController.OnPlayHandResult:Register(self, self.PlayHandResult)
  if self.BindHandCardsChanged then
    self.GameController.OnHandCardsChanged:UnRegister(self.BindHandCardsChanged)
    self.BindHandCardsChanged = nil
  end
  self.BindHandCardsChanged = self.GameController.OnHandCardsChanged:Register(self, self.OnShowHandCards)
  if self.BindHandLevelUp then
    self.GameController.OnHandLevelUpgrade:UnRegister(self.BindHandLevelUp)
    self.BindHandLevelUp = nil
  end
  self.BindHandLevelUp = self.GameController.OnHandLevelUpgrade:Register(self, self.OnCacheHandLevelUp)
end

function s_CSM_B_Data:OnGameStartShop()
  self:DispatchPostVictoryUI()
end

function s_CSM_B_Data:OnGameEnd()
  self:SaveFlowAnimationScale()
  self.ViewModel:CloseWidget("UMG_Balatro_Shop")
end

function s_CSM_B_Data:PlayHandResult(ScoreData, HandCards, HandsRemaining)
end

function s_CSM_B_Data:OnBlindEnd()
  if self._activeFlow then
    self._activeFlow:OnStepFinish("BlindEnd")
  end
  self:SaveFlowAnimationScale()
end

function s_CSM_B_Data:BuildBalatroDiscardFlow()
  self.DiscardUIFlow = self.ParentSubModule:BuildBusinessFlow("DiscardUIFlow")
  if not self.DiscardUIFlow then
    _SP.Logger.LogError("s_CSM_B_Data:BuildBalatroDiscardFlow() DiscardUIFlow is nil")
    return
  end
  self.DiscardUIFlow:RegisterStep("DisableInput", self.ParentSubModule, self.ParentSubModule.CommonFlowStep_DisableInput)
  self.DiscardUIFlow:RegisterStep("DiscardUI", self, self.DiscardUI, 0.5)
  self.DiscardUIFlow:RegisterStep("SendRequest", self, self.Discard)
  self.DiscardUIFlow:RegisterStepTimeout("SendRequest", self.DiscardCardsRequest_Timeout)
  self.DiscardUIFlow:RegisterStep("WaitDiscardOver", self, self.WaitDiscardOver, 0.5)
  self.DiscardUIFlow:RegisterStep("PlayDrawCard", self, self.PlayDrawCard, 1)
  self.DiscardUIFlow:RegisterFinal(self, self.DiscardOrUseTarotFinial)
end

function s_CSM_B_Data:DiscardUI(flow, step_name, action_name, ChooseCards)
  local controller = self.ParentSubModule.ViewModel:GetWidgetLuaObject("UMG_Balatro_Run")
  if nil ~= controller and controller.bIsShow then
    controller:DiscardUI(ChooseCards)
  else
    flow:OnFlowFinish()
  end
end

function s_CSM_B_Data:Discard(flow, step_name, action_name, ChooseCards)
  if not ChooseCards or 0 == #ChooseCards or not self.LogicDriver then
    _SP.Logger.LogWarn("s_CSM_B_Data:Discard ChooseCards is nil")
    flow:OnFlowFinish()
    return
  end
  self.LogicDriver:DiscardCards(ChooseCards)
end

function s_CSM_B_Data:DiscardCardsRequest_Timeout(flow, step_name, action_name, ChooseCards)
  _SP.Logger.LogError("s_CSM_B_Data:DiscardCardsRequest_Timeout:")
  flow:OnFlowFinish("ResponseTimeout")
end

function s_CSM_B_Data:WaitDiscardOver(flow, step_name, action_name)
  if self.DiscardUIFlow == nil then
    flow:OnFlowFinish()
  end
end

function s_CSM_B_Data:PlayDrawCard(flow, step_name, action_name)
  if self.DiscardUIFlow == nil then
    flow:OnFlowFinish()
  end
end

function s_CSM_B_Data:OnDiscardOver()
  if self.DiscardUIFlow ~= nil and self.DiscardUIFlow:IsCurrentStep("WaitDiscardOver") then
    self.DiscardUIFlow:OnStepFinish("WaitDiscardOver")
  end
end

function s_CSM_B_Data:DiscardOrUseTarotFinial(flow, step_name, action_name)
  self.ParentSubModule:CommonFlowStep_EnableInput(flow, step_name, action_name)
  local hasCount = self:GetCurrentHasDeckCardsCount()
  if hasCount <= 0 then
    _SP.Logger.LogFormat("s_CSM_B_Data:DiscardFinial hasCount is zero! dispatch Directlose")
    local roundResult = {
      isWin = false,
      totalScore = self.GameController.TotalScore,
      targetScore = self.GameController.GameManager.TargetScore
    }
    local result = {
      success = true,
      resultType = "DirectLose",
      score = 0,
      scoreData = nil,
      handCards = self.GameController.GameManager.HandCards,
      handsRemaining = self.GameController.GameManager.HandsRemaining,
      roundResult = roundResult
    }
    self._pendingPlayResult = result
    self.PlayHandDispatcher:Dispatch(result, {})
  end
end

function s_CSM_B_Data:BuildBalatroTarotFlow()
  self.TarotUIFlow = self.ParentSubModule:BuildBusinessFlow("TarotUIFlow")
  if not self.TarotUIFlow then
    _SP.Logger.LogError("s_CSM_B_Data:BuildBalatroTarotFlow() TarotUIFlow is nil")
    return
  end
  self.TarotUIFlow:RegisterStep("DisableInput", self.ParentSubModule, self.ParentSubModule.CommonFlowStep_DisableInput)
  self.TarotUIFlow:RegisterStep("SendRequest", self, self.UseTarot)
  self.TarotUIFlow:RegisterStepTimeout("SendRequest", self.TarotRequest_Timeout)
  self.TarotUIFlow:RegisterStep("PlayChangeCardAnimation", self, self.PlayChangeCardAnimation, 1.25)
  self.TarotUIFlow:RegisterStep("OnChangeCards", self, self.OnChangeCards, 1)
  self.TarotUIFlow:RegisterFinal(self, self.DiscardOrUseTarotFinial)
end

function s_CSM_B_Data:UseTarot(flow, step_name, action_name, ChooseCards)
  if not (ChooseCards and 0 ~= #ChooseCards and self.LogicDriver) or not self.GameController then
    _SP.Logger.LogWarn("s_CSM_B_Data:UseTarot ChooseCards is nil")
    flow:OnFlowFinish()
    return
  end
  local consumableSlots = self.GameController:GetConsumableSlots()
  if consumableSlots and consumableSlots[self.CurTarotIndex] then
    local type = consumableSlots[self.CurTarotIndex].Type
    if type and type == _SP.DataManager.DataEnumTypeConfig.EBalatroShopItemType.Tarot then
      local tarotData = consumableSlots[self.CurTarotIndex].Data
      if tarotData and tarotData.TarotType then
        self.TarotUIFlow:AppendCustomArguments(tarotData.TarotType)
      end
    end
  end
  self.LogicDriver:Req_BalatroUseItem(self.CurTarotIndex, ChooseCards)
end

function s_CSM_B_Data:TarotRequest_Timeout(flow, step_name, action_name, ChooseCards)
  _SP.Logger.LogError("s_CSM_B_Data:TarotRequest_Timeout:")
  flow:OnFlowFinish("ResponseTimeout")
end

function s_CSM_B_Data:PlayChangeCardAnimation(flow, step_name, action_name, ChooseCards, TarotType, HandCards)
  local controller = self.ParentSubModule.ViewModel:GetWidgetLuaObject("UMG_Balatro_Run")
  if not controller or not controller.bIsShow then
    flow:OnFlowFinish()
    return
  end
  controller:OnPlayHandCards(HandCards, ChooseCards, TarotType)
end

function s_CSM_B_Data:OnChangeCards(flow, step_name, action_name, ChooseCards, TarotType, HandCards)
  local controller = self.ParentSubModule.ViewModel:GetWidgetLuaObject("UMG_Balatro_Run")
  if nil ~= controller and controller.bIsShow then
    controller:ChangeCardOver()
    controller:OnShowHandCards(HandCards)
  end
  flow:OnFlowFinish()
end

function s_CSM_B_Data:OnShowHandCards(HandCards)
  if self.DiscardUIFlow ~= nil and self.DiscardUIFlow:IsCurrentStep("SendRequest") then
    self.DiscardUIFlow:OnStepFinish("SendRequest")
    local controller = self.ParentSubModule.ViewModel:GetWidgetLuaObject("UMG_Balatro_Run")
    if nil ~= controller and controller.bIsShow then
      controller:OnShowHandCards(HandCards)
    end
  elseif nil ~= self.TarotUIFlow and self.TarotUIFlow:IsCurrentStep("SendRequest") then
    self.TarotUIFlow:AppendCustomArguments(HandCards)
    self.TarotUIFlow:OnStepFinish("SendRequest")
  elseif nil ~= self._pendingHandCardsAfterScore then
    self._pendingHandCardsAfterScore = HandCards
  elseif HandCards and #HandCards > 0 then
    local controller = self.ParentSubModule.ViewModel:GetWidgetLuaObject("UMG_Balatro_Run")
    if nil ~= controller and controller.bIsShow then
      controller:OnShowHandCards(HandCards)
    end
  end
end

function s_CSM_B_Data:GetHandCfgs(HandType)
  if not HandType then
    _SP.Logger.LogError("s_CSM_B_Data:GetHandCfgs() HandType is nil")
    return nil
  end
  local handConfig = {}
  for _, cfg in pairs(self.handCfgs) do
    if cfg.Type == HandType then
      handConfig = cfg
      break
    end
  end
  return handConfig
end

function s_CSM_B_Data:GetCurGameController()
  return self.GameController
end

function s_CSM_B_Data:SetCurTarotConfig(TarotConfig, Index)
  self.CurTarotIndex = Index
  local Controller = self.ParentSubModule.ViewModel:GetWidgetLuaObject("UMG_Balatro_Run")
  if nil ~= Controller and Controller.bIsShow then
    Controller:UseTarot(TarotConfig)
  end
end

function s_CSM_B_Data:GetCurTarotIndex()
  return self.CurTarotIndex
end

function s_CSM_B_Data:GetJokerEditionPath(EBalatroJokerEdition, IsEternal)
  if not EBalatroJokerEdition and not IsEternal then
    _SP.Logger.LogError("s_CSM_B_Data:GetJokerEditionPath() EBalatroJokerEdition is nil")
    return nil
  end
  local EditionPath = ""
  if IsEternal then
    EditionPath = self.ParentSubModule.SubModuleConfig.EditionPath .. "T_Balatro_Joker_IsEternal." .. "T_Balatro_Joker_IsEternal"
  else
    local Edition = _SP.FindValueKeyInTbl(_SP.DataManager.DataEnumTypeConfig.EBalatroJokerEdition, EBalatroJokerEdition)
    EditionPath = self.ParentSubModule.SubModuleConfig.EditionPath .. "T_Balatro_Joker_Edition_" .. Edition .. "." .. "T_Balatro_Joker_Edition_" .. Edition
  end
  return EditionPath
end

function s_CSM_B_Data:GetShopItemConfig(ShopItemID, ShopItemType)
  if not ShopItemID or not ShopItemType then
    _SP.Logger.LogError("s_CSM_B_Data:GetShopItemConfig() ShopItemID or ShopItemType is nil")
    return nil
  end
  if ShopItemType == _SP.DataManager.DataEnumTypeConfig.EBalatroShopItemType.Joker then
    return self:GetShopJokerConfig(ShopItemID)
  elseif ShopItemType == _SP.DataManager.DataEnumTypeConfig.EBalatroShopItemType.Tarot then
    return self:GetShopTarotConfig(ShopItemID)
  elseif ShopItemType == _SP.DataManager.DataEnumTypeConfig.EBalatroShopItemType.Planet then
    return self:GetShopPlanetConfig(ShopItemID)
  else
    _SP.Logger.LogError("s_CSM_B_Data:GetShopItemConfig() ShopItemType is nil")
    return nil
  end
end

function s_CSM_B_Data:GetShopJokerConfig(ShopSkuID)
  if not ShopSkuID then
    _SP.Logger.LogError("s_CSM_B_Data:GetShopJokerConfig() ShopSkuID is nil")
    return nil
  end
  return self.JokerTable[ShopSkuID]
end

function s_CSM_B_Data:GetShopTarotConfig(ShopSkuID)
  if not ShopSkuID then
    _SP.Logger.LogError("s_CSM_B_Data:GetShopTarotConfig() ShopSkuID is nil")
    return nil
  end
  return self.TarotTable[ShopSkuID]
end

function s_CSM_B_Data:GetShopPlanetConfig(ShopSkuID)
  if not ShopSkuID then
    _SP.Logger.LogError("s_CSM_B_Data:GetShopPlanetConfig() ShopSkuID is nil")
    return nil
  end
  return self.PlanetsTable[ShopSkuID]
end

function s_CSM_B_Data:GetGrowthValues(HandType)
  local GrowthScore = 0
  local GrowthRate = 0
  if not HandType then
    _SP.Logger.LogError("s_CSM_B_Data:GetGrowthValues() HandType is nil")
    return GrowthScore, GrowthRate
  end
  for _, v in ipairs(self.handCfgs) do
    if v.Type == HandType then
      GrowthScore = v.GrowthScore
      GrowthRate = v.GrowthRate
      break
    end
  end
  return GrowthScore, GrowthRate
end

function s_CSM_B_Data:GetJokerConfig(JokerID)
  if not JokerID then
    _SP.Logger.LogError("s_CSM_B_Data:GetJokerConfig() JokerID is nil")
    return nil
  end
  return self.JokerTable[JokerID]
end

function s_CSM_B_Data:PlayCards(ChooseCards)
  if not ChooseCards or 0 == #ChooseCards or not self.LogicDriver then
    _SP.Logger.LogWarn("s_CSM_B_Data:PlayCards ChooseCards is nil or empty")
    return
  end
  if not self.PlayHandDispatcher then
    _SP.Logger.LogError("s_CSM_B_Data:PlayCards: PlayHandDispatcher not initialized")
    return
  end
  self._pendingHandCardsAfterScore = true
  local result = self.LogicDriver:PlayHand(ChooseCards, self.CurJokerIDs)
  if not result or not result.success then
    self._pendingHandCardsAfterScore = nil
    _SP.Logger.LogWarn("s_CSM_B_Data:PlayCards: PlayHand failed")
    return
  end
  self._pendingHandCardsAfterScore = result.handCards
  self._pendingPlayResult = result
  self.PlayHandDispatcher:Dispatch(result, ChooseCards)
end

function s_CSM_B_Data:DiscardCards(ChooseCards)
  if self.DiscardUIFlow == nil then
    _SP.Logger.LogError("s_CSM_B_Data:DiscardCards: DiscardUIFlow not found")
    return
  end
  self.DiscardUIFlow:Execute(ChooseCards)
end

function s_CSM_B_Data:BalatroUseItem(ChooseCards)
  if self.TarotUIFlow == nil then
    _SP.Logger.LogError("s_CSM_B_Data:BalatroUseItem: TarotUIFlow not found")
    return
  end
  self.TarotUIFlow:Execute(ChooseCards)
end

function s_CSM_B_Data:_NumberFormat(inVal)
  if math.type(inVal) == "integer" or inVal == math.floor(inVal) then
    return string.format("%d", inVal)
  else
    return tostring(inVal)
  end
end

function s_CSM_B_Data:GetCardTypeValue(Edition)
  if not Edition or Edition < 1 or Edition > 5 then
    _SP.Logger.LogError("s_CSM_B_Data:GetCardTypeValue() Edition is nil")
    return 0, 0
  end
  return self.EditionValue[Edition - 1], self.ParentSubModule.SubModuleConfig.EditionText[Edition - 1]
end

function s_CSM_B_Data:CreateLongPressBtns(controller)
  local btn = self.LongPressBtnClass.New(controller)
  self.longPressBtns[btn] = true
  return btn
end

function s_CSM_B_Data:DestroyLongPressBtns(btn)
  self.longPressBtns[btn] = nil
end

function s_CSM_B_Data:GetCurrentLevelId()
  return self.GameController and self.GameController.LevelId or nil
end

function s_CSM_B_Data:GetCurrentRoundIndex()
  if not self.GameController or not self.GameController.GameManager then
    return nil
  end
  return self.GameController.GameManager.CurrentRound
end

function s_CSM_B_Data:GetCurrentHasDeckCardsCount()
  if not self.GameController or not self.GameController.GameManager then
    return nil
  end
  return self.GameController.GameManager:GetHasDeckCardsCount()
end

function s_CSM_B_Data:GetMaxRoundIndexByLevelId(level_id)
  if not level_id or level_id <= 0 then
    _SP.Logger.LogError("s_CSM_B_Data:GetMaxRoundIndexByLevelId invalid level_id=%s", tostring(level_id))
    return 1
  end
  local levelRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_BalatroPVELevelTable, level_id)
  if not levelRow or not levelRow.FieldID then
    _SP.Logger.LogCfgError("P_BalatroPVELevelTable", level_id, nil, "s_CSM_B_Data:GetMaxRoundIndexByLevelId PVELevelTable miss level_id=%s", tostring(level_id))
    return 1
  end
  local fieldId = levelRow.FieldID
  local fieldTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_BalatroPVEFieldTable)
  if not fieldTable then
    _SP.Logger.LogCfgError("P_BalatroPVEFieldTable", nil, nil, "s_CSM_B_Data:GetMaxRoundIndexByLevelId PVEFieldTable not loaded")
    return 1
  end
  local maxRound = 0
  for _, row in pairs(fieldTable) do
    if row.FieldID == fieldId and row.RoundIndex and maxRound < row.RoundIndex then
      maxRound = row.RoundIndex
    end
  end
  if maxRound <= 0 then
    _SP.Logger.LogError("s_CSM_B_Data:GetMaxRoundIndexByLevelId PVEFieldTable miss FieldID=%s", tostring(fieldId))
    return 1
  end
  return maxRound
end

function s_CSM_B_Data:GetPVELevelRow(level_id)
  if not level_id or level_id <= 0 then
    _SP.Logger.LogError("s_CSM_B_Data:GetPVELevelRow invalid level_id=%s", tostring(level_id))
    return nil
  end
  local levelRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_BalatroPVELevelTable, level_id)
  if not levelRow then
    _SP.Logger.LogCfgError("P_BalatroPVELevelTable", level_id, nil, "s_CSM_B_Data:GetPVELevelRow PVELevelTable miss level_id=%s", tostring(level_id))
    return nil
  end
  return levelRow
end

function s_CSM_B_Data:GetPVEFieldRow(level_id, currentRound)
  if not (level_id and not (level_id <= 0) and currentRound) or currentRound <= 0 then
    _SP.Logger.LogError("s_CSM_B_Data:GetPVEFieldRow invalid args level_id=%s currentRound=%s", tostring(level_id), tostring(currentRound))
    return nil
  end
  local levelRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_BalatroPVELevelTable, level_id)
  if not levelRow or not levelRow.FieldID then
    _SP.Logger.LogCfgError("P_BalatroPVELevelTable", level_id, nil, "s_CSM_B_Data:GetPVEFieldRow PVELevelTable miss level_id=%s", tostring(level_id))
    return nil
  end
  local fieldId = levelRow.FieldID
  local fieldTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_BalatroPVEFieldTable)
  if not fieldTable then
    _SP.Logger.LogCfgError("P_BalatroPVEFieldTable", nil, nil, "s_CSM_B_Data:GetPVEFieldRow PVEFieldTable not loaded")
    return nil
  end
  for _, row in pairs(fieldTable) do
    if row.FieldID == fieldId and row.RoundIndex == currentRound then
      return row
    end
  end
  _SP.Logger.LogError("s_CSM_B_Data:GetPVEFieldRow miss FieldID=%s RoundIndex=%s", tostring(fieldId), tostring(currentRound))
  return nil
end

function s_CSM_B_Data:GetLastRoundIsWin()
  return self._LastRoundIsWin or false
end

function s_CSM_B_Data:GetRoundUICharacterName()
  local curPlayerID = self.GameController:GetCurPlayerID() or 1
  local characterId = self.CharacterBTable[curPlayerID] and self.CharacterBTable[curPlayerID].CharacterID
  if not characterId then
    _SP.Logger.LogError("s_CSM_B_Data:GetRoundUICharacterName RoundUIDefaults.CharacterID is nil")
    return ""
  end
  local charRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterClientTable, characterId)
  if not charRow or not charRow.Name then
    _SP.Logger.LogCfgError("C_CharacterClientTable", characterId, "Name", "s_CSM_B_Data:GetRoundUICharacterName CharacterClientTable miss id=%s", tostring(characterId))
    return ""
  end
  return _SP.MultiLanguageManager:GetLanguageTransData(charRow.Name) or ""
end

function s_CSM_B_Data:GetCurrentRoundSegmentInfo()
  local fallback = {
    inHell = false,
    segmentRound = 1,
    segmentTotal = 1,
    hellStart = 0,
    maxRound = 1
  }
  local level_id = self:GetCurrentLevelId()
  if not level_id then
    _SP.Logger.LogError("s_CSM_B_Data:GetCurrentRoundSegmentInfo \230\151\160\229\175\185\229\177\128\228\184\138\228\184\139\230\150\135\239\188\136level_id=nil\239\188\137")
    return fallback
  end
  local current = self:GetCurrentRoundIndex()
  if not current or current <= 0 then
    _SP.Logger.LogError("s_CSM_B_Data:GetCurrentRoundSegmentInfo invalid currentRound=%s", tostring(current))
    return fallback
  end
  local levelRow = self:GetPVELevelRow(level_id)
  if not levelRow then
    return fallback
  end
  local maxRound = self:GetMaxRoundIndexByLevelId(level_id)
  if maxRound <= 0 then
    _SP.Logger.LogError("s_CSM_B_Data:GetCurrentRoundSegmentInfo invalid maxRound=%s", tostring(maxRound))
    return fallback
  end
  local hellStart = levelRow.HellStartRoundIndex or 0
  if hellStart < 0 then
    _SP.Logger.LogError("s_CSM_B_Data:GetCurrentRoundSegmentInfo invalid hellStart=%s (must be >= 0)", tostring(hellStart))
    return fallback
  end
  if 1 == hellStart then
    _SP.Logger.LogError("s_CSM_B_Data:GetCurrentRoundSegmentInfo invalid hellStart=1 (must be >= 2 when set)")
    return fallback
  end
  if hellStart > 0 and maxRound < hellStart then
    _SP.Logger.LogError("s_CSM_B_Data:GetCurrentRoundSegmentInfo hellStart=%d > maxRound=%d", hellStart, maxRound)
    return fallback
  end
  local inHell = hellStart > 0 and current >= hellStart
  local segmentTotal = not (not (hellStart > 0) or inHell) and hellStart - 1 or maxRound
  return {
    inHell = inHell,
    segmentRound = current,
    segmentTotal = segmentTotal,
    hellStart = hellStart,
    maxRound = maxRound
  }
end

function s_CSM_B_Data:StartDealCardTimer(interval, actionCount)
  if not self._dealCardTimer then
    return
  end
  interval = interval or 3.0
  actionCount = math.floor(actionCount or 1)
  if actionCount <= 0 then
    actionCount = 1
  end
  self._dealCardTimerRemainCount = actionCount
  self._dealCardTimer:Reset()
  self._dealCardTimer:Start(true, interval)
end

function s_CSM_B_Data:StopDealCardTimer()
  if not self._dealCardTimer then
    return
  end
  self._dealCardTimerRemainCount = 0
  self._dealCardTimer:Reset()
end

function s_CSM_B_Data:_OnDealCardTimerTick()
  if (self._dealCardTimerRemainCount or 0) <= 0 then
    self:StopDealCardTimer()
    return
  end
  if self.LogicDriver and self.LogicDriver.Dealer_StageDealCard then
    self.LogicDriver:Dealer_StageDealCard()
  end
  self._dealCardTimerRemainCount = self._dealCardTimerRemainCount - 1
  if self._dealCardTimerRemainCount <= 0 then
    self:StopDealCardTimer()
  end
end

function s_CSM_B_Data:TryDealerInteractCard()
  if self._dealerInteractCooldown then
    return false
  end
  if not self.LogicDriver then
    _SP.Logger.LogError("s_CSM_B_Data:TryDealerInteractCard LogicDriver is nil")
    return false
  end
  local Seconds = self:_GetDealerInteractCooldownTime()
  if Seconds and self._dealerInteractTimer then
    self._dealerInteractCooldown = true
    self._dealerInteractTimer:Reset()
    self._dealerInteractTimer:Start(false, Seconds)
  end
  self.LogicDriver:Dealer_StageInteractCard()
  return true
end

function s_CSM_B_Data:_GetDealerInteractCooldownTime()
  local Countdown = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_BalatroConstConfig, "DealerCountdown")
  local Seconds = tonumber(Countdown)
  if not Seconds then
    _SP.Logger.LogWarn("s_CSM_B_Data:_GetDealerInteractCooldownTime invalid DealerCountdown: %s", tostring(Countdown))
    return nil
  end
  if Seconds <= 0 then
    return nil
  end
  return Seconds
end

function s_CSM_B_Data:_OnDealerInteractTimerEnd()
  self._dealerInteractCooldown = false
end

function s_CSM_B_Data:OpenRoundStart()
  local viewModel = self.ParentSubModule:GetViewModel()
  if viewModel then
    viewModel:OpenWidget("UMG_Balatro_RoundStart")
  end
end

function s_CSM_B_Data:CloseRoundStart()
  local viewModel = self.ParentSubModule:GetViewModel()
  if viewModel then
    viewModel:CloseWidget("UMG_Balatro_RoundStart")
  end
end

function s_CSM_B_Data:OpenOpponentScore()
  local viewModel = self.ParentSubModule:GetViewModel()
  if viewModel then
    viewModel:OpenWidget("UMG_Balatro_OpponentScore")
  end
end

function s_CSM_B_Data:CloseOpponentScore()
  local viewModel = self.ParentSubModule:GetViewModel()
  if viewModel then
    viewModel:CloseWidget("UMG_Balatro_OpponentScore")
  end
end

function s_CSM_B_Data:OnRunStart()
  if self.RoundStartPerformanceFlow then
    self.RoundStartPerformanceFlow:Execute()
  else
    self:OpenRoundStart()
  end
end

function s_CSM_B_Data:OnRoundStartContinue()
  if self.LogicDriver and self.LogicDriver.Dealer_StageHoldCard then
    self.LogicDriver:Dealer_StageHoldCard()
  end
  self:CloseRoundStart()
  self:OpenOpponentScore()
end

function s_CSM_B_Data:OnOpponentScoreContinue()
  self:CloseOpponentScore()
  if self.LogicDriver then
    self.LogicDriver:Req_BalatroBlindStart()
  end
end

function s_CSM_B_Data:OpenChallengeVictory(opts)
  if type(opts) == "boolean" then
    opts = {isWin = opts, isHellGateway = false}
  elseif nil == opts then
    opts = {
      isWin = self:GetLastRoundIsWin(),
      isHellGateway = false
    }
  end
  local viewModel = self.ParentSubModule:GetViewModel()
  if not viewModel then
    return
  end
  viewModel:OpenWidget("UMG_Balatro_ChallengeVictory")
  local controller = viewModel:GetWidgetLuaObject("UMG_Balatro_ChallengeVictory")
  if controller and controller.RefreshUI then
    controller:RefreshUI(opts)
  end
  self.LogicDriver:Dealer_Enter()
end

function s_CSM_B_Data:CloseChallengeVictory()
  local viewModel = self.ParentSubModule:GetViewModel()
  if viewModel then
    viewModel:CloseWidget("UMG_Balatro_ChallengeVictory")
  end
  self:DispatchPostVictoryUI()
end

function s_CSM_B_Data:_InitDispatchers()
  local RS = RunStatusMap
  local BS = BlindStatusMap
  self._POST_BLIND_END_MAP = {
    [RS.BALATRO_RUN_STATUS_PLAYING] = self._PostBlindEnd_Playing,
    [RS.BALATRO_RUN_STATUS_HELL_GATEWAY] = self._PostBlindEnd_HellGateway,
    [RS.BALATRO_RUN_STATUS_WIN] = self._PostBlindEnd_RunWin,
    [RS.BALATRO_RUN_STATUS_LOSE] = self._PostBlindEnd_RunLose
  }
  self._POST_VICTORY_UI_MAP = {
    [RS.BALATRO_RUN_STATUS_PLAYING] = {
      [BS.BALATRO_BLIND_STATUS_SHOPPING] = self.OpenShopUI,
      [BS.BALATRO_BLIND_STATUS_READY] = self.OpenRoundStartUI
    },
    [RS.BALATRO_RUN_STATUS_HELL_GATEWAY] = {
      __default = self.OpenHellGatewayUI
    }
  }
end

function s_CSM_B_Data:DispatchPostBlindEnd(flow)
  if not self.GameController then
    if flow then
      flow:OnStepFinish("DispatchPostBlindEnd")
    end
    return
  end
  local rs = self.GameController:GetGameState()
  local handler = self._POST_BLIND_END_MAP and self._POST_BLIND_END_MAP[rs]
  if handler then
    handler(self)
  else
    self:_PostBlindEnd_Default(rs)
  end
  if flow then
    flow:OnStepFinish("DispatchPostBlindEnd")
  end
end

function s_CSM_B_Data:_PostBlindEnd_Playing()
  self:OpenChallengeVictory({isWin = true, isHellGateway = false})
  self:_CloseRunWidget()
end

function s_CSM_B_Data:_PostBlindEnd_HellGateway()
  self:OpenChallengeVictory({isWin = true, isHellGateway = true})
  self:_CloseRunWidget()
end

function s_CSM_B_Data:_PostBlindEnd_RunWin()
  self:_CloseRunWidget()
  self:_ShowSettlementUI(true)
end

function s_CSM_B_Data:_PostBlindEnd_RunLose()
  self:_CloseRunWidget()
  self:_ShowSettlementUI(false)
end

function s_CSM_B_Data:_PostBlindEnd_Default(rs)
  _SP.Logger.LogWarn("[s_CSM_B_Data] DispatchPostBlindEnd: unknown run_status=%s, no UI dispatched", tostring(rs))
end

function s_CSM_B_Data:DispatchPostVictoryUI()
  if not self.GameController or not self._POST_VICTORY_UI_MAP then
    return
  end
  local rs = self.GameController:GetGameState()
  local bs = self.GameController:GetBlindState()
  local subMap = self._POST_VICTORY_UI_MAP[rs]
  if not subMap then
    _SP.Logger.LogWarn("[s_CSM_B_Data] DispatchPostVictoryUI: no map for run_status=%s", tostring(rs))
    return
  end
  local handler = subMap[bs] or subMap.__default
  if handler then
    handler(self)
  else
    _SP.Logger.LogWarn("[s_CSM_B_Data] DispatchPostVictoryUI: no handler for rs=%s bs=%s", tostring(rs), tostring(bs))
  end
end

function s_CSM_B_Data:OpenShopUI()
  local viewModel = self.ParentSubModule:GetViewModel()
  if viewModel then
    viewModel:OpenWidget("UMG_Balatro_Shop")
  end
end

function s_CSM_B_Data:OpenRoundStartUI()
  self:OpenRoundStart()
end

function s_CSM_B_Data:OpenHellGatewayUI()
  _SP.Logger.LogFormat("[Balatro] OpenHellGatewayUI -> OpenRoundStart()")
end

function s_CSM_B_Data:OnHellContinued()
  self:CloseChallengeVictory()
end

function s_CSM_B_Data:OnHellGatewayContinue()
  if not self.GameController or not self.LogicDriver then
    _SP.Logger.LogError("[s_CSM_B_Data] OnHellGatewayContinue: GameController or LogicDriver is nil, abort")
    return false
  end
  local runStatus = self.GameController:GetGameState()
  if runStatus ~= RunStatusMap.BALATRO_RUN_STATUS_HELL_GATEWAY then
    _SP.Logger.LogWarn("[s_CSM_B_Data] OnHellGatewayContinue: invalid run_status=%s", tostring(runStatus))
    return false
  end
  return self.LogicDriver:Req_BalatroHellContinue()
end

function s_CSM_B_Data:OnHellGatewaySkip()
  self:CloseChallengeVictory()
  self:_ShowSettlementUI(true, {bNormalSegmentOnly = true})
end

function s_CSM_B_Data:_CloseRunWidget()
  local viewModel = self.ParentSubModule:GetViewModel()
  if viewModel then
    viewModel:CloseWidget("UMG_Balatro_Run")
  end
  self:StopDealCardTimer()
end

function s_CSM_B_Data:_ShowSettlementUI(isWin, opts)
  local BalatroCommon = self.ParentSubModule:GetOtherSubModule("BalatroCommon")
  if BalatroCommon and self.GameController then
    BalatroCommon:ShowSettlementUI(self.GameController, isWin, nil, opts)
  end
end

function s_CSM_B_Data:OnSetConstCardPath()
  if not self.ConstTable then
    return
  end
  self.CradPath = self.ConstTable.PokerPath
  self.CardIconName = {
    self.ConstTable.SpadeName,
    self.ConstTable.HeartName,
    self.ConstTable.DiamondName,
    self.ConstTable.ClubName
  }
end

function s_CSM_B_Data:OnGetConstCardPathBySuit(Suit)
  if not Suit then
    return nil, nil
  end
  return self.CradPath, self.CardIconName[Suit]
end

function s_CSM_B_Data:OnGetConstStoneName()
  if not self.ConstTable then
    return nil
  end
  return self.ConstTable.StoneCardPath
end

function s_CSM_B_Data:OnSetConstJokerEffectName()
  if not self.ConstTable then
    return nil
  end
  self.EffectName = {
    _SP.MultiLanguageManager:GetLanguageTransData(math.floor(self.ConstTable.FoilPath)),
    _SP.MultiLanguageManager:GetLanguageTransData(math.floor(self.ConstTable.HolographicPath)),
    _SP.MultiLanguageManager:GetLanguageTransData(math.floor(self.ConstTable.PolychromePath)),
    _SP.MultiLanguageManager:GetLanguageTransData(math.floor(self.ConstTable.NegativePath))
  }
end

function s_CSM_B_Data:OnGetConstJokerEffectName(Type)
  return self.EffectName[Type] and self.EffectName[Type] or nil
end

function s_CSM_B_Data:OnSetPokerIconName()
  if not self.ConstTable then
    return nil
  end
  self.PokerIconName = {
    _SP.MultiLanguageManager:GetLanguageTransData(math.floor(self.ConstTable.Moon)),
    _SP.MultiLanguageManager:GetLanguageTransData(math.floor(self.ConstTable.Rose)),
    _SP.MultiLanguageManager:GetLanguageTransData(math.floor(self.ConstTable.Snowflake)),
    _SP.MultiLanguageManager:GetLanguageTransData(math.floor(self.ConstTable.Feather))
  }
end

function s_CSM_B_Data:OnGetConstPokerIconName(Type)
  return self.PokerIconName[Type] and self.PokerIconName[Type] or nil
end

function s_CSM_B_Data:OnGetConstEternalName()
  if not self.ConstTable then
    return nil
  end
  return self.ConstTable.EternalPath
end

function s_CSM_B_Data:OnSetShopClickVisibility(ShopClickVisibility)
  self.ShowShopClick:Broadcast(ShopClickVisibility)
end

function s_CSM_B_Data:RegisterShopClickVisibilityDelegate(lua_object, callback, ...)
  return self.ShowShopClick:Register(lua_object, callback, ...)
end

function s_CSM_B_Data:UnRegisterShopClickVisibilityDelegate(lua_object, callback, ...)
  return self.ShowShopClick:UnRegister(lua_object, callback, ...)
end

function s_CSM_B_Data:SetCardBGMaterial()
  if not self.EditionConstConfig then
    return nil
  end
  self.BGMaterialName = {
    self.EditionConstConfig.Foil,
    self.EditionConstConfig.Holographic,
    self.EditionConstConfig.Polychrome,
    self.EditionConstConfig.Negative
  }
end

function s_CSM_B_Data:OnSetPokerBuffTable()
  local PokerBuffTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_BalatroPokerBuffTable)
  for i = 1, #PokerBuffTable do
    self.PokerBuffTable[#self.PokerBuffTable + 1] = {
      BuffType = PokerBuffTable[i].Type,
      BuffName = _SP.MultiLanguageManager:GetLanguageTransData(PokerBuffTable[i].CaseName)
    }
  end
end

function s_CSM_B_Data:OnGetPokerBuffTable()
  return self.PokerBuffTable
end

function s_CSM_B_Data:LoadAllHandCards()
  local CardRankStr = {
    "A",
    "2",
    "3",
    "4",
    "5",
    "6",
    "7",
    "8",
    "9",
    "10",
    "J",
    "Q",
    "K"
  }
  for i = 1, 4 do
    self.HandIconList[i] = {}
    for j = 1, 13 do
      local CardPath = self.CradPath .. self.CardIconName[i] .. CardRankStr[j] .. "." .. self.CardIconName[i] .. CardRankStr[j]
      self.IconLoader:LoadIcon(CardPath, self, self.LoadCardIcon, i, j)
    end
  end
end

function s_CSM_B_Data:LoadCardIcon(IconLoader, IndexX, IndexY)
  if not IconLoader then
    _SP.Logger.LogError("s_CSM_B_Data:LoadCardIcon IconLoader is nil")
    return
  end
  self.HandIconList[IndexX][IndexY] = IconLoader
end

function s_CSM_B_Data:GetHandCardIcon(Type, Index)
  return self.HandIconList[Type][Index]
end

function s_CSM_B_Data:GetCardBGMaterial(JokerEdition)
  if not self.EditionConstConfig or not JokerEdition then
    return nil
  end
  return self.BGMaterialName[JokerEdition - 1]
end

function s_CSM_B_Data:SetCurJokerIDs(JokerIDs, bDragEnd)
  if not JokerIDs or 0 == #JokerIDs then
    _SP.Logger.Log("s_CSM_B_Data:SetCurJokerIDs JokerIDs is nil or empty")
    return
  end
  self.CurJokerIDs = JokerIDs
  if self.GameController == nil then
    return
  end
  local blindState = self.GameController:GetBlindState()
  if bDragEnd and blindState == BlindStatusMap.BALATRO_BLIND_STATUS_SHOPPING then
    local logicDriver = self.LogicDriver
    if not logicDriver then
      _SP.Logger.LogError("[s_CSM_B_Data] SetCurJokerIDs: LogicDriver is nil, abort")
      return
    end
    logicDriver:Req_BalatroShopSyncInventory(JokerIDs)
  end
end

function s_CSM_B_Data:SetCurJokerWidgets(Index, Widget)
  self.JokerWidget[Index] = Widget
end

function s_CSM_B_Data:GetCurJokerWidget(Index)
  return self.JokerWidget[Index]
end

function s_CSM_B_Data:GetHandLevelIconPath()
  local HandLevelIconPath = self.ConstTable.HandRecord_LevelPath
  local HandLevelIconName = self.ConstTable.HandRecord_LevelName
  return HandLevelIconPath, HandLevelIconName
end

function s_CSM_B_Data:GetMaxJokerSlots()
  if not self.GameController then
    return 0
  end
  return self.GameController:GetMaxJokerSlots() or 0
end

function s_CSM_B_Data:RegisterHideCardInfoDelegate(lua_object, callback, ...)
  return self.HideCardInfoDelegate:Register(lua_object, callback, ...)
end

function s_CSM_B_Data:GetCharacterIconByID(ID)
  if not (self.CharacterBTable and ID and self.CharacterBTable[ID]) or not self.CharacterSTable then
    _SP.Logger.LogError("s_CSM_B_Data:GetCharacterIconByID ID or Table is nil or invalid")
    return nil
  end
  local CharacterID = self.CharacterBTable[ID].CharacterID
  local player_detail_data = self:GetOtherSubModule("PlayerDetailDataModule")
  return nil ~= player_detail_data and player_detail_data:GetCharacterCardIconFromTable(CharacterID) or nil
end

function s_CSM_B_Data:GetCurCharacterCardBackByID(ID)
  if not (self.CharacterBTable and ID) or not self.CharacterBTable[ID] then
    _SP.Logger.LogError("s_CSM_B_Data:GetCurCharacterCardBackByID ID is nil or invalid")
    return nil
  end
  return self.CharacterBTable[ID].DeckBackIcon
end

function s_CSM_B_Data:GetCharacterEffectNameByID(ID)
  if not (self.CharacterBTable and ID) or not self.CharacterBTable[ID] then
    _SP.Logger.LogError("s_CSM_B_Data:GetCharacterEffectNameByID ID or Table is nil or invalid")
    return nil
  end
  return self.CharacterBTable[ID].EffectName
end

function s_CSM_B_Data:GetCharacterCommandAudioByID(ID, Command)
  if not (self.CharacterBTable and ID) or not self.CharacterBTable[ID] then
    _SP.Logger.LogError("s_CSM_B_Data:GetCharacterAudioByID ID or Table is nil or invalid")
    return 0, 0
  end
  local audioId = 0
  local delay = 0
  local commands = {
    "interact",
    "deal",
    "win",
    "defeat"
  }
  for i, cmd in ipairs(commands) do
    if cmd == Command then
      local audioTable = self.CharacterBTable[ID].Voice
      if audioTable and audioTable[i] then
        local audioIdStr = audioTable[i]
        local audioIdStrTable = _SP.SPUtil.split(audioIdStr, "-")
        if audioIdStrTable and #audioIdStrTable > 1 then
          audioId = tonumber(audioIdStrTable[1]) or 0
          delay = tonumber(audioIdStrTable[2]) or 0
        end
      end
    end
  end
  return audioId, delay
end

function s_CSM_B_Data:UnRegisterHideCardInfoDelegate(bind_id)
  self.HideCardInfoDelegate:UnRegister(bind_id)
end

function s_CSM_B_Data:HideTips(Str)
  self.HideCardInfoDelegate:Broadcast(Str)
end

function s_CSM_B_Data:RegisterBindSellCardDelegate(lua_object, callback, ...)
  return self.BindSellCard:Register(lua_object, callback, ...)
end

function s_CSM_B_Data:UnRegisterBindSellCardDelegate(lua_object, callback, ...)
  return self.BindSellCard:UnRegister(lua_object, callback, ...)
end

function s_CSM_B_Data:BuildBalatroHandLevelUpFlow()
  self.HandLevelUPFlow = self.ParentSubModule:BuildBusinessFlow("HandLevelUPFlow")
  if not self.HandLevelUPFlow then
    _SP.Logger.LogError("s_CSM_B_Data:BuildBalatroHandLevelUpFlow() HandLevelUPFlow is nil")
    return
  end
  self.HandLevelUPFlow:RegisterStep("OnShowHandLevelUpCommonIn", self, self.OnShowHandLevelUpCommonIn, 2.5)
  self.HandLevelUPFlow:RegisterStep("OnShowHandLevelUpCommonOut", self, self.OnShowHandLevelUpCommonOut, 0.3)
  self.HandLevelUPFlow:RegisterFinal(self, self.OnHandLevelUpCacheClear)
end

function s_CSM_B_Data:OnCacheHandLevelUp(handTypeEnum, addLevel, PlanetType, isReset)
  if 0 == PlanetType then
    return
  end
  if not isReset then
    self.HandLevelUpCache[#self.HandLevelUpCache + 1] = {
      handTypeEnum,
      addLevel,
      PlanetType
    }
  end
  if self.isShowHandLvUP == false then
    self:OnShowHandLevelUp(handTypeEnum, addLevel, PlanetType)
  end
end

function s_CSM_B_Data:OnShowHandLevelUp(handTypeEnum, addLevel, PlanetType)
  self.isShowHandLvUP = true
  table.remove(self.HandLevelUpCache, 1)
  self.HandLevelUPFlow:Execute(handTypeEnum, addLevel, PlanetType)
  self.ViewModel:CloseWidget("UMG_Balatro_Shop")
end

function s_CSM_B_Data:OnShowHandLevelUpCommonIn(flow, step_name, action_name, handTypeEnum, addLevel, PlanetType)
  local HandLevelUpWidget = self.ViewModel:GetWidgetLuaObject("UMG_Balatro_HandLevelUp")
  if HandLevelUpWidget then
    HandLevelUpWidget:SetHandLevelUp(handTypeEnum, addLevel, PlanetType)
    self.ViewModel:OpenWidget("UMG_Balatro_HandLevelUp")
  else
    _SP.Logger.LogError("s_CSM_B_Data:OnShowHandLevelUpCommonIn HandLevelUpWidget is nil")
    flow:OnFlowFinish()
  end
end

function s_CSM_B_Data:OnShowHandLevelUpCommonOut(flow, step_name, action_name)
  self.ViewModel:CloseWidget("UMG_Balatro_HandLevelUp")
end

function s_CSM_B_Data:OnHandLevelUpCacheClear(flow, step_name, action_name)
  self.isShowHandLvUP = false
  flow:OnStepActionFinish(step_name, action_name)
  if #self.HandLevelUpCache > 0 then
    self:OnCacheHandLevelUp(self.HandLevelUpCache[1][1], self.HandLevelUpCache[1][2], self.HandLevelUpCache[1][3], true)
    return
  end
  self.ViewModel:OpenWidget("UMG_Balatro_Shop")
end

function s_CSM_B_Data:BuildBalatroSellCardFlow()
  self.SellCardFlow = self.ParentSubModule:BuildBusinessFlow("SellCardFlow")
  if not self.SellCardFlow then
    _SP.Logger.LogError("s_CSM_B_Data:BuildBalatroSellCardFlow() SellCardFlow is nil")
    return
  end
  self.SellCardFlow:RegisterStep("DisableInput", self.ParentSubModule, self.ParentSubModule.CommonFlowStep_DisableInput)
  self.SellCardFlow:RegisterStep("PlaySellAnimation", self, self.OnPlaySellAnimation, 0.83)
  self.SellCardFlow:RegisterFinal(self, self.OnUpdateCards)
end

function s_CSM_B_Data:OnPlaySellAnimation(flow, step_name, action_name, CardType)
  if self.PlaySellAnimationDelegate then
    self.PlaySellAnimationDelegate:Broadcast(CardType)
  end
end

function s_CSM_B_Data:OnUpdateCards(flow, step_name, action_name, CardType)
  if self.UpdateCardsDelegate then
    self.UpdateCardsDelegate:Broadcast(CardType)
  end
  self.ParentSubModule:CommonFlowStep_EnableInput(flow, step_name, action_name)
end

function s_CSM_B_Data:RegisterPlaySellAnimationDelegate(lua_object, callback)
  return self.PlaySellAnimationDelegate and self.PlaySellAnimationDelegate:Register(lua_object, callback) or nil
end

function s_CSM_B_Data:UnRegisterPlaySellAnimationDelegate(bind_id)
  if self.PlaySellAnimationDelegate and bind_id then
    self.PlaySellAnimationDelegate:UnRegister(bind_id)
  end
end

function s_CSM_B_Data:RegisterUpdateCardsDelegate(lua_object, callback)
  return self.UpdateCardsDelegate and self.UpdateCardsDelegate:Register(lua_object, callback) or nil
end

function s_CSM_B_Data:UnRegisterUpdateCardsDelegate(bind_id)
  if self.UpdateCardsDelegate and bind_id then
    self.UpdateCardsDelegate:UnRegister(bind_id)
  end
end

function s_CSM_B_Data:ExecutePlaySellAnimation(CardType)
  if not self.SellCardFlow or not CardType then
    _SP.Logger.LogError("s_CSM_B_Data:ExecutePlaySellAnimation() SellCardFlow or CardType is nil")
    return
  end
  self.SellCardFlow:Execute(CardType)
end

function s_CSM_B_Data:GetPlanetIconName(PlanetType)
  if not PlanetType then
    _SP.Logger.LogError("s_CSM_B_Data:GetPlanetIconName() PlanetType is nil")
    return nil
  end
  for _, v in ipairs(self.PlanetsTable) do
    if v.Type == PlanetType then
      return v.DescImgPath
    end
  end
  return nil
end

function s_CSM_B_Data:GetHandLevel(handTypeEnum)
  return self.HandLevels[handTypeEnum]
end

function s_CSM_B_Data:SetFlowAnimationScale(animScale)
  if animScale <= 0 then
    return
  end
  if self.FlowAnimationScale == nil or self.FlowAnimationScale ~= animScale then
    self.FlowAnimationScale = animScale
    self:SaveFlowAnimationScale()
  end
end

function s_CSM_B_Data:GetFlowAnimationScale()
  if self.FlowAnimationScale ~= nil and self.FlowAnimationScale > 0 then
    return self.FlowAnimationScale
  end
  local value = _SP.GameSettingSystem:GetCustomSetting(_SP.DataManager.DataEnumTypeConfig.ECustomSettingID.BalatroFlowAnimScale)
  if type(value) == "number" then
    if value > 0 then
      self.FlowAnimationScale = value
    end
  else
    self.FlowAnimationScale = 1
  end
  return self.FlowAnimationScale
end

function s_CSM_B_Data:SaveFlowAnimationScale()
  if not self.FlowAnimationScale then
    _SP.Logger.LogWarn("s_CSM_B_Data:SaveFlowAnimationScale self.FlowAnimationScale is nil")
    return
  end
  local bNeedSave = true
  local value = _SP.GameSettingSystem:GetCustomSetting(_SP.DataManager.DataEnumTypeConfig.ECustomSettingID.BalatroFlowAnimScale)
  if type(value) == "number" then
    if value > 0 and self.FlowAnimationScale == value then
      bNeedSave = false
    end
  else
    bNeedSave = 1 ~= self.FlowAnimationScale
  end
  if not bNeedSave then
    return
  end
  local flowAnimationScale = {
    version = 1,
    value = self.FlowAnimationScale
  }
  _SP.GameSettingSystem:SetCustomSetting(_SP.DataManager.DataEnumTypeConfig.ECustomSettingType.User, _SP.DataManager.DataEnumTypeConfig.ECustomSettingID.BalatroFlowAnimScale, flowAnimationScale)
  _SP.GameSettingSystem:SaveCustomCommonSetting()
  _SP.Logger.LogWarn("s_CSM_B_Data:SaveFlowAnimationScale SaveCustomCommonSetting flowAnimationScale: %s", tostring(self.FlowAnimationScale))
end

return s_CSM_B_Data
