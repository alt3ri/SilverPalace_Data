local s_TT_TT_TrackableTest = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local LOG_PREFIX = "[TrackableTest]"
local BB_KEY_LOST_TARGET = "LostTarget"
local BB_KEY_ALERT_MAX = "bAlertMaxed"

local function Log(Message, ...)
  if select("#", ...) > 0 then
    Message = string.format(Message, ...)
  end
  _SP.Logger.LogWithGFrameNumber(LOG_PREFIX .. " " .. tostring(Message))
end

local function Contains(List, Value)
  for _, Item in ipairs(List or {}) do
    if Item == Value then
      return true
    end
  end
  return false
end

function s_TT_TT_TrackableTest:OnConstruct()
  local Config = self.ParentSubModule.SubModuleConfig
  self.GameplayID = Config.GameplayID
  self.ClusterID = Config.ClusterID
  self.GameplaySubModuleGroup = Config.GameplaySubModuleGroup
  self.TestMapID = Config.TestMapID
  self.HideoutClaimIDs = Config.HideoutClaimIDs
  self.SampleInterval = Config.SampleInterval
  self.LoadTimeout = Config.LoadTimeout
  self.ClaimLoadTimeout = Config.ClaimLoadTimeout
  self.GameplayImpl = nil
  self.TrackableGameplayModule = nil
  self.TrackableGameplaySystem = nil
  self.GameplayStateChangedHandle = nil
  self.LostTargetChangedHandle = nil
  self.SwitchModuleGroupHandle = nil
  self.bGameplayGroupReady = false
  self.bSwitchPending = false
  self.bPendingStart = false
  self.bStopping = false
  self.SampleCountdown = 0
  self.LoadCountdown = 0
  self.NPCInstanceID = 0
  self.ClusterState = UE.EPatrolClusterState.None
  self.BehaviorFinishedCount = 0
  self.bStarted = false
  self.bLastLostTarget = nil
  self.bLastAlertMax = nil
  self.bHideoutClaimsReady = false
  self.bHideoutClaimLoadFailed = false
  self.ClaimLoadCountdown = self.ClaimLoadTimeout
end

function s_TT_TT_TrackableTest:OnInitialize()
  self.NPCMonsterModule = self:GetOtherSubModule("NPCMonster")
  if self.NPCMonsterModule == nil then
    Log("[FAIL] NPCMonster module is unavailable")
    return
  end
  self.InstanceSystemModule = self:GetOtherSubModule("InstanceSystemModule")
  local ClaimModule = self:GetOtherSubModule("ClaimModule")
  self.ClaimSystem = ClaimModule and ClaimModule:GetSubModuleSystem("ClaimSystem")
  if nil == self.InstanceSystemModule or nil == self.ClaimSystem then
    Log("[FAIL] Claim or InstanceSystem module is unavailable")
  else
    Log("Set TrackableTest MapID=%d for Claim streaming", self.TestMapID)
    self.InstanceSystemModule:UpdateMapID(self.TestMapID)
  end
  self.ClusterStateChangedHandle = self.NPCMonsterModule:RegisterOnClusterStateChanged(self, self.OnClusterStateChanged)
  self.BehaviorFinishedHandle = self.NPCMonsterModule:RegisterOnNPCMonsterBehaviorFinished(self, self.OnNPCBehaviorFinished)
  self:ValidateGameplayFixture()
end

function s_TT_TT_TrackableTest:OnActive()
  self:StartTest()
end

function s_TT_TT_TrackableTest:OnClear()
  self:StopTest(true)
end

function s_TT_TT_TrackableTest:OnUnInitialize()
  self:StopTest(true)
  if self.NPCMonsterModule ~= nil then
    if nil ~= self.ClusterStateChangedHandle then
      self.NPCMonsterModule:UnRegisterOnClusterStateChanged(self.ClusterStateChangedHandle)
    end
    if nil ~= self.BehaviorFinishedHandle then
      self.NPCMonsterModule:UnRegisterOnNPCMonsterBehaviorFinished(self.BehaviorFinishedHandle)
    end
  end
  self.ClusterStateChangedHandle = nil
  self.BehaviorFinishedHandle = nil
  self.NPCMonsterModule = nil
  self.InstanceSystemModule = nil
  self.ClaimSystem = nil
end

function s_TT_TT_TrackableTest:CheckHideoutClaims(DeltaTime)
  if self.bHideoutClaimsReady or self.bHideoutClaimLoadFailed or self.ClaimSystem == nil then
    return
  end
  local MissingIDs = {}
  for _, ClaimID in ipairs(self.HideoutClaimIDs) do
    local ClaimRecord = self.ClaimSystem and self.ClaimSystem.ClaimRecords and self.ClaimSystem.ClaimRecords[ClaimID] or nil
    if nil == ClaimRecord or nil == ClaimRecord.Instance then
      table.insert(MissingIDs, ClaimID)
    end
  end
  if 0 == #MissingIDs then
    self.bHideoutClaimsReady = true
    Log("[PASS] Hideout Claims loaded: %s", table.concat(self.HideoutClaimIDs, ","))
    return
  end
  self.ClaimLoadCountdown = self.ClaimLoadCountdown - DeltaTime
  if self.ClaimLoadCountdown <= 0 then
    self.bHideoutClaimLoadFailed = true
    Log("[FAIL] Hideout Claims load timed out, missing: %s", table.concat(MissingIDs, ","))
  end
end

function s_TT_TT_TrackableTest:ValidateGameplayFixture()
  local TrackData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_StoryTrackTable, self.GameplayID)
  if nil == TrackData then
    Log("[FAIL] C_StoryTrack is missing GameplayID=%d", self.GameplayID)
    return false
  end
  if TrackData.NPCInstanceID ~= self.ClusterID then
    Log("[FAIL] GameplayID=%d expects ClusterID=%d, actual=%s", self.GameplayID, self.ClusterID, tostring(TrackData.NPCInstanceID))
    return false
  end
  Log("[PASS] Gameplay fixture ID=%d ClusterID=%d AutoActive=%s Delay=%s", self.GameplayID, self.ClusterID, tostring(TrackData.AutoActive), tostring(TrackData.BeginBehaviorDelay))
  return true
end

function s_TT_TT_TrackableTest:RegisterGroupSwitchCallback()
  if self.SwitchModuleGroupHandle ~= nil then
    return
  end
  local CurrentModule = _SP.ModuleManager.CurrentModule
  self.SwitchModuleGroupHandle = CurrentModule.OnSwitchModuleGroupOverDelegate:Register(self, self.OnSubModuleGroupSwitchOver)
end

function s_TT_TT_TrackableTest:UnregisterGroupSwitchCallback()
  if self.SwitchModuleGroupHandle == nil then
    return
  end
  local CurrentModule = _SP.ModuleManager.CurrentModule
  if CurrentModule and CurrentModule.OnSwitchModuleGroupOverDelegate then
    CurrentModule.OnSwitchModuleGroupOverDelegate:UnRegister(self.SwitchModuleGroupHandle)
  end
  self.SwitchModuleGroupHandle = nil
end

function s_TT_TT_TrackableTest:StartTest()
  if not self:ValidateGameplayFixture() then
    return false
  end
  if self.bStopping then
    self.bPendingStart = true
    return true
  end
  if self.bSwitchPending then
    self.bPendingStart = true
    return true
  end
  if self.bGameplayGroupReady then
    return self:StartGameplay()
  end
  self.bSwitchPending = true
  self.bPendingStart = true
  self:RegisterGroupSwitchCallback()
  Log("Activate production gameplay group %s, GameplayID=%d", self.GameplaySubModuleGroup, self.GameplayID)
  _SP.ModuleManager:StartSwitchSubModuleGroup({
    self.GameplaySubModuleGroup
  }, {}, {
    OwnerSystem = self,
    GameplayID = self.GameplayID
  })
  return true
end

function s_TT_TT_TrackableTest:OnSubModuleGroupSwitchOver(ActiveGroupList, ClearGroupList)
  if not Contains(ActiveGroupList, self.GameplaySubModuleGroup) and not Contains(ClearGroupList, self.GameplaySubModuleGroup) then
    return
  end
  self:UnregisterGroupSwitchCallback()
  self.bSwitchPending = false
  if Contains(ActiveGroupList, self.GameplaySubModuleGroup) then
    self.bGameplayGroupReady = true
    if self.bStopping then
      self.bStopping = false
      self:StopTest(false)
      return
    end
    self:AttachProductionGameplay()
    if self.bPendingStart then
      self.bPendingStart = false
      self:StartGameplay()
    end
  else
    self.bGameplayGroupReady = false
    self.bStopping = false
    self.TrackableGameplayModule = nil
    self.TrackableGameplaySystem = nil
    self.GameplayImpl = nil
    if self.bPendingStart then
      self.bPendingStart = false
      self:StartTest()
    end
  end
end

function s_TT_TT_TrackableTest:AttachProductionGameplay()
  self.TrackableGameplayModule = self:GetOtherSubModule("TrackableGameplay")
  self.TrackableGameplaySystem = self.TrackableGameplayModule and self.TrackableGameplayModule:GetSubModuleSystem("TrackableGameplaySystem")
  if self.TrackableGameplaySystem == nil then
    Log("[FAIL] Production TrackableGameplaySystem is unavailable")
    return false
  end
  self.GameplayStateChangedHandle = self.TrackableGameplaySystem:RegisterStateChanged(self, self.OnGameplayStateChanged)
  self.LostTargetChangedHandle = self.TrackableGameplaySystem:RegisterLostingtarget(self, self.OnGameplayLostTargetChanged)
  self.TrackableGameplaySystem:OnPostActive()
  Log("[PASS] Production TrackableGameplay initialized, GameplayID=%d", self.GameplayID)
  return true
end

function s_TT_TT_TrackableTest:DetachProductionGameplay()
  local System = self.TrackableGameplaySystem
  if nil ~= System then
    if nil ~= self.GameplayStateChangedHandle then
      System:UnregisterStateChanged(self.GameplayStateChangedHandle)
    end
    if nil ~= self.LostTargetChangedHandle then
      System:UnregisterLostingtarget(self.LostTargetChangedHandle)
    end
  end
  self.GameplayStateChangedHandle = nil
  self.LostTargetChangedHandle = nil
end

function s_TT_TT_TrackableTest:StartGameplay()
  if self.TrackableGameplayModule == nil or nil == self.TrackableGameplaySystem then
    Log("[FAIL] Cannot start production TrackableGameplay")
    return false
  end
  if nil ~= self.TrackableGameplaySystem.NPCInstanceHandle then
    Log("Production TrackableGameplay is already started")
    return false
  end
  self.bStarted = true
  self.NPCInstanceID = 0
  self.ClusterState = UE.EPatrolClusterState.Loading
  self.BehaviorFinishedCount = 0
  self.bLastLostTarget = nil
  self.bLastAlertMax = nil
  self.SampleCountdown = 0
  self.LoadCountdown = self.LoadTimeout
  Log("Action 1031 equivalent: StartTrack, GameplayID=%d", self.GameplayID)
  self.TrackableGameplayModule:StartTrack()
  return true
end

function s_TT_TT_TrackableTest:StopTest(bSkipGroupClear)
  if self.bStopping then
    return
  end
  if self.bSwitchPending and not self.bGameplayGroupReady then
    self.bPendingStart = false
    if bSkipGroupClear then
      self:UnregisterGroupSwitchCallback()
      self.bSwitchPending = false
    else
      self.bStopping = true
    end
    return
  end
  self.bStopping = true
  self:DetachProductionGameplay()
  if self.TrackableGameplaySystem ~= nil and nil ~= self.TrackableGameplaySystem.NPCInstanceHandle then
    self.TrackableGameplaySystem:DestroyNPC()
  end
  self.bStarted = false
  self.NPCInstanceID = 0
  if bSkipGroupClear or not self.bGameplayGroupReady then
    self:UnregisterGroupSwitchCallback()
    self.bSwitchPending = false
    if not bSkipGroupClear then
      self.bStopping = false
    end
    return
  end
  self.bSwitchPending = true
  self:RegisterGroupSwitchCallback()
  Log("Deactivate production gameplay group %s", self.GameplaySubModuleGroup)
  _SP.ModuleManager:StartSwitchSubModuleGroup({}, {
    self.GameplaySubModuleGroup
  }, {})
end

function s_TT_TT_TrackableTest:RestartTest()
  if not self.bGameplayGroupReady then
    return self:StartTest()
  end
  self:StopTest(false)
  self.bPendingStart = true
  if not self.bSwitchPending then
    return self:StartTest()
  end
  return true
end

function s_TT_TT_TrackableTest:RechallengeTest()
  if self.TrackableGameplaySystem == nil then
    Log("[FAIL] TrackableGameplay is not active")
    return false
  end
  Log("Production Rechallenge, GameplayID=%d", self.GameplayID)
  self.TrackableGameplaySystem:Rechallenge()
  return true
end

function s_TT_TT_TrackableTest:QuitGameplay()
  Log("Production UI requested QuitGameplay")
  self:StopTest(false)
end

function s_TT_TT_TrackableTest:Rechallenge()
  self:RechallengeTest()
end

function s_TT_TT_TrackableTest:OnGameplayStateChanged(NewState)
  Log("Action 1032 observed gameplay state: %s", tostring(NewState))
  self:DumpState()
end

function s_TT_TT_TrackableTest:OnGameplayLostTargetChanged(bLostTarget, MaxKeepTime)
  Log("Production lost-target event: Lost=%s Timeout=%s", tostring(bLostTarget), tostring(MaxKeepTime))
end

function s_TT_TT_TrackableTest:OnClusterStateChanged(ClusterID, ClusterType, NewState, Category)
  if ClusterID ~= self.ClusterID or ClusterType ~= UE.ENPCMonsterClusterType.Dungeon or Category ~= UE.ENPCMonsterCategory.Trackable then
    return
  end
  self.ClusterState = NewState
  Log("Cluster state changed: %s", tostring(NewState))
  if NewState == UE.EPatrolClusterState.Loading then
    self.NPCInstanceID = 0
    self.LoadCountdown = self.LoadTimeout
    Log("Reset cluster load timeout for a new loading cycle")
  elseif NewState == UE.EPatrolClusterState.Loaded then
    self.LoadCountdown = 0
    local NPCIDs = self.NPCMonsterModule:GetMonsterIDs(self.ClusterID, UE.ENPCMonsterCategory.Trackable, UE.ENPCMonsterClusterType.Dungeon)
    self.NPCInstanceID = NPCIDs[1] or 0
    if self.NPCInstanceID > 0 then
      Log("[PASS] Cluster loaded, NPCInstanceID=%d", self.NPCInstanceID)
    else
      Log("[FAIL] Cluster loaded without NPC instance")
    end
    self:DumpState()
  elseif NewState == UE.EPatrolClusterState.Unload then
    self.NPCInstanceID = 0
  end
end

function s_TT_TT_TrackableTest:OnNPCBehaviorFinished(NPCInstanceID)
  if NPCInstanceID ~= self.NPCInstanceID then
    return
  end
  self.BehaviorFinishedCount = self.BehaviorFinishedCount + 1
  Log("Behavior finished: NPCInstanceID=%d Count=%d", NPCInstanceID, self.BehaviorFinishedCount)
end

function s_TT_TT_TrackableTest:OnCoreTick(DeltaTime)
  self:CheckHideoutClaims(DeltaTime)
  if self.bStarted and self.NPCInstanceID <= 0 and self.ClusterState == UE.EPatrolClusterState.Loading then
    self.LoadCountdown = self.LoadCountdown - DeltaTime
    if self.LoadCountdown <= 0 then
      Log("[FAIL] Cluster %d load timed out after %.1f seconds", self.ClusterID, self.LoadTimeout)
      self:StopTest(false)
    end
  end
  local Handle = self.TrackableGameplaySystem and self.TrackableGameplaySystem.NPCInstanceHandle
  if nil ~= Handle and Handle.NPCInstanceID > 0 then
    self.NPCInstanceID = Handle.NPCInstanceID
  end
  if self.NPCInstanceID <= 0 or nil == self.NPCMonsterModule then
    return
  end
  self.SampleCountdown = self.SampleCountdown - DeltaTime
  if self.SampleCountdown > 0 then
    return
  end
  self.SampleCountdown = self.SampleInterval
  local bLostValid, bLostTarget = self.NPCMonsterModule:GetNPCBBValueAsBool(self.NPCInstanceID, BB_KEY_LOST_TARGET)
  local bAlertMaxValid, bAlertMax = self.NPCMonsterModule:GetNPCBBValueAsBool(self.NPCInstanceID, BB_KEY_ALERT_MAX)
  if bLostValid and self.bLastLostTarget ~= bLostTarget then
    self.bLastLostTarget = bLostTarget
    Log("LostTarget changed: %s", tostring(bLostTarget))
  end
  if bAlertMaxValid and self.bLastAlertMax ~= bAlertMax then
    self.bLastAlertMax = bAlertMax
    Log("AlertMax changed: %s", tostring(bAlertMax))
  end
end

function s_TT_TT_TrackableTest:DumpState()
  local Snapshot = {
    GameplayID = self.GameplayID,
    GameplayState = self.TrackableGameplaySystem and self.TrackableGameplaySystem.GameplayState or nil,
    ClusterID = self.ClusterID,
    ClusterState = self.ClusterState,
    NPCInstanceID = self.NPCInstanceID,
    BehaviorFinishedCount = self.BehaviorFinishedCount,
    AlertValue = 0,
    LostTarget = nil,
    AlertMax = nil,
    HideoutClaimsReady = self.bHideoutClaimsReady
  }
  if self.TrackableGameplaySystem ~= nil then
    Snapshot.AlertValue = self.TrackableGameplaySystem:GetAlertValue() or 0
  end
  if nil ~= self.NPCMonsterModule and self.NPCInstanceID > 0 then
    local bLostValid, bLostTarget = self.NPCMonsterModule:GetNPCBBValueAsBool(self.NPCInstanceID, BB_KEY_LOST_TARGET)
    local bAlertMaxValid, bAlertMax = self.NPCMonsterModule:GetNPCBBValueAsBool(self.NPCInstanceID, BB_KEY_ALERT_MAX)
    Snapshot.LostTarget = bLostValid and bLostTarget or nil
    Snapshot.AlertMax = bAlertMaxValid and bAlertMax or nil
  end
  Log("State Gameplay=%d/%s Cluster=%d/%s NPC=%d Alert=%.2f Lost=%s AlertMax=%s Hideouts=%s Behaviors=%d", Snapshot.GameplayID, tostring(Snapshot.GameplayState), Snapshot.ClusterID, tostring(Snapshot.ClusterState), Snapshot.NPCInstanceID, Snapshot.AlertValue, tostring(Snapshot.LostTarget), tostring(Snapshot.AlertMax), tostring(Snapshot.HideoutClaimsReady), Snapshot.BehaviorFinishedCount)
  return Snapshot
end

return s_TT_TT_TrackableTest
