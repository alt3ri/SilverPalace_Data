local gsd_Job_DynamicTransitionBlock = _SP.MakeClass("Module/CommonSubModule/SubModule_GameplaySystemDispatcher/Jobs/gsd_Job_Base")

function gsd_Job_DynamicTransitionBlock:OnConstruct(TransitionStyleID)
  self.TransitionStyleID = TransitionStyleID
  self.IsJobFinished = false
  self.TransitionID = _SP.UIManager:StartTransition(TransitionStyleID, nil, "gsd_Job_DynamicTransitionBlock:OnEnter")
  if self.TransitionID ~= nil then
    _SP.UIManager:SetTransitionDelegate(self.TransitionID, self, self.OnTransitionInComplete, nil)
  else
    self.IsJobFinished = true
  end
end

function gsd_Job_DynamicTransitionBlock:OnTransitionInComplete()
  self.IsJobFinished = true
end

function gsd_Job_DynamicTransitionBlock:IsFinished()
  return self.IsJobFinished
end

function gsd_Job_DynamicTransitionBlock:StartBlackFadeOut(FadeOutDuration)
  if self.TransitionID ~= nil then
    _SP.UIManager:EndTransition(self.TransitionID, FadeOutDuration, "gsd_Job_DynamicTransitionBlock:OnExit")
  end
end

function gsd_Job_DynamicTransitionBlock:GetShowString()
  return string.format("DynamicTransitionBlock(row=%s, transition=%s)", tostring(self.TransitionStyleID), tostring(self.TransitionID))
end

return gsd_Job_DynamicTransitionBlock
