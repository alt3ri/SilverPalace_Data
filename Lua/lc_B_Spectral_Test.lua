local lc_B_Spectral_Test = {}
local eSpectral = _SP.DataManager.DataEnumTypeConfig.EBalatroSpectralCards

function lc_B_Spectral_Test:OnConstruct(UnitTestSubSys)
  local SubModuleConfig = UnitTestSubSys.ParentSubModule.SubModuleConfig
  self.TotalTests = 0
  self.PassedTests = 0
  self.Config = SubModuleConfig.Config
  self.UnitTestSubSystem = UnitTestSubSys
end

function lc_B_Spectral_Test:Test_BlackHole()
  local gm = self.UnitTestSubSystem:CreateGameManager()
  gm:InitializeDeck()
  gm:RefillHand()
  local initialLevels = {}
  for i = 1, #gm.HandLevels do
    initialLevels[i] = gm.HandLevels[i]
  end
  local spectral = self.UnitTestSubSystem:CreateSpectral(eSpectral.BlackHole)
  local success = spectral:Use({}, gm)
  self.TotalTests = self.TotalTests + 1
  local allLevelsOk = true
  for i = 1, #gm.HandLevels do
    if gm.HandLevels[i] ~= initialLevels[i] + 1 then
      allLevelsOk = false
      break
    end
  end
  if self.UnitTestSubSystem:AssertTrue("\233\187\145\230\180\158-\228\189\191\231\148\168\230\136\144\229\138\159", success) and self.UnitTestSubSystem:AssertTrue("\233\187\145\230\180\158-\230\137\128\230\156\137\231\137\140\229\158\139\231\173\137\231\186\167+1", allLevelsOk) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_Spectral_Test:Test_Immolate()
  local gm = self.UnitTestSubSystem:CreateGameManager()
  gm:InitializeDeck()
  gm:RefillHand()
  local initialHandCount = #gm.HandCards
  local initialMoney = gm.CurrentMoney
  local spectral = self.UnitTestSubSystem:CreateSpectral(eSpectral.Immolate)
  local success = spectral:Use({}, gm)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertTrue("\231\132\154\229\140\150-\228\189\191\231\148\168\230\136\144\229\138\159", success) and self.UnitTestSubSystem:AssertEqual("\231\132\154\229\140\150-\230\137\139\231\137\140\229\135\143\229\176\1455", initialHandCount - 5, #gm.HandCards) and self.UnitTestSubSystem:AssertEqual("\231\132\154\229\140\150-\233\135\145\233\146\177+20", initialMoney + 20, gm.CurrentMoney) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_Spectral_Test:Test_Immolate_NotEnoughCards()
  local gm = self.UnitTestSubSystem:CreateGameManager()
  gm.HandCards = {
    self.UnitTestSubSystem:CreateCard(1, 5),
    self.UnitTestSubSystem:CreateCard(2, 10),
    self.UnitTestSubSystem:CreateCard(3, 7)
  }
  local spectral = self.UnitTestSubSystem:CreateSpectral(eSpectral.Immolate)
  local success = spectral:Use({}, gm)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertTrue("\231\132\154\229\140\150-\230\137\139\231\137\140\228\184\141\232\182\179\229\164\177\232\180\165", not success, "\230\137\139\231\137\140\228\184\141\232\182\1795\229\188\160\229\186\148\232\191\148\229\155\158false") then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_Spectral_Test:Test_Wraith()
  local gm = self.UnitTestSubSystem:CreateGameManager()
  gm:InitializeDeck()
  gm:RefillHand()
  gm.CurrentMoney = 50
  local initialJokerCount = #gm.JokerSlots
  local spectral = self.UnitTestSubSystem:CreateSpectral(eSpectral.Wraith)
  local success = spectral:Use({}, gm)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertTrue("\229\185\189\231\129\181-\228\189\191\231\148\168\230\136\144\229\138\159", success) and self.UnitTestSubSystem:AssertEqual("\229\185\189\231\129\181-\233\135\145\233\146\177\229\189\146\233\155\182", 0, gm.CurrentMoney) and self.UnitTestSubSystem:AssertEqual("\229\185\189\231\129\181-\229\176\143\228\184\145+1", initialJokerCount + 1, #gm.JokerSlots) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_Spectral_Test:Test_Wraith_FullJokerSlots()
  local gm = self.UnitTestSubSystem:CreateGameManager()
  gm:InitializeDeck()
  gm:RefillHand()
  for _ = 1, gm.MaxJokerSlots do
    gm:RandomJoker()
  end
  local spectral = self.UnitTestSubSystem:CreateSpectral(eSpectral.Wraith)
  local success = spectral:Use({}, gm)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertTrue("\229\185\189\231\129\181-\230\167\189\228\189\141\230\187\161\229\164\177\232\180\165", not success, "\229\176\143\228\184\145\230\167\189\228\189\141\229\183\178\230\187\161\229\186\148\232\191\148\229\155\158false") then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_Spectral_Test:Test_Familiar()
  local gm = self.UnitTestSubSystem:CreateGameManager()
  gm:InitializeDeck()
  gm:RefillHand()
  local initialHandCount = #gm.HandCards
  local initialDeckCount = #gm.DeckCards
  local spectral = self.UnitTestSubSystem:CreateSpectral(eSpectral.Familiar)
  local success = spectral:Use({}, gm)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertTrue("\228\187\134\228\187\142-\228\189\191\231\148\168\230\136\144\229\138\159", success) and self.UnitTestSubSystem:AssertEqual("\228\187\134\228\187\142-\230\137\139\231\137\140\229\135\143\229\176\1451", initialHandCount - 1, #gm.HandCards) and self.UnitTestSubSystem:AssertEqual("\228\187\134\228\187\142-\231\137\140\229\186\147+3", initialDeckCount + 3, #gm.DeckCards) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_Spectral_Test:Test_Grim()
  local gm = self.UnitTestSubSystem:CreateGameManager()
  gm:InitializeDeck()
  gm:RefillHand()
  local initialHandCount = #gm.HandCards
  local initialDeckCount = #gm.DeckCards
  local spectral = self.UnitTestSubSystem:CreateSpectral(eSpectral.Grim)
  local success = spectral:Use({}, gm)
  local newCards = {}
  for i = initialDeckCount + 1, #gm.DeckCards do
    table.insert(newCards, gm.DeckCards[i])
  end
  local allAces = true
  for _, card in ipairs(newCards) do
    if 1 ~= card.Number then
      allAces = false
      break
    end
  end
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertTrue("\229\134\183\229\179\187-\228\189\191\231\148\168\230\136\144\229\138\159", success) and self.UnitTestSubSystem:AssertEqual("\229\134\183\229\179\187-\230\137\139\231\137\140\229\135\143\229\176\1451", initialHandCount - 1, #gm.HandCards) and self.UnitTestSubSystem:AssertEqual("\229\134\183\229\179\187-\231\137\140\229\186\147+2", initialDeckCount + 2, #gm.DeckCards) and self.UnitTestSubSystem:AssertTrue("\229\134\183\229\179\187-\230\150\176\229\162\158\231\137\140\233\131\189\230\152\175A", allAces) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_Spectral_Test:Test_Incantation()
  local gm = self.UnitTestSubSystem:CreateGameManager()
  gm:InitializeDeck()
  gm:RefillHand()
  local initialHandCount = #gm.HandCards
  local initialDeckCount = #gm.DeckCards
  local spectral = self.UnitTestSubSystem:CreateSpectral(eSpectral.Incantation)
  local success = spectral:Use({}, gm)
  local newCards = {}
  for i = initialDeckCount + 1, #gm.DeckCards do
    table.insert(newCards, gm.DeckCards[i])
  end
  local allNumbers = true
  for _, card in ipairs(newCards) do
    if card.Number < 2 or card.Number > 10 then
      allNumbers = false
      break
    end
  end
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertTrue("\229\146\146\232\175\173-\228\189\191\231\148\168\230\136\144\229\138\159", success) and self.UnitTestSubSystem:AssertEqual("\229\146\146\232\175\173-\230\137\139\231\137\140\229\135\143\229\176\1451", initialHandCount - 1, #gm.HandCards) and self.UnitTestSubSystem:AssertEqual("\229\146\146\232\175\173-\231\137\140\229\186\147+4", initialDeckCount + 4, #gm.DeckCards) and self.UnitTestSubSystem:AssertTrue("\229\146\146\232\175\173-\230\150\176\229\162\158\231\137\140\233\131\189\230\152\175\230\149\176\229\173\151\231\137\140", allNumbers) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_Spectral_Test:RunAllTests()
  _SP.Logger.LogFormat("[Balatro_Info] ========== \233\151\170\231\129\181\231\137\140\229\141\149\229\133\131\230\181\139\232\175\149\229\188\128\229\167\139 ==========")
  self:Test_BlackHole()
  self:Test_Immolate()
  self:Test_Immolate_NotEnoughCards()
  self:Test_Wraith()
  self:Test_Wraith_FullJokerSlots()
  self:Test_Familiar()
  self:Test_Grim()
  self:Test_Incantation()
  local passRate = self.PassedTests / self.TotalTests * 100
  _SP.Logger.LogFormat("[Balatro_Info] ========== \230\181\139\232\175\149\229\174\140\230\136\144 ==========\n\230\128\187\232\174\161: %d | \233\128\154\232\191\135: %d | \229\164\177\232\180\165: %d | \233\128\154\232\191\135\231\142\135: %.1f%%", self.TotalTests, self.PassedTests, self.TotalTests - self.PassedTests, passRate)
  return self.PassedTests == self.TotalTests
end

return _SP.LuaClass(lc_B_Spectral_Test)
