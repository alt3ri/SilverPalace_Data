local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")

local function Match3RoostEntityRuleTests(Catalog)
  local Board = Match3Harness.Board(1, 4, {
    {
      content = {type = "Roost", hp = 3}
    },
    {
      content = Match3Harness.Animal(1)
    },
    {
      content = Match3Harness.Animal(2)
    },
    {
      content = Match3Harness.Animal(3, "Bomb")
    }
  })
  local RuleContext = Match3Harness.Context(Board, Catalog)
  local Match3DamageResolver = require(Match3ModulePath .. "Core/Match3DamageResolver")
  local DamageRuntime = Match3DamageResolver.NewRuntime()
  for Index = 1, 3 do
    Match3DamageResolver.Apply(Board, Catalog, RuleContext, RuleContext:Attack({
      RuleContext:Get(1, 1),
      RuleContext:Get(1, 1)
    }, 1 == Index and "adjacent" or "item"), DamageRuntime)
  end
  if not Board.cells[1].content.ready then
    return Match3Failure.Reject("Tests/Entities/Match3RoostEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3DamageResolver.Apply(Board, Catalog, RuleContext, Catalog.Get("Entities", "Roost").Stable(RuleContext, RuleContext:Get(1, 1).content, RuleContext:Get(1, 1)), DamageRuntime)
  Match3Harness.Eq(Board.cells[1].content.hp, 3)
  Match3Harness.Eq(Board.cells[2].content.color, 6)
  Match3Harness.Eq(Board.cells[3].content.color, 6)
  Match3Harness.Eq(Board.cells[4].content.color, 3)
end

return Match3RoostEntityRuleTests
