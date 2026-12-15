local lc_B_LevelEffect_Test = {}
local ELE = _SP.DataManager.DataEnumTypeConfig.EBalatroLevelEffect
local LevelEffectFactory = require("Module/CommonSubModule/SubModule_Balatro/Logics/LevelEffects/lc_B_LevelEffectFactory")

function lc_B_LevelEffect_Test:OnConstruct(UnitTestSubSys)
  self.TotalTests = 0
  self.PassedTests = 0
  self.UnitTestSubSystem = UnitTestSubSys
  self.Config = UnitTestSubSys.ParentSubModule.SubModuleConfig
end

function lc_B_LevelEffect_Test:Test_BlueNotes_DiscardsModifier()
  local effects = LevelEffectFactory.CreateAll({
    ELE.BlueNotes
  }, nil)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("\232\147\157\230\179\168\229\174\158\228\190\139\230\149\176 = 1", 1, #effects) and self.UnitTestSubSystem:AssertEqual("\232\147\157\230\179\168 GetDiscardsModifier = -1", -1, effects[1]:GetDiscardsModifier()) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_LevelEffect_Test:Test_Factory_IgnoreNone()
  local effects = LevelEffectFactory.CreateAll({
    0,
    ELE.BlueNotes,
    0
  }, nil)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("0 \229\141\160\228\189\141\232\162\171\229\191\189\231\149\165\239\188\140\228\187\133\232\147\157\230\179\168 1 \228\184\170", 1, #effects) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_LevelEffect_Test:Test_Factory_IgnoreUnknown()
  local effects = LevelEffectFactory.CreateAll({
    ELE.RedNotes,
    ELE.BlueNotes
  }, nil)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("\230\156\170\230\179\168\229\134\140 effect \232\183\179\232\191\135\239\188\140\232\147\157\230\179\168\228\191\157\231\149\153", 1, #effects) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_LevelEffect_Test:Test_BlueNotes_InGameManager()
  local gm = self.UnitTestSubSystem:CreateGameManager({
    ELE.BlueNotes
  })
  local baseDiscards = self.Config.GameConstants.InitialDiscards
  local computed = gm:_ComputeInitialDiscards()
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual(string.format("\232\147\157\230\179\168\228\184\139 _ComputeInitialDiscards = base(%d) - 1", baseDiscards), baseDiscards - 1, computed) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_LevelEffect_Test:Test_BlueNotes_StackedClampZero()
  local baseDiscards = self.Config.GameConstants.InitialDiscards
  local effectIDs = {}
  for _ = 1, baseDiscards + 1 do
    table.insert(effectIDs, ELE.BlueNotes)
  end
  local gm = self.UnitTestSubSystem:CreateGameManager(effectIDs)
  local computed = gm:_ComputeInitialDiscards()
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("\232\191\135\233\135\143\232\147\157\230\179\168\229\143\160\229\138\160\231\187\147\230\158\156\233\146\179\229\136\182\228\184\186 0\239\188\136\228\184\141\228\184\186\232\180\159\239\188\137", 0, computed) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_LevelEffect_Test:Test_NoEffect_BackwardsCompat()
  local gm = self.UnitTestSubSystem:CreateGameManager(nil)
  local baseDiscards = self.Config.GameConstants.InitialDiscards
  local computed = gm:_ComputeInitialDiscards()
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("\230\151\160 effect \230\151\182\229\188\131\231\137\140 = base", baseDiscards, computed) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_LevelEffect_Test:RunAllTests()
  _SP.Logger.LogFormat("[Balatro_Info] ========== \229\133\179\229\141\161\231\142\175\229\162\131\230\149\136\230\158\156\229\141\149\229\133\131\230\181\139\232\175\149\229\188\128\229\167\139 ==========")
  self:Test_BlueNotes_DiscardsModifier()
  self:Test_Factory_IgnoreNone()
  self:Test_Factory_IgnoreUnknown()
  self:Test_BlueNotes_InGameManager()
  self:Test_BlueNotes_StackedClampZero()
  self:Test_NoEffect_BackwardsCompat()
  local passRate = self.PassedTests / self.TotalTests * 100
  _SP.Logger.LogFormat("[Balatro_Info] ========== \230\181\139\232\175\149\229\174\140\230\136\144 ==========\n\230\128\187\232\174\161: %d | \233\128\154\232\191\135: %d | \229\164\177\232\180\165: %d | \233\128\154\232\191\135\231\142\135: %.1f%%", self.TotalTests, self.PassedTests, self.TotalTests - self.PassedTests, passRate)
  return self.PassedTests == self.TotalTests
end

return _SP.LuaClass(lc_B_LevelEffect_Test)
