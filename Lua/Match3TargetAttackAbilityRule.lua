local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3TargetAttackAbilityRule = {}

function Match3TargetAttackAbilityRule.Build(RuleContext, SourceEntity, Origin, Parameters)
  local Count = Parameters and Parameters.count
  if not (type(Count) == "number" and 0 == Count % 1 and Count >= 1) or not (Count <= 270) then
    return Match3Failure.Reject("TargetAttack.count\229\191\133\233\161\187\228\184\1861\226\128\148270\230\149\180\230\149\176")
  end
  local Targets = {}
  for _, Cell in ipairs(RuleContext:Cells()) do
    if not Cell.hole then
      for _, Slot in ipairs({
        "cover",
        "content",
        "ground"
      }) do
        local Entity = Cell[Slot]
        if Entity and not RuleContext:QuerySlot(Cell.r, Cell.c, Slot, "attackTransparent") then
          if Entity.id ~= SourceEntity.id and RuleContext:QuerySlot(Cell.r, Cell.c, Slot, "attackTarget") then
            Targets[#Targets + 1] = {
              r = Cell.r,
              c = Cell.c
            }
          end
          break
        end
      end
    end
    if Count <= #Targets then
      break
    end
  end
  if 0 == #Targets then
    local EmptyRequests = {}
    return EmptyRequests
  end
  return RuleContext:Attack(Targets, "entity", {
    Origin = {
      r = Origin.r,
      c = Origin.c
    },
    EntityId = SourceEntity.id
  })
end

return Match3Failure.Expose(Match3TargetAttackAbilityRule)
