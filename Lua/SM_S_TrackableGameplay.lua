local SM_S_TrackableGameplay = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_S_TrackableGameplay.SubModuleConfig = _SP.MakeClass("Module/MainModule_Story/SM_S_TrackableGameplay/SMC_S_TrackableGameplay"):New()
SM_S_TrackableGameplay.SystemListConfig = _SP.MakeClass("Module/MainModule_Story/SM_S_TrackableGameplay/SL_S_TrackableGameplay"):New()

function SM_S_TrackableGameplay:OnConstruct(MainModuleConfig)
  local SystemParameters = self.MainModule:GetCurrentSwitcherParamTable()
  self.OwnerSystem = SystemParameters.OwnerSystem
  self.OwnerSystem.GameplayImpl = self.SubSystems.TrackableGameplaySystem
  self.SubSystems.TrackableGameplaySystem.GameplayID = SystemParameters.GameplayID
end

function SM_S_TrackableGameplay:OnInitialize(MainModuleConfig)
end

function SM_S_TrackableGameplay:OnUnInitialize()
end

function SM_S_TrackableGameplay:RegisterStateChanged(luaObject, Callback, ...)
  return self.SubSystems.TrackableGameplaySystem:RegisterStateChanged(luaObject, Callback, ...)
end

function SM_S_TrackableGameplay:UnregisterStateChanged(BindID)
  self.SubSystems.TrackableGameplaySystem:UnregisterStateChanged(BindID)
end

function SM_S_TrackableGameplay:RegisterLostingtarget(luaObject, Callback, ...)
  return self.SubSystems.TrackableGameplaySystem:RegisterLostingtarget(luaObject, Callback, ...)
end

function SM_S_TrackableGameplay:UnregisterLostingtarget(BindID)
  return self.SubSystems.TrackableGameplaySystem:UnregisterLostingtarget(BindID)
end

function SM_S_TrackableGameplay:GetAlertValue()
  return self.SubSystems.TrackableGameplaySystem:GetAlertValue()
end

function SM_S_TrackableGameplay:StartTrack()
  self.SubSystems.TrackableGameplaySystem:StartTrack()
end

return SM_S_TrackableGameplay
