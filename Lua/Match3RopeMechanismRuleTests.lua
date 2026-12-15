local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")

local function Match3RopeMechanismRuleTests(Catalog)
  local Board = Match3Harness.Board(2, 1, {
    {
      content = Match3Harness.Animal(1)
    },
    {}
  })
  Board.level.ropes = {
    ["1,1:2,1"] = true
  }
  local RuleContext = Match3Harness.Context(Board, Catalog)
  Match3Harness.Eq(Catalog.Get("Mechanisms", "Rope").Blocks(Board.level, 1, 1, 2, 1), true)
  require(Match3ModulePath .. "Core/Match3GravityResolver").Resolve(Board, Catalog, RuleContext)
  if not Board.cells[1].content or not not Board.cells[2].content then
    return Match3Failure.Reject("Tests/Mechanisms/Match3RopeMechanismRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
end

return Match3RopeMechanismRuleTests
