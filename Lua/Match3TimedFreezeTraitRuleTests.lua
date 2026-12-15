local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3EntitySpecValidator = require(Match3ModulePath .. "Core/Match3EntitySpecValidator")

local function Match3TimedFreezeTraitRuleTests(Catalog)
  local Rule = Catalog.Get("Traits", "TimedFreeze")
  local Spec = {
    type = "Octopus",
    freezePolicy = "LineFreezeV1",
    freezeDurationTurns = 2
  }
  Match3EntitySpecValidator.Check(Spec, "content", Catalog)
  for _, Patch in ipairs({
    {frozen = 1},
    {freezePolicy = "Auto"},
    {freezeDurationTurns = 0},
    {freezeDurationTurns = 1.5},
    {freezeDurationTurns = 100},
    {freezeDurationTurns = "2"},
    {freezeTurnsRemaining = 1},
    {frozen = true, freezeTurnsRemaining = 0},
    {frozen = true, freezeTurnsRemaining = 3},
    {frozen = true, freezeTurnsRemaining = -1},
    {crushPolicy = "All"}
  }) do
    local Invalid = Match3Util.Copy(Spec)
    for Field, Value in pairs(Patch) do
      Invalid[Field] = Value
    end
    if Match3Failure.Try(Match3EntitySpecValidator.Check, Invalid, "content", Catalog) then
      return Match3Failure.Reject("\233\157\158\230\179\149\229\134\187\231\187\147\231\187\132\229\144\136\229\191\133\233\161\187\230\139\146\231\187\157")
    end
  end
  for _, Invalid in ipairs({
    {type = "Octopus", freezeDurationTurns = 2},
    {
      type = "Octopus",
      frozen = true,
      freezeTurnsRemaining = 2
    },
    {
      type = "Octopus",
      freezePolicy = "LineFreezeV1"
    }
  }) do
    if Match3Failure.Try(Match3EntitySpecValidator.Check, Invalid, "content", Catalog) then
      return Match3Failure.Reject("\228\184\141\232\131\189\230\142\168\230\181\139\231\173\150\231\149\165\230\136\150\231\188\186\231\156\129\230\156\159\233\153\144")
    end
  end
  for _, Valid in ipairs({
    {type = "Octopus"},
    {type = "Octopus", frozen = true},
    {
      type = "Octopus",
      freezePolicy = "LineFreezeV1",
      freezeDurationTurns = 99,
      frozen = true,
      freezeTurnsRemaining = 99
    },
    {
      type = "Octopus",
      freezePolicy = "LineFreezeV1",
      freezeDurationTurns = 1,
      frozen = false,
      freezeTurnsRemaining = 0
    }
  }) do
    Match3EntitySpecValidator.Check(Valid, "content", Catalog)
  end
  local Board = Match3Harness.Board(1, 2, {
    {content = Spec},
    {
      content = Match3Harness.Animal(1)
    }
  })
  local Entity = Board.cells[1].content
  for _, Request in ipairs({
    {source = "adjacent", attackClass = "Line"},
    {source = "item", attackClass = "Line"},
    {source = "special"},
    {source = "special", attackClass = "Crush"}
  }) do
    if Rule.Hit(Entity, Request) ~= nil then
      return Match3Failure.Reject("\233\157\158\231\155\180\230\142\165\229\138\168\231\137\169\231\155\180\231\186\191\228\184\141\232\131\189\229\134\187\231\187\147")
    end
  end
  Match3Harness.Hit(Board, Catalog, function(RuleContext)
    return RuleContext:Attack({
      RuleContext:Get(1, 1),
      RuleContext:Get(1, 1)
    }, "special", {AttackClass = "Line"})
  end)
  if not Entity.frozen or 2 ~= Entity.freezeTurnsRemaining then
    return Match3Failure.Reject("Tests/Traits/Match3TimedFreezeTraitRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Match3Harness.Context(Board, Catalog):CountEntityEvents("reacted", Entity.id), 1, "\229\144\140\230\148\187\229\135\187\229\143\170\229\134\187\231\187\147\228\184\128\230\172\161")
  if not Match3Harness.Context(Board, Catalog):HasEntityEvent("reacted", Entity.id, "TimedFreeze") then
    return Match3Failure.Reject("Tests/Traits/Match3TimedFreezeTraitRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3Harness.Context(Board, Catalog):HasEntityEvent("reacted", Entity.id, "OtherReaction") then
    return Match3Failure.Reject("Tests/Traits/Match3TimedFreezeTraitRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(#Rule.Turn(Match3Harness.Context(Board, Catalog), Entity, Board.cells[1]), 0, "\230\156\172\229\145\189\228\187\164\230\150\176\229\134\187\231\187\147\232\183\179\232\191\135\230\156\159\233\153\144")
  Match3Harness.Eq(Board.score, 0, "\229\134\187\231\187\147\228\184\141\228\188\170\233\128\160\230\156\137\230\149\136\229\135\143\229\177\130\229\190\151\229\136\134")
  Board.events = {}
  Match3Harness.Hit(Board, Catalog, function(RuleContext)
    return Rule.Turn(RuleContext, Entity, Board.cells[1])
  end)
  if not Entity.frozen or 1 ~= Entity.freezeTurnsRemaining then
    return Match3Failure.Reject("Tests/Traits/Match3TimedFreezeTraitRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Board.events = {}
  Match3Harness.Hit(Board, Catalog, function(RuleContext)
    return RuleContext:Attack({
      RuleContext:Get(1, 1)
    }, "special", {AttackClass = "Line"})
  end)
  if not Entity.frozen or 2 ~= Entity.freezeTurnsRemaining then
    return Match3Failure.Reject("\231\139\172\231\171\139\230\148\187\229\135\187\229\136\183\230\150\176\229\174\140\230\149\180\230\156\159\233\153\144")
  end
  for _ = 1, 2 do
    Board.events = {}
    Match3Harness.Hit(Board, Catalog, function(RuleContext)
      return Rule.Turn(RuleContext, Entity, Board.cells[1])
    end)
  end
  if Entity.frozen or 0 ~= Entity.freezeTurnsRemaining then
    return Match3Failure.Reject("Tests/Traits/Match3TimedFreezeTraitRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(#Rule.Turn(Match3Harness.Context(Board, Catalog), Entity, Board.cells[1]), 0)
  Entity.frozen, Entity.freezeTurnsRemaining = true, nil
  Match3Harness.Eq(#Rule.Turn(Match3Harness.Context(Board, Catalog), Entity, Board.cells[1]), 0, "\230\151\160remaining\230\176\184\228\185\133\229\134\187\231\187\147\228\184\141\232\131\189\232\135\170\232\161\140\232\167\163\229\134\187")
  Entity.freezeTurnsRemaining = 1
  Board.events = {
    {
      kind = "spawned",
      id = Entity.id
    }
  }
  Match3Harness.Eq(#Rule.Turn(Match3Harness.Context(Board, Catalog), Entity, Board.cells[1]), 0, "\230\150\176\229\135\186\231\148\159\229\189\147\229\145\189\228\187\164\228\184\141\230\137\163\230\156\159\233\153\144")
  Board.events, Board.status = {}, "won"
  Match3Harness.Eq(#Rule.Turn(Match3Harness.Context(Board, Catalog), Entity, Board.cells[1]), 0, "\229\165\150\229\138\177\228\184\141\230\142\168\232\191\155\230\156\159\233\153\144")
  Board.status = "playing"
  local StaleRequests = Rule.Turn(Match3Harness.Context(Board, Catalog), Entity, Board.cells[1])
  Board.cells[1].content = require(Match3ModulePath .. "Core/Match3BoardModel").Entity(Board, Match3Harness.Animal(3))
  local Before = Match3Util.Encode(Board)
  Match3Harness.Hit(Board, Catalog, function()
    return StaleRequests
  end)
  Match3Harness.Eq(Match3Util.Encode(Board), Before, "\230\151\167\230\156\159\233\153\144\232\175\183\230\177\130\228\184\141\232\131\189\228\191\174\230\148\185\229\144\140\230\160\188\230\155\191\228\187\163\232\128\133")
end

return Match3TimedFreezeTraitRuleTests
