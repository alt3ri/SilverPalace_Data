local lc_B_JokerEdition_Test = _SP.LuaClass("lc_B_JokerEdition_Test")
local lc_B_JokerBase = require("Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_JokerBase")

function lc_B_JokerEdition_Test:OnConstruct(UnitTestSubSys)
  self.TotalTests = 0
  self.PassedTests = 0
  self.UnitTestSubSystem = UnitTestSubSys
end

function lc_B_JokerEdition_Test:Test_PickPrice_ArrayByIndex()
  local arr = {
    5,
    7,
    8,
    10,
    10
  }
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("Edition=1 \229\143\150 [1]=5", 5, lc_B_JokerBase._PickPriceByEdition(arr, 1)) and self.UnitTestSubSystem:AssertEqual("Edition=2 \229\143\150 [2]=7", 7, lc_B_JokerBase._PickPriceByEdition(arr, 2)) and self.UnitTestSubSystem:AssertEqual("Edition=3 \229\143\150 [3]=8", 8, lc_B_JokerBase._PickPriceByEdition(arr, 3)) and self.UnitTestSubSystem:AssertEqual("Edition=5 \229\143\150 [5]=10", 10, lc_B_JokerBase._PickPriceByEdition(arr, 5)) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_JokerEdition_Test:Test_PickPrice_OutOfRangeFallback()
  local arr = {
    5,
    7,
    8,
    10,
    10
  }
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("Edition=6 \232\182\138\231\149\140\229\155\158\233\128\128 [1]=5", 5, lc_B_JokerBase._PickPriceByEdition(arr, 6)) and self.UnitTestSubSystem:AssertEqual("Edition=nil \229\155\158\233\128\128 [1]=5", 5, lc_B_JokerBase._PickPriceByEdition(arr, nil)) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_JokerEdition_Test:Test_PickPrice_NumberCompat()
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("number \231\155\180\232\191\148", 5, lc_B_JokerBase._PickPriceByEdition(5, 2)) and self.UnitTestSubSystem:AssertEqual("0 \231\155\180\232\191\148", 0, lc_B_JokerBase._PickPriceByEdition(0, 5)) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_JokerEdition_Test:Test_PickPrice_NilFallback()
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("nil \228\187\183\230\160\188\232\191\148\229\155\158 0", 0, lc_B_JokerBase._PickPriceByEdition(nil, 1)) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_JokerEdition_Test:Test_Factory_PassEditionThroughOnConstruct()
  local eEdition = _SP.DataManager.DataEnumTypeConfig.EBalatroJokerEdition
  local jokersTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_BalatroJokersTable)
  local cfg = jokersTable and jokersTable[1]
  if not cfg then
    _SP.Logger.LogCfgError("P_BalatroJokersTable", nil, nil, "Test_Factory_PassEditionThroughOnConstruct skipped: id=1 \228\184\141\229\173\152\229\156\168")
    return
  end
  local foilJoker = self.UnitTestSubSystem.JokerFactory:CreateJoker(1, eEdition.Foil)
  local negJoker = self.UnitTestSubSystem.JokerFactory:CreateJoker(1, eEdition.Negative)
  local normalJoker = self.UnitTestSubSystem.JokerFactory:CreateJoker(1)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertTrue("Foil Joker \229\136\155\229\187\186\230\136\144\229\138\159", nil ~= foilJoker) and self.UnitTestSubSystem:AssertTrue("Negative Joker \229\136\155\229\187\186\230\136\144\229\138\159", nil ~= negJoker) and self.UnitTestSubSystem:AssertTrue("Normal Joker \229\136\155\229\187\186\230\136\144\229\138\159", nil ~= normalJoker) and self.UnitTestSubSystem:AssertEqual("Foil joker.Edition", eEdition.Foil, foilJoker.Edition) and self.UnitTestSubSystem:AssertEqual("Negative joker.Edition", eEdition.Negative, negJoker.Edition) and self.UnitTestSubSystem:AssertEqual("Normal joker.Edition \233\187\152\232\174\164 1", 1, normalJoker.Edition) and self.UnitTestSubSystem:AssertTrue("Foil Price \230\152\175 number", type(foilJoker.Price) == "number") and self.UnitTestSubSystem:AssertTrue("Negative Price \230\152\175 number", type(negJoker.Price) == "number") and self.UnitTestSubSystem:AssertTrue("Foil SalePrice \230\152\175 number", "number" == type(foilJoker.SalePrice)) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_JokerEdition_Test:Test_NewJokers_FactoryDispatch()
  local eJoker = _SP.DataManager.DataEnumTypeConfig.EBalatroJokerType
  local newTypes = {
    eJoker.Doctor1,
    eJoker.HandLevelMult,
    eJoker.HandLevelUp,
    eJoker.SameHand,
    eJoker.HandGrow,
    eJoker.OneTurnKill,
    eJoker.Poor1,
    eJoker.Magic,
    eJoker.RefreshStronger2,
    eJoker.HandLevelChips
  }
  self.TotalTests = self.TotalTests + 1
  local allOk = true
  for _, jokerType in ipairs(newTypes) do
    local joker = self.UnitTestSubSystem:CreateJoker(jokerType)
    local typeName = _SP.FindValueKeyInTbl(eJoker, jokerType) or tostring(jokerType)
    if not self.UnitTestSubSystem:AssertTrue("\230\150\176Joker[" .. typeName .. "]\229\143\175\229\136\155\229\187\186", nil ~= joker) then
      allOk = false
    end
  end
  if allOk then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_JokerEdition_Test:RunAllTests()
  _SP.Logger.Log("===== lc_B_JokerEdition_Test \229\188\128\229\167\139 =====")
  self.TotalTests = 0
  self.PassedTests = 0
  self:Test_PickPrice_ArrayByIndex()
  self:Test_PickPrice_OutOfRangeFallback()
  self:Test_PickPrice_NumberCompat()
  self:Test_PickPrice_NilFallback()
  self:Test_Factory_PassEditionThroughOnConstruct()
  self:Test_NewJokers_FactoryDispatch()
  _SP.Logger.LogFormat("===== lc_B_JokerEdition_Test \231\187\147\230\157\159: %d / %d =====", self.PassedTests, self.TotalTests)
end

return lc_B_JokerEdition_Test
