local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3DirectionalCoverAbilityRule = {}

function Match3DirectionalCoverAbilityRule.Build(RuleContext, Entity, Cell, Operation, bFull, AttackId)
  if "grow" ~= Operation and "retract" ~= Operation then
    return Match3Failure.Reject("\229\174\154\229\144\145\232\166\134\231\155\150\230\147\141\228\189\156\233\157\158\230\179\149")
  end
  if nil ~= bFull and type(bFull) ~= "boolean" then
    return Match3Failure.Reject("\229\133\168\230\148\182\229\155\158\229\188\128\229\133\179\229\191\133\233\161\187\228\184\186\229\184\131\229\176\148")
  end
  if nil ~= AttackId and (type(AttackId) ~= "number" or 0 ~= AttackId % 1 or not (AttackId > 0)) then
    return Match3Failure.Reject("\230\148\182\229\155\158\230\148\187\229\135\187\232\186\171\228\187\189\233\157\158\230\179\149")
  end
  local OwnerId = Entity.ownerId or Entity.id
  local OwnerCell
  for _, Candidate in ipairs(RuleContext:Cells()) do
    if Candidate.content and Candidate.content.id == OwnerId then
      OwnerCell = Candidate
      break
    end
  end
  if not OwnerCell then
    return Match3Failure.Reject("\229\174\154\229\144\145\232\166\134\231\155\150\230\157\165\230\186\144\231\188\186\229\176\145\229\164\180\233\131\168")
  end
  if "grow" == Operation and not not Entity.ownerId then
    return Match3Failure.Reject("\233\131\168\228\187\182\228\184\141\232\131\189\232\135\170\232\161\140\231\148\159\233\149\191")
  end
  local Requests = {
    {
      kind = "directionalCover",
      operation = Operation,
      r = OwnerCell.r,
      c = OwnerCell.c,
      id = OwnerId,
      sourceEntityId = Entity.id,
      sourceRow = Cell.r,
      sourceColumn = Cell.c,
      sourceSlot = Entity.ownerId and "cover" or "content",
      fromIndex = "retract" == Operation and (bFull and 1 or Entity.segmentIndex or 1) or nil,
      source = "grow" == Operation and "turn" or "retract",
      attack = AttackId
    }
  }
  return Requests
end

return Match3Failure.Expose(Match3DirectionalCoverAbilityRule)
