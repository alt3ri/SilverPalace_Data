local SM_Common_PlayerTutorial = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_PlayerTutorial.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_PlayerTutorial/SMC_Common_PlayerTutorial"):New()
SM_Common_PlayerTutorial.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_PlayerTutorial/SL_Common_PlayerTutorial"):New()

function SM_Common_PlayerTutorial:OnConstruct(MainModuleConfig)
  self.IsSubModuleEnabled = false
end

function SM_Common_PlayerTutorial:OnInitialize(MainModuleConfig)
end

function SM_Common_PlayerTutorial:OnUnInitialize()
end

function SM_Common_PlayerTutorial:NeedAutoTickSystem()
  return true
end

function SM_Common_PlayerTutorial:LoadPlayerTutorialByDungeonID(dungeonID, luaobj, callback)
  local tutorial_sys = self.SubSystems.PlayerTutorialSystem
  if nil ~= tutorial_sys then
    return tutorial_sys:LoadPlayerTutorialByDungeonID(dungeonID, luaobj, callback)
  end
end

function SM_Common_PlayerTutorial:ReleasePlayerTutorialLoadHandle(handle)
  local tutorial_sys = self.SubSystems.PlayerTutorialSystem
  if nil ~= tutorial_sys then
    tutorial_sys:ReleasePlayerTutorialLoadHandle(handle)
  end
end

function SM_Common_PlayerTutorial:GetCurrentTutorialGroupAndStep()
  local tutorial_sys = self.SubSystems.PlayerTutorialSystem
  if nil ~= tutorial_sys then
    return tutorial_sys:GetCurrentTutorialGroupAndStep()
  end
  return nil, nil
end

function SM_Common_PlayerTutorial:StartPlayerTutorial()
  local tutorial_sys = self.SubSystems.PlayerTutorialSystem
  if nil ~= tutorial_sys then
    tutorial_sys:StartPlayerTutorial()
  end
end

function SM_Common_PlayerTutorial:FinishPlayerTutorial()
  local tutorial_sys = self.SubSystems.PlayerTutorialSystem
  if nil ~= tutorial_sys then
    tutorial_sys:FinishPlayerTutorial()
  end
end

function SM_Common_PlayerTutorial:GetPlayerTutorialMonsters()
  local tutorial_sys = self.SubSystems.PlayerTutorialSystem
  if nil ~= tutorial_sys then
    return tutorial_sys:GetPlayerTutorialMonsters()
  end
  return nil
end

function SM_Common_PlayerTutorial:RegisterOnStartPlayerTutorial(luaobj, callback)
  local tutorial_sys = self.SubSystems.PlayerTutorialSystem
  if nil ~= tutorial_sys then
    return tutorial_sys:RegisterOnStartPlayerTutorial(luaobj, callback)
  end
  return nil
end

function SM_Common_PlayerTutorial:UnregisterOnStartPlayerTutorial(InEventID)
  local tutorial_sys = self.SubSystems.PlayerTutorialSystem
  if nil ~= tutorial_sys then
    tutorial_sys:UnregisterOnStartPlayerTutorial(InEventID)
  end
end

function SM_Common_PlayerTutorial:RegisterOnFinishPlayerTutorial(luaobj, callback)
  local tutorial_sys = self.SubSystems.PlayerTutorialSystem
  if nil ~= tutorial_sys then
    return tutorial_sys:RegisterOnFinishPlayerTutorial(luaobj, callback)
  end
  return nil
end

function SM_Common_PlayerTutorial:UnregisterOnFinishPlayerTutorial(InEventID)
  local tutorial_sys = self.SubSystems.PlayerTutorialSystem
  if nil ~= tutorial_sys then
    tutorial_sys:UnregisterOnFinishPlayerTutorial(InEventID)
  end
end

function SM_Common_PlayerTutorial:RegisterOnRefreshPlayerTutorial(luaobj, callback, ...)
  local tutorial_sys = self.SubSystems.PlayerTutorialSystem
  if nil ~= tutorial_sys then
    return tutorial_sys:RegisterOnRefreshPlayerTutorial(luaobj, callback, ...)
  end
  return nil
end

function SM_Common_PlayerTutorial:UnregisterOnRefreshPlayerTutorial(InEventID)
  local tutorial_sys = self.SubSystems.PlayerTutorialSystem
  if nil ~= tutorial_sys then
    tutorial_sys:UnregisterOnRefreshPlayerTutorial(InEventID)
  end
end

return SM_Common_PlayerTutorial
