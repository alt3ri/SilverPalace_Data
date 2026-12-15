local SM_Common_InstanceConflict = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_InstanceConflict.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_InstanceConflict/SMC_Common_InstanceConflict"):New()
SM_Common_InstanceConflict.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_InstanceConflict/SL_Common_InstanceConflict"):New()

function SM_Common_InstanceConflict:OnConstruct(MainModuleConfig)
end

function SM_Common_InstanceConflict:OnInitialize(MainModuleConfig)
end

function SM_Common_InstanceConflict:OnUnInitialize()
end

function SM_Common_InstanceConflict:NeedAutoTickSystem()
  return true
end

function SM_Common_InstanceConflict:RegisterOnInstanceStateChangeEvent(SystemNameIndex, luaObject, callback, ...)
  return self.SubSystems.ConflictBroker:RegisterOnInstanceStateChangeEvent(SystemNameIndex, luaObject, callback, ...)
end

function SM_Common_InstanceConflict:UnRegisterOnInstanceStateChangeEvent(SystemNameIndex, bindID)
  self.SubSystems.ConflictBroker:UnRegisterOnInstanceStateChangeEvent(SystemNameIndex, bindID)
end

function SM_Common_InstanceConflict:RegisterOnDynamicInstanceStateChangeEvent(luaObject, callback, ...)
  return self.SubSystems.ConflictBroker:RegisterOnDynamicInstanceStateChangeEvent(luaObject, callback, ...)
end

function SM_Common_InstanceConflict:UnRegisterOnDynamicInstanceStateChangeEvent(bindID)
  self.SubSystems.ConflictBroker:UnRegisterOnDynamicInstanceStateChangeEvent(bindID)
end

function SM_Common_InstanceConflict:RegisterDynamicSystemNameIndex(SystemNameIndex)
  self.SubSystems.ConflictBroker:RegisterDynamicSystemNameIndex(SystemNameIndex)
end

function SM_Common_InstanceConflict:UnregisterDynamicSystemNameIndex(SystemNameIndex)
  self.SubSystems.ConflictBroker:UnregisterDynamicSystemNameIndex(SystemNameIndex)
end

function SM_Common_InstanceConflict:GetOccupiedInstanceInfoList()
  return self.SubSystems.NPCConflict:GetOccupiedInstanceInfoList()
end

function SM_Common_InstanceConflict:CheckOccupiedByInstanceID(instanceID)
  return self.SubSystems.NPCConflict:CheckOccupiedByInstanceID(instanceID)
end

function SM_Common_InstanceConflict:CheckOccupiedByInteractingID(interactingID)
  return self.SubSystems.NPCConflict:CheckOccupiedByInteractingID(interactingID)
end

function SM_Common_InstanceConflict:CheckOccupiedByOther(interactingID, excludeSystemName)
  return self.SubSystems.NPCConflict:CheckOccupiedByOther(interactingID, excludeSystemName)
end

function SM_Common_InstanceConflict:RegisterActorTypePlotActorMapping(actorTypeID, plotActorID)
  self.SubSystems.NPCConflict:RegisterActorTypePlotActorMapping(actorTypeID, plotActorID)
end

function SM_Common_InstanceConflict:SetOccupiedInfoByInteractingID(systemName, interactingID)
  self.SubSystems.NPCConflict:SetOccupiedInfoByInteractingID(systemName, interactingID)
end

function SM_Common_InstanceConflict:ClearOccupiedInfoByInteractingID(interactingID)
  self.SubSystems.NPCConflict:ClearOccupiedInfoByInteractingID(interactingID)
end

function SM_Common_InstanceConflict:QueryOccupancyWithPriority(interactingID, querySystemName)
  return self.SubSystems.NPCConflict:QueryOccupancyWithPriority(interactingID, querySystemName)
end

function SM_Common_InstanceConflict:GetOccupancyDebugInfo()
  return self.SubSystems.NPCConflict:GetOccupancyDebugInfo()
end

function SM_Common_InstanceConflict:DebugResolveCategory(queryType, queryID)
  return self.SubSystems.NPCConflict:DebugResolveCategory(queryType, queryID)
end

function SM_Common_InstanceConflict:DebugResolveCategoryByInstanceID(instanceID)
  return self.SubSystems.NPCConflict:DebugResolveCategoryByInstanceID(instanceID)
end

function SM_Common_InstanceConflict:DebugResolveCategoryByInteractingEntityID(entityID)
  return self.SubSystems.NPCConflict:DebugResolveCategoryByInteractingEntityID(entityID)
end

function SM_Common_InstanceConflict:DebugResolveCategoryByInteractingActorTypeID(actorTypeID)
  return self.SubSystems.NPCConflict:DebugResolveCategoryByInteractingActorTypeID(actorTypeID)
end

function SM_Common_InstanceConflict:DebugResolveCategoryByPlotActorID(plotActorID)
  return self.SubSystems.NPCConflict:DebugResolveCategoryByPlotActorID(plotActorID)
end

function SM_Common_InstanceConflict:NotifyHoldOnEndNPCRemoved(instanceID)
  return self.SubSystems.NPCConflict:NotifyHoldOnEndNPCRemoved(instanceID)
end

function SM_Common_InstanceConflict:RegisterOnOccupancyChanged(luaObject, callback, ...)
  return self.SubSystems.NPCConflict:RegisterOnOccupancyChanged(luaObject, callback, ...)
end

function SM_Common_InstanceConflict:UnregisterOnOccupancyChanged(bindID)
  self.SubSystems.NPCConflict:UnregisterOnOccupancyChanged(bindID)
end

function SM_Common_InstanceConflict:DebugPrintOccupancy()
end

function SM_Common_InstanceConflict:DebugImprovePriority(instanceID)
end

function SM_Common_InstanceConflict:RunWhiteBoxTest()
end

return SM_Common_InstanceConflict
