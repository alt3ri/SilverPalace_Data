local s_CSM_WDG_WorldBossGameplaySystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_WDG_WorldBossGameplaySystem:OnConstruct()
  _SP.Logger.Log(string.format("s_CSM_WDG_WorldBossGameplaySystem:OnConstruct"))
  self.OnDungeonStart = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnDungeonEnd = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnWorldBossDungeonTimeOut = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.RepeatableDungeonTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_RepeatableDungeonsTable)
  self.RepeatableDungeonBattleTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsBattleTable)
end

function s_CSM_WDG_WorldBossGameplaySystem:OnInitialize()
end

function s_CSM_WDG_WorldBossGameplaySystem:OnUnInitialize()
  if self.WorldBattleResultHandle ~= nil and _SP.ModuleManager:GetSubModule("WorldEnemyEncounter") then
    _SP.ModuleManager:GetSubModule("WorldEnemyEncounter"):UnRegisterOnWorldBattleFinished(self.WorldBattleResultHandle)
    self.WorldBattleResultHandle = nil
  end
  if nil ~= self.OnDungeonFinishRspHandle then
    _SP.NetWork:UnRegisterNetHandler(self.OnDungeonFinishRspHandle)
    self.OnDungeonFinishRspHandle = nil
  end
end

function s_CSM_WDG_WorldBossGameplaySystem:StartWorldBossDungeonBattle(DungeonID, DungeonBattleInfo)
  _SP.Logger.Log(string.format("s_CSM_WDG_WorldBossGameplaySystem:StartWorldBossDungeonBattle, DungeonID = %d", DungeonID))
  self.CurrentDungeonID = DungeonID
  self.CurrentDungeonBattleData = DungeonBattleInfo
  local WorldEnemyEncounterModule = _SP.ModuleManager:GetSubModule("WorldEnemyEncounter")
  if WorldEnemyEncounterModule then
    local BattleOverrideParam = {
      BattleAreaID = self.CurrentDungeonBattleData.BattleAreaID
    }
    if WorldEnemyEncounterModule:TryStartBattle_WorldBoss(BattleOverrideParam, self.CurrentDungeonBattleData.LimitTime) then
      self.OnDungeonFinishRspHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_DUNGEONS_FINISH.cmd, self, self.OnDungeonFinishRsp)
      self.OnBattleStateChangeHandle = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnBattleStateChange)
      self.WorldBattleResultHandle = WorldEnemyEncounterModule:RegisterOnWorldBattleFinished(self, self.FinishDungeonBattle)
      _SP.Logger.Log(string.format("s_CSM_WDG_WorldBossGameplaySystem:StartWorldBossDungeonBattle, Successfully started World Boss battle for DungeonID = %d", DungeonID))
    else
      _SP.Logger.LogWarn(string.format("s_CSM_WDG_WorldBossGameplaySystem:StartWorldBossDungeonBattle, Failed to start World Boss battle for DungeonID = %d", DungeonID))
      return false
    end
  else
    _SP.Logger.LogWarn("s_CSM_WDG_WorldBossGameplaySystem:StartWorldBossDungeonBattle, WorldEnemyEncounterModule is nil")
    return false
  end
  return true
end

function s_CSM_WDG_WorldBossGameplaySystem:OnBattleStateChange(FromWorldState, ToWorldState)
  if ToWorldState.EWS == UE.EWorldState.EWS_Fight then
    self.OnDungeonStart:Broadcast(self.CurrentDungeonID)
  end
end

function s_CSM_WDG_WorldBossGameplaySystem:OnBattleLimitTimeEnd(BattleTimeSpan)
  self.OnWorldBossDungeonTimeOut:Broadcast()
end

function s_CSM_WDG_WorldBossGameplaySystem:OnDungeonFinishRsp(MsgInfo)
  if MsgInfo and MsgInfo.result then
    local UIParamTable = {
      DungeonID = self.CurrentDungeonID,
      Result = MsgInfo.result,
      ContinuousTimes = MsgInfo.continuous_times
    }
    if 0 == MsgInfo.result then
      _SP.Logger.Log("s_CSM_WDG_WorldBossGameplaySystem:OnDungeonFinishRsp, Dungeon finished successfully")
      UIParamTable.Victory = true
      UIParamTable.RewardList = _SP.CopyTable(MsgInfo.reward_list, {})
    elseif MsgInfo.result == _SP.MsgEnum.EnmTextCode.ENM_TEXT_DUNGEONS_COUNT_MAX then
      _SP.Logger.LogError("s_CSM_WDG_WorldBossGameplaySystem:OnDungeonFinishRsp, Dungeon count reached maximum")
      UIParamTable.Victory = true
    elseif MsgInfo.result == _SP.MsgEnum.EnmTextCode.ENM_TEXT_STAMINA_NOT_ENOUGH then
      _SP.Logger.LogError("s_CSM_WDG_WorldBossGameplaySystem:OnDungeonFinishRsp, Stamina not enough")
      UIParamTable.Victory = true
    elseif MsgInfo.result == _SP.MsgEnum.EnmTextCode.ENM_TEXT_DUNGEONS_FAIL then
      _SP.Logger.LogError("s_CSM_WDG_WorldBossGameplaySystem:OnDungeonFinishRsp, Dungeon failed")
    else
      _SP.Logger.LogError("s_CSM_WDG_WorldBossGameplaySystem:OnDungeonFinishRsp, Error code: %s", _SP.NetWork:GetErrorMessage(MsgInfo.result))
    end
    if UIParamTable.Victory ~= nil then
      local DungeonUIDispatcherModule = _SP.ModuleManager:GetSubModule("DungeonUIDispatcher")
      if DungeonUIDispatcherModule then
        DungeonUIDispatcherModule:DispatchEvent(DungeonUIDispatcherModule.EventEnum.ShowDungeonSettlementUI, UIParamTable)
      else
        _SP.Logger.LogError("s_CSM_WDG_WorldBossGameplaySystem:OnDungeonFinishRsp, DungeonUIDispatcherModule is nil")
      end
    end
    if nil ~= self.OnDungeonFinishRspHandle then
      _SP.NetWork:UnRegisterNetHandler(self.OnDungeonFinishRspHandle)
      self.OnDungeonFinishRspHandle = nil
    end
  end
end

function s_CSM_WDG_WorldBossGameplaySystem:FinishDungeonBattle(BattleType, Result)
  if self.OnBattleStateChangeHandle ~= nil then
    _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.OnBattleStateChangeHandle)
    self.OnBattleStateChangeHandle = nil
  end
  if nil ~= self.WorldBattleResultHandle then
    _SP.ModuleManager:GetSubModule("WorldEnemyEncounter"):UnRegisterOnWorldBattleFinished(self.WorldBattleResultHandle)
    self.WorldBattleResultHandle = nil
  end
  local SettlementBody = {
    dungeons_id = self.CurrentDungeonID,
    victory = Result == _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_SUCCESS and true or false,
    leave = false
  }
  if _SP.NetWork:IsNetMode() and SettlementBody then
    _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_DUNGEONS_FINISH, SettlementBody, false)
  end
  self.OnDungeonEnd:Broadcast(self.CurrentDungeonID, Result)
  self.CurrentDungeonID = nil
  self.CurrentDungeonBattleData = nil
end

function s_CSM_WDG_WorldBossGameplaySystem:ExitCurrentWorldBossDungeon()
  if self.CurrentDungeonID == nil then
    return
  end
  _SP.Logger.Log(string.format("s_CSM_WDG_WorldBossGameplaySystem:ExitCurrentWorldBossDungeon, CurrentDungeonID=%s", tostring(self.CurrentDungeonID)))
  self:OnBattleLimitTimeEnd()
end

function s_CSM_WDG_WorldBossGameplaySystem:GetCurrentBattleTimeSpan()
  if self.BattleFieldModule ~= nil then
    return 0
  end
  return nil
end

function s_CSM_WDG_WorldBossGameplaySystem:GetDungeonCurrentBattleTimerData()
  local CurrentTimeSpan = self:GetCurrentBattleTimeSpan()
  if nil ~= CurrentTimeSpan and nil ~= self.CurrentDungeonBattleData then
    return self.CurrentDungeonBattleData.LimitTime, CurrentTimeSpan
  end
  return nil
end

function s_CSM_WDG_WorldBossGameplaySystem:RegisterOnWorldBossDungeonStart(luaobject, callback, ...)
  return self.OnDungeonStart:Register(luaobject, callback, ...)
end

function s_CSM_WDG_WorldBossGameplaySystem:UnregisterOnWorldBossDungeonStart(bindID)
  self.OnDungeonStart:UnRegister(bindID)
end

function s_CSM_WDG_WorldBossGameplaySystem:RegisterOnWorldBossDungeonEnd(luaobject, callback, ...)
  return self.OnDungeonEnd:Register(luaobject, callback, ...)
end

function s_CSM_WDG_WorldBossGameplaySystem:UnregisterOnWorldBossDungeonEnd(bindID)
  self.OnDungeonEnd:UnRegister(bindID)
end

function s_CSM_WDG_WorldBossGameplaySystem:RegisterOnWorldBossTimeOut(luaobject, callback, ...)
  return self.OnWorldBossDungeonTimeOut:Register(luaobject, callback, ...)
end

function s_CSM_WDG_WorldBossGameplaySystem:UnregisterOnWorldBossTimeOut(bindID)
  self.OnWorldBossDungeonTimeOut:UnRegister(bindID)
end

return s_CSM_WDG_WorldBossGameplaySystem
