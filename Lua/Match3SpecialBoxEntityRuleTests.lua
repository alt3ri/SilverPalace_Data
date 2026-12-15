local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3ResolvePipeline = require(Match3ModulePath .. "Core/Match3ResolvePipeline")
local Match3BoardModel = require(Match3ModulePath .. "Core/Match3BoardModel")

local function Match3SpecialBoxEntityRuleTests(Catalog)
  local Builders = {
    {
      weight = 1,
      entity = Match3Harness.Animal(4, "Bird")
    }
  }
  local Board = Match3Harness.Board(2, 1, {
    {
      content = {
        type = "SpecialBox",
        hp = 3,
        itemBuilders = Builders
      }
    },
    {}
  })
  local SourceId = Board.cells[1].content.id
  local Rule = Catalog.Get("Entities", "SpecialBox")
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
      }
    }
    return Requests
  end)
  Match3Harness.Eq(Board.cells[1].content.hp, 2)
  Match3Harness.Hit(Board, Catalog, function()
    local Requests = {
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
      }
    }
    return Requests
  end, Runtime)
  if not Board.cells[1].content.ready then
    return Match3Failure.Reject("Tests/Entities/Match3SpecialBoxEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3BoardModel.Query(Board, Board.cells[1], "movable", Catalog) then
    return Match3Failure.Reject("Tests/Entities/Match3SpecialBoxEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Release = Rule.Stable(Match3Harness.Context(Board, Catalog), Board.cells[1].content, Board.cells[1])
  Match3ResolvePipeline.Run(Board, Catalog, Match3Harness.Context(Board, Catalog), {}, nil, false, Runtime)
  if Board.cells[1].content or "Bird" ~= Board.cells[2].content.special then
    return Match3Failure.Reject("Tests/Entities/Match3SpecialBoxEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Board.cells[2].content.id == SourceId then
    return Match3Failure.Reject("Tests/Entities/Match3SpecialBoxEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Removed, Spawned = 0, 0
  for _, Event in ipairs(Board.events) do
    if Event.kind == "removed" and Event.id == SourceId then
      Removed = Removed + 1
    end
    if Event.kind == "spawned" then
      Spawned = Spawned + 1
      if 1 ~= Event.r or 1 ~= Event.c then
        return Match3Failure.Reject("\229\133\136\229\156\168\229\143\151\229\135\187\229\142\159\230\160\188\231\148\159\230\136\144\239\188\140\229\134\141\230\140\137\231\156\159\229\174\158\233\135\141\229\138\155\228\184\139\232\144\189")
      end
    end
  end
  Match3Harness.Eq(Removed, 1)
  Match3Harness.Eq(Spawned, 1)
  Match3Harness.Eq(Board.score, 30)
  Board.cells[1].content = Match3BoardModel.Entity(Board, Match3Harness.Animal(2))
  local Replacement = Board.cells[1].content.id
  Match3Harness.Hit(Board, Catalog, function()
    return Release
  end)
  Match3Harness.Eq(Board.cells[1].content.id, Replacement, "\230\151\167\233\135\138\230\148\190\232\175\183\230\177\130\228\184\141\229\143\175\229\136\160\233\153\164\230\155\191\228\187\163\232\128\133")
end

return Match3SpecialBoxEntityRuleTests
