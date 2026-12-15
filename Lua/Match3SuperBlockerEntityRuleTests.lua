local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3BoardModel = require(Match3ModulePath .. "Core/Match3BoardModel")

local function Match3SuperBlockerEntityRuleTests(Catalog)
  local Board = Match3Harness.Board(1, 1, {
    {
      content = {
        type = "SuperBlocker"
      }
    }
  })
  local EntityId = Board.cells[1].content.id
  for _, Property in ipairs({
    "movable",
    "matchable",
    "attackTarget"
  }) do
    if Match3BoardModel.Query(Board, Board.cells[1], Property, Catalog) then
      return Match3Failure.Reject("Tests/Entities/Match3SuperBlockerEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  for _, Source in ipairs({
    "match",
    "adjacent",
    "special",
    "item"
  }) do
    Match3Harness.Hit(Board, Catalog, function(RuleContext)
      return RuleContext:Attack({
        RuleContext:Get(1, 1)
      }, Source)
    end)
    Match3Harness.Eq(Board.cells[1].content.id, EntityId)
  end
  Match3Harness.Eq(Board.score, 0)
  Match3Harness.Eq(#Board.events, 0)
end

return Match3SuperBlockerEntityRuleTests
