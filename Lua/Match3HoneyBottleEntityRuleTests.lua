local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3ResolvePipeline = require(Match3ModulePath .. "Core/Match3ResolvePipeline")

local function Match3HoneyBottleEntityRuleTests(Catalog)
  local Board = Match3Harness.Board(1, 2, {
    {
      content = {
        type = "HoneyBottle",
        hp = 3,
        honeys = 4
      }
    },
    {
      content = Match3Harness.Animal(2)
    }
  })
  Board.level.goals = {
    {
      kind = "EntityClear",
      type = "Honey",
      count = 10
    }
  }
  Board.goals = {
    {
      definition = Board.level.goals[1],
      progress = 0
    }
  }
  local SourceId = Board.cells[1].content.id
  local Runtime = Match3Harness.Hit(Board, Catalog, function()
    local Requests = {
      {
        kind = "hit",
        r = 1,
        c = 1,
        source = "adjacent",
        attack = 1
      },
      {
        kind = "hit",
        r = 1,
        c = 1,
        source = "item",
        attack = 1
      },
      {
        kind = "hit",
        r = 1,
        c = 1,
        source = "item",
        attack = 2
      },
      {
        kind = "hit",
        r = 1,
        c = 1,
        source = "item",
        attack = 3
      },
      {
        kind = "hit",
        r = 1,
        c = 1,
        source = "item",
        attack = 4
      }
    }
    return Requests
  end)
  if not Board.cells[1].content.ready or 1 ~= Board.cells[1].content.hp then
    return Match3Failure.Reject("Tests/Entities/Match3HoneyBottleEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3ResolvePipeline.Run(Board, Catalog, Match3Harness.Context(Board, Catalog), {}, nil, false, Runtime)
  if Board.cells[1].content or "Honey" ~= Board.cells[2].cover.type then
    return Match3Failure.Reject("Tests/Entities/Match3HoneyBottleEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Board.goals[1].progress, 3)
  Match3Harness.Eq(Board.score, 30)
  local Removed = 0
  for _, Event in ipairs(Board.events) do
    if Event.kind == "removed" and Event.id == SourceId then
      Removed = Removed + 1
    end
    if Event.kind == "removed" and Event.type == "Honey" then
      return Match3Failure.Reject("\228\184\141\232\182\179\228\191\161\231\148\168\228\184\141\230\152\175\232\156\130\232\156\156\231\167\187\233\153\164")
    end
  end
  Match3Harness.Eq(Removed, 1)
  local Rule = Catalog.Get("Entities", "HoneyBottle")
  Rule.Validate({})
  for _, Invalid in ipairs({
    0,
    -1,
    271,
    1.5,
    "2",
    false
  }) do
    if Match3Failure.Try(Rule.Validate, {honeys = Invalid}) then
      return Match3Failure.Reject("Tests/Entities/Match3HoneyBottleEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
end

return Match3HoneyBottleEntityRuleTests
