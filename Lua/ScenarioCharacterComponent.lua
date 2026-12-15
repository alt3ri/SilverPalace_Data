local ScenarioCharacterComponent = _SP.MakeClass("Module/CommonSubModule/SubModule_Scenario/ModuleSystem/Component/ScenarioComponentBase")

function ScenarioCharacterComponent:OnConstruct(ScenarioModule, ScenarioComponentExecutor)
  ScenarioCharacterComponent.Super.OnConstruct(self, ScenarioModule, ScenarioComponentExecutor)
end

function ScenarioCharacterComponent:InitPlayerStatusHandlers()
  self:RegisterPlayerStatusHandler(self.StatusEnum.TransitionOut, self.OnTransitionOut)
end

function ScenarioCharacterComponent:OnTransitionOut()
  local ScenarioPlayerManager = self:GetPlayer():GetScenarioPlayerManager()
  if ScenarioPlayerManager then
    local bAllowTick = not self.ScenarioSystem.bClearing and self:GetPlayer().ScenarioType == _SP.DataManager.DataEnumTypeConfig.ScenarioType.D
    ScenarioPlayerManager:PreUnloadAssets(self:GetPlayer().ScenarioInstanceID, bAllowTick)
  end
end

function ScenarioCharacterComponent:OnPostCurrentNodeEnd()
  local NodeContent = self:GetPlayer():GetCurrentNodeContent()
  if NodeContent and NodeContent.UnloadSpeakerIDs then
    local ScenarioPlayerManager = self:GetPlayer():GetScenarioPlayerManager()
    if ScenarioPlayerManager then
      local ScenarioInstanceID = self:GetPlayer().ScenarioInstanceID
      for index = 1, #NodeContent.UnloadSpeakerIDs do
        local SpeakerID = NodeContent.UnloadSpeakerIDs[index]
        ScenarioPlayerManager:DestroyOneSpeakers(ScenarioInstanceID, SpeakerID, true)
      end
    end
  end
end

return ScenarioCharacterComponent
