local s_CSM_RDS_Common = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local CONST_LOCK_ENTER_REQ_SEC = 1
local CONST_SYNC_DUNGEON_DROP_DELAY_SEC = 1

function s_CSM_RDS_Common:OnConstruct()
  self.DataStore = _SP.MakeClass("Module/CommonSubModule/SubModule_RepeatableDungeonSystem/Data/It_RepeatableDungeon_DataStore").New(self)
  self.Util = _SP.MakeClass("Module/CommonSubModule/SubModule_RepeatableDungeonSystem/Util/RepeatableDungeonUtil").New(self)
  self.Debugger = _SP.MakeClass("Module/CommonSubModule/SubModule_RepeatableDungeonSystem/Util/RepeatableDungeonDebugger").New(self)
  self.ShowDungeonRewardConfirmUIDelegate = _SP.DeclarationUtil.LuaDelegate()
  self._LockEnterReqLeftSec = 0
  self.DungeonDropDirtyMap = {}
  self.OnDungeonBattleStartDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnDungeonBattleEndDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnDungeonFinishDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.DungeonFullDataHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_DUNGEONS_FULL_DATA.cmd, self, self.OnDungeonFullDataRsp)
  self.DungeonDataNtfHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_DUNGEONS_DATA_NTF.cmd, self, self.OnDungeonDataNtf)
  self.TryDungeonEnterHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_DUNGEONS_ENTER.cmd, self, self.OnDungeonEnterRsp)
  self.DungeonSelectRewardHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_DUNGEONS_SELECT_REWARD_RSP.cmd, self, self.OnDungeonSelectRewardRsp)
end

function s_CSM_RDS_Common:OnInitializeNetworkData(WaitingList)
  if not _SP.NetWork:IsNetMode() then
    return
  end
  self.WaitingListHandle = WaitingList:RegisterWaitingList("RepeatableDungeonSystem" .. self.SubSystemName)
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_DUNGEONS_FULL_DATA, {}, false)
end

function s_CSM_RDS_Common:OnInitialize()
  self.Comp_RepeatableDungeon_SystemParamCheck = _SP.MakeClass("Module/CommonSubModule/SubModule_RepeatableDungeonSystem/Component/Comp_RepeatableDungeon_SystemParamCheck").New(self)
  self.Comp_RepeatableDungeon_DungeonJump = _SP.MakeClass("Module/CommonSubModule/SubModule_RepeatableDungeonSystem/Component/Comp_RepeatableDungeon_DungeonJump").New(self)
  self:_SetTickEnable(true)
  local DungeonModule = self:GetOtherSubModule("DungeonModule")
  if DungeonModule then
    self.DungeonRechallengeHandle = DungeonModule:RegisterDungeonRechallenge(self, self.OnDungeonRechallenge)
  end
end

function s_CSM_RDS_Common:OnClear()
  if self.DungeonDropDirtyMap and next(self.DungeonDropDirtyMap) then
    for DungeonID in pairs(self.DungeonDropDirtyMap) do
      self:_SendDungeonDrop(DungeonID)
    end
  end
  self.DungeonDropDirtyMap = nil
end

function s_CSM_RDS_Common:OnUnInitialize()
  self.DataStore = nil
  self.Util:OnUnInitialize()
  self.Util = nil
  self.Debugger = nil
  self.Comp_RepeatableDungeon_SystemParamCheck:OnUnInitialize()
  self.Comp_RepeatableDungeon_SystemParamCheck = nil
  self.Comp_RepeatableDungeon_DungeonJump:OnUnInitialize()
  self.Comp_RepeatableDungeon_DungeonJump = nil
  _SP.NetWork:UnRegisterNetHandler(self.DungeonFullDataHandle)
  _SP.NetWork:UnRegisterNetHandler(self.TryDungeonEnterHandle)
  _SP.NetWork:UnRegisterNetHandler(self.DungeonDataNtfHandle)
  _SP.NetWork:UnRegisterNetHandler(self.DungeonSelectRewardHandle)
  self._LockEnterReqLeftSec = 0
  self.DungeonDropDirtyMap = {}
  self:_SetTickEnable(false)
  local DungeonModule = self:GetOtherSubModule("DungeonModule")
  if DungeonModule then
    DungeonModule:UnRegisterDungeonRechalenge(self.DungeonRechallengeHandle)
  end
end

function s_CSM_RDS_Common:OnCoreTick(DeltaTime)
  if self._LockEnterReqLeftSec > 0 then
    self._LockEnterReqLeftSec = self._LockEnterReqLeftSec - DeltaTime
  end
end

function s_CSM_RDS_Common:OnDungeonFullDataRsp(MsgInfo)
  if self.WaitingListHandle then
    self.WaitingListHandle:OnWaitingOver()
    self.WaitingListHandle = nil
  end
  if 0 == MsgInfo.result then
    if MsgInfo.data then
      self.DataStore:InitDataTable()
      self.DataStore:UpdateDungeonData(MsgInfo.data.common_data.dungeons_list)
      self.DataStore:UpdateDungeonTypeChallengedCountData(MsgInfo.data.common_data.type_instance_data)
      self.DataStore:UpdateDungeonDropSelect(MsgInfo.data.select_reward_data.list)
      local ZombieWaveSystem = self:GetSubModuleOtherSystem("ZombieWave")
      ZombieWaveSystem:UpdateZombieWaveData(MsgInfo.data.horde_data.horde_list)
      local WorldBossSystem = self:GetSubModuleOtherSystem("WorldBoss")
      WorldBossSystem:InitWorldBossNetData(MsgInfo.data.group_state_data, MsgInfo.data.wait_reward_data)
    end
  else
    _SP.Logger.LogWarn("[RepeatableDungeonSystem] s_CSM_RDS_Common:OnDungeonFullDataRsp, result = %q", _SP.NetWork:GetErrorMessage(MsgInfo.result))
    local PopupModule = self:GetOtherSubModule("Popup")
    if nil ~= PopupModule then
      PopupModule:ShowErrorCodeToast(MsgInfo.result)
    end
  end
end

function s_CSM_RDS_Common:OnDungeonDataNtf(MsgInfo)
  _SP.Logger.Log("[RepeatableDungeonSystem] s_CSM_RDS_Common:OnDungeonDataNtf")
  if MsgInfo.info then
    self.DataStore:UpdateDungeonTypeChallengedCountData(MsgInfo.info)
  end
end

function s_CSM_RDS_Common:SetCurrentDungeonID(DungeonID)
  self.CurrentDungeonID = DungeonID
  if not self.CurrentDungeonID then
    self.CurrentDungeonBattleID = nil
  end
end

function s_CSM_RDS_Common:GetCurrentDungeonID()
  return self.CurrentDungeonID
end

function s_CSM_RDS_Common:GetDungeonBattleID(DungeonID)
  if DungeonID then
    local DungeonData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_RepeatableDungeonsTable, DungeonID)
    if DungeonData and DungeonData.BattleID and DungeonData.BattleID[1] then
      return DungeonData.BattleID[1]
    else
      _SP.Logger.LogCfgError("P_RepeatableDungeonsTable", DungeonID, nil, "[RepeatableDungeonSystem] s_CSM_RDS_Common:GetDungeonBattleID DungeonID:%q BattleID invalid", DungeonID)
    end
  else
    local DungeonID = self:GetCurrentDungeonID()
    if DungeonID then
      if not self.CurrentDungeonBattleID then
        local DungeonData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_RepeatableDungeonsTable, DungeonID)
        if DungeonData and DungeonData.BattleID and DungeonData.BattleID[1] then
          self.CurrentDungeonBattleID = DungeonData.BattleID[1]
        else
          _SP.Logger.LogCfgError("P_RepeatableDungeonsTable", self:GetCurrentDungeonID(), "BattleID", "[RepeatableDungeonSystem] s_CSM_RDS_Common:GetDungeonBattleID DungeonID:%q BattleID invalid", self.CurrentDungeonID)
        end
      end
    else
      _SP.Logger.LogWarn("[RepeatableDungeonSystem] s_CSM_RDS_Common:GetDungeonBattleID CurrentDungeonID is %s", tostring(DungeonID))
    end
  end
  return self.CurrentDungeonBattleID
end

function s_CSM_RDS_Common:GetDungeonData(DungeonID)
  return self.DataStore:GetDungeonData(DungeonID)
end

function s_CSM_RDS_Common:GetDungeonTypeInstData(DungeonTypeID)
  return self.DataStore:GetDungeonTypeInstData(DungeonTypeID)
end

function s_CSM_RDS_Common:IsDungeonFirstPass(DungeonID)
  local DungeonInfo = self:GetDungeonData(DungeonID)
  if DungeonInfo then
    return DungeonInfo.FinishedCount <= 0
  end
  return false
end

function s_CSM_RDS_Common:OnInteractingFunctionalNPC(DungeonID)
  local DungeonInfo = self:GetDungeonData(DungeonID)
  if not DungeonInfo then
    _SP.Logger:LogError("[RepeatableDungeonSystem] SM_Common_RepeatableDungeonSystem:OnInteractingFunctionalNPC Invalid DungeonID", DungeonID)
    return
  end
  if self.CurrentDungeonSystemName ~= nil then
    _SP.Logger.LogWarn("[RepeatableDungeonSystem] s_CSM_RDS_Common:OnInteractingFunctionalNPC CurrentDungeonSystemName:%q Is Not Finished", self.CurrentDungeonSystemName)
    return
  end
  if DungeonInfo.DungeonType == _SP.DataManager.DataEnumTypeConfig.DungeonType.ZombieWave then
    self.ZombieWaveReadyUIHandle = _SP.SystemFunctionController:SwitchMutexGroup("ZombieWaveReadyUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "active_reason", {DungeonID}, false)
  else
    self.Util:CheckEnterDungeonCondition(DungeonID)
  end
end

function s_CSM_RDS_Common:ShowDungeonRewardConfirmUI(In_DungeonID, LuaObject, Callback)
  _SP.Logger.LogFormat("[RepeatableDungeonSystem] s_CSM_RDS_Common:ShowDungeonRewardConfirmUI, DungeonID=%q", In_DungeonID)
  local DungeonData = self:GetDungeonData(In_DungeonID)
  if not DungeonData then
    _SP.Logger.LogWarn("[RepeatableDungeonSystem] s_CSM_RDS_Common:ShowDungeonRewardConfirmUI DungeonID %q not found", In_DungeonID)
    return
  end
  local args = {DungeonID = In_DungeonID}
  self.ShowDungeonRewardConfirmUIDelegate:Bind(LuaObject, Callback)
  if not self.Util:CheckChallengeCount(DungeonData.DungeonTypeInstID) then
    _SP.Logger.LogFormat("[RepeatableDungeonSystem] s_CSM_RDS_Common:ShowDungeonRewardConfirmUI ChallengeCount Already Max, DungeonID=%q, DungeonTypeInstID=%q", In_DungeonID, DungeonData.DungeonTypeInstID)
    self.Util:OpenChallengeCountMaxPopup(args)
    return
  else
    _SP.Logger.LogFormat("[RepeatableDungeonSystem] s_CSM_RDS_Common:ShowDungeonRewardConfirmUI ChallengeCount Not Max, DungeonID=%q, DungeonTypeInstID=%q", In_DungeonID, DungeonData.DungeonTypeInstID)
    self.Util:OpenPopup(args)
  end
end

function s_CSM_RDS_Common:ReqEnterDungeon(DungeonID, DropID, ContinuousTimes)
  if self.CurrentDungeonSystemName and not self:DispatchEventToCurrentSystem("CanEnter") then
    _SP.Logger.LogFormat("[RepeatableDungeonSystem] s_CSM_RDS_Common:ReqEnterDungeon CurrentDungeonSystemName is %s, CanEnter return false", self.CurrentDungeonSystemName)
    return
  end
  if self._LockEnterReqLeftSec > 0 then
    _SP.Logger.LogFormat("[RepeatableDungeonSystem] s_CSM_RDS_Common:ReqEnterDungeon LockEnterReqLeftSec: %s", tostring(self._LockEnterReqLeftSec))
    return
  end
  local DungeonData = self:GetDungeonData(DungeonID)
  if not DungeonData then
    _SP.Logger.LogWarn("[RepeatableDungeonSystem] s_CSM_RDS_Common:ReqEnterDungeon DungeonID %s not found", tostring(DungeonID))
    return
  end
  _SP.Logger.LogFormat("[RepeatableDungeonSystem] s_CSM_RDS_Common:ReqEnterDungeon, DungeonID=%s, DropID=%s, ContinuousTimes=%s", tostring(DungeonID), tostring(DropID), tostring(ContinuousTimes))
  DropID = DropID or DungeonData.DropID
  local RepeatableDungeonData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_RepeatableDungeonsTable, DungeonID)
  if not RepeatableDungeonData then
    _SP.Logger.LogCfgError("P_RepeatableDungeonsTable", DungeonID, nil, "[RepeatableDungeonSystem] s_CSM_RDS_Common:ReqEnterDungeon DungeonID %q not found", DungeonID)
    return
  end
  DropID = DropID or RepeatableDungeonData.RewardDrop and RepeatableDungeonData.RewardDrop[1]
  if not DropID then
    _SP.Logger.LogFormat("[RepeatableDungeonSystem] s_CSM_RDS_Common:ReqEnterDungeon DungeonID %s has no DropID", tostring(DungeonID))
  end
  ContinuousTimes = ContinuousTimes or DungeonData.ContinuousTimes or 1
  local MaxContinuousTimes = self.Util:GetMaxContinuousTimes(DungeonID)
  if ContinuousTimes > MaxContinuousTimes then
    _SP.Logger.LogWarn("[RepeatableDungeonSystem] s_CSM_RDS_Common:ReqEnterDungeon, DungeonID=%s ContinuousTimes=%s is greater than MaxContinuousTimes=%s", tostring(DungeonID), tostring(ContinuousTimes), tostring(MaxContinuousTimes))
    ContinuousTimes = MaxContinuousTimes
  end
  self._LockEnterReqLeftSec = CONST_LOCK_ENTER_REQ_SEC
  local ReqBody = {
    dungeons_id = DungeonID,
    reward_select_drop_id = DropID,
    continuous_times = ContinuousTimes
  }
  _SP.Logger.LogFormat("[RepeatableDungeonSystem] s_CSM_RDS_Common:ReqEnterDungeon, Sending Request, DungeonID=%s, DropID=%s, ContinuousTimes=%s", tostring(DungeonID), tostring(DropID), tostring(ContinuousTimes))
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_DUNGEONS_ENTER, ReqBody, true)
  self.DataStore:UpdateDungeonDropSelect({
    [1] = {
      dungeons_id = DungeonID,
      select_drop_id = DropID,
      continuous_times = ContinuousTimes
    }
  })
  self.DungeonDropDirtyMap[DungeonID] = nil
end

function s_CSM_RDS_Common:OnDungeonEnterRsp(MsgInfo)
  _SP.Logger.Log("[RepeatableDungeonSystem] s_CSM_RDS_Common:OnDungeonEnterRsp")
  if 0 == MsgInfo.result then
    local DungeonData = self:GetDungeonData(MsgInfo.dungeons_id)
    if not DungeonData then
      _SP.Logger.LogWarn("[RepeatableDungeonSystem] s_CSM_RDS_Common:OnDungeonEnterMsg, dungeonID=%q invalid", MsgInfo.dungeons_id)
      return
    end
    if self.SubModuleConfig.WorldDungeon[DungeonData.DungeonType] then
      self:SetCurrentDungeonSystem("WorldBoss")
    elseif self.SubModuleConfig.ZombieWave[DungeonData.DungeonType] then
      self:SetCurrentDungeonSystem("ZombieWave")
    else
      self:SetCurrentDungeonSystem("Dungeon")
    end
    self:DispatchEventToCurrentSystem("EnterDungeon", {
      DungeonID = MsgInfo.dungeons_id,
      ContinuousTimes = MsgInfo.continuous_times
    })
  else
    _SP.Logger.LogWarn("[RepeatableDungeonSystem] s_CSM_RDS_Common:OnDungeonEnterRsp failed, MsgInfo.result=%q", _SP.NetWork:GetErrorMessage(MsgInfo.result))
    local PopupModule = self:GetOtherSubModule("Popup")
    if nil ~= PopupModule then
      PopupModule:ShowErrorCodeToast(MsgInfo.result)
    end
  end
end

function s_CSM_RDS_Common:SetCurrentDungeonSystem(SystemName, Param)
  if self.CurrentDungeonSystemName == SystemName then
    _SP.Logger.LogFormat("[RepeatableDungeonSystem] s_CSM_RDS_Common:SetCurrentDungeonSystem: DungeonSystemName:%q already set", self.CurrentDungeonSystemName)
    return
  end
  if self.CurrentDungeonSystemName ~= nil then
    _SP.Logger.LogWarn("[RepeatableDungeonSystem] s_CSM_RDS_Common:SetCurrentDungeonSystem: DungeonSystemName:%q already exists, but changed to %q", self.CurrentDungeonSystemName, SystemName)
    self:ClearCurrentDungeonSystem()
  end
  if nil ~= self:GetSubModuleOtherSystem(SystemName) then
    self.CurrentDungeonSystemName = SystemName
    self:DispatchEventToCurrentSystem("OnSystemSet", Param)
    _SP.Logger.LogFormat("[RepeatableDungeonSystem] s_CSM_RDS_Common:SetCurrentDungeonSystem: CurrentDungeonSystemName is %q", self.CurrentDungeonSystemName)
  else
    _SP.Logger.LogWarn("[RepeatableDungeonSystem] s_CSM_RDS_Common:SetCurrentDungeonSystem: DungeonSystemName:%q not found", SystemName)
  end
end

function s_CSM_RDS_Common:DispatchEventToCurrentSystem(EventName, Param)
  local CurrentSystem = self:GetSubModuleOtherSystem(self.CurrentDungeonSystemName)
  if not CurrentSystem then
    _SP.Logger.LogWarn("[RepeatableDungeonSystem] s_CSM_RDS_Common:DispatchEventToCurrentSystem CurrentDungeonSystem not found")
    return
  end
  return CurrentSystem:OnReceiveEvent(EventName, Param or {})
end

function s_CSM_RDS_Common:ClearCurrentDungeonSystem()
  self.CurrentDungeonSystemName = nil
  self:SetCurrentDungeonID(nil)
end

function s_CSM_RDS_Common:OnDungeonRechallenge()
  _SP.Logger.Log("[RepeatableDungeonSystem] s_CSM_RDS_Common:OnDungeonRechallenge")
  self.DungeonBattleFinished = false
end

function s_CSM_RDS_Common:BroadcastDungeonBattleStart(...)
  self.DungeonBattleFinished = false
  self.OnDungeonBattleStartDelegate:Broadcast(...)
  _SP.Logger.Log("[RepeatableDungeonSystem] s_CSM_RDS_Common:BroadcastDungeonBattleStart")
end

function s_CSM_RDS_Common:BroadcastDungeonBattleEnd(...)
  self.DungeonBattleFinished = true
  self.OnDungeonBattleEndDelegate:Broadcast(...)
  _SP.Logger.Log("[RepeatableDungeonSystem] s_CSM_RDS_Common:BroadcastDungeonBattleEnd")
end

function s_CSM_RDS_Common:BroadcastDungeonFinish(...)
  self.OnDungeonFinishDelegate:Broadcast(...)
end

function s_CSM_RDS_Common:SyncDungeonDrop(DungeonID, DropID, ContinuousTimes)
  local DungeonData = self:GetDungeonData(DungeonID)
  if not DungeonData then
    _SP.Logger.LogWarn("[RepeatableDungeonSystem] s_CSM_RDS_Common:SyncDungeonDrop DungeonID %s not found", tostring(DungeonID))
    return
  end
  if self._LockEnterReqLeftSec > 0 then
    _SP.Logger.LogFormat("[RepeatableDungeonSystem] s_CSM_RDS_Common:SyncDungeonDrop now entering DungeonID %s, reject", DungeonID)
    return
  end
  DropID = DropID or DungeonData.DropID
  if not DropID then
    local RepeatableDungeonData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_RepeatableDungeonsTable, DungeonID)
    if not RepeatableDungeonData then
      _SP.Logger.LogCfgError("P_RepeatableDungeonsTable", DungeonID, nil, "[RepeatableDungeonSystem] s_CSM_RDS_Common:SyncDungeonDrop DungeonID %q not found", DungeonID)
      return
    end
    DropID = DropID or RepeatableDungeonData.RewardDrop and RepeatableDungeonData.RewardDrop[1]
  end
  if not DropID then
    _SP.Logger.LogFormat("[RepeatableDungeonSystem] s_CSM_RDS_Common:SyncDungeonDrop DungeonID %s has no DropID", tostring(DungeonID))
  end
  ContinuousTimes = ContinuousTimes or DungeonData.ContinuousTimes
  if not self:CheckShouldSyncDungeonDrop(DungeonID, DropID, ContinuousTimes) then
    return
  end
  self.DataStore:UpdateDungeonDropSelect({
    [1] = {
      dungeons_id = DungeonID,
      select_drop_id = DropID,
      continuous_times = ContinuousTimes
    }
  })
  self.DungeonDropDirtyMap[DungeonID] = true
end

function s_CSM_RDS_Common:CheckShouldSyncDungeonDrop(DungeonID, DropID, ContinuousTimes)
  local DungeonData = self:GetDungeonData(DungeonID)
  if not DungeonData then
    _SP.Logger.LogWarn("[RepeatableDungeonSystem] s_CSM_RDS_Common:CheckShouldSyncDungeonDrop DungeonID %s not found", tostring(DungeonID))
    return false
  end
  _SP.Logger.LogFormat("[RepeatableDungeonSystem] s_CSM_RDS_Common:CheckShouldSyncDungeonDrop DungeonID:%s DropID:%s ContinuousTimes:%s", tostring(DungeonID), tostring(DropID), tostring(ContinuousTimes))
  if not self.DungeonDropDirtyMap[DungeonID] and DungeonData.DropID and DungeonData.DropID == DropID and DungeonData.ContinuousTimes == ContinuousTimes then
    _SP.Logger.LogFormat("[RepeatableDungeonSystem] s_CSM_RDS_Common:CheckShouldSyncDungeonDrop, DungeonID=%s DropID=%s ContinuousTimes=%s already synced", tostring(DungeonID), tostring(DropID), tostring(ContinuousTimes))
    return false
  end
  if ContinuousTimes then
    local bContinuousTimesNeedSync = ContinuousTimes ~= DungeonData.ContinuousTimes
    if bContinuousTimesNeedSync then
      local MaxContinuousTimes = self.Util:GetMaxContinuousTimes(DungeonID)
      if ContinuousTimes > MaxContinuousTimes then
        _SP.Logger.LogWarn("[RepeatableDungeonSystem] s_CSM_RDS_Common:CheckShouldSyncDungeonDrop, DungeonID=%s ContinuousTimes=%s is greater than MaxContinuousTimes=%s", tostring(DungeonID), tostring(ContinuousTimes), tostring(MaxContinuousTimes))
        return false
      end
      return true
    end
  end
  if DropID then
    local bDropIDNeedSync = false
    local DungeonConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_RepeatableDungeonsTable, DungeonID)
    if DungeonConfig and DungeonConfig.RewardDrop and _SP.SPUtil.CountTableNum(DungeonConfig.RewardDrop) > 1 then
      bDropIDNeedSync = DropID ~= DungeonData.DropID
    end
    if bDropIDNeedSync then
      return true
    end
  end
  return false
end

function s_CSM_RDS_Common:_SendDungeonDrop(DungeonID)
  local DungeonData = self:GetDungeonData(DungeonID)
  if not DungeonData then
    return
  end
  local ReqBody = {
    dungeons_id = DungeonID,
    select_drop_id = DungeonData.DropID,
    continuous_times = DungeonData.ContinuousTimes
  }
  _SP.Logger.LogFormat("[RepeatableDungeonSystem] s_CSM_RDS_Common:_SendDungeonDrop DungeonID=%s, DropID=%s, ContinuousTimes=%s", tostring(DungeonID), tostring(DungeonData.DropID), tostring(DungeonData.ContinuousTimes))
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_DUNGEONS_SELECT_REWARD_REQ, ReqBody, false)
end

function s_CSM_RDS_Common:OnDungeonSelectRewardRsp(MsgInfo)
  _SP.Logger.Log("[RepeatableDungeonSystem] s_CSM_RDS_Common:OnDungeonSelectRewardRsp")
  if 0 == MsgInfo.result then
  else
    _SP.Logger.LogWarn("[RepeatableDungeonSystem] s_CSM_RDS_Common:OnDungeonSelectRewardRsp failed, MsgInfo.result=%q", _SP.NetWork:GetErrorMessage(MsgInfo.result))
    local PopupModule = self:GetOtherSubModule("Popup")
    if nil ~= PopupModule then
      PopupModule:ShowErrorCodeToast(MsgInfo.result)
    end
  end
end

function s_CSM_RDS_Common:_SetTickEnable(bEnable)
  _SP.Logger.LogFormat("[RepeatableDungeonSystem] s_CSM_RDS_Common:_SetTickEnable bEnable:%q", bEnable)
  if bEnable and not self.CoreTickHandle then
    self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  elseif not bEnable and self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
end

return s_CSM_RDS_Common
