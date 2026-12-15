local entity_GameplayStageBase = {
  CppStage = nil,
  StageLoader = nil,
  Owner = nil,
  StageIndex = 0,
  StageState = UE.ESPGameplayStageState.Init
}

function entity_GameplayStageBase:GetStageLogPrefix()
  local stageType = "Unknown"
  if self.StageLoader ~= nil then
    stageType = tostring(self.StageLoader:GetStageType())
  end
  return string.format("[GameplayStage Index:%d Type:%s]", self.StageIndex, stageType)
end

function entity_GameplayStageBase:OnStageInit()
  _SP.Logger.LogWithGFrameNumber(self:GetStageLogPrefix() .. " OnStageInit")
end

function entity_GameplayStageBase:OnStagePreStart()
  self.StageState = UE.ESPGameplayStageState.PreStart
  _SP.Logger.LogWithGFrameNumber(self:GetStageLogPrefix() .. " OnStagePreStart")
end

function entity_GameplayStageBase:OnStageStart()
  self.StageState = UE.ESPGameplayStageState.Running
  _SP.Logger.LogWithGFrameNumber(self:GetStageLogPrefix() .. " OnStageStart")
end

function entity_GameplayStageBase:OnStageTick(DeltaSeconds)
end

function entity_GameplayStageBase:OnStagePreEndTick(DeltaSeconds)
end

function entity_GameplayStageBase:OnStagePreEnd()
  self.StageState = UE.ESPGameplayStageState.PreEnd
  _SP.Logger.LogWithGFrameNumber(self:GetStageLogPrefix() .. " OnStagePreEnd")
end

function entity_GameplayStageBase:OnStageEnd()
  self.StageState = UE.ESPGameplayStageState.End
  _SP.Logger.Log(self:GetStageLogPrefix() .. " OnStageEnd")
end

return entity_GameplayStageBase
