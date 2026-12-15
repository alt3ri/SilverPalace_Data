local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3BodyEntityPresentation = {
  RequiredStyleIds = {
    "Obstacle.Body"
  }
}

function Match3BodyEntityPresentation.GetStyle(Config, Entity)
  local OwnerPresenter = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Presentation/Match3PresentationRegistry").Entities[Entity.headItemType]
  if OwnerPresenter and OwnerPresenter.GetPartStyle then
    return OwnerPresenter.GetPartStyle(Config, Entity)
  end
  return Config.ObstacleStyles["Obstacle.Body"]
end

function Match3BodyEntityPresentation.GetAppearanceKey(Entity)
  return tostring(Entity.state or 0) .. (Entity.partCleared and ":Cleared" or "")
end

function Match3BodyEntityPresentation.GetFeedbackBindingId(Entity)
  local OwnerPresenter = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Presentation/Match3PresentationRegistry").Entities[Entity.headItemType]
  return OwnerPresenter and OwnerPresenter.GetPartStyle and Entity.headItemType or "Body"
end

return Match3Failure.Expose(Match3BodyEntityPresentation)
