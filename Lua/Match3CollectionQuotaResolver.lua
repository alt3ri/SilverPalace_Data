local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3ResolveTrace = require(Match3ModulePath .. "Core/Match3ResolveTrace")
local Match3GoalTracker = require(Match3ModulePath .. "Core/Match3GoalTracker")
local Match3CollectionQuotaResolver = {}

function Match3CollectionQuotaResolver.Validate(Level)
  if Level.collectionQuotas == nil then
    return
  end
  if type(Level.collectionQuotas) ~= "table" then
    return Match3Failure.Reject("collectionQuotas\229\191\133\233\161\187\228\184\186\229\173\151\229\133\184")
  end
  for QuotaId, Definition in pairs(Level.collectionQuotas) do
    if not (type(QuotaId) == "string" and #QuotaId <= 64) or not QuotaId:match("^[%w_.%-]+$") then
      return Match3Failure.Reject("collectionQuotas\233\162\157\229\186\166ID\233\157\158\230\179\149")
    end
    if type(Definition) ~= "table" then
      return Match3Failure.Reject("collectionQuotas." .. QuotaId .. "\229\191\133\233\161\187\228\184\186\232\161\168")
    end
    for Field in pairs(Definition) do
      if "count" ~= Field then
        return Match3Failure.Reject("\230\156\170\231\159\165collectionQuotas\229\173\151\230\174\181\239\188\154" .. tostring(Field))
      end
    end
    if not (type(Definition.count) == "number" and 0 == Definition.count % 1 and Definition.count >= 1) or not (Definition.count <= 1000000000) then
      return Match3Failure.Reject("collectionQuotas." .. QuotaId .. ".count\229\191\133\233\161\187\228\184\186\230\173\163\230\149\180\230\149\176")
    end
  end
end

function Match3CollectionQuotaResolver.Initialize(Board)
  if Board.level.collectionQuotas and next(Board.level.collectionQuotas) then
    Board.collectionQuotas = {}
    for QuotaId, Definition in pairs(Board.level.collectionQuotas) do
      Board.collectionQuotas[QuotaId] = {
        remaining = Definition.count,
        collected = 0
      }
    end
  end
end

function Match3CollectionQuotaResolver.Check(Board)
  for QuotaId, State in pairs(Board.collectionQuotas or {}) do
    local Definition = (Board.level.collectionQuotas or {})[QuotaId]
    if not Definition then
      return Match3Failure.Reject("\230\174\139\231\149\153\230\156\170\231\159\165\233\162\157\229\186\166\231\138\182\230\128\129")
    end
    if not (type(State.remaining) == "number" and 0 == State.remaining % 1 and State.remaining >= 0 and "number" == type(State.collected) and 0 == State.collected % 1 and State.collected >= 0) or State.remaining + State.collected ~= Definition.count then
      return Match3Failure.Reject("\229\133\177\228\186\171\233\162\157\229\186\166\229\174\136\230\129\146\229\164\177\232\180\165\239\188\154" .. QuotaId)
    end
  end
  for QuotaId in pairs(Board.level.collectionQuotas or {}) do
    if not Board.collectionQuotas or not Board.collectionQuotas[QuotaId] then
      return Match3Failure.Reject("\229\133\177\228\186\171\233\162\157\229\186\166\231\138\182\230\128\129\231\188\186\229\164\177\239\188\154" .. QuotaId)
    end
  end
end

function Match3CollectionQuotaResolver.Collect(Board, Catalog, Effect)
  local State = Board.collectionQuotas and Board.collectionQuotas[Effect.quotaId]
  if not State then
    return Match3Failure.Reject("\230\156\170\229\163\176\230\152\142\229\133\177\228\186\171\233\162\157\229\186\166\239\188\154" .. tostring(Effect.quotaId))
  end
  if 0 == State.remaining then
    return nil
  end
  State.remaining = State.remaining - 1
  State.collected = State.collected + 1
  local FeedbackSequence = Match3ResolveTrace.Record(Board, "entityFeedback", {
    FeedbackKind = "Collect",
    Source = "collectionQuota",
    SourceEntityId = Effect.sourceEntityId,
    State = Effect.state
  })
  Match3GoalTracker.Emit(Board, Catalog, {
    kind = "quotaCollected",
    quotaId = Effect.quotaId,
    amount = 1,
    id = Effect.sourceEntityId,
    type = Effect.state.Entity.type,
    r = Effect.r,
    c = Effect.c
  }, Effect.state)
  return FeedbackSequence
end

return Match3Failure.Expose(Match3CollectionQuotaResolver)
