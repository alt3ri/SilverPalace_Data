local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")

local function Match3AdjacentHitTraitRuleTests(Catalog)
  Match3Harness.Eq(Catalog.Get("Traits", "AdjacentHit").acceptsAdjacent, true)
  local Board = Match3Harness.Board(1, 2, {
    {
      content = Match3Harness.Animal(1)
    },
    {
      content = {type = "Snow", hp = 2}
    }
  })
  Match3Harness.Hit(Board, Catalog, function(RuleContext)
    return RuleContext:Attack({
      RuleContext:Get(1, 1)
    }, "match")
  end)
  Match3Harness.Eq(Board.cells[2].content.hp, 1, "\231\156\159\229\174\158\233\130\187\230\182\136\229\186\148\230\137\163\228\184\128\229\177\130")
end

return Match3AdjacentHitTraitRuleTests
