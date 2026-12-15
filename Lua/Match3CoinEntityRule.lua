local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3CoinEntityRule = {
  movable = true,
  attackTarget = true,
  traits = {
    "AdjacentHit",
    "LineStop"
  }
}

function Match3CoinEntityRule.Hit()
  local HitResult = {remove = true, loss = 1}
  return HitResult
end

return Match3Failure.Expose(Match3CoinEntityRule)
