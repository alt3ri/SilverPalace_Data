local s_CSM_CompanionNPCSystem = _SP.MakeClass("Module/CommonSubModule/SubModule_FunctionalNPC/ModuleSystem/SubSystems/s_Common_NormalConversationNPC")

function s_CSM_CompanionNPCSystem:OnConstruct()
  _SP.Logger.Log("s_CSM_CompanionNPCSystem:OnConstruct")
  self.FunctionalNPCType = _SP.DataManager.DataEnumTypeConfig.FunctionalNPCType.CompanionNPC
  self.ParentSubModule.SubModuleConfig.FunctionalNPCTemplateTableName[self.FunctionalNPCType] = _SP.DataManager.DBConfig.TableType.C_CompanionNPCTable
  self.FunctionalNPCSystem = self.ParentSubModule.SubSystems.FunctionalNPC
  self.CurrentNPCs = {}
  self.InteractingObjectInstanceIDMapping = {}
  self.InstancePool = {}
  self.FunctionalNPCSystem:RegisterNavPositionDelegate(self.FunctionalNPCType, self, self.OnCalcNavPosition)
  self.OnFunctionalNPCStateChangeHandle = self.ParentSubModule:RegisterFunctionalNPCStateChange(self.FunctionalNPCType, self, self.OnNormalConversationNPCStateChange)
  self.OnFunctionalNPCTaskCommonKeyHandle = self.FunctionalNPCSystem.FunctionalNPCTaskCommonKeyNotify:Register(self, self.OnTaskCommonKeyExecute)
  self.OnFunctionalNPCSetStateHandle = self.FunctionalNPCSystem.FunctionalNPCSetStateNotify:Register(self, self.OnSetNPCState)
  self.OnDoCullingCheckHandle = self.FunctionalNPCSystem.DoCullingCheckNotify:Register(self, self.DoCullingCheck)
  self.FunctionalNPCSystem:RegisterOnGetTemplateData(self.FunctionalNPCType, self, self.GetNPCInfoID)
  self.OnCompanionNPCPointReachedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnCompanionNPCFinishedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnCompanionBehvaiorChangedHandle = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnCompanionBehaviorChanged, self, self.OnCompanionBehvaiorChanged)
  self.OnPointReachedCppEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnPostCompanionPointArrive, self, self.OnPostCompanionPointArrive)
  self.OnFinishedCppEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnCompanionSplineFinished, self, self.OnSplineFinished)
  local RoleManagerModule = self:GetOtherSubModule("RoleManager")
  if RoleManagerModule then
    self.CharacterOperatorSystem = RoleManagerModule:GetSubModuleSystem("CharacterOperatorSystem")
    if self.CharacterOperatorSystem then
      self.onRoleChangedHandle = self.CharacterOperatorSystem.onCurrentCharacterChangedEvent:Register(self, self.OnRoleChanged)
    else
      _SP.Logger.LogError("s_CSM_CompanionNPCSystem:OnConstruct : CharacterOperatorSystem is nil")
    end
  end
  self:InitDataTable()
  self.bInitialized = false
  self.bInRidingForPlayer = false
end

function s_CSM_CompanionNPCSystem:OnInitialize(WaitingList)
  s_CSM_CompanionNPCSystem.Super.OnInitialize(self, WaitingList)
  self.bInitialized = true
  local SystemStateObserver = self:GetOtherSubModule("SystemStateObserver")
  if SystemStateObserver then
    self.OnRideStateChangeHandle = SystemStateObserver:RegisterStateChanged(_SP.DataManager.DataEnumTypeConfig.SystemDisableSource.Riding, self, self.OnRidingStateChanged)
  else
    _SP.Logger.LogError("s_CSM_CompanionNPCSystem:OnInitialize, invalid SystemStateObserver")
  end
  self.OnWorldStateChangeHandle = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnWorldStateChange)
  self.OnTrackTaskChangeBindID = nil
  local TaskNavModule = _SP.ModuleManager:GetSubModule("TaskNavModule")
  if nil ~= TaskNavModule then
    self.OnTrackTaskChangeBindID = TaskNavModule:RegisterOnTrackTaskChange_All(self, self.OnCompanionTrackTaskChange)
  end
end

function s_CSM_CompanionNPCSystem:OnUnInitialize()
  if self.OnCompanionBehvaiorChangedHandle then
    _SP.CppEventCenter:UnRegisterCppEvent(self.OnCompanionBehvaiorChangedHandle)
    self.OnCompanionBehvaiorChangedHandle = nil
  end
  if self.OnPointReachedCppEventID then
    _SP.CppEventCenter:UnRegisterCppEvent(self.OnPointReachedCppEventID)
    self.OnPointReachedCppEventID = nil
  end
  if self.OnFinishedCppEventID then
    _SP.CppEventCenter:UnRegisterCppEvent(self.OnFinishedCppEventID)
    self.OnFinishedCppEventID = nil
  end
  if self.CharacterOperatorSystem then
    self.CharacterOperatorSystem.onCurrentCharacterChangedEvent:UnRegister(self.onRoleChangedHandle)
  end
  if self.OnRideStateChangeHandle then
    local SystemStateObserver = self:GetOtherSubModule("SystemStateObserver")
    if SystemStateObserver then
      SystemStateObserver:UnRegisterStateChanged(_SP.DataManager.DataEnumTypeConfig.SystemDisableSource.Riding, self.OnRideStateChangeHandle)
    end
    self.OnRideStateChangeHandle = nil
  end
  self.FunctionalNPCSystem:UnregisterNavPositionDelegate(self.FunctionalNPCType)
  if nil ~= self.OnTrackTaskChangeBindID then
    local TaskNavModule = _SP.ModuleManager:GetSubModule("TaskNavModule")
    if nil ~= TaskNavModule then
      TaskNavModule:UnRegisterOnTrackTaskChange_All(self.OnTrackTaskChangeBindID)
    end
    self.OnTrackTaskChangeBindID = nil
  end
  if nil ~= self.OnWorldStateChangeHandle then
    _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.OnWorldStateChangeHandle)
  end
  self.OnWorldStateChangeHandle = nil
  s_CSM_CompanionNPCSystem.Super.OnUnInitialize(self)
end

function s_CSM_CompanionNPCSystem:InitDataTable()
  self.TemplateDataTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CompanionNPCTable)
end

function s_CSM_CompanionNPCSystem:OnNormalConversationNPCStateChange(InstanceState, NPCData, Callback, ExtraInfo)
  s_CSM_CompanionNPCSystem.Super.OnNormalConversationNPCStateChange(self, InstanceState, NPCData, Callback, ExtraInfo)
end

function s_CSM_CompanionNPCSystem:CreateObjectPool()
  for i = 1, self.ParentSubModule.SubModuleConfig.CompanionNPCObjectPoolSize do
    local Object = _SP.MakeClass(self.ParentSubModule.SubModuleConfig.CompanionNPCInstanceLuaTablePath).New()
    self.InstancePool[#self.InstancePool + 1] = Object
  end
end

function s_CSM_CompanionNPCSystem:GetObjectFromPool(NPCData, ExtraInfo)
  local count = #self.InstancePool
  if count > 0 then
    local obj = self.InstancePool[count]
    self.InstancePool[count] = nil
    return obj
  else
    return _SP.MakeClass(self.ParentSubModule.SubModuleConfig.CompanionNPCInstanceLuaTablePath).New()
  end
end

function s_CSM_CompanionNPCSystem:GetCompanionNPCInstance(InstanceID)
  return self.CurrentNPCs[InstanceID]
end

function s_CSM_CompanionNPCSystem:GetCompanionNPCByInteractingObjectID(InteractingObjectInstanceID)
  return self:GetNPCInstance(InteractingObjectInstanceID)
end

function s_CSM_CompanionNPCSystem:StartCompanion(InstanceID)
  local NPCInst = self.CurrentNPCs[InstanceID]
  if NPCInst then
    NPCInst:StartCompanion()
  else
    _SP.Logger.LogWarn(string.format("s_CSM_CompanionNPCSystem:StartCompanion, NPCInst is nil, InstanceID=%d", InstanceID))
  end
end

function s_CSM_CompanionNPCSystem:StopCompanion(InstanceID)
  local NPCInst = self.CurrentNPCs[InstanceID]
  if NPCInst then
    NPCInst:StopCompanion()
  else
    _SP.Logger.LogWarn(string.format("s_CSM_CompanionNPCSystem:StopCompanion, NPCInst is nil, InstanceID=%d", InstanceID))
  end
end

function s_CSM_CompanionNPCSystem:OnRoleChanged()
  for _, NPCInst in pairs(self.CurrentNPCs) do
    NPCInst:OnRoleChanged()
  end
end

function s_CSM_CompanionNPCSystem:OnWorldStateChange(FromWorldState, ToWorldState)
  local bEnterFighting
  if ToWorldState.EWS == UE.EWorldState.EWS_PreFight then
    bEnterFighting = true
  elseif FromWorldState.EWS == UE.EWorldState.EWS_PostFight or FromWorldState.EWS == UE.EWorldState.EWS_Die then
    bEnterFighting = false
  elseif FromWorldState.EWS == UE.EWorldState.EWS_Fight and ToWorldState.EWS ~= UE.EWorldState.EWS_PostFight then
    bEnterFighting = false
  end
  if nil ~= bEnterFighting then
    _SP.Logger.LogFormat("s_CSM_CompanionNPCSystem:OnWorldStateChange, bEnterFighting:%s", tostring(bEnterFighting))
    for _, NPCInst in pairs(self.CurrentNPCs) do
      NPCInst:SetSuspendReason(NPCInst.EFadeReason.Fighting, bEnterFighting)
    end
  end
end

function s_CSM_CompanionNPCSystem:OnRidingStateChanged(bInRiding)
  self.bInRidingForPlayer = bInRiding
  for _, NPCInst in pairs(self.CurrentNPCs) do
    NPCInst:OnRidingStateChanged(bInRiding)
  end
end

function s_CSM_CompanionNPCSystem:OnCompanionTrackTaskChange(taskType, newTaskID)
  local TaskNavModule = _SP.ModuleManager:GetSubModule("TaskNavModule")
  local curTrackTaskID = TaskNavModule and TaskNavModule:GetCurTrackTaskID()
  for _, NPCInst in pairs(self.CurrentNPCs) do
    NPCInst:OnTaskChange(curTrackTaskID)
  end
end

function s_CSM_CompanionNPCSystem:SetEnableDebug(bEnable)
end

function s_CSM_CompanionNPCSystem:OnCompanionBehvaiorChanged(InteractingObjectInstanceID)
  local NPCInstanceID = self.InteractingObjectInstanceIDMapping[InteractingObjectInstanceID]
  if nil ~= NPCInstanceID then
    local NPCInstance = self.CurrentNPCs[NPCInstanceID]
    NPCInstance:UpdateSplineNode()
    _SP.Logger.LogFormat("s_CSM_CompanionNPCSystem:OnCompanionBehvaiorChanged")
  else
    _SP.Logger.LogError("s_CSM_CompanionNPCSystem:OnCompanionBehvaiorChanged, invalid instance id, object instance id:%d", InteractingObjectInstanceID)
  end
end

function s_CSM_CompanionNPCSystem:OnPostCompanionPointArrive(InteractingObjectInstanceID)
  local NPCInstanceID = self.InteractingObjectInstanceIDMapping[InteractingObjectInstanceID]
  if nil ~= NPCInstanceID then
    local NPCInstance = self.CurrentNPCs[NPCInstanceID]
    local CurrentPointIndex = NPCInstance and NPCInstance:GetCurSplinePointIndex() or -1
    self.OnCompanionNPCPointReachedDelegate:Broadcast(NPCInstanceID, CurrentPointIndex)
    _SP.Logger.LogFormat("s_CSM_CompanionNPCSystem:OnPostCompanionPointArrive, PointIndex:%d", CurrentPointIndex)
  end
end

function s_CSM_CompanionNPCSystem:OnSplineFinished(InteractingObjectInstanceID)
  local NPCInstanceID = self.InteractingObjectInstanceIDMapping[InteractingObjectInstanceID]
  if nil ~= NPCInstanceID then
    self.OnCompanionNPCFinishedDelegate:Broadcast(NPCInstanceID)
  else
    _SP.Logger.LogError("s_CSM_CompanionNPCSystem:OnPointReached, invalid instance id, object instance id:%d", InteractingObjectInstanceID)
  end
end

function s_CSM_CompanionNPCSystem:RegisterOnPointReached(Object, Callback)
  return self.OnCompanionNPCPointReachedDelegate:Register(Object, Callback)
end

function s_CSM_CompanionNPCSystem:UnRegisterOnPointReached(ID)
  self.OnCompanionNPCPointReachedDelegate:UnRegister(ID)
end

function s_CSM_CompanionNPCSystem:RegisterOnPointFinished(Object, Callback)
  return self.OnCompanionNPCFinishedDelegate:Register(Object, Callback)
end

function s_CSM_CompanionNPCSystem:UnRegisterOnPointFinished(ID)
  self.OnCompanionNPCFinishedDelegate:UnRegister(ID)
end

function s_CSM_CompanionNPCSystem:OnCalcNavPosition(InstanceID, NPCData, OutVector)
  local NPCInst = self.CurrentNPCs[InstanceID]
  local bOverrideActorPosition = false
  if NPCInst and NPCInst.InteractingObjectHandle then
    local ActorTransform = NPCInst.InteractingObjectHandle:GetInteractingObjectActorTransform()
    if ActorTransform then
      local ActorPosition = ActorTransform.Translation
      OutVector.x = ActorPosition.X
      OutVector.y = ActorPosition.Y
      OutVector.z = ActorPosition.Z
      bOverrideActorPosition = true
    end
  end
  if not bOverrideActorPosition then
    OutVector.x = NPCData.Position.x
    OutVector.y = NPCData.Position.y
    OutVector.z = NPCData.Position.z
  end
end

return s_CSM_CompanionNPCSystem
