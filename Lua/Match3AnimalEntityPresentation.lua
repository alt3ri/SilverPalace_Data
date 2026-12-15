local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3AnimalEntityPresentation = {bDeferFeedbackDecorations = true}

function Match3AnimalEntityPresentation.GetStyle(Config, Entity)
  return Config.GemsByColor[Entity.color or 1]
end

function Match3AnimalEntityPresentation.GetFeedbackEffectId(Config, Entity, FeedbackKind)
  local Binding = Entity.special and Config.GemFeedback.Specials[Entity.special] or Config.GemFeedback.Colors[tostring(Entity.color or 1)]
  return Binding and Binding[FeedbackKind .. "EffectId"] or ""
end

function Match3AnimalEntityPresentation.GetAppearanceFeedbackKind(Before, After)
  if After.special and (not Before or Before.special ~= After.special) then
    return "Create"
  end
end

return Match3Failure.Expose(Match3AnimalEntityPresentation)
