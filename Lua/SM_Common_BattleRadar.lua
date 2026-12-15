local SM_Common_BattleRadar = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_BattleRadar.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_BattleRadar/SMC_Common_BattleRadar"):New()
SM_Common_BattleRadar.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_BattleRadar/SL_Common_BattleRadar"):New()

function SM_Common_BattleRadar:OnConstruct(MainModuleConfig)
end

function SM_Common_BattleRadar:OnInitialize(MainModuleConfig)
end

function SM_Common_BattleRadar:OnUnInitialize()
end

function SM_Common_BattleRadar:NeedAutoTickSystem()
  return true
end

function SM_Common_BattleRadar:StartBattleRadar()
  local RadarSystem = self:GetSubModuleSystem("BattleRadar")
  RadarSystem:StartBattleRadar()
end

function SM_Common_BattleRadar:EndBattleRadar()
  local RadarSystem = self:GetSubModuleSystem("BattleRadar")
  RadarSystem:EndBattleRadar()
end

function SM_Common_BattleRadar:GetMonsterType(MonsterUID)
  local RadarSystem = self:GetSubModuleSystem("BattleRadar")
  return RadarSystem:GetMonsterType(MonsterUID)
end

function SM_Common_BattleRadar:GetMonsterAttackWarningType(MonsterUID)
  local RadarSystem = self:GetSubModuleSystem("BattleRadar")
  return RadarSystem:GetMonsterAttackWarningType(MonsterUID)
end

return SM_Common_BattleRadar
