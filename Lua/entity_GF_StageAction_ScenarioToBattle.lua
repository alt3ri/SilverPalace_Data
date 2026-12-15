local entity_GF_StageAction_ScenarioToBattle = _SP.MakeClass("/Module/CommonSubModule/SubModule_GameplayFight/ModuleSystem/StageAction/entity_GF_StageActionBase")

function entity_GF_StageAction_ScenarioToBattle:_DoInit()
  local ScenarioSubModule = _SP.ModuleManager:GetSubModule("ScenarioModule")
  if nil == ScenarioSubModule then
    _SP.Logger.LogError("entity_GF_StageAction_ScenarioToBattle:_DoInit ScenarioModule not found")
  else
    self.ScenarioSystem = ScenarioSubModule:GetSubModuleSystem("ScenarioSys")
    if nil == self.ScenarioSystem then
      _SP.Logger.LogError("entity_GF_StageAction_ScenarioToBattle:_DoInit ScenarioSys not found")
    end
  end
  self.BattleAreaModule = _SP.ModuleManager:GetSubModule("BattleAreaSubModule")
  if nil == self.BattleAreaModule then
    _SP.Logger.LogError("entity_GF_StageAction_ScenarioToBattle:_DoInit BattleAreaSubModule not found")
  end
end

function entity_GF_StageAction_ScenarioToBattle:_DoStart()
  if not self.ScenarioSystem then
    _SP.Logger.LogError("entity_GF_StageAction_ScenarioToBattle:_DoStart ScenarioSystem not found")
    return
  end
  self.BattleFieldModule = _SP.ModuleManager:GetSubModule("BattleFieldModule")
  if self.BattleFieldModule == nil then
    _SP.Logger.LogError("entity_GF_StageAction_ScenarioToBattle:_DoStart BattleFieldModule not found")
    return
  end
  self.handle = self.BattleFieldModule:SetGameplayFightFinishCallback(self, self._OnBattleFieldFinish)
  local PlayerParams = self.ScenarioSystem.GetPlayerParams()
  PlayerParams.ScenarioInstanceIDs = {
    self.ActionConfig.ActionParams[1]
  }
  PlayerParams.PlayReason = "ScenarioToBattle"
  self.ScenarioSystem:ControllerPlay(PlayerParams)
  local TargetBattleAreaID = self.ActionConfig.ActionParams[2]
  local TargetBattleFieldID = self.ActionConfig.ActionParams[3]
  self.ParentSystem:CacheBattleOverrideParam(TargetBattleAreaID, TargetBattleFieldID)
end

function entity_GF_StageAction_ScenarioToBattle:_DoEnd()
  if self.BattleFieldModule ~= nil then
    self.BattleFieldModule:EndCurrentBattle()
    self.BattleFieldModule:DestroyBattleMonster()
    self.BattleFieldModule:DestroyBattleGeneratedObjects()
    if nil ~= self.handle then
      self.BattleFieldModule:ReleaseGameplayFightFinishCallback(self.handle)
      self.handle = nil
    end
  end
  self:_NotifyComplete()
end

function entity_GF_StageAction_ScenarioToBattle:_OnBattleFieldFinish()
  _SP.Logger.Log("entity_GF_StageAction_ScenarioToBattle:_OnBattleFieldFinish BattleField finished, notify complete")
  self.BattleFieldModule = _SP.ModuleManager:GetSubModule("BattleFieldModule")
  if self.BattleFieldModule == nil then
    _SP.Logger.LogError("entity_GF_StageAction_ScenarioToBattle:_OnBattleFieldFinish BattleFieldModule not found")
    return
  end
  if self.BattleFieldModule ~= nil and nil ~= self.handle then
    self.BattleFieldModule:ReleaseGameplayFightFinishCallback(self.handle)
    self.handle = nil
  end
  if nil ~= self.BattleAreaModule then
    self.BattleAreaModule:NotifyBattleFinishChangeState()
  end
  self:OnEnd()
end

return entity_GF_StageAction_ScenarioToBattle
