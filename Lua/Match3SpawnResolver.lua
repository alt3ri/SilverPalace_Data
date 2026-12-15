local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3BoardModel = require(Match3ModulePath .. "Core/Match3BoardModel")
local Match3EntitySpecValidator = require(Match3ModulePath .. "Core/Match3EntitySpecValidator")
local Match3Random = require(Match3ModulePath .. "Core/Match3Random")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3GoalTracker = require(Match3ModulePath .. "Core/Match3GoalTracker")
local Match3ResolveTrace = require(Match3ModulePath .. "Core/Match3ResolveTrace")
local Match3SpawnResolver = {}

local function WeightedChoice(RandomStream, Entries)
  local Total = 0
  for _, Entry in ipairs(Entries) do
    Total = Total + Entry.weight
  end
  local Pick = Match3Random.Index(RandomStream, Total)
  for _, Entry in ipairs(Entries) do
    Pick = Pick - Entry.weight
    if Pick <= 0 then
      return Entry
    end
  end
  return Match3Failure.Reject("\230\157\131\233\135\141\230\138\189\229\143\150\230\156\170\229\145\189\228\184\173\239\188\140\230\149\176\230\141\174\230\136\150\233\154\143\230\156\186\232\190\185\231\149\140\233\148\153\232\175\175")
end

local function Place(Board, Catalog, Cell, Slot, Spec, Effect)
  Cell[Slot] = Match3BoardModel.Entity(Board, Spec)
  Match3GoalTracker.Emit(Board, Catalog, {
    kind = "spawned",
    id = Cell[Slot].id,
    type = Cell[Slot].type,
    r = Cell.r,
    c = Cell.c,
    slot = Slot,
    source = Effect.source,
    sourceEntityId = Effect.sourceEntityId
  })
  local FeedbackSequence = Match3ResolveTrace.Record(Board, "entityFeedback", {
    FeedbackKind = "Spawn",
    Source = Effect.source,
    SourceEntityId = Effect.sourceEntityId,
    BindingKind = Effect.presentationBindingKind,
    BindingId = Effect.presentationBindingId,
    State = {
      Entity = Cell[Slot],
      Row = Cell.r,
      Column = Cell.c,
      Slot = Slot
    }
  })
  Match3ResolveTrace.Capture(Board, "produce", {
    FeedbackSequence = FeedbackSequence,
    Source = Effect.source,
    SourceEntityId = Effect.sourceEntityId,
    EntityId = Cell[Slot].id
  })
end

function Match3SpawnResolver.SpawnContent(Board, Catalog, Effect)
  Catalog.Get("Abilities", "WeightedSpawn").ValidateBuilders(Effect.builders, Catalog)
  local Cell = Match3BoardModel.Get(Board, Effect.r, Effect.c)
  if not Match3BoardModel.CanReceiveContent(Board, Cell, Catalog) then
    return false
  end
  local Builder = WeightedChoice(Board.rng, Effect.builders)
  local Spec = Match3Util.Copy(Builder.entity)
  local Colors = not (not Builder.colorWeights and Builder.useLevelColors) or Board.level.colorWeights or {
    1,
    1,
    1,
    1,
    1,
    1
  }
  if Colors then
    local ColorEntries = {}
    for Color, Weight in ipairs(Colors) do
      ColorEntries[Color] = {weight = Weight, color = Color}
    end
    Spec.color = WeightedChoice(Board.rng, ColorEntries).color
  end
  if Builder.specialWeights then
    local Special = WeightedChoice(Board.rng, Builder.specialWeights).special
    Spec.special = "" ~= Special and Special or nil
  end
  Match3EntitySpecValidator.Check(Spec, "content", Catalog)
  Place(Board, Catalog, Cell, "content", Spec, Effect)
  return true
end

function Match3SpawnResolver.PlaceCover(Board, Catalog, Cell, Spec, Effect)
  Match3EntitySpecValidator.Check(Spec, "cover", Catalog)
  if not Cell or Cell.hole or Cell.cover or not Match3BoardModel.Query(Board, Cell, "coverHost", Catalog) then
    return nil
  end
  Place(Board, Catalog, Cell, "cover", Match3Util.Copy(Spec), Effect)
  return Cell.cover
end

function Match3SpawnResolver.ScatterCovers(Board, Catalog, Effect)
  Match3EntitySpecValidator.Check(Effect.spec, "cover", Catalog)
  if not (type(Effect.count) == "number" and 0 == Effect.count % 1 and Effect.count >= 1) or not (Effect.count <= 270) then
    return Match3Failure.Reject("\233\157\158\230\179\149\230\149\163\229\184\131\230\149\176\233\135\143")
  end
  if type(Effect.overflowCredit) ~= "boolean" then
    return Match3Failure.Reject("\233\157\158\230\179\149\230\186\162\229\135\186\231\155\174\230\160\135\229\188\128\229\133\179")
  end
  local Targets = {}
  for _, Cell in ipairs(Board.cells) do
    if not Cell.hole and not Cell.cover and Match3BoardModel.Query(Board, Cell, "coverHost", Catalog) then
      Targets[#Targets + 1] = Cell
    end
  end
  local PlacedCount = math.min(Effect.count, #Targets)
  for Index = 1, PlacedCount do
    local Target = table.remove(Targets, Match3Random.Index(Board.rng, #Targets))
    Place(Board, Catalog, Target, "cover", Match3Util.Copy(Effect.spec), Effect)
  end
  if Effect.overflowCredit and PlacedCount < Effect.count then
    Match3GoalTracker.Emit(Board, Catalog, {
      kind = "credited",
      type = Effect.spec.type,
      amount = Effect.count - PlacedCount,
      reason = "unplaced",
      sourceEntityId = Effect.sourceEntityId
    })
    Match3ResolveTrace.Capture(Board, "credit", {
      Source = Effect.source,
      SourceEntityId = Effect.sourceEntityId
    })
  end
  return PlacedCount
end

return Match3Failure.Expose(Match3SpawnResolver)
