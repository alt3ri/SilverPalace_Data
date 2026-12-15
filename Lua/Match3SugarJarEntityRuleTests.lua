local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3BoardModel = require(Match3ModulePath .. "Core/Match3BoardModel")
local Match3GravityResolver = require(Match3ModulePath .. "Core/Match3GravityResolver")

local function Match3SugarJarEntityRuleTests(Catalog)
  local Board = Match3Harness.Board(2, 1, {
    {
      content = {type = "SugarJar", hp = 3}
    },
    {}
  })
  local EntityId = Board.cells[1].content.id
  if not Match3BoardModel.Query(Board, Board.cells[1], "movable", Catalog) then
    return Match3Failure.Reject("Tests/Entities/Match3SugarJarEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3BoardModel.Query(Board, Board.cells[1], "matchable", Catalog) then
    return Match3Failure.Reject("Tests/Entities/Match3SugarJarEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3BoardModel.Query(Board, Board.cells[1], "shuffleable", Catalog) then
    return Match3Failure.Reject("Tests/Entities/Match3SugarJarEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3GravityResolver.Resolve(Board, Catalog, Match3Harness.Context(Board, Catalog))
  if Board.cells[1].content then
    return Match3Failure.Reject("Tests/Entities/Match3SugarJarEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Board.cells[2].content.id, EntityId)
  for _, Source in ipairs({
    "adjacent",
    "special",
    "item"
  }) do
    Match3Harness.Hit(Board, Catalog, function(RuleContext)
      return RuleContext:Attack({
        RuleContext:Get(2, 1)
      }, Source)
    end)
  end
  if Board.cells[2].content then
    return Match3Failure.Reject("Tests/Entities/Match3SugarJarEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Board.score, 30)
end

return Match3SugarJarEntityRuleTests
