local s_CSM_WDG_ZombieWaveGameplaySystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local DungeonState = {
  None = 0,
  Init = 1,
  Fighting = 2,
  Settlement = 3,
  Leave = 4
}

function s_CSM_WDG_ZombieWaveGameplaySystem:OnConstruct()
  _SP.Logger.Log(string.format("s_CSM_WDG_ZombieWaveGameplaySystem:OnConstruct"))
  self.LimitTime = 0
  self.CurrentDungeonState = DungeonState.None
  self.CoreTickHandle = nil
  self.DungeonExitTimer = nil
  self.DungeonExitCountDownTime = 60
  self.FinishDungeonBattleResult = 0
  self.OnBattleMonsterDiedHandel = nil
  self.CurrentSkillNumber = 0
  self.OnDungeonFinishRspHandle = nil
  self.BattleFieldSubModule = nil
  self.RepeatableDungeonSystemModule = nil
  self.FinishBattleFieldHandle = nil
  self.BattleFieldAssetLoadHandle = nil
  self.BattleFieldAssetLoadID = nil
  self.bUseLoadingTransition = false
  self.bAnimInEnded = false
  self.bBattleFieldLoaded = false
  self.LoadingTransitionID = nil
  self.OnDungeonStart = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnDungeonEnd = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnDungeonExit = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnZombieWaveDungeonTimeOut = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.bDungeonStartBroadcasted = false
  self.RepeatableDungeonTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_RepeatableDungeonsTable)
  self.RepeatableDungeonBattleTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsBattleTable)
  self.bNetDisconnected = false
  self.PendingFinishBody = nil
  self.PendingSettlementFlushTickHandle = nil
  self.NetHandler_NetDisConnected = nil
  self.bSettlementSettled = false
  self.PendingAfterSettlement = nil
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.NetReconnectingEventID = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.Reconnecting, self, self.OnReconnecting)
  self.NetReconnectAckEventID = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.ReconnectAck, self, self.ReconnectAck)
  self.NetOnEstablishEventID = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.OnEstablish)
  self.NetHandler_NetDisConnected = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.DisConnected, self, self.OnNetworkDisConnected)
end

function s_CSM_WDG_ZombieWaveGameplaySystem:OnInitialize()
  self.CurrentDungeonState = DungeonState.Init
  self.BattleFieldSubModule = self:GetOtherSubModule("BattleFieldModule")
  self.RepeatableDungeonSystemModule = self:GetOtherSubModule("RepeatableDungeonSystem")
end

function s_CSM_WDG_ZombieWaveGameplaySystem:OnUnInitialize()
  self:UnloadBattleFieldAssets()
  self:AbortLoadingTransition("OnUnInitialize")
  self.CurrentDungeonState = DungeonState.None
  self.CurrentSkillNumber = 0
  self.FinishDungeonBattleResult = 0
  self.CachedDungeonFinishMsgInfo = nil
  if nil ~= self.NetReconnectingEventID then
    _SP.NetWork:UnRegisterNetHandler(self.NetReconnectingEventID)
    self.NetReconnectingEventID = nil
  end
  if nil ~= self.NetReconnectAckEventID then
    _SP.NetWork:UnRegisterNetHandler(self.NetReconnectAckEventID)
    self.NetReconnectAckEventID = nil
  end
  if nil ~= self.NetOnEstablishEventID then
    _SP.NetWork:UnRegisterNetHandler(self.NetOnEstablishEventID)
    self.NetOnEstablishEventID = nil
  end
  if nil ~= self.NetHandler_NetDisConnected then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandler_NetDisConnected)
    self.NetHandler_NetDisConnected = nil
  end
  self.PendingFinishBody = nil
  self.bNetDisconnected = false
  self.PendingAfterSettlement = nil
  self.bSettlementSettled = false
  self:CancelDeferredSettlementFlush()
  if nil ~= self.LeaveStateHandle then
    _SP.WorldStateSystem:UnRegisterOnWorldStateLeave(self.LeaveStateHandle)
    self.LeaveStateHandle = nil
  end
  if nil ~= self.OnBattleStateChangeHandle then
    _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.OnBattleStateChangeHandle)
    self.OnBattleStateChangeHandle = nil
  end
  if nil ~= self.OnDungeonFinishRspHandle then
    _SP.NetWork:UnRegisterNetHandler(self.OnDungeonFinishRspHandle)
    self.OnDungeonFinishRspHandle = nil
  end
  if nil ~= self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
  if self.DungeonExitTimer then
    self.DungeonExitTimer:UnBind()
    self.DungeonExitTimer = nil
  end
  if nil ~= self.FinishBattleFieldHandle then
    self.BattleFieldSubModule:UnregisterOnFinishBattleField(self.FinishBattleFieldHandle)
    self.FinishBattleFieldHandle = nil
  end
  local BattleMonsterModule = self:GetOtherSubModule("BattleMonsterSubModule")
  if nil ~= BattleMonsterModule and self.OnBattleMonsterDiedHandel then
    BattleMonsterModule:UnregisterOnBattleMonsterDied(self.OnBattleMonsterDiedHandel)
    self.OnBattleMonsterDiedHandel = nil
  end
end

function s_CSM_WDG_ZombieWaveGameplaySystem:Reset()
  self:UnloadBattleFieldAssets()
  self:AbortLoadingTransition("Reset")
  self.CurrentDungeonState = DungeonState.Init
  self.CurrentSkillNumber = 0
  self.FinishDungeonBattleResult = 0
  self.PendingFinishBody = nil
  self.PendingAfterSettlement = nil
  self.bSettlementSettled = false
  self:CancelDeferredSettlementFlush()
  if nil ~= self.FinishBattleFieldHandle then
    self.BattleFieldSubModule:UnregisterOnFinishBattleField(self.FinishBattleFieldHandle)
    self.FinishBattleFieldHandle = nil
  end
  local BattleMonsterModule = self:GetOtherSubModule("BattleMonsterSubModule")
  if nil ~= BattleMonsterModule and self.OnBattleMonsterDiedHandel then
    BattleMonsterModule:UnregisterOnBattleMonsterDied(self.OnBattleMonsterDiedHandel)
    self.OnBattleMonsterDiedHandel = nil
  end
  if nil ~= self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
  if self.DungeonExitTimer then
    self.DungeonExitTimer:UnBind()
    self.DungeonExitTimer = nil
  end
end

function s_CSM_WDG_ZombieWaveGameplaySystem:OnCoreTick(DeltaTime)
  if self.DungeonExitTimer then
    self.DungeonExitTimer:TickEvent(DeltaTime)
  end
  if (self.CurrentDungeonState == DungeonState.Init or self.CurrentDungeonState == DungeonState.Fighting) and self.BattleFieldSubModule and self.CurrentDungeonBattleData then
    local CurTime = self.BattleFieldSubModule:GetDungeonBattleTime()
    local UILeftTime = self.LimitTime - CurTime
    local DungeonUIDispatcherModule = _SP.ModuleManager:GetSubModule("DungeonUIDispatcher")
    if DungeonUIDispatcherModule and UILeftTime then
      DungeonUIDispatcherModule:DispatchEvent(DungeonUIDispatcherModule.EventEnum.SetDungeonCountDownTime, UILeftTime)
    else
      _SP.Logger.LogError("s_CSM_WDG_ZombieWaveGameplaySystem:OnCoreTick, DungeonUIDispatcherModule is nil")
    end
  end
end

function s_CSM_WDG_ZombieWaveGameplaySystem:NotifyStartTimer()
  _SP.Logger.Log("s_CSM_WDG_ZombieWaveGameplaySystem:NotifyStartTimer")
end

function s_CSM_WDG_ZombieWaveGameplaySystem:IsBattleTimeOut()
  if self.BattleFieldSubModule then
    local CurTime = self.BattleFieldSubModule:GetDungeonBattleTime()
    local UILeftTime = self.LimitTime - CurTime
    return not (UILeftTime > 0)
  end
  return false
end

function s_CSM_WDG_ZombieWaveGameplaySystem:StartZombieWaveDungeonBattle(DungeonID, DungeonBattleInfo)
  if self.CurrentDungeonState ~= DungeonState.Init then
    _SP.Logger.LogWarn(string.format("s_CSM_WDG_ZombieWaveGameplaySystem:StartZombieWaveDungeonBattle, Cannot start new dungeon battle, CurrentDungeonState=%d", self.CurrentDungeonState))
    return
  end
  _SP.Logger.Log(string.format("s_CSM_WDG_ZombieWaveGameplaySystem:StartZombieWaveDungeonBattle, DungeonID = %d", DungeonID))
  local GameplayFightModule = _SP.ModuleManager:GetSubModule("GameplayFightModule")
  if not GameplayFightModule then
    _SP.Logger.LogError("s_CSM_WDG_ZombieWaveGameplaySystem:StartZombieWaveDungeonBattle, GameplayFightModule is nil")
    return
  end
  self.CurrentDungeonState = DungeonState.Fighting
  self.CurrentDungeonID = DungeonID
  self.CurrentDungeonBattleData = DungeonBattleInfo
  self.LimitTime = DungeonBattleInfo.LimitTime
  self.bUseLoadingTransition = true
  self.bAnimInEnded = false
  self.bBattleFieldLoaded = false
  self.LoadingTransitionID = _SP.UIManager:StartTransition(_SP.DataManager.DataEnumTypeConfig.ETransitionWidgetStyle.Bird, nil, "ZombieWaveDungeon:StartZombieWaveDungeonBattle")
  if self.LoadingTransitionID then
    _SP.UIManager:SetTransitionDelegate(self.LoadingTransitionID, self, self.OnTransAnimInEnd, self.OnTransAnimOutEnd)
  end
  _SP.Logger.Log("s_CSM_WDG_ZombieWaveGameplaySystem:StartZombieWaveDungeonBattle StartTransition")
  self.BattleFieldAssetLoadHandle = nil
  self.BattleFieldAssetLoadID = self.CurrentDungeonBattleData.BattleFieldID
  self.BattleFieldAssetLoadHandle = GameplayFightModule:LoadBattleAssets(self.BattleFieldAssetLoadID, self, self.OnBattleFieldLoadFinish, true, nil, "ZombieWaveGameplaySystem", _SP.MsgEnum.EBattleType.ENM_BATTLE_TYPE_HORDE, self.CurrentDungeonID)
  if not self.BattleFieldAssetLoadHandle then
    _SP.Logger.LogError(string.format("s_CSM_WDG_ZombieWaveGameplaySystem:StartZombieWaveDungeonBattle, Failed to load BattleField assets, BattleFieldID=%s", tostring(self.BattleFieldAssetLoadID)))
    self.BattleFieldAssetLoadID = nil
    self:AbortLoadingTransition("StartZombieWaveDungeonBattle_LoadFailed")
    self.CurrentDungeonState = DungeonState.Init
    self.CurrentDungeonID = nil
    self.CurrentDungeonBattleData = nil
    self.LimitTime = 0
  end
end

function s_CSM_WDG_ZombieWaveGameplaySystem:OnBattleFieldLoadFinish(BattleFieldID, AssetLoadHandle)
  _SP.Logger.Log(string.format("s_CSM_WDG_ZombieWaveGameplaySystem:OnBattleFieldLoadFinish, DungeonID=%s, AssetLoadHandle=%s, BattleFieldID=%s", tostring(self.CurrentDungeonID), tostring(AssetLoadHandle), tostring(BattleFieldID)))
  if self.BattleFieldAssetLoadHandle ~= AssetLoadHandle then
    _SP.Logger.LogWarn(string.format("s_CSM_WDG_ZombieWaveGameplaySystem:OnBattleFieldLoadFinish, Ignore expired load callback, CurrentHandle=%s, CallbackHandle=%s", tostring(self.BattleFieldAssetLoadHandle), tostring(AssetLoadHandle)))
    return
  end
  self.bBattleFieldLoaded = true
  if self:StartBattle() then
    self:TryEndLoadingTransition("OnBattleFieldLoadFinish")
  end
end

function s_CSM_WDG_ZombieWaveGameplaySystem:OnTransAnimInEnd()
  self.bAnimInEnded = true
  self:TryEndLoadingTransition("OnTransAnimInEnd")
end

function s_CSM_WDG_ZombieWaveGameplaySystem:OnTransAnimOutEnd()
  self.bUseLoadingTransition = false
  self.bAnimInEnded = false
  self.bBattleFieldLoaded = false
  self.LoadingTransitionID = nil
  _SP.Logger.Log("s_CSM_WDG_ZombieWaveGameplaySystem:OnTransAnimOutEnd EndTransition finished")
end

function s_CSM_WDG_ZombieWaveGameplaySystem:TryEndLoadingTransition(Reason)
  if self.bUseLoadingTransition and self.bAnimInEnded and self.bBattleFieldLoaded and self.LoadingTransitionID then
    _SP.Logger.Log(string.format("s_CSM_WDG_ZombieWaveGameplaySystem:TryEndLoadingTransition EndTransition, Reason=%s", Reason))
    _SP.UIManager:EndTransition(self.LoadingTransitionID, nil, "ZombieWaveDungeon:" .. Reason)
  end
end

function s_CSM_WDG_ZombieWaveGameplaySystem:StartBattle()
  local bSuccessStartBattle = false
  local WorldEnemyEncounterModule = _SP.ModuleManager:GetSubModule("WorldEnemyEncounter")
  if WorldEnemyEncounterModule then
    local BattleProcessPackage = {
      luaObj = self,
      BattleFinishCompleteQuery = function()
        return self.CachedDungeonFinishMsgInfo ~= nil
      end,
      BattleEndExecute = self.OnBattleEnd,
      BattleEndCompleteQuery = function()
        return self.bDungeonExit == true
      end
    }
    local BattleOverrideParam = {
      BattleAreaID = self.CurrentDungeonBattleData.BattleAreaID,
      BattleFieldID = self.CurrentDungeonBattleData.BattleFieldID,
      BattleAssetLoadHandle = self.BattleFieldAssetLoadHandle,
      BattlePlayID = self.CurrentDungeonID,
      GameplayID = self.CurrentDungeonID
    }
    if WorldEnemyEncounterModule:TryStartBattle_Horde(BattleOverrideParam, BattleProcessPackage) then
      bSuccessStartBattle = true
      self.bDungeonExit = false
      self:OnZombieWaveInitialize()
      self.OnBattleStateChangeHandle = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnBattleStateChange)
      if self.WorldBattleResultHandle ~= nil then
        WorldEnemyEncounterModule:UnRegisterOnWorldBattleFinished(self.WorldBattleResultHandle)
        self.WorldBattleResultHandle = nil
      end
      if nil ~= self.OnDungeonFinishRspHandle then
        _SP.NetWork:UnRegisterNetHandler(self.OnDungeonFinishRspHandle)
        self.OnDungeonFinishRspHandle = nil
      end
      self.WorldBattleResultHandle = WorldEnemyEncounterModule:RegisterOnWorldBattleFinished(self, self.OnFinishDungeonBattle)
      self.OnDungeonFinishRspHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_DUNGEONS_FINISH.cmd, self, self.OnDungeonFinishRsp)
      if not self.LeaveStateHandle then
        self.LeaveStateHandle = _SP.WorldStateSystem:RegisterOnWorldStateLeave(self, self.OnPostFightLeave)
      end
      _SP.Logger.Log(string.format("s_CSM_WDG_ZombieWaveGameplaySystem:StartBattle, Successfully started World Boss battle for DungeonID = %d", self.CurrentDungeonID))
    else
      _SP.Logger.LogWarn(string.format("s_CSM_WDG_ZombieWaveGameplaySystem:StartBattle, Failed to start World Boss battle for DungeonID = %d", self.CurrentDungeonID))
    end
  else
    _SP.Logger.LogWarn("s_CSM_WDG_ZombieWaveGameplaySystem:StartBattle, WorldEnemyEncounterModule is nil")
  end
  if not bSuccessStartBattle then
    self:UnloadBattleFieldAssets()
    self:AbortLoadingTransition("StartBattle_Failed")
    self.CurrentDungeonState = DungeonState.Init
    self.CurrentDungeonID = nil
    self.CurrentDungeonBattleData = nil
    self.LimitTime = 0
  end
  return bSuccessStartBattle
end

function s_CSM_WDG_ZombieWaveGameplaySystem:UnloadBattleFieldAssets()
  if self.BattleFieldAssetLoadHandle ~= nil then
    local GameplayFightModule = _SP.ModuleManager:GetSubModule("GameplayFightModule")
    if GameplayFightModule then
      GameplayFightModule:UnloadBattleAssets(self.BattleFieldAssetLoadID, self.BattleFieldAssetLoadHandle)
    end
  end
  self.BattleFieldAssetLoadHandle = nil
  self.BattleFieldAssetLoadID = nil
end

function s_CSM_WDG_ZombieWaveGameplaySystem:AbortLoadingTransition(Reason)
  if self.LoadingTransitionID then
    self.bUseLoadingTransition = true
    self.bAnimInEnded = true
    self.bBattleFieldLoaded = true
    self:TryEndLoadingTransition(Reason)
  else
    self.bUseLoadingTransition = false
    self.bAnimInEnded = false
    self.bBattleFieldLoaded = false
  end
end

function s_CSM_WDG_ZombieWaveGameplaySystem:OnPostFightLeave(fromState, toState)
  _SP.Logger.Log("s_CSM_WDG_ZombieWaveGameplaySystem OnPostFightLeave" .. fromState.EWS .. " to " .. toState.EWS)
  if fromState.EWS == UE.EWorldState.EWS_PostFight then
    _SP.Logger.Log("s_CSM_WDG_ZombieWaveGameplaySystem Call TryDoSettlement")
    self:TryDoSettlement()
    _SP.WorldStateSystem:UnRegisterOnWorldStateLeave(self.LeaveStateHandle)
    self.LeaveStateHandle = nil
  elseif toState.EWS == UE.EWorldState.EWS_Die then
    _SP.Logger.Log("s_CSM_WDG_ZombieWaveGameplaySystem Call TryDoSettlement")
    self:TryDoSettlement()
    self:RunAfterSettlement("DoDungeonExit", self.DoDungeonExit)
    _SP.WorldStateSystem:UnRegisterOnWorldStateLeave(self.LeaveStateHandle)
    self.LeaveStateHandle = nil
  end
end

function s_CSM_WDG_ZombieWaveGameplaySystem:OnZombieWaveInitialize()
  self.FinishDungeonBattleResult = 0
  self.bDungeonStartBroadcasted = false
  self.CachedDungeonFinishMsgInfo = nil
  self.PendingFinishBody = nil
  self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  local BattleMonsterModule = self:GetOtherSubModule("BattleMonsterSubModule")
  if nil ~= BattleMonsterModule then
    self.OnBattleMonsterDiedHandel = BattleMonsterModule:RegisterOnBattleMonsterDied(self, self.OnBattleMonsterDie)
  end
  if nil ~= self.BattleFieldSubModule then
    self.FinishBattleFieldHandle = self.BattleFieldSubModule:RegisterOnFinishBattleField(self, self.OnFinishBattleField)
  end
  local DungeonUIDispatcherModule = _SP.ModuleManager:GetSubModule("DungeonUIDispatcher")
  if DungeonUIDispatcherModule then
    DungeonUIDispatcherModule:DispatchEvent(DungeonUIDispatcherModule.EventEnum.SetDungeonCountDownTimeVisibility, true)
  end
end

function s_CSM_WDG_ZombieWaveGameplaySystem:OnBattleStateChange(FromWorldState, ToWorldState)
  if ToWorldState.EWS == UE.EWorldState.EWS_Fight and not self.bDungeonStartBroadcasted then
    self.bDungeonStartBroadcasted = true
    self.OnDungeonStart:Broadcast(self.CurrentDungeonID)
  end
end

function s_CSM_WDG_ZombieWaveGameplaySystem:OnBattleLimitTimeEnd(BattleTimeSpan)
  self.OnZombieWaveDungeonTimeOut:Broadcast()
end

function s_CSM_WDG_ZombieWaveGameplaySystem:OnDungeonFinishRsp(MsgInfo)
  if self.PendingFinishBody == nil then
    _SP.Logger.Log("s_CSM_WDG_ZombieWaveGameplaySystem:OnDungeonFinishRsp: no pending settlement, ignore rsp")
    return
  end
  self.PendingFinishBody = nil
  if MsgInfo then
    _SP.Logger.Log(string.format("s_CSM_WDG_ZombieWaveGameplaySystem:OnDungeonFinishRsp: Caching MsgInfo"))
    self.CachedDungeonFinishMsgInfo = _SP.CopyTable(MsgInfo, {})
  else
    _SP.Logger.LogWarn("s_CSM_WDG_ZombieWaveGameplaySystem:OnDungeonFinishRsp: MsgInfo is nil")
  end
  if nil ~= self.OnDungeonFinishRspHandle then
    _SP.NetWork:UnRegisterNetHandler(self.OnDungeonFinishRspHandle)
    self.OnDungeonFinishRspHandle = nil
  end
  self:TryDoSettlement()
end

function s_CSM_WDG_ZombieWaveGameplaySystem:TryDoSettlement()
  if self.CurrentDungeonState ~= DungeonState.Settlement then
    return false
  end
  if self.CurrentDungeonID == nil then
    return false
  end
  if nil == self.CachedDungeonFinishMsgInfo then
    return false
  end
  return self:DoDungeonFinish()
end

function s_CSM_WDG_ZombieWaveGameplaySystem:RunAfterSettlement(ActionName, Action)
  if self.bSettlementSettled then
    Action(self)
    return
  end
  self.PendingAfterSettlement = {Name = ActionName, Action = Action}
  _SP.Logger.Log(string.format("s_CSM_WDG_ZombieWaveGameplaySystem:RunAfterSettlement, suspend %s until settlement done, " .. "DungeonID=%s NetDisconnected=%s HasCachedRsp=%s HasPendingBody=%s", tostring(ActionName), tostring(self.CurrentDungeonID), tostring(self.bNetDisconnected), tostring(self.CachedDungeonFinishMsgInfo ~= nil), tostring(nil ~= self.PendingFinishBody)))
end

function s_CSM_WDG_ZombieWaveGameplaySystem:ReleaseSettlementBarrier(Reason)
  self.bSettlementSettled = true
  local Pending = self.PendingAfterSettlement
  self.PendingAfterSettlement = nil
  if nil == Pending then
    return
  end
  _SP.Logger.Log(string.format("s_CSM_WDG_ZombieWaveGameplaySystem:ReleaseSettlementBarrier, resume %s, Reason=%s", tostring(Pending.Name), tostring(Reason)))
  Pending.Action(self)
end

function s_CSM_WDG_ZombieWaveGameplaySystem:DoDungeonFinish()
  local MsgInfo = self.CachedDungeonFinishMsgInfo
  if nil == MsgInfo then
    _SP.Logger.LogWarn("s_CSM_WDG_ZombieWaveGameplaySystem:DoDungeonFinish: MsgInfo is nil")
    return false
  end
  local KillCount = 0
  if MsgInfo.horde_data and MsgInfo.horde_data.kill_count then
    KillCount = MsgInfo.horde_data.kill_count
  end
  local UIParam = {
    Victory = true,
    RewardList = _SP.CopyTable(MsgInfo.reward_list, {}),
    IsLimitReached = false,
    CountDownTime = self.DungeonExitCountDownTime,
    Luaobject = self,
    DungeonID = self.CurrentDungeonID,
    KillCount = KillCount,
    Callback = self.DoDungeonExit
  }
  _SP.Logger.Log(string.format("s_CSM_WDG_ZombieWaveGameplaySystem DoDungeonFinish DungeonID=%s Result=%s KillCount=%d", tostring(self.CurrentDungeonID), tostring(self.FinishDungeonBattleResult), KillCount))
  local DungeonUIDispatcherModule = _SP.ModuleManager:GetSubModule("DungeonUIDispatcher")
  if DungeonUIDispatcherModule then
    DungeonUIDispatcherModule:DispatchEvent(DungeonUIDispatcherModule.EventEnum.SetDungeonCountDownTimeVisibility, false)
    DungeonUIDispatcherModule:DispatchEvent(DungeonUIDispatcherModule.EventEnum.ShowDungeonSettlementUI, UIParam)
  end
  self:StartDungeonExitCountDown()
  self.OnDungeonEnd:Broadcast(self.CurrentDungeonID, self.FinishDungeonBattleResult)
  self.CurrentDungeonID = nil
  self.CurrentDungeonBattleData = nil
  self:ReleaseSettlementBarrier("DoDungeonFinish")
  return true
end

function s_CSM_WDG_ZombieWaveGameplaySystem:OnBattleEnd()
  _SP.Logger.Log("s_CSM_WDG_ZombieWaveGameplaySystem OnBattleEnd")
  self.LimitTime = 0
  if not self:TryDoSettlement() then
    return
  end
  self.CachedDungeonFinishMsgInfo = nil
end

function s_CSM_WDG_ZombieWaveGameplaySystem:FinishDungeonBattle()
  if self.OnBattleStateChangeHandle ~= nil then
    _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.OnBattleStateChangeHandle)
    self.OnBattleStateChangeHandle = nil
  end
  self.CurrentDungeonState = DungeonState.Settlement
  local SettlementBody = {
    dungeons_id = self.CurrentDungeonID,
    victory = true,
    leave = false,
    horde_data = {
      kill_count = self.CurrentSkillNumber > 0 and self.CurrentSkillNumber or 0
    }
  }
  if not _SP.NetWork:IsNetMode() then
    self.PendingFinishBody = nil
    self.bSettlementSettled = true
    self.PendingAfterSettlement = nil
    _SP.Logger.LogWarn(string.format("s_CSM_WDG_ZombieWaveGameplaySystem:FinishDungeonBattle, not net mode, skip settlement barrier, DungeonID=%s", tostring(self.CurrentDungeonID)))
    return
  end
  self.PendingFinishBody = SettlementBody
  self.bSettlementSettled = false
  self.PendingAfterSettlement = nil
  if self.bNetDisconnected then
    _SP.Logger.LogWarn(string.format("s_CSM_WDG_ZombieWaveGameplaySystem:FinishDungeonBattle, net disconnected, cache settlement for DungeonID=%s", tostring(self.CurrentDungeonID)))
    return
  end
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_DUNGEONS_FINISH, SettlementBody, false)
  _SP.Logger.Log(string.format("s_CSM_WDG_ZombieWaveGameplaySystem:FinishDungeonBattle, send settlement, DungeonID=%s KillCount=%s", tostring(SettlementBody.dungeons_id), tostring(SettlementBody.horde_data.kill_count)))
end

function s_CSM_WDG_ZombieWaveGameplaySystem:OnNetworkDisConnected()
  _SP.Logger.Log("s_CSM_WDG_ZombieWaveGameplaySystem:OnDisConnected")
  self.bNetDisconnected = true
end

function s_CSM_WDG_ZombieWaveGameplaySystem:ExitCurrentZombieWaveDungeon()
  if self.CurrentDungeonID == nil then
    return
  end
  _SP.Logger.Log(string.format("s_CSM_WDG_ZombieWaveGameplaySystem:ExitCurrentZombieWaveDungeon, CurrentDungeonID=%s", tostring(self.CurrentDungeonID)))
  self:OnBattleLimitTimeEnd()
end

function s_CSM_WDG_ZombieWaveGameplaySystem:GetCurrentBattleTimeSpan()
  return 0
end

function s_CSM_WDG_ZombieWaveGameplaySystem:GetDungeonCurrentBattleTimerData()
  local CurrentTimeSpan = self:GetCurrentBattleTimeSpan()
  if nil ~= CurrentTimeSpan and nil ~= self.CurrentDungeonBattleData then
    return self.LimitTime, CurrentTimeSpan
  end
  return nil
end

function s_CSM_WDG_ZombieWaveGameplaySystem:RegisterOnZombieWaveDungeonStart(luaobject, callback, ...)
  return self.OnDungeonStart:Register(luaobject, callback, ...)
end

function s_CSM_WDG_ZombieWaveGameplaySystem:UnregisterOnZombieWaveDungeonStart(bindID)
  self.OnDungeonStart:UnRegister(bindID)
end

function s_CSM_WDG_ZombieWaveGameplaySystem:RegisterOnZombieWaveDungeonEnd(luaobject, callback, ...)
  return self.OnDungeonEnd:Register(luaobject, callback, ...)
end

function s_CSM_WDG_ZombieWaveGameplaySystem:UnregisterOnZombieWaveDungeonEnd(bindID)
  self.OnDungeonEnd:UnRegister(bindID)
end

function s_CSM_WDG_ZombieWaveGameplaySystem:RegisterOnZombieWaveDungeonExit(luaobject, callback, ...)
  return self.OnDungeonExit:Register(luaobject, callback, ...)
end

function s_CSM_WDG_ZombieWaveGameplaySystem:UnregisterOnZombieWaveDungeonExit(bindID)
  self.OnDungeonExit:UnRegister(bindID)
end

function s_CSM_WDG_ZombieWaveGameplaySystem:RegisterOnZombieWaveTimeOut(luaobject, callback, ...)
  return self.OnZombieWaveDungeonTimeOut:Register(luaobject, callback, ...)
end

function s_CSM_WDG_ZombieWaveGameplaySystem:UnregisterOnZombieWaveTimeOut(bindID)
  self.OnZombieWaveDungeonTimeOut:UnRegister(bindID)
end

function s_CSM_WDG_ZombieWaveGameplaySystem:StartDungeonExitCountDown()
  self.DungeonExitTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self.DungeonExitTimer:Bind(self, self.DoDungeonExit)
  self.DungeonExitTimer:Start(false, self.DungeonExitCountDownTime)
end

function s_CSM_WDG_ZombieWaveGameplaySystem:DoDungeonExit()
  if self.DungeonExitTimer then
    self.DungeonExitTimer:UnBind()
    self.DungeonExitTimer = nil
  end
  self.CurrentDungeonState = DungeonState.Leave
  self.OnDungeonExit:Broadcast(self.CurrentDungeonState)
  local CharacterInfo = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  if not CharacterInfo:HasAnyHealthyCharacter_CPP() then
    local Param = {
      ID = _SP.DataManager.DataEnumTypeConfig.CommonFailType.Common,
      BtnParams = {
        {
          Enm = _SP.DataManager.DataEnumTypeConfig.FailButton.Exit,
          Luaobject = self,
          Callback = self.ClickRebirthCallback
        }
      }
    }
    self.SwitcherHandle = _SP.SystemFunctionController:SwitchMutexGroup("DeathUI", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic, "DeathUI", Param)
    if self.SwitcherHandle then
      _SP.Logger.Log("s_CSM_WDG_ZombieWaveGameplaySystem:DoDungeonExit OpenDeathUI")
    else
      _SP.Logger.LogWarn("s_CSM_WDG_ZombieWaveGameplaySystem:DoDungeonExit,OpenDeathUI Failed")
    end
  else
    self.bDungeonExit = true
    self:Reset()
  end
end

function s_CSM_WDG_ZombieWaveGameplaySystem:ClickRebirthCallback()
  if self.SwitcherHandle then
    self.SwitcherHandle:OnSystemExit()
    self.SwitcherHandle = nil
  end
  self.bDungeonExit = true
  self:Reset()
end

function s_CSM_WDG_ZombieWaveGameplaySystem:OnFinishDungeonBattle(BattleType, Result)
  _SP.Logger.Log(string.format("s_CSM_WDG_ZombieWaveGameplaySystem:OnFinishDungeonBattle, BattleType=%d, Result=%d", BattleType, Result))
  if self.WorldBattleResultHandle ~= nil then
    local WorldEnemyEncounterModule = _SP.ModuleManager:GetSubModule("WorldEnemyEncounter")
    if WorldEnemyEncounterModule then
      WorldEnemyEncounterModule:UnRegisterOnWorldBattleFinished(self.WorldBattleResultHandle)
    else
      _SP.Logger.LogWarn("s_CSM_WDG_ZombieWaveGameplaySystem:OnFinishDungeonBattle, WorldEnemyEncounter not found, skip unregister")
    end
    self.WorldBattleResultHandle = nil
  end
  if BattleType ~= _SP.MsgEnum.EBattleType.ENM_BATTLE_TYPE_HORDE then
    return
  end
  if Result == _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_DEAD_FAIL then
    if self.BattleFieldSubModule then
      _SP.Logger.Log("s_CSM_WDG_ZombieWaveGameplaySystem:OnFinishDungeonBattle, FinishCurrentBattle for dead fail")
      self.BattleFieldSubModule:FinishCurrentBattle()
    end
  else
    local NPCEBModule = _SP.ModuleManager:GetSubModule("NPCEnterBattle")
    if NPCEBModule then
      _SP.Logger.Log("s_CSM_WDG_ZombieWaveGameplaySystem:OnFinishDungeonBattle, ForceExitBattle for victory")
      NPCEBModule:ForceExitBattle("ZombieWave_Victory")
    end
  end
  self.FinishDungeonBattleResult = Result
  if self.BattleFieldSubModule then
    self.CurrentSkillNumber = self.BattleFieldSubModule:GetKilledMonsterNumOfCurrentBattleLevel()
  end
  self:FinishDungeonBattle()
end

function s_CSM_WDG_ZombieWaveGameplaySystem:OnBattleMonsterDie()
  if self.BattleFieldSubModule then
    self.CurrentSkillNumber = self.BattleFieldSubModule:GetKilledMonsterNumOfCurrentBattleLevel()
  end
  if self.RepeatableDungeonSystemModule then
    self.RepeatableDungeonSystemModule:SetZombieWaveKillCount(self.CurrentSkillNumber)
  end
end

function s_CSM_WDG_ZombieWaveGameplaySystem:OnFinishBattleField()
end

function s_CSM_WDG_ZombieWaveGameplaySystem:OnReconnecting()
end

function s_CSM_WDG_ZombieWaveGameplaySystem:ReconnectAck()
end

function s_CSM_WDG_ZombieWaveGameplaySystem:OnEstablish()
  _SP.Logger.Log(string.format("s_CSM_WDG_ZombieWaveGameplaySystem:OnEstablish, DungeonState=%s HasPendingBody=%s HasSuspendedAction=%s", tostring(self.CurrentDungeonState), tostring(self.PendingFinishBody ~= nil), tostring(nil ~= self.PendingAfterSettlement)))
  self.bNetDisconnected = false
  if self.PendingFinishBody ~= nil then
    self:RequestDeferredSettlementFlush("OnEstablish")
  end
  self:TryDoSettlement()
end

function s_CSM_WDG_ZombieWaveGameplaySystem:RequestDeferredSettlementFlush(Reason)
  if self.PendingSettlementFlushTickHandle ~= nil then
    return
  end
  self.PendingSettlementFlushTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnDeferredSettlementFlushTick)
end

function s_CSM_WDG_ZombieWaveGameplaySystem:CancelDeferredSettlementFlush()
  if self.PendingSettlementFlushTickHandle ~= nil then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.PendingSettlementFlushTickHandle)
    self.PendingSettlementFlushTickHandle = nil
  end
end

function s_CSM_WDG_ZombieWaveGameplaySystem:OnDeferredSettlementFlushTick(DeltaTime)
  self:CancelDeferredSettlementFlush()
  if self.PendingFinishBody == nil then
    return
  end
  _SP.Logger.Log(string.format("s_CSM_WDG_ZombieWaveGameplaySystem:OnDeferredSettlementFlushTick, resend settlement, DungeonID=%s", tostring(self.PendingFinishBody.dungeons_id)))
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_DUNGEONS_FINISH, self.PendingFinishBody, false)
end

return s_CSM_WDG_ZombieWaveGameplaySystem
