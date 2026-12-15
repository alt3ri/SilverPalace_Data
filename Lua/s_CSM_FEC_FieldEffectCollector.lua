local s_CSM_FEC_FieldEffectCollector = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_FEC_FieldEffectCollector:OnConstruct()
  self.FieldAffixMap = {}
  self.BattleMonsterMap = {}
end

function s_CSM_FEC_FieldEffectCollector:OnInitialize()
end

function s_CSM_FEC_FieldEffectCollector:OnUnInitialize()
end

function s_CSM_FEC_FieldEffectCollector:AddBattleFieldAffix(BattleFieldID, BattleFieldAffixID, SourceSystemTag)
  if not self.FieldAffixMap[BattleFieldID] then
    self.FieldAffixMap[BattleFieldID] = {}
  end
  if not self.FieldAffixMap[BattleFieldID][SourceSystemTag] then
    self.FieldAffixMap[BattleFieldID][SourceSystemTag] = {}
  end
  self.FieldAffixMap[BattleFieldID][SourceSystemTag][BattleFieldAffixID] = true
  if self.ParentSubModule.bEnableDebug then
    _SP.Logger.LogWithGFrameNumber("s_CSM_FEC_FieldEffectCollector:AddBattleFieldAffix BattleFieldID: %q, BattleFieldAffixID: %q, SourceSystemTag: %s", BattleFieldID, BattleFieldAffixID, tostring(SourceSystemTag))
  end
end

function s_CSM_FEC_FieldEffectCollector:RemoveBattleFieldAffix(BattleFieldID, BattleFieldAffixID, SourceSystemTag)
  if self.FieldAffixMap[BattleFieldID] and self.FieldAffixMap[BattleFieldID][SourceSystemTag] then
    self.FieldAffixMap[BattleFieldID][SourceSystemTag][BattleFieldAffixID] = nil
    if self.ParentSubModule.bEnableDebug then
      _SP.Logger.LogWithGFrameNumber("s_CSM_FEC_FieldEffectCollector:RemoveBattleFieldAffix BattleFieldID: %q, BattleFieldAffixID: %q, SourceSystemTag: %s", BattleFieldID, BattleFieldAffixID, tostring(SourceSystemTag))
    end
  end
end

function s_CSM_FEC_FieldEffectCollector:ClearBattleFieldAffix(BattleFieldID, SourceSystemTag)
  if self.FieldAffixMap[BattleFieldID] and self.FieldAffixMap[BattleFieldID][SourceSystemTag] then
    self.FieldAffixMap[BattleFieldID][SourceSystemTag] = nil
    if self.ParentSubModule.bEnableDebug then
      _SP.Logger.LogWithGFrameNumber("s_CSM_FEC_FieldEffectCollector:ClearBattleFieldAffix BattleFieldID: %q, SourceSystemTag: %s", BattleFieldID, tostring(SourceSystemTag))
    end
  end
end

function s_CSM_FEC_FieldEffectCollector:AddExtraBattleMonster(BattleFieldID, MonsterID, SpawnGroup, SourceSystemTag)
  if not self.BattleMonsterMap[BattleFieldID] then
    self.BattleMonsterMap[BattleFieldID] = {}
  end
  if not self.BattleMonsterMap[BattleFieldID][SourceSystemTag] then
    self.BattleMonsterMap[BattleFieldID][SourceSystemTag] = {}
  end
  self.BattleMonsterMap[BattleFieldID][SourceSystemTag][MonsterID] = SpawnGroup
  if self.ParentSubModule.bEnableDebug then
    _SP.Logger.LogWithGFrameNumber("s_CSM_FEC_FieldEffectCollector:AddExtraBattleMonster BattleFieldID: %q, MonsterID: %q, SpawnGroup: %s, SourceSystemTag: %s", BattleFieldID, MonsterID, tostring(SpawnGroup), tostring(SourceSystemTag))
  end
end

function s_CSM_FEC_FieldEffectCollector:RemoveExtraBattleMonster(BattleFieldID, MonsterID, SourceSystemTag)
  if self.BattleMonsterMap[BattleFieldID] and self.BattleMonsterMap[BattleFieldID][SourceSystemTag] then
    self.BattleMonsterMap[BattleFieldID][SourceSystemTag][MonsterID] = nil
    if self.ParentSubModule.bEnableDebug then
      _SP.Logger.LogWithGFrameNumber("s_CSM_FEC_FieldEffectCollector:RemoveExtraBattleMonster BattleFieldID: %q, MonsterID: %q, SourceSystemTag: %s", BattleFieldID, MonsterID, tostring(SourceSystemTag))
    end
  end
end

function s_CSM_FEC_FieldEffectCollector:ClearExtraBattleMonster(BattleFieldID, SourceSystemTag)
  if self.BattleMonsterMap[BattleFieldID] and self.BattleMonsterMap[BattleFieldID][SourceSystemTag] then
    self.BattleMonsterMap[BattleFieldID][SourceSystemTag] = nil
    if self.ParentSubModule.bEnableDebug then
      _SP.Logger.LogWithGFrameNumber("s_CSM_FEC_FieldEffectCollector:ClearExtraBattleMonster BattleFieldID: %q, SourceSystemTag: %s", BattleFieldID, tostring(SourceSystemTag))
    end
  end
end

function s_CSM_FEC_FieldEffectCollector:GetBattleFieldAffixList(BattleFieldID, OutAffixIDList)
  if self.FieldAffixMap[BattleFieldID] then
    for _, SourceMap in pairs(self.FieldAffixMap[BattleFieldID]) do
      for AffixID, _ in pairs(SourceMap) do
        table.insert(OutAffixIDList, AffixID)
      end
    end
  end
  if self.ParentSubModule.bEnableDebug then
    _SP.Logger.LogWithGFrameNumber("s_CSM_FEC_FieldEffectCollector:GetBattleFieldAffixList BattleFieldID: %q, OutAffixIDList: %s", BattleFieldID, table.concat(OutAffixIDList, ", "))
  end
end

function s_CSM_FEC_FieldEffectCollector:GetExtraBattleMonsterList(BattleFieldID, OutMonsterIDList, OutSpawnGroupList)
  if self.BattleMonsterMap[BattleFieldID] then
    for _, SourceMap in pairs(self.BattleMonsterMap[BattleFieldID]) do
      for MonsterID, SpawnGroup in pairs(SourceMap) do
        table.insert(OutMonsterIDList, MonsterID)
        table.insert(OutSpawnGroupList, SpawnGroup)
      end
    end
  end
  if self.ParentSubModule.bEnableDebug then
    _SP.Logger.LogWithGFrameNumber("s_CSM_FEC_FieldEffectCollector:GetExtraBattleMonsterList BattleFieldID: %q, OutMonsterIDList: %s, OutSpawnGroupList: %s", BattleFieldID, table.concat(OutMonsterIDList, ", "), table.concat(OutSpawnGroupList, ", "))
  end
end

return s_CSM_FEC_FieldEffectCollector
