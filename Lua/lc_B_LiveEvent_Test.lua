local lc_B_LiveEvent_Test = {}
local LiveEventBusCls = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/lc_B_LiveEventBus")
local SMC_LE = require("Module/CommonSubModule/SubModule_Balatro/SMC_Common_Balatro")
local LET = SMC_LE.LiveEventType
local LSK = SMC_LE.LiveEventSourceKind
local eJoker = _SP.DataManager.DataEnumTypeConfig.EBalatroJokerType
local eBuff = _SP.DataManager.DataEnumTypeConfig.EBalatroPorkerBuff
local eSuit = _SP.DataManager.DataEnumTypeConfig.EBalatroPorkerSuit

function lc_B_LiveEvent_Test:OnConstruct(UnitTestSubSys)
  self.TotalTests = 0
  self.PassedTests = 0
  self.UnitTestSubSystem = UnitTestSubSys
end

local function _CollectEvents(emitter)
  local events = {}
  emitter:Subscribe(events, function(ev)
    table.insert(events, ev)
  end)
  return events
end

function lc_B_LiveEvent_Test:Test_AutoEmit_ConstellationJoker_OnPlanetUsed()
  local us = self.UnitTestSubSystem
  local emitter = LiveEventBusCls.New()
  local events = _CollectEvents(emitter)
  local joker = us:CreateJoker(eJoker.Hologram)
  joker.TriggerCount = 1
  joker:EmitOnCardAddedToDeckEvents(emitter)
  self.TotalTests = self.TotalTests + 1
  if us:AssertEqual("Hologram_OnCardAddedToDeck_EventCount", 1, #events) then
    self.PassedTests = self.PassedTests + 1
  end
  self.TotalTests = self.TotalTests + 1
  if us:AssertEqual("Hologram_OnCardAddedToDeck_Type", LET.JokerAttrChanged, events[1] and events[1].Type or nil) then
    self.PassedTests = self.PassedTests + 1
  end
  self.TotalTests = self.TotalTests + 1
  if us:AssertEqual("Hologram_OnCardAddedToDeck_AttrName", "MultMultiplier", events[1] and events[1].AttributeName or nil) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_LiveEvent_Test:Test_NoEmit_WhenNoChange()
  local us = self.UnitTestSubSystem
  local emitter = LiveEventBusCls.New()
  local events = _CollectEvents(emitter)
  local joker = us:CreateJoker(eJoker.Constellation)
  local origFn = joker.OnPlanetUsed
  
  function joker:OnPlanetUsed()
  end
  
  joker:EmitOnPlanetUsedEvents(emitter)
  joker.OnPlanetUsed = origFn
  self.TotalTests = self.TotalTests + 1
  if us:AssertEqual("NoEmit_WhenNoChange", 0, #events) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_LiveEvent_Test:Test_Override_Castle_TargetSuitChange()
  local us = self.UnitTestSubSystem
  local emitter = LiveEventBusCls.New()
  local events = _CollectEvents(emitter)
  local gm = us:CreateGameManager()
  local joker = us:CreateJoker(eJoker.Castle)
  local before = joker.TargetSuit
  for i = 1, 10 do
    joker:EmitOnRoundEndEvents(emitter, gm)
    if joker.TargetSuit ~= before then
      break
    end
  end
  self.TotalTests = self.TotalTests + 1
  if us:AssertTrue("Castle_TargetSuitChange_HasEvent", #events >= 1) then
    self.PassedTests = self.PassedTests + 1
  end
  self.TotalTests = self.TotalTests + 1
  local hasTargetSuitEvent = false
  for _, ev in ipairs(events) do
    if "TargetSuit" == ev.AttributeName then
      hasTargetSuitEvent = true
      break
    end
  end
  if us:AssertTrue("Castle_TargetSuitChange_AttrName", hasTargetSuitEvent) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_LiveEvent_Test:Test_Override_Marble_AddStoneCard()
  local us = self.UnitTestSubSystem
  local emitter = LiveEventBusCls.New()
  local events = _CollectEvents(emitter)
  local gm = us:CreateGameManager()
  gm.LiveEventBus = emitter
  local joker = us:CreateJoker(eJoker.MarbleJoker)
  joker:EmitOnRoundStartEvents(emitter, gm)
  self.TotalTests = self.TotalTests + 1
  local hasDeckAdd = false
  for _, ev in ipairs(events) do
    if ev.Type == LET.DeckChanged and ev.Action == "add" and ev.Source.Kind == LSK.Joker then
      hasDeckAdd = true
      break
    end
  end
  if us:AssertTrue("Marble_AddStoneCard_DeckChanged", hasDeckAdd) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_LiveEvent_Test:Test_OneTurnKill_MidRoundJokerSell()
  local us = self.UnitTestSubSystem
  local joker = us:CreateJoker(eJoker.OneTurnKill)
  joker:OnRoundStart({HandsRemaining = 4})
  joker:OnBeforeScore({})
  joker:OnBeforeScore({})
  self.TotalTests = self.TotalTests + 1
  if us:AssertEqual("OneTurnKill_HandsPlayed_2", 2, joker._handsPlayed) then
    self.PassedTests = self.PassedTests + 1
  end
  local joker2 = us:CreateJoker(eJoker.OneTurnKill)
  joker2.TriggerCount = 3
  joker2.GrowthMult = 0.5
  joker2.MultMultiplier = 1.0
  joker2:OnRoundStart({HandsRemaining = 4})
  joker2:OnBeforeScore({})
  joker2:OnBeforeScore({})
  joker2:OnRoundEnd({
    _lastScoreAchieved = 1000,
    TargetScore = 100,
    HandsRemaining = -999
  })
  self.TotalTests = self.TotalTests + 1
  if us:AssertEqual("OneTurnKill_GrowsToTarget", 1.5, joker2.MultMultiplier) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_LiveEvent_Test:Test_GoldenJoker_OnBlindSettle_Silent()
  local us = self.UnitTestSubSystem
  local emitter = LiveEventBusCls.New()
  local events = _CollectEvents(emitter)
  local gm = us:CreateGameManager()
  gm.LiveEventBus = emitter
  local golden = us:CreateJoker(eJoker.GoldenJoker)
  table.insert(gm.JokerSlots, golden)
  gm.MoneyAtBlindStart = gm.CurrentMoney
  gm:FreezeBlindRewardContext()
  gm:CalcBlindReward(true)
  local onBlindSettleEventCount = 0
  for _, ev in ipairs(events) do
    if ev.Type == LET.MoneyChanged and ev.Reason == "OnBlindSettle" then
      onBlindSettleEventCount = onBlindSettleEventCount + 1
    end
  end
  self.TotalTests = self.TotalTests + 1
  if us:AssertEqual("OnBlindSettle_Silent_NoEvent", 0, onBlindSettleEventCount) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_LiveEvent_Test:Test_GoldCard_MoneyChanged()
  local us = self.UnitTestSubSystem
  local emitter = LiveEventBusCls.New()
  local events = _CollectEvents(emitter)
  local gm = us:CreateGameManager()
  gm.LiveEventBus = emitter
  table.insert(gm.HandCards, us:CreateCard(eSuit.Diamonds, 5, eBuff.GoldCard))
  gm:_SettleHandCardBuffs()
  local hasBuffEvent = false
  local buffEvent
  for _, ev in ipairs(events) do
    if ev.Type == LET.MoneyChanged and ev.Source.Kind == LSK.Buff and ev.Source.BuffType == eBuff.GoldCard then
      hasBuffEvent = true
      buffEvent = ev
      break
    end
  end
  self.TotalTests = self.TotalTests + 1
  if us:AssertTrue("GoldCard_MoneyChanged_Buff", hasBuffEvent) then
    self.PassedTests = self.PassedTests + 1
  end
  self.TotalTests = self.TotalTests + 1
  if us:AssertTrue("GoldCard_MoneyChanged_HasOldNewValue", nil ~= buffEvent and nil ~= buffEvent.OldValue and nil ~= buffEvent.NewValue) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_LiveEvent_Test:Test_EndRound_SettleHandCardBuffsBeforeReturnCards()
  local us = self.UnitTestSubSystem
  local emitter = LiveEventBusCls.New()
  local events = _CollectEvents(emitter)
  local gm = us:CreateGameManager()
  gm.LiveEventBus = emitter
  table.insert(gm.HandCards, us:CreateCard(eSuit.Diamonds, 5, eBuff.GoldCard))
  table.insert(gm.HandCards, us:CreateCard(eSuit.Hearts, 7, eBuff.GoldCard))
  local goldMoney = gm.Config.GameConstants.GoldCardMoney or 10
  gm:EndRound(0)
  local moneyEvents = {}
  for _, ev in ipairs(events) do
    if ev.Type == LET.MoneyChanged and ev.Source.Kind == LSK.Buff then
      table.insert(moneyEvents, ev)
    end
  end
  self.TotalTests = self.TotalTests + 1
  if us:AssertEqual("SettleHandCardBuffs_EventCount", 2, #moneyEvents) then
    self.PassedTests = self.PassedTests + 1
  end
  self.TotalTests = self.TotalTests + 1
  if us:AssertEqual("SettleHandCardBuffs_PendingReward", 2 * goldMoney, gm._pendingGoldCardReward) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_LiveEvent_Test:Test_FreezeBlindRewardContext_ConsumesPending()
  local us = self.UnitTestSubSystem
  local gm = us:CreateGameManager()
  gm._pendingGoldCardReward = 15
  gm:FreezeBlindRewardContext()
  self.TotalTests = self.TotalTests + 1
  if us:AssertEqual("Freeze_TransferredToCtx", 15, gm._BlindRewardCtx and gm._BlindRewardCtx.goldCardReward or -1) then
    self.PassedTests = self.PassedTests + 1
  end
  self.TotalTests = self.TotalTests + 1
  if us:AssertEqual("Freeze_PendingCleared", 0, gm._pendingGoldCardReward) then
    self.PassedTests = self.PassedTests + 1
  end
  local result = gm:CalcBlindReward(true)
  self.TotalTests = self.TotalTests + 1
  if us:AssertTrue("CalcBlindReward_IncludesPendingGold", (result and result.goldDelta or 0) >= 15) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_LiveEvent_Test:Test_GoldCardChainContinuous()
  local us = self.UnitTestSubSystem
  local emitter = LiveEventBusCls.New()
  local events = _CollectEvents(emitter)
  local gm = us:CreateGameManager()
  gm.LiveEventBus = emitter
  table.insert(gm.HandCards, us:CreateCard(eSuit.Diamonds, 5, eBuff.GoldCard))
  table.insert(gm.HandCards, us:CreateCard(eSuit.Hearts, 7, eBuff.GoldCard))
  table.insert(gm.JokerSlots, us:CreateJoker(eJoker.GoldenJoker))
  gm:_SettleHandCardBuffs()
  gm:FreezeBlindRewardContext()
  gm:CalcBlindReward(true)
  local moneyEvents = {}
  for _, ev in ipairs(events) do
    if ev.Type == LET.MoneyChanged then
      table.insert(moneyEvents, ev)
    end
  end
  self.TotalTests = self.TotalTests + 1
  if us:AssertEqual("GoldCardChain_EventCount", 2, #moneyEvents) then
    self.PassedTests = self.PassedTests + 1
  end
  local chainOK = true
  for i = 2, #moneyEvents do
    if moneyEvents[i].OldValue ~= moneyEvents[i - 1].NewValue then
      chainOK = false
      break
    end
    if moneyEvents[i].NewValue <= moneyEvents[i].OldValue then
      chainOK = false
      break
    end
  end
  self.TotalTests = self.TotalTests + 1
  if us:AssertTrue("GoldCardChain_Monotonic_AndContinuous", chainOK) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_LiveEvent_Test:Test_GoldCard_AffectsInterest()
  local us = self.UnitTestSubSystem
  local gm = us:CreateGameManager()
  gm.CurrentMoney = 10
  gm.MoneyAtBlindStart = 10
  for _ = 1, 3 do
    table.insert(gm.HandCards, us:CreateCard(eSuit.Diamonds, 5, eBuff.GoldCard))
  end
  local goldMoney = gm.Config.GameConstants.GoldCardMoney or 10
  local moneyProfitConst = gm.Config.GameConstants.MoneyProfit or 1
  local cap = gm.Config.GameConstants.MoneyPointMax or 1.0E9
  local expectedRaw = math.floor((gm.CurrentMoney + 3 * goldMoney) / moneyProfitConst)
  local expected = math.min(expectedRaw, cap)
  gm:_SettleHandCardBuffs()
  gm:FreezeBlindRewardContext()
  local result = gm:CalcBlindReward(true)
  local moneyProfit = result and result.moneyProfit or 0
  self.TotalTests = self.TotalTests + 1
  if us:AssertEqual("GoldCard_AffectsInterest", expected, moneyProfit) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_LiveEvent_Test:Test_OnBlindSettle_DoesNotAffectInterest()
  local us = self.UnitTestSubSystem
  local gmA = us:CreateGameManager()
  gmA.CurrentMoney = 10
  gmA.MoneyAtBlindStart = 10
  gmA:FreezeBlindRewardContext()
  local resultA = gmA:CalcBlindReward(true)
  local profitA = resultA and resultA.moneyProfit or 0
  local gmB = us:CreateGameManager()
  gmB.CurrentMoney = 10
  gmB.MoneyAtBlindStart = 10
  table.insert(gmB.JokerSlots, us:CreateJoker(eJoker.GoldenJoker))
  gmB:FreezeBlindRewardContext()
  local resultB = gmB:CalcBlindReward(true)
  local profitB = resultB and resultB.moneyProfit or 0
  self.TotalTests = self.TotalTests + 1
  if us:AssertEqual("OnBlindSettle_DoesNotAffectInterest", profitA, profitB) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_LiveEvent_Test:Test_CrossRound_NoLeakage()
  local us = self.UnitTestSubSystem
  local gm = us:CreateGameManager()
  table.insert(gm.HandCards, us:CreateCard(eSuit.Diamonds, 5, eBuff.GoldCard))
  gm:_SettleHandCardBuffs()
  gm:FreezeBlindRewardContext()
  gm:CalcBlindReward(true)
  self.TotalTests = self.TotalTests + 1
  if us:AssertEqual("CrossRound_ClearedAfterRound1", 0, gm._pendingGoldCardReward) then
    self.PassedTests = self.PassedTests + 1
  end
  gm.HandCards = {}
  gm:_SettleHandCardBuffs()
  gm:FreezeBlindRewardContext()
  self.TotalTests = self.TotalTests + 1
  if us:AssertEqual("CrossRound_Round2NoCarryOver", 0, gm._pendingGoldCardReward) then
    self.PassedTests = self.PassedTests + 1
  end
  self.TotalTests = self.TotalTests + 1
  if us:AssertEqual("CrossRound_Ctx_OverwriteToZero", 0, gm._BlindRewardCtx and gm._BlindRewardCtx.goldCardReward or -1) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_LiveEvent_Test:Test_CalcBlindReward_IsIdempotent()
  local us = self.UnitTestSubSystem
  local gm = us:CreateGameManager()
  gm.CurrentMoney = 10
  gm.MoneyAtBlindStart = 10
  table.insert(gm.HandCards, us:CreateCard(eSuit.Diamonds, 5, eBuff.GoldCard))
  table.insert(gm.JokerSlots, us:CreateJoker(eJoker.GoldenJoker))
  gm:_SettleHandCardBuffs()
  gm:FreezeBlindRewardContext()
  local r1 = gm:CalcBlindReward(true)
  gm.CurrentMoney = 9999
  gm._pendingGoldCardReward = 9999
  local r2 = gm:CalcBlindReward(true)
  self.TotalTests = self.TotalTests + 1
  if us:AssertEqual("Idempotent_GoldDelta", r1.goldDelta, r2.goldDelta) then
    self.PassedTests = self.PassedTests + 1
  end
  self.TotalTests = self.TotalTests + 1
  if us:AssertEqual("Idempotent_MoneyProfit", r1.moneyProfit, r2.moneyProfit) then
    self.PassedTests = self.PassedTests + 1
  end
  self.TotalTests = self.TotalTests + 1
  if us:AssertEqual("Idempotent_HandsRemaining", r1.handsRemaining, r2.handsRemaining) then
    self.PassedTests = self.PassedTests + 1
  end
  self.TotalTests = self.TotalTests + 1
  if us:AssertEqual("Idempotent_RoundBonus", r1.roundBonus, r2.roundBonus) then
    self.PassedTests = self.PassedTests + 1
  end
  self.TotalTests = self.TotalTests + 1
  if us:AssertEqual("Idempotent_BreakdownLen", #r1.breakdown, #r2.breakdown) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_LiveEvent_Test:Test_CalcBlindReward_WithoutContext()
  local us = self.UnitTestSubSystem
  local gm = us:CreateGameManager()
  self.TotalTests = self.TotalTests + 1
  if us:AssertEqual("WithoutContext_CtxIsNil", nil, gm._BlindRewardCtx) then
    self.PassedTests = self.PassedTests + 1
  end
  local result = gm:CalcBlindReward(true)
  self.TotalTests = self.TotalTests + 1
  if us:AssertEqual("WithoutContext_GoldDeltaZero", 0, result and result.goldDelta or -1) then
    self.PassedTests = self.PassedTests + 1
  end
  self.TotalTests = self.TotalTests + 1
  if us:AssertEqual("WithoutContext_BreakdownEmpty", 0, result and #result.breakdown or -1) then
    self.PassedTests = self.PassedTests + 1
  end
  self.TotalTests = self.TotalTests + 1
  if us:AssertEqual("WithoutContext_CtxStillNil", nil, gm._BlindRewardCtx) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_LiveEvent_Test:Test_FreezeBlindRewardContext_CallsOnBlindSettleOnce()
  local us = self.UnitTestSubSystem
  local gm = us:CreateGameManager()
  local golden = us:CreateJoker(eJoker.GoldenJoker)
  local callCount = 0
  local originalBonus = golden.MoneyPerRound or 4
  
  function golden.OnBlindSettle(self_, opts)
    callCount = callCount + 1
    return originalBonus
  end
  
  table.insert(gm.JokerSlots, golden)
  gm:FreezeBlindRewardContext()
  self.TotalTests = self.TotalTests + 1
  if us:AssertEqual("OnBlindSettle_CalledOnceInFreeze", 1, callCount) then
    self.PassedTests = self.PassedTests + 1
  end
  gm:CalcBlindReward(true)
  gm:CalcBlindReward(true)
  gm:CalcBlindReward(true)
  self.TotalTests = self.TotalTests + 1
  if us:AssertEqual("OnBlindSettle_StillOneAfterCalcN", 1, callCount) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_LiveEvent_Test:RunAllTests()
  _SP.Logger.LogFormat("[Balatro_Info] ========== LiveEvent \229\141\149\229\133\131\230\181\139\232\175\149\229\188\128\229\167\139 ==========")
  self.TotalTests = 0
  self.PassedTests = 0
  self:Test_AutoEmit_ConstellationJoker_OnPlanetUsed()
  self:Test_NoEmit_WhenNoChange()
  self:Test_Override_Castle_TargetSuitChange()
  self:Test_Override_Marble_AddStoneCard()
  self:Test_OneTurnKill_MidRoundJokerSell()
  self:Test_GoldenJoker_OnBlindSettle_Silent()
  self:Test_GoldCard_MoneyChanged()
  self:Test_EndRound_SettleHandCardBuffsBeforeReturnCards()
  self:Test_FreezeBlindRewardContext_ConsumesPending()
  self:Test_GoldCardChainContinuous()
  self:Test_CrossRound_NoLeakage()
  self:Test_GoldCard_AffectsInterest()
  self:Test_OnBlindSettle_DoesNotAffectInterest()
  self:Test_CalcBlindReward_IsIdempotent()
  self:Test_CalcBlindReward_WithoutContext()
  self:Test_FreezeBlindRewardContext_CallsOnBlindSettleOnce()
  local passRate = self.TotalTests > 0 and self.PassedTests / self.TotalTests * 100 or 0
  _SP.Logger.LogFormat("[Balatro_Info] ========== LiveEvent \230\181\139\232\175\149\229\174\140\230\136\144 ==========\n\230\128\187\232\174\161: %d | \233\128\154\232\191\135: %d | \229\164\177\232\180\165: %d | \233\128\154\232\191\135\231\142\135: %.1f%%", self.TotalTests, self.PassedTests, self.TotalTests - self.PassedTests, passRate)
  return self.PassedTests == self.TotalTests
end

return _SP.LuaClass(lc_B_LiveEvent_Test)
