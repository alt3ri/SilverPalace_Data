local SM_Common_GachaResult = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_GachaResult.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_GachaResult/SMC_Common_GachaResult"):New()
SM_Common_GachaResult.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_GachaResult/SL_Common_GachaResult"):New()

function SM_Common_GachaResult:OnConstruct(MainModuleConfig)
  self.GachaResultUISystem = self:GetGachaResultUISystem()
  self.GachaResultSystem = self:GetGachaResultSystem()
  self.GachaVideoCeremonySystem = self:GetGachaVideoCeremonySystem()
  self.GachaScenarioCeremonySystem = self:GetGachaScenarioCeremonySystem()
  self.ScenarioUIEventDispatcherSystem = self:GetScenarioUIEventDispatcherSystem()
end

function SM_Common_GachaResult:OnInitialize(MainModuleConfig)
end

function SM_Common_GachaResult:OnUnInitialize()
end

function SM_Common_GachaResult:RegisterOnStartPerformGachaDelegate(LuaObject, Callback, ...)
  return self.GachaResultSystem:RegisterOnStartPerformGachaDelegate(LuaObject, Callback, ...)
end

function SM_Common_GachaResult:UnRegisterOnStartPerformGachaDelegate(BindID)
  self.GachaResultSystem:UnRegisterOnStartPerformGachaDelegate(BindID)
end

function SM_Common_GachaResult:RegisterOnEndPerformGachaDelegate(LuaObject, Callback, ...)
  return self.GachaResultSystem:RegisterOnEndPerformGachaDelegate(LuaObject, Callback, ...)
end

function SM_Common_GachaResult:UnRegisterOnEndPerformGachaDelegate(BindID)
  self.GachaResultSystem:UnRegisterOnEndPerformGachaDelegate(BindID)
end

function SM_Common_GachaResult:RegisterOnCeremonyShootDelegate(LuaObject, Callback, ...)
  return self.ScenarioUIEventDispatcherSystem:RegisterOnCeremonyShootDelegate(LuaObject, Callback, ...)
end

function SM_Common_GachaResult:UnRegisterOnCeremonyShootDelegate(BindID)
  self.ScenarioUIEventDispatcherSystem:UnRegisterOnCeremonyShootDelegate(BindID)
end

function SM_Common_GachaResult:BroadcastCeremonyShootDelegate()
  self.ScenarioUIEventDispatcherSystem:BroadcastCeremonyShootDelegate()
end

function SM_Common_GachaResult:RegisterOnCeremonyTurnDelegate(LuaObject, Callback, ...)
  return self.ScenarioUIEventDispatcherSystem:RegisterOnCeremonyTurnDelegate(LuaObject, Callback, ...)
end

function SM_Common_GachaResult:UnRegisterOnCeremonyTurnDelegate(BindID)
  self.ScenarioUIEventDispatcherSystem:UnRegisterOnCeremonyTurnDelegate(BindID)
end

function SM_Common_GachaResult:BroadcastCeremonyTurnDelegate()
  self.ScenarioUIEventDispatcherSystem:BroadcastCeremonyTurnDelegate()
end

function SM_Common_GachaResult:GetGachaResultSystem()
  return self:GetSubModuleSystem("GachaResult")
end

function SM_Common_GachaResult:GetGachaVideoCeremonySystem()
  return self:GetSubModuleSystem("GachaVideoCeremony")
end

function SM_Common_GachaResult:GetGachaScenarioCeremonySystem()
  return self:GetSubModuleSystem("GachaScenarioCeremony")
end

function SM_Common_GachaResult:GetScenarioUIEventDispatcherSystem()
  return self:GetSubModuleSystem("ScenarioUIEventDispatcher")
end

function SM_Common_GachaResult:GetGachaHighestRare()
  return self.GachaResultSystem:GetGachaHighestRare()
end

function SM_Common_GachaResult:GetGachaResultState()
  return self.GachaResultSystem:GetGachaResultState()
end

function SM_Common_GachaResult:GetGachaResultUISystem()
  return self:GetSubModuleSystem("GachaResult")
end

function SM_Common_GachaResult:OnCloseCharacterAcquisitionUI()
  self.GachaResultUISystem:OnCloseCharacterAcquisitionUI()
end

function SM_Common_GachaResult:OnCloseMotiveAcquisitionUI()
  self.GachaResultUISystem:OnCloseMotiveAcquisitionUI()
end

function SM_Common_GachaResult:IsSingleGacha()
  return self.GachaResultUISystem:IsSingleGacha()
end

function SM_Common_GachaResult:IsMultiGacha()
  return self.GachaResultUISystem:IsMultiGacha()
end

return SM_Common_GachaResult
