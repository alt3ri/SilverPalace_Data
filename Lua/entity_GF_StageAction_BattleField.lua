local entity_GF_StageAction_BattleField = _SP.MakeClass("/Module/CommonSubModule/SubModule_GameplayFight/ModuleSystem/StageAction/entity_GF_StageActionBase")

function entity_GF_StageAction_BattleField:_DoInit()
  self.BattleAreaModule = _SP.ModuleManager:GetSubModule("BattleAreaSubModule")
  if self.BattleAreaModule == nil then
    _SP.Logger.LogError("entity_GF_StageAction_BattleField:_DoInit BattleAreaSubModule not found")
  end
end

function entity_GF_StageAction_BattleField:_DoStart()
  self.BattleFieldModule = _SP.ModuleManager:GetSubModule("BattleFieldModule")
  if self.BattleFieldModule == nil then
    _SP.Logger.LogError("entity_GF_StageAction_BattleField:_DoStart BattleFieldModule not found")
    return
  end
  self.handle = self.BattleFieldModule:SetGameplayFightFinishCallback(self, self._OnBattleFieldFinish)
  if 2 ~= self.ActionConfig.ActionParams:Num() and 4 ~= self.ActionConfig.ActionParams:Num() then
    _SP.Logger.LogError("entity_GF_StageAction_BattleField:_DoStart Invalid ActionParams format")
    return
  end
  if 4 == self.ActionConfig.ActionParams:Num() then
    self.BattleMonsterModule = _SP.ModuleManager:GetSubModule("BattleMonsterSubModule")
    if nil ~= self.BattleMonsterModule then
      self.OnBattleMonsterSpawnHandel = self.BattleMonsterModule:RegisterOnBattleMonsterSpawn(self, self._OnBattleMonsterSpawn)
    end
  end
  if nil ~= self.ParentSystem then
    if nil == self.ParentSystem.CurrentFightParam then
      self.ParentSystem.CurrentFightParam = UE.FSPGameBattleAreaParam()
    end
    self.ParentSystem.CurrentBattleAreaID = self.ActionConfig.ActionParams[1]
    self.ParentSystem.CurrentFightParam.BattleLevelID = self.ActionConfig.ActionParams[2]
    local ba = _SP.ModuleManager:GetSubModule("BattleAreaSubModule")
    if nil ~= ba then
      ba:StartBattleAreaWithParam(self.ParentSystem.CurrentBattleAreaID, self.ParentSystem.CurrentFightParam)
    else
      local BattlePrefixSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPBattleMonsterPrefixSystem.StaticClass())
      if nil ~= BattlePrefixSystem then
        BattlePrefixSystem:StartBattleField()
      end
      self.BattleFieldModule:SetBattleAreaParam(self.ParentSystem.CurrentBattleAreaID, self.ParentSystem.CurrentFightParam)
    end
    _SP.Logger.Log("entity_GF_StageAction_BattleField:_DoStart set battle area param for current fight, battleAreaID: " .. tostring(self.ParentSystem.CurrentFightParam.BattleAreaID) .. " battleLevelID: " .. tostring(self.ParentSystem.CurrentFightParam.BattleLevelID))
  end
  local assetLoadHandle = self.ParentSystem.GameplayFightBattleFieldHandles[self.ActionConfig.ActionParams[2]]
  if nil ~= assetLoadHandle then
    self.BattleFieldModule:StartBattleFieldByHandle(assetLoadHandle)
    if 4 == self.ActionConfig.ActionParams:Num() then
      self.MonsterInstanceID = self.ActionConfig.ActionParams[3]
      self.MonsterHPPercent = self.ActionConfig.ActionParams[4] / 10000
    end
  end
end

function entity_GF_StageAction_BattleField:_OnBattleMonsterSpawn(MonsterUniqueID, InstanceID, ArchetypeID)
  if InstanceID == self.MonsterInstanceID and self.MonitoringMonsterUID == nil then
    self.MonitoringMonsterUID = MonsterUniqueID
    _SP.Logger.Log("entity_GF_StageAction_BattleField:_OnBattleMonsterSpawn: found monitoring monster uid: " .. tostring(MonsterUniqueID) .. " instanceID: " .. tostring(InstanceID) .. " archetypeID: " .. tostring(ArchetypeID))
  end
end

function entity_GF_StageAction_BattleField:_DoTick(DeltaTime)
  if self.MonitoringMonsterUID ~= nil and nil ~= self.BattleMonsterModule then
    local healthPercent = self.BattleMonsterModule:GetMonsterHealthPercent(self.MonitoringMonsterUID)
    if healthPercent <= self.MonsterHPPercent and nil ~= self.BattleFieldModule then
      _SP.Logger.Log(string.format("entity_GF_StageAction_BattleField:_DoTick: monitoring monster hp %.2f%% <= threshold %.2f%%, finishing battleField", healthPercent * 100, self.MonsterHPPercent * 100))
      self.BattleFieldModule:FinishCurrentBattle()
    end
  end
end

function entity_GF_StageAction_BattleField:_DoEnd()
  if self.OnBattleMonsterSpawnHandel ~= nil then
    self.BattleMonsterModule:UnregisterOnBattleMonsterSpawn(self.OnBattleMonsterSpawnHandel)
    self.OnBattleMonsterSpawnHandel = nil
  end
  if nil ~= self.BattleFieldModule then
    self.BattleFieldModule:EndCurrentBattle()
    self.BattleFieldModule:DestroyBattleMonster()
    self.BattleFieldModule:DestroyBattleGeneratedObjects()
  end
  if nil ~= self.handle and nil ~= self.BattleFieldModule then
    self.BattleFieldModule:ReleaseGameplayFightFinishCallback(self.handle)
  end
  self:_NotifyComplete()
end

function entity_GF_StageAction_BattleField:_OnBattleFieldFinish()
  _SP.Logger.Log("entity_GF_StageAction_BattleField:_OnBattleFieldFinish BattleField finished, notify complete")
  self.BattleFieldModule = _SP.ModuleManager:GetSubModule("BattleFieldModule")
  if self.BattleFieldModule == nil then
    _SP.Logger.LogError("entity_GF_StageAction_BattleField:_OnBattleFieldFinish BattleFieldModule not found")
    return
  end
  if nil ~= self.handle then
    self.BattleFieldModule:ReleaseGameplayFightFinishCallback(self.handle)
    self.handle = nil
  end
  if nil ~= self.BattleAreaModule then
    self.BattleAreaModule:NotifyBattleFinishChangeState()
  end
  self:OnEnd()
end

return entity_GF_StageAction_BattleField
