local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3LayeredTraitRule = {}

function Match3LayeredTraitRule.Hit(Entity)
  local Hp = Entity.hp or 1
  local HitResult = {
    loss = 1,
    remove = Hp <= 1,
    patch = {
      hp = Hp - 1
    }
  }
  return HitResult
end

return Match3Failure.Expose(Match3LayeredTraitRule)
