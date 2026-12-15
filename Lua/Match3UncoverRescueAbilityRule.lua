local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3UncoverRescueAbilityRule = {}

function Match3UncoverRescueAbilityRule.Build(RuleContext, Entity, Cell, Slot)
  local Requests = {}
  local Parts = RuleContext:Footprint(Cell.r, Cell.c, Slot)
  local Identities = {}
  for _, Part in ipairs(Parts) do
    if RuleContext:QuerySlot(Part.r, Part.c, "ground", "rescueBlocker") then
      return Requests
    end
    Identities[#Identities + 1] = {
      r = Part.r,
      c = Part.c,
      id = Part.entity.id
    }
  end
  Requests[1] = {
    kind = "rescueFootprint",
    r = Cell.r,
    c = Cell.c,
    slot = Slot,
    id = Entity.id,
    parts = Identities
  }
  return Requests
end

return Match3Failure.Expose(Match3UncoverRescueAbilityRule)
