local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")

local function Match3BombBombComboRuleTests(Catalog)
  local Cells = {}
  for Index = 1, 25 do
    Cells[Index] = {
      content = {type = "Snow", hp = 2}
    }
  end
  local Board = Match3Harness.Board(5, 5, Cells)
  local RuleContext = Match3Harness.Context(Board, Catalog)
  local Effects = Catalog.Get("Combos", "BombBomb").Build(RuleContext, RuleContext:Get(3, 2), RuleContext:Get(3, 3))
  Match3Harness.Eq(#Effects, 25)
  Match3Harness.Hit(Board, Catalog, function()
    return Effects
  end)
  Match3Harness.Eq(Board.cells[13].content.hp, 1, "\231\187\132\229\144\136\233\135\141\229\143\160\229\140\186\229\143\170\230\137\163\228\184\128\229\177\130")
  Match3Harness.Eq(Board.score, 250)
end

return Match3BombBombComboRuleTests
