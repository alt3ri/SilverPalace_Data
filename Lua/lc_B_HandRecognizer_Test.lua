local lc_B_HandRecognizer_Test = {}
local HandRecognizer = require("Module/CommonSubModule/SubModule_Balatro/Logics/PokerHands/lc_B_HandRecognizer")
local EBalatroPorkerSuit = _SP.DataManager.DataEnumTypeConfig.EBalatroPorkerSuit
local ePorkerHand = _SP.DataManager.DataEnumTypeConfig.EBalatroPorkerHand

local function _AssertScoringCardsMatchCardsOrder(self, testName, scoringCards, cards, expectedOrigPositions)
  if #scoringCards ~= #expectedOrigPositions then
    _SP.Logger.LogFormat("[Balatro_Info] [\226\156\151] %s \233\149\191\229\186\166\229\164\177\232\180\165 - \230\156\159\230\156\155: %d, \229\174\158\233\153\133: %d", testName, #expectedOrigPositions, #scoringCards)
    return false
  end
  for i, expectedPos in ipairs(expectedOrigPositions) do
    if scoringCards[i] ~= cards[expectedPos] then
      _SP.Logger.LogFormat("[Balatro_Info] [\226\156\151] %s \231\172\172 %d \228\189\141\228\184\141\229\140\185\233\133\141 - \230\156\159\230\156\155: cards[%d], \229\174\158\233\153\133: \228\184\141\228\184\128\232\135\180", testName, i, expectedPos)
      return false
    end
  end
  return true
end

function lc_B_HandRecognizer_Test:OnConstruct(UnitTestSubSys)
  local SubModuleConfig = UnitTestSubSys.ParentSubModule.SubModuleConfig
  self.TotalTests = 0
  self.PassedTests = 0
  self.Config = SubModuleConfig.Config
  self.UnitTestSubSystem = UnitTestSubSys
end

function lc_B_HandRecognizer_Test:Test_FlushFive()
  local cards = {
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Spades, 10),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Spades, 10),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Spades, 10),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Spades, 10),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Spades, 10)
  }
  local handType = HandRecognizer.RecognizeHand(self.Config, cards, {})
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("\229\144\140\232\138\177\228\186\148\230\157\161\232\175\134\229\136\171", ePorkerHand.FlushFive, handType) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_HandRecognizer_Test:Test_FlushHouse()
  local cards = {
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Hearts, 10),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Hearts, 10),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Hearts, 10),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Hearts, 5),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Hearts, 5)
  }
  local handType = HandRecognizer.RecognizeHand(self.Config, cards, {})
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("\229\144\140\232\138\177\232\145\171\232\138\166\232\175\134\229\136\171", ePorkerHand.FlushHouse, handType) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_HandRecognizer_Test:Test_FiveOfAKind()
  local cards = {
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Spades, 7),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Hearts, 7),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Diamonds, 7),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Clubs, 7),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Spades, 7)
  }
  local handType = HandRecognizer.RecognizeHand(self.Config, cards, {})
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("\228\186\148\230\157\161\232\175\134\229\136\171", ePorkerHand.FiveOfAKind, handType) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_HandRecognizer_Test:Test_StraightFlush()
  local cards = {
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Diamonds, 5),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Diamonds, 6),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Diamonds, 7),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Diamonds, 8),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Diamonds, 9)
  }
  local handType = HandRecognizer.RecognizeHand(self.Config, cards, {})
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("\229\144\140\232\138\177\233\161\186\232\175\134\229\136\171", ePorkerHand.StraightFlush, handType) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_HandRecognizer_Test:Test_FourOfAKind()
  local cards = {
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Spades, 3),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Hearts, 3),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Diamonds, 3),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Clubs, 3),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Spades, 8)
  }
  local handType = HandRecognizer.RecognizeHand(self.Config, cards, {})
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("\229\155\155\230\157\161\232\175\134\229\136\171", ePorkerHand.FourOfAKind, handType) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_HandRecognizer_Test:Test_FullHouse()
  local cards = {
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Spades, 11),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Hearts, 11),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Diamonds, 11),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Clubs, 4),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Spades, 4)
  }
  local handType = HandRecognizer.RecognizeHand(self.Config, cards, {})
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("\232\145\171\232\138\166\232\175\134\229\136\171", ePorkerHand.FullHouse, handType) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_HandRecognizer_Test:Test_Flush()
  local cards = {
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Clubs, 2),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Clubs, 5),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Clubs, 8),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Clubs, 10),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Clubs, 13)
  }
  local handType = HandRecognizer.RecognizeHand(self.Config, cards, {})
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("\229\144\140\232\138\177\232\175\134\229\136\171", ePorkerHand.Flush, handType) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_HandRecognizer_Test:Test_Straight()
  local cards = {
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Spades, 9),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Hearts, 10),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Diamonds, 11),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Clubs, 12),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Spades, 13)
  }
  local handType = HandRecognizer.RecognizeHand(self.Config, cards, {})
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("\233\161\186\229\173\144\232\175\134\229\136\171", ePorkerHand.Straight, handType) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_HandRecognizer_Test:Test_ThreeOfAKind()
  local cards = {
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Spades, 6),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Hearts, 6),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Diamonds, 6),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Clubs, 2),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Spades, 9)
  }
  local handType = HandRecognizer.RecognizeHand(self.Config, cards, {})
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("\228\184\137\230\157\161\232\175\134\229\136\171", ePorkerHand.ThreeOfAKind, handType) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_HandRecognizer_Test:Test_TwoPair()
  local cards = {
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Spades, 8),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Hearts, 8),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Diamonds, 3),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Clubs, 3),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Spades, 13)
  }
  local handType = HandRecognizer.RecognizeHand(self.Config, cards, {})
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("\228\184\164\229\175\185\232\175\134\229\136\171", ePorkerHand.TwoPair, handType) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_HandRecognizer_Test:Test_Pair()
  local cards = {
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Spades, 1),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Hearts, 1),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Diamonds, 5),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Clubs, 9),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Spades, 13)
  }
  local handType = HandRecognizer.RecognizeHand(self.Config, cards, {})
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("\229\175\185\229\173\144\232\175\134\229\136\171", ePorkerHand.Pair, handType) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_HandRecognizer_Test:Test_HighCard()
  local cards = {
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Spades, 2),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Hearts, 5),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Diamonds, 8),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Clubs, 10),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Spades, 13)
  }
  local handType = HandRecognizer.RecognizeHand(self.Config, cards, {})
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("\233\171\152\231\137\140\232\175\134\229\136\171", ePorkerHand.HighCard, handType) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_HandRecognizer_Test:Test_HighCardWithStone()
  local cards = {
    self.UnitTestSubSystem:CreateCard(0, 0),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Hearts, 1),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Diamonds, 2),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Clubs, 3),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Spades, 4)
  }
  local handType = HandRecognizer.RecognizeHand(self.Config, cards, {})
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("\233\171\152\231\137\140\232\175\134\229\136\171(\229\140\133\229\144\171\231\159\179\229\164\180)", ePorkerHand.HighCard, handType) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_HandRecognizer_Test:Test_Straight_Ace_Low()
  local cards = {
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Spades, 1),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Hearts, 2),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Diamonds, 3),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Clubs, 4),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Spades, 5)
  }
  local handType = HandRecognizer.RecognizeHand(self.Config, cards, {})
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("A-5\233\161\186\229\173\144\232\175\134\229\136\171", ePorkerHand.Straight, handType) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_HandRecognizer_Test:Test_Straight_Ace_High()
  local cards = {
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Spades, 10),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Hearts, 11),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Diamonds, 12),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Clubs, 13),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Spades, 1)
  }
  local handType = HandRecognizer.RecognizeHand(self.Config, cards, {})
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("10-A\233\161\186\229\173\144\232\175\134\229\136\171", ePorkerHand.Straight, handType) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_HandRecognizer_Test:Test_Straight_Shortcut()
  local cards = {
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Spades, 8),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Hearts, 10),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Diamonds, 12),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Clubs, 1),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Spades, 13)
  }
  local joker = self.UnitTestSubSystem:CreateJoker(_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.Shortcut)
  local handType = HandRecognizer.RecognizeHand(self.Config, cards, {joker})
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("\230\141\183\229\190\132 \233\161\186\229\173\144\232\175\134\229\136\171", ePorkerHand.Straight, handType) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_HandRecognizer_Test:Test_Straight_Shortcut_Min()
  local cards = {
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Spades, 1),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Hearts, 3),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Diamonds, 4),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Clubs, 6),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Spades, 7)
  }
  local joker = self.UnitTestSubSystem:CreateJoker(_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.Shortcut)
  local handType = HandRecognizer.RecognizeHand(self.Config, cards, {joker})
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("\230\141\183\229\190\132 \233\161\186\229\173\144\232\175\134\229\136\171", ePorkerHand.Straight, handType) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_HandRecognizer_Test:Test_Straight_FourFinger_5Cards()
  local cards = {
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Spades, 3),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Hearts, 4),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Diamonds, 5),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Clubs, 6),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Spades, 7)
  }
  local joker = self.UnitTestSubSystem:CreateJoker(_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.FourFinger)
  local handType, scoringCards = HandRecognizer.RecognizeHand(self.Config, cards, {joker})
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("FourFinger 5 \232\191\158\232\175\134\229\136\171\228\184\186\233\161\186\229\173\144", ePorkerHand.Straight, handType) and self.UnitTestSubSystem:AssertEqual("FourFinger 5 \232\191\158 scoringCards \233\149\191\229\186\166", 5, #scoringCards) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_HandRecognizer_Test:Test_Straight_FourFinger_4Cards()
  local cards = {
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Spades, 3),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Hearts, 4),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Diamonds, 5),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Clubs, 6)
  }
  local joker = self.UnitTestSubSystem:CreateJoker(_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.FourFinger)
  local handType, scoringCards = HandRecognizer.RecognizeHand(self.Config, cards, {joker})
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("FourFinger 4 \232\191\158\232\175\134\229\136\171\228\184\186\233\161\186\229\173\144", ePorkerHand.Straight, handType) and self.UnitTestSubSystem:AssertEqual("FourFinger 4 \232\191\158 scoringCards \233\149\191\229\186\166", 4, #scoringCards) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_HandRecognizer_Test:Test_Straight_FourFinger_WithOutlier()
  local cards = {
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Spades, 3),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Hearts, 4),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Diamonds, 5),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Clubs, 6),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Spades, 9)
  }
  local joker = self.UnitTestSubSystem:CreateJoker(_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.FourFinger)
  local handType, scoringCards = HandRecognizer.RecognizeHand(self.Config, cards, {joker})
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("FourFinger \229\144\171\229\164\150\230\174\181\232\175\134\229\136\171\228\184\186\233\161\186\229\173\144", ePorkerHand.Straight, handType) and self.UnitTestSubSystem:AssertEqual("scoringCards \228\187\133\229\144\171\228\184\187\230\174\181 4 \229\188\160\239\188\136\229\164\150\230\174\181 9 \228\184\141\232\191\155\239\188\137", 4, #scoringCards) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_HandRecognizer_Test:Test_StraightFlush_FourFinger_DuplicateNumber_MajorSuit()
  local cards = {
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Spades, 7),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Spades, 6),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Spades, 5),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Spades, 4),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Hearts, 4)
  }
  local joker = self.UnitTestSubSystem:CreateJoker(_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.FourFinger)
  local handType, scoringCards = HandRecognizer.RecognizeHand(self.Config, cards, {joker})
  self.TotalTests = self.TotalTests + 1
  local ok = self.UnitTestSubSystem:AssertEqual("FourFinger \229\144\140\231\130\185\230\149\176\230\139\169\228\188\152\232\175\134\229\136\171\228\184\186\229\144\140\232\138\177\233\161\186", ePorkerHand.StraightFlush, handType) and _AssertScoringCardsMatchCardsOrder(self, "FourFinger \229\144\140\231\130\185\230\149\176\230\139\169\228\188\152 scoringCards \229\143\150\229\144\140\232\138\177\232\137\178 4\226\153\160", scoringCards, cards, {
    1,
    2,
    3,
    4
  })
  if ok then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_HandRecognizer_Test:Test_StraightFlush_FourFinger_DuplicateNumber_PreferHearts()
  local cards = {
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Spades, 4),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Hearts, 7),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Hearts, 6),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Hearts, 5),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Hearts, 4)
  }
  local joker = self.UnitTestSubSystem:CreateJoker(_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.FourFinger)
  local handType, scoringCards = HandRecognizer.RecognizeHand(self.Config, cards, {joker})
  self.TotalTests = self.TotalTests + 1
  local ok = self.UnitTestSubSystem:AssertEqual("FourFinger \229\144\140\231\130\185\230\149\176\230\139\169\228\188\152\239\188\136\229\164\154\230\149\176\232\138\177\232\137\178\231\186\162\230\161\131\239\188\137\232\175\134\229\136\171\228\184\186\229\144\140\232\138\177\233\161\186", ePorkerHand.StraightFlush, handType) and _AssertScoringCardsMatchCardsOrder(self, "FourFinger \229\144\140\231\130\185\230\149\176\230\139\169\228\188\152 scoringCards \229\143\150\229\144\140\232\138\177\232\137\178 4\226\153\165", scoringCards, cards, {
    2,
    3,
    4,
    5
  })
  if ok then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_HandRecognizer_Test:Test_Flush_FourFinger_5Cards()
  local cards = {
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Hearts, 2),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Hearts, 5),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Hearts, 7),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Hearts, 9),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Hearts, 11)
  }
  local joker = self.UnitTestSubSystem:CreateJoker(_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.FourFinger)
  local handType, scoringCards = HandRecognizer.RecognizeHand(self.Config, cards, {joker})
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("FourFinger 5 \229\188\160\229\144\140\232\138\177\232\175\134\229\136\171", ePorkerHand.Flush, handType) and self.UnitTestSubSystem:AssertEqual("FourFinger 5 \229\188\160\229\144\140\232\138\177 scoringCards \233\149\191\229\186\166", 5, #scoringCards) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_HandRecognizer_Test:Test_StoneCard_AlwaysScores_Pair()
  local EBalatroPorkerBuff = _SP.DataManager.DataEnumTypeConfig.EBalatroPorkerBuff
  local stoneCard = self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Spades, 7)
  stoneCard:ApplyBuff(EBalatroPorkerBuff.StoneCard)
  local cards = {
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Spades, 5),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Hearts, 5),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Diamonds, 9),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Clubs, 11),
    stoneCard
  }
  local handType, scoringCards = HandRecognizer.RecognizeHand(self.Config, cards, {})
  self.TotalTests = self.TotalTests + 1
  local containsStone = false
  for _, c in ipairs(scoringCards) do
    if c == stoneCard then
      containsStone = true
      break
    end
  end
  if self.UnitTestSubSystem:AssertEqual("\231\159\179\229\164\180\231\137\140+\229\175\185\229\173\144\228\184\187\231\137\140\229\158\139\228\184\186 Pair", ePorkerHand.Pair, handType) and self.UnitTestSubSystem:AssertEqual("scoringCards \229\140\133\229\144\171 StoneCard", true, containsStone) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_HandRecognizer_Test:Test_StoneCard_AlwaysScores_Straight()
  local EBalatroPorkerBuff = _SP.DataManager.DataEnumTypeConfig.EBalatroPorkerBuff
  local stoneCard = self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Hearts, 0)
  stoneCard:ApplyBuff(EBalatroPorkerBuff.StoneCard)
  local cards = {
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Spades, 3),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Hearts, 4),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Diamonds, 5),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Clubs, 6),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Spades, 7),
    stoneCard
  }
  local handType, scoringCards = HandRecognizer.RecognizeHand(self.Config, cards, {})
  self.TotalTests = self.TotalTests + 1
  local containsStone = false
  for _, c in ipairs(scoringCards) do
    if c == stoneCard then
      containsStone = true
      break
    end
  end
  if self.UnitTestSubSystem:AssertEqual("\231\159\179\229\164\180\231\137\140+\233\161\186\229\173\144\228\184\187\231\137\140\229\158\139\228\184\186 Straight", ePorkerHand.Straight, handType) and self.UnitTestSubSystem:AssertEqual("scoringCards \229\144\171\229\133\168\233\131\168 6 \229\188\160\239\188\136\233\161\186\229\173\144 5 + \231\159\179\229\164\180\239\188\137", 6, #scoringCards) and self.UnitTestSubSystem:AssertEqual("scoringCards \229\140\133\229\144\171 StoneCard", true, containsStone) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_HandRecognizer_Test:Test_RoyalFlush()
  local cards = {
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Hearts, 10),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Hearts, 11),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Hearts, 12),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Hearts, 13),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Hearts, 1)
  }
  local handType = HandRecognizer.RecognizeHand(self.Config, cards, {})
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("10-A\233\161\186\229\173\144\232\175\134\229\136\171", ePorkerHand.RoyalFlush, handType) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_HandRecognizer_Test:Test_EmptyHand()
  local cards = {}
  local handType = HandRecognizer.RecognizeHand(self.Config, cards, {})
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("\231\169\186\230\137\139\231\137\140\232\175\134\229\136\171", true, not handType) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_HandRecognizer_Test:Test_PairWith3Cards()
  local cards = {
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Spades, 7),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Hearts, 7),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Diamonds, 2)
  }
  local handType = HandRecognizer.RecognizeHand(self.Config, cards, {})
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("3\229\188\160\231\137\140\229\175\185\229\173\144\232\175\134\229\136\171", ePorkerHand.Pair, handType) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_HandRecognizer_Test:Test_RecognizeHand_OrigIndices_NormalSubset()
  local cards = {
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Spades, 2),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Clubs, 3),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Hearts, 3),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Diamonds, 4),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Spades, 5)
  }
  local handType, scoringCards, _, origIndices = HandRecognizer.RecognizeHand(self.Config, cards, {})
  self.TotalTests = self.TotalTests + 1
  local ok = self.UnitTestSubSystem:AssertEqual("\230\153\174\233\128\154\229\173\144\233\155\134\228\184\187\231\137\140\229\158\139 Pair", ePorkerHand.Pair, handType) and self.UnitTestSubSystem:AssertEqual("\230\153\174\233\128\154\229\173\144\233\155\134 scoringCards \233\149\191\229\186\166 2", 2, #scoringCards) and self.UnitTestSubSystem:AssertEqual("\230\153\174\233\128\154\229\173\144\233\155\134 origIndices \233\149\191\229\186\166 2", 2, #(origIndices or {})) and self.UnitTestSubSystem:AssertEqual("\230\153\174\233\128\154\229\173\144\233\155\134 origIndices[1]", 2, (origIndices or {})[1]) and self.UnitTestSubSystem:AssertEqual("\230\153\174\233\128\154\229\173\144\233\155\134 origIndices[2]", 3, (origIndices or {})[2])
  if ok then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_HandRecognizer_Test:Test_RecognizeHand_OrigIndices_Splash()
  local cards = {
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Spades, 2),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Clubs, 3),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Hearts, 3),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Diamonds, 4),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Spades, 5)
  }
  local splashJoker = self.UnitTestSubSystem:CreateJoker(_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.Splash)
  local _, scoringCards, _, origIndices = HandRecognizer.RecognizeHand(self.Config, cards, {splashJoker})
  self.TotalTests = self.TotalTests + 1
  local ok = self.UnitTestSubSystem:AssertEqual("Splash scoringCards \233\149\191\229\186\166 5", 5, #scoringCards) and self.UnitTestSubSystem:AssertEqual("Splash origIndices \233\149\191\229\186\166 5", 5, #(origIndices or {})) and self.UnitTestSubSystem:AssertEqual("Splash origIndices[1]", 1, (origIndices or {})[1]) and self.UnitTestSubSystem:AssertEqual("Splash origIndices[3]", 3, (origIndices or {})[3]) and self.UnitTestSubSystem:AssertEqual("Splash origIndices[5]", 5, (origIndices or {})[5])
  if ok then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_HandRecognizer_Test:Test_RecognizeHand_OrigIndices_StoneCardAppend()
  local EBalatroPorkerBuff = _SP.DataManager.DataEnumTypeConfig.EBalatroPorkerBuff
  local stoneCard = self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Spades, 7)
  stoneCard:ApplyBuff(EBalatroPorkerBuff.StoneCard)
  local cards = {
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Spades, 5),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Hearts, 5),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Diamonds, 9),
    stoneCard,
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Clubs, 11)
  }
  local handType, scoringCards, _, origIndices = HandRecognizer.RecognizeHand(self.Config, cards, {})
  self.TotalTests = self.TotalTests + 1
  local ok = self.UnitTestSubSystem:AssertEqual("StoneCard append \228\184\187\231\137\140\229\158\139 Pair", ePorkerHand.Pair, handType) and self.UnitTestSubSystem:AssertEqual("StoneCard append scoringCards \233\149\191\229\186\166 3", 3, #scoringCards) and self.UnitTestSubSystem:AssertEqual("StoneCard append origIndices \233\149\191\229\186\166 3", 3, #(origIndices or {})) and self.UnitTestSubSystem:AssertEqual("StoneCard append origIndices[1]", 1, (origIndices or {})[1]) and self.UnitTestSubSystem:AssertEqual("StoneCard append origIndices[2]", 2, (origIndices or {})[2]) and self.UnitTestSubSystem:AssertEqual("StoneCard append origIndices[\230\156\171\228\189\141]", 4, (origIndices or {})[3])
  if ok then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_HandRecognizer_Test:Test_RecognizeHand_OrigIndices_EmptyInput()
  local handType, scoringCards, allHandTypes, origIndices = HandRecognizer.RecognizeHand(self.Config, {}, {})
  self.TotalTests = self.TotalTests + 1
  local ok = self.UnitTestSubSystem:AssertEqual("\231\169\186\229\133\165\229\143\130 handType \228\184\186 nil", nil, handType) and self.UnitTestSubSystem:AssertEqual("\231\169\186\229\133\165\229\143\130 scoringCards \233\149\191\229\186\166 0", 0, #(scoringCards or {})) and self.UnitTestSubSystem:AssertEqual("\231\169\186\229\133\165\229\143\130 origIndices \233\149\191\229\186\166 0", 0, #(origIndices or {}))
  if ok then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_HandRecognizer_Test:Test_Straight_ScoringCardsByCardsOrder_Standard()
  local cards = {
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Spades, 3),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Clubs, 4),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Hearts, 5),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Diamonds, 6),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Spades, 7)
  }
  local handType, scoringCards = HandRecognizer.RecognizeHand(self.Config, cards, {})
  self.TotalTests = self.TotalTests + 1
  local ok = self.UnitTestSubSystem:AssertEqual("\230\160\135\229\135\134\233\161\186\229\173\144\232\175\134\229\136\171", ePorkerHand.Straight, handType) and _AssertScoringCardsMatchCardsOrder(self, "\230\160\135\229\135\134\233\161\186\229\173\144 scoringCards \230\140\137 cards \229\142\159\229\186\143", scoringCards, cards, {
    1,
    2,
    3,
    4,
    5
  })
  if ok then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_HandRecognizer_Test:Test_Straight_ScoringCardsByCardsOrder_AceLow()
  local cards = {
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Spades, 1),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Clubs, 2),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Hearts, 3),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Diamonds, 4),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Spades, 5)
  }
  local handType, scoringCards = HandRecognizer.RecognizeHand(self.Config, cards, {})
  self.TotalTests = self.TotalTests + 1
  local ok = self.UnitTestSubSystem:AssertEqual("A-low \233\161\186\229\173\144\232\175\134\229\136\171", ePorkerHand.Straight, handType) and _AssertScoringCardsMatchCardsOrder(self, "A-low scoringCards \230\140\137 cards \229\142\159\229\186\143", scoringCards, cards, {
    1,
    2,
    3,
    4,
    5
  })
  if ok then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_HandRecognizer_Test:Test_Straight_ScoringCardsByCardsOrder_AceHigh()
  local cards = {
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Spades, 10),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Clubs, 11),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Hearts, 12),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Diamonds, 13),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Spades, 1)
  }
  local handType, scoringCards = HandRecognizer.RecognizeHand(self.Config, cards, {})
  self.TotalTests = self.TotalTests + 1
  local ok = self.UnitTestSubSystem:AssertEqual("A-high \233\161\186\229\173\144\232\175\134\229\136\171", ePorkerHand.Straight, handType) and _AssertScoringCardsMatchCardsOrder(self, "A-high scoringCards \230\140\137 cards \229\142\159\229\186\143", scoringCards, cards, {
    1,
    2,
    3,
    4,
    5
  })
  if ok then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_HandRecognizer_Test:Test_StraightFlush_ScoringCardsByCardsOrder()
  local cards = {
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Hearts, 9),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Hearts, 7),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Hearts, 5),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Hearts, 8),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Hearts, 6)
  }
  local handType, scoringCards = HandRecognizer.RecognizeHand(self.Config, cards, {})
  self.TotalTests = self.TotalTests + 1
  local ok = self.UnitTestSubSystem:AssertEqual("\229\144\140\232\138\177\233\161\186\232\175\134\229\136\171", ePorkerHand.StraightFlush, handType) and _AssertScoringCardsMatchCardsOrder(self, "\229\144\140\232\138\177\233\161\186 scoringCards \230\140\137 cards \229\142\159\229\186\143\239\188\136\228\184\141\230\140\137\231\130\185\230\149\176\230\142\146\229\186\143\239\188\137", scoringCards, cards, {
    1,
    2,
    3,
    4,
    5
  })
  if ok then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_HandRecognizer_Test:Test_Straight_ScoringCardsByCardsOrder_Shortcut()
  local cards = {
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Spades, 3),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Clubs, 5),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Hearts, 7),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Diamonds, 9),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Spades, 11)
  }
  local joker = self.UnitTestSubSystem:CreateJoker(_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.Shortcut)
  local handType, scoringCards = HandRecognizer.RecognizeHand(self.Config, cards, {joker})
  self.TotalTests = self.TotalTests + 1
  local ok = self.UnitTestSubSystem:AssertEqual("Shortcut \233\161\186\229\173\144\232\175\134\229\136\171", ePorkerHand.Straight, handType) and _AssertScoringCardsMatchCardsOrder(self, "Shortcut scoringCards \230\140\137 cards \229\142\159\229\186\143", scoringCards, cards, {
    1,
    2,
    3,
    4,
    5
  })
  if ok then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_HandRecognizer_Test:Test_Straight_ScoringCardsByCardsOrder_FourFinger4Cards()
  local cards = {
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Spades, 3),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Clubs, 4),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Hearts, 5),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Diamonds, 6)
  }
  local joker = self.UnitTestSubSystem:CreateJoker(_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.FourFinger)
  local handType, scoringCards = HandRecognizer.RecognizeHand(self.Config, cards, {joker})
  self.TotalTests = self.TotalTests + 1
  local ok = self.UnitTestSubSystem:AssertEqual("FourFinger 4 \229\188\160\233\161\186\229\173\144\232\175\134\229\136\171", ePorkerHand.Straight, handType) and _AssertScoringCardsMatchCardsOrder(self, "FourFinger scoringCards \230\140\137 cards \229\142\159\229\186\143", scoringCards, cards, {
    1,
    2,
    3,
    4
  })
  if ok then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_HandRecognizer_Test:Test_Straight_WithStoneCard_StoneCardAtEnd()
  local EBalatroPorkerBuff = _SP.DataManager.DataEnumTypeConfig.EBalatroPorkerBuff
  local stoneCard = self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Hearts, 7)
  stoneCard:ApplyBuff(EBalatroPorkerBuff.StoneCard)
  local cards = {
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Spades, 3),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Clubs, 4),
    stoneCard,
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Diamonds, 5),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Spades, 6)
  }
  local handType, scoringCards = HandRecognizer.RecognizeHand(self.Config, cards, {})
  self.TotalTests = self.TotalTests + 1
  local ok = self.UnitTestSubSystem:AssertEqual("\233\161\186\229\173\144+StoneCard \228\184\187\231\137\140\229\158\139 Straight", ePorkerHand.Straight, handType) and _AssertScoringCardsMatchCardsOrder(self, "\233\161\186\229\173\144+StoneCard scoringCards \233\161\186\229\186\143", scoringCards, cards, {
    1,
    2,
    4,
    5,
    3
  })
  if ok then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_HandRecognizer_Test:Test_Straight_OrigIndices_AfterReorder()
  local cards = {
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Spades, 3),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Clubs, 4),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Hearts, 5),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Diamonds, 6),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Spades, 7)
  }
  local _, _, _, origIndices = HandRecognizer.RecognizeHand(self.Config, cards, {})
  self.TotalTests = self.TotalTests + 1
  local ok = self.UnitTestSubSystem:AssertEqual("\233\161\186\229\173\144 origIndices \233\149\191\229\186\166", 5, #(origIndices or {})) and self.UnitTestSubSystem:AssertEqual("\233\161\186\229\173\144 origIndices[1]", 1, (origIndices or {})[1]) and self.UnitTestSubSystem:AssertEqual("\233\161\186\229\173\144 origIndices[3]", 3, (origIndices or {})[3]) and self.UnitTestSubSystem:AssertEqual("\233\161\186\229\173\144 origIndices[5]", 5, (origIndices or {})[5])
  if ok then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_HandRecognizer_Test:Test_Straight_OrigIndices_WithStoneCard()
  local EBalatroPorkerBuff = _SP.DataManager.DataEnumTypeConfig.EBalatroPorkerBuff
  local stoneCard = self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Hearts, 7)
  stoneCard:ApplyBuff(EBalatroPorkerBuff.StoneCard)
  local cards = {
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Spades, 3),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Clubs, 4),
    stoneCard,
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Diamonds, 5),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Spades, 6)
  }
  local _, _, _, origIndices = HandRecognizer.RecognizeHand(self.Config, cards, {})
  self.TotalTests = self.TotalTests + 1
  local ok = self.UnitTestSubSystem:AssertEqual("origIndices \233\149\191\229\186\166", 5, #(origIndices or {})) and self.UnitTestSubSystem:AssertEqual("origIndices[1]", 1, (origIndices or {})[1]) and self.UnitTestSubSystem:AssertEqual("origIndices[2]", 2, (origIndices or {})[2]) and self.UnitTestSubSystem:AssertEqual("origIndices[3]", 4, (origIndices or {})[3]) and self.UnitTestSubSystem:AssertEqual("origIndices[4]", 5, (origIndices or {})[4]) and self.UnitTestSubSystem:AssertEqual("origIndices[\230\156\171\228\189\141 StoneCard]", 3, (origIndices or {})[5])
  if ok then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_HandRecognizer_Test:Test_MoreThan5Cards()
  local cards = {
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Spades, 5),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Spades, 5),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Spades, 5),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Spades, 5),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Spades, 5),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Spades, 5),
    self.UnitTestSubSystem:CreateCard(EBalatroPorkerSuit.Spades, 5)
  }
  local handType = HandRecognizer.RecognizeHand(self.Config, cards, {})
  self.TotalTests = self.TotalTests + 1
  if handType == ePorkerHand.FlushFive or handType == ePorkerHand.FiveOfAKind or handType == ePorkerHand.FourOfAKind then
    self.PassedTests = self.PassedTests + 1
  else
    _SP.Logger.LogFormat("[Balatro_Info] [\226\156\151] \232\182\133\232\191\1355\229\188\160\231\137\140\232\175\134\229\136\171\229\164\177\232\180\165 - \230\156\159\230\156\155: FlushFive/FiveOfAKind/FourOfAKind, \229\174\158\233\153\133: %s", tostring(handType))
  end
end

function lc_B_HandRecognizer_Test:RunAllTests()
  _SP.Logger.LogFormat("[Balatro_Info] ========== \231\137\140\229\158\139\232\175\134\229\136\171\229\153\168\229\141\149\229\133\131\230\181\139\232\175\149\229\188\128\229\167\139 ==========")
  self:Test_StraightFlush()
  self:Test_FourOfAKind()
  self:Test_FullHouse()
  self:Test_Flush()
  self:Test_Straight()
  self:Test_ThreeOfAKind()
  self:Test_TwoPair()
  self:Test_Pair()
  self:Test_HighCard()
  self:Test_HighCardWithStone()
  self:Test_Straight_Ace_Low()
  self:Test_Straight_Ace_High()
  self:Test_Straight_Shortcut()
  self:Test_Straight_Shortcut_Min()
  self:Test_Straight_FourFinger_5Cards()
  self:Test_Straight_FourFinger_4Cards()
  self:Test_Straight_FourFinger_WithOutlier()
  self:Test_StraightFlush_FourFinger_DuplicateNumber_MajorSuit()
  self:Test_StraightFlush_FourFinger_DuplicateNumber_PreferHearts()
  self:Test_Flush_FourFinger_5Cards()
  self:Test_StoneCard_AlwaysScores_Pair()
  self:Test_StoneCard_AlwaysScores_Straight()
  self:Test_RecognizeHand_OrigIndices_NormalSubset()
  self:Test_RecognizeHand_OrigIndices_Splash()
  self:Test_RecognizeHand_OrigIndices_StoneCardAppend()
  self:Test_RecognizeHand_OrigIndices_EmptyInput()
  self:Test_Straight_ScoringCardsByCardsOrder_Standard()
  self:Test_Straight_ScoringCardsByCardsOrder_AceLow()
  self:Test_Straight_ScoringCardsByCardsOrder_AceHigh()
  self:Test_StraightFlush_ScoringCardsByCardsOrder()
  self:Test_Straight_ScoringCardsByCardsOrder_Shortcut()
  self:Test_Straight_ScoringCardsByCardsOrder_FourFinger4Cards()
  self:Test_Straight_WithStoneCard_StoneCardAtEnd()
  self:Test_Straight_OrigIndices_AfterReorder()
  self:Test_Straight_OrigIndices_WithStoneCard()
  self:Test_EmptyHand()
  self:Test_PairWith3Cards()
  self:Test_MoreThan5Cards()
  local passRate = self.PassedTests / self.TotalTests * 100
  _SP.Logger.LogFormat("[Balatro_Info] ========== \230\181\139\232\175\149\229\174\140\230\136\144 ==========\n\230\128\187\232\174\161: %d | \233\128\154\232\191\135: %d | \229\164\177\232\180\165: %d | \233\128\154\232\191\135\231\142\135: %.1f%%", self.TotalTests, self.PassedTests, self.TotalTests - self.PassedTests, passRate)
  return self.PassedTests == self.TotalTests
end

return _SP.LuaClass(lc_B_HandRecognizer_Test)
