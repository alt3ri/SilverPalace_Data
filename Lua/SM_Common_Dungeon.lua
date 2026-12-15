local SM_Common_Dungeon = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_Dungeon.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_Dungeon/SMC_Common_Dungeon"):New()
SM_Common_Dungeon.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_Dungeon/SL_Common_Dungeon"):New()

function SM_Common_Dungeon:OnConstruct(MainModuleConfig)
end

function SM_Common_Dungeon:OnInitialize(MainModuleConfig)
end

function SM_Common_Dungeon:OnUnInitialize()
end

function SM_Common_Dungeon:GetDungeonProcessSystem()
  return self:GetSubModuleSystem("DungeonProcessSystem")
end

function SM_Common_Dungeon:GetAbyssGameplaySystem()
  return self:GetSubModuleSystem("AbyssGamplaySystem")
end

function SM_Common_Dungeon:GetRepeatableDungeonGameplaySystem()
  return self:GetSubModuleSystem("RepeatableDungeonGameplaySystem")
end

function SM_Common_Dungeon:GetCharacterTrialGameplaySystem()
  return self:GetSubModuleSystem("CharacterTrialGameplay")
end

function SM_Common_Dungeon:StartDungeonBattle()
  local System = self:GetRepeatableDungeonGameplaySystem()
  if nil ~= System then
    System:StartDungeonBattle()
  end
end

function SM_Common_Dungeon:GetDungeonTypeByID(DungeonID)
  return self:GetCharacterTrialGameplaySystem():GetDungeonTypeByID(DungeonID)
end

function SM_Common_Dungeon:GetCurrentCharacterTrialInfo()
  local System = self:GetCharacterTrialGameplaySystem()
  if nil ~= System then
    return System:GetCurrentCharacterTrialInfo()
  end
  return nil
end

function SM_Common_Dungeon:IsCharacterTrialDungeon()
  local System = self:GetCharacterTrialGameplaySystem()
  if nil ~= System then
    return System:IsCharacterTrialDungeon()
  end
  return false
end

function SM_Common_Dungeon:RegisterDungeonBattleStart(luaobject, callback, ...)
  local System = self:GetRepeatableDungeonGameplaySystem()
  if nil ~= System then
    return System:RegisterDungeonBattleStart(luaobject, callback, ...)
  else
    _SP.Logger.LogWarn(string.format("SM_Common_Dungeon:RegisterDungeonBattleStart, system is nil"))
    return nil
  end
end

function SM_Common_Dungeon:RegisterDungeonBattleEnd(luaobject, callback, ...)
  local System = self:GetRepeatableDungeonGameplaySystem()
  if nil ~= System then
    return System:RegisterDungeonBattleEnd(luaobject, callback, ...)
  else
    _SP.Logger.LogWarn(string.format("SM_Common_Dungeon:RegisterDungeonBattleEnd, system is nil"))
    return nil
  end
end

function SM_Common_Dungeon:RegisterDungeonsEnterAlready(luaobject, callback, ...)
  local System = self:GetRepeatableDungeonGameplaySystem()
  if nil ~= System then
    return System:RegisterDungeonsEnterAlready(luaobject, callback, ...)
  else
    _SP.Logger.LogWarn(string.format("SM_Common_Dungeon:RegisterDungeonsEnterAlready, system is nil"))
    return nil
  end
end

function SM_Common_Dungeon:RegisterDungeonExit(luaobject, callback, ...)
  local System = self:GetRepeatableDungeonGameplaySystem()
  if nil ~= System then
    return System:RegisterDungeonExit(luaobject, callback, ...)
  else
    _SP.Logger.LogWarn(string.format("SM_Common_Dungeon:RegisterDungeonExit, system is nil"))
    return nil
  end
end

function SM_Common_Dungeon:RegisterDungeonFinish(luaobject, callback, ...)
  local System = self:GetRepeatableDungeonGameplaySystem()
  if nil ~= System then
    return System:RegisterDungeonFinish(luaobject, callback, ...)
  else
    _SP.Logger.LogWarn(string.format("SM_Common_Dungeon:RegisterDungeonFinish, system is nil"))
    return nil
  end
end

function SM_Common_Dungeon:RegisterAbyssBattleStart(luaobject, callback, ...)
  local System = self:GetAbyssGameplaySystem()
  if nil ~= System then
    return System:RegisterAbyssBattleStart(luaobject, callback, ...)
  else
    _SP.Logger.LogWarn(string.format("SM_Common_Dungeon:RegisterAbyssBattleStart, system is nil"))
    return nil
  end
end

function SM_Common_Dungeon:RegisterAbyssBattleEnd(luaobject, callback, ...)
  local System = self:GetAbyssGameplaySystem()
  if nil ~= System then
    return System:RegisterAbyssBattleEnd(luaobject, callback, ...)
  else
    _SP.Logger.LogWarn(string.format("SM_Common_Dungeon:RegisterAbyssBattleEnd, system is nil"))
    return nil
  end
end

function SM_Common_Dungeon:RegisterAbyssProcessUpdate(luaobject, callback, ...)
  local System = self:GetAbyssGameplaySystem()
  if nil ~= System then
    return System:RegisterAbyssProcessUpdate(luaobject, callback, ...)
  else
    _SP.Logger.LogWarn(string.format("SM_Common_Dungeon:RegisterAbyssProcessUpdate, system is nil"))
    return nil
  end
end

function SM_Common_Dungeon:RegisterAbyssTargetFailed(luaobject, callback, ...)
  local System = self:GetAbyssGameplaySystem()
  if nil ~= System then
    return System:RegisterAbyssTargetFailed(luaobject, callback, ...)
  else
    _SP.Logger.LogWarn(string.format("SM_Common_Dungeon:RegisterAbyssTargetFailed, system is nil"))
    return nil
  end
end

function SM_Common_Dungeon:UnRegisterDungeonBattleStart(BindID)
  local System = self:GetRepeatableDungeonGameplaySystem()
  if nil ~= System then
    System:UnRegisterDungeonBattleStart(BindID)
  else
    _SP.Logger.LogWarn(string.format("SM_Common_Dungeon:UnRegisterDungeonBattleStart, system is nil"))
  end
end

function SM_Common_Dungeon:UnRegisterDungeonBattleEnd(BindID)
  local System = self:GetRepeatableDungeonGameplaySystem()
  if nil ~= System then
    System:UnRegisterDungeonBattleEnd(BindID)
  else
    _SP.Logger.LogWarn(string.format("SM_Common_Dungeon:UnRegisterDungeonBattleEnd, system is nil"))
  end
end

function SM_Common_Dungeon:UnRegisterDungeonsEnterAlready(BindID)
  local System = self:GetRepeatableDungeonGameplaySystem()
  if nil ~= System then
    System:UnRegisterDungeonsEnterAlready(BindID)
  else
    _SP.Logger.LogWarn(string.format("SM_Common_Dungeon:UnRegisterDungeonsEnterAlready, system is nil"))
  end
end

function SM_Common_Dungeon:UnRegisterDungeonExit(BindID)
  local System = self:GetRepeatableDungeonGameplaySystem()
  if nil ~= System then
    System:UnRegisterDungeonExit(BindID)
  else
    _SP.Logger.LogWarn(string.format("SM_Common_Dungeon:UnRegisterDungeonExit, system is nil"))
  end
end

function SM_Common_Dungeon:UnRegisterDungeonFinish(BindID)
  local System = self:GetRepeatableDungeonGameplaySystem()
  if nil ~= System then
    System:UnRegisterDungeonFinish(BindID)
  else
    _SP.Logger.LogWarn(string.format("SM_Common_Dungeon:UnRegisterDungeonFinish, system is nil"))
  end
end

function SM_Common_Dungeon:UnRegisterAbyssBattleStart(BindID)
  local System = self:GetAbyssGameplaySystem()
  if nil ~= System then
    System:UnRegisterAbyssBattleStart(BindID)
  else
    _SP.Logger.LogWarn(string.format("SM_Common_Dungeon:UnRegisterAbyssBattleStart, system is nil"))
  end
end

function SM_Common_Dungeon:UnRegisterAbyssBattleEnd(BindID)
  local System = self:GetAbyssGameplaySystem()
  if nil ~= System then
    System:UnRegisterAbyssBattleEnd(BindID)
  else
    _SP.Logger.LogWarn(string.format("SM_Common_Dungeon:UnRegisterAbyssBattleEnd, system is nil"))
  end
end

function SM_Common_Dungeon:UnRegisterAbyssProcessUpdate(BindID)
  local System = self:GetAbyssGameplaySystem()
  if nil ~= System then
    System:UnRegisterAbyssProcessUpdate(BindID)
  else
    _SP.Logger.LogWarn(string.format("SM_Common_Dungeon:UnRegisterAbyssProcessUpdate, system is nil"))
  end
end

function SM_Common_Dungeon:UnRegisterAbyssTargetFailed(BindID)
  local System = self:GetAbyssGameplaySystem()
  if nil ~= System then
    System:UnRegisterAbyssTargetFailed(BindID)
  else
    _SP.Logger.LogWarn(string.format("SM_Common_Dungeon:UnRegisterAbyssTargetFailed, system is nil"))
  end
end

function SM_Common_Dungeon:RegisterDungeonRechallenge(luaobject, callback, ...)
  local System = self:GetRepeatableDungeonGameplaySystem()
  if nil ~= System then
    return System:RegisterDungeonRechallenge(luaobject, callback, ...)
  else
    return -1
  end
end

function SM_Common_Dungeon:UnRegisterDungeonRechalenge(BindID)
  local System = self:GetRepeatableDungeonGameplaySystem()
  if nil ~= System then
    System:UnRegisterDungeonRechalenge(BindID)
  end
end

function SM_Common_Dungeon:RegisterCharacterTrialEnterAlready(luaobject, callback, ...)
  return self:GetCharacterTrialGameplaySystem():RegisterCharacterTrialEnterAlready(luaobject, callback, ...)
end

function SM_Common_Dungeon:UnRegisterCharacterTrialEnterAlready(BindID)
  self:GetCharacterTrialGameplaySystem():UnRegisterCharacterTrialEnterAlready(BindID)
end

function SM_Common_Dungeon:RegisterCharacterTrialBattleStart(luaobject, callback, ...)
  return self:GetCharacterTrialGameplaySystem():RegisterCharacterTrialBattleStart(luaobject, callback, ...)
end

function SM_Common_Dungeon:UnRegisterCharacterTrialBattleStart(BindID)
  self:GetCharacterTrialGameplaySystem():UnRegisterCharacterTrialBattleStart(BindID)
end

function SM_Common_Dungeon:RegisterCharacterTrialBattleEnd(luaobject, callback, ...)
  local System = self:GetCharacterTrialGameplaySystem()
  if nil ~= System then
    return System:RegisterCharacterTrialBattleEnd(luaobject, callback, ...)
  end
end

function SM_Common_Dungeon:UnRegisterCharacterTrialBattleEnd(BindID)
  local System = self:GetCharacterTrialGameplaySystem()
  if nil ~= System then
    System:UnRegisterCharacterTrialBattleEnd(BindID)
  end
end

function SM_Common_Dungeon:RegisterCharacterTrialNPCShow(luaobject, callback, ...)
  local System = self:GetCharacterTrialGameplaySystem()
  if nil ~= System then
    return System:RegisterNPCShowFinish(luaobject, callback, ...)
  end
end

function SM_Common_Dungeon:UnRegisterCharacterTrialNPCShow(BindID)
  local System = self:GetCharacterTrialGameplaySystem()
  if nil ~= System then
    System:UnRegisterNPCShowFinish(BindID)
  end
end

function SM_Common_Dungeon:RegisterCharacterTrialRechallenge(luaobject, callback, ...)
  local System = self:GetCharacterTrialGameplaySystem()
  if nil ~= System then
    return System:RegisterCharacterTrialRechallenge(luaobject, callback, ...)
  end
end

function SM_Common_Dungeon:UnRegisterCharacterTrialRechallenge(BindID)
  local System = self:GetCharacterTrialGameplaySystem()
  if nil ~= System then
    System:UnRegisterCharacterTrialRechallenge(BindID)
  end
end

function SM_Common_Dungeon:SetDungeonSettlementForSpecificity(luaObj, func, UIParam)
  local System = self:GetDungeonProcessSystem()
  if nil ~= System then
    System:SetDungeonSettlementForSpecificity(luaObj, func, UIParam)
  else
    _SP.Logger.LogWarn(string.format("SM_Common_Dungeon:SetDungeonSettlementForSpecificity, system is nil"))
  end
end

function SM_Common_Dungeon:SetDungeonSettlementForMainModule(luaObj, func, UIParam)
  local System = self:GetDungeonProcessSystem()
  if nil ~= System then
    System:SetDungeonSettlementForMainModule(luaObj, func, UIParam)
  else
    _SP.Logger.LogWarn(string.format("SM_Common_Dungeon:SetDungeonSettlementForMainModule, system is nil"))
  end
end

function SM_Common_Dungeon:GetDungeonTotalTimerData()
  local System = self:GetDungeonProcessSystem()
  if nil ~= System then
    return System:GetDungeonTotalTimerData()
  else
    _SP.Logger.LogWarn(string.format("SM_Common_Dungeon:GetDungeonTotalTimerData, system is nil"))
    return nil, nil
  end
end

function SM_Common_Dungeon:GetDungeonCurrentBattleTimerData()
  local System = self:GetDungeonProcessSystem()
  if nil ~= System then
    return System:GetDungeonCurrentBattleTimerData()
  else
    _SP.Logger.LogWarn(string.format("SM_Common_Dungeon:GetDungeonCurrentBattleTimerData, system is nil"))
    return nil
  end
end

function SM_Common_Dungeon:PauseResumeDungeonDebug(bPause)
  local System = self:GetDungeonProcessSystem()
  if nil ~= System then
    System:PauseResumeDungeonDebug(bPause)
  else
    _SP.Logger.LogWarn(string.format("SM_Common_Dungeon:PauseResumeDungeonDebug, system is nil"))
  end
end

function SM_Common_Dungeon:GetCurrentAbyssInfo()
  return self:GetAbyssGameplaySystem():GetCurrentAbyssInfo()
end

function SM_Common_Dungeon:IsAbyssType()
  return self:GetAbyssGameplaySystem():IsAbyssType()
end

function SM_Common_Dungeon:GetCurrentBattleID()
  local System = self:GetDungeonProcessSystem()
  if nil ~= System then
    return System:GetCurrentBattleID()
  else
    _SP.Logger.LogWarn(string.format("SM_Common_Dungeon:GetCurrentBattleID, System is nil"))
    return nil
  end
end

function SM_Common_Dungeon:ForceExitDungeon()
  local System = self:GetRepeatableDungeonGameplaySystem()
  if nil ~= System then
    System:Debug_RDS_ForceExit()
  else
    _SP.Logger.LogWarn(string.format("SM_Common_Dungeon:ForceExitDungeon, system is nil"))
  end
end

function SM_Common_Dungeon:DebugStartCharacterTraining()
  self:GetCharacterTrialGameplaySystem():DebugStartCharacterTraining()
end

function SM_Common_Dungeon:DebugStartRealBattle()
  self:GetCharacterTrialGameplaySystem():DebugStartRealBattle()
end

function SM_Common_Dungeon:DebugExitCharacterTrialDungeon()
  self:GetCharacterTrialGameplaySystem():DealExit()
end

function SM_Common_Dungeon:ReChallenge()
  local System = self:GetRepeatableDungeonGameplaySystem()
  if nil ~= System then
    System:ReChallengeImp()
  end
end

function SM_Common_Dungeon:GetCurrentDungeonID()
  local System = self:GetRepeatableDungeonGameplaySystem()
  if nil ~= System then
    return System:GetCurrentDungeonID()
  end
  return -1
end

function SM_Common_Dungeon:RestartCombatTutorialBattle()
  return self:GetCharacterTrialGameplaySystem():RestartCombatTutorialBattle()
end

function SM_Common_Dungeon:Debug_RDS_Rechallenge()
  local System = self:GetRepeatableDungeonGameplaySystem()
  if nil ~= System then
    System:Debug_RDS_Rechallenge()
  end
end

return SM_Common_Dungeon
