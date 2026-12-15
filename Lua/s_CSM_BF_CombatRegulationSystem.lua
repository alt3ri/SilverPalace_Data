local s_CSM_BF_CombatRegulationSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_BF_CombatRegulationSystem:OnConstruct(waitingList)
end

function s_CSM_BF_CombatRegulationSystem:OnInitialize(waitingList)
end

function s_CSM_BF_CombatRegulationSystem:OnUnInitialize()
end

function s_CSM_BF_CombatRegulationSystem:GetCombatRegulationValue()
  return UE.USPBattleFieldSystem.GetCombatRegulationValue_CPP(_SP.GetWorld())
end

function s_CSM_BF_CombatRegulationSystem:GetValidAttackTime()
  return UE.USPBattleFieldSystem.GetCombatRegulationValidAttackTime_CPP(_SP.GetWorld())
end

function s_CSM_BF_CombatRegulationSystem:GetValidBattleTime()
  return UE.USPBattleFieldSystem.GetCombatRegulationValidBattleTime_CPP(_SP.GetWorld())
end

function s_CSM_BF_CombatRegulationSystem:GetLastRegulationLevel()
  return UE.USPBattleFieldSystem.GetLastCombatRegulationLevel_CPP(_SP.GetWorld())
end

return s_CSM_BF_CombatRegulationSystem
