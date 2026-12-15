local OnlyScenarioPlayerManager = _SP.MakeClass("Module/CommonSubModule/SubModule_Scenario/ModuleSystem/ScenarioPlayerManager/ScenarioPlayerManagerBase")

function OnlyScenarioPlayerManager:OnConstruct(ScenarioModule)
  OnlyScenarioPlayerManager.Super.OnConstruct(self, ScenarioModule)
end

function OnlyScenarioPlayerManager:OnCoreTick(DeltaTime)
end

function OnlyScenarioPlayerManager:Play(ScenarioInstanceID)
  if self.ScenarioSystem.OnlyPlayingPlayer then
    self.ScenarioSystem:LogDetail("join queue, current exist Scenario" .. self.ScenarioSystem.OnlyPlayingPlayer.ScenarioInstanceID .. "is playing\239\188\140can not play new Scenario " .. ScenarioInstanceID, self.ScenarioSystem.LogVerbosity.Log, true)
    self.ScenarioSystem.PlayQueue = self.ScenarioSystem.PlayQueue or {}
    table.insert(self.ScenarioSystem.PlayQueue, ScenarioInstanceID)
  else
    self.ScenarioSystem.OnlyPlayingPlayer = self.ScenarioSystem.Players[ScenarioInstanceID]
    self.ScenarioSystem:LogDetail("Scenario set OnlyPlayingPlayer " .. self.ScenarioSystem.OnlyPlayingPlayer.ScenarioInstanceID)
    self.ScenarioSystem.OnlyPlayingPlayerScenarioType = self.ScenarioSystem.OnlyPlayingPlayer.ScenarioType
    local BlackInLog, BlackOutLog
    local BlackFadeInTimeConfig = self.ScenarioSystem.OnlyPlayingPlayer.BlackFadeInTime
    if BlackFadeInTimeConfig and "table" == type(BlackFadeInTimeConfig) and 3 == #BlackFadeInTimeConfig then
      BlackInLog = string.format("FadeIn: %f, Loop: %f, FadeOut: %f", BlackFadeInTimeConfig[1], BlackFadeInTimeConfig[2], BlackFadeInTimeConfig[3])
    else
      BlackInLog = "No BlackIn Config"
    end
    local BlackFadeOutTimeConfig = self.ScenarioSystem.OnlyPlayingPlayer.BlackFadeOutTime
    if BlackFadeOutTimeConfig and "table" == type(BlackFadeOutTimeConfig) and 3 == #BlackFadeOutTimeConfig then
      BlackOutLog = string.format("FadeIn: %f, Loop: %f, FadeOut: %f", BlackFadeOutTimeConfig[1], BlackFadeOutTimeConfig[2], BlackFadeOutTimeConfig[3])
    else
      BlackOutLog = "No BlackOut Config"
    end
    self.ScenarioSystem:LogDetail(string.format("ScenarioBlackBoard: %d BlackIn Config: %s", ScenarioInstanceID, BlackInLog))
    self.ScenarioSystem:LogDetail(string.format("ScenarioBlackBoard: %d BlackOut Config: %s", ScenarioInstanceID, BlackOutLog))
    if self.ScenarioSystem.bGameplaySystemBlack then
      self.ScenarioSystem.Players[ScenarioInstanceID]:Play()
      self.ScenarioSystem:GameSystemActiveFinish()
    elseif self.ScenarioSystem.OnlyPlayingPlayer.BlackFadeInTime and "table" == type(self.ScenarioSystem.OnlyPlayingPlayer.BlackFadeInTime) and 3 == #self.ScenarioSystem.OnlyPlayingPlayer.BlackFadeInTime then
      self.ScenarioSystem.BlackTimeList = self.ScenarioSystem.OnlyPlayingPlayer.BlackFadeInTime
      self.ScenarioSystem.WaitToPlay = true
      self.ScenarioSystem:StartBlackBoardSequentialTimers(ScenarioInstanceID, self.ScenarioSystem.OnlyPlayingPlayer.bVideoUIForceTopLayer)
    elseif self.ScenarioSystem.bBlackBoardFullBlack and not self.ScenarioSystem.BlackPreparePlayer then
    else
      self.ScenarioSystem.Players[ScenarioInstanceID]:Play()
      self.ScenarioSystem:PrepareBlackFadeOut(ScenarioInstanceID)
    end
  end
end

return OnlyScenarioPlayerManager
