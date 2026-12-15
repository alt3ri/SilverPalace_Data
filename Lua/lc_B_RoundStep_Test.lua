local lc_B_RoundStep_Test = {}
local ScorePlayerCls = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/lc_B_ScorePlayer")
local ScoreCalculator = require("Module/CommonSubModule/SubModule_Balatro/Logics/lc_B_ScoreCalculator")
local LCGRandomCls = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/lc_B_LCGRandom")
local eHand = _SP.DataManager.DataEnumTypeConfig.EBalatroPorkerHand
local eSuit = _SP.DataManager.DataEnumTypeConfig.EBalatroPorkerSuit
local eBuff = _SP.DataManager.DataEnumTypeConfig.EBalatroPorkerBuff
local eJoker = _SP.DataManager.DataEnumTypeConfig.EBalatroJokerType

function lc_B_RoundStep_Test:OnConstruct(UnitTestSubSys)
  local SubModuleConfig = UnitTestSubSys.ParentSubModule.SubModuleConfig
  self.Config = SubModuleConfig
  self.UnitTestSubSystem = UnitTestSubSys
  self.LCGRandom = LCGRandomCls.New()
  self.Calculator = ScoreCalculator.New(self.LCGRandom, true)
end

local GameManagerCls = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/lc_B_GameManager")

function lc_B_RoundStep_Test:CreateGameManager()
  local lcgRandom = LCGRandomCls.New(42)
  return GameManagerCls.New(lcgRandom, self.Config)
end

function lc_B_RoundStep_Test:StepRunner(cards, jokers, handLevels, heldCards)
  local _, _, _, steps = self.Calculator:CalculateWithSteps(self:CreateGameManager(), self.Config, cards, jokers, handLevels, heldCards or {})
  local player = ScorePlayerCls.New(steps)
  player:PrintReplay()
end

function lc_B_RoundStep_Test:Scene01_Straight_FibonacciJoker()
  local cards = {
    self.UnitTestSubSystem:CreateCard(eSuit.Clubs, 1),
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 2),
    self.UnitTestSubSystem:CreateCard(eSuit.Diamonds, 3),
    self.UnitTestSubSystem:CreateCard(eSuit.Spades, 4),
    self.UnitTestSubSystem:CreateCard(eSuit.Clubs, 5)
  }
  local jokers = {
    self.UnitTestSubSystem:CreateJoker(eJoker.Fibonacci)
  }
  self:StepRunner(cards, jokers, self.UnitTestSubSystem:DefaultHandLevels())
end

function lc_B_RoundStep_Test:Scene02_MultiJoker_ThreeOfAKind()
  local cards = {
    self.UnitTestSubSystem:CreateCard(eSuit.Diamonds, 3),
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 3),
    self.UnitTestSubSystem:CreateCard(eSuit.Spades, 3)
  }
  local jokers = {
    self.UnitTestSubSystem:CreateJoker(eJoker.EccentricJoker),
    self.UnitTestSubSystem:CreateJoker(eJoker.GreedJoker),
    self.UnitTestSubSystem:CreateJoker(eJoker.ScoreMultiplier)
  }
  self:StepRunner(cards, jokers, self.UnitTestSubSystem:DefaultHandLevels())
end

function lc_B_RoundStep_Test:Scene03_MultiJoker_Flush_Tribe_Zany_Photograph()
  local cards = {
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 2),
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 9),
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 1),
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 11),
    self.UnitTestSubSystem:CreateCard(eSuit.Hearts, 12)
  }
  local jokers = {
    self.UnitTestSubSystem:CreateJoker(eJoker.TheBanner),
    self.UnitTestSubSystem:CreateJoker(eJoker.FailedStandUp)
  }
  self:StepRunner(cards, jokers, self.UnitTestSubSystem:DefaultHandLevels())
end

function lc_B_RoundStep_Test:Scene11_UserSetting_Test()
  local jokers = {
    33,
    1,
    9,
    16,
    7
  }
  local joker_objs = {}
  for _, joker_id in ipairs(jokers) do
    table.insert(joker_objs, self.UnitTestSubSystem:CreateJoker(joker_id))
  end
  local cards = {
    self.UnitTestSubSystem:CreateCard(eSuit.Diamonds, 9),
    self.UnitTestSubSystem:CreateCard(eSuit.Clubs, 6),
    self.UnitTestSubSystem:CreateCard(eSuit.Clubs, 11),
    self.UnitTestSubSystem:CreateCard(eSuit.Spades, 11),
    self.UnitTestSubSystem:CreateCard(eSuit.Clubs, 12)
  }
  self:StepRunner(cards, joker_objs, self.UnitTestSubSystem:DefaultHandLevels())
end

function lc_B_RoundStep_Test:RunAllTests()
  _SP.Logger.LogFormat("[Balatro_Info] ========== \229\175\185\229\177\128\232\175\166\230\131\133\229\155\158\230\148\190\230\181\139\232\175\149\229\188\128\229\167\139 ==========")
  self:Scene01_Straight_FibonacciJoker()
  self:Scene02_MultiJoker_ThreeOfAKind()
  self:Scene03_MultiJoker_Flush_Tribe_Zany_Photograph()
  self:Scene11_UserSetting_Test()
  _SP.Logger.LogFormat("[Balatro_Info] ========== \229\175\185\229\177\128\232\175\166\230\131\133\229\155\158\230\148\190\230\181\139\232\175\149\231\187\147\230\157\159 ==========")
end

return _SP.LuaClass(lc_B_RoundStep_Test)
