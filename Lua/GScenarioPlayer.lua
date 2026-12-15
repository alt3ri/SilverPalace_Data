local ScenarioComponentExecutor = require("Module/CommonSubModule/SubModule_Scenario/ModuleSystem/Component/ScenarioComponentExecutor")
local GScenarioPlayer = _SP.MakeClass("Module/CommonSubModule/SubModule_Scenario/ModuleSystem/ScenarioPlayer/CScenarioPlayer")

function GScenarioPlayer:OnConstruct(PlayerParams)
  GScenarioPlayer.Super.OnConstruct(self, PlayerParams)
  self.bEnableViewLocation = false
  self.bPlayerBindingSuccess = false
end

function GScenarioPlayer:InitComponent()
  self.ComExecutor = ScenarioComponentExecutor.New(self)
  self.ComExecutor:AddComponent(ScenarioComponentExecutor.ComponentEnum.CameraDolly)
  self.ComExecutor:AddComponent(ScenarioComponentExecutor.ComponentEnum.CameraPivot)
  self.ComExecutor:AddComponent(ScenarioComponentExecutor.ComponentEnum.CameraDefault)
  self.ComExecutor:AddComponent(ScenarioComponentExecutor.ComponentEnum.Character)
  self.ComExecutor:AddComponent(ScenarioComponentExecutor.ComponentEnum.PlayerBinding)
end

function GScenarioPlayer:OnInitialize()
  GScenarioPlayer.Super.OnInitialize(self)
end

function GScenarioPlayer:PreInstantiatePlayer()
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  if ScenarioPlayerManager then
    ScenarioPlayerManager:InstantiateGPlayer(self.ScenarioInstanceID, self.TableId)
  end
  GScenarioPlayer.Super.PreInstantiatePlayer(self)
end

function GScenarioPlayer:OnSkip()
  if self:HasNodeEndWait() then
    self:PlayNextNode()
  else
    GScenarioPlayer.Super.OnSkip(self)
  end
end

function GScenarioPlayer:OnNodeEndWait()
  self.bForbidSkip = false
  self.ScenarioUISys:SetSkipState(not self.bForbidSkip, self.DefaultUIStyle)
end

function GScenarioPlayer:CheckSkipState()
  self.bForbidSkip = self:HasNodeEndWait()
  if self.bForbidSkip == false then
    self.bForbidSkip = self:GetForbidSkip()
  end
  self.ScenarioUISys:SetSkipState(not self.bForbidSkip, self.DefaultUIStyle)
end

function GScenarioPlayer:AddAsynLoadingTables()
  self:AddAsyncLoadingCommonBaseTables()
end

function GScenarioPlayer:SwitchDisableStateNormal()
  if self.ScenarioSys then
    self.ScenarioSys:ResetPOIVisibility()
    if self.InstanceConfigTable and self.InstanceConfigTable[1] and self.InstanceConfigTable[1].bOverrideNormalPOIVisible == true then
      self.ScenarioSys:SwitchPOIVisibility(_SP.DataManager.DataEnumTypeConfig.ScenarioPhasePOI.GNormal, self.InstanceConfigTable[1].NormalVisiblePOIs or {})
    else
      self.ScenarioSys:SwitchPOIVisibility(_SP.DataManager.DataEnumTypeConfig.ScenarioPhasePOI.GNormal)
    end
  end
end

function GScenarioPlayer:SwitchDisableStateBigWorldNormal()
  if self.ScenarioSys then
    self.ScenarioSys:SwitchPOIVisibility(_SP.DataManager.DataEnumTypeConfig.ScenarioPhasePOI.BigWorldNormal)
  end
end

function GScenarioPlayer:OnStartBreath()
end

function GScenarioPlayer:OnEndBreath()
end

function GScenarioPlayer:SetRainyWetness()
end

function GScenarioPlayer:GetScenarioDitherMode()
  return true
end

function GScenarioPlayer:SetScenarioTransMode()
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  if ScenarioPlayerManager and ScenarioPlayerManager.SetScenarioTransMode then
    ScenarioPlayerManager:SetScenarioTransMode(self.ScenarioInstanceID, self:GetScenarioTransMode())
  end
end

function GScenarioPlayer:GetScenarioTransMode()
  if self.PlayerParams and self.PlayerParams.PlotActorTransMode == "Direct" then
    return self.ScenarioSetTransMode.Direct
  end
  return self.ScenarioSetTransMode.Deferred
end

function GScenarioPlayer:GetPlayStateAudioID()
  return 30449
end

function GScenarioPlayer:GetEnableCameraPivot()
  return self:GetDisablePivotCamera() == false
end

function GScenarioPlayer:GetDisableDragPivotCamera()
  return self.InstanceConfigTable and self.InstanceConfigTable[1] and self.InstanceConfigTable[1].bDisableDragPivotCamera == true
end

function GScenarioPlayer:GetDisablePivotCamera()
  return self.InstanceConfigTable and self.InstanceConfigTable[1] and self.InstanceConfigTable[1].bDisablePivotCamera == true
end

return GScenarioPlayer
