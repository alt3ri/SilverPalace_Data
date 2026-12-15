local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3BoardModel = require(Match3ModulePath .. "Core/Match3BoardModel")
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3RouteQueueResolver = require(Match3ModulePath .. "Core/Match3RouteQueueResolver")
local Match3LevelValidator = require(Match3ModulePath .. "Core/Match3LevelValidator")

local function Match3SnailEntityRuleTests(Catalog)
  local Level = Match3Util.Copy(require(Match3ModulePath .. "Data/Match3SnailDemoLevel"))
  if not Match3LevelValidator.Check(Level, Catalog) then
    return Match3Failure.Reject("Tests/Entities/Match3SnailEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Board = Match3BoardModel.New(Level)
  local SnailId, AnimalId = Board.cells[21].content.id, Board.cells[22].content.id
  for _, Property in ipairs({
    "movable",
    "swappable",
    "matchable",
    "shuffleable"
  }) do
    if Match3BoardModel.Query(Board, Board.cells[21], Property, Catalog) then
      return Match3Failure.Reject("Tests/Entities/Match3SnailEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  Match3Harness.Hit(Board, Catalog, function(Context)
    return Context:Attack({
      Context:Get(5, 1)
    }, "item")
  end)
  if Board.cells[21].content.id ~= SnailId or 0 ~= Board.score or not not Board.routeStates["Snail.A"].nodes[1].lit then
    return Match3Failure.Reject("Tests/Entities/Match3SnailEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3RouteQueueResolver.CanSettle(Board, Catalog) then
    return Match3Failure.Reject("\230\156\170\231\130\185\228\186\174\228\184\141\232\131\189\232\181\176")
  end
  Board.routeStates["Snail.A"].nodes[2].lit = true
  Match3RouteQueueResolver.Settle(Board, Catalog)
  if Board.cells[22].content.id ~= SnailId or Board.cells[21].content.id ~= AnimalId then
    return Match3Failure.Reject("Tests/Entities/Match3SnailEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Board.routeStates["Snail.A"].nodes[2].lit or 0 ~= Board.score or 0 ~= Board.goals[1].progress then
    return Match3Failure.Reject("Tests/Entities/Match3SnailEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Board.routeStates["Snail.A"].nodes[3].lit = true
  Board.routeStates["Snail.A"].nodes[4].lit = true
  local NextAnimal, LastAnimal = Board.cells[23].content.id, Board.cells[18].content.id
  Match3RouteQueueResolver.Settle(Board, Catalog)
  if Board.cells[22].content.id ~= NextAnimal or Board.cells[23].content.id ~= LastAnimal then
    return Match3Failure.Reject("Tests/Entities/Match3SnailEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Board.cells[18].content or 100 ~= Board.score or 1 ~= Board.goals[1].progress then
    return Match3Failure.Reject("Tests/Entities/Match3SnailEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Collected, Removed = 0, 0
  for _, Event in ipairs(Board.events) do
    Collected = Collected + (Event.kind == "collected" and Event.type == "Snail" and 1 or 0)
    Removed = Removed + (Event.kind == "removed" and 1 or 0)
  end
  if 1 ~= Collected or 0 ~= Removed or not Match3BoardModel.Check(Board, Catalog) then
    return Match3Failure.Reject("Tests/Entities/Match3SnailEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local InvalidEdits = {
    function(Value)
      Value.cells[21].content = {
        type = "Snail",
        routeId = "Missing",
        nodeIndex = 1
      }
      Value.routes[1].producer.initialCount = 0
    end,
    function(Value)
      Value.cells[22].content = {
        type = "Snail",
        routeId = "Snail.A",
        nodeIndex = 1
      }
    end,
    function(Value)
      Value.goals[1].kind = "EntityClear"
    end,
    function(Value)
      Value.collectors = {
        ["5,1"] = {"Snail"}
      }
    end
  }
  for _, Edit in ipairs(InvalidEdits) do
    local Invalid = Match3Util.Copy(Level)
    Edit(Invalid)
    if Match3Failure.Try(Match3LevelValidator.Check, Invalid, Catalog) then
      return Match3Failure.Reject("\233\157\158\230\179\149\232\156\151\231\137\155\229\189\146\229\177\158/\231\155\174\230\160\135/\230\153\174\233\128\154\229\135\186\229\143\163\229\191\133\233\161\187\230\139\146\231\187\157")
    end
  end
end

return Match3SnailEntityRuleTests
