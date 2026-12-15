local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3MatchResolver = require(Match3ModulePath .. "Core/Match3MatchResolver")
local Match3ResolvePipeline = require(Match3ModulePath .. "Core/Match3ResolvePipeline")
local Match3CommandExecutor = require(Match3ModulePath .. "Core/Match3CommandExecutor")
local Match3LevelValidator = require(Match3ModulePath .. "Core/Match3LevelValidator")

local function Match3BalloonEntityRuleTests(Catalog)
  local Board = Match3Harness.Board(1, 3, {
    {
      content = {
        type = "Balloon",
        color = 1,
        countDownVal = 3
      }
    },
    {
      content = Match3Harness.Animal(1)
    },
    {
      content = Match3Harness.Animal(1)
    }
  })
  if not Match3LevelValidator.Check(Board.level, Catalog) then
    return Match3Failure.Reject("Tests/Entities/Match3BalloonEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Groups = Match3MatchResolver.Find(Board, Catalog)
  Match3Harness.Eq(#Groups, 1, "\230\176\148\231\144\131\228\184\142\229\144\140\232\137\178\229\138\168\231\137\169\229\133\177\231\148\168\229\140\185\233\133\141")
  Match3Harness.Hit(Board, Catalog, function(RuleContext)
    return Match3ResolvePipeline.MatchEffects(Board, RuleContext, Groups)
  end)
  Match3Harness.Eq(Board.moves, 15)
  Match3Harness.Eq(Board.score, 30)
  local ImmuneBoard = Match3Harness.Board(1, 1, {
    {
      content = {
        type = "Balloon",
        color = 2,
        countDownVal = 1
      }
    }
  })
  Match3Harness.Hit(ImmuneBoard, Catalog, function()
    local Requests = {
      {
        kind = "hit",
        r = 1,
        c = 1,
        attack = 1,
        source = "adjacent"
      },
      {
        kind = "hit",
        r = 1,
        c = 1,
        attack = 1,
        source = "item"
      },
      {
        kind = "hit",
        r = 1,
        c = 1,
        attack = 1,
        source = "item"
      }
    }
    return Requests
  end)
  if ImmuneBoard.cells[1].content then
    return Match3Failure.Reject("Tests/Entities/Match3BalloonEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(ImmuneBoard.moves, 15, "\229\191\189\231\149\165\230\151\129\230\182\136\228\184\141\229\144\158\230\142\137\229\144\140\230\148\187\229\135\187\231\156\159\229\174\158\229\145\189\228\184\173\239\188\140\233\135\141\229\164\141\229\143\170\229\138\160\228\184\128\230\172\161")
  local BonusBoard = Match3Harness.Board(1, 1, {
    {
      content = {
        type = "Balloon",
        color = 1,
        countDownVal = 1
      }
    }
  })
  BonusBoard.status = "won"
  Match3Harness.Hit(BonusBoard, Catalog, function(RuleContext)
    return RuleContext:Attack({
      RuleContext:Get(1, 1)
    }, "special")
  end)
  Match3Harness.Eq(BonusBoard.moves, 10, "\229\165\150\229\138\177\230\156\159\230\184\133\233\153\164\228\184\141\229\138\160\230\173\165")
  local LastStep = Match3Harness.Board(2, 3, {
    {
      content = {
        type = "Balloon",
        color = 1,
        countDownVal = 1
      }
    },
    {
      content = Match3Harness.Animal(2)
    },
    {
      content = Match3Harness.Animal(1)
    },
    {
      content = Match3Harness.Animal(3)
    },
    {
      content = Match3Harness.Animal(1)
    },
    {
      content = Match3Harness.Animal(4)
    }
  })
  LastStep.moves = 1
  local Final, Result = Match3CommandExecutor.Execute(LastStep, {
    kind = "swap",
    r = 1,
    c = 2,
    tr = 2,
    tc = 2
  }, Catalog)
  if not Result.ok then
    return Match3Failure.Reject(Result.reason)
  end
  if 5 ~= Final.moves or Final.status ~= "playing" then
    return Match3Failure.Reject("\230\156\128\229\144\142\228\184\128\230\173\165\229\133\136\229\164\132\231\144\134\230\176\148\231\144\131\229\165\150\229\138\177\229\134\141\229\136\164\230\150\173\229\164\177\232\180\165")
  end
  local Four = {}
  for ColumnIndex = 1, 4 do
    Four[ColumnIndex] = {
      content = {
        type = "Balloon",
        color = 1,
        countDownVal = 3
      }
    }
  end
  local FourBoard = Match3Harness.Board(1, 4, Four)
  local FourGroups = Match3MatchResolver.Find(FourBoard, Catalog)
  local Effects = Match3ResolvePipeline.MatchEffects(FourBoard, Match3Harness.Context(FourBoard, Catalog), FourGroups)
  for _, Effect in ipairs(Effects) do
    if Effect.kind == "transform" then
      return Match3Failure.Reject("\230\151\160\229\144\136\230\179\149\230\137\191\232\189\189\229\174\158\228\189\147\228\184\141\232\131\189\229\188\186\232\161\140\232\181\139\229\138\168\231\137\169\231\137\185\230\149\136")
    end
  end
  FourBoard.cells[3].content = require(Match3ModulePath .. "Core/Match3BoardModel").Entity(FourBoard, Match3Harness.Animal(1))
  Effects = Match3ResolvePipeline.MatchEffects(FourBoard, Match3Harness.Context(FourBoard, Catalog), FourGroups, {
    {r = 1, c = 1}
  })
  if Effects[1].kind ~= "transform" or 3 ~= Effects[1].c then
    return Match3Failure.Reject("\230\176\148\231\144\131\228\186\164\230\141\162\233\148\154\231\130\185\229\155\158\233\128\128\229\136\176\231\156\159\229\174\158\229\138\168\231\137\169\230\137\191\232\189\189\231\130\185")
  end
  local Rule = Catalog.Get("Entities", "Balloon")
  for _, Invalid in ipairs({
    0,
    -1,
    1000,
    1.5,
    "3",
    false
  }) do
    if Match3Failure.Try(Rule.Validate, {
      type = "Balloon",
      color = 1,
      countDownVal = Invalid
    }) then
      return Match3Failure.Reject("Tests/Entities/Match3BalloonEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  if Match3Failure.Try(Rule.Validate, {countDownVal = 3, hp = 1}) then
    return Match3Failure.Reject("Tests/Entities/Match3BalloonEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3Failure.Try(Rule.Validate, {countDownVal = 3, special = "Bomb"}) then
    return Match3Failure.Reject("Tests/Entities/Match3BalloonEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local DirectCombo = Match3Harness.Board(1, 2, {
    {
      content = Match3Harness.Animal(1, "Bird")
    },
    {
      content = {
        type = "Balloon",
        color = 2,
        countDownVal = 3
      }
    }
  })
  local Refused, ComboResult = Match3CommandExecutor.Execute(DirectCombo, {
    kind = "swap",
    r = 1,
    c = 1,
    tr = 1,
    tc = 2
  }, Catalog)
  if Refused ~= DirectCombo or not not ComboResult.ok then
    return Match3Failure.Reject("\233\157\158\229\138\168\231\137\169\231\155\174\230\160\135\228\184\141\232\131\189\231\187\143BirdAnimal\231\155\180\230\142\165\230\182\136\232\180\185\232\128\140\231\187\149\232\191\135Hit\229\165\150\229\138\177")
  end
  Match3Harness.Hit(DirectCombo, Catalog, function(RuleContext)
    return Catalog.Get("Abilities", "ColorAttack").Build(RuleContext, 2)
  end)
  if DirectCombo.cells[2].content or 15 ~= DirectCombo.moves then
    return Match3Failure.Reject("\233\162\156\232\137\178\230\148\187\229\135\187\228\187\141\229\143\175\230\173\163\229\184\184\230\184\133\230\176\148\231\144\131\229\138\160\230\173\165")
  end
end

return Match3BalloonEntityRuleTests
