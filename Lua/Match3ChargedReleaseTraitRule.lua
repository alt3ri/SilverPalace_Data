local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ChargedReleaseTraitRule = {}

function Match3ChargedReleaseTraitRule.Hit(Entity)
  local HitResult = {blocks = true}
  if not Entity.ready then
    local RemainingHp = (Entity.hp or 3) - 1
    HitResult = {
      loss = 1,
      patch = {
        hp = math.max(1, RemainingHp),
        ready = RemainingHp <= 0
      },
      blocks = true
    }
  end
  return HitResult
end

return Match3Failure.Expose(Match3ChargedReleaseTraitRule)
