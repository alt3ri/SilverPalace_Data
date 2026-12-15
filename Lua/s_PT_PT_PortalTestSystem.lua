local s_PT_PT_PortalTestSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local LogPrefix = "[PortalTest]"

function s_PT_PT_PortalTestSystem:OnConstruct()
  self.PortalModule = self.ParentSubModule:GetOtherSubModule("PortalModule")
  self.PortalStateBindID = nil
  self.DynamicPortalInstanceID = nil
  self.DynamicPortalCreateHandle = nil
  self.DynamicPortalCreateBindID = nil
  self.PendingMockTeleportConditions = {}
end

function s_PT_PT_PortalTestSystem:OnInitialize()
  if self.PortalModule == nil then
    _SP.Logger.LogWarn(LogPrefix .. " PortalModule not found")
    return
  end
  local InstanceSystemModule = self:GetOtherSubModule("InstanceSystemModule")
  if InstanceSystemModule then
    InstanceSystemModule:UpdateMapID(509001001001)
  end
  self.PortalStateBindID = self.PortalModule:RegisterOnPortalStateChanged(self, self.OnPortalStateChanged)
  _SP.Logger.Log(LogPrefix .. " state observer initialized")
  self:RegisterMockTeleportConditions()
  self:TestCreatePortalDynamic()
end

function s_PT_PT_PortalTestSystem:RegisterMockTeleportConditions()
  for InstanceID in pairs(self.SubModuleConfig.MockNetworkDelayMillisecondsByInstanceID) do
    self:RegisterMockTeleportCondition(InstanceID)
  end
end

function s_PT_PT_PortalTestSystem:RegisterMockTeleportCondition(InstanceID)
  if self.PendingMockTeleportConditions[InstanceID] ~= nil then
    return
  end
  local DelayMilliseconds = tonumber(self.SubModuleConfig.MockNetworkDelayMillisecondsByInstanceID[InstanceID]) or 0
  if DelayMilliseconds <= 0 then
    return
  end
  self.PortalModule:RegisterConditionForTeleport(InstanceID, self, self.OnRegisterMockTeleportCondition, InstanceID, DelayMilliseconds)
end

function s_PT_PT_PortalTestSystem:OnRegisterMockTeleportCondition(WaitingList, InstanceID, DelayMilliseconds)
  local WaitingListKey = self.SubModuleConfig.WaitingListKey
  local WaitingListHandle = WaitingList:RegisterWaitingList(WaitingListKey)
  if nil == WaitingListHandle then
    _SP.Logger.LogWarn(string.format("%s failed to register teleport condition: WaitingListKey=%s InstanceID=%s", LogPrefix, tostring(WaitingListKey), tostring(InstanceID)))
    return
  end
  self.PendingMockTeleportConditions[InstanceID] = {
    WaitingListHandle = WaitingListHandle,
    DelaySeconds = math.max(DelayMilliseconds, 0) / 1000,
    RemainingSeconds = nil,
    ElapsedSeconds = 0
  }
  _SP.Logger.Log(string.format("%s mock teleport condition registered: WaitingListKey=%s DelayMilliseconds=%s InstanceID=%s", LogPrefix, tostring(WaitingListKey), tostring(DelayMilliseconds), tostring(InstanceID)))
end

function s_PT_PT_PortalTestSystem:TestCreatePortalDynamic()
  local InstanceID = self.PortalModule:GenerateInstanceID("PortalTest")
  if nil == InstanceID then
    _SP.Logger.LogError(LogPrefix .. " failed to generate dynamic Portal InstanceID")
    return
  end
  local RuntimeData = UE.FSPPortalRuntimeData()
  RuntimeData.InstanceID = InstanceID
  RuntimeData.TemplateID = 1
  RuntimeData.TemplateBPAssetPath = UE.UKismetSystemLibrary.MakeSoftClassPath("/Game/LogicRes/DevelopGame/Portal/BP_PortalTemplate_Default.BP_PortalTemplate_Default_C")
  local DoorA = UE.FSPPortalDoorRuntimeData()
  DoorA.Position = UE.FVector(-2132.06, -2565.65, 149.5)
  DoorA.Rotation = UE.FRotator(0, 0, 0)
  DoorA.TriggerExtent = UE.FVector(100, 120, 170)
  DoorA.LandingPosition = UE.FVector(-1852.06, -3045.65, -0.5)
  RuntimeData.DoorA = DoorA
  local DoorB = UE.FSPPortalDoorRuntimeData()
  DoorB.Position = UE.FVector(-137.06, -2565.65, 149.5)
  DoorB.Rotation = UE.FRotator(0, 180, 0)
  DoorB.TriggerExtent = UE.FVector(100, 150, 170)
  DoorB.LandingPosition = UE.FVector(-662.06, -3045.65, -0.5)
  RuntimeData.DoorB = DoorB
  RuntimeData.DirectionMode = UE.ESPPortalDirectionMode.OneWayAToB
  local CreateHandle = self.PortalModule:CreatePortalDynamic(RuntimeData)
  if nil == CreateHandle then
    _SP.Logger.LogError(string.format("%s CreatePortalDynamic rejected: InstanceID=%s", LogPrefix, tostring(InstanceID)))
    return
  end
  self.DynamicPortalInstanceID = InstanceID
  self.DynamicPortalCreateHandle = CreateHandle
  self.DynamicPortalCreateBindID = self.PortalModule:RegisterOnPortalCreated(CreateHandle, self, self.OnDynamicPortalCreated)
  _SP.Logger.Log(string.format("%s CreatePortalDynamic requested: InstanceID=%s CreateHandle=%s", LogPrefix, tostring(InstanceID), tostring(CreateHandle)))
end

function s_PT_PT_PortalTestSystem:OnDynamicPortalCreated(InstanceID, bSuccess, Result)
  _SP.Logger.Log(string.format("%s CreatePortalDynamic completed: InstanceID=%s Success=%s Result=%s", LogPrefix, tostring(InstanceID), tostring(bSuccess), tostring(Result)))
  self.DynamicPortalCreateHandle = nil
  self.DynamicPortalCreateBindID = nil
end

function s_PT_PT_PortalTestSystem:OnPortalStateChanged(InstanceID, State)
  _SP.Logger.LogWithGFrameNumber(string.format("%s InstanceID=%s State=%s", LogPrefix, tostring(InstanceID), tostring(State)))
  local PendingCondition = self.PendingMockTeleportConditions[InstanceID]
  if State == UE.ESPPortalState.PendingTeleport then
    if nil == PendingCondition or nil ~= PendingCondition.RemainingSeconds then
      return
    end
    PendingCondition.RemainingSeconds = PendingCondition.DelaySeconds
    PendingCondition.ElapsedSeconds = 0
    _SP.Logger.LogWithGFrameNumber(string.format("%s mock teleport condition started: InstanceID=%s DelayMilliseconds=%s", LogPrefix, tostring(InstanceID), tostring(PendingCondition.DelaySeconds * 1000)))
    return
  end
  if State ~= UE.ESPPortalState.None then
    return
  end
  if nil ~= PendingCondition then
    PendingCondition.RemainingSeconds = nil
    PendingCondition.ElapsedSeconds = 0
  else
    self:RegisterMockTeleportCondition(InstanceID)
  end
end

function s_PT_PT_PortalTestSystem:OnCoreTick(DeltaTime)
  for InstanceID, PendingCondition in pairs(self.PendingMockTeleportConditions) do
    if PendingCondition.RemainingSeconds ~= nil then
      PendingCondition.ElapsedSeconds = PendingCondition.ElapsedSeconds + DeltaTime
      PendingCondition.RemainingSeconds = PendingCondition.RemainingSeconds - DeltaTime
      if PendingCondition.RemainingSeconds <= 0 then
        self.PendingMockTeleportConditions[InstanceID] = nil
        PendingCondition.WaitingListHandle:OnWaitingOver()
        _SP.Logger.LogWithGFrameNumber(string.format("%s mock teleport condition completed: InstanceID=%s ElapsedMilliseconds=%.2f", LogPrefix, tostring(InstanceID), PendingCondition.ElapsedSeconds * 1000))
      end
    end
  end
end

function s_PT_PT_PortalTestSystem:CompleteMockTeleportConditions()
  for InstanceID, PendingCondition in pairs(self.PendingMockTeleportConditions) do
    self.PendingMockTeleportConditions[InstanceID] = nil
    PendingCondition.WaitingListHandle:OnWaitingOver()
  end
end

function s_PT_PT_PortalTestSystem:OnUnInitialize()
  self:CompleteMockTeleportConditions()
  if self.PortalModule ~= nil then
    if nil ~= self.DynamicPortalCreateHandle and nil ~= self.DynamicPortalCreateBindID then
      self.PortalModule:UnRegisterOnPortalCreated(self.DynamicPortalCreateHandle, self.DynamicPortalCreateBindID)
    end
    if nil ~= self.DynamicPortalInstanceID then
      self.PortalModule:DestroyPortal(self.DynamicPortalInstanceID)
    end
    if nil ~= self.PortalStateBindID then
      self.PortalModule:UnRegisterOnPortalStateChanged(self.PortalStateBindID)
    end
  end
  self.PortalStateBindID = nil
  self.DynamicPortalInstanceID = nil
  self.DynamicPortalCreateHandle = nil
  self.DynamicPortalCreateBindID = nil
  self.PortalModule = nil
  self.PendingMockTeleportConditions = {}
end

return s_PT_PT_PortalTestSystem
