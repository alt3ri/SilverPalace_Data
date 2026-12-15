local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ThrowPriorityAbilityRule = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Rules/Abilities/Match3ThrowPriorityAbilityRule")
local Match3ThrowAbilityRule = {}

function Match3ThrowAbilityRule.Build(RuleContext, Count, Color, SourceType)
  local Results, Candidates = {}, {}
  for _, Cell in ipairs(RuleContext:Cells()) do
    local Entity = Cell.content
    if Entity and RuleContext:Query(Cell.r, Cell.c, "throwTarget") and Entity.color ~= Color then
      Candidates[#Candidates + 1] = {
        r = Cell.r,
        c = Cell.c
      }
    end
  end
  for _, Position in ipairs(Match3ThrowPriorityAbilityRule.Order(RuleContext, Candidates, SourceType)) do
    Results[#Results + 1] = {
      kind = "transform",
      r = Position.r,
      c = Position.c,
      color = Color
    }
    if Count <= #Results then
      break
    end
  end
  return Results
end

return Match3Failure.Expose(Match3ThrowAbilityRule)
