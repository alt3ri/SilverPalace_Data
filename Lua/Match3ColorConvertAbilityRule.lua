local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ColorConvertAbilityRule = {}

function Match3ColorConvertAbilityRule.Build(RuleContext, Color, Special, Activate, Limit, NewColor)
  local Results = {}
  for _, Cell in ipairs(RuleContext:Cells()) do
    local Entity = Cell.content
    if Entity and Entity.color == Color and RuleContext:Query(Cell.r, Cell.c, "specialConvertible") then
      Results[#Results + 1] = {
        kind = "transform",
        r = Cell.r,
        c = Cell.c,
        special = Special,
        color = NewColor,
        activate = Activate
      }
      if Limit and Limit <= #Results then
        break
      end
    end
  end
  return Results
end

return Match3Failure.Expose(Match3ColorConvertAbilityRule)
