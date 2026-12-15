local s_CSM_B_UnitTest = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local ScoreCalculator = require("Module/CommonSubModule/SubModule_Balatro/Logics/lc_B_ScoreCalculator")
local Poker = require("Module/CommonSubModule/SubModule_Balatro/Logics/lc_B_Poker")
local JokerFactoryCls = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_JokerFactory")
local ConsumableFactoryCls = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/lc_B_ConsumableFactory")
local GameManagerCls = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/lc_B_GameManager")
local LCGRandomCls = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/lc_B_LCGRandom")
local ScorePlayerCls = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/lc_B_ScorePlayer")

function s_CSM_B_UnitTest:OnConstruct()
end

function s_CSM_B_UnitTest:OnInitialize()
  self.HandRecognizerTest = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/UnitTest/lc_B_HandRecognizer_Test").New(self)
  self.JokerTest = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/UnitTest/lc_B_Joker_Test").New(self)
  self.ScoreCalculatorTest = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/UnitTest/lc_B_ScoreCalculator_Test").New(self)
  self.TarotTest = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/UnitTest/lc_B_Tarot_Test").New(self)
  self.RealCaseTest = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/UnitTest/lc_B_RealCase_Test").New(self)
  self.RoundStepTest = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/UnitTest/lc_B_RoundStep_Test").New(self)
  self.PlanetTest = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/UnitTest/lc_B_Planet_Test").New(self)
  self.SpectralTest = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/UnitTest/lc_B_Spectral_Test").New(self)
  self.EditionTest = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/UnitTest/lc_B_Edition_Test").New(self)
  self.JokerEditionTest = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/UnitTest/lc_B_JokerEdition_Test").New(self)
  self.LevelEffectTest = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/UnitTest/lc_B_LevelEffect_Test").New(self)
  self.HellModeTest = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/UnitTest/lc_B_HellMode_Test").New(self)
  self.ScorePlayerTest = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/UnitTest/lc_B_ScorePlayer_Test").New(self)
  self.LiveEventTest = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/UnitTest/lc_B_LiveEvent_Test").New(self)
  self.SetupPhaseTest = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/UnitTest/lc_B_SetupPhase_Test").New(self)
  self.ScoreAnimDirectorTest = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/UnitTest/lc_B_ScoreAnimDirector_Test").New(self)
  self.BlindEndAnimDirectorTest = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/UnitTest/lc_B_BlindEndAnimDirector_Test").New(self)
  self.ReorderJokersTest = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/UnitTest/lc_B_ReorderJokers_Test").New(self)
  self.LCGRandom = LCGRandomCls.New(42)
  self.JokerFactory = JokerFactoryCls.New(self.LCGRandom, self.ParentSubModule.SubModuleConfig)
  self.ConsumableFactory = ConsumableFactoryCls.New(self.ParentSubModule.SubModuleConfig)
  self.Calculator = ScoreCalculator.New(self.LCGRandom, self.ParentSubModule.bEnableDebug)
end

function s_CSM_B_UnitTest:RunAllTests()
  self:RunHandRecognizerTest()
  self:RunScoreCalculatorTest()
  self:RunTarotTest()
  self:RunPlanetTest()
  self:RunSpectralTest()
  self:RunEditionTest()
  self:RunJokerEditionTest()
  self:RunLevelEffectTest()
  self:RunHellModeTest()
  self:RunRealCaseTest()
  self:RunStepTest()
  self:RunScorePlayerTest()
  self:RunHookRefactorTest()
  self:RunLiveEventTest()
  self:RunSetupPhaseTest()
  self:RunScoreAnimDirectorTest()
  self:RunBlindEndAnimDirectorTest()
  self:RunReorderJokersTest()
end

function s_CSM_B_UnitTest:RunReorderJokersTest()
  self.ReorderJokersTest:RunAllTests()
end

function s_CSM_B_UnitTest:RunScoreAnimDirectorTest()
  self.ScoreAnimDirectorTest:RunAllTests()
end

function s_CSM_B_UnitTest:RunBlindEndAnimDirectorTest()
  self.BlindEndAnimDirectorTest:RunAllTests()
end

function s_CSM_B_UnitTest:RunScorePlayerTest()
  self.ScorePlayerTest:RunAllTests()
end

function s_CSM_B_UnitTest:RunHookRefactorTest()
end

function s_CSM_B_UnitTest:RunLiveEventTest()
  self.LiveEventTest:RunAllTests()
end

function s_CSM_B_UnitTest:RunSetupPhaseTest()
  self.SetupPhaseTest:RunAllTests()
end

function s_CSM_B_UnitTest:RunJokerEditionTest()
  self.JokerEditionTest:RunAllTests()
end

function s_CSM_B_UnitTest:RunLevelEffectTest()
  self.LevelEffectTest:RunAllTests()
end

function s_CSM_B_UnitTest:RunHellModeTest()
  self.HellModeTest:RunAllTests()
end

function s_CSM_B_UnitTest:RunHandRecognizerTest()
  self.HandRecognizerTest:RunAllTests()
end

function s_CSM_B_UnitTest:RunJokerTest()
  self.JokerTest:RunAllTests()
end

function s_CSM_B_UnitTest:RunScoreCalculatorTest()
  self.ScoreCalculatorTest:RunAllTests()
end

function s_CSM_B_UnitTest:RunTarotTest()
  self.TarotTest:RunAllTests()
end

function s_CSM_B_UnitTest:RunRealCaseTest()
  self.RealCaseTest:RunAllTests()
end

function s_CSM_B_UnitTest:RunStepTest()
  self.RoundStepTest:RunAllTests()
end

function s_CSM_B_UnitTest:RunPlanetTest()
  self.PlanetTest:RunAllTests()
end

function s_CSM_B_UnitTest:RunSpectralTest()
  self.SpectralTest:RunAllTests()
end

function s_CSM_B_UnitTest:RunEditionTest()
  self.EditionTest:RunAllTests()
end

function s_CSM_B_UnitTest:CreateGameManager(effectIDs)
  local lcgRandom = LCGRandomCls.New(42)
  return GameManagerCls.New(lcgRandom, self.ParentSubModule.SubModuleConfig, 0, 1, false, effectIDs)
end

function s_CSM_B_UnitTest:CreatePlanet(planetType)
  local planetsTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_BalatroPlanetsTable)
  if not planetsTable then
    return nil
  end
  for _, cfg in pairs(planetsTable) do
    if cfg.Type == planetType then
      return self.ConsumableFactory:CreateConsumable(_SP.DataManager.DataEnumTypeConfig.EBalatroShopItemType.Planet, cfg)
    end
  end
  return nil
end

function s_CSM_B_UnitTest:OnCoreTick(deltaTime)
  if self.player and not self.player:IsFinished() then
    self.player:Tick(deltaTime)
  elseif self.player then
    self.player = nil
  end
end

function s_CSM_B_UnitTest:CreateCard(suit, number, buff)
  local p = Poker.New(number, suit)
  if buff then
    p:ApplyBuff(buff)
  end
  return p
end

function s_CSM_B_UnitTest:CreateJoker(jokerType)
  local jokersTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_BalatroJokersTable)
  local cfg
  if jokersTable then
    for _, c in pairs(jokersTable) do
      if c.Type == jokerType then
        cfg = c
        break
      end
    end
  end
  if cfg then
    return self.JokerFactory:CreateJoker(cfg.ID)
  end
  if not self.JokerFactory:GetJokerClass(jokerType) then
    _SP.Logger.LogWarn(string.format("[UnitTest] CreateJoker: \230\158\154\228\184\190\229\128\188 %s \230\151\162\230\151\160\233\133\141\231\189\174\232\161\140\228\185\159\230\151\160\229\174\158\231\142\176\231\177\187\239\188\140\232\191\148\229\155\158 nil", tostring(jokerType)))
    return nil
  end
  local fakeConfig = {
    ID = 0,
    Type = jokerType,
    Quality = 1,
    BuyPrice = {0},
    SellPrice = {0},
    Params = {},
    CardName = 0,
    DescID = 0
  }
  local jokerClass = self.JokerFactory:GetJokerClass(jokerType)
  return jokerClass.New(fakeConfig, self.LCGRandom)
end

function s_CSM_B_UnitTest:CreateTarot(tarotData)
  return self.ConsumableFactory:CreateConsumable(_SP.DataManager.DataEnumTypeConfig.EBalatroShopItemType.Tarot, tarotData)
end

function s_CSM_B_UnitTest:CreateSpectral(spectralType)
  local spectralsTable = self.ParentSubModule.SubModuleConfig.SpectralsTable
  for _, cfg in ipairs(spectralsTable) do
    if cfg.Type == spectralType then
      return self.ConsumableFactory:CreateConsumable(_SP.DataManager.DataEnumTypeConfig.EBalatroShopItemType.Spectral, {
        SpectralType = cfg.Type,
        Quality = cfg.Quality,
        Price = cfg.Price,
        Sale = cfg.Sale
      })
    end
  end
  return nil
end

function s_CSM_B_UnitTest:Calculate(Cards, Jokers, HandLevels, HeldCards)
  local Config = self.ParentSubModule.SubModuleConfig
  local gm = self:CreateGameManager()
  for _, joker in ipairs(Jokers or {}) do
    table.insert(gm.JokerSlots, joker)
  end
  local score, d1, d2, steps = self.Calculator:CalculateWithSteps(gm, Config, Cards, Jokers, HandLevels, HeldCards or {})
  self._lastSteps = steps
  return score, d1, d2, steps
end

function s_CSM_B_UnitTest:_DumpStepsOnFail()
  if not self._lastSteps or 0 == #self._lastSteps then
    return
  end
  ScorePlayerCls.New(self._lastSteps):PrintReplay()
  self._lastSteps = nil
end

function s_CSM_B_UnitTest:AssertEqual(testName, expected, actual)
  if expected == actual then
    return true
  else
    _SP.Logger.LogFormat("[Balatro_Info] [\226\156\151] %s \229\164\177\232\180\165 - \230\156\159\230\156\155: %s, \229\174\158\233\153\133: %s", testName, tostring(expected), tostring(actual))
    self:_DumpStepsOnFail()
    return false
  end
end

function s_CSM_B_UnitTest:AssertTrue(testName, condition, message)
  if condition then
    return true
  else
    if message then
      _SP.Logger.LogFormat("[Balatro_Info] [\226\156\151] %s \229\164\177\232\180\165 - %s", testName, message)
    else
      _SP.Logger.LogFormat("[Balatro_Info] [\226\156\151] %s \229\164\177\232\180\165", testName)
    end
    return false
  end
end

function s_CSM_B_UnitTest:AssertNearEqual(testName, expected, actual, tolerance)
  tolerance = tolerance or 0.001
  local diff = math.abs(expected - actual)
  if tolerance >= diff then
    return true
  else
    _SP.Logger.LogFormat("[Balatro_Info] [\226\156\151] %s \229\164\177\232\180\165 - \230\156\159\230\156\155: %.2f, \229\174\158\233\153\133: %.2f, \229\183\174\229\128\188: %.2f", testName, expected, actual, diff)
    self:_DumpStepsOnFail()
    return false
  end
end

function s_CSM_B_UnitTest:DefaultHandLevels()
  local t = {}
  for i = 1, 13 do
    t[i] = 1
  end
  return t
end

function s_CSM_B_UnitTest:GetHandBase(handType, level)
  level = level or 1
  local handCfgs = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_BalatroHandsTable)
  if not handCfgs then
    return 1, 1
  end
  for _, cfg in pairs(handCfgs) do
    if cfg.Type == handType then
      local baseChips = cfg.Score + cfg.GrowthScore * (level - 1)
      local baseMult = cfg.Rate + cfg.GrowthRate * (level - 1)
      return baseChips, baseMult
    end
  end
  return 1, 1
end

function s_CSM_B_UnitTest:GetBuffValues()
  local gc = self.ParentSubModule.SubModuleConfig.GameConstants
  return gc.BonusCardChips, gc.MultCardBonus, gc.GlassCardMultiplier, gc.SteelCardMultiplier, gc.StoneCardChips
end

return s_CSM_B_UnitTest
