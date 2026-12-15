local lc_B_HookRefactor_Test = {}
local Baselines = require("Module/CommonSubModule/SubModule_Balatro/UnitTest/Baselines/scoring_baselines")
local eSuit = _SP.DataManager.DataEnumTypeConfig.EBalatroPorkerSuit
local eHand = _SP.DataManager.DataEnumTypeConfig.EBalatroPorkerHand
local eBuff = _SP.DataManager.DataEnumTypeConfig.EBalatroPorkerBuff
local eJoker = _SP.DataManager.DataEnumTypeConfig.EBalatroJokerType
local eEd = _SP.DataManager.DataEnumTypeConfig.EBalatroJokerEdition

function lc_B_HookRefactor_Test:OnConstruct(UnitTestSubSys)
  self.TotalTests = 0
  self.PassedTests = 0
  self.UnitTestSubSystem = UnitTestSubSys
end

function lc_B_HookRefactor_Test:_GetCaseRunners()
  local us = self.UnitTestSubSystem
  return {
    Straight_Fibonacci = function()
      local cards = {
        us:CreateCard(eSuit.Clubs, 1),
        us:CreateCard(eSuit.Hearts, 2),
        us:CreateCard(eSuit.Diamonds, 3),
        us:CreateCard(eSuit.Spades, 4),
        us:CreateCard(eSuit.Clubs, 5)
      }
      local jokers = {
        us:CreateJoker(eJoker.Fibonacci)
      }
      local score, _, _, steps = us:Calculate(cards, jokers, us:DefaultHandLevels())
      return score, steps
    end,
    Flush_TheBanner_FailedStandUp = function()
      local cards = {
        us:CreateCard(eSuit.Hearts, 2),
        us:CreateCard(eSuit.Hearts, 9),
        us:CreateCard(eSuit.Hearts, 1),
        us:CreateCard(eSuit.Hearts, 11),
        us:CreateCard(eSuit.Hearts, 12)
      }
      local jokers = {
        us:CreateJoker(eJoker.TheBanner),
        us:CreateJoker(eJoker.FailedStandUp)
      }
      local score, _, _, steps = us:Calculate(cards, jokers, us:DefaultHandLevels())
      return score, steps
    end,
    GlassCard_BasicJoker = function()
      local cards = {
        us:CreateCard(eSuit.Spades, 1, eBuff.GlassCard),
        us:CreateCard(eSuit.Hearts, 1),
        us:CreateCard(eSuit.Diamonds, 1),
        us:CreateCard(eSuit.Clubs, 5),
        us:CreateCard(eSuit.Hearts, 9)
      }
      local jokers = {
        us:CreateJoker(eJoker.EccentricJoker)
      }
      local handLevels = us:DefaultHandLevels()
      handLevels[eHand.ThreeOfAKind] = 2
      local score, _, _, steps = us:Calculate(cards, jokers, handLevels)
      return score, steps
    end,
    Constellation_AfterPlanetUse = function()
      local cards = {
        us:CreateCard(eSuit.Diamonds, 5),
        us:CreateCard(eSuit.Diamonds, 6),
        us:CreateCard(eSuit.Diamonds, 7),
        us:CreateCard(eSuit.Diamonds, 8),
        us:CreateCard(eSuit.Diamonds, 9)
      }
      local constellation = us:CreateJoker(eJoker.Constellation)
      constellation:OnPlanetUsed()
      constellation:OnPlanetUsed()
      constellation:OnPlanetUsed()
      local handLevels = us:DefaultHandLevels()
      handLevels[eHand.StraightFlush] = 2
      local score, _, _, steps = us:Calculate(cards, {constellation}, handLevels)
      return score, steps
    end,
    Edition_Foil = function()
      local cards = {
        us:CreateCard(eSuit.Hearts, 1),
        us:CreateCard(eSuit.Hearts, 2),
        us:CreateCard(eSuit.Hearts, 3),
        us:CreateCard(eSuit.Hearts, 4),
        us:CreateCard(eSuit.Hearts, 5)
      }
      local joker = us:CreateJoker(eJoker.GreedJoker)
      joker.Edition = eEd.Foil
      local score, _, _, steps = us:Calculate(cards, {joker}, us:DefaultHandLevels())
      return score, steps
    end,
    Edition_Holographic = function()
      local cards = {
        us:CreateCard(eSuit.Hearts, 1),
        us:CreateCard(eSuit.Hearts, 2),
        us:CreateCard(eSuit.Hearts, 3),
        us:CreateCard(eSuit.Hearts, 4),
        us:CreateCard(eSuit.Hearts, 5)
      }
      local joker = us:CreateJoker(eJoker.GreedJoker)
      joker.Edition = eEd.Holographic
      local score, _, _, steps = us:Calculate(cards, {joker}, us:DefaultHandLevels())
      return score, steps
    end,
    Edition_Polychrome = function()
      local cards = {
        us:CreateCard(eSuit.Hearts, 1),
        us:CreateCard(eSuit.Hearts, 2),
        us:CreateCard(eSuit.Hearts, 3),
        us:CreateCard(eSuit.Hearts, 4),
        us:CreateCard(eSuit.Hearts, 5)
      }
      local joker = us:CreateJoker(eJoker.GreedJoker)
      joker.Edition = eEd.Polychrome
      local score, _, _, steps = us:Calculate(cards, {joker}, us:DefaultHandLevels())
      return score, steps
    end,
    HeldCardEffect_SteelCard = function()
      local cards = {
        us:CreateCard(eSuit.Hearts, 11),
        us:CreateCard(eSuit.Spades, 11)
      }
      local heldCards = {
        us:CreateCard(eSuit.Diamonds, 5, eBuff.SteelCard)
      }
      local score, _, _, steps = us:Calculate(cards, {}, us:DefaultHandLevels(), heldCards)
      return score, steps
    end,
    LuckyCard_MoneyAndMult = function()
      us.LCGRandom.seed = lc_B_HookRefactor_Test._FindLuckyDoubleHitSeed(us.LCGRandom)
      local cards = {
        us:CreateCard(eSuit.Diamonds, 11, eBuff.LuckyCard),
        us:CreateCard(eSuit.Spades, 11)
      }
      local score, _, _, steps = us:Calculate(cards, {}, us:DefaultHandLevels())
      return score, steps
    end,
    VampireJoker_DevourTwo = function()
      local vampire = us:CreateJoker(eJoker.Vampire)
      local cards = {
        us:CreateCard(eSuit.Spades, 1, eBuff.GlassCard),
        us:CreateCard(eSuit.Hearts, 1, eBuff.BonusCard),
        us:CreateCard(eSuit.Diamonds, 5),
        us:CreateCard(eSuit.Clubs, 9),
        us:CreateCard(eSuit.Spades, 13)
      }
      local score, _, _, steps = us:Calculate(cards, {vampire}, us:DefaultHandLevels())
      return score, steps
    end,
    GlassCard_Broken = function()
      us.LCGRandom.seed = lc_B_HookRefactor_Test._FindGlassBreakSeed(us.LCGRandom)
      local cards = {
        us:CreateCard(eSuit.Spades, 1, eBuff.GlassCard),
        us:CreateCard(eSuit.Hearts, 1),
        us:CreateCard(eSuit.Diamonds, 1),
        us:CreateCard(eSuit.Clubs, 5),
        us:CreateCard(eSuit.Hearts, 9)
      }
      local score, _, _, steps = us:Calculate(cards, {}, us:DefaultHandLevels())
      return score, steps
    end
  }
end

function lc_B_HookRefactor_Test._FindLuckyDoubleHitSeed(prototype)
  local LCG = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/lc_B_LCGRandom")
  if lc_B_HookRefactor_Test._cachedLuckyDoubleSeed then
    return lc_B_HookRefactor_Test._cachedLuckyDoubleSeed
  end
  for s = 1, 100000 do
    local r = LCG.New(s)
    local v1 = r:randomInt(10000)
    local v2 = r:randomInt(10000)
    if v1 <= 2000 and v2 <= 700 then
      lc_B_HookRefactor_Test._cachedLuckyDoubleSeed = s
      return s
    end
  end
  return 42
end

function lc_B_HookRefactor_Test._FindGlassBreakSeed(prototype)
  local LCG = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/lc_B_LCGRandom")
  if lc_B_HookRefactor_Test._cachedGlassBreakSeed then
    return lc_B_HookRefactor_Test._cachedGlassBreakSeed
  end
  for s = 1, 100000 do
    local r = LCG.New(s)
    local v = r:randomInt(100)
    if v <= 25 then
      lc_B_HookRefactor_Test._cachedGlassBreakSeed = s
      return s
    end
  end
  return 42
end

local function _Format(value)
  if nil == value then
    return "nil"
  end
  if type(value) == "boolean" then
    return tostring(value)
  end
  if type(value) == "number" then
    if value == math.floor(value) and math.abs(value) < 1.0E15 then
      return tostring(math.floor(value))
    end
    return string.format("%.6g", value)
  end
  if type(value) == "string" then
    return string.format("%q", value)
  end
  return "<?>"
end

local function _SerializeStep(step)
  local parts = {
    string.format("Phase=%s", _Format(step.Phase)),
    string.format("Type=%s", _Format(step.Type))
  }
  if step.ChipsDelta ~= nil then
    table.insert(parts, "ChipsDelta=" .. _Format(step.ChipsDelta))
  end
  if nil ~= step.MultDelta then
    table.insert(parts, "MultDelta=" .. _Format(step.MultDelta))
  end
  if nil ~= step.MultFactor then
    table.insert(parts, "MultFactor=" .. _Format(step.MultFactor))
  end
  if nil ~= step.IsBroken then
    table.insert(parts, "IsBroken=" .. _Format(step.IsBroken))
  end
  if nil ~= step.FinalScore then
    table.insert(parts, "FinalScore=" .. _Format(step.FinalScore))
  end
  if nil ~= step.MoneyBonus and 0 ~= step.MoneyBonus then
    table.insert(parts, "MoneyBonus=" .. _Format(step.MoneyBonus))
  end
  if nil ~= step.Joker then
    table.insert(parts, "hasJoker=true")
  end
  if nil ~= step.Card then
    table.insert(parts, "hasCard=true")
  end
  return "{ " .. table.concat(parts, ", ") .. " }"
end

function lc_B_HookRefactor_Test:_DumpCase(caseName, steps, finalScore)
  _SP.Logger.LogFormat("[Baseline_DUMP] \226\148\128\226\148\128\226\148\128\226\148\128\226\148\128 %s \226\148\128\226\148\128\226\148\128\226\148\128\226\148\128", caseName)
  _SP.Logger.LogFormat("[Baseline_DUMP] M.Cases.%s = {", caseName)
  _SP.Logger.LogFormat("[Baseline_DUMP]     expectedFinal = %s,", _Format(finalScore))
  _SP.Logger.LogFormat("[Baseline_DUMP]     expectedSteps = {")
  for _, step in ipairs(steps) do
    _SP.Logger.LogFormat("[Baseline_DUMP]         %s,", _SerializeStep(step))
  end
  _SP.Logger.LogFormat("[Baseline_DUMP]     },")
  _SP.Logger.LogFormat("[Baseline_DUMP] }")
end

local function _CompareStep(expected, actual)
  local fields = {
    "Phase",
    "Type",
    "ChipsDelta",
    "MultDelta",
    "MultFactor",
    "IsBroken",
    "FinalScore",
    "MoneyBonus"
  }
  for _, f in ipairs(fields) do
    local exp, act = expected[f], actual[f]
    if type(exp) == "number" and type(act) == "number" then
      if math.abs(exp - act) > 1.0E-6 then
        return false, string.format("field %s: expected=%s actual=%s", f, tostring(exp), tostring(act))
      end
    elseif exp ~= act and ("MoneyBonus" ~= f or nil ~= exp and 0 ~= exp or nil ~= act and 0 ~= act) then
      return false, string.format("field %s: expected=%s actual=%s", f, tostring(exp), tostring(act))
    end
  end
  if expected.hasJoker == true and nil == actual.Joker then
    return false, "hasJoker=true but actual.Joker=nil"
  end
  if true == expected.hasCard and nil == actual.Card then
    return false, "hasCard=true but actual.Card=nil"
  end
  return true, nil
end

function lc_B_HookRefactor_Test:RunAllTests()
  _SP.Logger.LogFormat("[Balatro_Info] ========== HookRefactor \231\173\137\228\187\183\230\128\167\229\155\158\229\189\146\230\181\139\232\175\149\229\188\128\229\167\139 ==========")
  self.TotalTests = 0
  self.PassedTests = 0
  local needDumpCases = {}
  local runners = self:_GetCaseRunners()
  for caseName, runner in pairs(runners) do
    self.UnitTestSubSystem.LCGRandom.seed = 42
    local score, steps = runner()
    local baseline = Baselines.Cases[caseName]
    if not baseline then
      self:_DumpCase(caseName, steps, score)
      table.insert(needDumpCases, caseName)
    else
      self.TotalTests = self.TotalTests + 1
      local stepCountMatch = #steps == #baseline.expectedSteps
      local finalScoreMatch = math.abs(score - baseline.expectedFinal) < 1.0E-6
      local stepFieldOk = true
      local firstErr
      if not stepCountMatch then
        firstErr = string.format("#steps mismatch: expected=%d actual=%d", #baseline.expectedSteps, #steps)
      elseif not finalScoreMatch then
        firstErr = string.format("finalScore mismatch: expected=%s actual=%s", tostring(baseline.expectedFinal), tostring(score))
      else
        for i, expStep in ipairs(baseline.expectedSteps) do
          local ok, msg = _CompareStep(expStep, steps[i])
          if not ok then
            stepFieldOk = false
            firstErr = string.format("step[%d] %s", i, msg)
            break
          end
        end
      end
      local passed = stepCountMatch and finalScoreMatch and stepFieldOk
      if passed then
        self.PassedTests = self.PassedTests + 1
      else
        _SP.Logger.LogFormat("[Balatro_Info] [\226\156\151] HookRefactor.%s \229\164\177\232\180\165 - %s", caseName, firstErr or "?")
      end
    end
  end
  if #needDumpCases > 0 then
    _SP.Logger.LogFormat("[Balatro_Info] [!] %d \228\184\170 case \231\188\186\229\176\145\229\159\186\231\186\191\229\183\178 dump\239\188\140\232\175\183\230\138\138\230\151\165\229\191\151\228\184\173\231\154\132 [Baseline_DUMP] \229\134\133\229\174\185\229\164\141\229\136\182\229\136\176 scoring_baselines.lua", #needDumpCases)
  end
  local passRate = self.TotalTests > 0 and self.PassedTests / self.TotalTests * 100 or 0
  _SP.Logger.LogFormat("[Balatro_Info] ========== HookRefactor \230\181\139\232\175\149\229\174\140\230\136\144 ==========\n\230\128\187\232\174\161: %d | \233\128\154\232\191\135: %d | \229\164\177\232\180\165: %d | \233\128\154\232\191\135\231\142\135: %.1f%% | \229\190\133 dump: %d", self.TotalTests, self.PassedTests, self.TotalTests - self.PassedTests, passRate, #needDumpCases)
  return self.PassedTests == self.TotalTests
end

return _SP.LuaClass(lc_B_HookRefactor_Test)
