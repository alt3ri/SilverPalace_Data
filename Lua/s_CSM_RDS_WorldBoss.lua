local s_CSM_RDS_WorldBoss = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_RDS_WorldBoss:OnConstruct()
  self.WorldDungeonList = {}
  self.DungeonCommonSystem = self:GetSubModuleOtherSystem("Common")
  self.OnWorldDungeonUnlockDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnWorldDungeonActivateDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnWorldDungeonRewardExpireDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.DungeonGroupActivateNtfHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_DUNGEONS_GROUP_ACTIVATE_NTF.cmd, self, self.OnDungeonGroupActivateNtf)
  self.DungeonGroupUnlockRspHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_DUNGEONS_GROUP_UNLOCK_RSP.cmd, self, self.OnDungeonGroupUnlockRsp)
  self.TimeAccumulator = 0
end

function s_CSM_RDS_WorldBoss:OnInitialize()
  if _SP.ModuleManager.CurrentModuleType ~= _SP.CommonDefine.ModuleType.BigWorld then
    _SP.Logger.Log("[RepeatableDungeonSystem] s_CSM_RDS_WorldBoss:OnInitialize Only BigWorld Module")
    return
  end
  self.DungeonAwardRspHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_GET_REWARD.cmd, self, self.OnDungeonGroupAwardRsp)
  local WorldDungeonGameplayModule = self:GetOtherSubModule("WorldDungeonGameplayModule")
  if WorldDungeonGameplayModule then
    self.OnWorldBossDungeonStartHandle = WorldDungeonGameplayModule:RegisterOnWorldBossDungeonStart(self, self.OnWorldBossDungeonStart)
    self.OnWorldBossDungeonEndHandle = WorldDungeonGameplayModule:RegisterOnWorldBossDungeonEnd(self, self.OnWorldBossDungeonEnd)
    self.OnWorldDungeonStartHandle = WorldDungeonGameplayModule:RegisterOnWorldRepeatableDungeonStart(self, self.OnWorldBossDungeonStart)
    self.OnWorldDungeonEndHandle = WorldDungeonGameplayModule:RegisterOnWorldRepeatableDungeonFinish(self, self.OnWorldBossDungeonEnd)
  end
  self.ObserverHandle = _SP.SystemFunctionController:RequestSystemObserverHandle(_SP.SystemFunctionController.Config.SystemFunctionType.DungeonsRewardConfirmUI)
  if self.ObserverHandle then
    self.UILoadObserveaHandle = self.ObserverHandle:RegisterOnSystemFunctionLoad(self, self.OnDungeonRewardUILoad)
    self.UIUnLoadObserveaHandle = self.ObserverHandle:RegisterOnSystemFunctionUnLoad(self, self.OnDungeonRewardUIUnload)
  end
end

function s_CSM_RDS_WorldBoss:OnUnInitialize()
  self.WorldDungeonList = nil
  local WorldDungeonGameplayModule = self:GetOtherSubModule("WorldDungeonGameplayModule")
  if WorldDungeonGameplayModule then
    WorldDungeonGameplayModule:UnregisterOnWorldBossDungeonStart(self.OnWorldBossDungeonStartHandle)
    WorldDungeonGameplayModule:UnregisterOnWorldBossDungeonEnd(self.OnWorldBossDungeonEndHandle)
    WorldDungeonGameplayModule:UnregisterOnWorldRepeatableDungeonStart(self.OnWorldDungeonStartHandle)
    WorldDungeonGameplayModule:UnregisterOnWorldRepeatableDungeonFinish(self.OnWorldDungeonEndHandle)
  end
  _SP.NetWork:UnRegisterNetHandler(self.DungeonGroupActivateNtfHandle)
  _SP.NetWork:UnRegisterNetHandler(self.DungeonGroupUnlockRspHandle)
  if self.DungeonAwardRspHandle then
    _SP.NetWork:UnRegisterNetHandler(self.DungeonAwardRspHandle)
    self.DungeonAwardRspHandle = nil
  end
  self:SetTickEnable(false, "OnUnInitialize")
  if self.ObserverHandle then
    self.ObserverHandle:UnRegisterOnSystemFunctionLoad(self.UILoadObserveaHandle)
    self.ObserverHandle:UnRegisterOnSystemFunctionUnLoad(self.UIUnLoadObserveaHandle)
    self.ObserverHandle = nil
  end
end

function s_CSM_RDS_WorldBoss:OnCoreTick(DeltaTime)
  if self.bDungeonRewardUIOpened == true or not self.TickAwardGroup then
    return
  end
  self.TimeAccumulator = self.TimeAccumulator + DeltaTime
  if self.TimeAccumulator < 1 then
    return
  end
  for k = #self.TickAwardGroup, 1, -1 do
    local v = self.TickAwardGroup[k]
    v.TimeLeft = v.TimeLeft - self.TimeAccumulator
    if v.TimeLeft <= 0 then
      _SP.Logger.LogFormat("[RepeatableDungeonSystem] s_CSM_RDS_WorldBoss:OnCoreTick WorldDungeonID=%q Award expired", v.ID)
      self:ReqWorldDungeonReward(v.ID, 2)
      table.remove(self.TickAwardGroup, k)
    end
  end
  self.TimeAccumulator = 0
  if not next(self.TickAwardGroup) then
    self:SetTickEnable(false, "OnCoreTick All Award Expired")
  end
end

function s_CSM_RDS_WorldBoss:InitWorldBossNetData(group_state_data, wait_reward_data)
  if _SP.ModuleManager.CurrentModuleType ~= _SP.CommonDefine.ModuleType.BigWorld then
    _SP.Logger.Log("[RepeatableDungeonSystem] s_CSM_RDS_WorldBoss:InitWorldBossNetData Skip")
    return
  end
  for _, v in pairs(group_state_data.list or {}) do
    local WorldDungeonData = self:_FindOrAddWorldDungeonData(v.dungeons_group_id)
    if WorldDungeonData then
      WorldDungeonData.State = v.state
    end
  end
  for _, v in pairs(wait_reward_data.list or {}) do
    _SP.Logger.LogFormat("[RepeatableDungeonSystem] s_CSM_RDS_WorldBoss:InitWorldBossNetData WaitReward DungeonID: %q, ExpireTime: %q, ContinuousTimes: %q, DropID: %q", v.dungeons_id, v.expire_ts, v.continuous_times, v.dropid or v.drop_id)
    local DungeonData = self.DungeonCommonSystem:GetDungeonData(v.dungeons_id)
    if DungeonData then
      local WorldDungeonData = self:_FindOrAddWorldDungeonData(DungeonData.DungeonGroup)
      if WorldDungeonData then
        WorldDungeonData.bPendingAward = true
        WorldDungeonData.AwardDungeonID = v.dungeons_id
        WorldDungeonData.AwardExpireTime = v.expire_ts
        WorldDungeonData.ContinuousTimes = v.continuous_times
        WorldDungeonData.DropID = v.select_drop_id
      end
    end
  end
  self:CheckRewardExpireTick()
end

function s_CSM_RDS_WorldBoss:CheckRewardExpireTick()
  if not _SP.GameTimeClockSystem:IsServerTimeValid() then
    _SP.Logger.LogWarn("[RepeatableDungeonSystem] s_CSM_RDS_WorldBoss:CheckRewardExpireTick Current Time invalid")
    return
  end
  local CurrentGameTime = _SP.GameTimeClockSystem:GetCurrentTimeInSeconds()
  self.TickAwardGroup = {}
  for _, v in pairs(self.WorldDungeonList) do
    if v.bPendingAward == true and v.AwardExpireTime then
      if CurrentGameTime < v.AwardExpireTime then
        local TickAward = {
          ID = v.AwardDungeonID,
          TimeLeft = v.AwardExpireTime - CurrentGameTime
        }
        table.insert(self.TickAwardGroup, TickAward)
        _SP.Logger.LogFormat("[RepeatableDungeonSystem] s_CSM_RDS_WorldBoss:CheckRewardExpireTick Add New RewardTick DungeonID: %q, ExpireTime:%q, LeftTime:%q", v.AwardDungeonID, v.AwardExpireTime, TickAward.TimeLeft)
      else
        _SP.Logger.LogFormat("[RepeatableDungeonSystem] s_CSM_RDS_WorldBoss:CheckRewardExpireTick ExipreTime > CurrentTime, clear pending award. DungeonID: %q, ExpireTime:%q", v.AwardDungeonID, v.AwardExpireTime)
        self:ReqWorldDungeonReward(v.AwardDungeonID, 2)
        v.bPendingAward = false
        v.AwardDungeonID = nil
        v.AwardExpireTime = nil
        v.ContinuousTimes = nil
        v.DropID = nil
      end
    end
  end
  if next(self.TickAwardGroup) then
    self:SetTickEnable(true, "CheckRewardExpireTick")
  else
    self:SetTickEnable(false, "CheckRewardExpireTick")
  end
end

function s_CSM_RDS_WorldBoss:AddWorldDungeonExpireTick(DungeonID)
  local RewardExpireInterval = math.floor(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_ClientGlobalConfig, "RewardExpireInterval"))
  if not _SP.GameTimeClockSystem:IsServerTimeValid() then
    _SP.Logger.LogCfgError("C_ClientGlobalConfig", "RewardExpireInterval", nil, "[RepeatableDungeonSystem] s_CSM_RDS_WorldBoss:AddWorldDungeonExpireTick Current Time invalid")
    return
  end
  local DungeonGroupID = self:GetGroupIDByDungeonID(DungeonID)
  if not DungeonGroupID then
    _SP.Logger.LogWarn("[RepeatableDungeonSystem] s_CSM_RDS_WorldBoss:AddWorldDungeonExpireTick DungeonGroupID not found DungeonID=%q", DungeonID)
    return
  end
  local WorldDungeonData = self:_FindOrAddWorldDungeonData(DungeonGroupID)
  if WorldDungeonData then
    WorldDungeonData.bPendingAward = true
    WorldDungeonData.AwardDungeonID = DungeonID
    WorldDungeonData.AwardExpireTime = RewardExpireInterval + _SP.GameTimeClockSystem:GetCurrentTimeInSeconds()
    _SP.Logger.LogFormat("[RepeatableDungeonSystem] s_CSM_RDS_WorldBoss:AddWorldDungeonExpireTick DungeonID=%q AwardExpireTime=%q", DungeonID, tostring(WorldDungeonData.AwardExpireTime or "nil"))
  end
  self:CheckRewardExpireTick()
end

function s_CSM_RDS_WorldBoss:OnDungeonRewardUILoad()
  self.bDungeonRewardUIOpened = true
end

function s_CSM_RDS_WorldBoss:OnDungeonRewardUIUnload()
  self.bDungeonRewardUIOpened = nil
end

function s_CSM_RDS_WorldBoss:OnReceiveEvent(EventName, Param)
  _SP.Logger.LogFormat("[RepeatableDungeonSystem] s_CSM_RDS_WorldBoss:OnReceiveEvent, EventName = %q", EventName)
  if "EnterDungeon" == EventName then
    self:EnterWorldBossDungeon(Param.DungeonID)
  elseif "CanEnter" == EventName then
    return self.DungeonCommonSystem.CurrentDungeonID == nil
  end
end

function s_CSM_RDS_WorldBoss:EnterWorldBossDungeon(DungeonID)
  local WorldDungeonGameplayModule = self:GetOtherSubModule("WorldDungeonGameplayModule")
  if WorldDungeonGameplayModule then
    local DungeonData = self.DungeonCommonSystem:GetDungeonData(DungeonID)
    if not DungeonData then
      _SP.Logger.LogWarn("[RepeatableDungeonSystem] s_CSM_RDS_WorldBoss:EnterWorldBossDungeon DungeonData is nil DungeonID=%q", DungeonID)
      return
    end
    self.DungeonCommonSystem:SetCurrentDungeonID(DungeonID)
    local BattleID = self.DungeonCommonSystem:GetDungeonBattleID(DungeonID)
    if BattleID then
      if self.DungeonCommonSystem.Util:IsDungeonHasScenario(DungeonID) then
        local SM_Common_SystemFunctionController = _SP.SystemFunctionController:GetModule(true)
        if SM_Common_SystemFunctionController then
          local SystemFunctionSwitchController = SM_Common_SystemFunctionController:GetSubModuleSystem("SystemFunctionSwitchController")
          local _, _ContextObject = SystemFunctionSwitchController:GetGroupStateAndContext("DungeonsLvSelectUI")
          if _ContextObject then
            _ContextObject:Set("PlayFade", true)
          end
        end
      end
      local DungeonBattleInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsBattleTable, BattleID)
      if not DungeonBattleInfo then
        _SP.Logger.LogCfgError("C_RepeatableDungeonsBattleTable", BattleID, "ID", "C_RepeatableDungeonsBattleTable not found id:%s", tostring(BattleID))
        return
      end
      _SP.Logger.LogFormat("[RepeatableDungeonSystem] s_CSM_RDS_WorldBoss:EnterWorldBossDungeon Start DungeonID=%q DungeonType=%q", DungeonID, DungeonData.DungeonType)
      if DungeonData.DungeonType == _SP.DataManager.DataEnumTypeConfig.DungeonType.WorldBoss then
        WorldDungeonGameplayModule:StartWorldBossDungeonBattle(DungeonID, DungeonBattleInfo)
      elseif DungeonData.DungeonType == _SP.DataManager.DataEnumTypeConfig.DungeonType.WorldLevelBoss then
        WorldDungeonGameplayModule:StartWorldBossDungeonBattle(DungeonID, DungeonBattleInfo)
      elseif DungeonData.DungeonType == _SP.DataManager.DataEnumTypeConfig.DungeonType.WorldRepeatableDungeons then
        WorldDungeonGameplayModule:StartWorldRepeatableDungeon(DungeonID, DungeonBattleInfo, DungeonData.ContinuousTimes or 1)
      end
    end
  end
end

function s_CSM_RDS_WorldBoss:OnWorldBossDungeonStart(DungeonID, bShowCountdown)
  local BattleID = self.DungeonCommonSystem:GetDungeonBattleID()
  self.DungeonCommonSystem:BroadcastDungeonBattleStart(BattleID)
end

function s_CSM_RDS_WorldBoss:OnWorldBossDungeonEnd(DungeonID, Result)
  _SP.Logger.LogFormat("[RepeatableDungeonSystem] s_CSM_RDS_WorldBoss:OnWorldBossDungeonEnd DungeonID=%s Result=%s", tostring(DungeonID), tostring(Result))
  self.DungeonCommonSystem:BroadcastDungeonBattleEnd()
  if Result == _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_SUCCESS then
    self.DungeonCommonSystem:BroadcastDungeonFinish(true)
  else
    self.DungeonCommonSystem:BroadcastDungeonFinish(false)
  end
  self.DungeonCommonSystem:ClearCurrentDungeonSystem()
end

function s_CSM_RDS_WorldBoss:OpenWorldDungeonSelectUI(DungeonGroupID)
  local SwithcerHandle = _SP.SystemFunctionController:SwitchMutexGroup("DungeonsLvSelectUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "active_reason", {DungeonGroupID}, false)
  if not SwithcerHandle then
    _SP.Logger.LogWarn("[RepeatableDungeonSystem] s_CSM_RDS_WorldBoss:OpenWorldDungeonSelectUI SwitchMutexGroup failed DungeonGroupID=%q", DungeonGroupID)
  end
  self:TrackOnInteractingFunctionalNPC(DungeonGroupID)
end

function s_CSM_RDS_WorldBoss:OpenWorldDungeonRewardUI(DungeonID, LuaObject, Callback)
  self.DungeonCommonSystem:ShowDungeonRewardConfirmUI(DungeonID, LuaObject, Callback)
end

function s_CSM_RDS_WorldBoss:GetUnlockedWorldDungeonGroup()
  local Ret = {}
  for _, v in pairs(self.WorldDungeonList) do
    if 2 == v.State then
      table.insert(Ret, v.ID)
    end
  end
  return Ret
end

function s_CSM_RDS_WorldBoss:GetActiveWorldDungeonGroup()
  local Ret = {}
  for _, v in pairs(self.WorldDungeonList) do
    if 1 == v.State then
      table.insert(Ret, v.ID)
    end
  end
  return Ret
end

function s_CSM_RDS_WorldBoss:GetWorldDungeonInfo(DungeonGroupID)
  return self.WorldDungeonList[DungeonGroupID]
end

function s_CSM_RDS_WorldBoss:IsWorldDungeonUnlock(DungeonGroupID)
  if not self.WorldDungeonList[DungeonGroupID] then
    _SP.Logger.LogWarn("[RepeatableDungeonSystem] s_CSM_RDS_WorldBoss:IsWorldDungeonUnlock, DungeonGroupID %q not found", DungeonGroupID)
    return false
  end
  return self.WorldDungeonList[DungeonGroupID].State >= 2
end

function s_CSM_RDS_WorldBoss:IsWorldDungeonActive(DungeonGroupID)
  if not self.WorldDungeonList[DungeonGroupID] then
    _SP.Logger.LogWarn("[RepeatableDungeonSystem] s_CSM_RDS_WorldBoss:IsWorldDungeonActive, DungeonGroupID %q not found", DungeonGroupID)
    return false
  end
  return 1 == self.WorldDungeonList[DungeonGroupID].State
end

function s_CSM_RDS_WorldBoss:OnDungeonGroupActivateNtf(MsgInfo)
  _SP.Logger.LogFormat("[RepeatableDungeonSystem] s_CSM_RDS_WorldBoss:OnDungeonGroupActivateNtf")
  local GroupID = MsgInfo.dungeons_group_id
  local WorldDungeonData = self:_FindOrAddWorldDungeonData(GroupID)
  if WorldDungeonData then
    local RepeatableDungeonsGroupTableCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_RepeatableDungeonsGroupTable, GroupID)
    if RepeatableDungeonsGroupTableCfg and RepeatableDungeonsGroupTableCfg.bAutoUnlock == true then
      _SP.Logger.LogFormat("[RepeatableDungeonSystem] s_CSM_RDS_WorldBoss:OnDungeonGroupActivateNtf DungeonGroupID:%q is auto unlock", GroupID)
      self:ReqUnlockWorldDungeonGroup(GroupID)
    else
      _SP.Logger.LogFormat("[RepeatableDungeonSystem] s_CSM_RDS_WorldBoss:OnDungeonGroupActivateNtf DungeonGroupID:%q State Changed to 1", GroupID)
      WorldDungeonData.State = 1
      self.OnWorldDungeonActivateDelegate:Broadcast(GroupID)
    end
  end
end

function s_CSM_RDS_WorldBoss:ReqUnlockWorldDungeonGroup(DungeonGroupID)
  _SP.Logger.LogFormat("[RepeatableDungeonSystem] s_CSM_RDS_WorldBoss:ReqUnlockWorldDungeonGroup, DungeonGroupID=%q", DungeonGroupID)
  if not self.WorldDungeonList[DungeonGroupID] then
    _SP.Logger.LogWarn("[RepeatableDungeonSystem] s_CSM_RDS_WorldBoss:ReqUnlockWorldDungeonGroup, DungeonGroupID %q not found", DungeonGroupID)
    return
  end
  if 2 == self.WorldDungeonList[DungeonGroupID].State then
    _SP.Logger.LogWarn("[RepeatableDungeonSystem] s_CSM_RDS_WorldBoss:ReqUnlockWorldDungeonGroup, DungeonGroup State == 2", DungeonGroupID)
    return
  end
  local ReqBody = {dungeons_group_id = DungeonGroupID}
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_DUNGEONS_GROUP_UNLOCK_REQ, ReqBody, true)
end

function s_CSM_RDS_WorldBoss:OnDungeonGroupUnlockRsp(MsgInfo)
  _SP.Logger.LogFormat("[RepeatableDungeonSystem] s_CSM_RDS_WorldBoss:OnDungeonGroupUnlockRsp")
  if 0 == MsgInfo.result then
    local WorldDungeonData = self:_FindOrAddWorldDungeonData(MsgInfo.dungeons_group_id)
    if WorldDungeonData then
      WorldDungeonData.State = 2
      _SP.Logger.LogFormat("[RepeatableDungeonSystem] s_CSM_RDS_WorldBoss:OnDungeonGroupUnlockRsp DungeonGroupID:%q State Changed to %q", MsgInfo.dungeons_group_id, WorldDungeonData.State)
      self.OnWorldDungeonUnlockDelegate:Broadcast(MsgInfo.dungeons_group_id)
    end
  else
    _SP.Logger.LogWarn("[RepeatableDungeonSystem] s_CSM_RDS_WorldBoss:OnDungeonGroupUnlockRsp failed, MsgInfo.result=%q", _SP.NetWork:GetErrorMessage(MsgInfo.result))
    local PopupModule = self:GetOtherSubModule("Popup")
    if nil ~= PopupModule then
      PopupModule:ShowErrorCodeToast(MsgInfo.result)
    end
  end
end

function s_CSM_RDS_WorldBoss:ReqWorldDungeonReward(DungeonID, Method)
  _SP.Logger.LogFormat("[RepeatableDungeonSystem] s_CSM_RDS_WorldBoss:ReqWorldDungeonReward, DungeonID=%q, Method=%q", DungeonID, Method)
  if not Method then
    _SP.Logger.LogWarn("[RepeatableDungeonSystem] s_CSM_RDS_WorldBoss:ReqWorldDungeonReward, invalid Method %q", Method)
    return
  end
  local DungeonGroupID = self:GetGroupIDByDungeonID(DungeonID)
  if not DungeonGroupID then
    _SP.Logger.LogWarn("[RepeatableDungeonSystem] s_CSM_RDS_WorldBoss:ReqWorldDungeonReward DungeonGroupID not found DungeonID=%q", DungeonID)
    return
  end
  if not self.WorldDungeonList[DungeonGroupID] then
    _SP.Logger.LogWarn("[RepeatableDungeonSystem] s_CSM_RDS_WorldBoss:ReqWorldDungeonReward DungeonGroupID %q not found", DungeonGroupID)
    return
  end
  if self.WorldDungeonList[DungeonGroupID].bPendingAward ~= true then
    _SP.Logger.LogWarn("[RepeatableDungeonSystem] s_CSM_RDS_WorldBoss:ReqWorldDungeonReward DungeonGroupID %q bPendingAward ~= true", DungeonGroupID)
    return
  end
  local RewardReqBody = {
    method = Method,
    id = {business_type = 1, business_param = DungeonID}
  }
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_GET_REWARD, RewardReqBody, false)
end

function s_CSM_RDS_WorldBoss:OnDungeonGroupAwardRsp(MsgInfo)
  _SP.Logger.LogFormat("[RepeatableDungeonSystem] s_CSM_RDS_WorldBoss:OnDungeonGroupAwardRsp")
  if 0 == MsgInfo.result or MsgInfo.result == _SP.MsgEnum.EnmTextCode.ENM_TEXT_DUNGEONS_COUNT_MAX then
    if 1 ~= MsgInfo.id.business_type then
      _SP.Logger.LogFormat("[RepeatableDungeonSystem] s_CSM_RDS_WorldBoss:OnDungeonGroupAwardRsp invalid business_type %q, not world dungeon", MsgInfo.id.business_type)
      return
    end
    for _, v in pairs(self.WorldDungeonList) do
      local MsgDungeonID = tonumber(MsgInfo.id.business_param)
      if MsgDungeonID and v.AwardDungeonID == tonumber(MsgInfo.id.business_param) then
        local DungeonData = self.DungeonCommonSystem:GetDungeonData(MsgDungeonID)
        if DungeonData then
          local ContinuousTimes = v.ContinuousTimes or DungeonData.ContinuousTimes or 1
          v.bPendingAward = false
          v.AwardDungeonID = nil
          v.AwardExpireTime = nil
          v.ContinuousTimes = nil
          v.DropID = nil
          _SP.Logger.LogFormat("[RepeatableDungeonSystem] s_CSM_RDS_WorldBoss:OnDungeonGroupAwardRsp DungeonID:%q Award claimed", MsgDungeonID)
          if 2 == MsgInfo.method then
            _SP.Logger.LogFormat("[RepeatableDungeonSystem] s_CSM_RDS_WorldBoss:OnDungeonGroupAwardRsp Player give up reward, no settlement UI")
            self:_ExpireRewardLocal(MsgDungeonID, "Player give up reward")
          else
            local MultiRate = 1
            local DungeonTypeData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_DungeonsTypeTable, DungeonData.DungeonTypeInstID)
            if DungeonTypeData then
              MultiRate = DungeonTypeData.MultiReward
            end
            local UIParam = {
              Victory = true,
              DungeonID = MsgDungeonID,
              Result = MsgInfo.result,
              RewardList = MsgInfo.items,
              MultiRate = MultiRate,
              ExtraRewardList = MsgInfo.extra_items,
              MultiActItems = MsgInfo.multi_act_items,
              ContinuousTimes = ContinuousTimes
            }
            local SettlementUIHandle = _SP.SystemFunctionController:SwitchMutexGroup("GameDungeonSettlementUI", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic, "active_reason", UIParam)
            if not SettlementUIHandle then
              _SP.Logger.LogWarn("[RepeatableDungeonSystem] s_CSM_RDS_WorldBoss:OnDungeonGroupAwardRsp SwitchMutexGroup failed")
            else
              local ObserverHandle_SettlementUI = _SP.SystemFunctionController:RequestSystemObserverHandle(_SP.SystemFunctionController.Config.SystemFunctionType.SFT_GameDungeonSettlementUI)
              if ObserverHandle_SettlementUI then
                self.UIDeactiveObserveaHandle_SettlementUI = ObserverHandle_SettlementUI:RegisterOnSystemFunctionDeActive(self, self.OnSettlementUIDeactive, MsgDungeonID)
              end
            end
          end
          return
        end
      end
    end
    _SP.Logger.LogFormat("[RepeatableDungeonSystem] s_CSM_RDS_WorldBoss:OnDungeonGroupAwardRsp, DungeonID %q not found in pending award list", tonumber(MsgInfo.id.business_param))
  else
    _SP.Logger.LogWarn("[RepeatableDungeonSystem] s_CSM_RDS_WorldBoss:OnDungeonGroupAwardRsp failed, MsgInfo.result=%q", _SP.NetWork:GetErrorMessage(MsgInfo.result))
    local PopupModule = self:GetOtherSubModule("Popup")
    if nil ~= PopupModule then
      PopupModule:ShowErrorCodeToast(MsgInfo.result)
    end
  end
end

function s_CSM_RDS_WorldBoss:GetPendingRewardWorldDungeon()
  local Ret = {}
  for _, v in pairs(self.WorldDungeonList) do
    if v.bPendingAward == true then
      table.insert(Ret, v.AwardDungeonID)
    end
  end
  return Ret
end

function s_CSM_RDS_WorldBoss:_FindOrAddWorldDungeonData(DungeonGroupID)
  if nil == DungeonGroupID then
    _SP.Logger.LogWarn("[RepeatableDungeonSystem] s_CSM_RDS_WorldBoss:_FindOrAddWorldDungeonData invalid param")
    return
  end
  if not self.WorldDungeonList[DungeonGroupID] then
    local WorldDungeonInfo = {
      ID = DungeonGroupID,
      State = 0,
      bPendingAward = false
    }
    self.WorldDungeonList[DungeonGroupID] = WorldDungeonInfo
  end
  return self.WorldDungeonList[DungeonGroupID]
end

function s_CSM_RDS_WorldBoss:GetGroupIDByDungeonID(DungeonID)
  local DungeonData = self.DungeonCommonSystem:GetDungeonData(DungeonID)
  if DungeonData and DungeonData.DungeonGroup then
    return DungeonData.DungeonGroup
  end
  return nil
end

function s_CSM_RDS_WorldBoss:CloseCurrentWidget()
  local DungeonLvSelectModule = self:GetOtherSubModule("DungeonLevelSelectUI")
  if DungeonLvSelectModule then
    DungeonLvSelectModule:ExitSystem()
  end
  local TeamModule = self:GetOtherSubModule("TeamModule")
  if TeamModule then
    TeamModule:TryExitSystem()
  end
end

function s_CSM_RDS_WorldBoss:OnSettlementUIDeactive(SystemFunctionType, Params, DungeonID)
  _SP.Logger.LogFormat("[RepeatableDungeonSystem] s_CSM_RDS_WorldBoss:OnSettlementUIDeactive DungeonID=%q", DungeonID)
  self:_ExpireRewardLocal(DungeonID, "SettlementUI Deactive", Params.DeActiveParams.DungeonSettlementUI and Params.DeActiveParams.DungeonSettlementUI.Reason)
  local ObserverHandle_SettlementUI = _SP.SystemFunctionController:RequestSystemObserverHandle(_SP.SystemFunctionController.Config.SystemFunctionType.SFT_GameDungeonSettlementUI)
  if ObserverHandle_SettlementUI then
    ObserverHandle_SettlementUI:UnRegisterOnSystemFunctionDeActive(self.UIDeactiveObserveaHandle_SettlementUI)
  end
end

function s_CSM_RDS_WorldBoss:_ExpireRewardLocal(DungeonID, Reason, UIAction)
  _SP.Logger.LogFormat("[RepeatableDungeonSystem] s_CSM_RDS_WorldBoss:_ExpireRewardLocal DungeonID=%q Reason=%q, UIAction=%q", DungeonID, Reason, UIAction)
  self.OnWorldDungeonRewardExpireDelegate:Broadcast(DungeonID, UIAction or 1)
end

function s_CSM_RDS_WorldBoss:SetTickEnable(bEnable, Reason)
  if bEnable then
    if not self.CoreTickHandle then
      self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
      _SP.Logger.LogFormat("[RepeatableDungeonSystem] s_CSM_RDS_WorldBoss:SetTickEnable Enable Reason=%q", Reason)
    end
  elseif self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
    _SP.Logger.LogFormat("[RepeatableDungeonSystem] s_CSM_RDS_WorldBoss:SetTickEnable Disable Reason=%q", Reason)
  end
end

function s_CSM_RDS_WorldBoss:TrackOnInteractingFunctionalNPC(DungeonGroupID)
  local GroupTabID = self.DungeonCommonSystem.Util:GetDungeonTabIDByGroupID(DungeonGroupID)
  if not GroupTabID then
    _SP.Logger.LogWarn("[RepeatableDungeonSystem] s_CSM_RDS_WorldBoss:TrackOnInteractingFunctionalNPC GroupTabID not found DungeonGroupID:%s", tostring(DungeonGroupID))
    return
  end
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = _SP.TrackSystem:UpdateActionID("DetectiveGuideDungeon")
  event_data.stage_list_id = DungeonGroupID
  event_data.stage_category = tostring(GroupTabID)
  _SP.TrackSystem:ActiveFunctionalTrack(_SP.TrackSystem.Config.Event_ID.Stage_Start, _SP.TrackSystem.Config.CategoryType.Dungeons, _SP.TrackSystem.Config.SubCategoryType.Battle_Start_Interact_Exp, event_data)
end

return s_CSM_RDS_WorldBoss
