local gsd_Job_BlackBlock = _SP.MakeClass("Module/CommonSubModule/SubModule_GameplaySystemDispatcher/Jobs/gsd_Job_Base")

function gsd_Job_BlackBlock:OnConstruct(duration, bFadein, bAutoStop)
  self.IsJobFinished = false
  self._black_fade_timer = _SP.DeclarationUtil:LuaTimerEvent()
  self._black_fade_timer:Bind(self, self.OnBlackFadeInComplete)
  if not bAutoStop then
    if bFadein then
      self:StartBlackFadeIn(duration)
    else
      self:StartBlackFadeOut(duration)
    end
  end
  self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
end

function gsd_Job_BlackBlock:OnUnInitialize()
  if self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
end

function gsd_Job_BlackBlock:OnCoreTick(DeltaTime)
  if self._black_fade_timer and self._black_fade_timer:IsStart() then
    self._black_fade_timer:TickEvent(DeltaTime)
  end
end

function gsd_Job_BlackBlock:OnBlackFadeInComplete()
  self.IsJobFinished = true
end

function gsd_Job_BlackBlock:IsFinished()
  return self.IsJobFinished
end

function gsd_Job_BlackBlock:StartBlackFadeIn(FadeInDuration)
  _SP.Logger.LogWithGFrameNumber(string.format("[GameplaySystemDispatcher] StartBlackFadeIn: Wait fade in for %s secs", tostring(FadeInDuration)))
  self.TransitionID = _SP.UIManager:StartTransition(1, FadeInDuration, "gsd_Job_BlackBlock:OnEnter")
  self._black_fade_timer:Reset()
  self._black_fade_timer:Start(false, FadeInDuration + 0.25)
end

function gsd_Job_BlackBlock:StartBlackFadeOut(FadeOutDuration)
  _SP.Logger.LogWithGFrameNumber(string.format("[GameplaySystemDispatcher] StartBlackFadeOut: Wait fade out for %s secs", tostring(FadeOutDuration)))
  if self.TransitionID then
    _SP.UIManager:EndTransition(self.TransitionID, FadeOutDuration, "gsd_Job_BlackBlock:OnExit")
  end
end

function gsd_Job_BlackBlock:GetShowString()
  return self.TransitionID ~= nil and string.format("BlackBlock(%s, %.2f%%)", tostring(self.TransitionID), self._black_fade_timer:GetTimerPercent()) or string.format("BlackBlock(%.2f%%)", self._black_fade_timer:GetTimerPercent())
end

return gsd_Job_BlackBlock
