local s_CSM_D_DungeonProcessState_Leave = _SP.MakeClass("Module/CommonSubModule/SubModule_Dungeon/ModuleSystem/ProcessSystem/s_CSM_D_DungeonProcessState_Base")
local NewWorkState = {None = 0, Leave = 1}

function s_CSM_D_DungeonProcessState_Leave:OnConstruct(OwnerSystem)
  self.Super.Super:OnConstruct(OwnerSystem)
  self.State = self.OwnerSystem.SubModuleConfig.DungeonProcessState.Leave
  self.Name = "DungeonProcessState_Leave"
  self.CurrentNetWorkState = NewWorkState.None
  self.bDungeonFinishExit = false
  self.bDungeonFinishBattle = false
  local NPCEnterBattleSubModule = _SP.ModuleManager:GetSubModule("NPCEnterBattle")
  if NPCEnterBattleSubModule then
    self.DefeatInBattleHandle = NPCEnterBattleSubModule:RegisterOnDefeatInBattle(self, self.OnAllRolesDieEnd)
    self.LeaveBattleFinishHandle = NPCEnterBattleSubModule:RegisterOnLeaveBattleFinish(self, self.OnExitBattleFinish)
  end
  self.DungeonLeaveBattleHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_LEAVE_BATTLE.cmd, self, self.OnDungeonLeaveBattleRsp)
end

function s_CSM_D_DungeonProcessState_Leave:OnEnter()
  _SP.Logger.Log("[DungeonProcessLeave]:Enter")
  if self.OwnerSystem.bInDungeonBattle then
    local NPCEnterBattleSubModule = _SP.ModuleManager:GetSubModule("NPCEnterBattle")
    if self.OwnerSystem.BattleResultType == _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_FORCE_FAIL or self.OwnerSystem.BattleResultType == _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_RECHALLENGE then
      if nil ~= NPCEnterBattleSubModule then
        NPCEnterBattleSubModule:ForceExitBattle("RepeatableDungeon")
      end
    elseif nil ~= NPCEnterBattleSubModule then
      NPCEnterBattleSubModule:NormalExitBattle()
    end
  end
  if nil ~= self.OwnerSystem.DungeonUIDispatcherModule then
    self.OwnerSystem.DungeonUIDispatcherModule:DispatchEvent(self.OwnerSystem.DungeonUIDispatcherModule.EventEnum.SetDungeonCountDownTimeVisibility, false)
  end
  if self.OwnerSystem.bInDungeonBattle then
    self:DungeonLeaveBattleReq()
  else
    _SP.Logger.Log("[DungeonProcessLeave]:on enter, not in battle")
    self.OwnerSystem:DoDungeonExit()
  end
end

function s_CSM_D_DungeonProcessState_Leave:OnExit()
  _SP.Logger.Log("[DungeonProcessLeave]:exit")
  self.bCompleted = false
  self.CurrentNetWorkState = NewWorkState.None
  self.bDungeonFinishExit = false
  self.bDungeonFinishBattle = false
end

function s_CSM_D_DungeonProcessState_Leave:HandleEvent(EventName)
  local NextState = self.OwnerSystem.SubModuleConfig.DungeonProcessState.None
  if self.OwnerSystem.SubModuleConfig.DungeonProcessEvents.NextState == EventName then
    NextState = self.OwnerSystem.SubModuleConfig.DungeonProcessState.Settlement
  end
  _SP.Logger.Log(string.format("[DungeonProcessLeave]:Handle Event, EventName=%d, NextState=%d", EventName, NextState))
  return NextState
end

function s_CSM_D_DungeonProcessState_Leave:OnDestroy()
  if self.DungeonLeaveBattleHandle then
    _SP.NetWork:UnRegisterNetHandler(self.DungeonLeaveBattleHandle)
    self.DungeonLeaveBattleHandle = nil
  end
  local NPCEnterBattleSubModule = _SP.ModuleManager:GetSubModule("NPCEnterBattle")
  if NPCEnterBattleSubModule then
    if nil ~= self.DefeatInBattleHandle then
      NPCEnterBattleSubModule:UnRegisterOnDefeatInBattle(self.DefeatInBattleHandle)
      self.DefeatInBattleHandle = nil
    end
    if nil ~= self.LeaveBattleFinishHandle then
      NPCEnterBattleSubModule:UnBindLeaveBattleFinishCallback(self.LeaveBattleFinishHandle)
      self.LeaveBattleFinishHandle = nil
    end
  end
end

function s_CSM_D_DungeonProcessState_Leave:OnEstablish()
  if self.CurrentNetWorkState == NewWorkState.Leave then
    _SP.Logger.Log("[DungeonProcessLeave]:On Establish")
    self:DungeonLeaveBattleReq()
  end
end

function s_CSM_D_DungeonProcessState_Leave:OnAllRolesDieEnd()
  _SP.Logger.Log("[DungeonProcessLeave]:all role died end")
  self.bDungeonFinishExit = true
  self:TryDungeonLeave()
end

function s_CSM_D_DungeonProcessState_Leave:OnExitBattleFinish()
  _SP.Logger.Log("[DungeonProcessLeave]:exit battle finish")
  self.bDungeonFinishExit = true
  self:TryDungeonLeave()
end

function s_CSM_D_DungeonProcessState_Leave:DungeonLeaveBattleReq()
  _SP.Logger.Log(string.format("[DungeonProcessLeave]:DungeonLeaveBattleReq, Result=%d", self.OwnerSystem.BattleResultType))
  if _SP.NetWork:IsNetMode() then
    self.CurrentNetWorkState = NewWorkState.Leave
    local CharacterInfoFacadeSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
    if not CharacterInfoFacadeSystem then
      return
    end
    local cpp_CharacterAttrSnapshot = UE.TArray(UE.FSPCharacterBattleAttributeSnapshot())
    CharacterInfoFacadeSystem:GetTeamBattleAttributeSnapshot(cpp_CharacterAttrSnapshot)
    local character_data_list = {}
    for i = 1, cpp_CharacterAttrSnapshot:Num() do
      local character_data = {
        inst_id = cpp_CharacterAttrSnapshot[i].InstID,
        current_hp = math.floor(cpp_CharacterAttrSnapshot[i].HP * 10000),
        permanent_liquid = math.floor(cpp_CharacterAttrSnapshot[i].PermanentLiquid * 10000)
      }
      table.insert(character_data_list, character_data)
    end
    local CurrentMapID = 0
    local WorldRegionModule = _SP.ModuleManager:GetSubModule("WorldRegionModule")
    if nil ~= WorldRegionModule then
      CurrentMapID = WorldRegionModule:GetCurrentMapID()
    end
    local LastMonsterPos
    local BattleKey = 0
    local AntiCheatData = {}
    local BattleFieldModule = _SP.ModuleManager:GetSubModule("BattleFieldModule")
    if nil ~= BattleFieldModule then
      local BattleFieldSystem = BattleFieldModule:GetSubModuleSystem("BattleFieldSystem")
      if nil ~= BattleFieldSystem then
        local Pos = BattleFieldSystem:GetLastDiedMonsterPosition()
        LastMonsterPos = _SP.TypeConversion.toLuaIntVector(Pos)
      end
      if nil ~= self.OwnerSystem.DungeonInfo and nil ~= self.OwnerSystem.DungeonInfo.BattleAssetLoadHandle then
        BattleKey = self.OwnerSystem.DungeonInfo.BattleAssetLoadHandle
      end
      if 0 == BattleKey and BattleFieldModule.GetCurrentAssetLoadHandle then
        BattleKey = BattleFieldModule:GetCurrentAssetLoadHandle() or 0
      end
      if BattleFieldModule.GetAntiCheatDataByHandle then
        AntiCheatData = BattleFieldModule:GetAntiCheatDataByHandle(BattleKey) or {}
      end
    end
    local Body = {
      battle_uid = self.OwnerSystem.Battle_UID,
      battle_type = self.OwnerSystem.BattleType,
      battle_field_id = self.OwnerSystem.DungeonInfo.BattleFieldID,
      battle_play_id = self.OwnerSystem.DungeonInfo.DungeonID or 0,
      battle_result = self.OwnerSystem.BattleResultType,
      character_data = character_data_list,
      character_temporary_liquid = _SP.NetWork:BuildLeaveBattleTemporaryLiquid(cpp_CharacterAttrSnapshot, self.OwnerSystem.BattleResultType),
      battle_end_info = {
        monsters = self.OwnerSystem.KilledMonsterIDs or {},
        play_time = math.floor(self.OwnerSystem.DungeonBattleDeltaTime),
        block_id = CurrentMapID,
        vector3 = LastMonsterPos
      },
      battle_key = BattleKey,
      anti_cheat_data = AntiCheatData
    }
    _SP.Logger.Log(string.format("[DungeonProcessLeave]:DungeonLeaveBattleReq SendPak, battle_uid:%d, battle_key:%s, anti_cheat_count:%d", self.OwnerSystem.Battle_UID or 0, tostring(BattleKey), #AntiCheatData))
    if self.OwnerSystem:SendLeaveBattleReqByGameplay(Body) then
      return
    end
    local BattleCommon = _SP.ModuleManager and _SP.ModuleManager:GetSubModule("BattleCommon")
    if BattleCommon then
      BattleCommon:CacheLeaveBattleReqForVerify(Body)
    end
    _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_LEAVE_BATTLE, Body, false)
  end
end

function s_CSM_D_DungeonProcessState_Leave:OnDungeonLeaveBattleRsp(msg)
  if msg and 0 == msg.ret then
    _SP.Logger.Log(string.format("[DungeonProcessLeave]:On Dungeon Leave `BattleRsp, Result=%s", msg.battle_result))
    self.CurrentNetWorkState = NewWorkState.None
    self.bDungeonFinishBattle = true
    self:TryDungeonLeave()
  else
    local BattleCommon = _SP.ModuleManager and _SP.ModuleManager:GetSubModule("BattleCommon")
    if msg and msg.battle_uid == self.OwnerSystem.Battle_UID and BattleCommon and BattleCommon:WillRetryLeaveBattleForVerify(msg) then
      _SP.Logger.LogWarn(string.format("[DungeonProcessLeave]:OnDungeonLeaveBattleRsp ret=%s waiting verify retry, battle_uid=%s", tostring(msg.ret), tostring(msg.battle_uid)))
      return
    end
    self.CurrentNetWorkState = NewWorkState.None
    _SP.Logger.LogError(string.format("[DungeonProcessLeave]:On Dungeon Leave BattleRsp: Unknown error with code %s, battle_uid=%s", tostring(msg and msg.ret), tostring(msg and msg.battle_uid)))
    self.OwnerSystem:DoDungeonExit(msg)
  end
end

function s_CSM_D_DungeonProcessState_Leave:TryDungeonLeave()
  if not self.bDungeonFinishExit or not self.bDungeonFinishBattle then
    return
  end
  _SP.Logger.Log("[DungeonProcessLeave]:try dungeon leave")
  self.bDungeonFinishExit = false
  self.bDungeonFinishBattle = false
  self.OwnerSystem.bInDungeonBattle = false
  self.bCompleted = true
end

return s_CSM_D_DungeonProcessState_Leave
