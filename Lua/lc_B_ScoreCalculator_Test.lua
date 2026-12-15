local lc_B_ScoreCalculator_Test = _SP.LuaClass("lc_B_ScoreCalculator_Test")
local eHand = _SP.DataManager.DataEnumTypeConfig.EBalatroPorkerHand
local eSuit = _SP.DataManager.DataEnumTypeConfig.EBalatroPorkerSuit
local eBuff = _SP.DataManager.DataEnumTypeConfig.EBalatroPorkerBuff
local eJoker = _SP.DataManager.DataEnumTypeConfig.EBalatroJokerType

function lc_B_ScoreCalculator_Test:OnConstruct(UnitTestSubSys)
  local SubModuleConfig = UnitTestSubSys.ParentSubModule.SubModuleConfig
  self.TotalTests = 0
  self.PassedTests = 0
  self.UnitTestSubSystem = UnitTestSubSys
  self.HandLevels = {}
  for i = 1, 12 do
    self.HandLevels[i] = 1
  end
end

function lc_B_ScoreCalculator_Test:Test_BasicPairScore()
  local cards = {
    self.UnitTestSubSystem:CreateCard(eSuit.Spades, 5),
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 5)
  }
  local score = self.UnitTestSubSystem:Calculate(cards, {}, self.HandLevels)
  local baseChips, baseMult = self.UnitTestSubSystem:GetHandBase(eHand.Pair)
  local expected = (baseChips + 5 + 5) * baseMult
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("\229\159\186\231\161\128\229\175\185\229\173\144\232\174\161\229\136\134", expected, score) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_ScoreCalculator_Test:Test_ThreeOfAKindScore()
  local cards = {
    self.UnitTestSubSystem:CreateCard(eSuit.Spades, 10),
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 10),
    self.UnitTestSubSystem:CreateCard(eSuit.Diamonds, 10)
  }
  local score = self.UnitTestSubSystem:Calculate(cards, {}, self.HandLevels)
  local baseChips, baseMult = self.UnitTestSubSystem:GetHandBase(eHand.ThreeOfAKind)
  local expected = (baseChips + 10 + 10 + 10) * baseMult
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("\228\184\137\230\157\161\232\174\161\229\136\134", expected, score) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_ScoreCalculator_Test:Test_StraightFlushScore()
  local cards = {
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 5),
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 6),
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 7),
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 8),
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 9)
  }
  local score = self.UnitTestSubSystem:Calculate(cards, {}, self.HandLevels)
  local baseChips, baseMult = self.UnitTestSubSystem:GetHandBase(eHand.StraightFlush)
  local expected = (baseChips + 5 + 6 + 7 + 8 + 9) * baseMult
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("\229\144\140\232\138\177\233\161\186\232\174\161\229\136\134", expected, score) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_ScoreCalculator_Test:Test_BonusCardEnhancement()
  local cards = {
    self.UnitTestSubSystem:CreateCard(eSuit.Spades, 5, eBuff.BonusCard),
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 5)
  }
  local score = self.UnitTestSubSystem:Calculate(cards, {}, self.HandLevels)
  local baseChips, baseMult = self.UnitTestSubSystem:GetHandBase(eHand.Pair)
  local bonusCardChips = self.UnitTestSubSystem:GetBuffValues()
  local expected = (baseChips + 5 + bonusCardChips + 5) * baseMult
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("\229\165\150\229\138\177\231\137\140\229\162\158\229\188\186\232\174\161\229\136\134", expected, score) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_ScoreCalculator_Test:Test_MultCardEnhancement()
  local cards = {
    self.UnitTestSubSystem:CreateCard(eSuit.Spades, 7, eBuff.MultCard),
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 7)
  }
  local score = self.UnitTestSubSystem:Calculate(cards, {}, self.HandLevels)
  local baseChips, baseMult = self.UnitTestSubSystem:GetHandBase(eHand.Pair)
  local _, multCardBonus = self.UnitTestSubSystem:GetBuffValues()
  local expected = (baseChips + 7 + 7) * (baseMult + multCardBonus)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("\229\128\141\231\142\135\231\137\140\229\162\158\229\188\186\232\174\161\229\136\134", expected, score) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_ScoreCalculator_Test:Test_GlassCardEnhancement()
  local cards = {
    self.UnitTestSubSystem:CreateCard(eSuit.Spades, 8, eBuff.GlassCard),
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 8)
  }
  local score = self.UnitTestSubSystem:Calculate(cards, {}, self.HandLevels)
  local baseChips, baseMult = self.UnitTestSubSystem:GetHandBase(eHand.Pair)
  local _, _, glassMultiplier = self.UnitTestSubSystem:GetBuffValues()
  local expected = math.floor((baseChips + 8 + 8) * baseMult * glassMultiplier)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("\231\142\187\231\146\131\231\137\140\229\162\158\229\188\186\232\174\161\229\136\134", expected, score) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_ScoreCalculator_Test:Test_HandLevelUpgrade()
  local cards = {
    self.UnitTestSubSystem:CreateCard(eSuit.Spades, 5),
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 5)
  }
  local handLevels = {}
  for i = 1, 12 do
    handLevels[i] = 1
  end
  handLevels[eHand.Pair] = 3
  local score = self.UnitTestSubSystem:Calculate(cards, {}, handLevels)
  local baseChips, baseMult = self.UnitTestSubSystem:GetHandBase(eHand.Pair, 3)
  local expected = (baseChips + 5 + 5) * baseMult
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("\231\137\140\229\158\139\231\173\137\231\186\167\230\143\144\229\141\135", expected, score) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_ScoreCalculator_Test:Test_EmptyCards()
  local cards = {}
  local score = self.UnitTestSubSystem:Calculate(cards, {}, self.HandLevels)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("\231\169\186\231\137\140\231\187\132\232\174\161\229\136\134", 0, score) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_ScoreCalculator_Test:Test_HighCardScore()
  local cards = {
    self.UnitTestSubSystem:CreateCard(eSuit.Spades, 2),
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 7),
    self.UnitTestSubSystem:CreateCard(eSuit.Diamonds, 11)
  }
  local score = self.UnitTestSubSystem:Calculate(cards, {}, self.HandLevels)
  local baseChips, baseMult = self.UnitTestSubSystem:GetHandBase(eHand.HighCard)
  local expected = (baseChips + 10) * baseMult
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("\233\171\152\231\137\140\232\174\161\229\136\134", expected, score) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_ScoreCalculator_Test:Test_FullHouseScore()
  local cards = {
    self.UnitTestSubSystem:CreateCard(eSuit.Spades, 10),
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 10),
    self.UnitTestSubSystem:CreateCard(eSuit.Diamonds, 10),
    self.UnitTestSubSystem:CreateCard(eSuit.Clubs, 5),
    self.UnitTestSubSystem:CreateCard(eSuit.Spades, 5)
  }
  local score = self.UnitTestSubSystem:Calculate(cards, {}, self.HandLevels)
  local baseChips, baseMult = self.UnitTestSubSystem:GetHandBase(eHand.FullHouse)
  local expected = (baseChips + 10 + 10 + 10 + 5 + 5) * baseMult
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("\232\145\171\232\138\166\232\174\161\229\136\134", expected, score) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_ScoreCalculator_Test:Test_FourOfAKindScore()
  local cards = {
    self.UnitTestSubSystem:CreateCard(eSuit.Spades, 9),
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 9),
    self.UnitTestSubSystem:CreateCard(eSuit.Diamonds, 9),
    self.UnitTestSubSystem:CreateCard(eSuit.Clubs, 9)
  }
  local score = self.UnitTestSubSystem:Calculate(cards, {}, self.HandLevels)
  local baseChips, baseMult = self.UnitTestSubSystem:GetHandBase(eHand.FourOfAKind)
  local expected = (baseChips + 9 + 9 + 9 + 9) * baseMult
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("\229\155\155\230\157\161\232\174\161\229\136\134", expected, score) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_ScoreCalculator_Test:Test_MultipleEnhancedCards()
  local cards = {
    self.UnitTestSubSystem:CreateCard(eSuit.Spades, 6, eBuff.BonusCard),
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 6, eBuff.MultCard),
    self.UnitTestSubSystem:CreateCard(eSuit.Diamonds, 6)
  }
  local score = self.UnitTestSubSystem:Calculate(cards, {}, self.HandLevels)
  local baseChips, baseMult = self.UnitTestSubSystem:GetHandBase(eHand.ThreeOfAKind)
  local bonusCardChips, multCardBonus = self.UnitTestSubSystem:GetBuffValues()
  local expected = (baseChips + 6 + bonusCardChips + 6 + 6) * (baseMult + multCardBonus)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("\229\164\154\229\188\160\229\162\158\229\188\186\231\137\140\231\187\132\229\144\136", expected, score) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_ScoreCalculator_Test:Test_StoneCardEnhancement()
  local cards = {
    self.UnitTestSubSystem:CreateCard(eSuit.Spades, 4, eBuff.StoneCard),
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 4)
  }
  local score = self.UnitTestSubSystem:Calculate(cards, {}, self.HandLevels)
  local baseChips, baseMult = self.UnitTestSubSystem:GetHandBase(eHand.HighCard)
  local _, _, _, _, stoneCardChips = self.UnitTestSubSystem:GetBuffValues()
  local expected = (baseChips + stoneCardChips + 4) * baseMult
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("\231\159\179\229\164\180\231\137\140\229\162\158\229\188\186\232\174\161\229\136\134", expected, score) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_ScoreCalculator_Test:Test_FlushScore()
  local cards = {
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 2),
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 5),
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 8),
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 10),
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 13)
  }
  local score = self.UnitTestSubSystem:Calculate(cards, {}, self.HandLevels)
  local baseChips, baseMult = self.UnitTestSubSystem:GetHandBase(eHand.Flush)
  local expected = (baseChips + 2 + 5 + 8 + 10 + 10) * baseMult
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("\229\144\140\232\138\177\232\174\161\229\136\134", expected, score) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_ScoreCalculator_Test:Test_StraightScore()
  local cards = {
    self.UnitTestSubSystem:CreateCard(eSuit.Spades, 3),
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 4),
    self.UnitTestSubSystem:CreateCard(eSuit.Diamonds, 5),
    self.UnitTestSubSystem:CreateCard(eSuit.Clubs, 6),
    self.UnitTestSubSystem:CreateCard(eSuit.Spades, 7)
  }
  local score = self.UnitTestSubSystem:Calculate(cards, {}, self.HandLevels)
  local baseChips, baseMult = self.UnitTestSubSystem:GetHandBase(eHand.Straight)
  local expected = (baseChips + 3 + 4 + 5 + 6 + 7) * baseMult
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("\233\161\186\229\173\144\232\174\161\229\136\134", expected, score) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_ScoreCalculator_Test:Test_GoldCard_BlindReward()
  local gm = self.UnitTestSubSystem:CreateGameManager()
  gm:InitializeDeck()
  gm:DrawCards(8)
  gm.HandCards[1]:ApplyBuff(eBuff.GoldCard)
  gm.HandCards[2]:ApplyBuff(eBuff.GoldCard)
  local goldMoney = gm.Config.GameConstants.GoldCardMoney or 10
  gm:_SettleHandCardBuffs()
  local reward = gm._pendingGoldCardReward
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("GoldCard\229\165\150\229\138\177-2\229\188\160", 2 * goldMoney, reward) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_ScoreCalculator_Test:Test_GoldCard_NoReward()
  local gm = self.UnitTestSubSystem:CreateGameManager()
  gm:InitializeDeck()
  gm:DrawCards(8)
  gm:_SettleHandCardBuffs()
  local reward = gm._pendingGoldCardReward
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("GoldCard\230\151\160\229\165\150\229\138\177", 0, reward) then
    self.PassedTests = self.PassedTests + 1
  end
end

local function CollectCardIndices(steps, stepType)
  local out = {}
  for _, s in ipairs(steps) do
    if s.Type == stepType and s.CardIndex then
      out[#out + 1] = s.CardIndex
    end
  end
  return out
end

function lc_B_ScoreCalculator_Test:Test_PhaseC_CardIndex_OrigIdx_NonHeadSubset()
  local cards = {
    self.UnitTestSubSystem:CreateCard(eSuit.Spades, 2),
    self.UnitTestSubSystem:CreateCard(eSuit.Clubs, 5),
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 5),
    self.UnitTestSubSystem:CreateCard(eSuit.Diamonds, 4),
    self.UnitTestSubSystem:CreateCard(eSuit.Spades, 9)
  }
  local _, _, _, steps = self.UnitTestSubSystem:Calculate(cards, {}, self.HandLevels)
  local indices = CollectCardIndices(steps, "CardChips")
  self.TotalTests = self.TotalTests + 1
  local ok = self.UnitTestSubSystem:AssertEqual("\233\157\158\233\166\150\233\131\168\229\173\144\233\155\134 CardChips step \230\149\176 == 2", 2, #indices) and self.UnitTestSubSystem:AssertEqual("\233\157\158\233\166\150\233\131\168\229\173\144\233\155\134 step.CardIndex[1] == 2", 2, indices[1]) and self.UnitTestSubSystem:AssertEqual("\233\157\158\233\166\150\233\131\168\229\173\144\233\155\134 step.CardIndex[2] == 3", 3, indices[2])
  if ok then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_ScoreCalculator_Test:Test_PhaseD_CardIndex_OrigIdx_SteelHeld()
  local cards = {
    self.UnitTestSubSystem:CreateCard(eSuit.Spades, 5),
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 5)
  }
  local steelCard = self.UnitTestSubSystem:CreateCard(eSuit.Diamonds, 9, eBuff.SteelCard)
  local heldCards = {steelCard}
  local Config = self.UnitTestSubSystem.ParentSubModule.SubModuleConfig
  local gm = self.UnitTestSubSystem:CreateGameManager()
  local _, _, _, steps = self.UnitTestSubSystem.Calculator:CalculateWithSteps(gm, Config, cards, {}, self.HandLevels, heldCards, {4})
  local heldEffectIndices = CollectCardIndices(steps, "HeldCardEffect")
  self.TotalTests = self.TotalTests + 1
  local ok = self.UnitTestSubSystem:AssertEqual("Phase D HeldCardEffect step \230\149\176 == 1", 1, #heldEffectIndices) and self.UnitTestSubSystem:AssertEqual("Phase D step.CardIndex == 4\239\188\136\229\142\159 HandCards \228\189\141\231\189\174\239\188\137", 4, heldEffectIndices[1])
  if ok then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_ScoreCalculator_Test:Test_PhaseD_CardIndex_NoOrigIndices_FallbackToCi()
  local cards = {
    self.UnitTestSubSystem:CreateCard(eSuit.Spades, 5),
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 5)
  }
  local steelCard = self.UnitTestSubSystem:CreateCard(eSuit.Diamonds, 9, eBuff.SteelCard)
  local heldCards = {steelCard}
  local _, _, _, steps = self.UnitTestSubSystem:Calculate(cards, {}, self.HandLevels, heldCards)
  local heldEffectIndices = CollectCardIndices(steps, "HeldCardEffect")
  self.TotalTests = self.TotalTests + 1
  local ok = self.UnitTestSubSystem:AssertEqual("Phase D \229\155\158\232\144\189 step.CardIndex == 1\239\188\136ci\239\188\137", 1, heldEffectIndices[1])
  if ok then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_ScoreCalculator_Test:Test_PhaseC_CardIndex_OrigIdx_FullSet()
  local cards = {
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 5),
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 6),
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 7),
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 8),
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 9)
  }
  local _, _, _, steps = self.UnitTestSubSystem:Calculate(cards, {}, self.HandLevels)
  local indices = CollectCardIndices(steps, "CardChips")
  self.TotalTests = self.TotalTests + 1
  local ok = self.UnitTestSubSystem:AssertEqual("\230\187\161\233\155\134 CardChips step \230\149\176 == 5", 5, #indices) and self.UnitTestSubSystem:AssertEqual("\230\187\161\233\155\134 step.CardIndex[1]", 1, indices[1]) and self.UnitTestSubSystem:AssertEqual("\230\187\161\233\155\134 step.CardIndex[3]", 3, indices[3]) and self.UnitTestSubSystem:AssertEqual("\230\187\161\233\155\134 step.CardIndex[5]", 5, indices[5])
  if ok then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_ScoreCalculator_Test:Test_PhaseC_Straight_StepCardIndex_Monotonic()
  local cards = {
    self.UnitTestSubSystem:CreateCard(eSuit.Spades, 3),
    self.UnitTestSubSystem:CreateCard(eSuit.Clubs, 4),
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 5),
    self.UnitTestSubSystem:CreateCard(eSuit.Diamonds, 6),
    self.UnitTestSubSystem:CreateCard(eSuit.Spades, 7)
  }
  local _, _, _, steps = self.UnitTestSubSystem:Calculate(cards, {}, self.HandLevels)
  local indices = CollectCardIndices(steps, "CardChips")
  self.TotalTests = self.TotalTests + 1
  local ok = self.UnitTestSubSystem:AssertEqual("\233\161\186\229\173\144 CardChips step \230\149\176 == 5", 5, #indices) and self.UnitTestSubSystem:AssertEqual("\233\161\186\229\173\144 step.CardIndex[1]", 1, indices[1]) and self.UnitTestSubSystem:AssertEqual("\233\161\186\229\173\144 step.CardIndex[2]", 2, indices[2]) and self.UnitTestSubSystem:AssertEqual("\233\161\186\229\173\144 step.CardIndex[3]", 3, indices[3]) and self.UnitTestSubSystem:AssertEqual("\233\161\186\229\173\144 step.CardIndex[4]", 4, indices[4]) and self.UnitTestSubSystem:AssertEqual("\233\161\186\229\173\144 step.CardIndex[5]", 5, indices[5])
  if ok then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_ScoreCalculator_Test:Test_PhaseC_NonStraight_StepCardIndex_Unchanged()
  local cards = {
    self.UnitTestSubSystem:CreateCard(eSuit.Spades, 5),
    self.UnitTestSubSystem:CreateCard(eSuit.Clubs, 5),
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 7),
    self.UnitTestSubSystem:CreateCard(eSuit.Diamonds, 9),
    self.UnitTestSubSystem:CreateCard(eSuit.Spades, 11)
  }
  local _, _, _, steps = self.UnitTestSubSystem:Calculate(cards, {}, self.HandLevels)
  local indices = CollectCardIndices(steps, "CardChips")
  self.TotalTests = self.TotalTests + 1
  local ok = self.UnitTestSubSystem:AssertEqual("\229\175\185\229\173\144 CardChips step \230\149\176 == 2", 2, #indices) and self.UnitTestSubSystem:AssertEqual("\229\175\185\229\173\144 step.CardIndex[1]", 1, indices[1]) and self.UnitTestSubSystem:AssertEqual("\229\175\185\229\173\144 step.CardIndex[2]", 2, indices[2])
  if ok then
    self.PassedTests = self.PassedTests + 1
  end
end

local function CollectStepsByCardIndexAndType(steps, stepType, cardIndex)
  local out = {}
  for _, s in ipairs(steps) do
    if s.Type == stepType and s.CardIndex == cardIndex then
      out[#out + 1] = s
    end
  end
  return out
end

local function SumMultDelta(steps, stepType)
  local sum = 0
  for _, s in ipairs(steps) do
    if s.MultDelta and (not stepType or s.Type == stepType) then
      sum = sum + s.MultDelta
    end
  end
  return sum
end

local function GetFinalScore(steps)
  for _, s in ipairs(steps) do
    if s.Type == "FinalScore" then
      return s.FinalChips, s.FinalMult
    end
  end
  return nil, nil
end

function lc_B_ScoreCalculator_Test:Test_StoneCard_SkipOddTodd()
  local cards = {
    self.UnitTestSubSystem:CreateCard(eSuit.Spades, 5),
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 5),
    self.UnitTestSubSystem:CreateCard(eSuit.Diamonds, 3, eBuff.StoneCard)
  }
  local joker = self.UnitTestSubSystem:CreateJoker(eJoker.OddToddJoker)
  if not joker then
    _SP.Logger.LogFormat("[Balatro_Info] Skip Test_StoneCard_SkipOddTodd: OddToddJoker \230\156\170\233\133\141\231\189\174")
    return
  end
  local _, _, _, steps = self.UnitTestSubSystem:Calculate(cards, {joker}, self.HandLevels)
  local jokerChipsOnStone = CollectStepsByCardIndexAndType(steps, "JokerCardChips", 3)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("\231\159\179\229\164\180\231\137\140\228\184\141\232\167\166\229\143\145 OddTodd JokerCardChips", 0, #jokerChipsOnStone) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_ScoreCalculator_Test:Test_StoneCard_SkipEvenSteven()
  local cards = {
    self.UnitTestSubSystem:CreateCard(eSuit.Spades, 5),
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 5),
    self.UnitTestSubSystem:CreateCard(eSuit.Diamonds, 4, eBuff.StoneCard)
  }
  local joker = self.UnitTestSubSystem:CreateJoker(eJoker.EvenStevenJoker)
  if not joker then
    _SP.Logger.LogFormat("[Balatro_Info] Skip Test_StoneCard_SkipEvenSteven: EvenStevenJoker \230\156\170\233\133\141\231\189\174")
    return
  end
  local _, _, _, steps = self.UnitTestSubSystem:Calculate(cards, {joker}, self.HandLevels)
  local multOnStone = CollectStepsByCardIndexAndType(steps, "JokerCardMult", 3)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("\231\159\179\229\164\180\231\137\140\228\184\141\232\167\166\229\143\145 EvenSteven JokerCardMult", 0, #multOnStone) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_ScoreCalculator_Test:Test_StoneCard_SkipFibonacci()
  local cards = {
    self.UnitTestSubSystem:CreateCard(eSuit.Spades, 7),
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 7),
    self.UnitTestSubSystem:CreateCard(eSuit.Diamonds, 5, eBuff.StoneCard)
  }
  local joker = self.UnitTestSubSystem:CreateJoker(eJoker.FibonacciJoker)
  if not joker then
    _SP.Logger.LogFormat("[Balatro_Info] Skip Test_StoneCard_SkipFibonacci: FibonacciJoker \230\156\170\233\133\141\231\189\174")
    return
  end
  local _, _, _, steps = self.UnitTestSubSystem:Calculate(cards, {joker}, self.HandLevels)
  local multOnStone = CollectStepsByCardIndexAndType(steps, "JokerCardMult", 3)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("\231\159\179\229\164\180\231\137\140\228\184\141\232\167\166\229\143\145 Fibonacci JokerCardMult", 0, #multOnStone) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_ScoreCalculator_Test:Test_StoneCard_SkipSuitJoker()
  local cards = {
    self.UnitTestSubSystem:CreateCard(eSuit.Spades, 5),
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 5),
    self.UnitTestSubSystem:CreateCard(eSuit.Diamonds, 8, eBuff.StoneCard)
  }
  local joker = self.UnitTestSubSystem:CreateJoker(eJoker.GreedJoker)
  if not joker then
    _SP.Logger.LogFormat("[Balatro_Info] Skip Test_StoneCard_SkipSuitJoker: GreedJoker \230\156\170\233\133\141\231\189\174")
    return
  end
  local _, _, _, steps = self.UnitTestSubSystem:Calculate(cards, {joker}, self.HandLevels)
  local multOnStone = CollectStepsByCardIndexAndType(steps, "JokerCardMult", 3)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("\231\159\179\229\164\180\231\137\140\228\184\141\232\167\166\229\143\145 GreedJoker JokerCardMult", 0, #multOnStone) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_ScoreCalculator_Test:Test_StoneCard_SkipJQKMult_WithVision()
  local cards = {
    self.UnitTestSubSystem:CreateCard(eSuit.Spades, 5),
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 5),
    self.UnitTestSubSystem:CreateCard(eSuit.Diamonds, 3, eBuff.StoneCard)
  }
  local vision = self.UnitTestSubSystem:CreateJoker(eJoker.VisionJoker)
  local jqk = self.UnitTestSubSystem:CreateJoker(eJoker.JQKMultJoker)
  if not vision or not jqk then
    _SP.Logger.LogFormat("[Balatro_Info] Skip Test_StoneCard_SkipJQKMult_WithVision: joker \230\156\170\233\133\141\231\189\174")
    return
  end
  local _, _, _, steps = self.UnitTestSubSystem:Calculate(cards, {vision, jqk}, self.HandLevels)
  local multOnStone = CollectStepsByCardIndexAndType(steps, "JokerCardMult", 3)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("\231\159\179\229\164\180\231\137\140\228\184\141\232\162\171 Vision \229\188\186\229\136\164\228\186\186\229\164\180\232\167\166\229\143\145 JQKMult", 0, #multOnStone) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_ScoreCalculator_Test:Test_StoneCard_PhotographNotConsumed()
  local cards = {
    self.UnitTestSubSystem:CreateCard(eSuit.Diamonds, 12, eBuff.StoneCard),
    self.UnitTestSubSystem:CreateCard(eSuit.Spades, 13),
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 13)
  }
  local photo = self.UnitTestSubSystem:CreateJoker(eJoker.PhotographJoker)
  if not photo then
    _SP.Logger.LogFormat("[Balatro_Info] Skip Test_StoneCard_PhotographNotConsumed: PhotographJoker \230\156\170\233\133\141\231\189\174")
    return
  end
  local _, _, _, steps = self.UnitTestSubSystem:Calculate(cards, {photo}, self.HandLevels)
  local mulOnStone = CollectStepsByCardIndexAndType(steps, "JokerCardMultMul", 1)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("\231\159\179\229\164\180 Q \228\184\141\230\182\136\232\128\151 Photograph \233\166\150\229\188\160\228\186\186\229\164\180", 0, #mulOnStone) then
    self.PassedTests = self.PassedTests + 1
  end
  local mulOnFirstK = CollectStepsByCardIndexAndType(steps, "JokerCardMultMul", 2)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertTrue("\233\166\150\229\188\160\231\156\159\228\186\186\229\164\180 K \232\167\166\229\143\145 Photograph \195\151mult", #mulOnFirstK >= 1) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_ScoreCalculator_Test:Test_StoneCard_SkipComedyRetrigger()
  local cards = {
    self.UnitTestSubSystem:CreateCard(eSuit.Spades, 5),
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 5),
    self.UnitTestSubSystem:CreateCard(eSuit.Diamonds, 12, eBuff.StoneCard)
  }
  local comedy = self.UnitTestSubSystem:CreateJoker(eJoker.ComedyAndTragedyJoker)
  if not comedy then
    _SP.Logger.LogFormat("[Balatro_Info] Skip Test_StoneCard_SkipComedyRetrigger: ComedyAndTragedyJoker \230\156\170\233\133\141\231\189\174")
    return
  end
  local _, _, _, steps = self.UnitTestSubSystem:Calculate(cards, {comedy}, self.HandLevels)
  local retriggerOnStone = CollectStepsByCardIndexAndType(steps, "CardRetrigger", 3)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("\231\159\179\229\164\180 Q \230\151\160 CardRetrigger step", 0, #retriggerOnStone) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_ScoreCalculator_Test:Test_StoneCard_ChipsStillContribute()
  local cards = {
    self.UnitTestSubSystem:CreateCard(eSuit.Spades, 5),
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 5),
    self.UnitTestSubSystem:CreateCard(eSuit.Diamonds, 4, eBuff.StoneCard)
  }
  local _, _, _, steps = self.UnitTestSubSystem:Calculate(cards, {}, self.HandLevels)
  local stoneBuffSteps = CollectStepsByCardIndexAndType(steps, "CardStoneBuff", 3)
  self.TotalTests = self.TotalTests + 1
  local _, _, _, _, stoneCardChips = self.UnitTestSubSystem:GetBuffValues()
  local ok = self.UnitTestSubSystem:AssertEqual("\231\159\179\229\164\180\231\137\140\228\186\167 1 \230\157\161 CardStoneBuff step", 1, #stoneBuffSteps)
  if ok and stoneBuffSteps[1] and ok then
    ok = self.UnitTestSubSystem:AssertEqual("CardStoneBuff step.ChipsDelta == StoneCardChips \233\133\141\231\189\174", stoneCardChips, stoneBuffSteps[1].ChipsDelta)
  end
  if ok then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_ScoreCalculator_Test:Test_StoneCard_MixedWithNormalCards()
  local cards = {
    self.UnitTestSubSystem:CreateCard(eSuit.Spades, 5),
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 5),
    self.UnitTestSubSystem:CreateCard(eSuit.Clubs, 11),
    self.UnitTestSubSystem:CreateCard(eSuit.Diamonds, 12, eBuff.StoneCard)
  }
  local comedy = self.UnitTestSubSystem:CreateJoker(eJoker.ComedyAndTragedyJoker)
  if not comedy then
    _SP.Logger.LogFormat("[Balatro_Info] Skip Test_StoneCard_MixedWithNormalCards: ComedyAndTragedyJoker \230\156\170\233\133\141\231\189\174")
    return
  end
  local _, _, _, steps = self.UnitTestSubSystem:Calculate(cards, {comedy}, self.HandLevels)
  local retriggerOnStone = CollectStepsByCardIndexAndType(steps, "CardRetrigger", 4)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("\230\183\183\229\144\136\229\156\186\230\153\175\239\188\154\231\159\179\229\164\180 Q \230\151\160 CardRetrigger", 0, #retriggerOnStone) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_ScoreCalculator_Test:RunAllTests()
  _SP.Logger.LogFormat("[Balatro_Info] ========== \229\136\134\230\149\176\232\174\161\231\174\151\229\153\168\229\141\149\229\133\131\230\181\139\232\175\149\229\188\128\229\167\139 ==========")
  self:Test_BasicPairScore()
  self:Test_ThreeOfAKindScore()
  self:Test_StraightFlushScore()
  self:Test_HighCardScore()
  self:Test_FullHouseScore()
  self:Test_FourOfAKindScore()
  self:Test_FlushScore()
  self:Test_StraightScore()
  self:Test_BonusCardEnhancement()
  self:Test_MultCardEnhancement()
  self:Test_GlassCardEnhancement()
  self:Test_StoneCardEnhancement()
  self:Test_MultipleEnhancedCards()
  self:Test_HandLevelUpgrade()
  self:Test_EmptyCards()
  self:Test_GoldCard_BlindReward()
  self:Test_GoldCard_NoReward()
  self:Test_PhaseC_CardIndex_OrigIdx_NonHeadSubset()
  self:Test_PhaseC_CardIndex_OrigIdx_FullSet()
  self:Test_PhaseD_CardIndex_OrigIdx_SteelHeld()
  self:Test_PhaseD_CardIndex_NoOrigIndices_FallbackToCi()
  self:Test_PhaseC_Straight_StepCardIndex_Monotonic()
  self:Test_PhaseC_NonStraight_StepCardIndex_Unchanged()
  self:Test_StoneCard_SkipOddTodd()
  self:Test_StoneCard_SkipEvenSteven()
  self:Test_StoneCard_SkipFibonacci()
  self:Test_StoneCard_SkipSuitJoker()
  self:Test_StoneCard_SkipJQKMult_WithVision()
  self:Test_StoneCard_PhotographNotConsumed()
  self:Test_StoneCard_SkipComedyRetrigger()
  self:Test_StoneCard_ChipsStillContribute()
  self:Test_StoneCard_MixedWithNormalCards()
  local passRate = self.PassedTests / self.TotalTests * 100
  _SP.Logger.LogFormat("[Balatro_Info] ========== \230\181\139\232\175\149\229\174\140\230\136\144 ==========\n\230\128\187\232\174\161: %d | \233\128\154\232\191\135: %d | \229\164\177\232\180\165: %d | \233\128\154\232\191\135\231\142\135: %.1f%%", self.TotalTests, self.PassedTests, self.TotalTests - self.PassedTests, passRate)
  return self.PassedTests == self.TotalTests
end

return lc_B_ScoreCalculator_Test
