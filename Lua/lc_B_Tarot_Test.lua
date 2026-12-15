local lc_B_Tarot_Test = {}
local eSuit = _SP.DataManager.DataEnumTypeConfig.EBalatroPorkerSuit
local ePorkerBuff = _SP.DataManager.DataEnumTypeConfig.EBalatroPorkerBuff
local eTarotType = _SP.DataManager.DataEnumTypeConfig.EBalatroTarotType

local function CreateMockGameManager()
  return {CurrentMoney = 10}
end

function lc_B_Tarot_Test:OnConstruct(UnitTestSubSys)
  local SubModuleConfig = UnitTestSubSys.ParentSubModule.SubModuleConfig
  self.TotalTests = 0
  self.PassedTests = 0
  self.Config = SubModuleConfig
  self.UnitTestSubSystem = UnitTestSubSys
end

function lc_B_Tarot_Test:Test_EmpressTarot_Basic()
  local tarotData = {
    TarotType = eTarotType.TheEmpress,
    Quality = 1,
    Price = 3
  }
  local tarot = self.UnitTestSubSystem:CreateTarot(tarotData)
  local gameManager = CreateMockGameManager()
  local cards = {
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 5),
    self.UnitTestSubSystem:CreateCard(eSuit.Spades, 10)
  }
  local success = tarot:Use(cards, gameManager)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertTrue("\231\154\135\229\144\142\229\161\148\231\189\151\229\159\186\231\161\128\229\138\159\232\131\189", success) and self.UnitTestSubSystem:AssertEqual("\231\154\135\229\144\142\229\161\148\231\189\151-\231\172\1721\229\188\160\231\137\140BuffType", ePorkerBuff.MultCard, cards[1].BuffType) and self.UnitTestSubSystem:AssertEqual("\231\154\135\229\144\142\229\161\148\231\189\151-\231\172\1721\229\188\160\231\137\140BuffValue", 4, cards[1].BuffValue) and self.UnitTestSubSystem:AssertEqual("\231\154\135\229\144\142\229\161\148\231\189\151-\231\172\1722\229\188\160\231\137\140BuffType", ePorkerBuff.MultCard, cards[2].BuffType) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_Tarot_Test:Test_EmpressTarot_TooManyCards()
  local tarotData = {
    TarotType = eTarotType.TheEmpress
  }
  local tarot = self.UnitTestSubSystem:CreateTarot(tarotData)
  local gameManager = CreateMockGameManager()
  local cards = {
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 5),
    self.UnitTestSubSystem:CreateCard(eSuit.Spades, 10),
    self.UnitTestSubSystem:CreateCard(eSuit.Diamonds, 7),
    self.UnitTestSubSystem:CreateCard(eSuit.Clubs, 2)
  }
  local success = tarot:Use(cards, gameManager)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertTrue("\231\154\135\229\144\142\229\161\148\231\189\151\232\182\133\232\191\1353\229\188\160\231\137\140\229\164\177\232\180\165", not success, "\229\186\148\232\175\165\232\191\148\229\155\158false") then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_Tarot_Test:Test_HermitTarot_MoneyDouble()
  local tarotData = {
    TarotType = eTarotType.TheHermit
  }
  local tarot = self.UnitTestSubSystem:CreateTarot(tarotData)
  local gameManager = CreateMockGameManager()
  gameManager.CurrentMoney = 8
  local success = tarot:Use({}, gameManager)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertTrue("\233\154\144\232\128\133\229\161\148\231\189\151\232\181\132\233\135\145\229\138\160\229\128\141", success) and self.UnitTestSubSystem:AssertEqual("\233\154\144\232\128\133\229\161\148\231\189\151\233\135\145\233\162\157\230\163\128\230\159\165", 16, gameManager.CurrentMoney) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_Tarot_Test:Test_HermitTarot_MoneyLimit()
  local tarotData = {
    TarotType = eTarotType.TheHermit
  }
  local tarot = self.UnitTestSubSystem:CreateTarot(tarotData)
  local gameManager = CreateMockGameManager()
  gameManager.CurrentMoney = 25
  local success = tarot:Use({}, gameManager)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertTrue("\233\154\144\232\128\133\229\161\148\231\189\151\232\181\132\233\135\145\229\162\158\229\138\160\228\184\138\233\153\144", success) and self.UnitTestSubSystem:AssertEqual("\233\154\144\232\128\133\229\161\148\231\189\151\233\135\145\233\162\157\229\162\158\229\138\160\228\184\138\233\153\14420", 45, gameManager.CurrentMoney) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_Tarot_Test:Test_HierophantTarot_BonusCards()
  local tarotData = {
    TarotType = eTarotType.TheHierophant
  }
  local tarot = self.UnitTestSubSystem:CreateTarot(tarotData)
  local gameManager = CreateMockGameManager()
  local cards = {
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 5),
    self.UnitTestSubSystem:CreateCard(eSuit.Spades, 10)
  }
  local initialvalue1 = cards[1]:GetCardChipValue() or 0
  local initialvalue2 = cards[2]:GetCardChipValue() or 0
  local success = tarot:Use(cards, gameManager)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertTrue("\230\149\153\231\154\135\229\161\148\231\189\151\229\159\186\231\161\128\229\138\159\232\131\189", success) and self.UnitTestSubSystem:AssertEqual("\230\149\153\231\154\135\229\161\148\231\189\151-\231\172\1721\229\188\160\231\137\140\233\162\157\229\164\150\229\138\160\230\136\144", initialvalue1 + self.Config.GameConstants.BonusCardChips, cards[1]:GetChipContribution(self.Config)) and self.UnitTestSubSystem:AssertEqual("\230\149\153\231\154\135\229\161\148\231\189\151-\231\172\1722\229\188\160\231\137\140\233\162\157\229\164\150\229\138\160\230\136\144", initialvalue2 + self.Config.GameConstants.BonusCardChips, cards[2]:GetChipContribution(self.Config)) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_Tarot_Test:Test_LoversTarot_WildCard()
  local tarotData = {
    TarotType = eTarotType.TheLovers
  }
  local tarot = self.UnitTestSubSystem:CreateTarot(tarotData)
  local gameManager = CreateMockGameManager()
  local cards = {
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 5)
  }
  local success = tarot:Use(cards, gameManager)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertTrue("\230\129\139\228\186\186\229\161\148\231\189\151\229\159\186\231\161\128\229\138\159\232\131\189", success) and self.UnitTestSubSystem:AssertEqual("\230\129\139\228\186\186\229\161\148\231\189\151-\232\189\172\230\141\162\228\184\186\228\184\135\232\131\189\231\137\140", true, cards[1]:SuitDismissed()) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_Tarot_Test:Test_LoversTarot_OnlyOneCard()
  local tarotData = {
    TarotType = eTarotType.TheLovers
  }
  local tarot = self.UnitTestSubSystem:CreateTarot(tarotData)
  local gameManager = CreateMockGameManager()
  local cards = {
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 5),
    self.UnitTestSubSystem:CreateCard(eSuit.Spades, 10)
  }
  local success = tarot:Use(cards, gameManager)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertTrue("\230\129\139\228\186\186\229\161\148\231\189\151\229\143\170\232\131\189\233\128\1371\229\188\160\231\137\140", not success, "\229\186\148\232\175\165\232\191\148\229\155\158false") then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_Tarot_Test:Test_SuitTarot_Star()
  local tarotData = {
    TarotType = eTarotType.TheStar
  }
  local tarot = self.UnitTestSubSystem:CreateTarot(tarotData)
  local gameManager = CreateMockGameManager()
  local cards = {
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 5),
    self.UnitTestSubSystem:CreateCard(eSuit.Spades, 10)
  }
  local success = tarot:Use(cards, gameManager)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertTrue("\230\152\159\230\152\159\229\161\148\231\189\151\229\159\186\231\161\128\229\138\159\232\131\189", success) and self.UnitTestSubSystem:AssertEqual("\230\152\159\230\152\159\229\161\148\231\189\151-\231\172\1721\229\188\160\231\137\140\232\189\172\228\184\186\230\150\185\231\137\135", eSuit.Diamonds, cards[1].Suit) and self.UnitTestSubSystem:AssertEqual("\230\152\159\230\152\159\229\161\148\231\189\151-\231\172\1722\229\188\160\231\137\140\232\189\172\228\184\186\230\150\185\231\137\135", eSuit.Diamonds, cards[2].Suit) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_Tarot_Test:Test_SuitTarot_Moon()
  local tarotData = {
    TarotType = eTarotType.TheMoon
  }
  local tarot = self.UnitTestSubSystem:CreateTarot(tarotData)
  local gameManager = CreateMockGameManager()
  local cards = {
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 5),
    self.UnitTestSubSystem:CreateCard(eSuit.Spades, 10)
  }
  local success = tarot:Use(cards, gameManager)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("\230\156\136\228\186\174\229\161\148\231\189\151-\232\189\172\230\141\162\228\184\186\230\162\133\232\138\177", eSuit.Clubs, cards[1].Suit) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_Tarot_Test:Test_SuitTarot_Sun()
  local tarotData = {
    TarotType = eTarotType.TheSun
  }
  local tarot = self.UnitTestSubSystem:CreateTarot(tarotData)
  local gameManager = CreateMockGameManager()
  local cards = {
    self.UnitTestSubSystem:CreateCard(eSuit.Diamonds, 5),
    self.UnitTestSubSystem:CreateCard(eSuit.Spades, 10)
  }
  local success = tarot:Use(cards, gameManager)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("\229\164\170\233\152\179\229\161\148\231\189\151-\232\189\172\230\141\162\228\184\186\231\186\162\230\161\131", eSuit.Hearts, cards[1].Suit) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_Tarot_Test:Test_SuitTarot_World()
  local tarotData = {
    TarotType = eTarotType.TheWorld
  }
  local tarot = self.UnitTestSubSystem:CreateTarot(tarotData)
  local gameManager = CreateMockGameManager()
  local cards = {
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 5),
    self.UnitTestSubSystem:CreateCard(eSuit.Diamonds, 10)
  }
  local success = tarot:Use(cards, gameManager)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("\228\184\150\231\149\140\229\161\148\231\189\151-\232\189\172\230\141\162\228\184\186\233\187\145\230\161\131", eSuit.Spades, cards[1].Suit) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_Tarot_Test:Test_SuitTarot_SameSuitFail()
  local tarotData = {
    TarotType = eTarotType.TheStar
  }
  local tarot = self.UnitTestSubSystem:CreateTarot(tarotData)
  local gameManager = CreateMockGameManager()
  local cards = {
    self.UnitTestSubSystem:CreateCard(eSuit.Diamonds, 5),
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 10)
  }
  local success = tarot:Use(cards, gameManager)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertTrue("\232\138\177\232\137\178\229\161\148\231\189\151-\229\144\140\232\137\178\229\164\177\232\180\165", not success, "\229\183\178\230\156\137\231\155\184\229\144\140\232\138\177\232\137\178\231\154\132\231\137\140\229\186\148\232\175\165\229\164\177\232\180\165") then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_Tarot_Test:Test_SuitTarot_MustBeTwoCards()
  local tarotData = {
    TarotType = eTarotType.TheStar
  }
  local tarot = self.UnitTestSubSystem:CreateTarot(tarotData)
  local gameManager = CreateMockGameManager()
  local cards = {
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 5)
  }
  local success = tarot:Use(cards, gameManager)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertTrue("\232\138\177\232\137\178\229\161\148\231\189\151-\229\191\133\233\161\1872\229\188\160\231\137\140", not success, "\229\143\170\230\156\1371\229\188\160\231\137\140\229\186\148\232\175\165\229\164\177\232\180\165") then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_Tarot_Test:Test_TarotFactory_InvalidType()
  local tarotData = {
    TarotType = "InvalidType"
  }
  local tarot = self.UnitTestSubSystem:CreateTarot(tarotData)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertTrue("\229\161\148\231\189\151\229\183\165\229\142\130-\230\151\160\230\149\136\231\177\187\229\158\139", nil == tarot, "\230\151\160\230\149\136\231\177\187\229\158\139\229\186\148\232\191\148\229\155\158nil") then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_Tarot_Test:Test_Sell_SalePrice_Zero()
  local tarotData = {
    TarotType = eTarotType.TheEmpress,
    Quality = 1,
    Price = 1,
    Sale = 0
  }
  local tarot = self.UnitTestSubSystem:CreateTarot(tarotData)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("\229\161\148\231\189\151\229\148\174\228\187\183\228\184\1860", 0, tarot:GetSalePrice()) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_Tarot_Test:Test_Sell_SalePrice_NonZero()
  local tarotData = {
    TarotType = eTarotType.TheStar,
    Quality = 1,
    Price = 5,
    Sale = 3
  }
  local tarot = self.UnitTestSubSystem:CreateTarot(tarotData)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("\229\161\148\231\189\151\229\148\174\228\187\183\228\184\1863", 3, tarot:GetSalePrice()) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_Tarot_Test:Test_Sell_ViaGameManager()
  local gm = self.UnitTestSubSystem:CreateGameManager()
  local initialMoney = gm.CurrentMoney
  table.insert(gm.ConsumableSlots, {
    Type = "Tarot",
    Data = {
      TarotType = eTarotType.TheStar,
      Price = 5,
      Sale = 3
    }
  })
  local success, salePrice = gm:SellConsumable(1)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertTrue("GameManager\229\135\186\229\148\174\229\161\148\231\189\151-\230\136\144\229\138\159", success) and self.UnitTestSubSystem:AssertEqual("GameManager\229\135\186\229\148\174\229\161\148\231\189\151-\229\148\174\228\187\183", 3, salePrice) and self.UnitTestSubSystem:AssertEqual("GameManager\229\135\186\229\148\174\229\161\148\231\189\151-\233\135\145\233\146\177", initialMoney + 3, gm.CurrentMoney) and self.UnitTestSubSystem:AssertEqual("GameManager\229\135\186\229\148\174\229\161\148\231\189\151-\230\167\189\228\189\141\233\135\138\230\148\190", 0, #gm.ConsumableSlots) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_Tarot_Test:Test_TheTowerTarot()
  local tarot = self.UnitTestSubSystem:CreateTarot({
    TarotType = eTarotType.TheTower
  })
  if not tarot then
    self.TotalTests = self.TotalTests + 1
    _SP.Logger.LogFormat("[Balatro_Info] [\226\156\151] \233\171\152\229\161\148\229\161\148\231\189\151\229\136\155\229\187\186\229\164\177\232\180\165")
    return
  end
  local gameManager = CreateMockGameManager()
  local cards = {
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 5)
  }
  local success = tarot:Use(cards, gameManager)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertTrue("\233\171\152\229\161\148\229\161\148\231\189\151-\228\189\191\231\148\168\230\136\144\229\138\159", success) and self.UnitTestSubSystem:AssertEqual("\233\171\152\229\161\148\229\161\148\231\189\151-BuffType=StoneCard", ePorkerBuff.StoneCard, cards[1].BuffType) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_Tarot_Test:Test_TheChariotTarot()
  local tarot = self.UnitTestSubSystem:CreateTarot({
    TarotType = eTarotType.TheChariot
  })
  if not tarot then
    self.TotalTests = self.TotalTests + 1
    _SP.Logger.LogFormat("[Balatro_Info] [\226\156\151] \230\136\152\232\189\166\229\161\148\231\189\151\229\136\155\229\187\186\229\164\177\232\180\165")
    return
  end
  local gameManager = CreateMockGameManager()
  local cards = {
    self.UnitTestSubSystem:CreateCard(eSuit.Spades, 10)
  }
  local success = tarot:Use(cards, gameManager)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertTrue("\230\136\152\232\189\166\229\161\148\231\189\151-\228\189\191\231\148\168\230\136\144\229\138\159", success) and self.UnitTestSubSystem:AssertEqual("\230\136\152\232\189\166\229\161\148\231\189\151-BuffType=SteelCard", ePorkerBuff.SteelCard, cards[1].BuffType) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_Tarot_Test:Test_TheJusticeTarot()
  local tarot = self.UnitTestSubSystem:CreateTarot({
    TarotType = eTarotType.TheJustice
  })
  if not tarot then
    self.TotalTests = self.TotalTests + 1
    _SP.Logger.LogFormat("[Balatro_Info] [\226\156\151] \230\173\163\228\185\137\229\161\148\231\189\151\229\136\155\229\187\186\229\164\177\232\180\165")
    return
  end
  local gameManager = CreateMockGameManager()
  local cards = {
    self.UnitTestSubSystem:CreateCard(eSuit.Diamonds, 7)
  }
  local success = tarot:Use(cards, gameManager)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertTrue("\230\173\163\228\185\137\229\161\148\231\189\151-\228\189\191\231\148\168\230\136\144\229\138\159", success) and self.UnitTestSubSystem:AssertEqual("\230\173\163\228\185\137\229\161\148\231\189\151-BuffType=GlassCard", ePorkerBuff.GlassCard, cards[1].BuffType) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_Tarot_Test:Test_DevilTarot()
  local tarot = self.UnitTestSubSystem:CreateTarot({
    TarotType = eTarotType.Devil
  })
  if not tarot then
    self.TotalTests = self.TotalTests + 1
    _SP.Logger.LogFormat("[Balatro_Info] [\226\156\151] \230\129\182\233\173\148\229\161\148\231\189\151\229\136\155\229\187\186\229\164\177\232\180\165")
    return
  end
  local gameManager = CreateMockGameManager()
  local cards = {
    self.UnitTestSubSystem:CreateCard(eSuit.Clubs, 1)
  }
  local success = tarot:Use(cards, gameManager)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertTrue("\230\129\182\233\173\148\229\161\148\231\189\151-\228\189\191\231\148\168\230\136\144\229\138\159", success) and self.UnitTestSubSystem:AssertEqual("\230\129\182\233\173\148\229\161\148\231\189\151-BuffType=GoldCard", ePorkerBuff.GoldCard, cards[1].BuffType) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_Tarot_Test:RunAllTests()
  _SP.Logger.LogFormat("[Balatro_Info] ========== \229\161\148\231\189\151\231\137\140\229\141\149\229\133\131\230\181\139\232\175\149\229\188\128\229\167\139 ==========")
  self:Test_EmpressTarot_Basic()
  self:Test_HermitTarot_MoneyDouble()
  self:Test_HermitTarot_MoneyLimit()
  self:Test_HierophantTarot_BonusCards()
  self:Test_LoversTarot_WildCard()
  self:Test_SuitTarot_Star()
  self:Test_SuitTarot_Moon()
  self:Test_SuitTarot_Sun()
  self:Test_SuitTarot_World()
  self:Test_TarotFactory_InvalidType()
  self:Test_Sell_SalePrice_Zero()
  self:Test_Sell_SalePrice_NonZero()
  self:Test_Sell_ViaGameManager()
  self:Test_TheTowerTarot()
  self:Test_TheChariotTarot()
  self:Test_TheJusticeTarot()
  self:Test_DevilTarot()
  local passRate = self.PassedTests / self.TotalTests * 100
  _SP.Logger.LogFormat("[Balatro_Info] ========== \230\181\139\232\175\149\229\174\140\230\136\144 ==========\n\230\128\187\232\174\161: %d | \233\128\154\232\191\135: %d | \229\164\177\232\180\165: %d | \233\128\154\232\191\135\231\142\135: %.1f%%", self.TotalTests, self.PassedTests, self.TotalTests - self.PassedTests, passRate)
  return self.PassedTests == self.TotalTests
end

return _SP.LuaClass(lc_B_Tarot_Test)
