local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")

local function Match3CoverScatterAbilityRuleTests(Catalog)
  local Ability = Catalog.Get("Abilities", "CoverScatter")
  local Board = Match3Harness.Board(1, 6, {
    {
      content = Match3Harness.Animal(1)
    },
    {
      content = Match3Harness.Animal(2)
    },
    {
      content = Match3Harness.Animal(3),
      cover = {type = "Cage", hp = 1}
    },
    {
      content = {type = "Coin"}
    },
    {hole = true},
    {}
  })
  Board.level.goals = {
    {
      kind = "EntityClear",
      type = "Honey",
      count = 20
    }
  }
  Board.goals = {
    {
      definition = Board.level.goals[1],
      progress = 0
    }
  }
  local BeforeRandom = Board.rng.state
  local Requests = Ability.Build(Match3Harness.Context(Board, Catalog), {id = 100}, {r = 1, c = 1}, {
    spec = {type = "Honey", hp = 1},
    count = 2,
    overflowCredit = true
  })
  local Other = Ability.Build(Match3Harness.Context(Board, Catalog), {id = 101}, {r = 1, c = 2}, {
    spec = {type = "Honey", hp = 1},
    count = 3,
    overflowCredit = true
  })
  Match3Harness.Eq(Board.rng.state, BeforeRandom, "\230\158\132\233\128\160\228\184\141\233\128\137\231\155\174\230\160\135")
  Requests[2] = Other[1]
  Match3Harness.Hit(Board, Catalog, function()
    return Requests
  end)
  if "Honey" ~= Board.cells[1].cover.type or "Honey" ~= Board.cells[2].cover.type then
    return Match3Failure.Reject("Tests/Abilities/Match3CoverScatterAbilityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Board.cells[1].cover.id == Board.cells[2].cover.id then
    return Match3Failure.Reject("Tests/Abilities/Match3CoverScatterAbilityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if "Cage" ~= Board.cells[3].cover.type or Board.cells[4].cover or Board.cells[5].cover or not not Board.cells[6].cover then
    return Match3Failure.Reject("Tests/Abilities/Match3CoverScatterAbilityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Board.goals[1].progress, 3, "\229\143\170\231\180\175\232\174\161\231\172\172\228\186\140\230\157\165\230\186\144\230\148\190\228\184\141\228\184\139\231\154\132\228\184\137\228\184\170")
  Match3Harness.Eq(Board.score, 0)
  local Spawned, Credited = 0, 0
  for _, Event in ipairs(Board.events) do
    if Event.kind == "removed" or Event.kind == "damaged" then
      return Match3Failure.Reject("Tests/Abilities/Match3CoverScatterAbilityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if Event.kind == "spawned" then
      Spawned = Spawned + 1
    end
    if Event.kind == "credited" then
      Credited = Credited + Event.amount
    end
  end
  Match3Harness.Eq(Spawned, 2)
  Match3Harness.Eq(Credited, 3)
  local RandomAfter = Board.rng.state
  Match3Harness.Hit(Board, Catalog, function()
    return Ability.Build(Match3Harness.Context(Board, Catalog), {id = 102}, {r = 1, c = 1}, {
      spec = {type = "Honey", hp = 1},
      count = 2,
      overflowCredit = false
    })
  end)
  Match3Harness.Eq(Board.rng.state, RandomAfter, "\230\151\160\231\155\174\230\160\135\228\184\141\230\182\136\232\128\151\230\138\189\229\143\150\233\154\143\230\156\186")
  Match3Harness.Eq(Board.goals[1].progress, 3, "\230\156\170\229\144\175\231\148\168\228\191\161\231\148\168\230\151\182\228\184\141\232\131\189\232\161\165\231\155\174\230\160\135")
  for _, Invalid in ipairs({
    0,
    -1,
    1.5,
    271,
    "3"
  }) do
    if Match3Failure.Try(Ability.Build, {}, {}, {}, {
      spec = {type = "Honey", hp = 1},
      count = Invalid,
      overflowCredit = true
    }) then
      return Match3Failure.Reject("Tests/Abilities/Match3CoverScatterAbilityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  if Match3Failure.Try(Ability.Build, {}, {}, {}, {
    spec = {type = "Honey", hp = 1},
    count = 1
  }) then
    return Match3Failure.Reject("Tests/Abilities/Match3CoverScatterAbilityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
end

return Match3CoverScatterAbilityRuleTests
