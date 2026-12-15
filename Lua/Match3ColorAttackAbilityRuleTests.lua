local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")

local function Match3ColorAttackAbilityRuleTests(Catalog)
  local Board = Match3Harness.Board(1, 3, {
    {
      content = Match3Harness.Animal(1)
    },
    {
      content = Match3Harness.Animal(2)
    },
    {
      content = Match3Harness.Animal(1, "Bomb")
    }
  })
  local Hits = Catalog.Get("Abilities", "ColorAttack").Build(Match3Harness.Context(Board, Catalog), 1)
  Match3Harness.Eq(#Hits, 2)
  Match3Harness.Eq(Hits[1].attack, Hits[2].attack)
  Match3Harness.Eq(#Catalog.Get("Abilities", "ColorAttack").Build(Match3Harness.Context(Board, Catalog), 6), 0)
end

return Match3ColorAttackAbilityRuleTests
