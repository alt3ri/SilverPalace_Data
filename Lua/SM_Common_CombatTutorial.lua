local SM_Common_CombatTutorial = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_CombatTutorial.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_CombatTutorial/SMC_Common_CombatTutorial"):New()
SM_Common_CombatTutorial.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_CombatTutorial/SL_Common_CombatTutorial"):New()
local COMBAT_TUTORIAL_SYSTEM_NAME = "CombatTutorialSystem"

function SM_Common_CombatTutorial:GetCombatTutorialSystem()
  return self.SubSystems ~= nil and self.SubSystems[COMBAT_TUTORIAL_SYSTEM_NAME] or nil
end

function SM_Common_CombatTutorial:OnInitialize(MainModuleConfig)
end

function SM_Common_CombatTutorial:OnUnInitialize()
end

function SM_Common_CombatTutorial:NeedAutoTickSystem()
  return false
end

function SM_Common_CombatTutorial:IsConfigReady()
  local CombatTutorialSystem = self:GetCombatTutorialSystem()
  return nil ~= CombatTutorialSystem and CombatTutorialSystem:IsConfigReady()
end

function SM_Common_CombatTutorial:RegisterOnTutorialConfigLoaded(luaobj, callback)
  local CombatTutorialSystem = self:GetCombatTutorialSystem()
  if nil ~= CombatTutorialSystem then
    return CombatTutorialSystem:RegisterOnTutorialConfigLoaded(luaobj, callback)
  end
  return nil
end

function SM_Common_CombatTutorial:UnregisterOnTutorialConfigLoaded(bindID)
  local CombatTutorialSystem = self:GetCombatTutorialSystem()
  if nil ~= CombatTutorialSystem then
    CombatTutorialSystem:UnregisterOnTutorialConfigLoaded(bindID)
  end
end

function SM_Common_CombatTutorial:HasCombatTutorialConfig(dungeonID)
  local CombatTutorialSystem = self:GetCombatTutorialSystem()
  return nil ~= CombatTutorialSystem and CombatTutorialSystem:HasCombatTutorialConfig(dungeonID)
end

function SM_Common_CombatTutorial:LoadCombatTutorialByDungeonID(dungeonID, luaobj, callback)
  local CombatTutorialSystem = self:GetCombatTutorialSystem()
  if nil ~= CombatTutorialSystem then
    return CombatTutorialSystem:LoadCombatTutorialByDungeonID(dungeonID, luaobj, callback)
  end
  return nil
end

function SM_Common_CombatTutorial:ReleaseCombatTutorialLoadHandle(handle)
  local CombatTutorialSystem = self:GetCombatTutorialSystem()
  if nil ~= CombatTutorialSystem then
    CombatTutorialSystem:ReleaseCombatTutorialLoadHandle(handle)
  end
end

function SM_Common_CombatTutorial:ReloadCombatTutorialConfig(cbReloadComplete)
  local CombatTutorialSystem = self:GetCombatTutorialSystem()
  if nil ~= CombatTutorialSystem then
    return CombatTutorialSystem:ReloadCombatTutorialConfig(cbReloadComplete)
  end
  if nil ~= cbReloadComplete then
    cbReloadComplete(false)
  end
  return false
end

function SM_Common_CombatTutorial:PrepareCombatTutorialBattle()
  local CombatTutorialSystem = self:GetCombatTutorialSystem()
  if nil ~= CombatTutorialSystem then
    CombatTutorialSystem:PrepareCombatTutorialBattle()
  end
end

function SM_Common_CombatTutorial:GetCombatTutorialMonsters()
  local CombatTutorialSystem = self:GetCombatTutorialSystem()
  if nil ~= CombatTutorialSystem then
    return CombatTutorialSystem:GetCombatTutorialMonsters()
  end
  return nil
end

function SM_Common_CombatTutorial:StartCombatTutorial()
  local CombatTutorialSystem = self:GetCombatTutorialSystem()
  if nil ~= CombatTutorialSystem then
    return CombatTutorialSystem:StartCombatTutorial()
  end
  return false
end

function SM_Common_CombatTutorial:FinishCombatTutorial()
  local CombatTutorialSystem = self:GetCombatTutorialSystem()
  if nil ~= CombatTutorialSystem then
    CombatTutorialSystem:FinishCombatTutorial()
  end
end

function SM_Common_CombatTutorial:ForceFinishCombatTutorial()
  local CombatTutorialSystem = self:GetCombatTutorialSystem()
  if nil ~= CombatTutorialSystem then
    CombatTutorialSystem:ForceFinishCombatTutorial()
  end
end

function SM_Common_CombatTutorial:RestartCombatTutorialFromGroup(groupID)
  local CombatTutorialSystem = self:GetCombatTutorialSystem()
  if nil ~= CombatTutorialSystem then
    return CombatTutorialSystem:RestartCombatTutorialFromGroup(groupID)
  end
  return false
end

function SM_Common_CombatTutorial:RequestStartFromGroup(groupID)
  local CombatTutorialSystem = self:GetCombatTutorialSystem()
  if nil ~= CombatTutorialSystem then
    return CombatTutorialSystem:RequestStartFromGroup(groupID)
  end
  return false
end

function SM_Common_CombatTutorial:IsBattleRunning()
  local CombatTutorialSystem = self:GetCombatTutorialSystem()
  if nil ~= CombatTutorialSystem then
    return CombatTutorialSystem:IsBattleRunning()
  end
  return false
end

function SM_Common_CombatTutorial:GetCurrentTutorialGroupAndStep()
  local CombatTutorialSystem = self:GetCombatTutorialSystem()
  if nil ~= CombatTutorialSystem then
    return CombatTutorialSystem:GetCurrentTutorialGroupAndStep()
  end
  return nil, nil
end

function SM_Common_CombatTutorial:GetCurrentTargetInfo()
  local CombatTutorialSystem = self:GetCombatTutorialSystem()
  if nil ~= CombatTutorialSystem then
    return CombatTutorialSystem:GetCurrentTargetInfo()
  end
  return nil
end

function SM_Common_CombatTutorial:RegisterOnCombatTutorialEvent(luaobj, callback)
  local CombatTutorialSystem = self:GetCombatTutorialSystem()
  if nil ~= CombatTutorialSystem then
    return CombatTutorialSystem:RegisterOnCombatTutorialEvent(luaobj, callback)
  end
  return nil
end

function SM_Common_CombatTutorial:UnregisterOnCombatTutorialEvent(bindID)
  local CombatTutorialSystem = self:GetCombatTutorialSystem()
  if nil ~= CombatTutorialSystem then
    CombatTutorialSystem:UnregisterOnCombatTutorialEvent(bindID)
  end
end

function SM_Common_CombatTutorial:RegisterOnCombatTutorialTargetFinish(luaobj, callback)
  local CombatTutorialSystem = self:GetCombatTutorialSystem()
  if nil ~= CombatTutorialSystem then
    return CombatTutorialSystem:RegisterOnCombatTutorialTargetFinish(luaobj, callback)
  end
  return nil
end

function SM_Common_CombatTutorial:UnregisterOnCombatTutorialTargetFinish(bindID)
  local CombatTutorialSystem = self:GetCombatTutorialSystem()
  if nil ~= CombatTutorialSystem then
    CombatTutorialSystem:UnregisterOnCombatTutorialTargetFinish(bindID)
  end
end

function SM_Common_CombatTutorial:RegisterOnCombatTargetTypeEvent(luaobj, callback)
  local CombatTutorialSystem = self:GetCombatTutorialSystem()
  if nil ~= CombatTutorialSystem then
    return CombatTutorialSystem:RegisterOnCombatTargetTypeEvent(luaobj, callback)
  end
  return nil
end

function SM_Common_CombatTutorial:UnregisterOnCombatTargetTypeEvent(bindID)
  local CombatTutorialSystem = self:GetCombatTutorialSystem()
  if nil ~= CombatTutorialSystem then
    CombatTutorialSystem:UnregisterOnCombatTargetTypeEvent(bindID)
  end
end

return SM_Common_CombatTutorial
