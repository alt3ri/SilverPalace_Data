local SM_Common_FieldEffectCollector = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_FieldEffectCollector.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_FieldEffectCollector/SMC_Common_FieldEffectCollector"):New()
SM_Common_FieldEffectCollector.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_FieldEffectCollector/SL_Common_FieldEffectCollector"):New()

function SM_Common_FieldEffectCollector:OnConstruct(MainModuleConfig)
end

function SM_Common_FieldEffectCollector:OnInitialize(MainModuleConfig)
end

function SM_Common_FieldEffectCollector:OnUnInitialize()
end

function SM_Common_FieldEffectCollector:AddBattleFieldAffix(BattleFieldID, BattleFieldAffixID, SourceSystemTag)
  local BattleFieldSystem = self:GetSubModuleSystem("FieldEffectCollector")
  BattleFieldSystem:AddBattleFieldAffix(BattleFieldID, BattleFieldAffixID, SourceSystemTag)
end

function SM_Common_FieldEffectCollector:RemoveBattleFieldAffix(BattleFieldID, BattleFieldAffixID, SourceSystemTag)
  local BattleFieldSystem = self:GetSubModuleSystem("FieldEffectCollector")
  BattleFieldSystem:RemoveBattleFieldAffix(BattleFieldID, BattleFieldAffixID, SourceSystemTag)
end

function SM_Common_FieldEffectCollector:ClearBattleFieldAffix(BattleFieldID, SourceSystemTag)
  local BattleFieldSystem = self:GetSubModuleSystem("FieldEffectCollector")
  BattleFieldSystem:ClearBattleFieldAffix(BattleFieldID, SourceSystemTag)
end

function SM_Common_FieldEffectCollector:AddExtraBattleMonster(BattleFieldID, MonsterID, SpawnGroup, SourceSystemTag)
  local BattleFieldSystem = self:GetSubModuleSystem("FieldEffectCollector")
  BattleFieldSystem:AddExtraBattleMonster(BattleFieldID, MonsterID, SpawnGroup, SourceSystemTag)
end

function SM_Common_FieldEffectCollector:RemoveExtraBattleMonster(BattleFieldID, MonsterID, SourceSystemTag)
  local BattleFieldSystem = self:GetSubModuleSystem("FieldEffectCollector")
  BattleFieldSystem:RemoveExtraBattleMonster(BattleFieldID, MonsterID, SourceSystemTag)
end

function SM_Common_FieldEffectCollector:ClearExtraBattleMonster(BattleFieldID, SourceSystemTag)
  local BattleFieldSystem = self:GetSubModuleSystem("FieldEffectCollector")
  BattleFieldSystem:ClearExtraBattleMonster(BattleFieldID, SourceSystemTag)
end

function SM_Common_FieldEffectCollector:GetBattleFieldAffixList(BattleFieldID, OutAffixIDList)
  local BattleFieldSystem = self:GetSubModuleSystem("FieldEffectCollector")
  BattleFieldSystem:GetBattleFieldAffixList(BattleFieldID, OutAffixIDList)
end

function SM_Common_FieldEffectCollector:GetExtraBattleMonsterList(BattleFieldID, OutMonsterIDList, OutSpawnGroupList)
  local BattleFieldSystem = self:GetSubModuleSystem("FieldEffectCollector")
  BattleFieldSystem:GetExtraBattleMonsterList(BattleFieldID, OutMonsterIDList, OutSpawnGroupList)
end

return SM_Common_FieldEffectCollector
