local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3FullBoardAttackAbilityRule = {}

function Match3FullBoardAttackAbilityRule.Build(RuleContext, Entity, Origin, Parameters)
  if nil ~= Parameters and (type(Parameters) ~= "table" or nil ~= next(Parameters)) then
    return Match3Failure.Reject("FullBoardAttack\228\184\141\230\142\165\229\143\151\233\162\157\229\164\150\229\143\130\230\149\176")
  end
  local Cells = {}
  for _, Cell in ipairs(RuleContext:Cells()) do
    if not Cell.hole then
      Cells[#Cells + 1] = {
        r = Cell.r,
        c = Cell.c
      }
    end
  end
  if 0 == #Cells then
    return Cells
  end
  return RuleContext:Attack(Cells, "entity", {
    EntityId = Entity.id,
    Origin = {
      r = Origin.r,
      c = Origin.c
    }
  })
end

return Match3Failure.Expose(Match3FullBoardAttackAbilityRule)
