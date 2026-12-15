local gsd_Job_BirdBlock = _SP.MakeClass("Module/CommonSubModule/SubModule_GameplaySystemDispatcher/Jobs/gsd_Job_Base")

function gsd_Job_BirdBlock:OnConstruct(bFadein)
  self.IsJobFinished = false
  if bFadein then
    self:StartBlackFadeIn()
  end
end

function gsd_Job_BirdBlock:OnUnInitialize()
end

function gsd_Job_BirdBlock:OnBirdFadeInComplete()
  self.IsJobFinished = true
end

function gsd_Job_BirdBlock:IsFinished()
  return self.IsJobFinished
end

function gsd_Job_BirdBlock:StartBlackFadeIn()
  _SP.Logger.LogWithGFrameNumber("[GameplaySystemDispatcher] Start [Bird] FadeIn")
  self.TransitionID = _SP.UIManager:StartTransition(_SP.DataManager.DataEnumTypeConfig.ETransitionWidgetStyle.Bird, nil, "gsd_Job_BirdBlock:OnEnter")
  if self.TransitionID then
    _SP.UIManager:SetTransitionDelegate(self.TransitionID, self, self.OnBirdFadeInComplete, nil)
  end
end

function gsd_Job_BirdBlock:StartBlackFadeOut()
  _SP.Logger.LogWithGFrameNumber("[GameplaySystemDispatcher] Start [Bird] FadeOut")
  if self.TransitionID then
    _SP.UIManager:EndTransition(self.TransitionID, nil, "gsd_Job_BirdBlock:OnExit")
  end
  self.IsJobFinished = true
end

function gsd_Job_BirdBlock:GetShowString()
  return self.TransitionID ~= nil and string.format("BirdBlock(%s)", tostring(self.TransitionID)) or "BirdBlock"
end

return gsd_Job_BirdBlock
