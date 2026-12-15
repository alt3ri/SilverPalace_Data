local s_CSM_BC_BattleStats = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_BC_BattleStats:GetPlayerTakenMonsterDamageHitCount()
  return UE.USPBattleRecorder.GetPlayerTakenMonsterDamageHitCount(_SP.GetWorld())
end

return s_CSM_BC_BattleStats
