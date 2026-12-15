local s_CSM_FNPC_SequencePlayer = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_FNPC_SequencePlayer:OnConstruct()
  self.FunctionalNPCType = _SP.DataManager.DataEnumTypeConfig.FunctionalNPCType.SequencePlayer
  self.CurrentNPCs = {}
  self.InstancePool = {}
  self.OnFunctionalNPCStateChangeHandle = self.ParentSubModule:RegisterFunctionalNPCStateChange(self.FunctionalNPCType, self, self.OnSequencePlayerStateChange)
  self.TemplateDataTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SequencePlayerTable)
end

function s_CSM_FNPC_SequencePlayer:OnInitialize()
  self:CreateObjectPool()
end

function s_CSM_FNPC_SequencePlayer:OnUnInitialize()
  if self.OnFunctionalNPCStateChangeHandle ~= nil then
    self.ParentSubModule:UnregisterFunctionalNPCStateChange(self.FunctionalNPCType, self.OnFunctionalNPCStateChangeHandle)
    self.OnFunctionalNPCStateChangeHandle = nil
  end
  self.InstancePool = {}
  self.CurrentNPCs = {}
end

function s_CSM_FNPC_SequencePlayer:LoadSequencePlayerInstance(NPCData)
  local TemplateData = self.TemplateDataTable[NPCData.TemplateID]
  if nil == TemplateData then
    _SP.Logger.LogWarn(string.format("s_CSM_FNPC_SequencePlayer:LoadSequencePlayerInstance, C_SequencePlayerTable[%d] is nil", NPCData.TemplateID))
    return
  end
  local NPCInstance = self:GetObjectFromPool()
  NPCInstance:OnConstruct_Base(self, NPCData.ID, NPCData, TemplateData)
  NPCInstance:Construct(TemplateData)
  return NPCInstance
end

function s_CSM_FNPC_SequencePlayer:UnLoadSequencePlayerInstance(NPCData)
  local NPCInstance = self.CurrentNPCs[NPCData.ID]
  if nil ~= NPCInstance then
    NPCInstance:Destroy()
    self:ReturnObjectToPool(NPCInstance)
    self.CurrentNPCs[NPCData.ID] = nil
  end
end

function s_CSM_FNPC_SequencePlayer:OnSequencePlayerStateChange(InstanceState, NPCData, Callback)
  local InstanceID = NPCData.ID
  local SwitchState = UE.ESPLEInstancesState
  if InstanceState == SwitchState.Load then
    if self.CurrentNPCs[InstanceID] == nil then
      _SP.Logger.Log(string.format("s_CSM_FNPC_SequencePlayer:Load, InstanceID:%d", InstanceID))
      self.CurrentNPCs[InstanceID] = self:LoadSequencePlayerInstance(NPCData)
    end
  elseif InstanceState == SwitchState.Active then
    if self.CurrentNPCs[InstanceID] ~= nil then
      _SP.Logger.Log(string.format("s_CSM_FNPC_SequencePlayer:Active, InstanceID:%d", InstanceID))
      self.CurrentNPCs[InstanceID]:OnActive()
    else
      self.CurrentNPCs[InstanceID] = self:LoadSequencePlayerInstance(NPCData)
      _SP.Logger.Log(string.format("s_CSM_FNPC_SequencePlayer:Active, create"))
    end
  elseif InstanceState == SwitchState.Deactive then
    if self.CurrentNPCs[InstanceID] ~= nil then
      _SP.Logger.Log(string.format("s_CSM_FNPC_SequencePlayer:Deactive, InstanceID:%d", InstanceID))
      self.CurrentNPCs[InstanceID]:Deactive()
    end
  elseif InstanceState == SwitchState.Unload and self.CurrentNPCs[InstanceID] ~= nil then
    _SP.Logger.Log(string.format("s_CSM_FNPC_SequencePlayer:Unload, InstanceID:%d", InstanceID))
    self.CurrentNPCs[InstanceID]:UnLoad()
    self:UnLoadSequencePlayerInstance(NPCData)
  end
end

function s_CSM_FNPC_SequencePlayer:CreateObjectPool()
  for index = 1, self.ParentSubModule.SubModuleConfig.SequencePlayerObjectPoolSize do
    local Object = _SP.MakeClass(self.ParentSubModule.SubModuleConfig.SequencePlayerInstanceLuaTablePath).New()
    table.insert(self.InstancePool, Object)
  end
end

function s_CSM_FNPC_SequencePlayer:GetObjectFromPool()
  local count = #self.InstancePool
  if count > 0 then
    local obj = self.InstancePool[count]
    self.InstancePool[count] = nil
    return obj
  else
    return _SP.MakeClass(self.ParentSubModule.SubModuleConfig.SequencePlayerInstanceLuaTablePath).New()
  end
end

function s_CSM_FNPC_SequencePlayer:ReturnObjectToPool(Object)
  self.InstancePool[#self.InstancePool + 1] = Object
end

function s_CSM_FNPC_SequencePlayer:GetSequenceSystem()
  if self.SequenceSystem ~= nil then
    return self.SequenceSystem
  end
  local SequenceModule = self:GetOtherSubModule("SPSequenceManager")
  if nil ~= SequenceModule then
    self.SequenceSystem = SequenceModule:GetSubModuleSystem("SPSequenceManager")
    return self.SequenceSystem
  else
    _SP.Logger.LogWarn(string.format("s_CSM_FNPC_SequencePlayer:GetSequenceSystem, SequenceModule is nil"))
    return nil
  end
end

function s_CSM_FNPC_SequencePlayer:PlaySequence(InstanceId, SequenceIndex, FinishCallback)
  _SP.Logger.Log(string.format("s_CSM_FNPC_SequencePlayer:PlaySequence, InstanceId:%s, SequenceIndex:%s", tostring(InstanceId), tostring(SequenceIndex)))
  local NPCInstance = self.CurrentNPCs[InstanceId]
  if nil ~= NPCInstance then
    _SP.Logger.Log(string.format("s_CSM_FNPC_SequencePlayer:PlaySequence, InstanceId:%d", InstanceId))
    return NPCInstance:PlaySequence(SequenceIndex, FinishCallback)
  else
    _SP.Logger.LogWarn(string.format("s_CSM_FNPC_SequencePlayer:PlaySequence, invalid InstanceId:%s", tostring(InstanceId)))
  end
  return false
end

function s_CSM_FNPC_SequencePlayer:Debug_CreateTaskPersistentObject(InID)
  local RoleManagerSubModule = _SP.ModuleManager:GetSubModule("RoleManager")
  local PlayerPosX, PlayerPosY, PlayerPosZ = RoleManagerSubModule:GetCurrentCharacterFeetLocation()
  local PlayerPosition = UE.FVector(PlayerPosX, PlayerPosY, PlayerPosZ)
  local PlayerRot = RoleManagerSubModule:GetCharacterTransform().Rotation:ToRotator()
  local SpawnLocation = PlayerPosition + PlayerRot:GetForwardVector() * 200
  SpawnLocation = _SP.BaseType.FVector:new(SpawnLocation.X, SpawnLocation.Y, SpawnLocation.Z)
  local SpawnRot = _SP.BaseType.FRotator:new(PlayerRot.Pitch, PlayerRot.Yaw + 180, PlayerRot.Roll)
  local TempNPCData = {}
  TempNPCData.TemplateID = InID
  TempNPCData.ID = 99999999
  TempNPCData.StartState = 0
  TempNPCData.Position = SpawnLocation
  TempNPCData.Rotation = SpawnRot
  TempNPCData.Type = _SP.DataManager.DataEnumTypeConfig.FunctionalNPCType.SequencePlayer
  local Callback = {
    func = self.OnDebugNPCShow,
    obj = self
  }
  local FunctionalNPC = _SP.ModuleManager.CurrentModule:GetSubModule("FunctionalNPCModule")
  FunctionalNPC:CustomInstanceStateChange(UE.ESPLEInstancesState.Load, TempNPCData)
  FunctionalNPC:CustomInstanceStateChange(UE.ESPLEInstancesState.Active, TempNPCData, Callback)
end

function s_CSM_FNPC_SequencePlayer:OnDebugNPCShow(NPCID)
end

function s_CSM_FNPC_SequencePlayer:Debug_SequencePlayer_PlaySequence(Index)
  local Instance = self.CurrentNPCs[99999999]
  if nil ~= Instance then
    _SP.Logger.Log(string.format("s_CSM_FNPC_SequencePlayer:Debug_SequencePlayer_PlayerSequence, index:%d", Index))
    Instance:PlaySequence(Index)
  else
    _SP.Logger.LogWarn(string.format("s_CSM_FNPC_SequencePlayer:Debug_SequencePlayer_PlayerSequence, instance is nil"))
  end
end

function s_CSM_FNPC_SequencePlayer:Debug_SequencePlayer_StopPlay()
  local Instance = self.CurrentNPCs[99999999]
  if nil ~= Instance then
    Instance:StopPlayingSequence()
  else
    _SP.Logger.LogWarn(string.format("s_CSM_FNPC_SequencePlayer:Debug_SequencePlayer_StopPlay, instance is nil"))
  end
end

function s_CSM_FNPC_SequencePlayer:Debug_SequencePlayer_UnloadSequence(Index)
  local Instance = self.CurrentNPCs[99999999]
  if nil ~= Instance then
    _SP.Logger.Log(string.format("s_CSM_FNPC_SequencePlayer:Debug_SequencePlayer_UnloadSequence, index:%d", Index))
    Instance:UnloadSequence(Index)
  else
    _SP.Logger.LogWarn(string.format("s_CSM_FNPC_SequencePlayer:Debug_SequencePlayer_UnloadSequence, instance is nil"))
  end
end

function s_CSM_FNPC_SequencePlayer:Debug_SequencePlayer_UnloadNPC(TemplateID)
  local TempNPCData = {}
  TempNPCData.TemplateID = TemplateID
  TempNPCData.ID = 99999999
  TempNPCData.StartState = 0
  TempNPCData.Type = _SP.DataManager.DataEnumTypeConfig.FunctionalNPCType.SequencePlayer
  local FunctionalNPC = _SP.ModuleManager.CurrentModule:GetSubModule("FunctionalNPCModule")
  FunctionalNPC:CustomInstanceStateChange(UE.ESPLEInstancesState.Unload, TempNPCData)
end

return s_CSM_FNPC_SequencePlayer
