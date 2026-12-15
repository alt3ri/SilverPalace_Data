local s_CSM_GR_ScenarioUIEventDispatcher = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_GR_ScenarioUIEventDispatcher:OnConstruct(waitingList)
  self.OnCeremonyShootDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnCeremonyTurnDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function s_CSM_GR_ScenarioUIEventDispatcher:OnInitialize(waitingList)
end

function s_CSM_GR_ScenarioUIEventDispatcher:OnUnInitialize()
  if self.OnCeremonyShootDelegate then
    self.OnCeremonyShootDelegate:RemoveAll()
    self.OnCeremonyShootDelegate = nil
  end
  if self.OnCeremonyTurnDelegate then
    self.OnCeremonyTurnDelegate:RemoveAll()
    self.OnCeremonyTurnDelegate = nil
  end
end

function s_CSM_GR_ScenarioUIEventDispatcher:RegisterOnCeremonyShootDelegate(LuaObject, Callback, ...)
  return self.OnCeremonyShootDelegate:Register(LuaObject, Callback, ...)
end

function s_CSM_GR_ScenarioUIEventDispatcher:UnRegisterOnCeremonyShootDelegate(BindID)
  self.OnCeremonyShootDelegate:UnRegister(BindID)
end

function s_CSM_GR_ScenarioUIEventDispatcher:BroadcastCeremonyShootDelegate()
  self.OnCeremonyShootDelegate:Broadcast()
end

function s_CSM_GR_ScenarioUIEventDispatcher:RegisterOnCeremonyTurnDelegate(LuaObject, Callback, ...)
  return self.OnCeremonyTurnDelegate:Register(LuaObject, Callback, ...)
end

function s_CSM_GR_ScenarioUIEventDispatcher:UnRegisterOnCeremonyTurnDelegate(BindID)
  self.OnCeremonyTurnDelegate:UnRegister(BindID)
end

function s_CSM_GR_ScenarioUIEventDispatcher:BroadcastCeremonyTurnDelegate()
  self.OnCeremonyTurnDelegate:Broadcast()
end

return s_CSM_GR_ScenarioUIEventDispatcher
