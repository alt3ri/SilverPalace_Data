local s_CSM_D_DungeonProcessState_Fighting = _SP.MakeClass("Module/CommonSubModule/SubModule_Dungeon/ModuleSystem/ProcessSystem/s_CSM_D_DungeonProcessState_Base")

function s_CSM_D_DungeonProcessState_Fighting:OnConstruct(OwnerSystem)
  self.Super.Super:OnConstruct(OwnerSystem)
  self.State = self.OwnerSystem.SubModuleConfig.DungeonProcessState.Fighting
  self.Name = "DungeonProcessState_Fighting"
  self.CurrentStartBattlePrepareTime = 0
  self.DungeonUIDispatcherModule = _SP.ModuleManager:GetSubModule("DungeonUIDispatcher")
  self.BattleFieldSubModule = _SP.ModuleManager:GetSubModule("BattleFieldModule")
  local BattleMonsterModule = _SP.ModuleManager:GetSubModule("BattleMonsterSubModule")
  if nil ~= BattleMonsterModule then
    self.OnBattleMonsterSpawnHandel = BattleMonsterModule:RegisterOnBattleMonsterSpawn(self, self.OnBattleMonsterSpawn)
    self.OnBattleMonsterDiedHandel = BattleMonsterModule:RegisterOnBattleMonsterDied(self, self.OnBattleMonsterDie)
  end
  if self.BattleFieldSubModule ~= nil then
    self.FinishBattleFieldHandle = self.BattleFieldSubModule:RegisterOnFinishBattleField(self, self.OnFinishBattleField)
  end
  local NPCEnterBattleSubModule = _SP.ModuleManager:GetSubModule("NPCEnterBattle")
  if NPCEnterBattleSubModule then
    self.AllCharacterDeadInBattleHandle = NPCEnterBattleSubModule:RegisterOnAllCharacterDeadInBattle(self, self.OnAllRolesDieBegin)
  end
  self.DungeonStartBattleHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_START_BATTLE.cmd, self, self.OnDungeonStartBattleRsp)
end

function s_CSM_D_DungeonProcessState_Fighting:OnEnter()
  _SP.Logger.Log("[DungeonProcessFight]:Enter")
  self:StartFighting()
end

function s_CSM_D_DungeonProcessState_Fighting:OnExit()
  _SP.Logger.Log("[DungeonProcessFight]:exit")
  self.bCompleted = false
  self.CurrentStartBattlePrepareTime = 0
end

function s_CSM_D_DungeonProcessState_Fighting:OnTick(DeltaTime)
  if self.CurrentStartBattlePrepareTime <= _SP.CommonDefine.StartBattlePrepareTime then
    self.CurrentStartBattlePrepareTime = self.CurrentStartBattlePrepareTime + DeltaTime
    return
  end
  self.OwnerSystem.DungeonBattleDeltaTime = self.OwnerSystem.DungeonBattleDeltaTime + DeltaTime
  local CurrentBattleTime = self.OwnerSystem:GetCurrentBattleTimeSpan()
  CurrentBattleTime = CurrentBattleTime >= 0 and CurrentBattleTime or 0
  if self.OwnerSystem.DungeonUIDispatcherModule ~= nil then
    self.OwnerSystem.DungeonUIDispatcherModule:DispatchEvent(self.OwnerSystem.DungeonUIDispatcherModule.EventEnum.SetDungeonCountDownTime, CurrentBattleTime)
  end
end

function s_CSM_D_DungeonProcessState_Fighting:HandleEvent(EventName)
  local NextState = self.OwnerSystem.SubModuleConfig.DungeonProcessState.None
  if self.OwnerSystem.SubModuleConfig.DungeonProcessEvents.NextState == EventName then
    NextState = self.OwnerSystem.SubModuleConfig.DungeonProcessState.Leave
  elseif self.OwnerSystem.SubModuleConfig.DungeonProcessEvents.Quit == EventName then
    NextState = self.OwnerSystem.SubModuleConfig.DungeonProcessState.Leave
  elseif self.OwnerSystem.SubModuleConfig.DungeonProcessEvents.Timeout == EventName then
    NextState = self.OwnerSystem.SubModuleConfig.DungeonProcessState.Leave
  elseif self.OwnerSystem.SubModuleConfig.DungeonProcessEvents.TeamDeath == EventName then
    NextState = self.OwnerSystem.SubModuleConfig.DungeonProcessState.Leave
  end
  _SP.Logger.Log(string.format("[DungeonProcessFight]:Handle Event, EventName=%d, NextState=%d", EventName, NextState))
  return NextState
end

function s_CSM_D_DungeonProcessState_Fighting:OnDestroy()
  local BattleMonsterModule = _SP.ModuleManager:GetSubModule("BattleMonsterSubModule")
  if nil ~= BattleMonsterModule then
    if self.OnBattleMonsterSpawnHandel then
      BattleMonsterModule:UnregisterOnBattleMonsterSpawn(self.OnBattleMonsterSpawnHandel)
      self.OnBattleMonsterSpawnHandel = nil
    end
    if self.OnBattleMonsterDiedHandel then
      BattleMonsterModule:UnregisterOnBattleMonsterDied(self.OnBattleMonsterDiedHandel)
      self.OnBattleMonsterDiedHandel = nil
    end
  end
  if nil ~= self.BattleFieldSubModule and nil ~= self.FinishBattleFieldHandle then
    self.BattleFieldSubModule:UnregisterOnFinishBattleField(self.FinishBattleFieldHandle)
    self.FinishBattleFieldHandle = nil
  end
  local NPCEnterBattleSubModule = _SP.ModuleManager:GetSubModule("NPCEnterBattle")
  if NPCEnterBattleSubModule and nil ~= self.AllCharacterDeadInBattleHandle then
    NPCEnterBattleSubModule:UnRegisterOnAllCharacterDeadInBattle(self.AllCharacterDeadInBattleHandle)
    self.AllCharacterDeadInBattleHandle = nil
  end
  if nil ~= self.DungeonStartBattleHandle then
    _SP.NetWork:UnRegisterNetHandler(self.DungeonStartBattleHandle)
    self.DungeonStartBattleHandle = nil
  end
end

function s_CSM_D_DungeonProcessState_Fighting:StartFighting()
  self.OwnerSystem.DungeonBattleDeltaTime = self.OwnerSystem.DungeonInfo.BattleStartTime
  if self.OwnerSystem.DungeonUIDispatcherModule ~= nil then
    self.OwnerSystem.DungeonUIDispatcherModule:DispatchEvent(self.OwnerSystem.DungeonUIDispatcherModule.EventEnum.SetDungeonCountDownTimeVisibility, true)
    self.OwnerSystem.DungeonUIDispatcherModule:DispatchEvent(self.OwnerSystem.DungeonUIDispatcherModule.EventEnum.SetDungeonCountDownTime, self.OwnerSystem:GetCurrentBattleTimeSpan())
  end
  self:DungeonStartBattleReq()
  self:OnBattleMonsterDie()
end

function s_CSM_D_DungeonProcessState_Fighting:DungeonStartBattleReq()
  if _SP.NetWork:IsNetMode() then
    local BattleKey = 0
    if self.OwnerSystem.DungeonInfo ~= nil and nil ~= self.OwnerSystem.DungeonInfo.BattleAssetLoadHandle then
      BattleKey = self.OwnerSystem.DungeonInfo.BattleAssetLoadHandle
    end
    if 0 == BattleKey and nil ~= self.BattleFieldSubModule then
      BattleKey = self.BattleFieldSubModule:GetCurrentAssetLoadHandle() or 0
    end
    local Req = {
      battle_type = self.OwnerSystem.BattleType,
      battle_field_id = self.OwnerSystem.DungeonInfo.BattleFieldID,
      battle_uid = self.OwnerSystem.Battle_UID,
      battle_key = BattleKey
    }
    _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_START_BATTLE, Req, false)
    _SP.Logger.Log(string.format("[DungeonProcessFight]:Dungeon Start Battle Req, battle_uid:[%d], battle_key:[%s]", self.OwnerSystem.Battle_UID, tostring(BattleKey)))
  end
end

function s_CSM_D_DungeonProcessState_Fighting:OnDungeonStartBattleRsp(msg)
  if nil == msg or nil == msg.ret then
    _SP.Logger.LogWarn(string.format("[DungeonProcessFight]:On Dungeon Start BattleRsp, msg is nil"))
    self.OwnerSystem:DoDungeonExit()
    return
  end
  if 0 == msg.ret then
    _SP.Logger.Log("[DungeonProcessFight]:On Dungeon StartBattle Rsp: Success")
  else
    _SP.Logger.Log("[DungeonProcessFight]:On Dungeon Start BattleRsp: Unknown ret:[%d]", msg.ret)
    self.OwnerSystem:DoDungeonExit()
  end
end

function s_CSM_D_DungeonProcessState_Fighting:OnBattleMonsterSpawn()
  if self.DungeonUIDispatcherModule then
    self.DungeonUIDispatcherModule:DispatchEvent(self.DungeonUIDispatcherModule.EventEnum.SetDungeonTargetTextParam, self:GetKilledMonsterNumOfCurrentBattleLevel(), self:GetMonsterNumOfCurrentBattleLevel())
  end
end

function s_CSM_D_DungeonProcessState_Fighting:OnBattleMonsterDie()
  if self.DungeonUIDispatcherModule then
    self.DungeonUIDispatcherModule:DispatchEvent(self.DungeonUIDispatcherModule.EventEnum.SetDungeonTargetTextParam, self:GetKilledMonsterNumOfCurrentBattleLevel(), self:GetMonsterNumOfCurrentBattleLevel())
    self.OwnerSystem:SetKilledMonsterIDs(self.BattleFieldSubModule:GetAllKilledMonsters())
  end
end

function s_CSM_D_DungeonProcessState_Fighting:GetMonsterNumOfCurrentBattleLevel()
  local MonsterNum = 0
  if self.BattleFieldSubModule then
    MonsterNum = self.BattleFieldSubModule:GetMonsterNumOfCurrentBattleLevel()
  end
  return MonsterNum
end

function s_CSM_D_DungeonProcessState_Fighting:GetKilledMonsterNumOfCurrentBattleLevel()
  local MonsterNum = 0
  if self.BattleFieldSubModule then
    MonsterNum = self.BattleFieldSubModule:GetKilledMonsterNumOfCurrentBattleLevel()
  end
  return MonsterNum
end

function s_CSM_D_DungeonProcessState_Fighting:OnFinishBattleField()
  local CharacterInfo = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  if not CharacterInfo:HasAnyHealthyCharacter_CPP() then
    _SP.Logger.LogWarn("[DungeonProcessFight]:no healthy character")
    return
  end
  _SP.Logger.Log("[DungeonProcessFight]:finish battle field")
  self.OwnerSystem:SetKilledMonsterIDs(self.BattleFieldSubModule:GetAllKilledMonsters())
  if self.OwnerSystem.DungeonUIDispatcherModule ~= nil then
    self.OwnerSystem.DungeonUIDispatcherModule:DispatchEvent(self.OwnerSystem.DungeonUIDispatcherModule.EventEnum.SetDungeonCountDownTimeVisibility, false)
  end
  self.OwnerSystem:PauseResumeDungeon(true)
  self.bCompleted = true
  self.OwnerSystem.OnDungeonBattleEnd:Broadcast(self.OwnerSystem.DungeonInfo.BattleID)
end

function s_CSM_D_DungeonProcessState_Fighting:OnAllRolesDieBegin()
  _SP.Logger.Log("[DungeonProcessFight]:all roles died")
  self.OwnerSystem.BattleResultType = _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_DEAD_FAIL
  self.OwnerSystem:PauseResumeDungeon(true)
  self.bCompleted = true
  self.OwnerSystem.OnDungeonBattleEnd:Broadcast(self.OwnerSystem.DungeonInfo.BattleID)
end

return s_CSM_D_DungeonProcessState_Fighting
