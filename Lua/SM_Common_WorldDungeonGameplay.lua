local SM_Common_WorldDungeonGameplay = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_WorldDungeonGameplay.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_WorldDungeonGameplay/SMC_Common_WorldDungeonGameplay"):New()
SM_Common_WorldDungeonGameplay.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_WorldDungeonGameplay/SL_Common_WorldDungeonGameplay"):New()

function SM_Common_WorldDungeonGameplay:OnConstruct(MainModuleConfig)
end

function SM_Common_WorldDungeonGameplay:OnInitialize(MainModuleConfig)
end

function SM_Common_WorldDungeonGameplay:OnUnInitialize()
end

function SM_Common_WorldDungeonGameplay:StartWorldRepeatableDungeon(DungeonID, DungeonBattleInfo, ContinuousFightCount)
  self.SubSystems.WorldRepeatableDungeonsGameplaySystem:StartWorldRepeatableDungeon(DungeonID, DungeonBattleInfo, ContinuousFightCount)
end

function SM_Common_WorldDungeonGameplay:StartCustomBattle(CustomBattleID)
  self.SubSystems.WorldRepeatableDungeonsGameplaySystem:StartCustomBattle(CustomBattleID)
end

function SM_Common_WorldDungeonGameplay:RegisterOnWorldRepeatableDungeonPreStartBattle(luaobject, callback, ...)
  return self.SubSystems.WorldRepeatableDungeonsGameplaySystem.OnPreStartBattle:Register(luaobject, callback, ...)
end

function SM_Common_WorldDungeonGameplay:UnregisterOnWorldRepeatableDungeonPreStartBattle(bindID)
  self.SubSystems.WorldRepeatableDungeonsGameplaySystem.OnPreStartBattle:UnRegister(bindID)
end

function SM_Common_WorldDungeonGameplay:RegisterOnWorldRepeatableDungeonStart(luaobject, callback, ...)
  return self.SubSystems.WorldRepeatableDungeonsGameplaySystem.OnDungeonStart:Register(luaobject, callback, ...)
end

function SM_Common_WorldDungeonGameplay:UnregisterOnWorldRepeatableDungeonStart(bindID)
  self.SubSystems.WorldRepeatableDungeonsGameplaySystem.OnDungeonStart:UnRegister(bindID)
end

function SM_Common_WorldDungeonGameplay:RegisterOnWorldRepeatableDungeonEnd(luaobject, callback, ...)
  return self.SubSystems.WorldRepeatableDungeonsGameplaySystem.OnDungeonEnd:Register(luaobject, callback, ...)
end

function SM_Common_WorldDungeonGameplay:UnregisterOnWorldRepeatableDungeonEnd(bindID)
  self.SubSystems.WorldRepeatableDungeonsGameplaySystem.OnDungeonEnd:UnRegister(bindID)
end

function SM_Common_WorldDungeonGameplay:RegisterOnWorldRepeatableDungeonFinish(luaobject, callback, ...)
  return self.SubSystems.WorldRepeatableDungeonsGameplaySystem.OnDungeonFinish:Register(luaobject, callback, ...)
end

function SM_Common_WorldDungeonGameplay:UnregisterOnWorldRepeatableDungeonFinish(bindID)
  self.SubSystems.WorldRepeatableDungeonsGameplaySystem.OnDungeonFinish:UnRegister(bindID)
end

function SM_Common_WorldDungeonGameplay:StartWorldBossDungeonBattle(DungeonID, DungeonBattleInfo)
  self.SubSystems.WorldBossGameplaySystem:StartWorldBossDungeonBattle(DungeonID, DungeonBattleInfo)
end

function SM_Common_WorldDungeonGameplay:GetDungeonCurrentBattleTimerData()
  return self.SubSystems.WorldBossGameplaySystem:GetDungeonCurrentBattleTimerData()
end

function SM_Common_WorldDungeonGameplay:ExitCurrentWorldDungeon()
  self.SubSystems.WorldBossGameplaySystem:ExitCurrentWorldBossDungeon()
end

function SM_Common_WorldDungeonGameplay:RegisterOnWorldBossDungeonStart(luaobject, callback, ...)
  return self.SubSystems.WorldBossGameplaySystem:RegisterOnWorldBossDungeonStart(luaobject, callback, ...)
end

function SM_Common_WorldDungeonGameplay:UnregisterOnWorldBossDungeonStart(bindID)
  self.SubSystems.WorldBossGameplaySystem:UnregisterOnWorldBossDungeonStart(bindID)
end

function SM_Common_WorldDungeonGameplay:RegisterOnWorldBossDungeonEnd(luaobject, callback, ...)
  return self.SubSystems.WorldBossGameplaySystem:RegisterOnWorldBossDungeonEnd(luaobject, callback, ...)
end

function SM_Common_WorldDungeonGameplay:UnregisterOnWorldBossDungeonEnd(bindID)
  self.SubSystems.WorldBossGameplaySystem:UnregisterOnWorldBossDungeonEnd(bindID)
end

function SM_Common_WorldDungeonGameplay:StartZombieWaveDungeonBattle(DungeonID, DungeonBattleInfo)
  self.SubSystems.ZombieWaveGameplaySystem:StartZombieWaveDungeonBattle(DungeonID, DungeonBattleInfo)
end

function SM_Common_WorldDungeonGameplay:GetZombieWaveDungeonBattleTimerData()
  return self.SubSystems.ZombieWaveGameplaySystem:GetDungeonCurrentBattleTimerData()
end

function SM_Common_WorldDungeonGameplay:ExitZombieWaveDungeon()
  self.SubSystems.ZombieWaveGameplaySystem:ExitCurrentZombieWaveDungeon()
end

function SM_Common_WorldDungeonGameplay:RegisterOnZombieWaveDungeonStart(luaobject, callback, ...)
  return self.SubSystems.ZombieWaveGameplaySystem:RegisterOnZombieWaveDungeonStart(luaobject, callback, ...)
end

function SM_Common_WorldDungeonGameplay:UnregisterOnZombieWaveDungeonStart(bindID)
  self.SubSystems.ZombieWaveGameplaySystem:UnregisterOnZombieWaveDungeonStart(bindID)
end

function SM_Common_WorldDungeonGameplay:RegisterOnZombieWaveDungeonEnd(luaobject, callback, ...)
  return self.SubSystems.ZombieWaveGameplaySystem:RegisterOnZombieWaveDungeonEnd(luaobject, callback, ...)
end

function SM_Common_WorldDungeonGameplay:UnregisterOnZombieWaveDungeonEnd(bindID)
  self.SubSystems.ZombieWaveGameplaySystem:UnregisterOnZombieWaveDungeonEnd(bindID)
end

function SM_Common_WorldDungeonGameplay:RegisterOnZombieWaveDungeonExit(luaobject, callback, ...)
  return self.SubSystems.ZombieWaveGameplaySystem:RegisterOnZombieWaveDungeonExit(luaobject, callback, ...)
end

function SM_Common_WorldDungeonGameplay:UnregisterOnZombieWaveDungeonExit(bindID)
  self.SubSystems.ZombieWaveGameplaySystem:UnregisterOnZombieWaveDungeonExit(bindID)
end

function SM_Common_WorldDungeonGameplay:RegisterOnWorldBossTimeOut(luaobject, callback, ...)
  return self.SubSystems.WorldBossGameplaySystem:RegisterOnWorldBossTimeOut(luaobject, callback, ...)
end

function SM_Common_WorldDungeonGameplay:UnregisterOnWorldBossTimeOut(bindID)
  self.SubSystems.WorldBossGameplaySystem:UnregisterOnWorldBossTimeOut(bindID)
end

function SM_Common_WorldDungeonGameplay:FinishDungeonBattle(bIsSuccess)
  self.SubSystems.WorldBossGameplaySystem:FinishDungeonBattle(bIsSuccess)
end

function SM_Common_WorldDungeonGameplay:RegisterOnZombieWaveTimeOut(luaobject, callback, ...)
  return self.SubSystems.ZombieWaveGameplaySystem:RegisterOnZombieWaveTimeOut(luaobject, callback, ...)
end

function SM_Common_WorldDungeonGameplay:UnregisterOnZombieWaveTimeOut(bindID)
  self.SubSystems.ZombieWaveGameplaySystem:UnregisterOnZombieWaveTimeOut(bindID)
end

function SM_Common_WorldDungeonGameplay:IsZombieWaveBattleTimeOut()
  return self.SubSystems.ZombieWaveGameplaySystem:IsBattleTimeOut()
end

function SM_Common_WorldDungeonGameplay:GetCurrentActiveGameplaySystem()
  local zombieState = self.SubSystems.ZombieWaveGameplaySystem.CurrentDungeonState
  if zombieState and 0 ~= zombieState and 1 ~= zombieState then
    return self.SubSystems.ZombieWaveGameplaySystem, "ZombieWaveGameplaySystem"
  end
  local repeatableState = self.SubSystems.WorldRepeatableDungeonsGameplaySystem.CurrentDungeonState
  if repeatableState and 0 ~= repeatableState then
    return self.SubSystems.WorldRepeatableDungeonsGameplaySystem, "WorldRepeatableDungeonsGameplaySystem"
  end
  if self.SubSystems.WorldBossGameplaySystem.CurrentDungeonID ~= nil then
    return self.SubSystems.WorldBossGameplaySystem, "WorldBossGameplaySystem"
  end
  return nil, nil
end

function SM_Common_WorldDungeonGameplay:NotifyActiveGameplaySystemStartTimer()
  local activeSystem, systemName = self:GetCurrentActiveGameplaySystem()
  if not activeSystem then
    _SP.Logger.LogError("SM_Common_WorldDungeonGameplay:NotifyActiveGameplaySystemStartTimer, No active GameplaySystem found")
    return
  end
  if activeSystem.NotifyStartTimer then
    activeSystem:NotifyStartTimer()
  else
    _SP.Logger.LogWarn(string.format("SM_Common_WorldDungeonGameplay:NotifyActiveGameplaySystemStartTimer, %s does not have NotifyStartTimer method", systemName))
  end
end

function SM_Common_WorldDungeonGameplay:IsActiveGameplaySystemTimeOut()
  local activeSystem, systemName = self:GetCurrentActiveGameplaySystem()
  if not activeSystem then
    _SP.Logger.LogError("SM_Common_WorldDungeonGameplay:IsActiveGameplaySystemTimeOut, No active GameplaySystem found")
    return false
  end
  if activeSystem.IsBattleTimeOut then
    return activeSystem:IsBattleTimeOut()
  else
    _SP.Logger.LogWarn(string.format("SM_Common_WorldDungeonGameplay:IsActiveGameplaySystemTimeOut, %s does not have IsBattleTimeOut method", systemName))
    return false
  end
end

function SM_Common_WorldDungeonGameplay:FinishZombieWaveDungeonBattle(bIsSuccess)
  self.SubSystems.ZombieWaveGameplaySystem:FinishDungeonBattle(bIsSuccess)
end

return SM_Common_WorldDungeonGameplay
