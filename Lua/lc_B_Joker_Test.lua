local lc_B_Joker_Test = _SP.LuaClass("lc_B_Joker_Test")
local eJoker = _SP.DataManager.DataEnumTypeConfig.EBalatroJokerType
local eHand = _SP.DataManager.DataEnumTypeConfig.EBalatroPorkerHand
local eSuit = _SP.DataManager.DataEnumTypeConfig.EBalatroPorkerSuit
local eBuff = _SP.DataManager.DataEnumTypeConfig.EBalatroPorkerBuff

function lc_B_Joker_Test:OnConstruct(UnitTestSubSys)
  self.TotalTests = 0
  self.PassedTests = 0
  self.UnitTestSubSystem = UnitTestSubSys
end

function lc_B_Joker_Test:MakeCtx(cards, allHandTypes, gm)
  if gm and gm.BuildScoringContext then
    return gm:BuildScoringContext(cards or {}, allHandTypes or {})
  end
  return {
    gameManager = gm,
    config = self.UnitTestSubSystem.ParentSubModule.SubModuleConfig,
    cards = cards or {},
    allHandTypes = allHandTypes or {}
  }
end

function lc_B_Joker_Test:Test_SuitJoker_ParamDriven()
  local cases = {
    {
      eJoker.GreedJoker,
      eSuit.Diamonds
    },
    {
      eJoker.LustJoker,
      eSuit.Hearts
    },
    {
      eJoker.WrathJoker,
      eSuit.Spades
    },
    {
      eJoker.GluttonyJoker,
      eSuit.Clubs
    }
  }
  local otherSuit = eSuit.Diamonds
  for _, c in ipairs(cases) do
    local jokerEnum, targetSuit = c[1], c[2]
    local joker = self.UnitTestSubSystem:CreateJoker(jokerEnum)
    local jokerName = _SP.FindValueKeyInTbl(eJoker, jokerEnum) or tostring(jokerEnum)
    local hit = self.UnitTestSubSystem:CreateCard(targetSuit, 7)
    local ctx = self:MakeCtx({hit}, {
      eHand.HighCard
    })
    ctx.card = hit
    local bonus = joker:OnCardMult(ctx)
    self.TotalTests = self.TotalTests + 1
    if self.UnitTestSubSystem:AssertEqual(jokerName .. "-\229\145\189\228\184\173+MultBonus", joker.MultBonus, bonus) then
      self.PassedTests = self.PassedTests + 1
    end
    local missMatch = targetSuit ~= eSuit.Clubs and eSuit.Clubs or eSuit.Hearts
    local miss = self.UnitTestSubSystem:CreateCard(missMatch, 5)
    ctx.card = miss
    local zero = joker:OnCardMult(ctx)
    self.TotalTests = self.TotalTests + 1
    if self.UnitTestSubSystem:AssertEqual(jokerName .. "-\233\157\158\231\155\174\230\160\135\232\138\177\232\137\178=0", 0, zero) then
      self.PassedTests = self.PassedTests + 1
    end
  end
end

function lc_B_Joker_Test:Test_HandMultJoker_ParamDriven()
  local cases = {
    {
      eJoker.JoyousJoker,
      eHand.Pair
    },
    {
      eJoker.EccentricJoker,
      eHand.ThreeOfAKind
    },
    {
      eJoker.LunaticJoker,
      eHand.TwoPair
    },
    {
      eJoker.WildJoker,
      eHand.Straight
    },
    {
      eJoker.ZanyJoker,
      eHand.Flush
    }
  }
  local cards = {
    self.UnitTestSubSystem:CreateCard(eSuit.Spades, 5)
  }
  for _, c in ipairs(cases) do
    local jokerEnum, targetHand = c[1], c[2]
    local joker = self.UnitTestSubSystem:CreateJoker(jokerEnum)
    local jokerName = _SP.FindValueKeyInTbl(eJoker, jokerEnum) or tostring(jokerEnum)
    local ctx = self:MakeCtx(cards, {targetHand})
    self.TotalTests = self.TotalTests + 1
    if self.UnitTestSubSystem:AssertEqual(jokerName .. "-\229\145\189\228\184\173+MultBonus", joker.MultBonus, joker:OnJokerMult(ctx)) then
      self.PassedTests = self.PassedTests + 1
    end
    ctx = self:MakeCtx(cards, {
      eHand.HighCard
    })
    self.TotalTests = self.TotalTests + 1
    if self.UnitTestSubSystem:AssertEqual(jokerName .. "-\233\157\158\231\155\174\230\160\135\231\137\140\229\158\139=0", 0, joker:OnJokerMult(ctx)) then
      self.PassedTests = self.PassedTests + 1
    end
  end
end

function lc_B_Joker_Test:Test_HandChipJoker_ParamDriven()
  local cases = {
    {
      eJoker.TreacherousJoker,
      eHand.Pair
    },
    {
      eJoker.CunningJoker,
      eHand.ThreeOfAKind
    },
    {
      eJoker.CleverJoker,
      eHand.TwoPair
    },
    {
      eJoker.InsidiousJoker,
      eHand.Straight
    },
    {
      eJoker.ShrewdJoker,
      eHand.Flush
    }
  }
  local cards = {
    self.UnitTestSubSystem:CreateCard(eSuit.Spades, 5)
  }
  for _, c in ipairs(cases) do
    local jokerEnum, targetHand = c[1], c[2]
    local joker = self.UnitTestSubSystem:CreateJoker(jokerEnum)
    local jokerName = _SP.FindValueKeyInTbl(eJoker, jokerEnum) or tostring(jokerEnum)
    local ctx = self:MakeCtx(cards, {targetHand})
    ctx.score = 100
    ctx.scoreDetails = {}
    local newScore, _ = joker:OnAfterScore(ctx)
    self.TotalTests = self.TotalTests + 1
    if self.UnitTestSubSystem:AssertEqual(jokerName .. "-\229\145\189\228\184\173score+=ChipsBonus", 100 + joker.ChipsBonus, newScore) then
      self.PassedTests = self.PassedTests + 1
    end
    ctx = self:MakeCtx(cards, {
      eHand.HighCard
    })
    ctx.score = 100
    ctx.scoreDetails = {}
    local sameScore, _ = joker:OnAfterScore(ctx)
    self.TotalTests = self.TotalTests + 1
    if self.UnitTestSubSystem:AssertEqual(jokerName .. "-\233\157\158\231\155\174\230\160\135\231\137\140\229\158\139score\228\184\141\229\143\152", 100, sameScore) then
      self.PassedTests = self.PassedTests + 1
    end
  end
end

function lc_B_Joker_Test:Test_MysticSummit_Trigger()
  local joker = self.UnitTestSubSystem:CreateJoker(eJoker.MysticSummit)
  local gm = self.UnitTestSubSystem:CreateGameManager()
  gm.DiscardsRemaining = 0
  local ctx = self:MakeCtx({}, {
    eHand.Pair
  }, gm)
  local bonus = joker:OnJokerMult(ctx)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertTrue("MysticSummit-\229\188\131\231\137\1400\230\151\182\232\167\166\229\143\145", bonus > 0) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_Joker_Test:Test_MysticSummit_NoTrigger()
  local joker = self.UnitTestSubSystem:CreateJoker(eJoker.MysticSummit)
  local gm = self.UnitTestSubSystem:CreateGameManager()
  gm.DiscardsRemaining = 1
  local ctx = self:MakeCtx({}, {
    eHand.Pair
  }, gm)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("MysticSummit-\229\188\131\231\137\140>0\228\184\141\232\167\166\229\143\145", 0, joker:OnJokerMult(ctx)) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_Joker_Test:Test_AcrobatJoker_Trigger()
  local joker = self.UnitTestSubSystem:CreateJoker(eJoker.Acrobat)
  local gm = self.UnitTestSubSystem:CreateGameManager()
  gm.HandsRemaining = 1
  local ctx = self:MakeCtx({}, {
    eHand.Pair
  }, gm)
  local mul = joker:OnJokerMultMul(ctx)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertTrue("Acrobat-\230\156\128\229\144\142\228\184\128\230\137\139\232\167\166\229\143\145", mul > 1.0) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_Joker_Test:Test_AcrobatJoker_NoTrigger()
  local joker = self.UnitTestSubSystem:CreateJoker(eJoker.Acrobat)
  local gm = self.UnitTestSubSystem:CreateGameManager()
  gm.HandsRemaining = 2
  local ctx = self:MakeCtx({}, {
    eHand.Pair
  }, gm)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertNearEqual("Acrobat-\233\157\158\230\156\128\229\144\142\228\184\128\230\137\139=1.0", 1.0, joker:OnJokerMultMul(ctx)) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_Joker_Test:Test_EvenStevenJoker()
  local joker = self.UnitTestSubSystem:CreateJoker(eJoker.EvenSteven)
  if not joker.TriggerNumbers or 0 == #joker.TriggerNumbers then
    _SP.Logger.Log("[EvenSteven] TriggerNumbers \228\184\186\231\169\186\239\188\136Param \229\141\149\229\128\188\239\188\137\239\188\140\232\183\179\232\191\135\233\128\144\231\130\185\230\149\176\230\181\139\232\175\149")
    return
  end
  local ctx = self:MakeCtx({}, {
    eHand.HighCard
  })
  ctx.card = self.UnitTestSubSystem:CreateCard(eSuit.Spades, joker.TriggerNumbers[1])
  local bonus = joker:OnCardMult(ctx)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertTrue("EvenSteven-TriggerNumbers[1]\229\145\189\228\184\173+bonus", bonus > 0) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_Joker_Test:Test_EvenStevenJoker_NoMatch()
  local joker = self.UnitTestSubSystem:CreateJoker(eJoker.EvenSteven)
  local trigSet = {}
  for _, n in ipairs(joker.TriggerNumbers or {}) do
    trigSet[n] = true
  end
  local missNum
  for n = 1, 13 do
    if not trigSet[n] then
      missNum = n
      break
    end
  end
  if not missNum then
    return
  end
  local ctx = self:MakeCtx({}, {
    eHand.HighCard
  })
  ctx.card = self.UnitTestSubSystem:CreateCard(eSuit.Spades, missNum)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("EvenSteven-\233\157\158\232\167\166\229\143\145\231\130\185\230\149\176=0", 0, joker:OnCardMult(ctx)) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_Joker_Test:Test_OddToddJoker()
  local joker = self.UnitTestSubSystem:CreateJoker(eJoker.OddTodd)
  local ctx = self:MakeCtx({}, {
    eHand.HighCard
  })
  ctx.currentChips = 0
  local hitCount = 0
  for _, n in ipairs(joker.TriggerNumbers or {}) do
    ctx.card = self.UnitTestSubSystem:CreateCard(eSuit.Spades, n)
    if joker:OnCardChips(ctx) > 0 then
      hitCount = hitCount + 1
    end
  end
  local expected = #(joker.TriggerNumbers or {})
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("OddTodd-TriggerNumbers\229\133\168\233\131\168\229\145\189\228\184\173", expected, hitCount) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_Joker_Test:Test_OddToddJoker_NoMatch()
  local joker = self.UnitTestSubSystem:CreateJoker(eJoker.OddTodd)
  local trigSet = {}
  for _, n in ipairs(joker.TriggerNumbers or {}) do
    trigSet[n] = true
  end
  local missNum
  for n = 1, 13 do
    if not trigSet[n] then
      missNum = n
      break
    end
  end
  if not missNum then
    return
  end
  local ctx = self:MakeCtx({}, {
    eHand.HighCard
  })
  ctx.currentChips = 10
  ctx.card = self.UnitTestSubSystem:CreateCard(eSuit.Spades, missNum)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("OddTodd-\233\157\158\232\167\166\229\143\145\231\130\185\230\149\176\228\184\141\229\138\160chips", 10, joker:OnCardChips(ctx)) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_Joker_Test:Test_FibonacciJoker()
  local joker = self.UnitTestSubSystem:CreateJoker(eJoker.Fibonacci)
  local ctx = self:MakeCtx({}, {
    eHand.HighCard
  })
  local hitCount = 0
  for _, n in ipairs(joker.TriggerNumbers or {}) do
    ctx.card = self.UnitTestSubSystem:CreateCard(eSuit.Clubs, n)
    if joker:OnCardMult(ctx) > 0 then
      hitCount = hitCount + 1
    end
  end
  local expected = #(joker.TriggerNumbers or {})
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("Fibonacci-\230\137\128\230\156\137TriggerNumbers\229\157\135\229\145\189\228\184\173", expected, hitCount) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_Joker_Test:Test_FailedStandUpJoker_GetRetrigger()
  local joker = self.UnitTestSubSystem:CreateJoker(eJoker.FailedStandUp)
  local trigNums = joker.TriggerNumbers or {}
  if #trigNums > 0 then
    local card = self.UnitTestSubSystem:CreateCard(eSuit.Spades, trigNums[1])
    self.TotalTests = self.TotalTests + 1
    if self.UnitTestSubSystem:AssertEqual("FailedStandUp-TriggerNumbers[1]\232\167\166\229\143\145", joker.RetriggerCount, joker:GetCardRetriggerCount(card)) then
      self.PassedTests = self.PassedTests + 1
    end
  end
  local trigSet = {}
  for _, n in ipairs(trigNums) do
    trigSet[n] = true
  end
  local missNum
  for n = 1, 13 do
    if not trigSet[n] then
      missNum = n
      break
    end
  end
  if missNum then
    local card = self.UnitTestSubSystem:CreateCard(eSuit.Spades, missNum)
    self.TotalTests = self.TotalTests + 1
    if self.UnitTestSubSystem:AssertEqual("FailedStandUp-\233\157\158\232\167\166\229\143\145\231\130\185\230\149\176=0", 0, joker:GetCardRetriggerCount(card)) then
      self.PassedTests = self.PassedTests + 1
    end
  end
end

function lc_B_Joker_Test:Test_ComedyAndTragedyJoker_GetRetrigger()
  local joker = self.UnitTestSubSystem:CreateJoker(eJoker.ComedyAndTragedy)
  local trigNums = joker.TriggerNumbers or {}
  if #trigNums > 0 then
    local card = self.UnitTestSubSystem:CreateCard(eSuit.Hearts, trigNums[1])
    self.TotalTests = self.TotalTests + 1
    if self.UnitTestSubSystem:AssertEqual("ComedyAndTragedy-TriggerNumbers[1]\232\167\166\229\143\145", joker.RetriggerCount, joker:GetCardRetriggerCount(card)) then
      self.PassedTests = self.PassedTests + 1
    end
  end
  local trigSet = {}
  for _, n in ipairs(trigNums) do
    trigSet[n] = true
  end
  local missNum
  for n = 1, 13 do
    if not trigSet[n] then
      missNum = n
      break
    end
  end
  if missNum then
    local card = self.UnitTestSubSystem:CreateCard(eSuit.Hearts, missNum)
    self.TotalTests = self.TotalTests + 1
    if self.UnitTestSubSystem:AssertEqual("ComedyAndTragedy-\233\157\158\232\167\166\229\143\145\231\130\185\230\149\176=0", 0, joker:GetCardRetriggerCount(card)) then
      self.PassedTests = self.PassedTests + 1
    end
  end
end

function lc_B_Joker_Test:Test_FailedStandUpJoker_ScoreRetrigger()
  local joker = self.UnitTestSubSystem:CreateJoker(eJoker.FailedStandUp)
  local trigNums = joker.TriggerNumbers or {}
  if 0 == #trigNums then
    return
  end
  local trigNum = trigNums[1]
  local cards = {
    self.UnitTestSubSystem:CreateCard(eSuit.Spades, trigNum),
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, trigNum)
  }
  local handLevels = self.UnitTestSubSystem:DefaultHandLevels()
  local scoreWith = self.UnitTestSubSystem:Calculate(cards, {joker}, handLevels)
  local jokerBare = self.UnitTestSubSystem:CreateJoker(eJoker.FailedStandUp)
  jokerBare.RetriggerCount = 0
  local scoreWithout = self.UnitTestSubSystem:Calculate(cards, {jokerBare}, handLevels)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertTrue("FailedStandUp-\233\135\141\232\167\166\229\143\145\228\189\191\229\190\151\229\136\134\229\162\158\229\138\160", scoreWith >= scoreWithout) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_Joker_Test:Test_ComedyAndTragedyJoker_ScoreRetrigger()
  local eJoker2 = eJoker
  local cards = {
    self.UnitTestSubSystem:CreateCard(eSuit.Spades, 11),
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 11)
  }
  local jokers = {
    self.UnitTestSubSystem:CreateJoker(eJoker2.ComedyAndTragedy)
  }
  local score = self.UnitTestSubSystem:Calculate(cards, jokers, self.UnitTestSubSystem:DefaultHandLevels())
  local baseChips, baseMult = self.UnitTestSubSystem:GetHandBase(eHand.Pair)
  local expected = (baseChips + 20 + 20) * baseMult
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("ComedyAndTragedy-\229\175\185\229\173\144J,J\230\175\143\229\188\160\232\167\166\229\143\1452\230\172\161", expected, score) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_Joker_Test:Test_Sell_SalePrice_Odd()
  local gm = self.UnitTestSubSystem:CreateGameManager()
  gm:AddJoker(eJoker.GreedJoker)
  local joker = gm.JokerSlots[#gm.JokerSlots]
  local salePrice = joker.SalePrice
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertTrue("Sell-SalePrice>0", salePrice > 0) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_Joker_Test:Test_Sell_ViaGameManager()
  local gm = self.UnitTestSubSystem:CreateGameManager()
  gm:AddJoker(eJoker.GreedJoker)
  local initialMoney = gm.CurrentMoney
  local salePrice = gm.JokerSlots[#gm.JokerSlots].SalePrice
  gm:SellJoker(#gm.JokerSlots)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("Sell-\229\141\150\229\135\186\229\144\142\233\135\145\233\146\177\229\162\158\229\138\160", initialMoney + salePrice, gm.CurrentMoney) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_Joker_Test:Test_TribeJoker()
  local joker = self.UnitTestSubSystem:CreateJoker(eJoker.Tribe)
  local targetHand = joker.TargetHandType
  if 0 == targetHand then
    self.TotalTests = self.TotalTests + 1
    if self.UnitTestSubSystem:AssertTrue("TribeJoker-MultValue\229\173\151\230\174\181\229\173\152\229\156\168", joker.MultValue ~= nil) then
      self.PassedTests = self.PassedTests + 1
    end
    return
  end
  local ctx = self:MakeCtx({}, {targetHand})
  local mul = joker:OnJokerMultMul(ctx)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertNearEqual("TribeJoker-\229\145\189\228\184\173\231\155\174\230\160\135\231\137\140\229\158\139MultValue", joker.MultValue, mul) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_Joker_Test:Test_StoneJoker()
  local gm = self.UnitTestSubSystem:CreateGameManager()
  gm:AddPokerToDeck(nil, 0, eBuff.StoneCard)
  gm:AddPokerToDeck(nil, 0, eBuff.StoneCard)
  gm:AddJoker(eJoker.StoneJoker)
  local joker = gm.JokerSlots[#gm.JokerSlots]
  local ctx = self:MakeCtx({}, {}, gm)
  ctx.score = 100
  ctx.scoreDetails = {}
  local newScore, _ = joker:OnAfterScore(ctx)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertTrue("StoneJoker-\231\159\179\229\164\180\231\137\140\229\162\158\229\138\160chips", newScore > 100) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_Joker_Test:Test_SteelJoker()
  local joker = self.UnitTestSubSystem:CreateJoker(eJoker.SteelJoker)
  joker.BuffTypeSet = {
    [eBuff.SteelCard] = true
  }
  joker.TriggerCount = 2
  joker.MultPerCard = 0.2
  local gm = {
    DeckCards = {
      self.UnitTestSubSystem:CreateCard(eSuit.Spades, 5)
    },
    HandCards = {
      self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 7),
      self.UnitTestSubSystem:CreateCard(eSuit.Clubs, 8)
    },
    PlayedCards = {
      self.UnitTestSubSystem:CreateCard(eSuit.Diamonds, 9)
    },
    DiscardPile = {
      self.UnitTestSubSystem:CreateCard(eSuit.Spades, 10),
      self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 11)
    }
  }
  gm.DeckCards[1]:ApplyBuff(eBuff.SteelCard)
  gm.HandCards[1]:ApplyBuff(eBuff.SteelCard)
  gm.HandCards[2]:ApplyBuff(eBuff.SteelCard)
  gm.PlayedCards[1]:ApplyBuff(eBuff.SteelCard)
  gm.DiscardPile[1]:ApplyBuff(eBuff.SteelCard)
  gm.DiscardPile[2]:ApplyBuff(eBuff.BonusCard)
  local ctx = self:MakeCtx({}, {}, gm)
  local mul = joker:OnJokerMultMul(ctx)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertNearEqual("SteelJoker-\229\155\155\229\174\185\229\153\168\231\180\175\232\174\1615\229\188\160\231\155\174\230\160\135\229\138\159\232\131\189\231\137\140=1.4", 1.4, mul) then
    self.PassedTests = self.PassedTests + 1
  end
  joker.BuffTypeSet = {
    [eBuff.SteelCard] = true,
    [eBuff.BonusCard] = true
  }
  mul = joker:OnJokerMultMul(ctx)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertNearEqual("SteelJoker-\229\164\154buff\231\177\187\229\158\139\229\185\182\233\155\1346\229\188\160=1.6", 1.6, mul) then
    self.PassedTests = self.PassedTests + 1
  end
  joker.BuffTypeSet = {
    [eBuff.SteelCard] = true
  }
  joker.TriggerCount = 10
  mul = joker:OnJokerMultMul(ctx)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertNearEqual("SteelJoker-count\228\184\141\232\182\179\232\167\166\229\143\145\230\149\176=1.0", 1.0, mul) then
    self.PassedTests = self.PassedTests + 1
  end
  joker.TriggerCount = 0
  mul = joker:OnJokerMultMul(ctx)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertNearEqual("SteelJoker-TriggerCount\228\184\1860=1.0", 1.0, mul) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_Joker_Test:Test_RefreshStronger1Joker()
  local joker = self.UnitTestSubSystem:CreateJoker(eJoker.RefreshStronger1)
  joker.RefreshInterval = 2
  joker.ChipsGrowth = 10
  joker.Chips = 0
  joker.MultGrowth = 3
  joker.Mult = 0
  joker.SavedRefreshCount = 4
  local gm = {ShopRefreshCount = 5}
  joker:OnRoundEnd(gm)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("RefreshStronger1-BlindEnd\231\180\175\232\174\161\229\136\183\230\150\176\230\172\161\230\149\176", 9, joker.SavedRefreshCount) and self.UnitTestSubSystem:AssertEqual("RefreshStronger1-\228\184\141\228\191\174\230\148\185GM\229\136\183\230\150\176\230\172\161\230\149\176", 5, gm.ShopRefreshCount) then
    self.PassedTests = self.PassedTests + 1
  end
  gm.ShopRefreshCount = 3
  local ctx = self:MakeCtx({}, {}, gm)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("RefreshStronger1-\231\180\175\232\174\161\230\172\161\230\149\176\231\173\185\231\160\129\230\180\190\231\148\159", 60, joker:OnJokerChips(ctx)) and self.UnitTestSubSystem:AssertEqual("RefreshStronger1-\231\180\175\232\174\161\230\172\161\230\149\176\229\128\141\231\142\135\230\180\190\231\148\159", 18, joker:OnJokerMult(ctx)) then
    self.PassedTests = self.PassedTests + 1
  end
  local tipEntries = joker:_BuildTipDescEntries(gm, {
    Chips = 1,
    Mult = 2,
    MultMultiplier = 3,
    Money = 4
  })
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("RefreshStronger1-Tip\231\173\185\231\160\129\229\144\140\230\186\144", "60", tipEntries[1].value) and self.UnitTestSubSystem:AssertEqual("RefreshStronger1-Tip\229\128\141\231\142\135\229\144\140\230\186\144", "18", tipEntries[2].value) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_Joker_Test:Test_RefreshStronger2Joker()
  local joker = self.UnitTestSubSystem:CreateJoker(eJoker.RefreshStronger2)
  joker.RefreshInterval = 2
  joker.ChipsGrowth = 10
  joker.Chips = 0
  joker.MultGrowthMul = 0.2
  joker.MultMultiplier = 1.0
  joker.SavedRefreshCount = 4
  local gm = {ShopRefreshCount = 5}
  joker:OnRoundEnd(gm)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("RefreshStronger2-BlindEnd\231\180\175\232\174\161\229\136\183\230\150\176\230\172\161\230\149\176", 9, joker.SavedRefreshCount) and self.UnitTestSubSystem:AssertEqual("RefreshStronger2-\228\184\141\228\191\174\230\148\185GM\229\136\183\230\150\176\230\172\161\230\149\176", 5, gm.ShopRefreshCount) then
    self.PassedTests = self.PassedTests + 1
  end
  gm.ShopRefreshCount = 3
  local ctx = self:MakeCtx({}, {}, gm)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("RefreshStronger2-\231\180\175\232\174\161\230\172\161\230\149\176\231\173\185\231\160\129\230\180\190\231\148\159", 60, joker:OnJokerChips(ctx)) and self.UnitTestSubSystem:AssertNearEqual("RefreshStronger2-\231\180\175\232\174\161\230\172\161\230\149\176\229\128\141\231\142\135\230\180\190\231\148\159", 2.2, joker:OnJokerMultMul(ctx)) then
    self.PassedTests = self.PassedTests + 1
  end
  local tipEntries = joker:_BuildTipDescEntries(gm, {
    Chips = 1,
    Mult = 2,
    MultMultiplier = 3,
    Money = 4
  })
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("RefreshStronger2-Tip\231\173\185\231\160\129\229\144\140\230\186\144", "60", tipEntries[1].value) and self.UnitTestSubSystem:AssertEqual("RefreshStronger2-Tip\229\128\141\231\142\135\229\144\140\230\186\144", "x2.2", tipEntries[2].value) then
    self.PassedTests = self.PassedTests + 1
  end
end

local function _makeKvList(joker)
  return joker:SerializeCustomState() or {}
end

function lc_B_Joker_Test:_RestoreJoker(jokerEnum, kvList)
  local restored = self.UnitTestSubSystem:CreateJoker(jokerEnum)
  if kvList and #kvList > 0 then
    restored:DeserializeCustomState(kvList)
  end
  return restored
end

function lc_B_Joker_Test:Test_Snapshot_VampireJoker()
  local joker = self.UnitTestSubSystem:CreateJoker(eJoker.Vampire)
  local cards = {
    self.UnitTestSubSystem:CreateCard(eSuit.Spades, 5),
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 7)
  }
  cards[1]:ApplyBuff(eBuff.MultCard)
  cards[2]:ApplyBuff(eBuff.BonusCard)
  joker:OnBeforeScore(cards)
  local expectedMult = joker.MultMultiplier
  local expectedCount = joker.EnhancedCardCount
  local kvList = _makeKvList(joker)
  local restored = self:_RestoreJoker(eJoker.Vampire, kvList)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertNearEqual("Snapshot-Vampire.MultMultiplier", expectedMult, restored.MultMultiplier) and self.UnitTestSubSystem:AssertEqual("Snapshot-Vampire.EnhancedCardCount", expectedCount, restored.EnhancedCardCount) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_Joker_Test:Test_Snapshot_VampireJoker_NoBuff()
  local joker = self.UnitTestSubSystem:CreateJoker(eJoker.Vampire)
  local cards = {
    self.UnitTestSubSystem:CreateCard(eSuit.Spades, 5)
  }
  joker:OnBeforeScore(cards)
  local initMult = joker.Params[3] or 1.0
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertNearEqual("Vampire-\230\151\160buff\228\184\141\231\180\175\231\167\175", initMult, joker.MultMultiplier) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_Joker_Test:Test_Snapshot_CastleJoker()
  local joker = self.UnitTestSubSystem:CreateJoker(eJoker.Castle)
  if 0 == joker.GrowthChips then
    return
  end
  local gm = self.UnitTestSubSystem:CreateGameManager()
  local required = math.max(1, joker.DiscardCountRequired)
  local discarded = {}
  for _ = 1, required do
    table.insert(discarded, self.UnitTestSubSystem:CreateCard(joker.TargetSuit, 5))
  end
  joker:OnDiscard(discarded, gm)
  local expectedChips = joker.Chips
  local kvList = _makeKvList(joker)
  local restored = self:_RestoreJoker(eJoker.Castle, kvList)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("Snapshot-Castle.TargetSuit", joker.TargetSuit, restored.TargetSuit) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_Joker_Test:Test_Snapshot_YorickJoker()
  local joker = self.UnitTestSubSystem:CreateJoker(eJoker.Yorick)
  if 0 == joker.GrowthMult then
    return
  end
  local gm = self.UnitTestSubSystem:CreateGameManager()
  local discarded = {}
  for _ = 1, joker.DiscardThreshold do
    table.insert(discarded, self.UnitTestSubSystem:CreateCard(eSuit.Spades, 3))
  end
  joker:OnDiscard(discarded, gm)
  local expectedMult = joker.MultMultiplier
  local expectedTotal = joker.TotalDiscarded
  local kvList = _makeKvList(joker)
  local restored = self:_RestoreJoker(eJoker.Yorick, kvList)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertNearEqual("Snapshot-Yorick.MultMultiplier", expectedMult, restored.MultMultiplier) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_Joker_Test:Test_Snapshot_HandGrowJoker()
  local joker = self.UnitTestSubSystem:CreateJoker(eJoker.HandGrow)
  if 0 == joker.GrowthMult or 0 == joker.TargetHandType then
    return
  end
  local cards = {
    self.UnitTestSubSystem:CreateCard(eSuit.Spades, 5)
  }
  local ctx = self:MakeCtx(cards, {
    joker.TargetHandType
  })
  joker:OnBeforeScore(cards)
  joker:OnJokerMult(ctx)
  local expectedMult = joker.Mult
  local kvList = _makeKvList(joker)
  local restored = self:_RestoreJoker(eJoker.HandGrow, kvList)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertNearEqual("Snapshot-HandGrow.Mult", expectedMult, restored.Mult) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_Joker_Test:Test_Snapshot_KingJoker()
  local joker = self.UnitTestSubSystem:CreateJoker(eJoker.King)
  if not joker then
    return
  end
  local gm = self.UnitTestSubSystem:CreateGameManager()
  local discarded = {}
  for _ = 1, math.max(1, joker.TriggerCount) do
    table.insert(discarded, self.UnitTestSubSystem:CreateCard(eSuit.Spades, 13))
  end
  joker:OnDiscard(discarded, gm)
  local expectedChips = joker.Chips
  local kvList = _makeKvList(joker)
  local restored = self:_RestoreJoker(eJoker.King, kvList)
  if not restored then
    return
  end
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("Snapshot-King.Chips", expectedChips, restored.Chips) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_Joker_Test:Test_Snapshot_DiscordGrowJoker()
  local joker = self.UnitTestSubSystem:CreateJoker(eJoker.DiscordGrow)
  if not joker then
    return
  end
  if 0 == joker.GrowthMult then
    return
  end
  local gm = self.UnitTestSubSystem:CreateGameManager()
  gm.DiscardsRemaining = joker.MinDiscards
  joker:OnRoundEnd(gm)
  local expectedMult = joker.MultMultiplier
  local kvList = _makeKvList(joker)
  local restored = self:_RestoreJoker(eJoker.DiscordGrow, kvList)
  if not restored then
    return
  end
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertNearEqual("Snapshot-DiscordGrow.MultMultiplier", expectedMult, restored.MultMultiplier) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_Joker_Test:Test_Snapshot_RefreshStronger1Joker()
  local joker = self.UnitTestSubSystem:CreateJoker(eJoker.RefreshStronger1)
  joker.SavedRefreshCount = 9
  local kvList = _makeKvList(joker)
  local restored = self:_RestoreJoker(eJoker.RefreshStronger1, kvList)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("Snapshot-RefreshStronger1.SavedRefreshCount", 9, restored.SavedRefreshCount) then
    self.PassedTests = self.PassedTests + 1
  end
  restored:DeserializeCustomState({})
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("Snapshot-RefreshStronger1.\230\151\167\229\191\171\231\133\167\233\187\152\232\174\1640", 0, restored.SavedRefreshCount) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_Joker_Test:Test_Snapshot_RefreshStronger2Joker()
  local joker = self.UnitTestSubSystem:CreateJoker(eJoker.RefreshStronger2)
  joker.SavedRefreshCount = 9
  local kvList = _makeKvList(joker)
  local restored = self:_RestoreJoker(eJoker.RefreshStronger2, kvList)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("Snapshot-RefreshStronger2.SavedRefreshCount", 9, restored.SavedRefreshCount) then
    self.PassedTests = self.PassedTests + 1
  end
  restored:DeserializeCustomState({})
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("Snapshot-RefreshStronger2.\230\151\167\229\191\171\231\133\167\233\187\152\232\174\1640", 0, restored.SavedRefreshCount) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_Joker_Test:Test_AbstractJoker()
  local gm = self.UnitTestSubSystem:CreateGameManager()
  gm:AddJoker(eJoker.AbstractJoker)
  local joker = gm.JokerSlots[#gm.JokerSlots]
  local ctx = self:MakeCtx({}, {
    eHand.Pair
  }, gm)
  local bonus = joker:OnJokerMult(ctx)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertTrue("AbstractJoker-\230\167\189\228\189\141\230\149\176\229\189\177\229\147\141\229\128\141\231\142\135", bonus > 0) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_Joker_Test:Test_HorrorFaceJoker()
  local joker = self.UnitTestSubSystem:CreateJoker(eJoker.HorrorFace)
  local faceCard = self.UnitTestSubSystem:CreateCard(eSuit.Spades, 13)
  local ctx = self:MakeCtx({faceCard}, {
    eHand.HighCard
  })
  ctx.card = faceCard
  ctx.currentChips = 10
  local newChips = joker:OnCardChips(ctx)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("HorrorFace-\228\186\186\229\164\180\231\137\140+ChipsBonus", 10 + joker.ChipsBonus, newChips) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_Joker_Test:Test_PhotographJoker()
  local joker = self.UnitTestSubSystem:CreateJoker(eJoker.Photograph)
  local f1 = self.UnitTestSubSystem:CreateCard(eSuit.Spades, 13)
  local f2 = self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 12)
  local ctx = self:MakeCtx({f1, f2}, {
    eHand.Pair
  })
  joker:OnBeforeScore({f1, f2})
  ctx.card = f1
  local mul1 = joker:OnCardMultMul(ctx)
  ctx.card = f2
  local mul2 = joker:OnCardMultMul(ctx)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertTrue("Photograph-\231\172\1721\229\188\160\228\186\186\229\164\180\231\137\140\232\167\166\229\143\145", mul1 > 1.0) and self.UnitTestSubSystem:AssertNearEqual("Photograph-\231\172\1722\229\188\160\228\186\186\229\164\180\231\137\140\228\184\141\232\167\166\229\143\145", 1.0, mul2) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_Joker_Test:Test_JugglerJoker()
  local joker = self.UnitTestSubSystem:CreateJoker(eJoker.Juggler)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertTrue("Juggler-\230\137\139\231\137\140\228\184\138\233\153\144\228\191\174\233\165\176\231\172\166>0", joker:GetHandLimitModifier() > 0) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_Joker_Test:Test_DrunkardJoker()
  local joker = self.UnitTestSubSystem:CreateJoker(eJoker.Drunkard)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertTrue("Drunkard-\229\188\131\231\137\140\228\191\174\233\165\176\231\172\166>0", joker:GetDiscardsPerRoundModifier() > 0) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_Joker_Test:RunAllTests()
  _SP.Logger.LogFormat("[Balatro_Info] ========== \229\176\143\228\184\145\231\179\187\231\187\159\229\141\149\229\133\131\230\181\139\232\175\149\229\188\128\229\167\139 ==========")
  self:Test_SuitJoker_ParamDriven()
  self:Test_HandMultJoker_ParamDriven()
  self:Test_HandChipJoker_ParamDriven()
  self:Test_MysticSummit_Trigger()
  self:Test_MysticSummit_NoTrigger()
  self:Test_AcrobatJoker_Trigger()
  self:Test_AcrobatJoker_NoTrigger()
  self:Test_EvenStevenJoker()
  self:Test_EvenStevenJoker_NoMatch()
  self:Test_OddToddJoker()
  self:Test_OddToddJoker_NoMatch()
  self:Test_FibonacciJoker()
  self:Test_FailedStandUpJoker_GetRetrigger()
  self:Test_ComedyAndTragedyJoker_GetRetrigger()
  self:Test_FailedStandUpJoker_ScoreRetrigger()
  self:Test_ComedyAndTragedyJoker_ScoreRetrigger()
  self:Test_Sell_SalePrice_Odd()
  self:Test_Sell_ViaGameManager()
  self:Test_TribeJoker()
  self:Test_StoneJoker()
  self:Test_SteelJoker()
  self:Test_RefreshStronger1Joker()
  self:Test_RefreshStronger2Joker()
  self:Test_AbstractJoker()
  self:Test_HorrorFaceJoker()
  self:Test_PhotographJoker()
  self:Test_JugglerJoker()
  self:Test_DrunkardJoker()
  self:Test_Snapshot_VampireJoker()
  self:Test_Snapshot_VampireJoker_NoBuff()
  self:Test_Snapshot_CastleJoker()
  self:Test_Snapshot_YorickJoker()
  self:Test_Snapshot_HandGrowJoker()
  self:Test_Snapshot_KingJoker()
  self:Test_Snapshot_DiscordGrowJoker()
  self:Test_Snapshot_RefreshStronger1Joker()
  self:Test_Snapshot_RefreshStronger2Joker()
  local passRate = self.PassedTests / self.TotalTests * 100
  _SP.Logger.LogFormat("[Balatro_Info] ========== \230\181\139\232\175\149\229\174\140\230\136\144 ==========\n\230\128\187\232\174\161: %d | \233\128\154\232\191\135: %d | \229\164\177\232\180\165: %d | \233\128\154\232\191\135\231\142\135: %.1f%%", self.TotalTests, self.PassedTests, self.TotalTests - self.PassedTests, passRate)
  return self.PassedTests == self.TotalTests
end

return lc_B_Joker_Test
