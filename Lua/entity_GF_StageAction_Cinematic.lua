local entity_GF_StageAction_Cinematic = _SP.MakeClass("/Module/CommonSubModule/SubModule_GameplayFight/ModuleSystem/StageAction/entity_GF_StageActionBase")

function entity_GF_StageAction_Cinematic:_DoInit()
  local ScenarioSubModule = _SP.ModuleManager:GetSubModule("ScenarioModule")
  if nil == ScenarioSubModule then
    _SP.Logger.LogError("entity_GF_StageAction_Cinematic:_DoInit ScenarioModule not found")
  else
    self.ScenarioSystem = ScenarioSubModule:GetSubModuleSystem("ScenarioSys")
    if nil == self.ScenarioSystem then
      _SP.Logger.LogError("entity_GF_StageAction_Cinematic:_DoInit ScenarioSys not found")
    end
  end
  self.FinishHandle = nil
end

function entity_GF_StageAction_Cinematic:_DoStart()
  if not self.ScenarioSystem then
    _SP.Logger.LogError("entity_GF_StageAction_Cinematic:_DoStart ScenarioSystem not found")
    return
  end
  self.FinishHandle = self.ScenarioSystem.MultiCastDelegate_OnScenarioPlayOver:Register(self, self._OnScenarioFinish)
  local PlayerParams = self.ScenarioSystem.GetPlayerParams()
  PlayerParams.ScenarioInstanceIDs = {
    self.ActionConfig.ActionParams[1]
  }
  PlayerParams.PlayReason = "NormalConversationNPC"
  self.ScenarioSystem:ControllerPlay(PlayerParams)
end

function entity_GF_StageAction_Cinematic:_DoEnd()
  if self.FinishHandle ~= nil then
    self.ScenarioSystem.MultiCastDelegate_OnScenarioPlayOver:UnRegister(self.FinishHandle)
    self.FinishHandle = nil
  end
  self:_NotifyComplete()
end

function entity_GF_StageAction_Cinematic:_OnScenarioFinish()
  _SP.Logger.Log("entity_GF_StageAction_Cinematic:_OnScenarioFinish cinematic finished, notify complete")
  if self.FinishHandle ~= nil then
    self.ScenarioSystem.MultiCastDelegate_OnScenarioPlayOver:UnRegister(self.FinishHandle)
    self.FinishHandle = nil
  end
  self:OnEnd()
end

return entity_GF_StageAction_Cinematic
