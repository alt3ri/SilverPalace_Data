local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3SpreadAbilityRule = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Rules/Abilities/Match3SpreadAbilityRule")
local Match3VenomTurnAbilityRule = {}

function Match3VenomTurnAbilityRule.Build(RuleContext, Entity)
  local FirstId
  for _, Cell in ipairs(RuleContext:Cells()) do
    if Cell.content and RuleContext:Query(Cell.r, Cell.c, "venomSource") then
      FirstId = Cell.content.id
      break
    end
  end
  local EffectRequests = {}
  if FirstId == Entity.id and not RuleContext:HasEvent("removed", "Venom") then
    EffectRequests = Match3SpreadAbilityRule.Build(RuleContext, "Venom", "venomSource")
  end
  return EffectRequests
end

return Match3Failure.Expose(Match3VenomTurnAbilityRule)
