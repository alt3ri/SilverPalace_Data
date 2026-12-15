local SM_Common_Portal = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_Portal.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_Portal/SMC_Common_Portal"):New()
SM_Common_Portal.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_Portal/SL_Common_Portal"):New()

function SM_Common_Portal:OnConstruct(MainModuleConfig)
end

function SM_Common_Portal:OnInitialize(MainModuleConfig)
end

function SM_Common_Portal:OnUnInitialize()
end

function SM_Common_Portal:GetTransmitPolicy()
  return self.SubSystems.PortalSystem:GetTransmitPolicy()
end

function SM_Common_Portal:IsLoadingTransmitPolicy()
  return self.SubSystems.PortalSystem:IsLoadingTransmitPolicy()
end

function SM_Common_Portal:CreatePortal(InstanceID)
  return self.SubSystems.PortalSystem:CreatePortal(InstanceID)
end

function SM_Common_Portal:GenerateInstanceID(ModuleName)
  return self.SubSystems.PortalSystem:GenerateInstanceID(ModuleName)
end

function SM_Common_Portal:CreatePortalDynamic(RuntimeData)
  return self.SubSystems.PortalSystem:CreatePortalDynamic(RuntimeData)
end

function SM_Common_Portal:DestroyPortal(InstanceID)
  return self.SubSystems.PortalSystem:DestroyPortal(InstanceID)
end

function SM_Common_Portal:SetPortalEnabled(InstanceID, bEnabled)
  return self.SubSystems.PortalSystem:SetPortalEnabled(InstanceID, bEnabled)
end

function SM_Common_Portal:RegisterConditionForTeleport(InstanceID, CallbackObject, CallbackFunc, ...)
  return self.SubSystems.PortalSystem:RegisterConditionForTeleport(InstanceID, CallbackObject, CallbackFunc, ...)
end

function SM_Common_Portal:RegisterConditionForLoadingTransmit(InstanceID, CallbackObject, CallbackFunc, ...)
  return self.SubSystems.PortalSystem:RegisterConditionForLoadingTransmit(InstanceID, CallbackObject, CallbackFunc, ...)
end

function SM_Common_Portal:RegisterOnLoadingTransmitStart(LuaObject, Callback)
  return self.SubSystems.PortalSystem:RegisterOnLoadingTransmitStart(LuaObject, Callback)
end

function SM_Common_Portal:UnRegisterOnLoadingTransmitStart(BindID)
  self.SubSystems.PortalSystem:UnRegisterOnLoadingTransmitStart(BindID)
end

function SM_Common_Portal:RegisterOnPortalCreated(CreateHandle, LuaObject, Callback, ...)
  return self.SubSystems.PortalSystem:RegisterOnPortalCreated(CreateHandle, LuaObject, Callback, ...)
end

function SM_Common_Portal:UnRegisterOnPortalCreated(CreateHandle, BindID)
  self.SubSystems.PortalSystem:UnRegisterOnPortalCreated(CreateHandle, BindID)
end

function SM_Common_Portal:RegisterOnPortalStateChanged(LuaObject, Callback, ...)
  return self.SubSystems.PortalSystem:RegisterOnPortalStateChanged(LuaObject, Callback, ...)
end

function SM_Common_Portal:UnRegisterOnPortalStateChanged(BindID)
  self.SubSystems.PortalSystem:UnRegisterOnPortalStateChanged(BindID)
end

function SM_Common_Portal:SetEnableDebug(bEnable)
end

return SM_Common_Portal
