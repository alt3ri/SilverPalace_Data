local lt_TrackableNPCInstanceHandle = {}
lt_TrackableNPCInstanceHandle.BBKey_LostTarget = "LostTarget"
lt_TrackableNPCInstanceHandle.BBKey_AlertMax = "bAlertMaxed"
lt_TrackableNPCInstanceHandle.BBKey_DelayTimer = "DelayTimer"

function lt_TrackableNPCInstanceHandle:OnConstruct_Base(InParentSystem, InClusterID, BeginBehaviorDelay)
  self.System = InParentSystem
  self.ClusterID = InClusterID
  self.NPCInstanceID = 0
  self.LoadState = UE.EPatrolClusterState.None
  self.PendingBeginBehaviorDelay = BeginBehaviorDelay or 0
  self.bInstanceHidden = false
  self:CreateNPC()
end

function lt_TrackableNPCInstanceHandle:CreateNPC()
  if self.LoadState ~= UE.EPatrolClusterState.None then
    return
  end
  self.LoadState = UE.EPatrolClusterState.Loading
  local NPCMonsterModule = self.System.NPCMonsterModule
  if NPCMonsterModule then
    NPCMonsterModule:AddTrackableCluster(self.ClusterID)
  end
end

function lt_TrackableNPCInstanceHandle:Destroy()
  if self.LoadState == UE.EPatrolClusterState.None then
    return
  end
  local NPCMonsterModule = self.System.NPCMonsterModule
  if NPCMonsterModule then
    NPCMonsterModule:RemoveTrackableCluster(self.ClusterID)
  end
  self.CountDownTimer = nil
  if self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
end

function lt_TrackableNPCInstanceHandle:SetNewState(InNewState)
  if self.LoadState ~= InNewState then
    self.LoadState = InNewState
    if InNewState == UE.EPatrolClusterState.Loaded then
      local NPCInstanceIDs = self.System.NPCMonsterModule:GetMonsterIDs(self.ClusterID, UE.ENPCMonsterCategory.Trackable)
      self.NPCInstanceID = NPCInstanceIDs[1] or 0
      self:SetInstanceHidden(true)
      self:StartBehaviorDelay(self.PendingBeginBehaviorDelay)
    end
  end
end

function lt_TrackableNPCInstanceHandle:OnCoreTick(DeltaTime)
  self.CountDownTimer:TickEvent(DeltaTime)
end

function lt_TrackableNPCInstanceHandle:OnBeginBehaviorTimeout()
  if self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
  self:SetInstanceHidden(false)
end

function lt_TrackableNPCInstanceHandle:StartBehaviorDelay(DelayTime)
  if DelayTime > 0 then
    if self.CoreTickHandle == nil then
      self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
      self.CountDownTimer = _SP.DeclarationUtil.LuaTimerEvent()
      self.CountDownTimer:Bind(self, self.OnBeginBehaviorTimeout)
      self.CountDownTimer:Start(false, DelayTime)
    else
      _SP.Logger.LogError("lt_TrackableNPCInstanceHandle:StartBehaviorDelay, already exist core tick handle")
    end
  else
    self:OnBeginBehaviorTimeout()
  end
end

function lt_TrackableNPCInstanceHandle:SetInstanceHidden(bNewHidden)
  if self.bInstanceHidden ~= bNewHidden then
    self.bInstanceHidden = bNewHidden
    local NPCMonsterModule = self.System.NPCMonsterModule
    if NPCMonsterModule then
      NPCMonsterModule:SetTrackableClusterHidden(self.ClusterID, bNewHidden)
    end
  end
end

function lt_TrackableNPCInstanceHandle:GetAlertValue()
  local AltertValue = 0
  local NPCMonsterModule = self.System.NPCMonsterModule
  if NPCMonsterModule then
    AltertValue = NPCMonsterModule:GetNPCAlertValue(self.NPCInstanceID)
  end
  return AltertValue
end

function lt_TrackableNPCInstanceHandle:IsLostTarget()
  local bLostTarget = true
  local NPCMonsterModule = self.System.NPCMonsterModule
  if NPCMonsterModule then
    local bValidValue, Value = NPCMonsterModule:GetNPCBBValueAsBool(self.NPCInstanceID, lt_TrackableNPCInstanceHandle.BBKey_LostTarget)
    bLostTarget = bValidValue and Value
  end
  return bLostTarget
end

function lt_TrackableNPCInstanceHandle:IsAlertMax()
  local bFoundTarget = true
  local NPCMonsterModule = self.System.NPCMonsterModule
  if NPCMonsterModule then
    local bValidValue, Value = NPCMonsterModule:GetNPCBBValueAsBool(self.NPCInstanceID, lt_TrackableNPCInstanceHandle.BBKey_AlertMax)
    bFoundTarget = bValidValue and Value
  end
  return bFoundTarget
end

function lt_TrackableNPCInstanceHandle:IsWaitLess()
  local bWaitLess = false
  local NPCMonsterModule = self.System.NPCMonsterModule
  if NPCMonsterModule then
    local bValidValue, Value = NPCMonsterModule:GetNPCBBValueAsFloat(self.NPCInstanceID, lt_TrackableNPCInstanceHandle.BBKey_DelayTimer)
    bWaitLess = bValidValue and Value < 0
  end
  return bWaitLess
end

return lt_TrackableNPCInstanceHandle
