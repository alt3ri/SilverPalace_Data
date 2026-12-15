local lc_B_RealCase_Test = {}
local eHand = _SP.DataManager.DataEnumTypeConfig.EBalatroPorkerHand
local eSuit = _SP.DataManager.DataEnumTypeConfig.EBalatroPorkerSuit
local eBuff = _SP.DataManager.DataEnumTypeConfig.EBalatroPorkerBuff
local eJoker = _SP.DataManager.DataEnumTypeConfig.EBalatroJokerType

local function MockGM(money, jokers)
  return {
    CurrentMoney = money or 10,
    JokerSlots = jokers or {}
  }
end

function lc_B_RealCase_Test:OnConstruct(UnitTestSubSys)
  local SubModuleConfig = UnitTestSubSys.ParentSubModule.SubModuleConfig
  self.TotalTests = 0
  self.PassedTests = 0
  self.Config = SubModuleConfig.Config
  self.UnitTestSubSystem = UnitTestSubSys
end

function lc_B_RealCase_Test:Scene01_Straight_FibonacciJoker()
  local fibonacci = self.UnitTestSubSystem:CreateJoker(eJoker.Fibonacci)
  local cards = {
    self.UnitTestSubSystem:CreateCard(eSuit.Clubs, 1),
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 2),
    self.UnitTestSubSystem:CreateCard(eSuit.Diamonds, 3),
    self.UnitTestSubSystem:CreateCard(eSuit.Spades, 4),
    self.UnitTestSubSystem:CreateCard(eSuit.Clubs, 5)
  }
  local jokers = {fibonacci}
  local handLevels = self.UnitTestSubSystem:DefaultHandLevels()
  local score = self.UnitTestSubSystem:Calculate(cards, jokers, handLevels)
  local baseChips, baseMult = self.UnitTestSubSystem:GetHandBase(eHand.Straight)
  local cardChips = 25
  local trigSet = {}
  for _, n in ipairs(fibonacci.TriggerNumbers or {}) do
    trigSet[n] = true
  end
  local handNums = {
    1,
    2,
    3,
    4,
    5
  }
  local hitCount = 0
  for _, n in ipairs(handNums) do
    if trigSet[n] then
      hitCount = hitCount + 1
    end
  end
  local fibBonus = hitCount * fibonacci.MultBonusPerCard
  local expected = (baseChips + cardChips) * (baseMult + fibBonus)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("\229\156\186\230\153\17501 A-5\233\161\186\229\173\144+\230\150\144\230\179\162\233\130\163\229\165\145", expected, score) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_RealCase_Test:Scene02_FullHouse_TribouletJoker()
  local cards = {
    self.UnitTestSubSystem:CreateCard(eSuit.Spades, 13),
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 13),
    self.UnitTestSubSystem:CreateCard(eSuit.Diamonds, 13),
    self.UnitTestSubSystem:CreateCard(eSuit.Clubs, 12),
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 12)
  }
  local triboulet = self.UnitTestSubSystem:CreateJoker(eJoker.Triboulet)
  local jokers = {triboulet}
  local handLevels = self.UnitTestSubSystem:DefaultHandLevels()
  local score = self.UnitTestSubSystem:Calculate(cards, jokers, handLevels)
  local fhChips, fhMult = self.UnitTestSubSystem:GetHandBase(eHand.FullHouse)
  local tribMult = triboulet.MultValue
  if 60 ~= fhChips or 6 ~= fhMult or 2.0 ~= tribMult then
    _SP.Logger.LogFormat("[Balatro_Info] [!] Scene02 \233\133\141\231\189\174\229\183\178\229\143\152\230\155\180(FullHouse Score=%d Rate=%d, Triboulet=%.1f)\239\188\140\232\175\183\230\155\180\230\150\176\231\161\172\231\188\150\231\160\129\230\156\159\230\156\155\229\128\188", fhChips, fhMult, tribMult)
    self.TotalTests = self.TotalTests + 1
    return
  end
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertNearEqual("\229\156\186\230\153\17502 \232\145\171\232\138\166KKK QQ+\231\137\185\233\135\140\229\184\131\232\142\177(\231\131\159\233\155\190)", 21120, score) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_RealCase_Test:Scene03_Flush_Jupiter_ZanyJoker()
  local zanyJoker = self.UnitTestSubSystem:CreateJoker(eJoker.ZanyJoker)
  local cards = {
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 2),
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 5),
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 8),
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 10),
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 13)
  }
  local jokers = {zanyJoker}
  local handLevels = self.UnitTestSubSystem:DefaultHandLevels()
  handLevels[eHand.Flush] = 2
  local score = self.UnitTestSubSystem:Calculate(cards, jokers, handLevels)
  local baseChips, baseMult = self.UnitTestSubSystem:GetHandBase(eHand.Flush, 2)
  local cardChips = 35
  local expected = (baseChips + cardChips) * (baseMult + zanyJoker.MultBonus)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("\229\156\186\230\153\17503 \229\144\140\232\138\177Lv2+\230\156\168\230\152\159+ZanyJoker", expected, score) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_RealCase_Test:Scene04_StraightFlush_Neptune_ConstellationJoker()
  local cards = {
    self.UnitTestSubSystem:CreateCard(eSuit.Diamonds, 5),
    self.UnitTestSubSystem:CreateCard(eSuit.Diamonds, 6),
    self.UnitTestSubSystem:CreateCard(eSuit.Diamonds, 7),
    self.UnitTestSubSystem:CreateCard(eSuit.Diamonds, 8),
    self.UnitTestSubSystem:CreateCard(eSuit.Diamonds, 9)
  }
  local constellation = self.UnitTestSubSystem:CreateJoker(eJoker.Constellation)
  constellation:OnPlanetUsed()
  constellation:OnPlanetUsed()
  constellation:OnPlanetUsed()
  local jokers = {constellation}
  local handLevels = self.UnitTestSubSystem:DefaultHandLevels()
  handLevels[eHand.StraightFlush] = 2
  local score = self.UnitTestSubSystem:Calculate(cards, jokers, handLevels)
  local baseChips, baseMult = self.UnitTestSubSystem:GetHandBase(eHand.StraightFlush, 2)
  local cardChips = 35
  local multMultiplier = constellation:OnJokerMultMul()
  local expected = math.floor((baseChips + cardChips) * baseMult * multMultiplier)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertNearEqual("\229\156\186\230\153\17504 \229\144\140\232\138\177\233\161\186Lv2+\230\181\183\231\142\139\230\152\159+\230\152\159\229\186\167", expected, score) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_RealCase_Test:Scene05_TwoPair_GreedJoker_BonusCard()
  local greedJoker = self.UnitTestSubSystem:CreateJoker(eJoker.GreedJoker)
  local cards = {
    self.UnitTestSubSystem:CreateCard(eSuit.Diamonds, 1, eBuff.BonusCard),
    self.UnitTestSubSystem:CreateCard(eSuit.Spades, 1),
    self.UnitTestSubSystem:CreateCard(eSuit.Diamonds, 13),
    self.UnitTestSubSystem:CreateCard(eSuit.Spades, 13),
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 5)
  }
  local jokers = {greedJoker}
  local handLevels = self.UnitTestSubSystem:DefaultHandLevels()
  local score = self.UnitTestSubSystem:Calculate(cards, jokers, handLevels)
  local baseChips, baseMult = self.UnitTestSubSystem:GetHandBase(eHand.TwoPair)
  local bonusCardChips = self.UnitTestSubSystem:GetBuffValues()
  local cardChips = 11 + bonusCardChips + 11 + 10 + 10
  local greedBonus = 2 * greedJoker.MultBonus
  local expected = (baseChips + cardChips) * (baseMult + greedBonus)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("\229\156\186\230\153\17505 \228\184\164\229\175\185AA KK+\232\180\170\229\169\170+A\226\153\166\229\165\150\229\138\177\231\137\140", expected, score) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_RealCase_Test:Scene06_ThreeOfAKind_Venus_EccentricJoker_GlassCard()
  local eccentricJoker = self.UnitTestSubSystem:CreateJoker(eJoker.EccentricJoker)
  local cards = {
    self.UnitTestSubSystem:CreateCard(eSuit.Spades, 1, eBuff.GlassCard),
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 1),
    self.UnitTestSubSystem:CreateCard(eSuit.Diamonds, 1),
    self.UnitTestSubSystem:CreateCard(eSuit.Clubs, 5),
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 9)
  }
  local jokers = {eccentricJoker}
  local handLevels = self.UnitTestSubSystem:DefaultHandLevels()
  handLevels[eHand.ThreeOfAKind] = 2
  local score = self.UnitTestSubSystem:Calculate(cards, jokers, handLevels)
  local baseChips, baseMult = self.UnitTestSubSystem:GetHandBase(eHand.ThreeOfAKind, 2)
  local _, _, glassMultiplier = self.UnitTestSubSystem:GetBuffValues()
  local cardChips = 33
  local expected = math.floor((baseChips + cardChips) * (baseMult * glassMultiplier + eccentricJoker.MultBonus))
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertNearEqual("\229\156\186\230\153\17506 \228\184\137\230\157\161AAA+\233\135\145\230\152\159Lv2+\229\143\164\230\128\170+\231\142\187\231\146\131\231\137\140", expected, score) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_RealCase_Test:Discard01_YorickJoker_Then_PairScore()
  local yorick = self.UnitTestSubSystem:CreateJoker(eJoker.Yorick)
  local mockGM = MockGM()
  local discarded = {}
  for i = 1, yorick.DiscardThreshold do
    table.insert(discarded, self.UnitTestSubSystem:CreateCard(eSuit.Spades, 1))
  end
  yorick:OnDiscard(discarded, mockGM)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertNearEqual("\229\188\131\231\137\14001 \231\186\166\233\135\140\229\133\139\229\188\131\232\182\179\229\164\159\229\188\160\229\144\142MultX", 2, yorick.MultMultiplier) then
    self.PassedTests = self.PassedTests + 1
  end
  local playCards = {
    self.UnitTestSubSystem:CreateCard(eSuit.Spades, 1),
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 1),
    self.UnitTestSubSystem:CreateCard(eSuit.Diamonds, 5),
    self.UnitTestSubSystem:CreateCard(eSuit.Clubs, 9),
    self.UnitTestSubSystem:CreateCard(eSuit.Spades, 13)
  }
  local handLevels = self.UnitTestSubSystem:DefaultHandLevels()
  handLevels[eHand.Pair] = 2
  local score = self.UnitTestSubSystem:Calculate(playCards, {yorick}, handLevels)
  local baseChips, baseMult = self.UnitTestSubSystem:GetHandBase(eHand.Pair, 2)
  local cardChips = 22
  local expected = (baseChips + cardChips) * baseMult * yorick.MultMultiplier
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertNearEqual("\229\188\131\231\137\14001 \231\186\166\233\135\140\229\133\139\229\144\142\229\175\185\229\173\144AA\232\174\161\229\136\134(Pair Lv2)", math.floor(expected), math.floor(score)) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_RealCase_Test:Discard02_FacelessJoker_ThreeFaceCards()
  local faceless = self.UnitTestSubSystem:CreateJoker(eJoker.FacelessJoker)
  local mockGM = MockGM(10)
  local discarded = {
    self.UnitTestSubSystem:CreateCard(eSuit.Spades, 11),
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 12),
    self.UnitTestSubSystem:CreateCard(eSuit.Diamonds, 13),
    self.UnitTestSubSystem:CreateCard(eSuit.Clubs, 2)
  }
  faceless:OnDiscard(discarded, mockGM)
  self.TotalTests = self.TotalTests + 1
  local expected = 10 + faceless.MoneyReward
  if self.UnitTestSubSystem:AssertNearEqual("\229\188\131\231\137\14002 \230\151\160\232\132\184\228\184\145\229\188\1313\229\188\160\228\186\186\229\164\180\231\137\140+$", expected, mockGM.CurrentMoney) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_RealCase_Test:Discard03_FacelessJoker_TwoFaceCards_NoTrigger()
  local faceless = self.UnitTestSubSystem:CreateJoker(eJoker.FacelessJoker)
  local mockGM = MockGM(10)
  local discarded = {
    self.UnitTestSubSystem:CreateCard(eSuit.Spades, 11),
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 12),
    self.UnitTestSubSystem:CreateCard(eSuit.Diamonds, 5),
    self.UnitTestSubSystem:CreateCard(eSuit.Clubs, 7)
  }
  faceless:OnDiscard(discarded, mockGM)
  self.TotalTests = self.TotalTests + 1
  local faceCount = 2
  local expectedMoney = faceCount >= faceless.MinFaceCards and 10 + faceless.MoneyReward or 10
  if self.UnitTestSubSystem:AssertNearEqual("\229\188\131\231\137\14003 \230\151\160\232\132\184\228\184\145\229\188\1312\229\188\160\228\186\186\229\164\180\231\137\140(\229\138\168\230\128\129\229\136\164\230\150\173)", expectedMoney, mockGM.CurrentMoney) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_RealCase_Test:Discard04_CastleJoker_Then_PairScore()
  local castle = self.UnitTestSubSystem:CreateJoker(eJoker.Castle)
  local mockGM = MockGM()
  castle.TargetSuit = eSuit.Spades
  castle.Chips = 0
  local discarded = {
    self.UnitTestSubSystem:CreateCard(eSuit.Spades, 1),
    self.UnitTestSubSystem:CreateCard(eSuit.Spades, 5),
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 3)
  }
  castle:OnDiscard(discarded, mockGM)
  local expectedChips = 2 * castle.GrowthChips
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertNearEqual("\229\188\131\231\137\14004 \229\159\142\229\160\161\229\176\143\228\184\145\229\188\1312\229\188\160\233\187\145\230\161\131Chips", expectedChips, castle.Chips) then
    self.PassedTests = self.PassedTests + 1
  end
  local playCards = {
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 7),
    self.UnitTestSubSystem:CreateCard(eSuit.Diamonds, 7),
    self.UnitTestSubSystem:CreateCard(eSuit.Clubs, 13),
    self.UnitTestSubSystem:CreateCard(eSuit.Spades, 9)
  }
  local handLevels = self.UnitTestSubSystem:DefaultHandLevels()
  local score = self.UnitTestSubSystem:Calculate(playCards, {castle}, handLevels)
  local baseChips, baseMult = self.UnitTestSubSystem:GetHandBase(eHand.Pair)
  local expected = (baseChips + 7 + 7 + castle.Chips) * baseMult
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertNearEqual("\229\188\131\231\137\14004 \229\159\142\229\160\161\229\176\143\228\184\145\229\188\131\229\144\142\229\175\185\229\173\1447 7\232\174\161\229\136\134", expected, score) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_RealCase_Test:Discard05_YorickJoker_MultipleRounds()
  local yorick = self.UnitTestSubSystem:CreateJoker(eJoker.Yorick)
  local mockGM = MockGM()
  local threshold = yorick.DiscardThreshold
  local discarded = {}
  for i = 1, threshold - 3 do
    table.insert(discarded, self.UnitTestSubSystem:CreateCard(eSuit.Spades, 1))
  end
  yorick:OnDiscard(discarded, mockGM)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertNearEqual("\229\188\131\231\137\14005 \231\186\166\233\135\140\229\133\139\231\172\1721\232\189\174\230\156\170\232\167\166\229\143\145", 1, yorick.MultMultiplier) then
    self.PassedTests = self.PassedTests + 1
  end
  discarded = {}
  for i = 1, 5 do
    table.insert(discarded, self.UnitTestSubSystem:CreateCard(eSuit.Spades, 1))
  end
  yorick:OnDiscard(discarded, mockGM)
  local expected2 = yorick.Params[3] + 1 * yorick.GrowthMult
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertNearEqual("\229\188\131\231\137\14005 \231\186\166\233\135\140\229\133\139\231\172\1722\232\189\174\232\167\166\229\143\1451\230\172\161", expected2, yorick.MultMultiplier) then
    self.PassedTests = self.PassedTests + 1
  end
  discarded = {}
  for i = 1, threshold - 2 do
    table.insert(discarded, self.UnitTestSubSystem:CreateCard(eSuit.Spades, 1))
  end
  yorick:OnDiscard(discarded, mockGM)
  local expected3 = yorick.Params[3] + 2 * yorick.GrowthMult
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertNearEqual("\229\188\131\231\137\14005 \231\186\166\233\135\140\229\133\139\231\172\1723\232\189\174\232\167\166\229\143\1452\230\172\161", expected3, yorick.MultMultiplier) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_RealCase_Test:Discard06_NoUnintendedMoneyTriggerOnDiscard()
  local greedJoker = self.UnitTestSubSystem:CreateJoker(eJoker.GreedJoker)
  local mockGM = MockGM(50)
  local discarded = {
    self.UnitTestSubSystem:CreateCard(eSuit.Diamonds, 7),
    self.UnitTestSubSystem:CreateCard(eSuit.Diamonds, 8)
  }
  if greedJoker.OnDiscard then
    greedJoker:OnDiscard(discarded, mockGM)
  end
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertNearEqual("\229\188\131\231\137\14006 \232\180\170\229\169\170\229\176\143\228\184\145\229\188\131\231\137\140\228\184\141\232\167\166\229\143\145\232\181\132\233\135\145\229\143\152\229\140\150", 50, mockGM.CurrentMoney) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_RealCase_Test:Scene07_Vision_Scoring_HorrorFaceJoker()
  local horrorFace = self.UnitTestSubSystem:CreateJoker(eJoker.HorrorFace)
  local cards = {
    self.UnitTestSubSystem:CreateCard(eSuit.Spades, 5),
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 5),
    self.UnitTestSubSystem:CreateCard(eSuit.Diamonds, 3)
  }
  local vision = self.UnitTestSubSystem:CreateJoker(eJoker.Vision)
  local jokers = {vision, horrorFace}
  local handLevels = self.UnitTestSubSystem:DefaultHandLevels()
  local score = self.UnitTestSubSystem:Calculate(cards, jokers, handLevels)
  local baseChips, baseMult = self.UnitTestSubSystem:GetHandBase(eHand.Pair)
  local cardChips = 5 + horrorFace.ChipsBonus + (5 + horrorFace.ChipsBonus)
  local expected = (baseChips + cardChips) * baseMult
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertNearEqual("\229\156\186\230\153\17507 \229\185\187\232\167\134+\230\129\144\230\128\150\232\132\184\239\188\154\233\157\158\228\186\186\229\164\180\231\137\140\228\185\159\229\190\151+\231\173\185\231\160\129", expected, score) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_RealCase_Test:Discard07_Vision_Discard_FacelessJoker()
  local vision = self.UnitTestSubSystem:CreateJoker(eJoker.Vision)
  local faceless = self.UnitTestSubSystem:CreateJoker(eJoker.FacelessJoker)
  local jokers = {vision, faceless}
  local mockGM = MockGM(10, jokers)
  local discarded = {
    self.UnitTestSubSystem:CreateCard(eSuit.Spades, 4),
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 8),
    self.UnitTestSubSystem:CreateCard(eSuit.Diamonds, 2)
  }
  for _, joker in ipairs(jokers) do
    joker:OnDiscard(discarded, mockGM)
  end
  self.TotalTests = self.TotalTests + 1
  local expected = 10 + faceless.MoneyReward
  if self.UnitTestSubSystem:AssertNearEqual("\229\188\131\231\137\14007 \229\185\187\232\167\134+\230\151\160\232\132\184\228\184\145\239\188\154\233\157\158\228\186\186\229\164\180\231\137\1403\229\188\160\232\167\166\229\143\145", expected, mockGM.CurrentMoney) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_RealCase_Test:Scene08_MultiJoker_ThreeOfAKind()
  local eccentricJoker = self.UnitTestSubSystem:CreateJoker(eJoker.EccentricJoker)
  local greedJoker = self.UnitTestSubSystem:CreateJoker(eJoker.GreedJoker)
  local cunningJoker = self.UnitTestSubSystem:CreateJoker(eJoker.CunningJoker)
  local cards = {
    self.UnitTestSubSystem:CreateCard(eSuit.Diamonds, 3),
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 3),
    self.UnitTestSubSystem:CreateCard(eSuit.Spades, 3)
  }
  local jokers = {
    eccentricJoker,
    greedJoker,
    cunningJoker
  }
  local handLevels = self.UnitTestSubSystem:DefaultHandLevels()
  local score = self.UnitTestSubSystem:Calculate(cards, jokers, handLevels)
  local baseChips, baseMult = self.UnitTestSubSystem:GetHandBase(eHand.ThreeOfAKind)
  local cardChips = 109
  local multBonus = eccentricJoker.MultBonus + 1 * greedJoker.MultBonus
  local expected = math.floor((baseChips + cardChips) * (baseMult + multBonus))
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertNearEqual("\229\156\186\230\153\17508 \228\184\137\229\176\143\228\184\145(\228\184\137\230\157\161+\229\143\164\230\128\170+\232\180\170\229\169\170+\229\136\134\230\149\176\229\128\141\229\162\158)", expected, score) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_RealCase_Test:Scene09_MultiJoker_TwoPair_Triboulet_HorrorFace()
  local triboulet = self.UnitTestSubSystem:CreateJoker(eJoker.Triboulet)
  local horrorFace = self.UnitTestSubSystem:CreateJoker(eJoker.HorrorFace)
  local cards = {
    self.UnitTestSubSystem:CreateCard(eSuit.Spades, 12),
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 12),
    self.UnitTestSubSystem:CreateCard(eSuit.Diamonds, 11),
    self.UnitTestSubSystem:CreateCard(eSuit.Clubs, 11),
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 2)
  }
  local jokers = {triboulet, horrorFace}
  local handLevels = self.UnitTestSubSystem:DefaultHandLevels()
  local score = self.UnitTestSubSystem:Calculate(cards, jokers, handLevels)
  local jokers_bare = {}
  local scoreBase = self.UnitTestSubSystem:Calculate(cards, jokers_bare, self.UnitTestSubSystem:DefaultHandLevels())
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertTrue("\229\156\186\230\153\17509 \228\184\164\229\175\185QQJJ+\231\137\185\233\135\140\229\184\131\232\142\177+\230\129\144\230\128\150\232\132\184\229\190\151\229\136\134>\229\159\186\231\161\128\229\136\134", score > scoreBase) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_RealCase_Test:Scene10_MultiJoker_Flush_Zany_Tribe_Photograph()
  local zanyJoker = self.UnitTestSubSystem:CreateJoker(eJoker.ZanyJoker)
  local tribeJoker = self.UnitTestSubSystem:CreateJoker(eJoker.Tribe)
  local photoJoker = self.UnitTestSubSystem:CreateJoker(eJoker.Photograph)
  local cards = {
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 2),
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 5),
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 8),
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 11),
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 12)
  }
  local jokers = {
    zanyJoker,
    tribeJoker,
    photoJoker
  }
  local handLevels = self.UnitTestSubSystem:DefaultHandLevels()
  local score = self.UnitTestSubSystem:Calculate(cards, jokers, handLevels)
  local baseChips, baseMult = self.UnitTestSubSystem:GetHandBase(eHand.Flush)
  local cardChips = 35
  local multAfterPhaseC = baseMult * photoJoker.FaceMultiplier
  local totalMult = (multAfterPhaseC + zanyJoker.MultBonus) * tribeJoker.MultValue
  local expected = math.floor((baseChips + cardChips) * totalMult)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertNearEqual("\229\156\186\230\153\17510 \228\184\137\229\176\143\228\184\145\229\144\140\232\138\177(ZanyJoker+\233\131\168\232\144\189+\231\133\167\231\137\135)", expected, score) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_RealCase_Test:Scene10_MultiJoker_Flush_Tribe_Zany_Photograph()
  local tribeJoker = self.UnitTestSubSystem:CreateJoker(eJoker.Tribe)
  local zanyJoker = self.UnitTestSubSystem:CreateJoker(eJoker.ZanyJoker)
  local photoJoker = self.UnitTestSubSystem:CreateJoker(eJoker.Photograph)
  local comedyJoker = self.UnitTestSubSystem:CreateJoker(eJoker.ComedyAndTragedy)
  local cards = {
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 2),
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 5),
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 8),
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 11),
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 12)
  }
  local jokers = {
    tribeJoker,
    zanyJoker,
    photoJoker,
    comedyJoker
  }
  local handLevels = self.UnitTestSubSystem:DefaultHandLevels()
  local score = self.UnitTestSubSystem:Calculate(cards, jokers, handLevels)
  local baseChips, baseMult = self.UnitTestSubSystem:GetHandBase(eHand.Flush)
  local totalCardChips = 55
  local multAfterPhaseC = baseMult * photoJoker.FaceMultiplier * photoJoker.FaceMultiplier
  local totalMult = multAfterPhaseC * tribeJoker.MultValue + zanyJoker.MultBonus
  local expected = math.floor((baseChips + totalCardChips) * totalMult)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertNearEqual("\229\156\186\230\153\17510b \229\155\155\229\176\143\228\184\145\229\144\140\232\138\177+\229\134\133\232\129\148\233\135\141\232\167\166\229\143\145", expected, score) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_RealCase_Test:Scene_HologramMarble_RoundStart()
  local hologram = self.UnitTestSubSystem:CreateJoker(eJoker.Hologram)
  local marble = self.UnitTestSubSystem:CreateJoker(eJoker.MarbleJoker)
  if not hologram or not marble then
    _SP.Logger.LogFormat("[Balatro_Info] [!] HologramMarble: \231\188\186\229\176\145 Hologram \230\136\150 MarbleJoker \233\133\141\231\189\174/\229\174\158\231\142\176\239\188\140\230\181\139\232\175\149\232\183\179\232\191\135")
    return
  end
  local gm = self.UnitTestSubSystem:CreateGameManager()
  gm:InitializeDeck()
  table.insert(gm.JokerSlots, marble)
  table.insert(gm.JokerSlots, hologram)
  local initMult = hologram.MultMultiplier
  local growth = hologram.GrowthMult
  local trigger = hologram.TriggerCount
  local deckBefore = #gm.DeckCards
  local stoneBefore = 0
  for _, c in ipairs(gm.DeckCards) do
    if c.BuffType == eBuff.StoneCard then
      stoneBefore = stoneBefore + 1
    end
  end
  local rounds = 3
  for _ = 1, rounds do
    gm:StartRound()
  end
  local deckAfter = #gm.DeckCards
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("\232\129\148\229\138\16801 Marble StartRound\195\1513 \229\144\142 Deck +3", deckBefore + rounds, deckAfter) then
    self.PassedTests = self.PassedTests + 1
  end
  local stoneAfter = 0
  for _, c in ipairs(gm.DeckCards) do
    if c.BuffType == eBuff.StoneCard then
      stoneAfter = stoneAfter + 1
    end
  end
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("\232\129\148\229\138\16801 StoneCard \230\149\176\233\135\143 +3", stoneBefore + rounds, stoneAfter) then
    self.PassedTests = self.PassedTests + 1
  end
  local expectedTimes = math.floor(rounds / trigger)
  local expectedMult = initMult + expectedTimes * growth
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("\232\129\148\229\138\16801 Hologram.CardsAdded", rounds, hologram.CardsAdded) then
    self.PassedTests = self.PassedTests + 1
  end
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertNearEqual("\232\129\148\229\138\16801 Hologram.MultMultiplier \230\136\144\233\149\191", expectedMult, hologram.MultMultiplier) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_RealCase_Test:Scene_HologramMarble_OrderIndependent()
  local function _Run(holoFirst)
    local hologram = self.UnitTestSubSystem:CreateJoker(eJoker.Hologram)
    
    local marble = self.UnitTestSubSystem:CreateJoker(eJoker.MarbleJoker)
    if not hologram or not marble then
      return nil, nil
    end
    local gm = self.UnitTestSubSystem:CreateGameManager()
    gm:InitializeDeck()
    if holoFirst then
      table.insert(gm.JokerSlots, hologram)
      table.insert(gm.JokerSlots, marble)
    else
      table.insert(gm.JokerSlots, marble)
      table.insert(gm.JokerSlots, hologram)
    end
    gm:StartRound()
    gm:StartRound()
    return hologram.MultMultiplier, hologram.CardsAdded
  end
  
  local multA, addA = _Run(true)
  local multB, addB = _Run(false)
  if nil == multA or nil == multB then
    _SP.Logger.LogFormat("[Balatro_Info] [!] HologramMarble Order: \231\188\186\229\176\145 Hologram \230\136\150 MarbleJoker \233\133\141\231\189\174/\229\174\158\231\142\176\239\188\140\230\181\139\232\175\149\232\183\179\232\191\135")
    return
  end
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertNearEqual("\232\129\148\229\138\16802 \233\161\186\229\186\143\230\151\160\229\133\179 - MultMultiplier \228\184\128\232\135\180", multA, multB) then
    self.PassedTests = self.PassedTests + 1
  end
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("\232\129\148\229\138\16802 \233\161\186\229\186\143\230\151\160\229\133\179 - CardsAdded \228\184\128\232\135\180", addA, addB) then
    self.PassedTests = self.PassedTests + 1
  end
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("\232\129\148\229\138\16802 \233\161\186\229\186\143\230\151\160\229\133\179 - Hologram\229\156\168\229\137\141\228\185\159\230\136\144\233\149\191", 2, addA) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_RealCase_Test:Snapshot01_RoundTrip_DeckDiff_JokerMods()
  local gm = self.UnitTestSubSystem:CreateGameManager()
  gm:InitializeDeck()
  for _, card in ipairs(gm.DeckCards) do
    if 1 == card.Number and card.Suit == eSuit.Spades then
      card:ApplyBuff(eBuff.BonusCard)
      break
    end
  end
  for i = #gm.DeckCards, 1, -1 do
    if 2 == gm.DeckCards[i].Number and gm.DeckCards[i].Suit == eSuit.Hearts then
      table.remove(gm.DeckCards, i)
      break
    end
  end
  gm:AddPokerToDeck(nil, 0, eBuff.StoneCard)
  local totalCardsBefore = #gm.DeckCards + #gm.HandCards + #gm.PlayedCards + #gm.DiscardPile
  local hologram = self.UnitTestSubSystem:CreateJoker(eJoker.Hologram)
  local runner = self.UnitTestSubSystem:CreateJoker(eJoker.TheRunner)
  if hologram then
    hologram.MultMultiplier = 1.25
    hologram.Chips = 10
    table.insert(gm.JokerSlots, hologram)
  end
  if runner then
    runner.Chips = 45
    table.insert(gm.JokerSlots, runner)
  end
  if hologram and runner then
    gm:ReorderJokers({
      gm.JokerSlots[2].JokerID,
      gm.JokerSlots[1].JokerID
    })
  end
  gm.HandLevels[eHand.Pair] = 3
  gm.PlayedHands = {
    1,
    3,
    5
  }
  gm.EditionCards = {
    [1] = 2,
    [3] = 1
  }
  local snapshotBytes = gm:BuildSnapshot()
  local gm2 = self.UnitTestSubSystem:CreateGameManager()
  gm2:InitializeDeck()
  local hologram2 = self.UnitTestSubSystem:CreateJoker(eJoker.Hologram)
  local runner2 = self.UnitTestSubSystem:CreateJoker(eJoker.TheRunner)
  if hologram2 then
    table.insert(gm2.JokerSlots, hologram2)
  end
  if runner2 then
    table.insert(gm2.JokerSlots, runner2)
  end
  gm2:ApplySnapshot(snapshotBytes)
  local totalCardsAfter = #gm2.DeckCards + #gm2.HandCards + #gm2.PlayedCards + #gm2.DiscardPile
  local allPass = true
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("Snapshot-\230\128\187\231\137\140\230\149\176", totalCardsBefore, totalCardsAfter) then
    self.PassedTests = self.PassedTests + 1
  else
    allPass = false
  end
  local foundModified = false
  for _, card in ipairs(gm2.DeckCards) do
    if 1 == card.Number and card.Suit == eSuit.Spades then
      foundModified = card.BuffType == eBuff.BonusCard
      break
    end
  end
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertTrue("Snapshot-A\226\153\160BonusCard\230\129\162\229\164\141", foundModified) then
    self.PassedTests = self.PassedTests + 1
  else
    allPass = false
  end
  local found2H = false
  for _, card in ipairs(gm2.DeckCards) do
    if 2 == card.Number and card.Suit == eSuit.Hearts then
      found2H = true
      break
    end
  end
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertTrue("Snapshot-2\226\153\165\229\183\178\231\167\187\233\153\164", not found2H) then
    self.PassedTests = self.PassedTests + 1
  else
    allPass = false
  end
  local foundStone = false
  for _, card in ipairs(gm2.DeckCards) do
    if card.BuffType == eBuff.StoneCard then
      foundStone = true
      break
    end
  end
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertTrue("Snapshot-StoneCard\229\173\152\229\156\168", foundStone) then
    self.PassedTests = self.PassedTests + 1
  else
    allPass = false
  end
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("Snapshot-JokerSlots \230\149\176\233\135\143", 2, #gm2.JokerSlots) then
    self.PassedTests = self.PassedTests + 1
  else
    allPass = false
  end
  local slot1 = gm2.JokerSlots[1]
  local slot2 = gm2.JokerSlots[2]
  self.TotalTests = self.TotalTests + 1
  if slot1 and self.UnitTestSubSystem:AssertEqual("Snapshot-slot[1].JokerType=TheRunner", eJoker.TheRunner, slot1.JokerType) then
    self.PassedTests = self.PassedTests + 1
  else
    allPass = false
  end
  self.TotalTests = self.TotalTests + 1
  if slot2 and self.UnitTestSubSystem:AssertEqual("Snapshot-slot[2].JokerType=Hologram", eJoker.Hologram, slot2.JokerType) then
    self.PassedTests = self.PassedTests + 1
  else
    allPass = false
  end
  self.TotalTests = self.TotalTests + 1
  if slot1 and self.UnitTestSubSystem:AssertEqual("Snapshot-TheRunner.Chips", 45, slot1.Chips) then
    self.PassedTests = self.PassedTests + 1
  else
    allPass = false
  end
  self.TotalTests = self.TotalTests + 1
  if slot2 and self.UnitTestSubSystem:AssertNearEqual("Snapshot-Hologram.MultMultiplier", 1.25, slot2.MultMultiplier) then
    self.PassedTests = self.PassedTests + 1
  else
    allPass = false
  end
  self.TotalTests = self.TotalTests + 1
  if slot2 and self.UnitTestSubSystem:AssertEqual("Snapshot-Hologram.Chips", 10, slot2.Chips) then
    self.PassedTests = self.PassedTests + 1
  else
    allPass = false
  end
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("Snapshot-HandLevels[Pair]", 3, gm2.HandLevels[eHand.Pair]) then
    self.PassedTests = self.PassedTests + 1
  else
    allPass = false
  end
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("Snapshot-PlayedHands\230\149\176\233\135\143", 3, #gm2.PlayedHands) and self.UnitTestSubSystem:AssertEqual("Snapshot-PlayedHands[1]", 1, gm2.PlayedHands[1]) and self.UnitTestSubSystem:AssertEqual("Snapshot-PlayedHands[3]", 5, gm2.PlayedHands[3]) then
    self.PassedTests = self.PassedTests + 1
  else
    allPass = false
  end
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("Snapshot-EditionCards[1]", 2, gm2.EditionCards[1] or 0) and self.UnitTestSubSystem:AssertEqual("Snapshot-EditionCards[3]", 1, gm2.EditionCards[3] or 0) then
    self.PassedTests = self.PassedTests + 1
  else
    allPass = false
  end
end

function lc_B_RealCase_Test:RunAllTests()
  _SP.Logger.LogFormat("[Balatro_Info] ========== \231\156\159\229\174\158\229\156\186\230\153\175\231\187\188\229\144\136\230\181\139\232\175\149\229\188\128\229\167\139 ==========")
  self:Scene01_Straight_FibonacciJoker()
  self:Scene02_FullHouse_TribouletJoker()
  self:Scene03_Flush_Jupiter_ZanyJoker()
  self:Scene04_StraightFlush_Neptune_ConstellationJoker()
  self:Scene05_TwoPair_GreedJoker_BonusCard()
  self:Scene06_ThreeOfAKind_Venus_EccentricJoker_GlassCard()
  self:Discard01_YorickJoker_Then_PairScore()
  self:Discard02_FacelessJoker_ThreeFaceCards()
  self:Discard03_FacelessJoker_TwoFaceCards_NoTrigger()
  self:Discard04_CastleJoker_Then_PairScore()
  self:Discard06_NoUnintendedMoneyTriggerOnDiscard()
  self:Scene07_Vision_Scoring_HorrorFaceJoker()
  self:Discard07_Vision_Discard_FacelessJoker()
  self:Scene08_MultiJoker_ThreeOfAKind()
  self:Scene09_MultiJoker_TwoPair_Triboulet_HorrorFace()
  self:Scene10_MultiJoker_Flush_Zany_Tribe_Photograph()
  self:Scene10_MultiJoker_Flush_Tribe_Zany_Photograph()
  self:Scene_HologramMarble_RoundStart()
  self:Scene_HologramMarble_OrderIndependent()
  self:Snapshot01_RoundTrip_DeckDiff_JokerMods()
  local passRate = self.PassedTests / self.TotalTests * 100
  _SP.Logger.LogFormat("[Balatro_Info] ========== \230\181\139\232\175\149\229\174\140\230\136\144 ==========\n\230\128\187\232\174\161: %d | \233\128\154\232\191\135: %d | \229\164\177\232\180\165: %d | \233\128\154\232\191\135\231\142\135: %.1f%%", self.TotalTests, self.PassedTests, self.TotalTests - self.PassedTests, passRate)
  return self.PassedTests == self.TotalTests
end

return _SP.LuaClass(lc_B_RealCase_Test)
