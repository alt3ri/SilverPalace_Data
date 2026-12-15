local lc_B_Planet_Test = {}
local ePlanetType = _SP.DataManager.DataEnumTypeConfig.EBalatroPlanetType

function lc_B_Planet_Test:OnConstruct(UnitTestSubSys)
  self.TotalTests = 0
  self.PassedTests = 0
  self.UnitTestSubSystem = UnitTestSubSys
end

function lc_B_Planet_Test:Test_GetSalePrice_Zero()
  local planet = self.UnitTestSubSystem:CreatePlanet(ePlanetType.Mercury)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("\230\176\180\230\152\159\230\152\159\231\144\131\231\137\140-GetSalePrice=0", planet.Sale, planet:GetSalePrice()) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_Planet_Test:Test_GetSalePrice_NonZero()
  local PlanetBaseCls = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Planets/lc_B_PlanetBase")
  local planet = PlanetBaseCls.New({
    Type = ePlanetType.Jupiter,
    Quality = 2,
    BuyPrice = 10,
    SellPrice = 5,
    TargetHandType = 1
  })
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("\232\135\170\229\174\154\228\185\137\230\152\159\231\144\131\231\137\140-GetSalePrice=5", 5, planet:GetSalePrice()) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_Planet_Test:Test_Sell_SaleZero_ViaGameManager()
  local gm = self.UnitTestSubSystem:CreateGameManager()
  local initialMoney = gm.CurrentMoney
  table.insert(gm.ConsumableSlots, {
    Type = "Planet",
    Data = {
      PlanetType = ePlanetType.Mercury,
      Price = 1,
      Sale = 0
    }
  })
  local success, salePrice = gm:SellConsumable(1)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertTrue("\229\135\186\229\148\174\230\152\159\231\144\131\231\137\140(Sale=0)-\230\136\144\229\138\159", success) and self.UnitTestSubSystem:AssertEqual("\229\135\186\229\148\174\230\152\159\231\144\131\231\137\140(Sale=0)-\229\148\174\228\187\183", 0, salePrice) and self.UnitTestSubSystem:AssertEqual("\229\135\186\229\148\174\230\152\159\231\144\131\231\137\140(Sale=0)-\233\135\145\233\146\177\228\184\141\229\143\152", initialMoney, gm.CurrentMoney) and self.UnitTestSubSystem:AssertEqual("\229\135\186\229\148\174\230\152\159\231\144\131\231\137\140(Sale=0)-\230\167\189\228\189\141\233\135\138\230\148\190", 0, #gm.ConsumableSlots) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_Planet_Test:Test_Sell_SaleNonZero_ViaGameManager()
  local gm = self.UnitTestSubSystem:CreateGameManager()
  local initialMoney = gm.CurrentMoney
  table.insert(gm.ConsumableSlots, {
    Type = "Planet",
    Data = {
      PlanetType = ePlanetType.Jupiter,
      Price = 5,
      Sale = 3
    }
  })
  local success, salePrice = gm:SellConsumable(1)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertTrue("\229\135\186\229\148\174\230\152\159\231\144\131\231\137\140(Sale=3)-\230\136\144\229\138\159", success) and self.UnitTestSubSystem:AssertEqual("\229\135\186\229\148\174\230\152\159\231\144\131\231\137\140(Sale=3)-\229\148\174\228\187\183", 3, salePrice) and self.UnitTestSubSystem:AssertEqual("\229\135\186\229\148\174\230\152\159\231\144\131\231\137\140(Sale=3)-\233\135\145\233\146\177\229\162\158\229\138\160", initialMoney + 3, gm.CurrentMoney) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_Planet_Test:Test_Sell_InvalidSlot()
  local gm = self.UnitTestSubSystem:CreateGameManager()
  local success = gm:SellConsumable(1)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertTrue("\229\135\186\229\148\174\230\151\160\230\149\136\230\167\189\228\189\141-\229\164\177\232\180\165", not success) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_Planet_Test:Test_Sell_CorrectSlotIndex()
  local gm = self.UnitTestSubSystem:CreateGameManager()
  local initialMoney = gm.CurrentMoney
  table.insert(gm.ConsumableSlots, {
    Type = "Planet",
    Data = {
      PlanetType = ePlanetType.Mercury,
      Price = 1,
      Sale = 0
    }
  })
  table.insert(gm.ConsumableSlots, {
    Type = "Planet",
    Data = {
      PlanetType = ePlanetType.Jupiter,
      Price = 5,
      Sale = 4
    }
  })
  local success, salePrice = gm:SellConsumable(2)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertTrue("\230\140\137\231\180\162\229\188\149\229\135\186\229\148\174-\230\136\144\229\138\159", success) and self.UnitTestSubSystem:AssertEqual("\230\140\137\231\180\162\229\188\149\229\135\186\229\148\174-\230\173\163\231\161\174\229\148\174\228\187\183", 4, salePrice) and self.UnitTestSubSystem:AssertEqual("\230\140\137\231\180\162\229\188\149\229\135\186\229\148\174-\229\137\169\228\189\1531\228\184\170\230\167\189\228\189\141", 1, #gm.ConsumableSlots) and self.UnitTestSubSystem:AssertEqual("\230\140\137\231\180\162\229\188\149\229\135\186\229\148\174-\229\137\169\228\189\153\230\167\189\228\189\141\228\184\186Mercury", ePlanetType.Mercury, gm.ConsumableSlots[1].Data.PlanetType) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_Planet_Test:RunAllTests()
  _SP.Logger.LogFormat("[Balatro_Info] ========== \230\152\159\231\144\131\231\137\140\229\135\186\229\148\174\229\141\149\229\133\131\230\181\139\232\175\149\229\188\128\229\167\139 ==========")
  self:Test_GetSalePrice_Zero()
  self:Test_GetSalePrice_NonZero()
  self:Test_Sell_SaleZero_ViaGameManager()
  self:Test_Sell_SaleNonZero_ViaGameManager()
  self:Test_Sell_InvalidSlot()
  self:Test_Sell_CorrectSlotIndex()
  local passRate = self.PassedTests / self.TotalTests * 100
  _SP.Logger.LogFormat("[Balatro_Info] ========== \230\181\139\232\175\149\229\174\140\230\136\144 ==========\n\230\128\187\232\174\161: %d | \233\128\154\232\191\135: %d | \229\164\177\232\180\165: %d | \233\128\154\232\191\135\231\142\135: %.1f%%", self.TotalTests, self.PassedTests, self.TotalTests - self.PassedTests, passRate)
  return self.PassedTests == self.TotalTests
end

return _SP.LuaClass(lc_B_Planet_Test)
