local s_Common_CaseInspectNPC = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_Common_CaseInspectNPC:OnConstruct(WaitingList)
  _SP.Logger.Log(string.format("s_Common_CaseInspectNPC:OnConstruct"))
  self.FunctionalNPCType = _SP.DataManager.DataEnumTypeConfig.FunctionalNPCType.CaseInspectNPC
  self.TemplateDataTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseInspectTable)
  self.ParentSubModule.SubModuleConfig.FunctionalNPCTemplateTableName[self.FunctionalNPCType] = _SP.DataManager.DBConfig.TableType.C_CaseInspectTable
  self.OnFunctionalNPCStateChangeHandle = self.ParentSubModule:RegisterFunctionalNPCStateChange(self.FunctionalNPCType, self, self.OnCaseInspectNPCStateChange)
  self.OnFunctionalNPCTaskCommonKeyHandle = self.ParentSubModule.SubSystems.FunctionalNPC.FunctionalNPCTaskCommonKeyNotify:Register(self, self.OnTaskCommonKeyExecute)
  self.OnFunctionalNPCSetStateHandle = self.ParentSubModule.SubSystems.FunctionalNPC.FunctionalNPCSetStateNotify:Register(self, self.OnSetNPCState)
  self.CurrentNPCs = {}
  self.ObjectPool = {}
  self:CreateObjectPool()
end

function s_Common_CaseInspectNPC:OnClear(WaitingList)
  self.CurrentNPCs = {}
  self.ObjectPool = nil
  if nil ~= self.OnFunctionalNPCStateChangeHandle then
    self.ParentSubModule:UnregisterFunctionalNPCStateChange(self.FunctionalNPCType, self.OnFunctionalNPCStateChangeHandle)
  end
  self.OnFunctionalNPCStateChangeHandle = nil
  if nil ~= self.OnFunctionalNPCTaskCommonKeyHandle and self.ParentSubModule.SubSystems.FunctionalNPC.FunctionalNPCTaskCommonKeyNotify then
    self.ParentSubModule.SubSystems.FunctionalNPC.FunctionalNPCTaskCommonKeyNotify:UnRegister(self.OnFunctionalNPCTaskCommonKeyHandle)
  end
  self.OnFunctionalNPCTaskCommonKeyHandle = nil
end

function s_Common_CaseInspectNPC:CreateObjectPool()
  for i = 1, self.ParentSubModule.SubModuleConfig.ObserveboardPoolSize do
    local Object = _SP.MakeClass(self.ParentSubModule.SubModuleConfig.CaseInspectNPCInstanceLuaTablePath).New()
    table.insert(self.ObjectPool, Object)
  end
end

function s_Common_CaseInspectNPC:GetLuaObjectFromPool()
  if #self.ObjectPool > 0 then
    return table.remove(self.ObjectPool)
  else
    return _SP.MakeClass(self.ParentSubModule.SubModuleConfig.CaseInspectNPCInstanceLuaTablePath).New()
  end
end

function s_Common_CaseInspectNPC:ReturnLuaObjectToPool(Object)
  self.ObjectPool[#self.ObjectPool + 1] = Object
end

function s_Common_CaseInspectNPC:OnCaseInspectNPCStateChange(InstanceState, NPCData, Callback)
  local id = NPCData.ID
  local SwitchState = UE.ESPLEInstancesState
  if InstanceState == SwitchState.Load then
    if self.CurrentNPCs[id] == nil then
      self.CurrentNPCs[id] = self:LoadCaseInspectNPC(NPCData)
    end
  elseif InstanceState == SwitchState.Active then
    if self.CurrentNPCs[id] == nil then
      self.CurrentNPCs[id] = self:LoadCaseInspectNPC(NPCData)
    end
    if self.CurrentNPCs[id] ~= nil then
      self.CurrentNPCs[id]:Activate()
    end
  elseif InstanceState == SwitchState.Deactive then
    if self.CurrentNPCs[id] ~= nil then
      self.CurrentNPCs[id]:Deactivate()
    end
  elseif InstanceState == SwitchState.Unload and self.CurrentNPCs[id] ~= nil then
    self.CurrentNPCs[id]:Deactivate()
    self.CurrentNPCs[id]:Destroy()
    self:ReturnLuaObjectToPool(self.CurrentNPCs[id])
    self.CurrentNPCs[id] = nil
  end
end

function s_Common_CaseInspectNPC:LoadCaseInspectNPC(NPCData)
  local TemplateData = self.TemplateDataTable[NPCData.TemplateID]
  if nil == TemplateData then
    _SP.Logger.LogWarn(string.format("s_Common_CaseInspectNPC:LoadCaseInspectNPC, TemplateData is nil, NPCData=%s", tostring(NPCData)))
    return nil
  end
  local NPCInstance = self:GetLuaObjectFromPool()
  NPCInstance:OnConstruct_Base(self, NPCData.ID, NPCData, TemplateData)
  return NPCInstance
end

function s_Common_CaseInspectNPC:OnTaskCommonKeyExecute(InstanceID)
  local NPCInstance = self.CurrentNPCs[InstanceID]
  if nil ~= NPCInstance then
    NPCInstance:TaskCommonKeyExecute()
  else
    _SP.Logger.Log(string.format("s_Common_CaseInspectNPC:OnTaskCommonKeyExecute, NPCInstance is nil, ID%d", InstanceID))
  end
end

function s_Common_CaseInspectNPC:OnSetNPCState(NPCInstanceID, TargetState)
  local NPCInstance = self.CurrentNPCs[NPCInstanceID]
  if nil ~= NPCInstance then
    NPCInstance:SetInteractingObjectState(TargetState)
  else
    _SP.Logger.Log(string.format("s_Common_CaseInspectNPC:OnSetNPCState, NPCInstance is nil, ID%d", NPCInstanceID))
  end
end

return s_Common_CaseInspectNPC
