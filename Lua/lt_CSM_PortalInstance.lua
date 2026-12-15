local LogPrefixStr = "[PortalSystem][Instance]"
local lt_CSM_PortalInstance = {}

function lt_CSM_PortalInstance:OnConstruct(InstanceID, RuntimeData, PortalSystem)
  self.InstanceID = InstanceID
  self.RuntimeData = RuntimeData
  self.PortalSystem = PortalSystem
  self.ActorRef = nil
  self.CurrentState = UE.ESPPortalState.None
  self.CurrentPendingRequestID = 0
  self.PendingElapsed = 0
  self.PendingResolveFrame = -1
end

function lt_CSM_PortalInstance:SetActorRef(ActorRef)
  self.ActorRef = ActorRef
end

function lt_CSM_PortalInstance:GetEnableDebug()
  return false
end

function lt_CSM_PortalInstance:GetDoorPositions()
  return self.RuntimeData.DoorA.Position, self.RuntimeData.DoorB.Position
end

function lt_CSM_PortalInstance:GetCurrentRequestID()
  return self.CurrentPendingRequestID
end

function lt_CSM_PortalInstance:HasCurrentRequest()
  return self.CurrentPendingRequestID > 0
end

function lt_CSM_PortalInstance:IsCurrentRequest(RequestID)
  return type(RequestID) == "number" and RequestID > 0 and self.CurrentPendingRequestID == RequestID
end

function lt_CSM_PortalInstance:OnPortalStateChanged(State)
  if self.CurrentState == State then
    return
  end
  self.CurrentState = State
  if State == UE.ESPPortalState.PendingTeleport then
    local PortalManager = self.PortalSystem ~= nil and self.PortalSystem:GetPortalManager() or nil
    if nil == PortalManager then
      _SP.Logger.LogError(string.format("%sOnPortalStateChanged rejected, PortalManager is nil: InstanceID=%s", LogPrefixStr, tostring(self.InstanceID)))
      return
    end
    local RequestID = PortalManager:GetPendingTeleportRequestID(self.InstanceID)
    if RequestID <= 0 then
      _SP.Logger.LogWarn(string.format("%ssOnPortalStateChanged has no RequestID: InstanceID=%s", LogPrefixStr, tostring(self.InstanceID)))
      return
    end
    if self:IsCurrentRequest(RequestID) then
      return
    end
    self:ResetPendingTeleportTrackingInternal()
    self.CurrentPendingRequestID = RequestID
    self.PendingElapsed = 0
    self.PendingResolveFrame = _SP.GEnv.GameFrameNumber + 1
    self.PortalSystem:StartPendingTeleportTracking(self.InstanceID)
    self.PortalSystem:BroadcastPortalStateChanged(self.InstanceID, State)
    return
  end
  local bKeepRequestID = State == UE.ESPPortalState.TeleportStart or State == UE.ESPPortalState.Teleporting or State == UE.ESPPortalState.TeleportEnd
  self:ResetPendingTeleportTrackingInternal(not bKeepRequestID)
  self.PortalSystem:BroadcastPortalStateChanged(self.InstanceID, State)
end

function lt_CSM_PortalInstance:TickPendingTeleport(DeltaTime)
  if not self:HasCurrentRequest() then
    return
  end
  self.PendingElapsed = self.PendingElapsed + DeltaTime
  if self.PendingElapsed >= self.PortalSystem:GetPendingTeleportTimeout() then
    _SP.Logger.LogWarn(LogPrefixStr .. " Pending teleport timeout, InstanceID=%s RequestID=%s", tostring(self.InstanceID), tostring(self.CurrentPendingRequestID))
    self.PortalSystem:CancelPendingTeleport(self.InstanceID, self.CurrentPendingRequestID, "PendingTimeout")
    return
  end
  if self.PendingResolveFrame >= 0 and _SP.GEnv.GameFrameNumber >= self.PendingResolveFrame and self.PortalSystem:IsTeleportConditionsReady(self.InstanceID) then
    local RequestID = self.CurrentPendingRequestID
    self.PendingResolveFrame = -1
    _SP.Logger.Log(string.format("%sTeleport conditions ready: InstanceID=%s RequestID=%s", LogPrefixStr, tostring(self.InstanceID), tostring(RequestID)))
    self.PortalSystem:OnPortalPendingReady(self.InstanceID, RequestID)
  end
end

function lt_CSM_PortalInstance:ResetPendingTeleportTracking(RequestID)
  if not self:IsCurrentRequest(RequestID) then
    return false
  end
  self:ResetPendingTeleportTrackingInternal()
  return true
end

function lt_CSM_PortalInstance:ResetPendingTeleportTrackingInternal(bClearRequestID)
  if false ~= bClearRequestID then
    self.CurrentPendingRequestID = 0
  end
  self.PendingElapsed = 0
  self.PendingResolveFrame = -1
  if self.PortalSystem ~= nil then
    self.PortalSystem:StopPendingTeleportTracking(self.InstanceID)
  end
end

function lt_CSM_PortalInstance:Destroy()
  self:ResetPendingTeleportTrackingInternal()
  self.ActorRef = nil
  self.RuntimeData = nil
  self.PortalSystem = nil
end

return lt_CSM_PortalInstance
