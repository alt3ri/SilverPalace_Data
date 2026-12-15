local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3Util = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Util")
local Match3EntityFeedbackPresentation = {}
local Match3Footprint = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Footprint")
local Match3Catalog = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Catalog/Match3Catalog")

function Match3EntityFeedbackPresentation.Append(Packet, State, FeedbackKind, Config, StartSeconds, DeferredDecorations)
  local Presenter = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Presentation/Match3PresentationRegistry").Entities[State.Entity.type]
  local BindingId = Presenter and Presenter.GetFeedbackBindingId and Presenter.GetFeedbackBindingId(State.Entity) or State.Entity.type
  local Binding = Config.Bindings.EntityFeedbackEffectBindings[BindingId]
  local Field = FeedbackKind .. "EffectId"
  local Layer = Binding and Binding.Layers and Binding.Layers[tostring(State.Entity.hp or 1)]
  local AppearanceQuery = Presenter and (Presenter.GetFeedbackAppearanceKey or Presenter.GetAppearanceKey)
  local AppearanceKey = AppearanceQuery and AppearanceQuery(State.Entity)
  local AppearanceBinding = Binding and Binding.Appearances and Binding.Appearances[AppearanceKey]
  local EffectId = Layer and Layer[Field]
  if nil == EffectId then
    EffectId = AppearanceBinding and AppearanceBinding[Field]
  end
  if nil == EffectId then
    EffectId = Binding and Binding[Field]
  end
  if Presenter and Presenter.GetFeedbackEffectId then
    EffectId = Presenter.GetFeedbackEffectId(Config, State.Entity, FeedbackKind)
  end
  local Effect = EffectId and Config.Effects[EffectId]
  local Budget = math.floor(Config.MaxEffectInstances * Config.DecorationDensity)
  if not Effect or not Effect.bEnabled then
    return StartSeconds, StartSeconds
  end
  local bDeferred = Presenter and Presenter.bDeferFeedbackDecorations and nil ~= DeferredDecorations
  local CandidateId
  if bDeferred then
    DeferredDecorations.CandidateCount = DeferredDecorations.CandidateCount + 1
    CandidateId = DeferredDecorations.CandidateCount
    if DeferredDecorations.Selection and not DeferredDecorations.Selection[CandidateId] then
      return StartSeconds, StartSeconds
    end
  end
  local Destination = bDeferred and DeferredDecorations.Candidates or Packet.effects
  if Budget <= #Packet.effects or Budget <= #Destination then
    return StartSeconds, StartSeconds
  end
  local Width, Height = 1, 1
  if Effect.Placement == "EntityFootprint" then
    local Shape = Match3Footprint.Shape(State.Entity, Match3Catalog)
    Width, Height = Shape.cols, Shape.rows
  end
  local EffectInstance = {
    resource = Effect.WidgetResourceId,
    animation = Effect.AnimationName,
    delay = StartSeconds,
    duration = Effect.DurationSeconds,
    position = {
      State.Column - 1 + Width * 0.5,
      State.Row - 1 + Height * 0.5
    },
    size = {
      Width * Effect.DecorativeScale,
      Height * Effect.DecorativeScale
    },
    pivot = Match3Util.Copy(Effect.Pivot),
    referenceSize = Match3Util.Copy(Effect.ReferenceSize),
    layer = Effect.Layer,
    rotation = 0,
    animationStart = Effect.AnimationStartNormalized,
    animationEnd = Effect.AnimationEndNormalized,
    maxConcurrent = Effect.MaxConcurrent,
    impact = Effect.ImpactNormalizedTime,
    effectId = EffectId
  }
  if bDeferred then
    Destination[#Destination + 1] = {Id = CandidateId, Effect = EffectInstance}
  else
    Destination[#Destination + 1] = EffectInstance
  end
  return StartSeconds + Effect.DurationSeconds * Effect.ImpactNormalizedTime, StartSeconds + Effect.DurationSeconds
end

return Match3Failure.Expose(Match3EntityFeedbackPresentation)
