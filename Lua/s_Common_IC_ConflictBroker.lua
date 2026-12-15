local s_Common_IC_ConflictBroker = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_Common_IC_ConflictBroker:OnConstruct()
  self.OnInstancesStateChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnDynamicInstancesStateChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.SystemNameIndexHandlers = {}
  self.ManagedSystemNameIndexes = {}
  self.UpstreamStaticBindID = nil
  self.UpstreamDynamicBindID = nil
end

function s_Common_IC_ConflictBroker:OnInitialize()
  local InstanceModule = self:_GetInstanceModule()
  if nil == InstanceModule then
    _SP.Logger.LogError("s_Common_IC_ConflictBroker:OnInitialize, InstanceSystemModule is nil")
    return
  end
  local upstreamIndexes = self.ParentSubModule.SubModuleConfig.UpstreamSystemNameIndexes
  if nil == upstreamIndexes or 0 == #upstreamIndexes then
    _SP.Logger.LogWarn("s_Common_IC_ConflictBroker:OnInitialize, UpstreamSystemNameIndexes is empty")
    return
  end
  local primaryIndex = upstreamIndexes[1]
  self.UpstreamStaticBindID = InstanceModule:RegisterOnInstanceStateChangeEvent(primaryIndex, self, self.OnUpstreamInstanceStateChange)
  InstanceModule:RegisterDynamicSystemNameIndex(primaryIndex)
  self.UpstreamDynamicBindID = InstanceModule:RegisterOnDynamicInstanceStateChangeEvent(self, self.OnUpstreamDynamicInstanceStateChange)
  for i = 2, #upstreamIndexes do
    InstanceModule:RegisterSystemNameIndex(upstreamIndexes[i])
    InstanceModule:RegisterDynamicSystemNameIndex(upstreamIndexes[i])
  end
end

function s_Common_IC_ConflictBroker:OnUnInitialize()
  local InstanceModule = self:_GetInstanceModule()
  local upstreamIndexes = self.ParentSubModule.SubModuleConfig.UpstreamSystemNameIndexes
  if nil ~= InstanceModule and upstreamIndexes and #upstreamIndexes > 0 then
    local primaryIndex = upstreamIndexes[1]
    if nil ~= self.UpstreamStaticBindID then
      InstanceModule:UnRegisterOnInstanceStateChangeEvent(primaryIndex, self.UpstreamStaticBindID)
      self.UpstreamStaticBindID = nil
    end
    if nil ~= self.UpstreamDynamicBindID then
      InstanceModule:UnRegisterOnDynamicInstanceStateChangeEvent(self.UpstreamDynamicBindID)
      self.UpstreamDynamicBindID = nil
    end
    InstanceModule:UnregisterDynamicSystemNameIndex(primaryIndex)
    for i = 2, #upstreamIndexes do
      InstanceModule:UnregisterSystemNameIndex(upstreamIndexes[i])
      InstanceModule:UnregisterDynamicSystemNameIndex(upstreamIndexes[i])
    end
  end
  self.SystemNameIndexHandlers = {}
  self.ManagedSystemNameIndexes = {}
end

function s_Common_IC_ConflictBroker:_GetInstanceModule()
  return self.ParentSubModule.MainModule:GetSubModule("InstanceSystemModule")
end

function s_Common_IC_ConflictBroker:RegisterSystemNameIndexHandler(systemNameIndex, handler)
  self.SystemNameIndexHandlers[systemNameIndex] = handler
end

function s_Common_IC_ConflictBroker:UnregisterSystemNameIndexHandler(systemNameIndex)
  self.SystemNameIndexHandlers[systemNameIndex] = nil
end

function s_Common_IC_ConflictBroker:RegisterOnInstanceStateChangeEvent(SystemNameIndex, luaObject, callback, ...)
  local bindID = self.OnInstancesStateChanged:Register(luaObject, callback, ...)
  local InstanceModule = self:_GetInstanceModule()
  if nil ~= InstanceModule then
    InstanceModule:RegisterSystemNameIndex(SystemNameIndex)
  end
  self:_AddManagedSystemNameIndex(SystemNameIndex)
  return bindID
end

function s_Common_IC_ConflictBroker:UnRegisterOnInstanceStateChangeEvent(SystemNameIndex, bindID)
  self.OnInstancesStateChanged:UnRegister(bindID)
  local InstanceModule = self:_GetInstanceModule()
  if nil ~= InstanceModule then
    InstanceModule:UnregisterSystemNameIndex(SystemNameIndex)
  end
  self:_RemoveManagedSystemNameIndex(SystemNameIndex)
end

function s_Common_IC_ConflictBroker:RegisterOnDynamicInstanceStateChangeEvent(luaObject, callback, ...)
  return self.OnDynamicInstancesStateChanged:Register(luaObject, callback, ...)
end

function s_Common_IC_ConflictBroker:UnRegisterOnDynamicInstanceStateChangeEvent(bindID)
  self.OnDynamicInstancesStateChanged:UnRegister(bindID)
end

function s_Common_IC_ConflictBroker:RegisterDynamicSystemNameIndex(SystemNameIndex)
  local InstanceModule = self:_GetInstanceModule()
  if nil ~= InstanceModule then
    InstanceModule:RegisterDynamicSystemNameIndex(SystemNameIndex)
  end
  self:_AddManagedSystemNameIndex(SystemNameIndex)
end

function s_Common_IC_ConflictBroker:UnregisterDynamicSystemNameIndex(SystemNameIndex)
  local InstanceModule = self:_GetInstanceModule()
  if nil ~= InstanceModule then
    InstanceModule:UnregisterDynamicSystemNameIndex(SystemNameIndex)
  end
  self:_RemoveManagedSystemNameIndex(SystemNameIndex)
end

function s_Common_IC_ConflictBroker:BroadcastInstanceEvent(state, systemNameIndex, instanceIDs, bDynamic)
  if bDynamic then
    self.OnDynamicInstancesStateChanged:Broadcast(state, systemNameIndex, instanceIDs)
  else
    self.OnInstancesStateChanged:Broadcast(state, systemNameIndex, instanceIDs)
  end
end

function s_Common_IC_ConflictBroker:_AddManagedSystemNameIndex(SystemNameIndex)
  self.ManagedSystemNameIndexes[SystemNameIndex] = (self.ManagedSystemNameIndexes[SystemNameIndex] or 0) + 1
end

function s_Common_IC_ConflictBroker:_RemoveManagedSystemNameIndex(SystemNameIndex)
  local count = self.ManagedSystemNameIndexes[SystemNameIndex]
  if nil ~= count and count > 1 then
    self.ManagedSystemNameIndexes[SystemNameIndex] = count - 1
  else
    self.ManagedSystemNameIndexes[SystemNameIndex] = nil
  end
end

function s_Common_IC_ConflictBroker:ProcessUpstreamEvent(state, systemNameIndex, instanceIDs, bDynamic)
  if nil == instanceIDs or 0 == #instanceIDs then
    return
  end
  local handler = self.SystemNameIndexHandlers[systemNameIndex]
  if nil ~= handler then
    handler:ProcessConflict(state, systemNameIndex, instanceIDs, bDynamic, self)
  else
    self:BroadcastInstanceEvent(state, systemNameIndex, instanceIDs, bDynamic)
  end
end

function s_Common_IC_ConflictBroker:OnUpstreamInstanceStateChange(state, systemNameIndex, instanceIDs)
  self:ProcessUpstreamEvent(state, systemNameIndex, instanceIDs, false)
end

function s_Common_IC_ConflictBroker:OnUpstreamDynamicInstanceStateChange(state, systemNameIndex, instanceIDs)
  self:ProcessUpstreamEvent(state, systemNameIndex, instanceIDs, true)
end

return s_Common_IC_ConflictBroker
