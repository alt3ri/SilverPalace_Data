local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3BoardModel = require(Match3ModulePath .. "Core/Match3BoardModel")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3GoalTracker = require(Match3ModulePath .. "Core/Match3GoalTracker")
local Match3ResolveTrace = require(Match3ModulePath .. "Core/Match3ResolveTrace")
local Match3StableAbilityResolver = {}

function Match3StableAbilityResolver.Apply(Board, Catalog, RuleContext, Request)
  if Request.slot ~= "content" then
    return Match3Failure.Reject("\231\168\179\229\174\154\232\131\189\229\138\155\230\157\165\230\186\144\229\189\147\229\137\141\229\143\170\230\148\175\230\140\129content\230\167\189")
  end
  if type(Request.id) ~= "number" or 0 ~= Request.id % 1 or not (Request.id > 0) then
    return Match3Failure.Reject("\231\168\179\229\174\154\232\131\189\229\138\155\231\188\186\229\176\145\229\144\136\230\179\149\230\157\165\230\186\144\232\186\171\228\187\189")
  end
  if type(Request.reaction) ~= "string" or Request.reaction == "" then
    return Match3Failure.Reject("\231\168\179\229\174\154\232\131\189\229\138\155\231\188\186\229\176\145\229\143\141\229\186\148ID")
  end
  if type(Request.removeSource) ~= "boolean" then
    return Match3Failure.Reject("\231\168\179\229\174\154\232\131\189\229\138\155\229\191\133\233\161\187\230\152\190\229\188\143\229\174\140\230\136\144\231\173\150\231\149\165")
  end
  if (not Request.removeSource or Request.resetPatch ~= nil) and (Request.removeSource or type(Request.resetPatch) ~= "table" or not next(Request.resetPatch)) then
    return Match3Failure.Reject("\231\168\179\229\174\154\232\131\189\229\138\155\231\167\187\233\153\164/\229\164\141\228\189\141\231\173\150\231\149\165\229\134\178\231\170\129\230\136\150\231\188\186\229\164\177")
  end
  local Cell = Match3BoardModel.Get(Board, Request.r, Request.c)
  local Entity = Cell and Cell.content
  local Requests = {}
  if not (Entity and Entity.id == Request.id and Entity.ready) or RuleContext:CountEntityEvents("reacted", Entity.id) > 0 then
    return Requests
  end
  local Definition = Catalog.Get("Entities", Entity.type)
  local BeforeEntity = Match3Util.Copy(Entity)
  local AfterEntity = Match3Util.Copy(Entity)
  for Field, Value in pairs(Request.resetPatch or {}) do
    if not (Definition.runtimeFields or {})[Field] then
      return Match3Failure.Reject("\231\168\179\229\174\154\232\131\189\229\138\155\230\156\170\229\163\176\230\152\142\232\161\165\228\184\129\229\173\151\230\174\181\239\188\154" .. Field)
    end
    AfterEntity[Field] = Match3Util.Copy(Value)
  end
  if nil ~= AfterEntity.hp and (not ("number" == type(AfterEntity.hp) and 0 == AfterEntity.hp % 1 and AfterEntity.hp >= 1) or not (AfterEntity.hp <= (Definition.maxHp or AfterEntity.hp))) then
    return Match3Failure.Reject("\231\168\179\229\174\154\232\131\189\229\138\155\232\161\165\228\184\129\232\128\144\228\185\133\233\157\158\230\179\149")
  end
  if Definition.Validate then
    Definition.Validate(AfterEntity)
  end
  if not Request.removeSource and AfterEntity.ready ~= false then
    return Match3Failure.Reject("\231\168\179\229\174\154\232\131\189\229\138\155\229\164\141\228\189\141\229\144\142\229\191\133\233\161\187\233\128\128\229\135\186\229\176\177\231\187\170\230\128\129")
  end
  Requests = RuleContext:WithPresentationBinding("entity", Entity.type, function()
    return Catalog.Get("Abilities", Request.ability).Build(RuleContext, BeforeEntity, Match3Util.Copy(Cell), Request.parameters)
  end)
  local FeedbackSequence = Match3ResolveTrace.Record(Board, "entityFeedback", {
    FeedbackKind = "StateChange",
    Source = "stableAbility",
    State = {
      Entity = BeforeEntity,
      Row = Cell.r,
      Column = Cell.c,
      Slot = Request.slot
    }
  })
  Match3GoalTracker.Emit(Board, Catalog, {
    kind = "reacted",
    id = Entity.id,
    type = Entity.type,
    ability = Request.reaction,
    r = Cell.r,
    c = Cell.c,
    source = "stableAbility"
  })
  if Request.removeSource then
    Cell.content = nil
    Match3GoalTracker.Emit(Board, Catalog, {
      kind = "removed",
      id = Entity.id,
      type = Entity.type,
      r = Cell.r,
      c = Cell.c,
      source = "stableAbility"
    })
  else
    Cell.content = AfterEntity
  end
  return Requests, FeedbackSequence
end

return Match3Failure.Expose(Match3StableAbilityResolver)
