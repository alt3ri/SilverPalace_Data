local s_CSM_D_DungeonProcessState_Enter = _SP.MakeClass("Module/CommonSubModule/SubModule_Dungeon/ModuleSystem/ProcessSystem/s_CSM_D_DungeonProcessState_Base")

function s_CSM_D_DungeonProcessState_Enter:OnConstruct(OwnerSystem)
  self.Super.Super:OnConstruct(OwnerSystem)
  self.State = self.OwnerSystem.SubModuleConfig.DungeonProcessState.Enter
  self.Name = "DungeonProcessState_Enter"
  self.bNetWorkReady = false
  self.DungeonEnterBattleHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_ENTER_BATTLE.cmd, self, self.OnDungeonEnterBattleRsp)
  local BattleFieldModule = _SP.ModuleManager:GetSubModule("BattleFieldModule")
  if nil ~= BattleFieldModule then
    self.StartBattleFieldHandle = BattleFieldModule:RegisterOnStartBattleField(self, self.OnStartBattleField)
  end
end

function s_CSM_D_DungeonProcessState_Enter:OnEnter()
  _SP.Logger.Log("[DungeonProcessEnter]:On Enter")
  if self.OwnerSystem.DungeonUIDispatcherModule ~= nil then
    self.OwnerSystem.DungeonUIDispatcherModule:DispatchEvent(self.OwnerSystem.DungeonUIDispatcherModule.EventEnum.ResetTargetUI)
  end
  self:DungeonEnterBattleReq()
end

function s_CSM_D_DungeonProcessState_Enter:OnExit()
  _SP.Logger.Log("[DungeonProcessEnter]:OnExit")
  self.bCompleted = false
  self.bNetWorkReady = false
end

function s_CSM_D_DungeonProcessState_Enter:HandleEvent(EventName)
  local NextState = self.OwnerSystem.SubModuleConfig.DungeonProcessState.None
  if self.OwnerSystem.SubModuleConfig.DungeonProcessEvents.NextState == EventName then
    NextState = self.OwnerSystem.SubModuleConfig.DungeonProcessState.Fighting
  elseif self.OwnerSystem.SubModuleConfig.DungeonProcessEvents.Quit == EventName then
    NextState = self.OwnerSystem.SubModuleConfig.DungeonProcessState.Leave
  elseif self.OwnerSystem.SubModuleConfig.DungeonProcessEvents.Timeout == EventName then
    NextState = self.OwnerSystem.SubModuleConfig.DungeonProcessState.Leave
  end
  _SP.Logger.Log(string.format("[DungeonProcessEnter]:HandleEvent, EventName=%d, NextState=%d", EventName, NextState))
  return NextState
end

function s_CSM_D_DungeonProcessState_Enter:OnDestroy()
  if self.DungeonEnterBattleHandle then
    _SP.NetWork:UnRegisterNetHandler(self.DungeonEnterBattleHandle)
    self.DungeonEnterBattleHandle = nil
  end
  local BattleFieldModule = _SP.ModuleManager:GetSubModule("BattleFieldModule")
  if nil ~= BattleFieldModule and nil ~= self.StartBattleFieldHandle then
    BattleFieldModule:UnregisterOnStartBattleField(self.StartBattleFieldHandle)
    self.StartBattleFieldHandle = nil
  end
end

function s_CSM_D_DungeonProcessState_Enter:OnEstablish()
  if not self.bNetWorkReady then
    _SP.Logger.Log("[DungeonProcessEnter]:OnEstablish")
    self:DungeonEnterBattleReq()
  end
end

function s_CSM_D_DungeonProcessState_Enter:DungeonEnterBattleReq()
  if _SP.NetWork:IsNetMode() then
    local Req = {
      battle_type = self.OwnerSystem.BattleType,
      battle_field_id = self.OwnerSystem.DungeonInfo.BattleFieldID or 0,
      battle_play_id = self.OwnerSystem.DungeonInfo.DungeonID or 0
    }
    _SP.Logger.Log(string.format("[DungeonProcessEnter]:Dungeon Enter BattleReq,battle fileld id:[%d],battle play id:[%s]", Req.battle_field_id, tostring(Req.battle_play_id)))
    _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_ENTER_BATTLE, Req, false)
  end
end

function s_CSM_D_DungeonProcessState_Enter:OnDungeonEnterBattleRsp(msg)
  if msg and 0 == msg.ret and msg.battle_uid ~= nil then
    _SP.Logger.Log(string.format("[DungeonProcessEnter]:OnDungeonEnterBattleRsp, Success, battle_uid:[%d]", msg.battle_uid))
    self.bNetWorkReady = true
    self.OwnerSystem.Battle_UID = msg.battle_uid
    self:DungeonEnterBattle()
  else
    _SP.Logger.Log("[DungeonProcessEnter]:OnDungeonEnterBattleRsp: Unknown")
    self.OwnerSystem:DoDungeonExit()
  end
end

function s_CSM_D_DungeonProcessState_Enter:DungeonEnterBattle()
  local NPCEnterBattleSubModule = _SP.ModuleManager:GetSubModule("NPCEnterBattle")
  if nil ~= NPCEnterBattleSubModule then
    local CurMonsterLevel
    if self.OwnerSystem.DungeonInfo.MonsterLevel > 0 then
      CurMonsterLevel = self.OwnerSystem.DungeonInfo.MonsterLevel
    end
    local CurContinuousFightCount = 1
    if nil ~= self.OwnerSystem.DungeonInfo.ContinuousTimes and self.OwnerSystem.DungeonInfo.ContinuousTimes > 1 then
      CurContinuousFightCount = self.OwnerSystem.DungeonInfo.ContinuousTimes
    end
    _SP.Logger.Log(string.format("[DungeonProcessEnter]:Dungeon Enter Battle, ContinuousFightCount:%d", CurContinuousFightCount))
    local FieldEffectCollectorModule = _SP.ModuleManager:GetSubModule("FieldEffectCollector")
    if nil ~= FieldEffectCollectorModule and nil ~= self.OwnerSystem.DungeonInfo.AffixID then
      FieldEffectCollectorModule:AddBattleFieldAffix(self.OwnerSystem.DungeonInfo.BattleFieldID, self.OwnerSystem.DungeonInfo.AffixID, "RepeatableDungeon")
      _SP.Logger.Log(string.format("[DungeonProcessEnter]:Dungeon Enter Battle, add affix,AffixID:%d", self.OwnerSystem.DungeonInfo.AffixID))
    end
    local BattleOverrideParam = {
      BattleAssetLoadHandle = self.OwnerSystem.DungeonInfo.BattleAssetLoadHandle,
      BattleAreaID = self.OwnerSystem.DungeonInfo.BattleAreaID,
      BattleFieldID = self.OwnerSystem.DungeonInfo.BattleFieldID,
      OverrideMonsterLevel = CurMonsterLevel,
      MonsterAttributeScaleID = self.OwnerSystem.DungeonInfo.MonsterAttributeScaleID,
      MonsterAttributeRateMap = self.OwnerSystem.DungeonInfo.MonsterAttributeRateMap,
      MonsterInBattleWave = self.OwnerSystem.DungeonInfo.MonsterInBattleWave,
      battleUniqueID = self.OwnerSystem.Battle_UID,
      ContinuousFightCount = CurContinuousFightCount
    }
    if self.OwnerSystem:IsDirectEntryBattle() then
      _SP.Logger.Log("[DungeonProcessEnter]:Dungeon Enter Battle, direct enter")
      NPCEnterBattleSubModule:StartBattleManual(BattleOverrideParam, true, false)
    else
      _SP.Logger.Log("[DungeonProcessEnter]:Dungeon Enter Battle, npc enter")
      NPCEnterBattleSubModule:StartBattle(BattleOverrideParam)
    end
  end
end

function s_CSM_D_DungeonProcessState_Enter:OnStartBattleField()
  _SP.Logger.Log("[DungeonProcessEnter]:on start battle field")
  if self.OwnerSystem:IsDirectEntryBattle() then
    local NPCEnterBattleSubModule = _SP.ModuleManager:GetSubModule("NPCEnterBattle")
    if nil ~= NPCEnterBattleSubModule then
      NPCEnterBattleSubModule:ReleaseManualWaiting_LockInput()
    end
  end
  self.bCompleted = true
  self.OwnerSystem.bInDungeonBattle = true
  self.OwnerSystem.OnDungeonBattleStart:Broadcast(self.OwnerSystem.DungeonInfo.BattleID)
end

return s_CSM_D_DungeonProcessState_Enter
