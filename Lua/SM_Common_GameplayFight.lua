local SM_Common_GameplayFight = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_GameplayFight.SubModuleConfig = _SP.MakeClass("/Module/CommonSubModule/SubModule_GameplayFight/SMC_Common_GameplayFight"):New()
SM_Common_GameplayFight.SystemListConfig = _SP.MakeClass("/Module/CommonSubModule/SubModule_GameplayFight/SL_Common_GameplayFight"):New()

function SM_Common_GameplayFight:NeedAutoTickSystem()
  return true
end

function SM_Common_GameplayFight:LoadBattleAssets(battleid, obj, callback, LoadOneBattle, PreSpawnMonsterIDs, Tag, BattleType, BattlePlayID)
  local sys = self.SubSystems.GameplayFightSystem
  if nil ~= sys then
    return sys:LoadBattleAssets(battleid, obj, callback, LoadOneBattle, PreSpawnMonsterIDs, Tag, BattleType, BattlePlayID)
  end
end

function SM_Common_GameplayFight:UnloadBattleAssets(battleid, InBattleAssetLoadHandle)
  local sys = self.SubSystems.GameplayFightSystem
  if nil ~= sys then
    sys:UnloadBattleAssets(battleid, InBattleAssetLoadHandle)
  end
end

function SM_Common_GameplayFight:StartBattle(battleid, InBattleAssetLoadHandle)
  local sys = self.SubSystems.GameplayFightSystem
  if nil ~= sys then
    sys:StartBattle(battleid, InBattleAssetLoadHandle)
  end
end

function SM_Common_GameplayFight:CacheCurrentFightParam(battleAreaID, battleAreaParam)
  local sys = self.SubSystems.GameplayFightSystem
  if nil ~= sys then
    sys:CacheCurrentFightParam(battleAreaID, battleAreaParam)
  end
end

function SM_Common_GameplayFight:StartGameplayFight(fightConfig)
  local sys = self.SubSystems.GameplayFightSystem
  if nil ~= sys then
    sys:StartGameplayFight(fightConfig)
  end
end

function SM_Common_GameplayFight:RegisterOnGameplayFightFinish(battleid, luaobj, callback)
  local sys = self.SubSystems.GameplayFightSystem
  if nil ~= sys then
    return sys:RegisterOnGameplayFightFinish(battleid, luaobj, callback)
  end
  return nil
end

function SM_Common_GameplayFight:UnregisterOnGameplayFightFinish(battleid, bindID)
  local sys = self.SubSystems.GameplayFightSystem
  if nil ~= sys then
    sys:UnregisterOnGameplayFightFinish(battleid, bindID)
  end
end

function SM_Common_GameplayFight:IsWaitingToStartBattle()
  local sys = self.SubSystems.GameplayFightSystem
  if nil ~= sys then
    return sys:IsWaitingToStartBattle()
  end
  return false
end

function SM_Common_GameplayFight:ReleaseManualWaiting_StartBattle()
  local sys = self.SubSystems.GameplayFightSystem
  if nil ~= sys then
    sys:ReleaseManualWaiting_StartBattle()
  end
end

function SM_Common_GameplayFight:IsGameplayFightRunning()
  local sys = self.SubSystems.GameplayFightSystem
  if nil ~= sys then
    return sys:IsGameplayFightRunning()
  end
  return false
end

function SM_Common_GameplayFight:IsGameplayFight(battleID)
  local sys = self.SubSystems.GameplayFightSystem
  if nil ~= sys then
    return sys:IsGameplayFightID(battleID or 0)
  end
  return false
end

return SM_Common_GameplayFight
