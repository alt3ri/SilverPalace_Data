local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3BoardModel = require(Match3ModulePath .. "Core/Match3BoardModel")
local Match3DamageResolver = require(Match3ModulePath .. "Core/Match3DamageResolver")

local function Match3DigCloudEntityRuleTests(Catalog)
  local Board = Match3Harness.Board(1, 1, {
    {
      content = {type = "DigCloud", hp = 2}
    }
  })
  local RuleContext = Match3Harness.Context(Board, Catalog)
  local DamageRuntime = Match3DamageResolver.NewRuntime()
  if Match3BoardModel.Query(Board, Board.cells[1], "movable", Catalog) then
    return Match3Failure.Reject("Tests/Entities/Match3DigCloudEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3BoardModel.Query(Board, Board.cells[1], "matchable", Catalog) then
    return Match3Failure.Reject("Tests/Entities/Match3DigCloudEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3DamageResolver.Apply(Board, Catalog, RuleContext, RuleContext:Attack({
    RuleContext:Get(1, 1),
    RuleContext:Get(1, 1)
  }, "special"), DamageRuntime)
  Match3Harness.Eq(Board.cells[1].content.hp, 1)
  Match3DamageResolver.Apply(Board, Catalog, RuleContext, RuleContext:Attack({
    RuleContext:Get(1, 1)
  }, "adjacent"), DamageRuntime)
  if Board.cells[1].content then
    return Match3Failure.Reject("Tests/Entities/Match3DigCloudEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Board.score, 20)
end

return Match3DigCloudEntityRuleTests
