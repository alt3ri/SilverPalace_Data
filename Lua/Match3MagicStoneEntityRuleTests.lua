local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Fixtures = require(Match3ModulePath .. "Tests/Match3MagicStoneFixtures")
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3BoardModel = require(Match3ModulePath .. "Core/Match3BoardModel")
local Match3DamageResolver = require(Match3ModulePath .. "Core/Match3DamageResolver")
local Match3LevelValidator = require(Match3ModulePath .. "Core/Match3LevelValidator")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")

local function Match3MagicStoneEntityRuleTests(Catalog)
  local Rule = Catalog.Get("Entities", "MagicStone")
  for _, Source in ipairs({
    "adjacent",
    "match",
    "special",
    "item"
  }) do
    local Level = Match3Fixtures.Level(3, 0)
    Match3LevelValidator.Check(Level, Catalog)
    local Board = Match3BoardModel.New(Level)
    local Context = Match3Harness.Context(Board, Catalog)
    local Runtime = Match3DamageResolver.NewRuntime()
    local Head = Board.cells[25].content
    if Match3BoardModel.Query(Board, Board.cells[25], "movable", Catalog) then
      return Match3Failure.Reject("Tests/Entities/Match3MagicStoneEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if Match3BoardModel.Query(Board, Board.cells[25], "swappable", Catalog) then
      return Match3Failure.Reject("Tests/Entities/Match3MagicStoneEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if Match3BoardModel.Query(Board, Board.cells[25], "matchable", Catalog) then
      return Match3Failure.Reject("Tests/Entities/Match3MagicStoneEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    local First = Context:Attack({
      {r = 4, c = 4}
    }, Source)
    Match3DamageResolver.Apply(Board, Catalog, Context, First, Runtime)
    Match3DamageResolver.Apply(Board, Catalog, Context, First, Runtime)
    if 2 ~= Head.hp or 10 ~= Board.score or 0 ~= Context:CountEntityEvents("reacted", Head.id) then
      return Match3Failure.Reject("Tests/Entities/Match3MagicStoneEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    Match3DamageResolver.Apply(Board, Catalog, Context, Context:Attack({
      {r = 4, c = 4}
    }, Source), Runtime)
    if 1 ~= Head.hp or 20 ~= Board.score or 0 ~= Context:CountEntityEvents("reacted", Head.id) then
      return Match3Failure.Reject("Tests/Entities/Match3MagicStoneEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    for _ = 1, 5 do
      Match3DamageResolver.Apply(Board, Catalog, Context, Context:Attack({
        {r = 4, c = 4}
      }, Source), Runtime)
    end
    if 3 ~= Context:CountEntityEvents("reacted", Head.id) or 1 ~= Head.hp then
      return Match3Failure.Reject("\230\156\172\229\145\189\228\187\164\229\143\170\232\131\189\230\148\190\228\184\137\230\172\161\228\184\148\232\135\170\232\186\171\228\184\141\232\131\189\232\162\171\230\184\133\233\153\164")
    end
    if 2 ~= Board.cells[11].content.hp or 5 ~= Board.cells[24].content.hp then
      return Match3Failure.Reject("\229\145\189\228\184\173\228\184\137\232\167\146\229\189\162\232\128\140\233\157\158\229\140\133\229\155\180\231\159\169\229\189\162")
    end
    for _, Event in ipairs(Board.events) do
      if Event.kind == "removed" and Event.id == Head.id then
        return Match3Failure.Reject("Tests/Entities/Match3MagicStoneEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
    end
    if not Match3BoardModel.Check(Board, Catalog) then
      return Match3Failure.Reject("Tests/Entities/Match3MagicStoneEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  local Board = Match3BoardModel.New(Match3Fixtures.Level(1, 0))
  Board.cells[25].ground = Match3BoardModel.Entity(Board, {type = "Ice", hp = 2})
  local Context = Match3Harness.Context(Board, Catalog)
  local Runtime = Match3DamageResolver.NewRuntime()
  Match3DamageResolver.Apply(Board, Catalog, Context, Context:Attack({
    {r = 4, c = 4}
  }, "item"), Runtime)
  if 1 ~= Board.cells[25].content.hp or not not Board.cells[25].ground then
    return Match3Failure.Reject("Tests/Entities/Match3MagicStoneEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 1 ~= Context:CountEntityEvents("reacted", Board.cells[25].content.id) then
    return Match3Failure.Reject("\229\144\171\232\135\170\232\186\171\230\160\188\228\184\141\232\131\189\232\135\170\232\167\166\229\143\145\228\184\137\230\172\161")
  end
  local PairLevel = Match3Fixtures.Level(1, 10)
  PairLevel.cells[27].content = Match3Fixtures.Entity(1, 30)
  local Pair = Match3BoardModel.New(PairLevel)
  local PairContext = Match3Harness.Context(Pair, Catalog)
  Match3DamageResolver.Apply(Pair, Catalog, PairContext, PairContext:Attack({
    {r = 4, c = 4}
  }, "item"), Match3DamageResolver.NewRuntime())
  if 3 ~= PairContext:CountEntityEvents("reacted", Pair.cells[25].content.id) then
    return Match3Failure.Reject("Tests/Entities/Match3MagicStoneEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 3 ~= PairContext:CountEntityEvents("reacted", Pair.cells[27].content.id) then
    return Match3Failure.Reject("Tests/Entities/Match3MagicStoneEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Spec = Match3Fixtures.Entity(1, 0)
  Spec.id = 991
  local Original = Match3Util.Copy(Spec)
  Rule.Hit(Context, Spec, {r = 4, c = 4}, {source = "item"})
  Match3Harness.Eq(Spec, Original, "\232\167\132\229\136\153\228\184\141\232\131\189\231\155\180\230\142\165\228\191\174\230\148\185\228\188\160\229\133\165\229\174\158\228\189\147")
  for _, Field in ipairs({
    "state",
    "scope",
    "offsets",
    "hp",
    "runtime",
    "goal"
  }) do
    local Level = Match3Fixtures.Level()
    local Entity = Level.cells[25].content
    if "state" == Field then
      Entity.state = 1
    elseif "scope" == Field then
      Entity.activationScope = nil
    elseif "offsets" == Field then
      Entity.attackOffsets[8] = nil
    elseif "hp" == Field then
      Entity.hp = 0
    elseif "runtime" == Field then
      Entity.magicStoneActiveTimes = 0
    else
      Level.goals[1] = {
        kind = "EntityClear",
        type = "MagicStone",
        count = 1
      }
    end
    if Match3Failure.Try(Match3LevelValidator.Check, Level, Catalog) then
      return Match3Failure.Reject("\233\157\158\230\179\149\229\173\151\230\174\181\229\191\133\233\161\187\230\139\146\231\187\157\239\188\154" .. Field)
    end
  end
end

return Match3MagicStoneEntityRuleTests
