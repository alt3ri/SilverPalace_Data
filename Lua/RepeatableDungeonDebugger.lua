local RepeatableDungeonDebugger = {}

function RepeatableDungeonDebugger:OnConstruct(DungeonCommonSystem)
  self.DungeonCommonSystem = DungeonCommonSystem
end

function RepeatableDungeonDebugger:PrintAllDungeonInfo()
  _SP.Logger.Log("===========================================")
  _SP.Logger.Log("====== REPEATABLE DUNGEON SYSTEM INFO ======")
  _SP.Logger.Log("===========================================")
  _SP.Logger.LogFormat("Current Dungeon System: %s", self.DungeonCommonSystem.CurrentDungeonSystemName or "None")
  _SP.Logger.LogFormat("Current Dungeon ID: %s", self.DungeonCommonSystem.CurrentDungeonID and tostring(self.DungeonCommonSystem.CurrentDungeonID) or "None")
  _SP.Logger.LogFormat("Current Battle ID: %s", self.DungeonCommonSystem.CurrentDungeonBattleID and tostring(self.DungeonCommonSystem.CurrentDungeonBattleID) or "None")
  _SP.Logger.LogFormat("Dungeon Battle Finished: %s", tostring(self.DungeonCommonSystem.DungeonBattleFinished))
  _SP.Logger.Log("-------------------------------------------")
  _SP.Logger.Log("---- Dungeon Info List ----")
  for DungeonID, Info in pairs(self.DungeonCommonSystem.DataStore.DungeonInfo or {}) do
    if Info then
      local DungeonTypeText = self:_GetDungeonTypeText(Info.DungeonType)
      _SP.Logger.LogFormat("[Dungeon] ID: %s, TypeInstID: %s, Type: %s, FinishedCount: %s, Group: %s", tostring(Info.ID), tostring(Info.DungeonTypeInstID), DungeonTypeText, tostring(Info.FinishedCount), tostring(Info.DungeonGroup))
    end
  end
  _SP.Logger.Log("-------------------------------------------")
  _SP.Logger.Log("---- Dungeon Type Instance Info ----")
  for TypeInstID, TypeInfo in pairs(self.DungeonCommonSystem.DataStore.DungeonTypeInstInfo or {}) do
    if TypeInfo then
      local LimitTypeText = self:_GetLimitTypeText(TypeInfo.LimitType)
      _SP.Logger.LogFormat("[TypeInst] ID: %s, Type: %s, LimitType: %s, MaxLimit: %s, DailyCount: %s, WeeklyCount: %s", tostring(TypeInfo.ID), self:_GetDungeonTypeText(TypeInfo.Type), LimitTypeText, TypeInfo.LimitParam and tostring(TypeInfo.LimitParam) or "None", TypeInfo.CountDay and tostring(TypeInfo.CountDay) or "None", TypeInfo.CountWeek and tostring(TypeInfo.CountWeek) or "None")
    end
  end
  local WorldBossSystem = self.DungeonCommonSystem:GetSubModuleOtherSystem("WorldBoss")
  if WorldBossSystem then
    _SP.Logger.Log("-------------------------------------------")
    _SP.Logger.Log("---- World Dungeon List ----")
    for DungeonGroupID, WorldInfo in pairs(WorldBossSystem.WorldDungeonList or {}) do
      if WorldInfo then
        local StateText = "Unknown"
        if 0 == WorldInfo.State then
          StateText = "Inactive"
        elseif 1 == WorldInfo.State then
          StateText = "Activated Not Unlocked"
        elseif 2 == WorldInfo.State then
          StateText = "Unlocked"
        end
        _SP.Logger.LogFormat("[WorldDungeon] GroupID: %s, State: %s, PendingReward: %s, AwardDungeonID: %s, ExpireTime: %s", tostring(WorldInfo.ID), StateText, tostring(WorldInfo.bPendingAward), WorldInfo.AwardDungeonID and tostring(WorldInfo.AwardDungeonID) or "None", WorldInfo.AwardExpireTime and tostring(WorldInfo.AwardExpireTime) or "None")
      end
    end
  end
  local ZombieWaveSystem = self.DungeonCommonSystem:GetSubModuleOtherSystem("ZombieWave")
  if ZombieWaveSystem then
    _SP.Logger.Log("-------------------------------------------")
    _SP.Logger.Log("---- Zombie Wave List ----")
    for ZombieID, ZWInfo in pairs(ZombieWaveSystem.ZombieWaveData or {}) do
      if ZWInfo then
        _SP.Logger.LogFormat("[ZombieWave] ID: %s, UnlockState: %s, KillCount: %s, StarAward: %s, UnlockCondition: %s", tostring(ZWInfo.ID), tostring(ZWInfo.UnlockState), ZWInfo.KillCount and tostring(ZWInfo.KillCount) or "0", ZWInfo.StarAward and tostring(ZWInfo.StarAward) or "0", ZWInfo.UnlockCondition and tostring(ZWInfo.UnlockCondition) or "None")
        if ZWInfo.RewardCondition then
          local ConditionStr = ""
          for level, count in pairs(ZWInfo.RewardCondition) do
            ConditionStr = ConditionStr .. string.format("Star%d:%s ", level, count)
          end
          _SP.Logger.LogFormat("    RewardCondition: %s", ConditionStr)
        end
      end
    end
  end
  _SP.Logger.Log("===========================================")
  _SP.Logger.Log("========== DUNGEON INFO END ===============")
  _SP.Logger.Log("===========================================")
end

function RepeatableDungeonDebugger:_GetDungeonTypeText(DungeonType)
  local DungeonTypeTable = _SP.DataManager:CreateReverseLookupTable(_SP.DataManager.DataEnumTypeConfig.DungeonType)
  return DungeonTypeTable[DungeonType]
end

function RepeatableDungeonDebugger:_GetLimitTypeText(LimitType)
  local DungeonLimitTypeTable = _SP.DataManager:CreateReverseLookupTable(_SP.DataManager.DataEnumTypeConfig.DungeonLimitType)
  return DungeonLimitTypeTable[LimitType]
end

function RepeatableDungeonDebugger:PrintWorldDungeonStatus()
  _SP.Logger.LogFormat("---- WorldDungeon Status List ----")
  for DungeonGroupID, Info in pairs(self.DungeonCommonSystem:GetSubModuleOtherSystem("WorldBoss").WorldDungeonList) do
    if Info then
      local StatusText = ""
      if 0 == Info.State then
        StatusText = "Inactive"
      elseif 1 == Info.State then
        StatusText = "Activated Not Unlocked"
      elseif 2 == Info.State then
        StatusText = "Unlocked"
      else
        StatusText = tostring(Info.State)
      end
      _SP.Logger.LogFormat("WorldDungeonID: %q, Status: %q, Pending Reward: %q, Reward Dungeon ID: %s, Reward Expire Time: %s", Info.ID, StatusText, tostring(Info.bPendingAward), Info.AwardDungeonID and tostring(Info.AwardDungeonID) or "None", Info.AwardExpireTime and tostring(Info.AwardExpireTime) or "None")
    end
  end
  _SP.Logger.Log("---- WorldDungeon Status Print End ----")
end

function RepeatableDungeonDebugger:PrintDungeonInfo(DungeonID)
  local TargetDungeonID = DungeonID
  local bIsCurrentDungeon = false
  if not TargetDungeonID then
    TargetDungeonID = self.DungeonCommonSystem:GetCurrentDungeonID()
    bIsCurrentDungeon = true
    if not TargetDungeonID then
      _SP.Logger.Log("[RepeatableDungeonDebugger] No DungeonID provided and no current dungeon in progress")
      return
    end
  end
  local Prefix = bIsCurrentDungeon and "[Current]" or "[Target]"
  _SP.Logger.Log("===========================================")
  _SP.Logger.LogFormat("%s DUNGEON DETAIL INFO: DungeonID=%s", Prefix, tostring(TargetDungeonID))
  _SP.Logger.Log("===========================================")
  local DungeonData = self.DungeonCommonSystem:GetDungeonData(TargetDungeonID)
  if DungeonData then
    _SP.Logger.Log("---- Dungeon Data ----")
    _SP.Logger.LogFormat("DungeonID: %s", tostring(DungeonData.ID))
    _SP.Logger.LogFormat("DungeonTypeInstID: %s", tostring(DungeonData.DungeonTypeInstID))
    _SP.Logger.LogFormat("DungeonType: %s", self:_GetDungeonTypeText(DungeonData.DungeonType))
    _SP.Logger.LogFormat("DungeonGroup: %s", tostring(DungeonData.DungeonGroup))
    _SP.Logger.LogFormat("FinishedCount: %s", tostring(DungeonData.FinishedCount))
    local TypeInstData = self.DungeonCommonSystem:GetDungeonTypeInstData(DungeonData.DungeonTypeInstID)
    if TypeInstData then
      _SP.Logger.Log("---- Dungeon Type Instance Data ----")
      _SP.Logger.LogFormat("TypeInstID: %s", tostring(TypeInstData.ID))
      _SP.Logger.LogFormat("Type: %s", self:_GetDungeonTypeText(TypeInstData.Type))
      _SP.Logger.LogFormat("LimitType: %s", self:_GetLimitTypeText(TypeInstData.LimitType))
      _SP.Logger.LogFormat("LimitParam (MaxLimit): %s", TypeInstData.LimitParam and tostring(TypeInstData.LimitParam) or "None")
      _SP.Logger.LogFormat("DailyRemainingCount: %s", TypeInstData.CountDay and tostring(TypeInstData.CountDay) or "None")
      _SP.Logger.LogFormat("WeeklyRemainingCount: %s", TypeInstData.CountWeek and tostring(TypeInstData.CountWeek) or "None")
    else
      _SP.Logger.Log("Type Instance Data: None")
    end
    local BattleID = self.DungeonCommonSystem:GetDungeonBattleID(TargetDungeonID)
    _SP.Logger.Log("---- Battle Info ----")
    _SP.Logger.LogFormat("BattleID: %s", BattleID and tostring(BattleID) or "None")
    if BattleID then
      local BattleTableData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsBattleTable, BattleID)
      if BattleTableData then
        _SP.Logger.LogFormat("BattleTable ID: %s", tostring(BattleTableData.ID))
        if BattleTableData.BattleLevel then
          _SP.Logger.LogFormat("BattleLevel: %s", tostring(BattleTableData.BattleLevel))
        end
      end
    end
    if DungeonData.DungeonType == _SP.DataManager.DataEnumTypeConfig.DungeonType.ZombieWave then
      local ZombieWaveSystem = self.DungeonCommonSystem:GetSubModuleOtherSystem("ZombieWave")
      if ZombieWaveSystem and ZombieWaveSystem.ZombieWaveData[TargetDungeonID] then
        local ZWInfo = ZombieWaveSystem.ZombieWaveData[TargetDungeonID]
        _SP.Logger.Log("---- Zombie Wave Data ----")
        _SP.Logger.LogFormat("UnlockState: %s", tostring(ZWInfo.UnlockState))
        _SP.Logger.LogFormat("KillCount: %s", ZWInfo.KillCount and tostring(ZWInfo.KillCount) or "0")
        _SP.Logger.LogFormat("StarAward: %s", ZWInfo.StarAward and tostring(ZWInfo.StarAward) or "0")
        _SP.Logger.LogFormat("UnlockCondition: %s", ZWInfo.UnlockCondition and tostring(ZWInfo.UnlockCondition) or "None")
        if ZWInfo.RewardCondition then
          local ConditionStr = ""
          for level, count in pairs(ZWInfo.RewardCondition) do
            ConditionStr = ConditionStr .. string.format("Star%d:Kill%s ", level, count)
          end
          _SP.Logger.LogFormat("RewardCondition: %s", ConditionStr)
        end
      end
    end
    if DungeonData.DungeonType == _SP.DataManager.DataEnumTypeConfig.DungeonType.WorldBoss or DungeonData.DungeonType == _SP.DataManager.DataEnumTypeConfig.DungeonType.WorldLevelBoss or DungeonData.DungeonType == _SP.DataManager.DataEnumTypeConfig.DungeonType.WorldRepeatableDungeons then
      local WorldBossSystem = self.DungeonCommonSystem:GetSubModuleOtherSystem("WorldBoss")
      if WorldBossSystem and WorldBossSystem.WorldDungeonList[DungeonData.DungeonGroup] then
        local WDInfo = WorldBossSystem.WorldDungeonList[DungeonData.DungeonGroup]
        _SP.Logger.Log("---- World Dungeon Group Data ----")
        local StateText = "Unknown"
        if 0 == WDInfo.State then
          StateText = "Inactive"
        elseif 1 == WDInfo.State then
          StateText = "Activated Not Unlocked"
        elseif 2 == WDInfo.State then
          StateText = "Unlocked"
        end
        _SP.Logger.LogFormat("GroupID: %s", tostring(WDInfo.ID))
        _SP.Logger.LogFormat("State: %s (%s)", StateText, tostring(WDInfo.State))
        _SP.Logger.LogFormat("PendingReward: %s", tostring(WDInfo.bPendingAward))
        _SP.Logger.LogFormat("AwardDungeonID: %s", WDInfo.AwardDungeonID and tostring(WDInfo.AwardDungeonID) or "None")
        _SP.Logger.LogFormat("AwardExpireTime: %s", WDInfo.AwardExpireTime and tostring(WDInfo.AwardExpireTime) or "None")
      end
    end
  else
    _SP.Logger.LogFormat("DungeonID %s not found in DataStore", tostring(TargetDungeonID))
  end
  _SP.Logger.Log("===========================================")
  _SP.Logger.Log("======== DUNGEON INFO END =================")
  _SP.Logger.Log("===========================================")
end

return RepeatableDungeonDebugger
