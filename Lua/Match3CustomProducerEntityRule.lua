local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3CustomProducerEntityRule = {
  slot = "routeProducer",
  allowsGoal = false,
  configFields = {
    productionPolicy = true,
    initialCount = true,
    swapInterval = true,
    aliveMax = true,
    totalMax = true
  },
  runtimeFields = {
    routeId = true,
    elapsedSwaps = true,
    pending = true,
    produced = true,
    initialPending = true
  }
}

function Match3CustomProducerEntityRule.Validate(Entity)
  if Entity.productionPolicy ~= "ValidSwapCreditV1" then
    return Match3Failure.Reject("\232\135\170\229\174\154\228\185\137\231\148\159\228\186\167\229\191\133\233\161\187\230\152\190\229\188\143ValidSwapCreditV1")
  end
  for Field, Bounds in pairs({
    initialCount = {0, 1},
    swapInterval = {1, 999},
    aliveMax = {1, 270},
    totalMax = {1, 1000000}
  }) do
    local Value = Entity[Field]
    if not (type(Value) == "number" and 0 == Value % 1 and Value >= Bounds[1]) or not (Value <= Bounds[2]) then
      return Match3Failure.Reject("\232\156\151\231\137\155\231\148\159\230\136\144\229\143\163\229\143\130\230\149\176\230\151\160\230\149\136\239\188\154" .. Field)
    end
  end
  if not (Entity.totalMax >= Entity.initialCount) then
    return Match3Failure.Reject("\229\136\157\229\167\139\231\148\159\230\136\144\228\184\141\232\131\189\232\182\133\232\191\135\230\128\187\233\133\141\233\162\157")
  end
  if Entity.hp ~= nil or nil ~= Entity.color or nil ~= Entity.special then
    return Match3Failure.Reject("\231\148\159\230\136\144\229\143\163\230\178\161\230\156\137hp/\233\162\156\232\137\178/\231\137\185\230\174\138\230\163\139\229\173\144")
  end
  if nil ~= Entity.elapsedSwaps then
    if not ("number" == type(Entity.elapsedSwaps) and 0 == Entity.elapsedSwaps % 1 and Entity.elapsedSwaps >= 0) or not (Entity.elapsedSwaps < Entity.swapInterval) then
      return Match3Failure.Reject("\231\148\159\230\136\144\229\143\163\228\186\164\230\141\162\232\174\161\230\149\176\230\151\160\230\149\136")
    end
    if 0 ~= Entity.pending and 1 ~= Entity.pending then
      return Match3Failure.Reject("\231\148\159\230\136\144\229\143\163\229\143\170\228\191\157\231\149\153\228\184\128\228\187\189\233\162\157\229\186\166")
    end
    if not ("number" == type(Entity.produced) and 0 == Entity.produced % 1 and Entity.produced >= 0) or not (Entity.produced <= Entity.totalMax) then
      return Match3Failure.Reject("\231\148\159\230\136\144\229\143\163\231\180\175\232\174\161\230\149\176\233\135\143\230\151\160\230\149\136")
    end
    if nil ~= Entity.initialPending and (Entity.initialPending ~= true or 1 ~= Entity.initialCount or 0 ~= Entity.produced or 0 ~= Entity.pending or 0 ~= Entity.elapsedSwaps) then
      return Match3Failure.Reject("\233\154\144\232\151\143\229\136\157\229\167\139\230\138\149\230\148\190\228\185\137\229\138\161\229\143\170\232\131\189\229\156\168\229\176\154\230\156\170\231\148\159\228\186\167/\231\180\175\232\174\161\229\155\158\229\144\136\230\151\182\228\191\157\231\149\153\239\188\140\228\184\141\229\143\175\228\188\170\233\128\160\229\133\141\232\180\185\233\162\157\229\186\166")
    end
  end
end

return Match3Failure.Expose(Match3CustomProducerEntityRule)
