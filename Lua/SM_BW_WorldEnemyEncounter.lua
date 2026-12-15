local SM_BW_WorldEnemyEncounter = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_BW_WorldEnemyEncounter.SubModuleConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_WorldEnemyEncounter/SMC_BW_WorldEnemyEncounter"):New()
SM_BW_WorldEnemyEncounter.SystemListConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_WorldEnemyEncounter/SL_BW_WorldEnemyEncounter"):New()

function SM_BW_WorldEnemyEncounter:OverrideBattleFinishProcess(luaObj, InExecuteFunc, InCompleteQueryFunc)
  self:GetSubModuleSystem("WorldEnemyEncounter"):OverrideBattleFinishProcess(luaObj, InExecuteFunc, InCompleteQueryFunc)
end

function SM_BW_WorldEnemyEncounter:OverrideBattleEndProcess(luaObj, InFunc, InCompleteQueryFunc)
  self:GetSubModuleSystem("WorldEnemyEncounter"):OverrideBattleEndProcess(luaObj, InFunc, InCompleteQueryFunc)
end

function SM_BW_WorldEnemyEncounter:OverrideProcessOnBattleClear(luaObj, InFunc)
  self:GetSubModuleSystem("WorldEnemyEncounter"):OverrideProcessOnBattleClear(luaObj, InFunc)
end

function SM_BW_WorldEnemyEncounter:CanStartBattle()
  return self:GetSubModuleSystem("WorldEnemyEncounter"):CanStartBattle()
end

function SM_BW_WorldEnemyEncounter:IsInBattle()
  return self:GetSubModuleSystem("WorldEnemyEncounter"):IsInBattle()
end

function SM_BW_WorldEnemyEncounter:GetCurrentBattleState()
  return self:GetSubModuleSystem("WorldEnemyEncounter"):GetCurrentBattleState()
end

function SM_BW_WorldEnemyEncounter:GetCurrentBattleProtoIdentity()
  local SubSys = self:GetSubModuleSystem("WorldEnemyEncounter")
  if not SubSys then
    _SP.Logger.LogError("SM_BW_WorldEnemyEncounter:GetCurrentBattleProtoIdentity failed, WorldEnemyEncounter SubModuleSystem is nil")
    return 0, _SP.MsgEnum.EBattleType.ENM_BATTLE_TYPE_INVALID, 0
  end
  local ctx = SubSys.CurrentBattleContext
  if not ctx then
    _SP.Logger.LogError("SM_BW_WorldEnemyEncounter:GetCurrentBattleProtoIdentity failed, CurrentBattleContext is nil")
    return 0, _SP.MsgEnum.EBattleType.ENM_BATTLE_TYPE_INVALID, 0
  end
  local BattleUID = ctx.BattleUID or 0
  local BattleType = ctx.BattleType or _SP.MsgEnum.EBattleType.ENM_BATTLE_TYPE_INVALID
  local BattleFieldID = ctx.BattleFieldID or 0
  return BattleUID, BattleType, BattleFieldID
end

function SM_BW_WorldEnemyEncounter:GetCurrentBattleFlowType()
  return self:GetSubModuleSystem("WorldEnemyEncounter").CurrentBattleContext.BattleFlowType
end

function SM_BW_WorldEnemyEncounter:GetCurrentBattleExtraInfo()
  return self:GetSubModuleSystem("WorldEnemyEncounter").CurrentBattleContext.ExtraInfo
end

function SM_BW_WorldEnemyEncounter:RegisterOnWorldBattleStarted(luaObject, callback)
  return self:GetSubModuleSystem("WorldEnemyEncounter").OnBattleStartedDelegate:Register(luaObject, callback)
end

function SM_BW_WorldEnemyEncounter:UnRegisterOnWorldBattleStarted(handle)
  self:GetSubModuleSystem("WorldEnemyEncounter").OnBattleStartedDelegate:UnRegister(handle)
end

function SM_BW_WorldEnemyEncounter:RegisterOnWorldBattleFinished(luaObject, callback)
  return self:GetSubModuleSystem("WorldEnemyEncounter").OnBattleFinishedDelegate:Register(luaObject, callback)
end

function SM_BW_WorldEnemyEncounter:UnRegisterOnWorldBattleFinished(handle)
  self:GetSubModuleSystem("WorldEnemyEncounter").OnBattleFinishedDelegate:UnRegister(handle)
end

function SM_BW_WorldEnemyEncounter:RegisterOnWorldBattleEnded(luaObject, callback)
  return self:GetSubModuleSystem("WorldEnemyEncounter").OnBattleEndedDelegate:Register(luaObject, callback)
end

function SM_BW_WorldEnemyEncounter:UnRegisterOnWorldBattleEnded(handle)
  self:GetSubModuleSystem("WorldEnemyEncounter").OnBattleEndedDelegate:UnRegister(handle)
end

function SM_BW_WorldEnemyEncounter:GetPendingLeaveBattleUID()
  local SubSys = self:GetSubModuleSystem("WorldEnemyEncounter")
  if not SubSys then
    _SP.Logger.LogError("SM_BW_WorldEnemyEncounter:GetPendingLeaveBattleUID failed, WorldEnemyEncounter SubModuleSystem is nil")
    return 0
  end
  return SubSys:GetPendingLeaveBattleUID()
end

function SM_BW_WorldEnemyEncounter:RegisterOnWorldBattleLeaveConfirmed(luaObject, callback)
  local SubSys = self:GetSubModuleSystem("WorldEnemyEncounter")
  if not SubSys then
    _SP.Logger.LogError("SM_BW_WorldEnemyEncounter:RegisterOnWorldBattleLeaveConfirmed failed, WorldEnemyEncounter SubModuleSystem is nil")
    return -1
  end
  return SubSys.OnBattleLeaveConfirmedDelegate:Register(luaObject, callback)
end

function SM_BW_WorldEnemyEncounter:UnRegisterOnWorldBattleLeaveConfirmed(handle)
  local SubSys = self:GetSubModuleSystem("WorldEnemyEncounter")
  if not SubSys then
    _SP.Logger.LogError("SM_BW_WorldEnemyEncounter:UnRegisterOnWorldBattleLeaveConfirmed failed, WorldEnemyEncounter SubModuleSystem is nil")
    return
  end
  SubSys.OnBattleLeaveConfirmedDelegate:UnRegister(handle)
end

function SM_BW_WorldEnemyEncounter:TryStartBattle_Horde(BattleOverrideParam, BattleProcessPackage)
  BattleOverrideParam = BattleOverrideParam or {}
  local Result = self:GetSubModuleSystem("WorldEnemyEncounter"):TryStartBattle_Horde(BattleOverrideParam)
  if Result and BattleProcessPackage then
    if BattleProcessPackage.luaObj == nil then
      _SP.Logger.LogError("SM_BW_WorldEnemyEncounter:TryStartBattle_Horde BattleProcessPackage.luaObj is nil")
      return Result
    end
    _SP.Logger.LogFormat("SM_BW_WorldEnemyEncounter:TryStartBattle_Horde TryStartBattle_Horde success, overriding battle processes. BattleAreaID=%s, BattleFieldID=%s", tostring(BattleOverrideParam.BattleAreaID), tostring(BattleOverrideParam.BattleFieldID))
    self:GetSubModuleSystem("WorldEnemyEncounter"):OverrideCurrentBattleFinishProcess(BattleProcessPackage.luaObj, BattleProcessPackage.BattleFinishExecute, BattleProcessPackage.BattleFinishCompleteQuery)
    self:GetSubModuleSystem("WorldEnemyEncounter"):OverrideCurrentBattleEndProcess(BattleProcessPackage.luaObj, BattleProcessPackage.BattleEndExecute, BattleProcessPackage.BattleEndCompleteQuery)
  end
  return Result
end

function SM_BW_WorldEnemyEncounter:TryStartBattle_Expose(NPCInstID)
  _SP.Logger.LogFormat("SM_BW_WorldEnemyEncounter:TryStartBattle_Expose NPCInstID=%s", NPCInstID)
  return self:GetSubModuleSystem("WorldEnemyEncounter"):TryStartBattle_Expose(NPCInstID)
end

function SM_BW_WorldEnemyEncounter:TryStartBattle_Patrol(NPCInstID, bIsExpose)
  _SP.Logger.LogFormat("SM_BW_WorldEnemyEncounter:TryStartBattle_Patrol NPCInstID=%s, bIsExpose=%s", NPCInstID, tostring(bIsExpose))
  return self:GetSubModuleSystem("WorldEnemyEncounter"):TryStartBattle_Patrol(NPCInstID, bIsExpose)
end

function SM_BW_WorldEnemyEncounter:TryStartBattle_Boss(BattleOverrideParam, bNeedLockInput, bHoldingStartBattle)
  BattleOverrideParam = BattleOverrideParam or {}
  local SubSys = self:GetSubModuleSystem("WorldEnemyEncounter")
  if not SubSys then
    _SP.Logger.LogError("SM_BW_WorldEnemyEncounter:TryStartBattle_Boss failed, WorldEnemyEncounter SubModuleSystem is nil")
    return false
  end
  local bResult = SubSys:TryStartBattle_Boss(BattleOverrideParam, bNeedLockInput, bHoldingStartBattle)
  _SP.Logger.LogFormat("SM_BW_WorldEnemyEncounter:TryStartBattle_Boss BattleAreaID=%s, BattleFieldID=%s, bNeedLockInput=%s, bHoldingStartBattle=%s, Result=%s", tostring(BattleOverrideParam.BattleAreaID), tostring(BattleOverrideParam.BattleFieldID), tostring(bNeedLockInput), tostring(bHoldingStartBattle), tostring(bResult))
  return bResult
end

function SM_BW_WorldEnemyEncounter:TryStartBattle_WorldBoss(BattleOverrideParam, TimeLimit)
  BattleOverrideParam = BattleOverrideParam or {}
  _SP.Logger.LogFormat("SM_BW_WorldEnemyEncounter:TryStartBattle_WorldBoss BattleAreaID=%s, TimeLimit=%s", tostring(BattleOverrideParam.BattleAreaID), TimeLimit)
  return self:GetSubModuleSystem("WorldEnemyEncounter"):TryStartBattle_WorldBoss(BattleOverrideParam, TimeLimit)
end

function SM_BW_WorldEnemyEncounter:TryStartBattle_WorldDungeon(BattleOverrideParam, bNeedLockInput, bHoldingStartBattle)
  BattleOverrideParam = BattleOverrideParam or {}
  local SubSys = self:GetSubModuleSystem("WorldEnemyEncounter")
  if not SubSys then
    _SP.Logger.LogError("SM_BW_WorldEnemyEncounter:TryStartBattle_WorldDungeon failed, WorldEnemyEncounter SubModuleSystem is nil")
    return false
  end
  local bResult = SubSys:TryStartBattle_WorldDungeon(BattleOverrideParam, bNeedLockInput, bHoldingStartBattle)
  _SP.Logger.LogFormat("SM_BW_WorldEnemyEncounter:TryStartBattle_WorldDungeon BattleAreaID=%s, BattleFieldID=%s, OverrideMonsterLevel=%s, bNeedLockInput=%s, bHoldingStartBattle=%s, Result=%s", tostring(BattleOverrideParam.BattleAreaID), tostring(BattleOverrideParam.BattleFieldID), tostring(BattleOverrideParam.OverrideMonsterLevel), tostring(bNeedLockInput), tostring(bHoldingStartBattle), tostring(bResult))
  return bResult
end

function SM_BW_WorldEnemyEncounter:TryStartBattle_PatrolDungeon(ClusterID, ClusterType, BattleOverrideParam)
  BattleOverrideParam = BattleOverrideParam or {}
  _SP.Logger.LogFormat("SM_BW_WorldEnemyEncounter:TryStartBattle_PatrolDungeon ClusterID=%s, ClusterType=%s, BattleFieldID=%s, OverrideMonsterLevel=%s", ClusterID, ClusterType, tostring(BattleOverrideParam.BattleFieldID), tostring(BattleOverrideParam.OverrideMonsterLevel))
  return self:GetSubModuleSystem("WorldEnemyEncounter"):TryStartBattle_PatrolDungeon(ClusterID, ClusterType, BattleOverrideParam)
end

function SM_BW_WorldEnemyEncounter:TryStartBattle_Task(BattleOverrideParam)
  BattleOverrideParam = BattleOverrideParam or {}
  _SP.Logger.LogFormat("SM_BW_WorldEnemyEncounter:TryStartBattle_Task BattleAreaID=%s, BattleFieldID=%s", tostring(BattleOverrideParam.BattleAreaID), tostring(BattleOverrideParam.BattleFieldID))
  return self:GetSubModuleSystem("WorldEnemyEncounter"):TryStartBattle_Task(BattleOverrideParam)
end

function SM_BW_WorldEnemyEncounter:TryStartBattle_ScenarioBattle(BattleOverrideParam)
  BattleOverrideParam = BattleOverrideParam or {}
  _SP.Logger.LogFormat("SM_BW_WorldEnemyEncounter:TryStartBattle_ScenarioBattle BattleAreaID=%s, BattleFieldID=%s", tostring(BattleOverrideParam.BattleAreaID), tostring(BattleOverrideParam.BattleFieldID))
  return self:GetSubModuleSystem("WorldEnemyEncounter"):TryStartBattle_ScenarioBattle(BattleOverrideParam)
end

function SM_BW_WorldEnemyEncounter:GM_TogglePatrolEncounterAvailable()
  return self:GetSubModuleSystem("EnemyDetector"):GM_TogglePatrolEncounterAvailable()
end

function SM_BW_WorldEnemyEncounter:RegisterOnSelectableTargetStateChange(luaObject, callback)
  return self:GetSubModuleSystem("EnemyDetector").OnSelectableTargetStateChangeDelegate:Register(luaObject, callback)
end

function SM_BW_WorldEnemyEncounter:UnRegisterOnSelectableTargetStateChange(handle)
  self:GetSubModuleSystem("EnemyDetector").OnSelectableTargetStateChangeDelegate:UnRegister(handle)
end

function SM_BW_WorldEnemyEncounter:OnInitialize(MainModuleConfig)
end

function SM_BW_WorldEnemyEncounter:OnUnInitialize()
end

function SM_BW_WorldEnemyEncounter:NeedAutoTickSystem()
  return true
end

return SM_BW_WorldEnemyEncounter
