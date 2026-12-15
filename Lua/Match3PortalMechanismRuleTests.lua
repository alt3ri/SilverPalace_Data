local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")

local function Match3PortalMechanismRuleTests(Catalog)
  local Board = Match3Harness.Board(2, 2, {
    {},
    {},
    {
      content = Match3Harness.Animal(1)
    },
    {}
  })
  Board.level.portals = {
    ["2,1"] = {r = 1, c = 2}
  }
  local Match3LevelValidator = require(Match3ModulePath .. "Core/Match3LevelValidator")
  if not Match3LevelValidator.Check(Board.level, Catalog) then
    return Match3Failure.Reject("Tests/Mechanisms/Match3PortalMechanismRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  require(Match3ModulePath .. "Core/Match3GravityResolver").Resolve(Board, Catalog, Match3Harness.Context(Board, Catalog))
  if not Board.cells[4].content then
    return Match3Failure.Reject("Tests/Mechanisms/Match3PortalMechanismRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Board.cells[4].content.color, 1)
  Board.level.portals["2,2"] = {r = 1, c = 1}
  Match3Harness.Eq(Match3Failure.Try(Match3LevelValidator.Check, Board.level, Catalog), false)
end

return Match3PortalMechanismRuleTests
