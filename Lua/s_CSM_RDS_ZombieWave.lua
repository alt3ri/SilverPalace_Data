local s_CSM_RDS_ZombieWave = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_RDS_ZombieWave:OnConstruct()
  self.DungeonCommonSystem = self:GetSubModuleOtherSystem("Common")
  self.OnZombieWaveUnlockStateChangeDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnZombieWaveKillCountChangeDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnHordeDataNtfHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_HORDE_DATA_NTF.cmd, self, self.OnZombieWaveDataNtf)
  self.ZombieWaveData = {}
end

function s_CSM_RDS_ZombieWave:OnInitialize()
  if _SP.ModuleManager.CurrentModuleType == _SP.CommonDefine.ModuleType.Dungeon then
    _SP.Logger.Log("[RepeatableDungeonSystem] s_CSM_RDS_ZombieWave:OnInitialize skip")
    return
  end
  self.DungeonGameplayModule = self:GetOtherSubModule("WorldDungeonGameplayModule")
  if self.DungeonGameplayModule then
    self.OnZombieWaveDungeonStartHandle = self.DungeonGameplayModule:RegisterOnZombieWaveDungeonStart(self, self.OnZombieWaveDungeonStart)
    self.OnZombieWaveDungeonEndHandle = self.DungeonGameplayModule:RegisterOnZombieWaveDungeonEnd(self, self.OnZombieWaveDungeonEnd)
    self.OnZombieWaveDungeonExitHandle = self.DungeonGameplayModule:RegisterOnZombieWaveDungeonExit(self, self.OnZombieWaveDungeonExit)
  end
  self:InitDataTable()
  self:InitZombieWaveUnlockState()
end

function s_CSM_RDS_ZombieWave:OnUnInitialize()
  self.ZombieWaveData = nil
  self.UnlockConditionMap = nil
  if self.DungeonGameplayModule then
    self.DungeonGameplayModule:UnregisterOnZombieWaveDungeonStart(self.OnZombieWaveDungeonStartHandle)
    self.DungeonGameplayModule:UnregisterOnZombieWaveDungeonEnd(self.OnZombieWaveDungeonEndHandle)
    self.DungeonGameplayModule:UnregisterOnZombieWaveDungeonExit(self.OnZombieWaveDungeonExitHandle)
  end
  local GlobalEventModule = self:GetOtherSubModule("GlobalEvent")
  if GlobalEventModule then
    GlobalEventModule:UnregisterUnlockConditionChange(self.UnlockConditionChangeHandle)
  end
  _SP.NetWork:UnRegisterNetHandler(self.OnHordeDataNtfHandle)
end

function s_CSM_RDS_ZombieWave:InitDataTable()
  local RepeatableDungeonsTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_RepeatableDungeonsTable)
  for _, v in pairs(RepeatableDungeonsTable or {}) do
    local DungeonData = self.DungeonCommonSystem:GetDungeonData(v.ID)
    if DungeonData and DungeonData.DungeonType == _SP.DataManager.DataEnumTypeConfig.DungeonType.ZombieWave then
      self.ZombieWaveData[v.ID] = self.ZombieWaveData[v.ID] or {}
      self.ZombieWaveData[v.ID].ID = v.ID
      self.ZombieWaveData[v.ID].UnlockCondition = v.UnlockCondition
      self.ZombieWaveData[v.ID].RewardCondition = self:GetRewardCondition(v.ID)
    end
  end
end

function s_CSM_RDS_ZombieWave:GetRewardCondition(RewardID)
  local HordeTable = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HordeTable, RewardID)
  local Result = {}
  if not HordeTable then
    return Result
  end
  for Level, Count in ipairs(HordeTable.KillConditon) do
    Result[Level] = Count
  end
  return Result
end

function s_CSM_RDS_ZombieWave:InitZombieWaveUnlockState()
  self.UnlockConditionMap = {}
  if not _SP.NetWork:IsNetMode() then
    return
  end
  local GlobalEventModule = self:GetOtherSubModule("GlobalEvent")
  if not GlobalEventModule then
    _SP.Logger.LogWarn("[RepeatableDungeonSystem] s_CSM_RDS_ZombieWave:InitZombieWaveUnlockState: Invalid GlobalEventModule")
    return
  end
  for _, v in pairs(self.ZombieWaveData) do
    if v.UnlockCondition then
      local TempState = GlobalEventModule:IsUnlockConditionReached(v.UnlockCondition)
      self.UnlockConditionMap[v.UnlockCondition] = {
        DungeonID = v.ID,
        UnlockState = TempState
      }
      self.ZombieWaveData[v.ID].UnlockState = TempState
    else
      self.ZombieWaveData[v.ID].UnlockState = true
    end
  end
  self.UnlockConditionChangeHandle = GlobalEventModule:RegisterUnlockConditionChange(self, self.OnZombieWaveUnlockStateChange)
end

function s_CSM_RDS_ZombieWave:OnZombieWaveUnlockStateChange(UnlockConditionID, NewState)
  local MappedInfo = self.UnlockConditionMap[UnlockConditionID]
  if MappedInfo and MappedInfo.UnlockState ~= NewState and MappedInfo.ID then
    self.UnlockConditionMap[UnlockConditionID].UnlockState = NewState
    self.ZombieWaveData[tonumber(MappedInfo.ID)].UnlockState = NewState
    self.OnZombieWaveUnlockStateChangeDelegate:Broadcast(tonumber(MappedInfo.DungeonID), NewState)
  end
end

function s_CSM_RDS_ZombieWave:GetZombieWaveList()
  local Ret = {}
  for _, v in pairs(self.ZombieWaveData) do
    if v.UnlockState == true then
      table.insert(Ret, tonumber(v.ID))
    end
  end
  return Ret
end

function s_CSM_RDS_ZombieWave:GetZombieWaveInfo(DungeonID)
  if not self.ZombieWaveData[DungeonID] then
    _SP.Logger.LogWarn("[RepeatableDungeonSystem] s_CSM_RDS_ZombieWave:GetZombieWaveConfig: ZombieWaveConfig is nil", DungeonID)
    return {}
  end
  return self.ZombieWaveData[DungeonID]
end

function s_CSM_RDS_ZombieWave:GetZombieWaveKillCountAndStarAward(DungeonID)
  if self.ZombieWaveData[DungeonID] ~= nil then
    return self.ZombieWaveData[DungeonID].KillCount or 0, self.ZombieWaveData[DungeonID].StarAward or 0
  end
  return 0, 0
end

function s_CSM_RDS_ZombieWave:OnZombieWaveDataNtf(MsgInfo)
  self:UpdateZombieWaveData({MsgInfo})
end

function s_CSM_RDS_ZombieWave:UpdateZombieWaveData(ZombieWaveData)
  if nil == ZombieWaveData then
    _SP.Logger.LogWarn("[RepeatableDungeonSystem] s_CSM_RDS_ZombieWave:UpdateZombieWaveData: ZombieWaveData is nil")
    return
  end
  for _, v in pairs(ZombieWaveData) do
    self.ZombieWaveData[v.id] = self.ZombieWaveData[v.id] or {}
    self.ZombieWaveData[v.id].KillCount = v.kill_count
    self.ZombieWaveData[v.id].StarAward = v.star_award
    _SP.Logger.Log("[RepeatableDungeonSystem] s_CSM_RDS_ZombieWave:UpdateZombieWaveData id", v.id, "kill_count", v.kill_count, "star_award", v.star_award)
  end
end

function s_CSM_RDS_ZombieWave:UpdateZombieWaveBattleData(KillCount)
  _SP.Logger.Log("[RepeatableDungeonSystem] s_CSM_RDS_ZombieWave:UpdateZombieWaveData")
  local DungeonID = self.DungeonCommonSystem:GetCurrentDungeonID()
  if not self.ZombieWaveData[DungeonID] then
    _SP.Logger.LogError("[RepeatableDungeonSystem] s_CSM_RDS_ZombieWave:UpdateZombieWaveData: ZombieWaveConfig is invalid", DungeonID)
    return
  end
  local WaveConfig = self.ZombieWaveData[DungeonID]
  local StarAward = 0
  local LenRewardCondition = #WaveConfig.RewardCondition
  for i = 1, LenRewardCondition do
    if KillCount >= WaveConfig.RewardCondition[i] then
      StarAward = i
    else
      break
    end
  end
  _SP.Logger.Log("[RepeatableDungeonSystem] s_CSM_RDS_ZombieWave:UpdateZombieWaveBattleData", DungeonID, KillCount, StarAward)
  self.OnZombieWaveKillCountChangeDelegate:Broadcast(DungeonID, KillCount, StarAward)
end

function s_CSM_RDS_ZombieWave:OnReceiveEvent(EventName, Param)
  _SP.Logger.LogFormat("[RepeatableDungeonSystem] s_CSM_RDS_ZombieWave:OnReceiveEvent, EventName = %s", tostring(EventName))
  if "EnterDungeon" == EventName then
    self:EnterZombieWaveDungeon(Param.DungeonID)
  elseif "CanEnter" == EventName then
    return self.DungeonCommonSystem.CurrentDungeonID == nil
  end
end

function s_CSM_RDS_ZombieWave:EnterZombieWaveDungeon(DungeonID)
  if self.DungeonCommonSystem.ZombieWaveReadyUIHandle then
    self.DungeonCommonSystem.ZombieWaveReadyUIHandle:OnSystemExit()
    self.DungeonCommonSystem.ZombieWaveReadyUIHandle = nil
  end
  if self.DungeonGameplayModule then
    local BattleID = self.DungeonCommonSystem:GetDungeonBattleID(DungeonID)
    if BattleID then
      self.DungeonCommonSystem:SetCurrentDungeonID(DungeonID)
      local DungeonBattleInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsBattleTable, BattleID)
      self.DungeonGameplayModule:StartZombieWaveDungeonBattle(DungeonID, DungeonBattleInfo)
      _SP.Logger.LogFormat("[RepeatableDungeonSystem] s_CSM_RDS_ZombieWave:EnterZombieWaveDungeon BattleID=%q", BattleID)
    end
  else
    _SP.Logger:LogError("[RepeatableDungeonSystem] s_CSM_RDS_ZombieWave:EnterZombieWaveDungeon, DungeonGameplayModule not exist")
  end
end

function s_CSM_RDS_ZombieWave:OnZombieWaveDungeonStart(DungeonID)
  if not self.SwitcherHandle then
    _SP.Logger.Log("[RepeatableDungeonSystem] s_CSM_RDS_ZombieWave:OnZombieWaveDungeonStart")
    self.SwitcherHandle = _SP.SystemFunctionController:SwitchBackgroundGroup("MainHUD_ZombieWave", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic, "active_reason", {DungeonID})
    local BattleID = self.DungeonCommonSystem:GetDungeonBattleID()
    self.DungeonCommonSystem:BroadcastDungeonBattleStart(BattleID)
  else
    _SP.Logger.Log("[RepeatableDungeonSystem] s_CSM_RDS_ZombieWave:OnZombieWaveDungeonStart SwitcherHandle MainHUD_ZombieWave already exist")
  end
end

function s_CSM_RDS_ZombieWave:OnZombieWaveDungeonEnd(DungeonID, Result)
  _SP.Logger.Log("[RepeatableDungeonSystem] s_CSM_RDS_ZombieWave:OnZombieWaveDungeonEnd")
  self.DungeonCommonSystem:BroadcastDungeonBattleEnd()
  if Result == _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_SUCCESS then
    self.DungeonCommonSystem:BroadcastDungeonFinish(true)
  else
    self.DungeonCommonSystem:BroadcastDungeonFinish(false)
  end
  self.DungeonCommonSystem:ClearCurrentDungeonSystem()
  self:TryCloseDungeonHUD()
end

function s_CSM_RDS_ZombieWave:OnZombieWaveDungeonExit(DungeonID, Result)
  _SP.Logger.Log("[RepeatableDungeonSystem] s_CSM_RDS_ZombieWave:OnZombieWaveDungeonExit")
  self.DungeonCommonSystem:ClearCurrentDungeonSystem()
  self:TryCloseDungeonHUD()
end

function s_CSM_RDS_ZombieWave:TryCloseDungeonHUD()
  if self.SwitcherHandle then
    if self.SwitcherHandle:OnSystemExit() then
      _SP.Logger.Log("[RepeatableDungeonSystem] s_CSM_RDS_ZombieWave:OnZombieWaveDungeonEnd SwitcherHandle OnSystemExit success")
      self.SwitcherHandle = nil
    else
      _SP.Logger.Log("[RepeatableDungeonSystem] s_CSM_RDS_ZombieWave:OnZombieWaveDungeonEnd SwitcherHandle OnSystemExit failed")
    end
  end
end

return s_CSM_RDS_ZombieWave
