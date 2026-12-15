local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3EntitySpecValidator = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3EntitySpecValidator")
local Match3SameColorLineAbilityRule = {}

function Match3SameColorLineAbilityRule.Validate(Parameters)
  if Parameters.selectionPolicy ~= "RowMajorV1" then
    return Match3Failure.Reject("SameColorLine.selectionPolicy\229\191\133\233\161\187\230\152\190\229\188\143RowMajorV1")
  end
  Match3EntitySpecValidator.CheckArray(Parameters.lineSpecials, 1, 2, "SameColorLine.lineSpecials")
  local Seen = {}
  for _, SpecialId in ipairs(Parameters.lineSpecials) do
    if "LineH" ~= SpecialId and "LineV" ~= SpecialId or not not Seen[SpecialId] then
      return Match3Failure.Reject("\231\155\180\231\186\191\230\150\185\229\144\145\229\191\133\233\161\187\228\184\186\228\186\146\229\188\130LineH/LineV")
    end
    Seen[SpecialId] = true
  end
end

function Match3SameColorLineAbilityRule.Build(RuleContext, Entity, Cell, Parameters)
  Match3SameColorLineAbilityRule.Validate(Parameters)
  if not (type(Entity.color) == "number" and 0 == Entity.color % 1 and Entity.color >= 1) or not (Entity.color <= 6) then
    return Match3Failure.Reject("Rules/Abilities/Match3SameColorLineAbilityRule.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Requests = {}
  for _, Candidate in ipairs(RuleContext:Cells()) do
    if Candidate.content and Candidate.content.id ~= Entity.id and Candidate.content.color == Entity.color and RuleContext:Query(Candidate.r, Candidate.c, "specialConvertible") then
      local TargetIndex = #Requests + 1
      Requests[TargetIndex] = {
        kind = "transform",
        id = Candidate.content.id,
        r = Candidate.r,
        c = Candidate.c,
        special = Parameters.lineSpecials[(TargetIndex - 1) % #Parameters.lineSpecials + 1],
        activate = true,
        sourceEntityId = Entity.id
      }
      if 3 == #Requests then
        break
      end
    end
  end
  return Requests
end

return Match3Failure.Expose(Match3SameColorLineAbilityRule)
