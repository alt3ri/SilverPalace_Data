local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")

local function Match3CageEntityRuleTests(Catalog)
  local Board = Match3Harness.Board(1, 1, {
    {
      content = Match3Harness.Animal(2),
      cover = {type = "Cage", hp = 1},
      ground = {type = "Ice", hp = 2}
    }
  })
  Match3Harness.Hit(Board, Catalog, function(RuleContext)
    return RuleContext:Attack({
      RuleContext:Get(1, 1)
    }, "adjacent")
  end)
  if not Board.cells[1].cover then
    return Match3Failure.Reject("Tests/Entities/Match3CageEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Hit(Board, Catalog, function(RuleContext)
    local Hits = RuleContext:Attack({
      RuleContext:Get(1, 1)
    }, "special")
    Hits[2] = Match3Util.Copy(Hits[1])
    return Hits
  end)
  if Board.cells[1].cover or not Board.cells[1].content then
    return Match3Failure.Reject("Tests/Entities/Match3CageEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Board.cells[1].ground.hp, 2)
  Match3Harness.Hit(Board, Catalog, function(RuleContext)
    return RuleContext:Attack({
      RuleContext:Get(1, 1)
    }, "special")
  end)
  if Board.cells[1].content then
    return Match3Failure.Reject("Tests/Entities/Match3CageEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Board.cells[1].ground.hp, 1, "\231\139\172\231\171\139\229\144\142\231\187\173\230\148\187\229\135\187\230\137\141\229\133\129\232\174\184\231\169\191\233\128\143\229\183\178\231\160\180\231\137\162\231\172\188")
end

return Match3CageEntityRuleTests
