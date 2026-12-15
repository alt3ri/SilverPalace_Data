local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3DamageResolver = require(Match3ModulePath .. "Core/Match3DamageResolver")

local function Match3TargetAttackAbilityRuleTests(Catalog)
  local Board = Match3Harness.Board(1, 9, {
    {
      content = {
        type = "Missile",
        hp = 1,
        ready = true
      }
    },
    {hole = true},
    {
      content = {type = "Octopus"}
    },
    {
      content = {type = "Pod"},
      ground = {type = "Ice", hp = 1}
    },
    {
      content = Match3Harness.Animal(2),
      cover = {type = "Cage", hp = 1}
    },
    {
      ground = {type = "Ice", hp = 1}
    },
    {
      content = {type = "Snow", hp = 2}
    },
    {
      content = Match3Harness.Animal(1)
    },
    {
      content = {
        type = "GlowFlower",
        hp = 1,
        ready = true
      }
    }
  })
  local RuleContext = Match3Harness.Context(Board, Catalog)
  local Ability = Catalog.Get("Abilities", "TargetAttack")
  local Before = Match3Util.Encode(Board)
  local Effects = Ability.Build(RuleContext, Board.cells[1].content, {r = 1, c = 1}, {count = 3})
  Match3Harness.Eq(Match3Util.Encode(Board), Before, "\233\128\137\230\139\169\228\184\141\228\191\174\230\148\185\230\163\139\231\155\152/\233\154\143\230\156\186")
  local Columns = {}
  for _, Effect in ipairs(Effects) do
    Columns[#Columns + 1] = Effect.c
    Match3Harness.Eq(Effect.attack, Effects[1].attack, "\229\144\140\228\184\128\233\135\138\230\148\190\230\152\175\228\184\128\230\172\161\230\156\137\229\186\143\230\148\187\229\135\187")
  end
  Match3Harness.Eq(Columns, {
    5,
    6,
    7
  }, "\229\133\141\231\150\171\233\161\182\229\177\130\228\184\141\232\131\189\229\128\159\228\184\139\229\177\130Ice\232\142\183\229\190\151\233\128\137\231\130\185\232\181\132\230\160\188")
  Match3DamageResolver.Apply(Board, Catalog, RuleContext, Effects, Match3DamageResolver.NewRuntime())
  if Board.cells[5].cover or not Board.cells[5].content then
    return Match3Failure.Reject("\230\148\187\229\135\187\229\164\150\229\177\130\231\137\162\231\172\188\228\184\141\232\131\189\231\169\191\233\128\143\229\138\168\231\137\169")
  end
  if Board.cells[6].ground then
    return Match3Failure.Reject("Tests/Abilities/Match3TargetAttackAbilityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Board.cells[7].content.hp, 1)
  if not Board.cells[4].ground or not Board.cells[8].content then
    return Match3Failure.Reject("\230\156\170\233\128\137\231\155\174\230\160\135\228\184\141\229\143\151\229\135\187")
  end
  for _, Count in ipairs({
    0,
    -1,
    1.5,
    271,
    "3"
  }) do
    if Match3Failure.Try(Ability.Build, RuleContext, Board.cells[1].content, {r = 1, c = 1}, {count = Count}) then
      return Match3Failure.Reject("Tests/Abilities/Match3TargetAttackAbilityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  local EmptyBoard = Match3Harness.Board(1, 1, {
    {
      content = {type = "Missile", hp = 1}
    }
  })
  local EmptyEffects = Ability.Build(Match3Harness.Context(EmptyBoard, Catalog), EmptyBoard.cells[1].content, {r = 1, c = 1}, {count = 81})
  Match3Harness.Eq(#EmptyEffects, 0, "\230\178\161\230\156\137\231\155\174\230\160\135\230\151\182\228\184\141\232\131\189\229\136\182\233\128\160\230\157\165\230\186\144\230\160\188\228\188\164\229\174\179")
end

return Match3TargetAttackAbilityRuleTests
