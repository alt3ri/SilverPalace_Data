local SM_Common_BattleField = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_BattleField.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_BattleField/SMC_Common_BattleField"):New()
SM_Common_BattleField.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_BattleField/SL_Common_BattleField"):New()

function SM_Common_BattleField:OnConstruct(MainModuleConfig)
end

function SM_Common_BattleField:OnInitialize(MainModuleConfig)
end

function SM_Common_BattleField:OnUnInitialize()
end

function SM_Common_BattleField:NeedAutoTickSystem()
  return true
end

function SM_Common_BattleField:StartBattleFieldByHandle(AssetLoadHandle)
  local battlefield_sys = self.SubSystems.BattleFieldSystem
  if nil ~= battlefield_sys then
    battlefield_sys:StartBattleFieldByHandle(AssetLoadHandle)
  end
end

function SM_Common_BattleField:RegisterBattleHealthChangeDelegate(luaobj, callback)
  local battlefield_sys = self.SubSystems.BattleFieldSystem
  if nil ~= battlefield_sys then
    return battlefield_sys:RegisterBattleHealthChangeDelegate(luaobj, callback)
  end
  return nil
end

function SM_Common_BattleField:UnRegisterBattleHealthChangeDelegate(InEventID)
  local battlefield_sys = self.SubSystems.BattleFieldSystem
  if nil ~= battlefield_sys then
    battlefield_sys:UnRegisterBattleHealthChangeDelegate(InEventID)
  end
end

function SM_Common_BattleField:RegisterOnStartBattleField(luaobj, callback)
  local battlefield_sys = self.SubSystems.BattleFieldSystem
  if nil ~= battlefield_sys then
    return battlefield_sys:RegisterOnStartBattleField(luaobj, callback)
  end
  return nil
end

function SM_Common_BattleField:UnregisterOnStartBattleField(InEventID)
  local battlefield_sys = self.SubSystems.BattleFieldSystem
  if nil ~= battlefield_sys then
    battlefield_sys:UnregisterOnStartBattleField(InEventID)
  end
end

function SM_Common_BattleField:RegisterOnFinishBattleField(luaobj, callback)
  local battlefield_sys = self.SubSystems.BattleFieldSystem
  if nil ~= battlefield_sys then
    return battlefield_sys:RegisterOnFinishBattleField(luaobj, callback)
  end
  return nil
end

function SM_Common_BattleField:UnregisterOnFinishBattleField(InEventID)
  local battlefield_sys = self.SubSystems.BattleFieldSystem
  if nil ~= battlefield_sys then
    battlefield_sys:UnregisterOnFinishBattleField(InEventID)
  end
end

function SM_Common_BattleField:SetGameplayFightFinishCallback(luaobj, callback)
  local battlefield_sys = self.SubSystems.BattleFieldSystem
  if nil ~= battlefield_sys then
    return battlefield_sys:SetGameplayFightFinishCallback(luaobj, callback)
  end
  return nil
end

function SM_Common_BattleField:ReleaseGameplayFightFinishCallback(handle)
  local battlefield_sys = self.SubSystems.BattleFieldSystem
  if nil ~= battlefield_sys then
    battlefield_sys:ReleaseGameplayFightFinishCallback(handle)
  end
end

function SM_Common_BattleField:SetIsFollowNextBattle(FollowNextBattle)
  local battlefield_sys = self.SubSystems.BattleFieldSystem
  if nil ~= battlefield_sys then
    battlefield_sys:SetIsFollowNextBattle(FollowNextBattle)
  end
end

function SM_Common_BattleField:RegisterOnEndBattleField(luaobj, callback)
  local battlefield_sys = self.SubSystems.BattleFieldSystem
  if nil ~= battlefield_sys then
    return battlefield_sys:RegisterOnEndBattleField(luaobj, callback)
  end
  return nil
end

function SM_Common_BattleField:UnregisterOnEndBattleField(InEventID)
  local battlefield_sys = self.SubSystems.BattleFieldSystem
  if nil ~= battlefield_sys then
    battlefield_sys:UnregisterOnEndBattleField(InEventID)
  end
end

function SM_Common_BattleField:RegisterOnBattleDataTimeout(luaobj, callback)
  local sync_battle_data_sys = self.SubSystems.SyncBattleDataSystem
  if nil ~= sync_battle_data_sys then
    return sync_battle_data_sys:RegisterOnBattleDataTimeout(luaobj, callback)
  end
  _SP.Logger.LogWarn("SM_Common_BattleField:RegisterOnBattleDataTimeout failed, SyncBattleDataSystem is nil")
  return nil
end

function SM_Common_BattleField:UnregisterOnBattleDataTimeout(InEventID)
  local sync_battle_data_sys = self.SubSystems.SyncBattleDataSystem
  if nil ~= sync_battle_data_sys then
    sync_battle_data_sys:UnregisterOnBattleDataTimeout(InEventID)
  end
end

function SM_Common_BattleField:GetCurrentBattleField()
  local battlefield_sys = self.SubSystems.BattleFieldSystem
  if nil ~= battlefield_sys then
    return battlefield_sys:GetCurrentBattleField()
  end
  return nil
end

function SM_Common_BattleField:GetCurrentBattleFieldID()
  local battlefield_sys = self.SubSystems.BattleFieldSystem
  if nil ~= battlefield_sys then
    return battlefield_sys:GetCurrentBattleFieldID()
  end
  return -1
end

function SM_Common_BattleField:GetCurrentAssetLoadHandle()
  local battlefield_sys = self.SubSystems.BattleFieldSystem
  if nil ~= battlefield_sys then
    return battlefield_sys:GetCurrentAssetLoadHandle()
  end
  return 0
end

function SM_Common_BattleField:GetAntiCheatDataByHandle(AssetLoadHandle)
  local battlefield_sys = self.SubSystems.BattleFieldSystem
  if nil ~= battlefield_sys then
    return battlefield_sys:GetAntiCheatDataByHandle(AssetLoadHandle)
  end
  return {}
end

function SM_Common_BattleField:CacheBattleAreaFightParam(battleAreaParam)
  local battlefield_sys = self.SubSystems.BattleFieldSystem
  if nil ~= battlefield_sys then
    battlefield_sys:CacheBattleAreaFightParam(battleAreaParam)
  end
end

function SM_Common_BattleField:OnBattlePreStart(InBattleFieldID, bExposeBattle)
  local battlefield_sys = self.SubSystems.BattleFieldSystem
  if nil ~= battlefield_sys then
    return battlefield_sys:OnBattlePreStart(InBattleFieldID, bExposeBattle)
  end
end

function SM_Common_BattleField:GetLastBattleFieldType()
  local battlefield_sys = self.SubSystems.BattleFieldSystem
  if nil ~= battlefield_sys then
    return battlefield_sys:GetLastBattleFieldType()
  end
end

function SM_Common_BattleField:OnClickRebirth()
  local battlefield_sys = self.SubSystems.BattleEndSystem
  if nil ~= battlefield_sys then
    return battlefield_sys:OnClickRebirth()
  end
end

function SM_Common_BattleField:LoadBattleFieldAssets(BattleFieldID, UnloadOnOneBattle, PreSpawnMonsterIDs, Tag, BattleType, BattlePlayID)
  if nil == BattleFieldID then
    _SP.Logger.LogError("SM_Common_BattleField:LoadBattleFieldAssets failed param is nil")
    return
  end
  local battlefield_sys = self.SubSystems.BattleFieldSystem
  if nil ~= battlefield_sys then
    return battlefield_sys:LoadBattleFieldAssets(BattleFieldID, UnloadOnOneBattle, PreSpawnMonsterIDs, Tag, BattleType, BattlePlayID)
  end
end

function SM_Common_BattleField:IsBattleFieldAssetsLoaded(AssetLoadHandle)
  if nil == AssetLoadHandle then
    return false, false
  end
  local battlefield_sys = self.SubSystems.BattleFieldSystem
  if nil ~= battlefield_sys then
    return battlefield_sys:IsBattleFieldAssetsLoaded(AssetLoadHandle)
  end
  return false, false
end

function SM_Common_BattleField:UnloadBattleFieldAssets(AssetLoadHandle)
  if nil == AssetLoadHandle then
    _SP.Logger.LogError("SM_Common_BattleField:UnloadBattleFieldAssets failed param is nil")
    return
  end
  local battlefield_sys = self.SubSystems.BattleFieldSystem
  if nil ~= battlefield_sys then
    return battlefield_sys:UnloadBattleFieldAssets(AssetLoadHandle)
  end
end

function SM_Common_BattleField:RegisterBattleFieldAssetLoadFinishDelegate(luaobject, callback)
  local battlefield_sys = self.SubSystems.BattleFieldSystem
  if nil ~= battlefield_sys then
    return battlefield_sys:RegisterBattleFieldAssetLoadFinishDelegate(luaobject, callback)
  end
end

function SM_Common_BattleField:UnregisterBattleFieldAssetLoadFinishDelegate(InEventID)
  local battlefield_sys = self.SubSystems.BattleFieldSystem
  if nil ~= battlefield_sys then
    battlefield_sys:UnregisterBattleFieldAssetLoadFinishDelegate(InEventID)
  end
end

function SM_Common_BattleField:SetEnterBattleConfigID(InEnterBattleConfigID)
  local battlefield_sys = self.SubSystems.BattleFieldSystem
  if nil ~= battlefield_sys then
    return battlefield_sys:SetEnterBattleConfigID(InEnterBattleConfigID)
  end
end

function SM_Common_BattleField:GetExitFightTime()
  local battlefield_sys = self.SubSystems.BattleFieldSystem
  if nil ~= battlefield_sys then
    return battlefield_sys:GetExitFightTime()
  end
  return 0
end

function SM_Common_BattleField:GetDungeonBattleTime()
  local battletime_sys = self.SubSystems.BattleTimeSystem
  if nil ~= battletime_sys then
    return battletime_sys:GetDungeonBattleTime()
  end
  return 0.0
end

function SM_Common_BattleField:GetBattleTimeDilationValue()
  local battletime_sys = self.SubSystems.BattleTimeSystem
  if nil ~= battletime_sys then
    return battletime_sys:GetBattleTimeDilationValue()
  end
  return 1.0
end

function SM_Common_BattleField:GetAllKilledMonsters()
  local battlefield_sys = self.SubSystems.BattleFieldSystem
  if nil ~= battlefield_sys then
    local TArray_IDs = battlefield_sys:GetAllKilledMonsters()
    local IDs = _SP.TypeConversion.toLuaTArray(TArray_IDs)
    return _SP.CopyTable(IDs.__array, {})
  end
end

function SM_Common_BattleField:GetMonsterNumOfCurrentBattleLevel()
  local battlefield_sys = self.SubSystems.BattleFieldSystem
  if nil ~= battlefield_sys then
    return battlefield_sys:GetMonsterNumOfCurrentBattleLevel()
  end
  return 0
end

function SM_Common_BattleField:GetKilledMonsterNumOfCurrentBattleLevel()
  local battlefield_sys = self.SubSystems.BattleFieldSystem
  if nil ~= battlefield_sys then
    return battlefield_sys:GetKilledMonsterNumOfCurrentBattleLevel()
  end
  return 0
end

function SM_Common_BattleField:GetMonsterNumOfCurrentBattlWave()
  local battlefield_sys = self.SubSystems.BattleFieldSystem
  if nil ~= battlefield_sys then
    return battlefield_sys:GetMonsterNumOfCurrentBattleWave()
  end
  return 0
end

function SM_Common_BattleField:GetKilledMonsterNumOfCurrentBattleWave()
  local battlefield_sys = self.SubSystems.BattleFieldSystem
  if nil ~= battlefield_sys then
    return battlefield_sys:GetKilledMonsterNumOfCurrentBattleWave()
  end
  return 0
end

function SM_Common_BattleField:GetBattleLevelIsRunning()
  local battlefield_sys = self.SubSystems.BattleFieldSystem
  if nil ~= battlefield_sys then
    return battlefield_sys:GetBattleLevelIsRunning()
  end
  return false
end

function SM_Common_BattleField:FinishCurrentBattle()
  local battlefield_sys = self.SubSystems.BattleFieldSystem
  if nil ~= battlefield_sys then
    battlefield_sys:FinishCurrentBattle()
  end
end

function SM_Common_BattleField:EndCurrentBattle()
  local battlefield_sys = self.SubSystems.BattleFieldSystem
  if nil ~= battlefield_sys then
    battlefield_sys:EndCurrentBattle()
  end
  local SM_BossHealthBarUI = self:GetOtherSubModule("BossHealthBarUI")
  if SM_BossHealthBarUI then
    SM_BossHealthBarUI:CloseBossHealthWidget(0)
    SM_BossHealthBarUI:CloseAshleyBossWarBossHealthWidget()
  end
end

function SM_Common_BattleField:ClearCurrentBattle()
  local battlefield_sys = self.SubSystems.BattleFieldSystem
  if nil ~= battlefield_sys then
    battlefield_sys:EndCurrentBattle()
    battlefield_sys:DestroyBattleMonster()
    battlefield_sys:DestroyBattleGeneratedObjects()
  end
end

function SM_Common_BattleField:DestroyCurrentBattle()
  local battlefield_sys = self.SubSystems.BattleFieldSystem
  if nil ~= battlefield_sys then
    battlefield_sys:DestroyCurrentBattle()
  end
end

function SM_Common_BattleField:DestroyBattleMonster()
  local battlefield_sys = self.SubSystems.BattleFieldSystem
  if nil ~= battlefield_sys then
    battlefield_sys:DestroyBattleMonster()
  end
end

function SM_Common_BattleField:DestroyBattleGeneratedObjects()
  local battlefield_sys = self.SubSystems.BattleFieldSystem
  if nil ~= battlefield_sys then
    battlefield_sys:DestroyBattleGeneratedObjects()
  end
end

function SM_Common_BattleField:RequireBattleMonsterForPerformance(tbArchetypeID, tbTransform)
  local battlefield_sys = self.SubSystems.BattleFieldSystem
  if nil ~= battlefield_sys then
    battlefield_sys:RequireBattleMonsterForPerformance(tbArchetypeID, tbTransform)
  end
end

function SM_Common_BattleField:RegisterCreateBattleMonsterForPerformanceDelegate(luaobj, callback)
  local battlefield_sys = self.SubSystems.BattleFieldSystem
  if nil ~= battlefield_sys then
    return battlefield_sys:RegisterCreateBattleMonsterForPerformanceDelegate(luaobj, callback)
  end
  return nil
end

function SM_Common_BattleField:UnRegisterCreateBattleMonsterForPerformanceDelegate(InEventID)
  local battlefield_sys = self.SubSystems.BattleFieldSystem
  if nil ~= battlefield_sys then
    battlefield_sys:UnRegisterCreateBattleMonsterForPerformanceDelegate(InEventID)
  end
end

function SM_Common_BattleField:FinishPerformanceInBattle()
  local battlefield_sys = self.SubSystems.BattleFieldSystem
  if nil ~= battlefield_sys then
    battlefield_sys:FinishPerformanceInBattle()
  end
end

function SM_Common_BattleField:SetBattleAreaParam(battleAreaID, battleAreaParam)
  local battlefield_sys = self.SubSystems.BattleFieldSystem
  if nil ~= battlefield_sys then
    battlefield_sys:SetBattleAreaParam(battleAreaID, battleAreaParam)
  end
end

function SM_Common_BattleField:SetUniqueBattleID(InUniqueBattleID)
  local battlefield_sys = self.SubSystems.BattleFieldSystem
  if nil ~= battlefield_sys then
    battlefield_sys:SetUniqueBattleID(InUniqueBattleID)
  end
end

function SM_Common_BattleField:GetUniqueBattleID()
  local battlefield_sys = self.SubSystems.BattleFieldSystem
  if nil ~= battlefield_sys then
    return battlefield_sys:GetUniqueBattleID()
  end
  return 0
end

function SM_Common_BattleField:SetPlayID(InPlayID)
  local battlefield_sys = self.SubSystems.BattleFieldSystem
  if nil ~= battlefield_sys then
    battlefield_sys:SetPlayID(InPlayID)
  end
end

function SM_Common_BattleField:GetPlayID()
  local battlefield_sys = self.SubSystems.BattleFieldSystem
  if nil ~= battlefield_sys then
    return battlefield_sys:GetPlayID()
  end
  return 0
end

function SM_Common_BattleField:GetAffixListByBattleFieldID(InBattleFieldID)
  local battlefield_sys = self.SubSystems.BattleFieldSystem
  if nil ~= battlefield_sys then
    return battlefield_sys:GetAffixListByBattleFieldID(InBattleFieldID)
  end
  return nil
end

function SM_Common_BattleField:AddBattleFieldConfigData(BattleFieldID, BattleFieldConfig)
  local battlefield_sys = self.SubSystems.BattleFieldSystem
  if nil ~= battlefield_sys then
    battlefield_sys:AddBattleFieldConfigData(BattleFieldID, BattleFieldConfig)
  end
end

function SM_Common_BattleField:PreSpawnMonsterToPool(PreSpawnMonsterIDs)
  local battlefield_sys = self.SubSystems.BattleFieldSystem
  if nil ~= battlefield_sys then
    battlefield_sys:PreSpawnMonsterToPool(PreSpawnMonsterIDs)
  end
end

function SM_Common_BattleField:RegisterShootingStageEvent(luaobj, callback)
  local battlefield_sys = self.SubSystems.BattleFieldSystem
  if nil ~= battlefield_sys then
    return battlefield_sys:RegisterShootingStageEvent(luaobj, callback)
  end
  return nil
end

function SM_Common_BattleField:UnRegisterShootingStageEvent(InEventID)
  local battlefield_sys = self.SubSystems.BattleFieldSystem
  if nil ~= battlefield_sys then
    battlefield_sys:UnRegisterShootingStageEvent(InEventID)
  end
end

function SM_Common_BattleField:DebugSetDungeonBattleTime(InDuration)
  local GameInstance = UE.USPGameSystemManager.Get(_SP.OwningGameInstance)
  if nil == GameInstance then
    return
  end
  local BFSystem = GameInstance:GetGameSystem(UE.USPBattleFieldSystem.StaticClass())
  if nil ~= BFSystem then
    BFSystem:DebugSetDungeonBattleTime(InDuration)
  end
end

function SM_Common_BattleField:ClearBattleFieldConfigData()
  local battlefield_sys = self.SubSystems.BattleFieldSystem
  if nil ~= battlefield_sys then
    battlefield_sys:ClearBattleFieldConfigData()
  end
end

function SM_Common_BattleField:IsStageBattleField(BattleFieldID)
  local battlefield_sys = self.SubSystems.BattleFieldSystem
  if nil ~= battlefield_sys then
    return battlefield_sys:IsStageBattleField(BattleFieldID)
  end
  return false
end

function SM_Common_BattleField:CachePlayerTeamPawnID(PlayerTeamPawnIDs)
  local battlefield_sys = self.SubSystems.BattleFieldSystem
  if nil ~= battlefield_sys then
    battlefield_sys:CachePlayerTeamPawnID(PlayerTeamPawnIDs)
  end
end

return SM_Common_BattleField
