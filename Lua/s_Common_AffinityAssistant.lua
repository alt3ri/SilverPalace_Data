local s_Common_AffinityAssistant = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_Common_AffinityAssistant:OnConstruct()
  self.FunctionalNPCType = _SP.DataManager.DataEnumTypeConfig.FunctionalNPCType.AssistantArea
  self.bCanCreateAssistant = false
  self.bDialogueHidden = false
  self.AssistantInstances = {}
  self.AssistantSpawnTransMap = {}
  self.PendingAssistantIDList = {}
  self.AssistantPlotIDMap = {}
  self.ObjectPool = {}
  self:CreateObjectPool()
end

function s_Common_AffinityAssistant:OnInitialize()
  self.OnWorldStateChangeHandle = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnWorldStateChange)
  self.AffinitySubModule = self:GetOtherSubModule("Affinity")
  if self.AffinitySubModule == nil then
    return
  end
  self.OnCreateAssistantHandle = self.AffinitySubModule:RegisterOnCreateAssistantNPC(self, self.TryCreateAssistant)
  self.OnRemoveAssistantHandle = self.AffinitySubModule:RegisterOnRemoveAssistantNPC(self, self.TryDeleteAssistant)
  self.OnAssistantStateEventHandle = self.AffinitySubModule:RegisterOnChangeAssistantNPCState(self, self.OnAssistantStateEventChange)
  self.FunctionalNPCModule = self:GetOtherSubModule("FunctionalNPCModule")
  if nil ~= self.FunctionalNPCModule then
    self.OnFunctionalNPCStateChangeHandle = self.FunctionalNPCModule:RegisterFunctionalNPCStateChange(self.FunctionalNPCType, self, self.OnAssistantStateChange)
  end
end

function s_Common_AffinityAssistant:OnUnInitialize()
  if self.OnWorldStateChangeHandle then
    _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.OnWorldStateChangeHandle)
    self.OnWorldStateChangeHandle = nil
  end
  self.AffinitySubModule = self:GetOtherSubModule("Affinity")
  if nil ~= self.AffinitySubModule then
    self.AffinitySubModule:UnRegisterOnCreateAssistantNPC(self.OnCreateAssistantHandle)
    self.AffinitySubModule:UnRegisterOnRemoveAssistantNPC(self.OnRemoveAssistantHandle)
    self.AffinitySubModule:UnRegisterOnChangeAssistantNPCState(self.OnAssistantStateEventHandle)
  end
  if nil ~= self.FunctionalNPCModule and nil ~= self.OnFunctionalNPCStateChangeHandle then
    self.FunctionalNPCModule:UnregisterFunctionalNPCStateChange(self.FunctionalNPCType, self.OnFunctionalNPCStateChangeHandle)
    self.OnFunctionalNPCStateChangeHandle = nil
    self.FunctionalNPCModule = nil
  end
  self:RemoveAllAssistants()
  self.ObjectPool = nil
end

function s_Common_AffinityAssistant:CreateObjectPool()
  for i = 1, self.ParentSubModule.SubModuleConfig.ObjectPoolSize do
    local Object = _SP.MakeClass(self.ParentSubModule.SubModuleConfig.AssistantInstancePath).New()
    table.insert(self.ObjectPool, Object)
  end
end

function s_Common_AffinityAssistant:GetLuaObjectFromPool()
  if #self.ObjectPool > 0 then
    return table.remove(self.ObjectPool)
  else
    return _SP.MakeClass(self.ParentSubModule.SubModuleConfig.AssistantInstancePath).New()
  end
end

function s_Common_AffinityAssistant:ReturnLuaObjectToPool(Object)
  if not self.ObjectPool then
    return
  end
  local MaxPoolSize = self.ParentSubModule.SubModuleConfig.ObjectPoolSize or 0
  if MaxPoolSize <= #self.ObjectPool then
    return
  end
  table.insert(self.ObjectPool, 1, Object)
end

function s_Common_AffinityAssistant:OnAssistantStateChange(InstanceState, NPCData, Callback)
  local id = NPCData.ID
  local SwitchState = UE.ESPLEInstancesState
  if InstanceState == SwitchState.Load then
    self.bCanCreateAssistant = true
    self:CheckPendingList()
  elseif InstanceState == SwitchState.Active then
  elseif InstanceState == SwitchState.Deactive then
  elseif InstanceState == SwitchState.Unload then
    self.bCanCreateAssistant = false
    self:CacheAndRemoveAllAssistants()
    _SP.Logger.Log("[AffinityAssistant] Unload, bCanCreateAssistant = false")
  end
end

function s_Common_AffinityAssistant:GetPendingCount()
  local count = 0
  for _ in pairs(self.PendingAssistantIDList) do
    count = count + 1
  end
  return count
end

function s_Common_AffinityAssistant:CheckPendingList()
  local PendingList = self:BuildUniquePendingList()
  self.PendingAssistantIDList = {}
  for AssistantID, SpawnTransID in pairs(PendingList) do
    _SP.Logger.Log(string.format("[AffinityAssistant] CheckPendingList creating, ID=%s", tostring(AssistantID)))
    if self.AssistantInstances[AssistantID] == nil then
      self:CreateAssistant(AssistantID, SpawnTransID, self.AssistantPlotIDMap[AssistantID])
    end
  end
end

function s_Common_AffinityAssistant:CacheAndRemoveAllAssistants()
  for Id, _ in pairs(self.AssistantInstances) do
    if self.AffinitySubModule and self.AffinitySubModule:IsTempAssistantNPC(Id) then
      _SP.Logger.Log(string.format("[AffinityAssistant] CacheAndRemoveAllAssistants Remove Temp NPC %s", tostring(Id)))
      self.AffinitySubModule:ReqRemoveTempAssistantNPC()
    end
  end
  for Id, Instance in pairs(self.AssistantInstances) do
    self.PendingAssistantIDList[Id] = self.AssistantSpawnTransMap[Id]
    self.AssistantPlotIDMap[Id] = Instance.PlotActorID or 0
  end
  self:RemoveAllAssistants()
end

function s_Common_AffinityAssistant:RemoveAllAssistants()
  local AssistantIDList = {}
  for Id, Instance in pairs(self.AssistantInstances) do
    table.insert(AssistantIDList, Id)
  end
  for _, Id in ipairs(AssistantIDList) do
    self:DeleteAssistant(Id)
  end
end

function s_Common_AffinityAssistant:TryCreateAssistant(AssistantID, SpawnTransID, PlotID)
  _SP.Logger.Log(string.format("[AffinityAssistant] TryCreateAssistant, ID=%s, bCanCreate=%s", tostring(AssistantID), tostring(self.bCanCreateAssistant)))
  self:RemoveAssistantsAtSpawnTrans(SpawnTransID, AssistantID)
  if self.AssistantInstances[AssistantID] ~= nil or nil ~= self.PendingAssistantIDList[AssistantID] then
    _SP.Logger.Log(string.format("[AffinityAssistant] TryCreateAssistant skip, already exists or pending, ID=%s", tostring(AssistantID)))
    return
  end
  if self.bCanCreateAssistant == true then
    _SP.Logger.Log(string.format("[AffinityAssistant] TryCreateAssistant direct create, ID=%s", tostring(AssistantID)))
    self:CreateAssistant(AssistantID, SpawnTransID, PlotID)
  else
    _SP.Logger.Log(string.format("[AffinityAssistant] TryCreateAssistant cached to pending, ID=%s", tostring(AssistantID)))
    self.PendingAssistantIDList[AssistantID] = SpawnTransID
  end
  self.AssistantPlotIDMap[AssistantID] = PlotID
end

function s_Common_AffinityAssistant:TryDeleteAssistant(AssistantID)
  _SP.Logger.Log(string.format("[AffinityAssistant] TryDeleteAssistant, ID=%s, hasInstance=%s, hasPending=%s, bCanCreate=%s", tostring(AssistantID), tostring(self.AssistantInstances[AssistantID] ~= nil), tostring(nil ~= self.PendingAssistantIDList[AssistantID]), tostring(self.bCanCreateAssistant)))
  self.PendingAssistantIDList[AssistantID] = nil
  self.AssistantPlotIDMap[AssistantID] = nil
  if self.AssistantInstances[AssistantID] ~= nil then
    self:DeleteAssistant(AssistantID)
  end
end

function s_Common_AffinityAssistant:OnAssistantStateEventChange(AssistantID, VoiceId, EventName)
  if self.AssistantInstances[AssistantID] ~= nil then
    self.AssistantInstances[AssistantID]:OnAssistantStateEventChange(EventName)
  end
end

function s_Common_AffinityAssistant:OnWorldStateChange(FromWorldState, ToWorldState)
  local bHide = ToWorldState.EWS == UE.EWorldState.EWS_Dialogue
  local bShow = FromWorldState.EWS == UE.EWorldState.EWS_Dialogue
  if not bHide and not bShow then
    return
  end
  local AssistantCount = 0
  for _ in pairs(self.AssistantInstances) do
    AssistantCount = AssistantCount + 1
  end
  _SP.Logger.Log(string.format("[AffinityAssistant] OnWorldStateChange, From=%s, To=%s, bHide=%s, AssistantCount=%d", tostring(FromWorldState.EWS), tostring(ToWorldState.EWS), tostring(bHide), AssistantCount))
  self.bDialogueHidden = bHide
  for _, Instance in pairs(self.AssistantInstances) do
    if Instance then
      Instance:SetDialogueHidden(bHide)
    end
  end
end

function s_Common_AffinityAssistant:CreateAssistant(AssistantID, SpawnTransID, PlotID)
  if nil == AssistantID then
    return
  end
  self:RemoveAssistantsAtSpawnTrans(SpawnTransID, AssistantID)
  local Instance = self:GetLuaObjectFromPool()
  if Instance:Initialize(self, AssistantID, SpawnTransID, PlotID) == false then
    self:ReturnLuaObjectToPool(Instance)
    return
  end
  self.AssistantInstances[AssistantID] = Instance
  self.AssistantSpawnTransMap[AssistantID] = SpawnTransID
end

function s_Common_AffinityAssistant:DeleteAssistant(AssistantID)
  local Instance = self.AssistantInstances[AssistantID]
  if not Instance then
    return
  end
  Instance:Uninitialize()
  self:ReturnLuaObjectToPool(Instance)
  self.AssistantInstances[AssistantID] = nil
  self.AssistantSpawnTransMap[AssistantID] = nil
  self.AssistantPlotIDMap[AssistantID] = nil
end

function s_Common_AffinityAssistant:RemoveAssistantsAtSpawnTrans(SpawnTransID, KeepAssistantID)
  if nil == SpawnTransID then
    return
  end
  local PendingRemoveList = {}
  for AssistantID, PendingSpawnTransID in pairs(self.PendingAssistantIDList) do
    if AssistantID ~= KeepAssistantID and PendingSpawnTransID == SpawnTransID then
      table.insert(PendingRemoveList, AssistantID)
    end
  end
  for _, AssistantID in ipairs(PendingRemoveList) do
    self.PendingAssistantIDList[AssistantID] = nil
  end
  local InstanceRemoveList = {}
  for AssistantID, InstanceSpawnTransID in pairs(self.AssistantSpawnTransMap) do
    if AssistantID ~= KeepAssistantID and InstanceSpawnTransID == SpawnTransID then
      table.insert(InstanceRemoveList, AssistantID)
    end
  end
  for _, AssistantID in ipairs(InstanceRemoveList) do
    self:DeleteAssistant(AssistantID)
  end
end

function s_Common_AffinityAssistant:BuildUniquePendingList()
  local SpawnTransAssistantMap = {}
  for AssistantID, SpawnTransID in pairs(self.PendingAssistantIDList) do
    if nil ~= SpawnTransID then
      SpawnTransAssistantMap[SpawnTransID] = AssistantID
    end
  end
  local PendingList = {}
  for SpawnTransID, AssistantID in pairs(SpawnTransAssistantMap) do
    PendingList[AssistantID] = SpawnTransID
  end
  return PendingList
end

function s_Common_AffinityAssistant:GetAssistantInstanceInfo(AssistantID)
  local Instance = self.AssistantInstances[AssistantID]
  if not Instance then
    return nil
  end
  local Actor = Instance:GetInstanceActor()
  if not Actor then
    return nil
  end
  return {
    PlotActorInstanceID = Actor.PlotActorInstanceID,
    Location = Actor:K2_GetActorLocation(),
    Rotation = Actor:K2_GetActorRotation()
  }
end

function s_Common_AffinityAssistant:CheckCanPlaySequence(AssistantID, SequenceID, CheckParams)
  CheckParams = CheckParams or {}
  local Radius = tonumber(CheckParams.Radius)
  local Height = tonumber(CheckParams.Height)
  local Tolerance = tonumber(CheckParams.Tolerance) or 10
  local OffsetDistance = tonumber(CheckParams.OffsetDistance)
  local OffsetYaw = tonumber(CheckParams.OffsetYaw)
  local SubModuleConfig = self.ParentSubModule and self.ParentSubModule.SubModuleConfig
  local HorizontalPlaneOffset = tonumber(SubModuleConfig and SubModuleConfig.HorizontalPlaneOffset) or 5
  local DrawDebug = self.ParentSubModule and self.ParentSubModule.bDrawCheckDebug == true
  _SP.Logger.LogWithGFrameNumber("s_Common_AffinityAssistant:CheckCanPlaySequence AssistantID:%s SequenceID:%s R:%s H:%s T:%s HPO:%s OffsetDistance:%s OffsetYaw:%s", tostring(AssistantID), tostring(SequenceID), tostring(Radius), tostring(Height), tostring(Tolerance), tostring(HorizontalPlaneOffset), tostring(OffsetDistance), tostring(OffsetYaw))
  if self.AssistantInstances[AssistantID] == nil then
    _SP.Logger.LogWarn("s_Common_AffinityAssistant:CheckCanPlaySequence Failed, not found AssistantID")
    return false
  end
  if not (Radius and not (Radius <= 0) and Height) or Height <= 0 then
    return true
  end
  local RoleManagerSubModule = self.ParentSystem and self.ParentSystem:GetOtherSubModule("RoleManager")
  if not RoleManagerSubModule then
    return false
  end
  local Instance = self.AssistantInstances[AssistantID]
  local InteractActor = Instance:GetInstanceActor()
  if not InteractActor then
    return false
  end
  local PlayerPosX, PlayerPosY, PlayerPosZ = RoleManagerSubModule:GetCurrentCharacterFeetLocation()
  if not PlayerPosZ then
    return false
  end
  local ActorLoc = InteractActor:K2_GetActorLocation()
  if not ActorLoc or HorizontalPlaneOffset < math.abs(ActorLoc.Z - PlayerPosZ) then
    if DrawDebug then
      UE.UKismetSystemLibrary.DrawDebugLine(_SP.GetWorld(), ActorLoc, UE.FVector(PlayerPosX, PlayerPosY, PlayerPosZ), UE.FLinearColor(1, 0, 0, 1), 3.0, 3.0)
    end
    return false
  end
  local ActorsToIgnore = UE.TArray(UE.AActor)
  local RoleManager = self:GetRoleManagerSystem()
  if RoleManager then
    local PlayerCharacter = RoleManager:Ca_GetCurrentCharacter()
    if PlayerCharacter then
      ActorsToIgnore:Add(PlayerCharacter)
    end
  end
  ActorsToIgnore:Add(InteractActor)
  local IsSuccess, TargetPlayerLocation = UE.USPGameLuaFunctionLibrary.GetLocationByRelativeDistanceYaw(InteractActor, OffsetDistance, OffsetYaw)
  local CenterX = ActorLoc.X
  local CenterY = ActorLoc.Y
  if true == IsSuccess then
    CenterX = (TargetPlayerLocation.X + ActorLoc.X) * 0.5
    CenterY = (TargetPlayerLocation.Y + ActorLoc.Y) * 0.5
  end
  local HalfHeight = Height * 0.5
  local TraceCenter = UE.FVector(CenterX, CenterY, ActorLoc.Z + Tolerance + HalfHeight)
  local bHit = UE.USPGameTraceSystem.LuaCylinderTraceSingleTraversabilityTraceWithIgnore(_SP.GetWorld(), TraceCenter, UE.FRotator(0, 0, 0), Radius, HalfHeight, ActorsToIgnore, DrawDebug)
  return not bHit
end

function s_Common_AffinityAssistant:EnterControl(AssistantID)
  local Instance = self.AssistantInstances[AssistantID]
  if nil == Instance then
    return
  end
  if nil == Instance.InteractingObjectHandle or nil == Instance.InteractingObjectHandle.StateFlowItem then
    return
  end
  Instance.InteractingObjectHandle.StateFlowItem:SendConditionLogicEvent("Enter")
end

function s_Common_AffinityAssistant:LeaveControl(AssistantID)
  local Instance = self.AssistantInstances[AssistantID]
  if nil == Instance then
    return
  end
  if nil == Instance.InteractingObjectHandle or nil == Instance.InteractingObjectHandle.StateFlowItem then
    return
  end
  Instance.InteractingObjectHandle.StateFlowItem:SendConditionLogicEvent("Leave")
end

return s_Common_AffinityAssistant
