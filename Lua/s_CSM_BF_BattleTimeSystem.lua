local s_CSM_BF_BattleTimeSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_BF_BattleTimeSystem:OnConstruct(waitingList)
end

function s_CSM_BF_BattleTimeSystem:OnInitialize(waitingList)
end

function s_CSM_BF_BattleTimeSystem:OnUnInitialize()
end

function s_CSM_BF_BattleTimeSystem:GetDungeonBattleTime()
  return UE.USPBattleFieldSystem.GetDungeonBattleTime_CPP(_SP.GetWorld())
end

function s_CSM_BF_BattleTimeSystem:GetBattleDeltaTime()
  return UE.USPBattleFieldSystem.GetBattleDeltaTime_CPP(_SP.GetWorld())
end

function s_CSM_BF_BattleTimeSystem:GetBattleTimeDilationValue()
  return UE.USPBattleFieldSystem.GetTimeDilationValue_CPP(_SP.GetWorld())
end

return s_CSM_BF_BattleTimeSystem
