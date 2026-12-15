local ScenarioComponentExecutor = require("Module/CommonSubModule/SubModule_Scenario/ModuleSystem/Component/ScenarioComponentExecutor")
local E1ScenarioPlayer = _SP.MakeClass("Module/CommonSubModule/SubModule_Scenario/ModuleSystem/ScenarioPlayer/CScenarioPlayer")

function E1ScenarioPlayer:OnConstruct(PlayerParams)
  E1ScenarioPlayer.Super.OnConstruct(self, PlayerParams)
  self.bEnableViewLocation = false
end

function E1ScenarioPlayer:InitComponent()
  self.ComExecutor = ScenarioComponentExecutor.New(self)
end

function E1ScenarioPlayer:OnInitialize()
  E1ScenarioPlayer.Super.OnInitialize(self)
end

function E1ScenarioPlayer:PreInstantiatePlayer()
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  if ScenarioPlayerManager then
    ScenarioPlayerManager:InstantiateE1Player(self.ScenarioInstanceID, self.TableId)
  end
  E1ScenarioPlayer.Super.PreInstantiatePlayer(self)
end

function E1ScenarioPlayer:GetNodeContentTime(NodeContent)
  if not NodeContent then
    return
  end
  local AudioTransTypes, AudioTransTimes = self:GetNodeAudioTransData(NodeContent)
  if not AudioTransTypes or not AudioTransTimes then
    return NodeContent.ContentTime
  end
  local CurAudioTransType = _SP.GameSettingSystem:GetSettingValue(_SP.DataManager.DataEnumTypeConfig.ESettingID.VoiceLanguage)
  for Ndx, AudioTransType in ipairs(AudioTransTypes) do
    if AudioTransType == CurAudioTransType then
      return AudioTransTimes[Ndx]
    end
  end
  return NodeContent.ContentTime
end

function E1ScenarioPlayer:GetNodeContentSpeedScale(NodeContent)
  return 1.0
end

function E1ScenarioPlayer:OnSkip()
  E1ScenarioPlayer.Super.OnSkip(self)
end

function E1ScenarioPlayer:AddAsynLoadingTables()
  self:AddAsyncLoadingCommonBaseTables()
end

function E1ScenarioPlayer:StopExit(bForce)
  if self.ScenarioUISys and self.IsInOption then
    self.ScenarioUISys:HideOptions()
    self.IsInOption = false
  end
  E1ScenarioPlayer.Super.Super.StopExit(self, bForce)
end

function E1ScenarioPlayer:OnPlayNormalNodeMouth(NodeContent)
  if not NodeContent then
    return
  end
  self:StartProceduralLip(NodeContent)
end

function E1ScenarioPlayer:StopProceduralLip()
  if self.SpeakerUID ~= nil and self.SpeakerUID > 0 then
    local ScenarioPlayerManager = self:GetScenarioPlayerManager()
    if ScenarioPlayerManager then
      ScenarioPlayerManager:OnPlotAnim_StopProceduralLip(self.SpeakerUID, 0.1)
    end
  end
end

function E1ScenarioPlayer:StartProceduralLip(NodeContent)
  self.SpeakerUID = self.SpeakerID2UID[NodeContent.SpeakerID]
  if self.SpeakerUID ~= nil and self.SpeakerUID > 0 then
    local ScenarioPlayerManager = self:GetScenarioPlayerManager()
    if ScenarioPlayerManager then
      local NodeTable = self.CurrentNode and self.NodeTable and self.NodeTable[self.CurrentNode]
      if NodeTable and NodeTable.NodeContentType ~= _SP.DataManager.DataEnumTypeConfig.NodeContentType.PlayerChoose then
        ScenarioPlayerManager:OnPlotAnim_StartProceduralLip(self.SpeakerUID, 0.1)
      end
    end
  end
end

function E1ScenarioPlayer:PreExit(bForce)
  self:StopProceduralLip()
  E1ScenarioPlayer.Super.Super.PreExit(self, bForce)
end

function E1ScenarioPlayer:OnNodeTimerEnd()
  self:StopProceduralLip()
  E1ScenarioPlayer.Super.Super.OnNodeTimerEnd(self)
end

function E1ScenarioPlayer:OnCurrentNodeEnd(isOptionNode)
  self:StopProceduralLip()
  E1ScenarioPlayer.Super.Super.OnCurrentNodeEnd(self, isOptionNode)
end

function E1ScenarioPlayer:SwitchDisableStateNormal()
  if self.ScenarioSys then
    self.ScenarioSys:ResetPOIVisibility()
    self.ScenarioSys:SwitchPOIVisibility(_SP.DataManager.DataEnumTypeConfig.ScenarioPhasePOI.ENormal)
  end
end

function E1ScenarioPlayer:SwitchDisableStateBigWorldNormal()
  if self.ScenarioSys then
    self.ScenarioSys:SwitchPOIVisibility(_SP.DataManager.DataEnumTypeConfig.ScenarioPhasePOI.BigWorldNormal)
  end
end

function E1ScenarioPlayer:SetRainyWetness()
end

function E1ScenarioPlayer:SetPlotActorHandle()
  if self.SpeakerConfigTable ~= nil and nil ~= self.PlayerParams and nil ~= self.PlayerParams.PlotActorHandles then
    E1ScenarioPlayer.Super.SetPlotActorHandle(self)
  else
    local ScenarioPlayerManager = self:GetScenarioPlayerManager()
    if not ScenarioPlayerManager then
      return
    end
    ScenarioPlayerManager:SetPlotActorHandle(self.ScenarioInstanceID, -1, -1)
  end
end

function E1ScenarioPlayer:OnStartBreath()
end

function E1ScenarioPlayer:OnEndBreath()
end

function E1ScenarioPlayer:GetPlayStateAudioID()
  return 30448
end

function E1ScenarioPlayer:GetEnableCameraPivot()
  return true
end

function E1ScenarioPlayer:GetDisableDragPivotCamera()
  return false
end

function E1ScenarioPlayer:SetForbidInputOrbitalCameraPlayRate(bNodeStart)
end

return E1ScenarioPlayer
