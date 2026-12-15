local FollowAssistantBase = require("Module/CommonSubModule/SubModule_FollowAssistant/Instances/lt_Common_FollowAssistant_Base")
local lt_Common_FollowAssistant_DuoSit = {}
lt_Common_FollowAssistant_DuoSit.__index = lt_Common_FollowAssistant_DuoSit
setmetatable(lt_Common_FollowAssistant_DuoSit, {__index = FollowAssistantBase})

function lt_Common_FollowAssistant_DuoSit:New()
  local instance = FollowAssistantBase.New(self)
  return instance
end

function lt_Common_FollowAssistant_DuoSit:Initialize(InParentSystem, InstanceID, SpawnData, SpawnSource)
  if FollowAssistantBase.Initialize(self, InParentSystem, InstanceID, SpawnData, SpawnSource) == false then
    return false
  end
  self.bScenarioPlaying = false
  self.bNodeEndWaitReceived = false
  self.DelegateHandle_AssetPrepare = nil
  self.NodeEndWaitHandle = nil
  self.SequenceStopHandle = nil
  self.SequenceSystemRef = nil
  self.WaitingSequenceID = nil
  return true
end

function lt_Common_FollowAssistant_DuoSit:OnCreateReady()
  self:OnLoaded()
  if self.SpawnSource == "Chair" then
    self:PrepareScenarioAssets()
  else
    self:BroadcastAssistantCreated()
  end
end

function lt_Common_FollowAssistant_DuoSit:OnUnloaded()
  self:StopScenario()
  self:UnRegisterTrafficFlowObstacleActor()
end

function lt_Common_FollowAssistant_DuoSit:ReplayDuoSitScenario(InTransform)
  self.ParentSystem:SetChairTransform(InTransform)
  self:PrepareScenarioAssets()
end

function lt_Common_FollowAssistant_DuoSit:PrepareScenarioAssets()
  if self.bScenarioPlaying then
    return
  end
  local ScenarioSys = self:GetScenarioSystem()
  if not ScenarioSys then
    self:BroadcastAssistantCreated()
    return
  end
  local PlayerParams = ScenarioSys:GetPlayerParams()
  PlayerParams.ScenarioInstanceID = self.SubModuleConfig.DuoSitConfig.DuoSitSeqId
  local ChairTransform = self.ParentSystem:GetChairTransform()
  if ChairTransform then
    PlayerParams.OverrideClapperPos = ChairTransform.Location
    PlayerParams.OverrideClapperRot = ChairTransform.Rotation
  end
  local PlotActorHandle = self:GetPlotActorID()
  if PlotActorHandle > 0 then
    PlayerParams.PlotActorTransMode = "Direct"
    PlayerParams.PlotActorHandles = {PlotActorHandle}
    PlayerParams.PlotActorSlots = {0}
    PlayerParams.bPrepareCPPAssets = true
  end
  self.DelegateHandle_AssetPrepare = ScenarioSys.MultiCastDelegate_OnScenarioAssetsPrepared:Register(self, self.OnScenarioAssetPrepared)
  ScenarioSys:PrepareAssets(PlayerParams)
end

function lt_Common_FollowAssistant_DuoSit:OnScenarioAssetPrepared()
  if self.DelegateHandle_AssetPrepare then
    local ScenarioSys = self:GetScenarioSystem()
    if ScenarioSys then
      ScenarioSys.MultiCastDelegate_OnScenarioAssetsPrepared:UnRegister(self.DelegateHandle_AssetPrepare)
    end
    self.DelegateHandle_AssetPrepare = nil
  end
  self:PlayDuoSitScenario()
  self:BroadcastAssistantCreated()
end

function lt_Common_FollowAssistant_DuoSit:PlayDuoSitScenario()
  local ScenarioSys = self:GetScenarioSystem()
  if not ScenarioSys then
    return
  end
  local SeqId = self.SubModuleConfig.DuoSitConfig.DuoSitSeqId
  local Params = ScenarioSys:GetPlayerParams()
  Params.ScenarioInstanceIDs = {SeqId}
  Params.PlayReason = "FollowAssistant_DuoSit"
  Params.PlotActorTransMode = "Direct"
  Params.LuaObj = self
  Params.LuaCallBack = self.OnScenarioPlayOver
  self.bScenarioPlaying = true
  ScenarioSys:ControllerPlay(Params)
  local RomanticDate = self.ParentSystem:GetOtherSubModule("RomanticDate")
  if RomanticDate then
    RomanticDate:StartRelyOn()
  end
  self:RegisterNodeEndWaitListener()
  self:RegisterSequenceStopListener(SeqId)
  if self.ParentSystem and self.ParentSystem.Delegate_OnScenarioStart then
    self.ParentSystem.Delegate_OnScenarioStart:Broadcast(self.SpawnData.InteractingEntityID, SeqId)
  end
end

function lt_Common_FollowAssistant_DuoSit:OnScenarioPlayOver()
  self.bScenarioPlaying = false
  self:CleanupListeners()
  if self.ParentSystem and self.ParentSystem.Delegate_OnScenarioPlayOver then
    self.ParentSystem.Delegate_OnScenarioPlayOver:Broadcast(self.SpawnData.InteractingEntityID, self.SubModuleConfig.DuoSitConfig.DuoSitSeqId)
  end
end

function lt_Common_FollowAssistant_DuoSit:OnNodeEndWaitForResume(ScenarioInstanceID, NodeID)
  if ScenarioInstanceID ~= self.SubModuleConfig.DuoSitConfig.DuoSitSeqId then
    return
  end
  self.bNodeEndWaitReceived = true
end

function lt_Common_FollowAssistant_DuoSit:OnSequenceStoped(SequenceID)
  if SequenceID ~= self.WaitingSequenceID then
    return
  end
  self:CleanupListeners()
end

function lt_Common_FollowAssistant_DuoSit:ResumeNextNode()
  if not self.bNodeEndWaitReceived then
    return
  end
  self.bNodeEndWaitReceived = false
  local ScenarioSys = self:GetScenarioSystem()
  if ScenarioSys then
    ScenarioSys:ResumeNextNode()
  end
end

function lt_Common_FollowAssistant_DuoSit:RegisterNodeEndWaitListener()
  local ScenarioSys = self:GetScenarioSystem()
  if not ScenarioSys or not ScenarioSys.MultiCastDelegate_OnNodeEndWaitForResume then
    return
  end
  self.NodeEndWaitHandle = ScenarioSys.MultiCastDelegate_OnNodeEndWaitForResume:Register(self, self.OnNodeEndWaitForResume)
end

function lt_Common_FollowAssistant_DuoSit:UnregisterNodeEndWaitListener()
  if self.NodeEndWaitHandle then
    local ScenarioSys = self:GetScenarioSystem()
    if ScenarioSys then
      ScenarioSys.MultiCastDelegate_OnNodeEndWaitForResume:UnRegister(self.NodeEndWaitHandle)
    end
    self.NodeEndWaitHandle = nil
  end
end

function lt_Common_FollowAssistant_DuoSit:RegisterSequenceStopListener(SequenceID)
  local SequenceModule = self.ParentSystem:GetOtherSubModule("SPSequenceManager")
  if not SequenceModule then
    return
  end
  local SequenceSystem = SequenceModule:GetSubModuleSystem("SPSequenceManager")
  if not SequenceSystem then
    return
  end
  self.WaitingSequenceID = SequenceID
  self.SequenceStopHandle = SequenceSystem:RegisterSPSequenceStopedCallback(self, self.OnSequenceStoped)
  self.SequenceSystemRef = SequenceSystem
end

function lt_Common_FollowAssistant_DuoSit:UnregisterSequenceStopListener()
  if self.SequenceStopHandle and self.SequenceSystemRef then
    self.SequenceSystemRef:UnRegisterSPSequenceStopedCallback(self.SequenceStopHandle)
    self.SequenceStopHandle = nil
    self.SequenceSystemRef = nil
  end
  self.WaitingSequenceID = nil
end

function lt_Common_FollowAssistant_DuoSit:CleanupListeners()
  self:UnregisterNodeEndWaitListener()
  self:UnregisterSequenceStopListener()
  self.bNodeEndWaitReceived = false
end

function lt_Common_FollowAssistant_DuoSit:StopScenario()
  if self.DelegateHandle_AssetPrepare then
    local ScenarioSys = self:GetScenarioSystem()
    if ScenarioSys then
      ScenarioSys.MultiCastDelegate_OnScenarioAssetsPrepared:UnRegister(self.DelegateHandle_AssetPrepare)
    end
    self.DelegateHandle_AssetPrepare = nil
  end
  self.bScenarioPlaying = false
  self:CleanupListeners()
end

function lt_Common_FollowAssistant_DuoSit:GetScenarioSystem()
  if not self.ParentSystem then
    return nil
  end
  local ScenarioSubModule = self.ParentSystem.ParentSubModule.MainModule:GetSubModule("ScenarioModule")
  if not ScenarioSubModule then
    return nil
  end
  return ScenarioSubModule:GetSubModuleSystem("ScenarioSys")
end

function lt_Common_FollowAssistant_DuoSit:GetPlotActorID()
  if self.InteractingObjectHandle and self.InteractingObjectHandle.StateFlowItem then
    local Actor = self.InteractingObjectHandle.StateFlowItem.InteractingObjectActor
    if Actor then
      return Actor.PlotActorInstanceID or -1
    end
  end
  return -1
end

return lt_Common_FollowAssistant_DuoSit
