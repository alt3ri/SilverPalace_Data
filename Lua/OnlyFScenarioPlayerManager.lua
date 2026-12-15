local OnlyFScenarioPlayerManager = _SP.MakeClass("Module/CommonSubModule/SubModule_Scenario/ModuleSystem/ScenarioPlayerManager/ScenarioPlayerManagerBase")

function OnlyFScenarioPlayerManager:OnConstruct(ScenarioModule)
  OnlyFScenarioPlayerManager.Super.OnConstruct(self, ScenarioModule)
end

function OnlyFScenarioPlayerManager:OnCoreTick(DeltaTime)
end

function OnlyFScenarioPlayerManager:Play(ScenarioInstanceID, bFromLightWeightPlay)
  if self.ScenarioSystem.OnlyPlayingPlayer then
    if not bFromLightWeightPlay then
      self.ScenarioSystem:LogDetail("Scenario:" .. ScenarioInstanceID .. " play failed, current is playing OnlyPlayingPlayer ScenarioInstanceID is :" .. self.ScenarioSystem.OnlyPlayingPlayer.ScenarioInstanceID, self.ScenarioSystem.LogVerbosity.Info)
      self.ScenarioSystem:UnloadAssets(ScenarioInstanceID)
      self.ScenarioSystem.MultiCastDelegate_OnScenarioPlayOver:Broadcast(ScenarioInstanceID)
      return
    end
    self.ScenarioSystem:LogDetail("Scenario:" .. ScenarioInstanceID .. " light-weight F stack play while OnlyPlayingPlayer ScenarioInstanceID is :" .. self.ScenarioSystem.OnlyPlayingPlayer.ScenarioInstanceID, self.ScenarioSystem.LogVerbosity.Info)
  end
  if self.ScenarioSystem.PlayQueue and #self.ScenarioSystem.PlayQueue > 0 then
    if not bFromLightWeightPlay then
      self.ScenarioSystem:LogDetail("Scenario:" .. ScenarioInstanceID .. " play failed, #PlayQueue > 0", self.ScenarioSystem.LogVerbosity.Warning)
      self.ScenarioSystem:UnloadAssets(ScenarioInstanceID)
      self.ScenarioSystem.MultiCastDelegate_OnScenarioPlayOver:Broadcast(ScenarioInstanceID)
      return
    end
    self.ScenarioSystem:LogDetail("Scenario:" .. ScenarioInstanceID .. " light-weight F stack play while #PlayQueue > 0", self.ScenarioSystem.LogVerbosity.Info)
  end
  if self.ScenarioSystem.OnlyPlayingPlayerF then
    if self.ScenarioSystem.OnlyPlayingPlayerF.ScenarioInstanceID == ScenarioInstanceID then
      self.ScenarioSystem:LogDetail("Scenario ,current exist Scenario" .. self.ScenarioSystem.OnlyPlayingPlayerF.ScenarioInstanceID)
      return
    end
    if self.ScenarioSystem.OnlyPlayingPlayerF.Priority > self.ScenarioSystem.Players[ScenarioInstanceID].Priority then
      self.ScenarioSystem:UnloadAssets(ScenarioInstanceID)
      self.ScenarioSystem:LogDetail("Scenario play failed,current exist Scenario" .. self.ScenarioSystem.OnlyPlayingPlayerF.ScenarioInstanceID .. "Priority higher than " .. ScenarioInstanceID)
      self.ScenarioSystem.MultiCastDelegate_OnScenarioPlayOver:Broadcast(ScenarioInstanceID)
      return
    else
      self.ScenarioSystem.bHasNextF = true
      self.ScenarioSystem:StopAndUnload(self.ScenarioSystem.OnlyPlayingPlayerF.ScenarioInstanceID)
      self.ScenarioSystem.bHasNextF = false
    end
  end
  self.ScenarioSystem.OnlyPlayingPlayerF = self.ScenarioSystem.Players[ScenarioInstanceID]
  self.ScenarioSystem:LogDetail("Scenario set OnlyPlayingPlayerF " .. self.ScenarioSystem.OnlyPlayingPlayerF.ScenarioInstanceID)
  if self.ScenarioSystem.OnlyPlayingPlayerF.BlackFadeInOutTime and type(self.ScenarioSystem.OnlyPlayingPlayerF.BlackFadeInOutTime) == "table" and 2 == #self.ScenarioSystem.OnlyPlayingPlayerF.BlackFadeInOutTime then
    self.ScenarioSystem.WaitToPlay = true
    self.BlackBoardTransitionID = _SP.UIManager:StartTransition(1, self.ScenarioSystem.OnlyPlayingPlayerF.BlackFadeInOutTime[1], "OnlyFScenarioPlayerManager")
    local fadeInTime = self.ScenarioSystem.OnlyPlayingPlayerF.BlackFadeInOutTime[1]
    if fadeInTime > 0 then
      self.ScenarioSystem.BlackBoardTimer = require(_SP.CommonDefine.LuaFilePath.LuaTimerEvent).New()
      self.ScenarioSystem.BlackBoardTimer:Bind(self, self.OnFadeInFEnd)
      self.ScenarioSystem.BlackBoardTimer:Start(false, fadeInTime)
    else
      self.OnFadeInFEnd()
    end
  else
    self.ScenarioSystem.Players[ScenarioInstanceID]:Play()
  end
end

function OnlyFScenarioPlayerManager:StopCurrentF()
  if self.ScenarioSystem.OnlyPlayingPlayerF then
    self.ScenarioSystem:StopAndUnload(self.ScenarioSystem.OnlyPlayingPlayerF.ScenarioInstanceID)
  end
end

function OnlyFScenarioPlayerManager:OnFadeInFEnd()
  self.ScenarioSystem:LogDetail("============>Scenario OnFadeInFEnd")
  if self.ScenarioSystem.OnlyPlayingPlayerF then
    if self.ScenarioSystem.OnlyPlayingPlayerF.Status == self.ScenarioSystem.PlayerTemplate.StatusEnum.AssetsPrepared then
      self.ScenarioSystem.OnlyPlayingPlayerF:Play()
    elseif self.ScenarioSystem.OnlyPlayingPlayerF.Status == self.ScenarioSystem.PlayerTemplate.StatusEnum.Exit then
      self.ScenarioSystem:OnRealPlayerEnd(self.ScenarioSystem.OnlyPlayingPlayerF.ScenarioInstanceID)
    else
      self.ScenarioSystem:LogDetail(string.format("s_Common_Scenario:OnFadeInFEnd: ScenarioInstanceID: %d, Exception Status: %d", self.ScenarioSystem.OnlyPlayingPlayerF.ScenarioInstanceID, self.ScenarioSystem.OnlyPlayingPlayerF.Status), self.ScenarioSystem.LogVerbosity.Warning)
    end
  else
    self.ScenarioSystem:LogDetail("Scenario unloaded: OnlyPlayingPlayerF == nil", self.ScenarioSystem.LogVerbosity.Warning)
  end
end

return OnlyFScenarioPlayerManager
