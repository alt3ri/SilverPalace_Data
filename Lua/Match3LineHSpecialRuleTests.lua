local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")

local function Match3LineHSpecialRuleTests(Catalog)
  local Cells = {}
  for Index = 1, 9 do
    Cells[Index] = {
      content = Match3Harness.Animal(Index % 2 + 1)
    }
  end
  local Board = Match3Harness.Board(3, 3, Cells)
  local RuleContext = Match3Harness.Context(Board, Catalog)
  local Effects = Catalog.Get("Specials", "LineH").Activate(RuleContext, {special = "LineH"}, RuleContext:Get(2, 2))
  Match3Harness.Eq(#Effects, 3)
  Match3Harness.Hit(Board, Catalog, function()
    return Effects
  end)
  if not (Board.score > 0) then
    return Match3Failure.Reject("\230\191\128\230\180\187\229\191\133\233\161\187\228\186\167\231\148\159\231\156\159\229\174\158\229\143\151\229\135\187")
  end
end

return Match3LineHSpecialRuleTests
