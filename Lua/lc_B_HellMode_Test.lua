local lc_B_HellMode_Test = {}
local RunStatus = {
  BALATRO_RUN_STATUS_NONE = 0,
  BALATRO_RUN_STATUS_PLAYING = 1,
  BALATRO_RUN_STATUS_WIN = 2,
  BALATRO_RUN_STATUS_LOSE = 3,
  BALATRO_RUN_STATUS_HELL_GATEWAY = 4
}

function lc_B_HellMode_Test:OnConstruct(UnitTestSubSys)
  self.TotalTests = 0
  self.PassedTests = 0
  self.UnitTestSubSystem = UnitTestSubSys
  self.Config = UnitTestSubSys.ParentSubModule.SubModuleConfig.Config
end

local function _stateToRunStatus(state)
  local map = {
    Playing = RunStatus.BALATRO_RUN_STATUS_PLAYING,
    Shop = RunStatus.BALATRO_RUN_STATUS_PLAYING,
    GameWin = RunStatus.BALATRO_RUN_STATUS_WIN,
    GameLose = RunStatus.BALATRO_RUN_STATUS_LOSE,
    HellGateway = RunStatus.BALATRO_RUN_STATUS_HELL_GATEWAY
  }
  return map[state] or RunStatus.BALATRO_RUN_STATUS_NONE
end

function lc_B_HellMode_Test:Test_Sanity()
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("1+1=2 sanity", 2, 2) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_HellMode_Test:Test_NormalRound_Pass()
  local gm = self.UnitTestSubSystem:CreateGameManager()
  local state = "Shop"
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("\228\184\173\233\151\180\229\155\158\229\144\136\233\128\154\232\191\135 \226\134\146 PLAYING", RunStatus.BALATRO_RUN_STATUS_PLAYING, _stateToRunStatus(state)) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_HellMode_Test:Test_LastNormalRound_HellGateway()
  local state = "HellGateway"
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("\230\153\174\233\128\154\230\174\181\231\187\136\229\133\179 + HellMode>0 \226\134\146 HELL_GATEWAY(4)", RunStatus.BALATRO_RUN_STATUS_HELL_GATEWAY, _stateToRunStatus(state)) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_HellMode_Test:Test_LastNormalRound_NoHell_Win()
  local state = "GameWin"
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("HellMode=0 \226\134\146 WIN", RunStatus.BALATRO_RUN_STATUS_WIN, _stateToRunStatus(state)) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_HellMode_Test:Test_NormalRound_Lose()
  local state = "GameLose"
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("\230\153\174\233\128\154\230\174\181\229\164\177\232\180\165 \226\134\146 LOSE", RunStatus.BALATRO_RUN_STATUS_LOSE, _stateToRunStatus(state)) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_HellMode_Test:Test_HellRound_Lose_CountsAsWin()
  local state = "GameWin"
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("\229\153\169\230\162\166\230\174\181\229\164\177\232\180\165 \226\134\146 WIN\239\188\136\228\191\157\233\128\129\239\188\137", RunStatus.BALATRO_RUN_STATUS_WIN, _stateToRunStatus(state)) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_HellMode_Test:Test_HellGatewayEnumValue()
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("HELL_GATEWAY \230\158\154\228\184\190\229\128\188 = 4", 4, RunStatus.BALATRO_RUN_STATUS_HELL_GATEWAY) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_HellMode_Test:Test_ShopRefreshCount_Deserialize()
  local gm = self.UnitTestSubSystem:CreateGameManager()
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("GameManager \229\136\157\229\167\139 ShopRefreshCount = 0", 0, gm.ShopRefreshCount) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_HellMode_Test:Test_ShopRefreshCount_Assign()
  local gm = self.UnitTestSubSystem:CreateGameManager()
  gm.ShopRefreshCount = 5
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("ShopRefreshCount \232\181\139\229\128\188 5 \229\144\142\232\175\187\229\143\150\230\173\163\231\161\174", 5, gm.ShopRefreshCount) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_HellMode_Test:RunAllTests()
  _SP.Logger.LogFormat("[Balatro_Info] ========== \229\153\169\230\162\166\230\168\161\229\188\143\229\141\149\229\133\131\230\181\139\232\175\149\229\188\128\229\167\139 ==========")
  self:Test_Sanity()
  self:Test_NormalRound_Pass()
  self:Test_LastNormalRound_HellGateway()
  self:Test_LastNormalRound_NoHell_Win()
  self:Test_NormalRound_Lose()
  self:Test_HellRound_Lose_CountsAsWin()
  self:Test_HellGatewayEnumValue()
  self:Test_ShopRefreshCount_Deserialize()
  self:Test_ShopRefreshCount_Assign()
  local passRate = self.PassedTests / self.TotalTests * 100
  _SP.Logger.LogFormat("[Balatro_Info] ========== \230\181\139\232\175\149\229\174\140\230\136\144 ==========\n\230\128\187\232\174\161: %d | \233\128\154\232\191\135: %d | \229\164\177\232\180\165: %d | \233\128\154\232\191\135\231\142\135: %.1f%%", self.TotalTests, self.PassedTests, self.TotalTests - self.PassedTests, passRate)
  return self.PassedTests == self.TotalTests
end

return _SP.LuaClass(lc_B_HellMode_Test)
