local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")

local function Match3SnowEntityRuleTests(Catalog)
  local Board = Match3Harness.Board(1, 1, {
    {
      content = {type = "Snow", hp = 2}
    }
  })
  Match3Harness.Hit(Board, Catalog, function(RuleContext)
    local HitRequest = RuleContext:Attack({
      RuleContext:Get(1, 1)
    }, "adjacent")
    HitRequest[2] = Match3Util.Copy(HitRequest[1])
    return HitRequest
  end)
  Match3Harness.Eq(Board.cells[1].content.hp, 1)
  Match3Harness.Eq(Board.score, 10)
  Match3Harness.Hit(Board, Catalog, function(RuleContext)
    return RuleContext:Attack({
      RuleContext:Get(1, 1)
    }, "special")
  end)
  if Board.cells[1].content then
    return Match3Failure.Reject("Tests/Entities/Match3SnowEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Board.score, 20)
end

return Match3SnowEntityRuleTests
