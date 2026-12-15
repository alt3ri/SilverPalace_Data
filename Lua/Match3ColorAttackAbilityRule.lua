local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ColorAttackAbilityRule = {}

function Match3ColorAttackAbilityRule.Build(RuleContext, Color)
  local Cells = {}
  for _, Cell in ipairs(RuleContext:Cells()) do
    if Cell.content and Cell.content.color == Color and RuleContext:Query(Cell.r, Cell.c, "colorAttackTarget") then
      Cells[#Cells + 1] = Cell
    end
  end
  return RuleContext:Attack(Cells, "special")
end

return Match3Failure.Expose(Match3ColorAttackAbilityRule)
