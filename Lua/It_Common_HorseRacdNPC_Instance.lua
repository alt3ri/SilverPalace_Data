local It_Common_HorseRacdNPC_Instance = _SP.MakeClass("Module/CommonSubModule/SubModule_FunctionalNPC/ModuleSystem/Instances/lt_Common_FunctionalNPC_InstanceBase")

function It_Common_HorseRacdNPC_Instance:Construct()
  self.RequestUnlockTrackHandle = nil
  self.CacheWorldState = nil
  local HorseRaceSubModule = self.ParentSystem.ParentSubModule:GetOtherSubModule("HorseRace")
  if HorseRaceSubModule then
    self.bIsLock = not HorseRaceSubModule:IsTrackUnlocked(self.TemplateData.RacingTrackID)
    if self.bIsLock then
      self.RequestUnlockTrackHandle = HorseRaceSubModule:RegisterTrackUnlockDelegate(self, self.OnTrackUnlock)
    end
  end
  if 3 ~= #self.TemplateData.StateList then
    _SP.Logger.LogWarn(string.format("It_Common_HorseRacdNPC_Instance:Construct, #self.TemplateData.RacingTrackID ~= 3, TemplateID = %d", self.TemplateData.ID))
    return
  end
  self.OpenUIState = self.TemplateData.StateList[1]
  self.PlayScenairState = self.TemplateData.StateList[2]
  self.EndInteractingState = self.TemplateData.StateList[3]
  if self.TemplateData.PlayScenarioID > 0 then
    local ScenarioSystem = self:GetScenarioSystem()
    if nil ~= ScenarioSystem then
      local PlayerParams = ScenarioSystem:GetPlayerParams()
      PlayerParams.ScenarioInstanceID = self.TemplateData.PlayScenarioID
      ScenarioSystem:PrepareAssets(PlayerParams)
    end
  end
end

function It_Common_HorseRacdNPC_Instance:OnTrackUnlock()
  _SP.Logger.Log("It_Common_HorseRacdNPC_Instance:OnTrackUnlock")
  local HorseRaceSubModule = self.ParentSystem.ParentSubModule:GetOtherSubModule("HorseRace")
  if HorseRaceSubModule then
    local bIsLock = not HorseRaceSubModule:IsTrackUnlocked(self.TemplateData.RacingTrackID)
    if self.bIsLock ~= bIsLock and self.bIsLock == true then
      self.bIsLock = bIsLock
      self:RefreshIcon(2)
    end
  end
end

function It_Common_HorseRacdNPC_Instance:FinishInteractive(InstanceID)
  local InteractiveSystem = self.ParentSystem.ParentSubModule.SubSystems.InteractiveSystem
  InteractiveSystem:FinishInteractiveAtOne(InstanceID)
end

function It_Common_HorseRacdNPC_Instance:Destroy()
  local HorseRaceSubModule = self.ParentSystem.ParentSubModule:GetOtherSubModule("HorseRace")
  if self.RequestUnlockTrackHandle and HorseRaceSubModule then
    self.RequestUnlockTrackHandle = HorseRaceSubModule:UnregisterTrackUnlockDelegate(self.RequestUnlockTrackHandle)
    self.RequestUnlockTrackHandle = nil
  end
  self:Destroy_Base()
end

function It_Common_HorseRacdNPC_Instance:Deactivate()
end

function It_Common_HorseRacdNPC_Instance:GetScenarioSystem()
  if self.ScenarioSystem ~= nil then
    return self.ScenarioSystem
  end
  local ScenarioSubModule = self.ParentSystem.ParentSubModule:GetOtherSubModule("ScenarioModule")
  if ScenarioSubModule then
    self.ScenarioSystem = ScenarioSubModule:GetSubModuleSystem("ScenarioSys")
  end
  return self.ScenarioSystem
end

return It_Common_HorseRacdNPC_Instance
