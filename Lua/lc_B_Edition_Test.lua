local lc_B_Edition_Test = _SP.LuaClass("lc_B_Edition_Test")
local eJoker = _SP.DataManager.DataEnumTypeConfig.EBalatroJokerType
local eSuit = _SP.DataManager.DataEnumTypeConfig.EBalatroPorkerSuit
local eHand = _SP.DataManager.DataEnumTypeConfig.EBalatroPorkerHand

function lc_B_Edition_Test:OnConstruct(UnitTestSubSys)
  self.TotalTests = 0
  self.PassedTests = 0
  self.UnitTestSubSystem = UnitTestSubSys
end

function lc_B_Edition_Test:Test_Eternal_PreventsSell()
  local gm = self.UnitTestSubSystem:CreateGameManager()
  gm:AddJoker(eJoker.GreedJoker)
  gm.JokerSlots[1].IsEternal = true
  local initialMoney = gm.CurrentMoney
  local success = gm:SellJoker(1)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertTrue("Eternal\233\152\187\230\173\162\229\148\174\229\135\186-\232\191\148\229\155\158false", not success) and self.UnitTestSubSystem:AssertEqual("Eternal\233\152\187\230\173\162\229\148\174\229\135\186-\233\135\145\233\146\177\228\184\141\229\143\152", initialMoney, gm.CurrentMoney) and self.UnitTestSubSystem:AssertEqual("Eternal\233\152\187\230\173\162\229\148\174\229\135\186-\230\167\189\228\189\141\228\184\141\229\143\152", 1, #gm.JokerSlots) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_Edition_Test:Test_NonEternal_CanSell()
  local gm = self.UnitTestSubSystem:CreateGameManager()
  gm:AddJoker(eJoker.GreedJoker)
  local success = gm:SellJoker(1)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertTrue("\233\157\158Eternal\229\143\175\228\187\165\229\148\174\229\135\186", success) and self.UnitTestSubSystem:AssertEqual("\233\157\158Eternal\229\148\174\229\135\186\229\144\142\230\167\189\228\189\141\228\184\186\231\169\186", 0, #gm.JokerSlots) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_Edition_Test:Test_Negative_IncreasesSlot()
  local gm = self.UnitTestSubSystem:CreateGameManager()
  local EEdition = _SP.DataManager.DataEnumTypeConfig.EBalatroJokerEdition
  local slotsBefore = gm.MaxJokerSlots
  gm:AddJoker(eJoker.GreedJoker, EEdition.Negative)
  self.TotalTests = self.TotalTests + 1
  local expectedSlots = slotsBefore + (gm.Config.GameConstants.NegativeSlot or 1)
  if self.UnitTestSubSystem:AssertEqual("Negative\229\162\158\229\138\160\230\167\189\228\189\141", expectedSlots, gm.MaxJokerSlots) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_Edition_Test:Test_Normal_NoSlotChange()
  local gm = self.UnitTestSubSystem:CreateGameManager()
  local EEdition = _SP.DataManager.DataEnumTypeConfig.EBalatroJokerEdition
  local slotsBefore = gm.MaxJokerSlots
  gm:AddJoker(eJoker.GreedJoker, EEdition.Normal)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("Normal\228\184\141\229\162\158\229\138\160\230\167\189\228\189\141", slotsBefore, gm.MaxJokerSlots) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_Edition_Test:Test_Edition_FieldSet()
  local gm = self.UnitTestSubSystem:CreateGameManager()
  local EEdition = _SP.DataManager.DataEnumTypeConfig.EBalatroJokerEdition
  gm:AddJoker(eJoker.GreedJoker, EEdition.Foil)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("Edition\229\173\151\230\174\181\232\174\190\231\189\174\228\184\186Foil", EEdition.Foil, gm.JokerSlots[1].Edition) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_Edition_Test:Test_Foil_ChipsInScoring()
  local cards = {
    self.UnitTestSubSystem:CreateCard(eSuit.Spades, 5),
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 5)
  }
  local joker = self.UnitTestSubSystem:CreateJoker(eJoker.GreedJoker)
  local EEdition = _SP.DataManager.DataEnumTypeConfig.EBalatroJokerEdition
  joker.Edition = EEdition.Foil
  local handLevels = self.UnitTestSubSystem:DefaultHandLevels()
  local score = self.UnitTestSubSystem:Calculate(cards, {joker}, handLevels)
  local baseChips, baseMult = self.UnitTestSubSystem:GetHandBase(eHand.Pair)
  local foilChips = self.UnitTestSubSystem.ParentSubModule.SubModuleConfig.GameConstants.FoilChips or 50
  local expected = (baseChips + 5 + 5 + foilChips) * baseMult
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("Foil\229\162\158\229\138\160\231\173\185\231\160\129", expected, score) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_Edition_Test:Test_Holo_MultInScoring()
  local cards = {
    self.UnitTestSubSystem:CreateCard(eSuit.Spades, 5),
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 5)
  }
  local joker = self.UnitTestSubSystem:CreateJoker(eJoker.GreedJoker)
  local EEdition = _SP.DataManager.DataEnumTypeConfig.EBalatroJokerEdition
  joker.Edition = EEdition.Holographic
  local handLevels = self.UnitTestSubSystem:DefaultHandLevels()
  local score = self.UnitTestSubSystem:Calculate(cards, {joker}, handLevels)
  local baseChips, baseMult = self.UnitTestSubSystem:GetHandBase(eHand.Pair)
  local holoMult = self.UnitTestSubSystem.ParentSubModule.SubModuleConfig.GameConstants.HolographicMult or 10
  local expected = (baseChips + 5 + 5) * (baseMult + holoMult)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("Holo\229\162\158\229\138\160\229\128\141\231\142\135", expected, score) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_Edition_Test:RunAllTests()
  _SP.Logger.LogFormat("[Balatro_Info] ========== Edition\231\179\187\231\187\159\229\141\149\229\133\131\230\181\139\232\175\149\229\188\128\229\167\139 ==========")
  self:Test_Eternal_PreventsSell()
  self:Test_NonEternal_CanSell()
  self:Test_Negative_IncreasesSlot()
  self:Test_Normal_NoSlotChange()
  self:Test_Edition_FieldSet()
  self:Test_Foil_ChipsInScoring()
  self:Test_Holo_MultInScoring()
  local passRate = self.TotalTests > 0 and self.PassedTests / self.TotalTests * 100 or 0
  _SP.Logger.LogFormat("[Balatro_Info] ========== \230\181\139\232\175\149\229\174\140\230\136\144 ==========\n\230\128\187\232\174\161: %d | \233\128\154\232\191\135: %d | \229\164\177\232\180\165: %d | \233\128\154\232\191\135\231\142\135: %.1f%%", self.TotalTests, self.PassedTests, self.TotalTests - self.PassedTests, passRate)
  return self.PassedTests == self.TotalTests
end

return lc_B_Edition_Test
