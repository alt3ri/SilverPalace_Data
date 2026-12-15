local s_CSM_FNPC_FunctionalNPCDebugSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_FNPC_FunctionalNPCDebugSystem:OnConstruct(waitingList)
end

function s_CSM_FNPC_FunctionalNPCDebugSystem:OnInitialize(waitingList)
  local InteractingObjectSubModule = _SP.ModuleManager:GetSubModule("InteractingObjectSubModule")
  if InteractingObjectSubModule then
    self.InteractingObjectLoaderSystem = InteractingObjectSubModule:GetSubModuleSystem("ObjectLoaderSystem")
  end
  if self.InteractingObjectLoaderSystem == nil then
    _SP.Logger.LogWarn("[FuncNPCDebug]:InteractingObjectLoaderSystem is nil")
    return
  end
  self.InteractableObjectRecords = {}
  self.InteractableObjectRecordsByInstanceID = {}
  self.InteractableObjectRequestID = 0
  self.NPCData = nil
end

function s_CSM_FNPC_FunctionalNPCDebugSystem:OnInitializeNetworkData(waitingList)
end

function s_CSM_FNPC_FunctionalNPCDebugSystem:OnActive()
end

function s_CSM_FNPC_FunctionalNPCDebugSystem:OnClear(waitingList)
  self:DestroyAllInteractableObjectRecords()
end

function s_CSM_FNPC_FunctionalNPCDebugSystem:OnUnInitialize()
  self:DestroyAllInteractableObjectRecords()
  self.InteractableObjectRecords = nil
  self.InteractableObjectRecordsByInstanceID = nil
  self.InteractableObjectRequestID = 0
end

function s_CSM_FNPC_FunctionalNPCDebugSystem:GetSpawnLocAndRot()
  local RoleManagerSubModule = _SP.ModuleManager:GetSubModule("RoleManager")
  local PlayerPosX, PlayerPosY, PlayerPosZ = RoleManagerSubModule:GetCurrentCharacterFeetLocation()
  local PlayerPosition = UE.FVector(PlayerPosX, PlayerPosY, PlayerPosZ)
  local PlayerRot = RoleManagerSubModule:GetCharacterTransform().Rotation:ToRotator()
  local SpawnLocation = PlayerPosition + PlayerRot:GetForwardVector() * 200
  SpawnLocation = _SP.BaseType.FVector:new(SpawnLocation.X, SpawnLocation.Y, SpawnLocation.Z)
  local SpawnRot = _SP.BaseType.FRotator:new(PlayerRot.Pitch, PlayerRot.Yaw + 180, PlayerRot.Roll)
  return SpawnLocation, SpawnRot
end

function s_CSM_FNPC_FunctionalNPCDebugSystem:GM_Create_NPC(ID)
  if nil == ID then
    return
  end
  local Loc, Rot = self:GetSpawnLocAndRot()
  local NPCData = {}
  NPCData.TemplateID = ID
  NPCData.ID = 99999999
  NPCData.StartState = 0
  NPCData.Position = Loc
  NPCData.Rotation = Rot
  NPCData.Type = _SP.DataManager.DataEnumTypeConfig.FunctionalNPCType.NormalConversationNPC
  local Callback = {
    func = self.OnNPCCreateOver,
    obj = self
  }
  self.NPCData = NPCData
  local FunctionalNPC = _SP.ModuleManager.CurrentModule:GetSubModule("FunctionalNPCModule")
  FunctionalNPC:CustomInstanceStateChange(UE.ESPLEInstancesState.Load, NPCData)
  FunctionalNPC:CustomInstanceStateChange(UE.ESPLEInstancesState.Active, NPCData, Callback)
end

function s_CSM_FNPC_FunctionalNPCDebugSystem:OnNPCCreateOver(ID)
  _SP.Logger.Log(string.format("[FuncNPCDebug]:npc create over,ID:[%d]", ID))
end

function s_CSM_FNPC_FunctionalNPCDebugSystem:GM_TestNPC_SetState(State)
  local FunctionalNPC = _SP.ModuleManager.CurrentModule:GetSubModule("FunctionalNPCModule")
  FunctionalNPC:SetNPCState(99999999, State)
end

function s_CSM_FNPC_FunctionalNPCDebugSystem:GM_Unload_NPC()
  if self.NPCData == nil then
    return
  end
  _SP.Logger.Log(string.format("[FuncNPCDebug]:unload npc"))
  local FunctionalNPC = _SP.ModuleManager.CurrentModule:GetSubModule("FunctionalNPCModule")
  FunctionalNPC:CustomInstanceStateChange(UE.ESPLEInstancesState.Unload, self.NPCData)
  self.NPCData = nil
end

function s_CSM_FNPC_FunctionalNPCDebugSystem:GM_Create_InteractableObject(ID)
  if nil == ID then
    _SP.Logger.Log("[FuncNPCDebug]:gm create object, id is nil")
    return
  end
  if nil == self.InteractingObjectLoaderSystem then
    _SP.Logger.LogWarn("[FuncNPCDebug]:create object,loader is nil")
    return
  end
  if nil == self.InteractableObjectRecords then
    self.InteractableObjectRecords = {}
  end
  if nil == self.InteractableObjectRecordsByInstanceID then
    self.InteractableObjectRecordsByInstanceID = {}
  end
  self.InteractableObjectRequestID = (self.InteractableObjectRequestID or 0) + 1
  local Record = {
    RequestID = self.InteractableObjectRequestID,
    TemplateID = ID,
    ObjectLoadHandle = nil,
    ObjectCreateHandle = nil,
    ObjectInstanceID = nil
  }
  self.InteractableObjectRecords[Record.RequestID] = Record
  _SP.Logger.Log(string.format("[FuncNPCDebug]:create object,ID:[%d],RequestID:[%d]", ID, Record.RequestID))
  Record.ObjectLoadHandle = self.InteractingObjectLoaderSystem:LoadInteractingObject(ID, "FunctionalNPCDebug")
  if nil == Record.ObjectLoadHandle then
    self.InteractableObjectRecords[Record.RequestID] = nil
    _SP.Logger.LogWarn(string.format("[FuncNPCDebug]:create object,ID:[%d] load handle is nil", ID))
    return
  end
  Record.ObjectLoadHandle.OnLoadingOver:Bind(self, self.OnObjectLoadOver, Record)
end

function s_CSM_FNPC_FunctionalNPCDebugSystem:OnObjectLoadOver(ID, Record)
  if nil == Record or nil == self.InteractableObjectRecords or self.InteractableObjectRecords[Record.RequestID] ~= Record or ID ~= Record.TemplateID then
    _SP.Logger.LogWarn("[FuncNPCDebug]:object load over,invalid record")
    return
  end
  local ObjectLoadHandle = Record.ObjectLoadHandle
  if nil == ObjectLoadHandle then
    return
  end
  ObjectLoadHandle.OnLoadingOver:UnBind()
  local Loc, Rot = self:GetSpawnLocAndRot()
  local LocationUE = _SP.TypeConversion.NewTransform(Loc, Rot)
  _SP.Logger.Log(string.format("[FuncNPCDebug]:object load over,ID:[%d],RequestID:[%d]", ID, Record.RequestID))
  Record.ObjectCreateHandle = ObjectLoadHandle:CreateLoadedInteractingObject(LocationUE, 0, true)
  if nil == Record.ObjectCreateHandle then
    _SP.Logger.LogWarn(string.format("[FuncNPCDebug]:object create failed,ID:[%d],RequestID:[%d]", ID, Record.RequestID))
    self:DestroyInteractableObjectRecord(Record)
    return
  end
  Record.ObjectCreateHandle.Delegate_OnInteractingCreateOver:Bind(self, self.OnObjectCreateOver, Record)
  Record.ObjectCreateHandle.Delegate_OnInteractingStateChange:Bind(self, self.OnObjectStateChange, Record)
end

function s_CSM_FNPC_FunctionalNPCDebugSystem:OnObjectCreateOver(ID, Record)
  if nil == Record or nil == self.InteractableObjectRecords or self.InteractableObjectRecords[Record.RequestID] ~= Record then
    return
  end
  Record.ObjectInstanceID = ID
  self.InteractableObjectRecordsByInstanceID[ID] = Record
  _SP.Logger.Log(string.format("[FuncNPCDebug]:object create over,TemplateID:[%d],InstanceID:[%d]", Record.TemplateID, ID))
  Record.ObjectCreateHandle.Delegate_OnInteractingCreateOver:UnBind()
end

function s_CSM_FNPC_FunctionalNPCDebugSystem:OnObjectStateChange(ID, LastState, CurrentState, Record)
  if nil == Record or nil == self.InteractableObjectRecords or self.InteractableObjectRecords[Record.RequestID] ~= Record or Record.ObjectInstanceID ~= ID then
    return
  end
  _SP.Logger.Log(string.format("[FuncNPCDebug]:object state change,TemplateID:[%d],InstanceID:[%d],LastState:[%d],CurrentState:[%d]", Record.TemplateID, ID, LastState, CurrentState))
end

function s_CSM_FNPC_FunctionalNPCDebugSystem:GM_Unload_Object(ObjectInstanceID)
  ObjectInstanceID = tonumber(ObjectInstanceID)
  if nil == ObjectInstanceID then
    _SP.Logger.Log("[FuncNPCDebug]:unload object,instance id is nil")
    return
  end
  local Record = self.InteractableObjectRecordsByInstanceID and self.InteractableObjectRecordsByInstanceID[ObjectInstanceID]
  if nil == Record then
    _SP.Logger.LogWarn(string.format("[FuncNPCDebug]:unload object,InstanceID:[%d] not found", ObjectInstanceID))
    return
  end
  _SP.Logger.Log(string.format("[FuncNPCDebug]:unload object,InstanceID:[%d],TemplateID:[%d]", ObjectInstanceID, Record.TemplateID))
  self:DestroyInteractableObjectRecord(Record)
end

function s_CSM_FNPC_FunctionalNPCDebugSystem:DestroyInteractableObjectRecord(Record)
  if nil == Record or Record.bDestroying == true then
    return
  end
  Record.bDestroying = true
  if nil ~= self.InteractableObjectRecords and self.InteractableObjectRecords[Record.RequestID] == Record then
    self.InteractableObjectRecords[Record.RequestID] = nil
  end
  if nil ~= self.InteractableObjectRecordsByInstanceID and nil ~= Record.ObjectInstanceID and self.InteractableObjectRecordsByInstanceID[Record.ObjectInstanceID] == Record then
    self.InteractableObjectRecordsByInstanceID[Record.ObjectInstanceID] = nil
  end
  local ObjectHandle = Record.ObjectCreateHandle
  Record.ObjectCreateHandle = nil
  if nil ~= ObjectHandle then
    ObjectHandle.Delegate_OnInteractingCreateOver:UnBind()
    ObjectHandle.Delegate_OnInteractingStateChange:UnBind()
    local ObjectLoader = self.InteractingObjectLoaderSystem
    local bPendingCreate = false
    if nil ~= ObjectLoader and nil ~= ObjectLoader.PendingCreateQueue then
      for Index = #ObjectLoader.PendingCreateQueue, 1, -1 do
        if ObjectLoader.PendingCreateQueue[Index] == ObjectHandle then
          table.remove(ObjectLoader.PendingCreateQueue, Index)
          bPendingCreate = true
        end
      end
    end
    if bPendingCreate and nil ~= ObjectLoader then
      if nil ~= ObjectLoader.ObjectHandleList and ObjectLoader.ObjectHandleList[ObjectHandle.InteractingObjectInstanceID] == ObjectHandle then
        ObjectLoader.ObjectHandleList[ObjectHandle.InteractingObjectInstanceID] = nil
      end
      if nil ~= ObjectLoader.ReturnObjectHandleToPool then
        ObjectLoader:ReturnObjectHandleToPool(ObjectHandle)
      end
    else
      ObjectHandle:DestroyInteractingObject()
    end
  end
  local LoadingHandle = Record.ObjectLoadHandle
  Record.ObjectLoadHandle = nil
  if nil ~= LoadingHandle then
    local ObjectLoader = self.InteractingObjectLoaderSystem
    if nil ~= ObjectLoader then
      if nil ~= ObjectLoader.PendingLoadQueue then
        for Index = #ObjectLoader.PendingLoadQueue, 1, -1 do
          if ObjectLoader.PendingLoadQueue[Index] == LoadingHandle then
            table.remove(ObjectLoader.PendingLoadQueue, Index)
          end
        end
      end
      if nil ~= ObjectLoader.LoadingHandleList and ObjectLoader.LoadingHandleList[Record.TemplateID] == LoadingHandle then
        ObjectLoader.LoadingHandleList[Record.TemplateID] = nil
      end
    end
    LoadingHandle:OnUnInitialize()
  end
end

function s_CSM_FNPC_FunctionalNPCDebugSystem:DestroyAllInteractableObjectRecords()
  if self.InteractableObjectRecords == nil then
    return
  end
  local RequestIDs = {}
  for RequestID in pairs(self.InteractableObjectRecords) do
    RequestIDs[#RequestIDs + 1] = RequestID
  end
  for _, RequestID in ipairs(RequestIDs) do
    self:DestroyInteractableObjectRecord(self.InteractableObjectRecords[RequestID])
  end
end

function s_CSM_FNPC_FunctionalNPCDebugSystem:GM_TestFunc_Object()
  _SP.Logger.Log(string.format("[GM]:test func,lua call"))
end

return s_CSM_FNPC_FunctionalNPCDebugSystem
