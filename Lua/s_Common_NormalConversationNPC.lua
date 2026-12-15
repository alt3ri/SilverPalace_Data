local s_Common_NormalConversationNPC = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_Common_NormalConversationNPC:OnConstruct()
  _SP.Logger.Log(string.format("s_Common_NormalConversationNPC:OnConstruct"))
  self.FunctionalNPCType = _SP.DataManager.DataEnumTypeConfig.FunctionalNPCType.NormalConversationNPC
  self.ParentSubModule.SubModuleConfig.FunctionalNPCTemplateTableName[self.FunctionalNPCType] = _SP.DataManager.DBConfig.TableType.C_NormalConversationNPCTable
  self.FunctionalNPCSystem = self.ParentSubModule.SubSystems.FunctionalNPC
  self.CurrentNPCs = {}
  self.InteractingObjectInstanceIDMapping = {}
  self.InstancePool = {}
  self.OnFunctionalNPCStateChangeHandle = self.ParentSubModule:RegisterFunctionalNPCStateChange(self.FunctionalNPCType, self, self.OnNormalConversationNPCStateChange)
  self.OnFunctionalNPCTaskCommonKeyHandle = self.FunctionalNPCSystem.FunctionalNPCTaskCommonKeyNotify:Register(self, self.OnTaskCommonKeyExecute)
  self.OnFunctionalNPCSetStateHandle = self.FunctionalNPCSystem.FunctionalNPCSetStateNotify:Register(self, self.OnSetNPCState)
  self.OnDoCullingCheckHandle = self.FunctionalNPCSystem.DoCullingCheckNotify:Register(self, self.DoCullingCheck)
  self.FunctionalNPCSystem:RegisterOnGetTemplateData(self.FunctionalNPCType, self, self.GetNPCInfoID)
  self:InitDataTable()
end

function s_Common_NormalConversationNPC:OnInitialize(WaitingList)
  self:CreateObjectPool()
end

function s_Common_NormalConversationNPC:CreateObjectPool()
  for i = 1, self.ParentSubModule.SubModuleConfig.NormalConversationObjectPoolSize do
    local Object = _SP.MakeClass(self.ParentSubModule.SubModuleConfig.NormalConversationNPCInstanceLuaTablePath).New()
    table.insert(self.InstancePool, Object)
  end
end

function s_Common_NormalConversationNPC:OnUnInitialize()
  self.CurrentNPCs = {}
  self.InteractingObjectInstanceIDMapping = {}
  self.FunctionTypeTable = {}
  self.FunctionPreloadTypeTable = {}
  self.FunctionUnloadTypeTable = {}
  if self.OnFunctionalNPCStateChangeHandle ~= nil then
    self.ParentSubModule:UnregisterFunctionalNPCStateChange(self.FunctionalNPCType, self.OnFunctionalNPCStateChangeHandle)
  end
  self.OnFunctionalNPCStateChangeHandle = nil
  if nil ~= self.OnFunctionalNPCTaskCommonKeyHandle and self.FunctionalNPCSystem.FunctionalNPCTaskCommonKeyNotify then
    self.FunctionalNPCSystem.FunctionalNPCTaskCommonKeyNotify:UnRegister(self.OnFunctionalNPCTaskCommonKeyHandle)
  end
  self.OnFunctionalNPCTaskCommonKeyHandle = nil
  if nil ~= self.OnFunctionalNPCSetStateHandle and self.FunctionalNPCSystem.FunctionalNPCSetStateNotify then
    self.FunctionalNPCSystem.FunctionalNPCSetStateNotify:UnRegister(self.OnFunctionalNPCSetStateHandle)
  end
  self.OnFunctionalNPCSetStateHandle = nil
  if nil ~= self.OnDoCullingCheckHandle and self.FunctionalNPCSystem.DoCullingCheckNotify then
    self.FunctionalNPCSystem.DoCullingCheckNotify:UnRegister(self.OnDoCullingCheckHandle)
  end
  self.OnDoCullingCheckHandle = nil
  self.FunctionalNPCSystem:UnregisterOnGetTemplateData(self.FunctionalNPCType)
  local FunctionalNPCCollisionSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPFunctionalNPCCollisionSystem.StaticClass())
  if FunctionalNPCCollisionSystem then
    FunctionalNPCCollisionSystem:Uninitialize()
  else
    _SP.Logger.LogError(string.format("s_Common_NormalConversationNPC:OnUnInitialize FunctionalNPCCollisionSystem not found"))
  end
  self.InstancePool = nil
end

function s_Common_NormalConversationNPC:OnClear(WaitingList)
  self:ClearAllNPCs()
end

function s_Common_NormalConversationNPC:InitDataTable()
  self.TemplateDataTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_NormalConversationNPCTable)
end

function s_Common_NormalConversationNPC:CallFunction(Type, Param1, Param2, InteractingObjectInstanceID)
  local InteractiveSystem = self.ParentSubModule.SubSystems.InteractiveSystem
  InteractiveSystem:InvokeAndFinishInteractive(Type, Param1, Param2, InteractingObjectInstanceID)
end

function s_Common_NormalConversationNPC:OnNormalConversationNPCStateChange(InstanceState, NPCData, Callback, ExtraInfo)
  local id = NPCData.ID
  local SwitchState = UE.ESPLEInstancesState
  if InstanceState == SwitchState.Load then
    if self.CurrentNPCs[id] == nil then
      self.CurrentNPCs[id] = self:LoadNormalConversationNPC(NPCData, ExtraInfo)
      if self.CurrentNPCs[id] ~= nil then
        self.CurrentNPCs[id].LoadFinishCallback = Callback
      else
        _SP.Logger.LogWarn(string.format("s_Common_NormalConversationNPC:OnNormalConversationNPCStateChange, NPC ID=%d, not found templateID=%d", NPCData.ID, NPCData.TemplateID))
      end
    else
      local ExistTemplateID = self.CurrentNPCs[id].InstanceData.TemplateID
      _SP.Logger.LogWarn("s_Common_NormalConversationNPC:OnNormalConversationNPCStateChange, same instance id, Id=%d, Template ID:%d, Exist TemplateID: %d", NPCData.ID, NPCData.TemplateID, ExistTemplateID)
    end
  elseif InstanceState == SwitchState.Active then
    if self.CurrentNPCs[id] == nil then
      self.CurrentNPCs[id] = self:LoadNormalConversationNPC(NPCData, ExtraInfo)
      if self.CurrentNPCs[id] ~= nil then
        self.CurrentNPCs[id].LoadFinishCallback = Callback
      else
        _SP.Logger.LogError(string.format("s_Common_NormalConversationNPC:OnNormalConversationNPCStateChange, NPC ID=%d, not found templateID=%d", NPCData.ID, NPCData.TemplateID))
      end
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
    self:UnloadNormalConversationNPC(NPCData)
  end
end

function s_Common_NormalConversationNPC:LoadNormalConversationNPC(NPCData, ExtraInfo)
  local id = NPCData.TemplateID
  if self.TemplateDataTable[id] == nil then
    _SP.Logger.LogWarn(string.format("s_Common_NormalConversationNPC:LoadNormalConversationNPC, NPC ID=%d, not found templateID=%d", NPCData.ID, NPCData.TemplateID))
    return nil
  end
  local FuncNpcCommonFunctionSystem = self:GetSubModuleOtherSystem("FuncNpcCommonFunctionSystem")
  if FuncNpcCommonFunctionSystem then
    FuncNpcCommonFunctionSystem:SetExtraFunctionData(NPCData.ID, self.FunctionalNPCType, self.TemplateDataTable[id], NPCData)
  end
  local NPCInstance = self:GetObjectFromPool(NPCData, ExtraInfo)
  NPCInstance:OnConstruct_Base(self, NPCData.ID, NPCData, self.TemplateDataTable[id], ExtraInfo)
  return NPCInstance
end

function s_Common_NormalConversationNPC:UnloadNormalConversationNPC(NPCData)
  local id = NPCData.ID
  local FunctionalNPC = self.CurrentNPCs[id]
  if FunctionalNPC.InteractingObjectHandle then
    self.InteractingObjectInstanceIDMapping[FunctionalNPC.InteractingObjectHandle.InteractingObjectInstanceID] = nil
  end
  FunctionalNPC:Destroy()
  self:ReturnObjectToPool(self.CurrentNPCs[id])
  self.CurrentNPCs[id] = nil
end

function s_Common_NormalConversationNPC:GetObjectFromPool(NPCData, ExtraInfo)
  local count = #self.InstancePool
  if count > 0 then
    local obj = self.InstancePool[count]
    self.InstancePool[count] = nil
    return obj
  else
    return _SP.MakeClass(self.ParentSubModule.SubModuleConfig.NormalConversationNPCInstanceLuaTablePath).New()
  end
end

function s_Common_NormalConversationNPC:ReturnObjectToPool(FunctionalNPC)
  self.InstancePool[#self.InstancePool + 1] = FunctionalNPC
end

function s_Common_NormalConversationNPC:ClearAllNPCs()
  for id, NPC in pairs(self.CurrentNPCs) do
    NPC:Destroy()
  end
  self.CurrentNPCs = {}
  self.InteractingObjectInstanceIDMapping = {}
end

function s_Common_NormalConversationNPC:GetInteractingObjectSystem()
  if self.InteractingSystem ~= nil then
    return self.InteractingSystem
  end
  local InteractingSubModule = self.ParentSubModule.MainModule:GetSubModule("InteractingObjectSubModule")
  if InteractingSubModule then
    self.InteractingSystem = InteractingSubModule:GetSubModuleSystem("ObjectLoaderSystem")
  end
  return self.InteractingSystem
end

function s_Common_NormalConversationNPC:GetBattleAreaModule()
  if self.BattleAreaModule ~= nil then
    return self.BattleAreaModule
  end
  self.BattleAreaModule = self.ParentSubModule.MainModule:GetSubModule("BattleAreaSubModule")
  return self.BattleAreaModule
end

function s_Common_NormalConversationNPC:OnTaskCommonKeyExecute(InstanceID)
  local NPCInstance = self.CurrentNPCs[InstanceID]
  if nil ~= NPCInstance then
    NPCInstance:TaskCommonKeyExecute()
  else
    _SP.Logger.Log(string.format("s_Common_NormalConversationNPC:OnTaskCommonKeyExecute, NPCInstance is nil, ID%d", InstanceID))
  end
end

function s_Common_NormalConversationNPC:OnSetNPCState(NPCInstanceID, TargetState)
  local NPCInstance = self.CurrentNPCs[NPCInstanceID]
  if nil ~= NPCInstance then
    NPCInstance:SetInteractingObjectState(TargetState)
  else
    _SP.Logger.Log(string.format("s_Common_NormalConversationNPC:OnSetNPCState, NPCInstance is nil, ID%d", NPCInstanceID))
  end
end

function s_Common_NormalConversationNPC:OnInteractingObjectSpawnFinished(InstanceID, InteractingObjectInstanceID)
  if self.CurrentNPCs[InstanceID] ~= nil then
    self.InteractingObjectInstanceIDMapping[InteractingObjectInstanceID] = InstanceID
  end
end

function s_Common_NormalConversationNPC:GetNPCInstance(InteractingObjectInstanceID)
  local InstanceID = self.InteractingObjectInstanceIDMapping[InteractingObjectInstanceID]
  local NPCInstance = nil ~= InstanceID and self.CurrentNPCs[InstanceID] or nil
  return NPCInstance
end

function s_Common_NormalConversationNPC:GetAdsorbedInfo(InteractingObjectInstanceID)
  local NPCInstance = self:GetNPCInstance(InteractingObjectInstanceID)
  if NPCInstance and NPCInstance.InstanceInfo then
    local bCanBeAdsorbed = NPCInstance.InstanceInfo.AdsorbedPosition
    if bCanBeAdsorbed then
      return true, NPCInstance.InstanceInfo.AdsorbedPosition
    end
  end
  return false, nil
end

function s_Common_NormalConversationNPC:DoCullingCheck()
  if self.FunctionalNPCSystem.VisibilityModule == nil then
    _SP.Logger.LogError(string.format("s_Common_NormalConversationNPC:DoCullingCheck, self.FunctionalNPCSystem.VisibilityModule is nil"))
    return
  end
  local VisibleFlag, CameraDistance
  for _, Instance in pairs(self.CurrentNPCs) do
    if Instance and not Instance.InstanceData.Dynamic then
      VisibleFlag = false
      if Instance.bVisible then
        VisibleFlag, CameraDistance = self.FunctionalNPCSystem.VisibilityModule:CheckStaticObjectVisibility(Instance.InstanceData.ID, self.FunctionalNPCSystem.SystemNameIndex, Instance.InstanceData.Position.x, Instance.InstanceData.Position.y, Instance.InstanceData.Position.z, self.FunctionalNPCSystem.MaxVisibleDistanceOut)
        if VisibleFlag and CameraDistance > self.FunctionalNPCSystem.MaxVisibleDistanceOut then
          VisibleFlag = false
        end
      else
        VisibleFlag, CameraDistance = self.FunctionalNPCSystem.VisibilityModule:CheckStaticObjectVisibility(Instance.InstanceData.ID, self.FunctionalNPCSystem.SystemNameIndex, Instance.InstanceData.Position.x, Instance.InstanceData.Position.y, Instance.InstanceData.Position.z, self.FunctionalNPCSystem.MaxVisibleDistanceIn)
        if VisibleFlag and CameraDistance > self.FunctionalNPCSystem.MaxVisibleDistanceIn then
          VisibleFlag = false
        end
      end
      Instance:SetVisibility(VisibleFlag)
    end
  end
end

function s_Common_NormalConversationNPC:GetNPCInfoID(InstanceID, TemplateID, OutTemplateData)
  local TemplateData = self.TemplateDataTable[TemplateID]
  if TemplateData then
    OutTemplateData.NPCInfoID = TemplateData.NPCInfoID
  end
end

function s_Common_NormalConversationNPC:GetNPCTemplateDataByID(TemplateID)
  return self.TemplateDataTable[TemplateID]
end

return s_Common_NormalConversationNPC
