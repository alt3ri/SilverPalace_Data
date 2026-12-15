local SM_Common_RepeatableDungeonSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_RepeatableDungeonSystem.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_RepeatableDungeonSystem/SMC_Common_RepeatableDungeonSystem"):New()
SM_Common_RepeatableDungeonSystem.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_RepeatableDungeonSystem/SL_Common_RepeatableDungeonSystem"):New()

function SM_Common_RepeatableDungeonSystem:OnInitialize(MainModuleConfig)
  self.MapUIModule = self:GetOtherSubModule("MapUISubModule")
  if self.MapUIModule ~= nil then
    self.BigMapOpenCheckBindInfoList = self.MapUIModule:RegisterOpenBigMapCheck({
      _SP.DataManager.DataEnumTypeConfig.MapTagType.ResourceDungeons,
      _SP.DataManager.DataEnumTypeConfig.MapTagType.WeekDungeons
    }, self, self.OnCheckBigMapDungeonUnlock)
  end
end

function SM_Common_RepeatableDungeonSystem:OnUnInitialize()
  if self.BigMapOpenCheckBindInfoList ~= nil then
    self.MapUIModule:UnRegisterOpenBigMapCheck(self.BigMapOpenCheckBindInfoList)
    self.BigMapOpenCheckBindInfoList = nil
  end
end

function SM_Common_RepeatableDungeonSystem:OnCheckBigMapDungeonUnlock(TagType, TagID, Context)
  local FunctionalNPCModule = self:GetOtherSubModule("FunctionalNPCModule")
  local GroupID = FunctionalNPCModule:GetWorldDungeonGroupIDByDungeonNPCID(TagID)
  if nil == GroupID or 0 == GroupID then
    _SP.Logger.LogError("SM_Common_RepeatableDungeonSystem:OnCheckBigMapDungeonUnlock failed to get GroupID, NPCID: %s, GroupID: %s", tostring(TagID), tostring(GroupID))
    Context.ValidMap.WorldDungeonActive = false
    return
  end
  Context.ValidMap.WorldDungeonActive = self:IsWorldDungeonActive(GroupID) or self:IsWorldDungeonUnlock(GroupID) or false
end

function SM_Common_RepeatableDungeonSystem:GetCurrentDungeonID()
  return self:GetDungeonSystemCommon():GetCurrentDungeonID()
end

function SM_Common_RepeatableDungeonSystem:GetDungeonBattleID(DungeonID)
  return self:GetDungeonSystemCommon():GetDungeonBattleID(DungeonID)
end

function SM_Common_RepeatableDungeonSystem:GetDungeonData(DungeonID)
  return self:GetDungeonSystemCommon():GetDungeonData(DungeonID)
end

function SM_Common_RepeatableDungeonSystem:GetDungeonTypeInstData(DungeonTypeID)
  return self:GetDungeonSystemCommon():GetDungeonTypeInstData(DungeonTypeID)
end

function SM_Common_RepeatableDungeonSystem:GetDungeonTabIDByGroupID(DungeonGroupID)
  return self:GetDungeonSystemCommon().Util:GetDungeonTabIDByGroupID(DungeonGroupID)
end

function SM_Common_RepeatableDungeonSystem:GetDungeonTypeInstDataByGroupID(DungeonGroupID)
  return self:GetDungeonSystemCommon().Util:GetDungeonTypeInstDataByGroupID(DungeonGroupID)
end

function SM_Common_RepeatableDungeonSystem:IsDungeonGroupUnlock(DungeonGroupID)
  return self:GetDungeonSystemCommon().Comp_RepeatableDungeon_SystemParamCheck:IsDungeonGroupUnLock(DungeonGroupID)
end

function SM_Common_RepeatableDungeonSystem:OnInteractingFunctionalNPC(DungeonID)
  return self:GetDungeonSystemCommon():OnInteractingFunctionalNPC(DungeonID)
end

function SM_Common_RepeatableDungeonSystem:CheckEnterDungeonCondition(DungeonID, bAutoEnter, bTrackResult, DropID, LuaObject, ConfirmCallback, ContinuousTimes)
  self:GetDungeonSystemCommon().Util:CheckEnterDungeonCondition(DungeonID, bAutoEnter, bTrackResult, DropID, LuaObject, ConfirmCallback, ContinuousTimes)
end

function SM_Common_RepeatableDungeonSystem:IsDungeonBattleFinish()
  return self:GetDungeonSystemCommon().DungeonBattleFinished == true
end

function SM_Common_RepeatableDungeonSystem:OpenWorldDungeonSelectUI(DungeonGroupID)
  return self:GetDungeonSystemWorldBoss():OpenWorldDungeonSelectUI(DungeonGroupID)
end

function SM_Common_RepeatableDungeonSystem:OpenWorldDungeonRewardUI(DungeonID, LuaObject, Callback)
  return self:GetDungeonSystemWorldBoss():OpenWorldDungeonRewardUI(DungeonID, LuaObject, Callback)
end

function SM_Common_RepeatableDungeonSystem:GetActiveWorldDungeonGroup()
  return self:GetDungeonSystemWorldBoss():GetActiveWorldDungeonGroup()
end

function SM_Common_RepeatableDungeonSystem:GetUnlockedWorldDungeonGroup()
  return self:GetDungeonSystemWorldBoss():GetUnlockedWorldDungeonGroup()
end

function SM_Common_RepeatableDungeonSystem:GetWorldDungeonInfo(DungeonGroupID)
  return self:GetDungeonSystemWorldBoss():GetWorldDungeonInfo(DungeonGroupID)
end

function SM_Common_RepeatableDungeonSystem:IsWorldDungeonUnlock(DungeonGroupID)
  return self:GetDungeonSystemWorldBoss():IsWorldDungeonUnlock(DungeonGroupID)
end

function SM_Common_RepeatableDungeonSystem:IsWorldDungeonActive(DungeonGroupID)
  return self:GetDungeonSystemWorldBoss():IsWorldDungeonActive(DungeonGroupID)
end

function SM_Common_RepeatableDungeonSystem:RegisterWorldDungeonUnlock(LuaObject, Callback, ...)
  return self:GetDungeonSystemWorldBoss().OnWorldDungeonUnlockDelegate:Register(LuaObject, Callback, ...)
end

function SM_Common_RepeatableDungeonSystem:UnregisterWorldDungeonUnlock(BindID)
  return self:GetDungeonSystemWorldBoss().OnWorldDungeonUnlockDelegate:UnRegister(BindID)
end

function SM_Common_RepeatableDungeonSystem:RegisterWorldDungeonActivate(LuaObject, Callback, ...)
  return self:GetDungeonSystemWorldBoss().OnWorldDungeonActivateDelegate:Register(LuaObject, Callback, ...)
end

function SM_Common_RepeatableDungeonSystem:UnregisterWorldDungeonActivate(BindID)
  self:GetDungeonSystemWorldBoss().OnWorldDungeonActivateDelegate:UnRegister(BindID)
end

function SM_Common_RepeatableDungeonSystem:ReqUnlockWorldDungeonGroup(DungeonGroupID)
  return self:GetDungeonSystemWorldBoss():ReqUnlockWorldDungeonGroup(DungeonGroupID)
end

function SM_Common_RepeatableDungeonSystem:GetPendingRewardWorldDungeon()
  return self:GetDungeonSystemWorldBoss():GetPendingRewardWorldDungeon()
end

function SM_Common_RepeatableDungeonSystem:AddWorldDungeonExpireTick(DungeonID)
  return self:GetDungeonSystemWorldBoss():AddWorldDungeonExpireTick(DungeonID)
end

function SM_Common_RepeatableDungeonSystem:RegisterWorldDungeonRewardExpire(LuaObject, Callback, ...)
  return self:GetDungeonSystemWorldBoss().OnWorldDungeonRewardExpireDelegate:Register(LuaObject, Callback, ...)
end

function SM_Common_RepeatableDungeonSystem:UnregisterWorldDungeonRewardExpire(BindID)
  self:GetDungeonSystemWorldBoss().OnWorldDungeonRewardExpireDelegate:UnRegister(BindID)
end

function SM_Common_RepeatableDungeonSystem:ReqWorldDungeonReward(DungeonID, Method)
  self:GetDungeonSystemWorldBoss():ReqWorldDungeonReward(DungeonID, Method)
end

function SM_Common_RepeatableDungeonSystem:CloseWorldDungeonUI()
  self:GetDungeonSystemWorldBoss():CloseCurrentWidget()
end

function SM_Common_RepeatableDungeonSystem:GetZombieWaveList()
  return self:GetDungeonSystemZombieWave():GetZombieWaveList()
end

function SM_Common_RepeatableDungeonSystem:GetZombieWaveInfo(DungeonID)
  return self:GetDungeonSystemZombieWave():GetZombieWaveInfo(DungeonID)
end

function SM_Common_RepeatableDungeonSystem:SetZombieWaveKillCount(KillCount)
  return self:GetDungeonSystemZombieWave():UpdateZombieWaveBattleData(KillCount)
end

function SM_Common_RepeatableDungeonSystem:GetZombieWaveKillCountAndStarAward(DungeonID)
  return self:GetDungeonSystemZombieWave():GetZombieWaveKillCountAndStarAward(DungeonID)
end

function SM_Common_RepeatableDungeonSystem:RegisterZombieWaveKillCountChange(LuaObject, Callback, ...)
  return self:GetDungeonSystemZombieWave().OnZombieWaveKillCountChangeDelegate:Register(LuaObject, Callback, ...)
end

function SM_Common_RepeatableDungeonSystem:UnregisterZombieWaveKillCountChange(BindID)
  return self:GetDungeonSystemZombieWave().OnZombieWaveKillCountChangeDelegate:UnRegister(BindID)
end

function SM_Common_RepeatableDungeonSystem:RegisterZombieWaveUnlockStateChange(LuaObject, Callback, ...)
  return self:GetDungeonSystemZombieWave().OnZombieWaveUnlockStateChangeDelegate:Register(LuaObject, Callback, ...)
end

function SM_Common_RepeatableDungeonSystem:UnregisterZombieWaveUnlockStateChange(BindID)
  self:GetDungeonSystemZombieWave().OnZombieWaveUnlockStateChangeDelegate:UnRegister(BindID)
end

function SM_Common_RepeatableDungeonSystem:OpenDungeonTeamUI(DungeonID)
  self:GetDungeonSystemDungeon():OpenDungeonTeamUI(DungeonID)
end

function SM_Common_RepeatableDungeonSystem:IsDungeonFirstPass(DungeonID)
  return self:GetDungeonSystemCommon():IsDungeonFirstPass(DungeonID)
end

function SM_Common_RepeatableDungeonSystem:RegisterDungeonBattleStart(LuaObject, Callback, ...)
  return self:GetDungeonSystemCommon().OnDungeonBattleStartDelegate:Register(LuaObject, Callback, ...)
end

function SM_Common_RepeatableDungeonSystem:UnregisterDungeonBattleStart(BindID)
  self:GetDungeonSystemCommon().OnDungeonBattleStartDelegate:UnRegister(BindID)
end

function SM_Common_RepeatableDungeonSystem:RegisterDungeonBattleEnd(LuaObject, Callback, ...)
  return self:GetDungeonSystemCommon().OnDungeonBattleEndDelegate:Register(LuaObject, Callback, ...)
end

function SM_Common_RepeatableDungeonSystem:UnregisterDungeonBattleEnd(BindID)
  self:GetDungeonSystemCommon().OnDungeonBattleEndDelegate:UnRegister(BindID)
end

function SM_Common_RepeatableDungeonSystem:RegisterDungeonFinish(LuaObject, Callback, ...)
  return self:GetDungeonSystemCommon().OnDungeonFinishDelegate:Register(LuaObject, Callback, ...)
end

function SM_Common_RepeatableDungeonSystem:UnregisterDungeonFinish(BindID)
  self:GetDungeonSystemCommon().OnDungeonFinishDelegate:UnRegister(BindID)
end

function SM_Common_RepeatableDungeonSystem:ReqEnterDungeon(DungeonID, DropID, ContinuousTimes)
  return self:GetDungeonSystemCommon():ReqEnterDungeon(DungeonID, DropID, ContinuousTimes)
end

function SM_Common_RepeatableDungeonSystem:GetMaxContinuousTimes(DungeonID)
  return self:GetDungeonSystemCommon().Util:GetMaxContinuousTimes(DungeonID)
end

function SM_Common_RepeatableDungeonSystem:ShowDungeonRewardConfirmUI(DungeonID, LuaObject, Callback)
  return self:GetDungeonSystemCommon():ShowDungeonRewardConfirmUI(DungeonID, LuaObject, Callback)
end

function SM_Common_RepeatableDungeonSystem:SetCurrentDungeonSystem(SystemName, Param)
  return self:GetDungeonSystemCommon():SetCurrentDungeonSystem(SystemName, Param)
end

function SM_Common_RepeatableDungeonSystem:ClearCurrentDungeonSystem()
  return self:GetDungeonSystemCommon():ClearCurrentDungeonSystem()
end

function SM_Common_RepeatableDungeonSystem:SyncDungeonDrop(DungeonID, DropID, ContinuousTimes)
  return self:GetDungeonSystemCommon():SyncDungeonDrop(DungeonID, DropID, ContinuousTimes)
end

function SM_Common_RepeatableDungeonSystem:GetDungeonSystemCommon()
  return self:GetSubModuleSystem("Common")
end

function SM_Common_RepeatableDungeonSystem:GetDungeonSystemDungeon()
  return self:GetSubModuleSystem("Dungeon")
end

function SM_Common_RepeatableDungeonSystem:GetDungeonSystemWorldBoss()
  return self:GetSubModuleSystem("WorldBoss")
end

function SM_Common_RepeatableDungeonSystem:GetDungeonSystemZombieWave()
  return self:GetSubModuleSystem("ZombieWave")
end

return SM_Common_RepeatableDungeonSystem
