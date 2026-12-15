local FScenarioPlayer = _SP.MakeClass("Module/CommonSubModule/SubModule_Scenario/ModuleSystem/ScenarioPlayer/ScenarioPlayerBase")

function FScenarioPlayer:OnConstruct(PlayerParams)
  FScenarioPlayer.Super.OnConstruct(self, PlayerParams)
  self.bEndHandlerTriggered = false
end

function FScenarioPlayer:IsRunLuaAssetsFlowImmediately()
  return false
end

function FScenarioPlayer:GetDefaultUIStyleImp()
  return 3
end

function FScenarioPlayer:GetNodeContentTime(NodeContent)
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

function FScenarioPlayer:PreInstantiatePlayer()
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  if ScenarioPlayerManager then
    ScenarioPlayerManager:InstantiateFPlayer(self.ScenarioInstanceID, self.TableId)
  end
  FScenarioPlayer.Super.PreInstantiatePlayer(self)
end

function FScenarioPlayer:TryPlayStateAudio()
  self:PlayAudioAt2D("StateAudio2", 30188)
end

function FScenarioPlayer:PrePlay()
  local Handler = self.PlayerParams.FPendingStartHandler
  if Handler then
    local Obj = Handler.LuaObj
    local Fun = Handler.LuaFun
    if Fun then
      Fun(Obj)
    end
  end
  self:TryPlayStateAudio()
end

function FScenarioPlayer:GetStartNode()
  local ResumeNodeID = self.PlayerParams.ResumeNodeID
  if ResumeNodeID then
    return ResumeNodeID
  end
  return FScenarioPlayer.Super.GetStartNode(self)
end

function FScenarioPlayer:PlayNodeScenarioEnd(nodeId)
  self:TryTriggerEndHandler()
  if not self.PlayerParams.bFNeedActiveEnd then
    self:Exit()
  end
end

function FScenarioPlayer:TryTriggerEndHandler()
  if self.bEndHandlerTriggered then
    return
  end
  self.bEndHandlerTriggered = true
  local Handler = self.PlayerParams.FPendingEndHandler
  if Handler then
    local Obj = Handler.LuaObj
    local Fun = Handler.LuaFun
    if Fun then
      Fun(Obj)
    end
  end
end

function FScenarioPlayer:OnExit()
  self:TryTriggerEndHandler()
  self:PlayAudioAt2D("StateAudio", 30105)
end

function FScenarioPlayer:AddAsynLoadingTables()
  self.AsynLoadingTables[_SP.DataManager.DBConfig.TableType[self.GraphName .. "_TextTable" .. self.MainCharacterGenderShortName]] = "TextTable"
end

function FScenarioPlayer:Tick(RawDeltaTime, DeltaTime)
  if self.bPlayerPaused then
    FScenarioPlayer.Super.Tick(self, RawDeltaTime, DeltaTime)
  else
    FScenarioPlayer.Super.Tick(self, RawDeltaTime, RawDeltaTime)
  end
end

return FScenarioPlayer
