local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3LevelValidator = require(Match3ModulePath .. "Core/Match3LevelValidator")

local function Match3SharedProductionMechanismRuleTests(Catalog)
  local Rule = Catalog.Get("Mechanisms", "SharedProduction")
  local Level = require(Match3ModulePath .. "Data/Match3SharedProductionDemoLevel")
  if not Match3LevelValidator.Check(Level, Catalog) then
    return Match3Failure.Reject("Tests/Mechanisms/Match3SharedProductionMechanismRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Ordered = Rule.Order(Level.sharedProduction, "Main")
  if "CoinQuota" ~= Ordered[1] or "SugarJarQuota" ~= Ordered[2] then
    return Match3Failure.Reject("\231\187\132\230\149\176\231\187\132\233\161\186\229\186\143\228\184\141\232\131\189\232\166\134\231\155\150\228\188\152\229\133\136\231\186\167")
  end
  local Coin = Level.sharedProduction.rules.CoinQuota
  if Rule.Allows(Coin, {produced = 0, commandProduced = 0}, 0, 0) then
    return Match3Failure.Reject("Tests/Mechanisms/Match3SharedProductionMechanismRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not Rule.Allows(Coin, {produced = 0, commandProduced = 0}, 1, 0) then
    return Match3Failure.Reject("Tests/Mechanisms/Match3SharedProductionMechanismRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Rule.Allows(Coin, {produced = 2, commandProduced = 0}, 1, 0) then
    return Match3Failure.Reject("Tests/Mechanisms/Match3SharedProductionMechanismRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Rule.Allows(Coin, {produced = 0, commandProduced = 1}, 1, 0) then
    return Match3Failure.Reject("Tests/Mechanisms/Match3SharedProductionMechanismRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Rule.Allows(Coin, {produced = 0, commandProduced = 0}, 1, 1) then
    return Match3Failure.Reject("Tests/Mechanisms/Match3SharedProductionMechanismRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Cooldown = Match3Util.Copy(Coin)
  Cooldown.intervalSwaps = 2
  if Rule.Allows(Cooldown, {
    produced = 1,
    commandProduced = 0,
    lastSpawnSwap = 1
  }, 2, 0) then
    return Match3Failure.Reject("Tests/Mechanisms/Match3SharedProductionMechanismRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not Rule.Allows(Cooldown, {
    produced = 1,
    commandProduced = 0,
    lastSpawnSwap = 1
  }, 3, 0) then
    return Match3Failure.Reject("Tests/Mechanisms/Match3SharedProductionMechanismRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local InvalidRules = {
    {
      recipe = {
        entity = {type = "Snow", hp = 1}
      }
    },
    {
      recipe = {
        entity = {type = "Coin"},
        colour = 1
      }
    },
    {
      recipe = {
        entity = {type = "Animal", color = 1}
      },
      minimumSwaps = -1
    },
    {
      recipe = {
        entity = {type = "Coin"}
      },
      perCommandMax = 1.5
    },
    {
      recipe = {
        entity = {type = "Coin"}
      },
      aliveMax = 1
    },
    {
      recipe = {
        entity = {type = "Coin"}
      },
      aliveMax = 1,
      aliveScope = "Unknown",
      aliveSelector = {type = "Coin"}
    },
    {
      recipe = {
        entity = {type = "Coin"}
      },
      aliveMax = 1,
      aliveScope = "Physical",
      aliveSelector = {type = "Pod"}
    },
    {
      recipe = {
        entity = {type = "Coin"}
      },
      aliveMax = 1,
      aliveScope = "Physical",
      aliveSelector = {type = "Coin", typo = 1}
    },
    {
      recipe = {
        entity = {type = "Coin"}
      },
      aliveMax = 1,
      aliveScope = "Physical",
      aliveSelector = {type = "Coin", color = 7}
    },
    {
      recipe = {
        entity = {type = "Coin"}
      },
      aliveSelector = {type = "Coin"}
    },
    {
      recipe = {
        entity = {type = "Animal"},
        useLevelColors = true
      },
      minimumSwaps = "1"
    }
  }
  for _, InvalidRule in ipairs(InvalidRules) do
    local Invalid = Match3Util.Copy(Level)
    Invalid.sharedProduction.rules.CoinQuota = InvalidRule
    if Match3Failure.Try(Match3LevelValidator.Check, Invalid, Catalog) then
      return Match3Failure.Reject("\229\133\177\228\186\171\231\148\159\228\186\167\233\148\153\232\175\175\233\133\141\230\150\185/\229\173\151\230\174\181\229\191\133\233\161\187\229\138\160\232\189\189\229\164\177\232\180\165")
    end
  end
  for _, Field in ipairs({
    "minimumSwaps",
    "intervalSwaps",
    "totalMax",
    "perCommandMax",
    "priority",
    "aliveMax"
  }) do
    for _, InvalidValue in ipairs({
      -1,
      0.5,
      "1",
      false,
      1000001,
      math.huge,
      0 / 0
    }) do
      local Invalid = Match3Util.Copy(Level)
      Invalid.sharedProduction.rules.CoinQuota[Field] = InvalidValue
      if Match3Failure.Try(Match3LevelValidator.Check, Invalid, Catalog) then
        return Match3Failure.Reject("\229\133\177\228\186\171\231\148\159\228\186\167\230\149\176\229\128\188\232\190\185\231\149\140\229\191\133\233\161\187\230\139\146\231\187\157")
      end
    end
  end
  for _, Case in ipairs({
    "missingGroup",
    "duplicateRule",
    "unknownRule",
    "unusedGroup",
    "unusedRule",
    "cyclicPrefix",
    "missingConfig"
  }) do
    local Invalid = Match3Util.Copy(Level)
    if "missingGroup" == Case then
      Invalid.producers["1,1"].sharedGroup = "Missing"
    elseif "duplicateRule" == Case then
      Invalid.sharedProduction.groups.Main = {"CoinQuota", "CoinQuota"}
    elseif "unknownRule" == Case then
      Invalid.sharedProduction.groups.Main = {"Unknown"}
    elseif "unusedGroup" == Case then
      Invalid.sharedProduction.groups.Other = {"CoinQuota"}
    elseif "unusedRule" == Case then
      Invalid.sharedProduction.rules.Other = Match3Util.Copy(Coin)
    elseif "cyclicPrefix" == Case then
      Invalid.producers["1,1"].queue = {
        {
          entity = {type = "Coin"}
        }
      }
    else
      Invalid.sharedProduction = nil
    end
    if Match3Failure.Try(Match3LevelValidator.Check, Invalid, Catalog) then
      return Match3Failure.Reject("\229\133\177\228\186\171\231\148\159\228\186\167\231\188\186\229\164\177/\230\173\167\228\185\137\229\188\149\231\148\168\229\191\133\233\161\187\230\139\146\231\187\157\239\188\154" .. Case)
    end
  end
end

return Match3SharedProductionMechanismRuleTests
