local s_InteractingObject_StateFlowSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local SubModuleConfig = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/SMC_BW_InteractingObject")
local CommonDefine = require("Global/Common/CommonDefine")

function s_InteractingObject_StateFlowSystem:OnConstruct(WaitingList)
  self.InterActingObjectStateMap = {}
  self.EnableDebugInteractingTypeIDMap = {}
  self.EnableDebugInteractingConditionTypeMap = {}
  self.ModuleInteractingObjects = {}
  self.ModulePlotActorTickDisable = {}
  self.InteractingActorType = UE.ESPActorType.e_at_Interacting
  self.SurveyInteractingObjectID = -1
  self.FocusInteractingObjectID = -1
  self.SurveyDistance = 0
  self.FocusDistance = 0
  self.bEnableAllInteractingObjectDebug = false
  self.bEnableAsyncTraceDuringHolding = true
  self.DeActiveModule = {}
  self.AlwaysTickItems = {}
  self.AlwaysTickInBattleItems = {}
  self.AbsorbedObjectIDs = {}
  self.LanternLightPendingList = {}
  self.LanternLitObjectIDs = {}
  self.InCapture = false
  self.CaptureInteractingObjectID = -1
  self.InCaptureHolding = false
  self.CaptureReleaseMap = {}
  self.ScrollOffsetAccumulator = 0
  self.FrameDeviceType = 0
  self.FrameAccDelta = 0
  self.FocusAsyncTraceFrameCount = 0
  self.ActivePhysicsNum = 0
  self.InBattle = false
  self.EveryFrameTickModules = {}
  for k, v in pairs(SubModuleConfig.EveryFrameTickModules) do
    self.EveryFrameTickModules[k] = v
  end
  self.FrameSplitBuckets = {}
  self.FrameSplitBucketIndex = {}
  self.FrameSplitModuleList = {}
  self.FrameSplitModuleSet = {}
  self.NextModuleOffset = 1
  self.EveryFrameTickItems = {}
  self.ItemBucketMapping = {}
  self.PendingBucketRemovals = {}
  self.PendingBucketRemovalCount = 0
  self.Delegate_InteractingObjectCreateFinish = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_InteractingObjectPreDestroy = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.RegisterHandle_ConfigLoaded = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnInteractingObjectPhysicsConfigLoaded, self, self.OnConfigLoaded)
  self.StateFlowLoaderPoolSize = SubModuleConfig.StateFlowLoaderPoolSize
  self:InitializeStateFlowLoaderPool()
  self.StateFlowItemPoolSize = SubModuleConfig.StateFlowItemPoolSize
  self:InitializeStateFlowItemPool()
  local InteractingObjectManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UInteractingObjectManager.StaticClass())
  if nil == InteractingObjectManager then
    return
  end
  self.InteractingObjectSystemBlackList = _SP.TypeConversion.toLuaTArray(InteractingObjectManager:GetSystemBlackList())
  self.BlackListSet = {}
  if self.InteractingObjectSystemBlackList then
    for _, name in ipairs(self.InteractingObjectSystemBlackList) do
      self.BlackListSet[name] = true
    end
  end
  self.PhysicsConfigLoadWaitingHandle = WaitingList:RegisterWaitingList("InteractingObject_PhysicsConfig")
  local ConstConfigTableID = _SP.DataManager.DBConfig.TableType.C_InteractingObjectConstConfig
  local PhysicsConfigDTPath = _SP.DataManager:GetTablePairValue(ConstConfigTableID, "PhysicsConfigDTPath")
  InteractingObjectManager:AsyncLoadPhysicsConfigDTPath(PhysicsConfigDTPath)
  InteractingObjectManager:RegisterResetVFX(SubModuleConfig.ResetVFXDisappearPath, SubModuleConfig.ResetVFXAppearPath)
  SubModuleConfig.AbsorbDistance = tonumber(_SP.DataManager:GetTablePairValue(ConstConfigTableID, "AbsorbDistance"))
  SubModuleConfig.AbsorbRadius = tonumber(_SP.DataManager:GetTablePairValue(ConstConfigTableID, "AbsorbRadius"))
  SubModuleConfig.AbsorbConeApexOffset = tonumber(_SP.DataManager:GetTablePairValue(ConstConfigTableID, "AbsorbConeApexOffset"))
  SubModuleConfig.AbsorbConeLeftOffset = tonumber(_SP.DataManager:GetTablePairValue(ConstConfigTableID, "AbsorbConeLeftOffset"))
  SubModuleConfig.CaptureDistance = tonumber(_SP.DataManager:GetTablePairValue(ConstConfigTableID, "CaptureDistance"))
  SubModuleConfig.GrabMaxDistance = math.floor(_SP.DataManager:GetTablePairValue(ConstConfigTableID, "GrabMaxDistance"))
  SubModuleConfig.GarbFollowDistance = math.floor(_SP.DataManager:GetTablePairValue(ConstConfigTableID, "GarbFollowDistance"))
  SubModuleConfig.GrabDistanceFromSelf = tonumber(_SP.DataManager:GetTablePairValue(ConstConfigTableID, "GrabDistanceFromSelf"))
  SubModuleConfig.CaptureLerpInterpSpeed = tonumber(_SP.DataManager:GetTablePairValue(ConstConfigTableID, "CaptureLerpInterpSpeed"))
  SubModuleConfig.CaptureLerpStiffness = tonumber(_SP.DataManager:GetTablePairValue(ConstConfigTableID, "CaptureLerpStiffness"))
  SubModuleConfig.CaptureLerpCriticalDamping = tonumber(_SP.DataManager:GetTablePairValue(ConstConfigTableID, "CaptureLerpCriticalDamping"))
  SubModuleConfig.CaptureLerpTargetVelocityAmount = tonumber(_SP.DataManager:GetTablePairValue(ConstConfigTableID, "CaptureLerpTargetVelocityAmount"))
  SubModuleConfig.PhysicsPullingDistanceMax = tonumber(_SP.DataManager:GetTablePairValue(ConstConfigTableID, "PhysicsPullingDistanceMax"))
  SubModuleConfig.PhysicsPullingDistanceMin = tonumber(_SP.DataManager:GetTablePairValue(ConstConfigTableID, "PhysicsPullingDistanceMin"))
  SubModuleConfig.PhysicsCaptureCancelledDistance = tonumber(_SP.DataManager:GetTablePairValue(ConstConfigTableID, "PhysicsCaptureCancelledDistance"))
  SubModuleConfig.PhysicsCaptureCancelledAngle = tonumber(_SP.DataManager:GetTablePairValue(ConstConfigTableID, "PhysicsCaptureCancelledAngle"))
  SubModuleConfig.PhysicsCapturePointX = tonumber(_SP.DataManager:GetTablePairValue(ConstConfigTableID, "PhysicsCapturePointX"))
  SubModuleConfig.PhysicsCapturePointY = tonumber(_SP.DataManager:GetTablePairValue(ConstConfigTableID, "PhysicsCapturePointY"))
  SubModuleConfig.PhysicsCapturePointZ = tonumber(_SP.DataManager:GetTablePairValue(ConstConfigTableID, "PhysicsCapturePointZ"))
  SubModuleConfig.PhysicsCaptureZRange = tonumber(_SP.DataManager:GetTablePairValue(ConstConfigTableID, "PhysicsCaptureZRange"))
  SubModuleConfig.PhysicsCaptureCancelledDelayTime = tonumber(_SP.DataManager:GetTablePairValue(ConstConfigTableID, "PhysicsCaptureCancelledDelayTime"))
  local OcclusionCancelDelayTime = tonumber(_SP.DataManager:GetTablePairValue(ConstConfigTableID, "OcclusionCancelDelayTime"))
  if nil ~= OcclusionCancelDelayTime then
    SubModuleConfig.OcclusionCancelDelayTime = OcclusionCancelDelayTime
  else
    SubModuleConfig.OcclusionCancelDelayTime = 0.5
  end
  SubModuleConfig.PhysicsForceLimit = tonumber(_SP.DataManager:GetTablePairValue(ConstConfigTableID, "PhysicsForceLimit"))
  SubModuleConfig.PhysicsDefaultResetTime = tonumber(_SP.DataManager:GetTablePairValue(ConstConfigTableID, "PhysicsDefaultResetTime"))
  SubModuleConfig.ScrollControl_GamepadUnitDelta = tonumber(_SP.DataManager:GetTablePairValue(ConstConfigTableID, "ScrollControl_GamepadUnitDelta"))
  SubModuleConfig.ScrollControl_MouseUnitDelta = tonumber(_SP.DataManager:GetTablePairValue(ConstConfigTableID, "ScrollControl_MouseUnitDelta"))
  SubModuleConfig.ScrollControl_OffsetMin = tonumber(_SP.DataManager:GetTablePairValue(ConstConfigTableID, "ScrollControl_OffsetMin"))
  SubModuleConfig.ScrollControl_OffsetMax = tonumber(_SP.DataManager:GetTablePairValue(ConstConfigTableID, "ScrollControl_OffsetMax"))
  SubModuleConfig.FocusAsyncTraceDistance = tonumber(_SP.DataManager:GetTablePairValue(ConstConfigTableID, "FocusAsyncTraceDistance"))
end

function s_InteractingObject_StateFlowSystem:OnInitialize(WaitingList)
  self.RegisterHandle_Created = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnCreateInteractingObjectFinish, self, self.OnInteractingObjectCreated)
  self.RegisterHandle_Destroyed = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnDestroyInteractingObjectFinish, self, self.OnInteractingObjectDestroyed)
  self.RegisterHandle_LogicEvent = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnInteractingObjectLogicEvent, self, self.OnInteractingObjectLogicEvent)
  self:InitializeCameraAngleLimitGameEffect()
  self:InitPlatform()
  self.LimitPhysicsNum = false
  local MapID = -1
  local MapType = -1
  local WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
  if nil ~= WorldRegionModule then
    MapID = WorldRegionModule:GetCurrentWorldID()
    local MapData = WorldRegionModule:GetCurrentMapData()
    if nil ~= MapData then
      MapType = MapData.ModuleType
    end
  end
  if MapType == CommonDefine.ModuleType.BigWorld then
    self.LimitPhysicsNum = true
  end
  if 0 ~= SubModuleConfig.PhysicsForceLimit then
    self.LimitPhysicsNum = true
  end
  local WorldEnemyEncounter = _SP.ModuleManager:GetSubModule("WorldEnemyEncounter")
  if nil ~= WorldEnemyEncounter then
    self.DelegateHandle_OnBattleStarted = WorldEnemyEncounter:RegisterOnWorldBattleStarted(self, self.OnBattleStarted)
    self.DelegateHandle_OnBattleFinished = WorldEnemyEncounter:RegisterOnWorldBattleFinished(self, self.OnBattleFinished)
  end
  self.FastCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnFastCoreTick)
  _SP.Logger.LogWithGFrameNumber("s_InteractingObject_StateFlowSystem:OnInitialize MapID:%d, MapType:%d, LimitPhysicsNum:%s ", MapID, MapType, self.LimitPhysicsNum)
end

function s_InteractingObject_StateFlowSystem:OnUnInitialize()
  _SP.CppEventCenter:UnRegisterCppEvent(self.RegisterHandle_Created)
  _SP.CppEventCenter:UnRegisterCppEvent(self.RegisterHandle_Destroyed)
  _SP.CppEventCenter:UnRegisterCppEvent(self.RegisterHandle_LogicEvent)
  _SP.CppEventCenter:UnRegisterCppEvent(self.RegisterHandle_ConfigLoaded)
  if self.DelegateHandle_OnBattleStarted ~= nil then
    local WorldEnemyEncounter = _SP.ModuleManager:GetSubModule("WorldEnemyEncounter")
    if nil ~= WorldEnemyEncounter then
      WorldEnemyEncounter:UnRegisterOnWorldBattleStarted(self.DelegateHandle_OnBattleStarted)
      WorldEnemyEncounter:UnRegisterOnWorldBattleFinished(self.DelegateHandle_OnBattleFinished)
    end
  end
  local InteractingObjectManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UInteractingObjectManager.StaticClass())
  if nil == InteractingObjectManager then
    return
  end
  InteractingObjectManager:UnRegisterResetVFX()
  for k, v in pairs(self.InterActingObjectStateMap) do
    _SP.Logger.LogWithGFrameNumber("s_InteractingObject_StateFlowSystem:OnUnInitialize DestroyInteractingObject")
    v:DestroyInteractingObject()
  end
  if nil ~= self.FastCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.FastCoreTickHandle)
    self.FastCoreTickHandle = nil
  end
  self.InterActingObjectStateMap = {}
  self.ModuleInteractingObjects = {}
  self.AlwaysTickItems = {}
  self.AlwaysTickInBattleItems = {}
  self.CaptureReleaseMap = {}
  self.StateFlowLoaderPool = {}
  self.FrameSplitBuckets = {}
  self.FrameSplitBucketIndex = {}
  self.FrameSplitModuleList = {}
  self.FrameSplitModuleSet = {}
  self.EveryFrameTickItems = {}
  self.ItemBucketMapping = {}
  self.NextModuleOffset = 1
  self.PendingBucketRemovals = {}
  self.PendingBucketRemovalCount = 0
  self.InBattle = false
end

function s_InteractingObject_StateFlowSystem:OnFastCoreTick(DeltaTime)
  for ModuleName, _ in pairs(self.EveryFrameTickModules) do
    local ObjectMap = self.ModuleInteractingObjects[ModuleName]
    if ObjectMap and not self.BlackListSet[ModuleName] and not self.DeActiveModule[ModuleName] then
      for key, value in pairs(ObjectMap) do
        value:OnCoreTick(DeltaTime)
      end
    end
  end
  for ModuleName, _ in pairs(self.DeActiveModule) do
    if not self.BlackListSet[ModuleName] then
      local ObjectMap = self.ModuleInteractingObjects[ModuleName]
      local AlwaysTickSub = self.AlwaysTickItems[ModuleName]
      if ObjectMap and AlwaysTickSub then
        for InstanceID, _ in pairs(AlwaysTickSub) do
          if ObjectMap[InstanceID] then
            ObjectMap[InstanceID]:OnCoreTick(DeltaTime)
          end
        end
      end
    end
  end
  for InstanceID, _ in pairs(self.EveryFrameTickItems) do
    local item = self.InterActingObjectStateMap[InstanceID]
    if item and not self.DeActiveModule[item.ModuleName] and not self.BlackListSet[item.ModuleName] and not self.EveryFrameTickModules[item.ModuleName] then
      item:OnCoreTick(DeltaTime)
    end
  end
  self:TickFrameSplitBuckets(DeltaTime)
  self:FlushPendingBucketRemovals()
  if #self.CaptureReleaseMap > 0 then
    for i = #self.CaptureReleaseMap, 1, -1 do
      if self.CaptureReleaseMap[i]:OnCaptureReleaseTick(DeltaTime) == true then
        table.remove(self.CaptureReleaseMap, i)
      end
    end
  end
  self:TickCapturedPhysicsTarget()
  self:TickDebug()
end

function s_InteractingObject_StateFlowSystem:TickDebug()
  if self.bEnableAllInteractingObjectDebug == true then
    local RoleManagerModule = _SP.ModuleManager:GetSubModule("RoleManager")
    if nil ~= RoleManagerModule then
      local X, Y, Z = RoleManagerModule:GetCharacterLocation()
      for k, v in pairs(self.InterActingObjectStateMap) do
        v:TickDebug(X, Y, Z)
      end
    end
  end
end

function s_InteractingObject_StateFlowSystem:TickFrameSplitBuckets(DeltaTime)
  local moduleCount = #self.FrameSplitModuleList
  if 0 == moduleCount then
    return
  end
  local tickedCount = 0
  local startIdx = self.NextModuleOffset
  local visited = 0
  local stoppedEarly = false
  while moduleCount > visited do
    local idx = (startIdx + visited - 1) % moduleCount + 1
    local moduleName = self.FrameSplitModuleList[idx]
    visited = visited + 1
    if nil == moduleName then
      break
    end
    if not self.BlackListSet[moduleName] and not self.DeActiveModule[moduleName] then
      local buckets = self.FrameSplitBuckets[moduleName]
      if buckets then
        local curBucketIdx = self.FrameSplitBucketIndex[moduleName]
        local bucket = buckets[curBucketIdx]
        if nil == bucket or 0 == #bucket then
          self:AdvanceBucketIndex(moduleName)
        else
          local bucketSize = #bucket
          if tickedCount > 0 and tickedCount + bucketSize > self.MaxTickPerFrame then
            self.NextModuleOffset = idx
            stoppedEarly = true
            break
          end
          for i = 1, bucketSize do
            local item = bucket[i]
            if item and not self.EveryFrameTickItems[item.InteractingInstanceID] then
              item:OnCoreTick(DeltaTime)
            end
          end
          tickedCount = tickedCount + bucketSize
          self:AdvanceBucketIndex(moduleName)
        end
      end
    end
  end
  if not stoppedEarly then
    self.NextModuleOffset = startIdx % moduleCount + 1
  end
end

function s_InteractingObject_StateFlowSystem:OnConfigLoaded()
  if self.PhysicsConfigLoadWaitingHandle ~= nil then
    self.PhysicsConfigLoadWaitingHandle:OnWaitingOver()
    self.PhysicsConfigLoadWaitingHandle = nil
  end
end

function s_InteractingObject_StateFlowSystem:CallInteractingStateConditionFunction(InteractingInstanceID, ConditionType, FunctionName, ...)
  local StateFlowItem = self:GetStateFlowItem(InteractingInstanceID)
  if nil ~= StateFlowItem then
    StateFlowItem:CallStateConditionFunction(ConditionType, FunctionName, ...)
  else
    _SP.Logger.LogWarn("s_InteractingObject_StateFlowSystem:CallInteractingStateConditionFunction StateFlowItem is nil ID : %s", tostring(InteractingInstanceID))
  end
end

function s_InteractingObject_StateFlowSystem:CheckInteractingObjectContainsCondition(InteractingObjectInstanceID, ConditionType)
  local StateFlowItem = self:GetStateFlowItem(InteractingObjectInstanceID)
  if nil ~= StateFlowItem then
    return StateFlowItem:CheckCurrentStateIsHaveCondition(ConditionType)
  else
    _SP.Logger.LogWarn("s_InteractingObject_StateFlowSystem:CallInteractingStateConditionFunction StateFlowItem is nil ID : %s", tostring(InteractingObjectInstanceID))
  end
end

function s_InteractingObject_StateFlowSystem:OnInteractingObjectFocusIn(InteractingObjectID)
  if self.InterActingObjectStateMap[InteractingObjectID] ~= nil then
    self.InterActingObjectStateMap[InteractingObjectID]:OnInteractingObjectFocusIn()
  else
    _SP.Logger.LogWarn("s_InteractingObject_StateFlowSystem:OnInteractingObjectFocusIn InteractingObjectID is invaild : " .. tostring(InteractingObjectID))
  end
end

function s_InteractingObject_StateFlowSystem:OnInteractingObjectFocusOut(InteractingObjectID)
  if self.InterActingObjectStateMap[InteractingObjectID] ~= nil then
    self.InterActingObjectStateMap[InteractingObjectID]:OnInteractingObjectFocusOut()
  end
end

function s_InteractingObject_StateFlowSystem:InteractingObjectSurveyIn()
  local RetType, RetID, TargetTransform, Distance = UE.USPGameTraceSystem.LuaFocusConstantFireTraceSingleWithOffset(_SP.GetWorld(), self.InteractingActorType, self.SurveyDistance, 0, nil, nil, self.bEnableAllInteractingObjectDebug)
  local LastSurveyInteractingObjectID = self.SurveyInteractingObjectID
  self.SurveyInteractingObjectID = -1
  local SurveyTransitionType, SurveyProgress
  if RetType == self.InteractingActorType and self.InterActingObjectStateMap[RetID] ~= nil then
    SurveyTransitionType, SurveyProgress = self.InterActingObjectStateMap[RetID]:OnInteractingObjectSurveyIn(Distance)
    if SurveyTransitionType ~= SubModuleConfig.SurveyTransitionType.None then
      self.SurveyInteractingObjectID = RetID
    end
  end
  if -1 ~= LastSurveyInteractingObjectID and LastSurveyInteractingObjectID ~= self.SurveyInteractingObjectID and self.InterActingObjectStateMap[LastSurveyInteractingObjectID] ~= nil then
    self.InterActingObjectStateMap[LastSurveyInteractingObjectID]:OnInteractingObjectSurveyOut()
  end
  if self.SurveyInteractingObjectID >= 0 then
    return self.SurveyInteractingObjectID, SurveyProgress
  end
  return nil, 0.0
end

function s_InteractingObject_StateFlowSystem:InteractingObjectSurveyOut()
  if -1 ~= self.SurveyInteractingObjectID and self.InterActingObjectStateMap[self.SurveyInteractingObjectID] ~= nil then
    self.InterActingObjectStateMap[self.SurveyInteractingObjectID]:OnInteractingObjectSurveyOut()
  end
  self.SurveyInteractingObjectID = -1
end

function s_InteractingObject_StateFlowSystem:InteractingObjectAbsorbedIn()
  if self.InCapture == true or self:HasValidCapture() then
    return
  end
  self.InCapture = false
  self.InCaptureHolding = false
  self.CaptureInteractingObjectID = -1
  local TracedNum, RetIDs, TargetTransforms = UE.USPGameTraceSystem.LuaAbsorbConeAreaTraceMulti(_SP.GetWorld(), SubModuleConfig.AbsorbRadius, SubModuleConfig.AbsorbDistance, SubModuleConfig.AbsorbConeApexOffset, SubModuleConfig.AbsorbConeLeftOffset, nil, nil, self.bEnableAllInteractingObjectDebug)
  local NewAbsorbedSet = {}
  if TracedNum > 0 then
    local RetIDs_lua = _SP.TypeConversion.toLuaTArray(RetIDs)
    for _, ID in ipairs(RetIDs_lua) do
      NewAbsorbedSet[ID] = true
      if self.InterActingObjectStateMap[ID] ~= nil then
        self.InterActingObjectStateMap[ID]:OnInteractingObjectAbsorbedIn()
      end
    end
  end
  for ID, _ in pairs(self.AbsorbedObjectIDs) do
    if not NewAbsorbedSet[ID] and self.InterActingObjectStateMap[ID] then
      self.InterActingObjectStateMap[ID]:OnInteractingObjectAbsorbedOut()
    end
  end
  self.AbsorbedObjectIDs = NewAbsorbedSet
end

function s_InteractingObject_StateFlowSystem:InteractingObjectAbsorbedOut()
  for ID, _ in pairs(self.AbsorbedObjectIDs or {}) do
    if self.InterActingObjectStateMap[ID] then
      self.InterActingObjectStateMap[ID]:OnInteractingObjectAbsorbedOut()
    end
  end
  self.AbsorbedObjectIDs = {}
end

function s_InteractingObject_StateFlowSystem:RegisterLanternLightCondition(instanceID, condition)
  self.LanternLightPendingList[instanceID] = condition
end

function s_InteractingObject_StateFlowSystem:UnregisterLanternLightCondition(instanceID)
  self.LanternLightPendingList[instanceID] = nil
end

function s_InteractingObject_StateFlowSystem:InteractingObjectLanternLightIn()
  local TracedNum, RetIDs, TargetTransforms = UE.USPGameTraceSystem.LuaConeLightTraceMulti(_SP.GetWorld(), SubModuleConfig.LanternLightDistance, SubModuleConfig.LanternLightConeAngle, nil, nil, self.bEnableAllInteractingObjectDebug)
  local NewLitSet = {}
  if TracedNum > 0 then
    local RetIDs_lua = _SP.TypeConversion.toLuaTArray(RetIDs)
    for _, ID in ipairs(RetIDs_lua) do
      if self.LanternLightPendingList[ID] ~= nil and nil ~= self.InterActingObjectStateMap[ID] then
        NewLitSet[ID] = true
        self.InterActingObjectStateMap[ID]:OnInteractingObjectLanternLightIn()
      end
    end
  end
  for ID, _ in pairs(self.LanternLitObjectIDs) do
    if not NewLitSet[ID] and self.InterActingObjectStateMap[ID] then
      self.InterActingObjectStateMap[ID]:OnInteractingObjectLanternLightOut()
    end
  end
  self.LanternLitObjectIDs = NewLitSet
end

function s_InteractingObject_StateFlowSystem:InteractingObjectLanternLightOut()
  for ID, _ in pairs(self.LanternLitObjectIDs or {}) do
    if self.InterActingObjectStateMap[ID] then
      self.InterActingObjectStateMap[ID]:OnInteractingObjectLanternLightOut()
    end
  end
  self.LanternLitObjectIDs = {}
end

function s_InteractingObject_StateFlowSystem:HasValidCapture()
  return self.CaptureInteractingObjectID ~= nil and self.CaptureInteractingObjectID > 0
end

function s_InteractingObject_StateFlowSystem:DriveCaptureTick(targetID)
  local inCapture, inHolding = self:InteractingObjectCaptureTick(targetID)
  if true == inCapture then
    self.InCapture = true
    self.InCaptureHolding = true == inHolding
    self.CaptureInteractingObjectID = targetID
  end
  return inCapture, inHolding
end

function s_InteractingObject_StateFlowSystem:InteractingObjectCaptureTick(InteractingObjectID)
  local accDelta = self.FrameAccDelta
  if 0 ~= accDelta then
    local deviceType = self.FrameDeviceType
    local unitDelta = 0
    if deviceType == UE.EHardwareDevicePrimaryType.KeyboardAndMouse then
      unitDelta = SubModuleConfig.ScrollControl_MouseUnitDelta
    elseif deviceType == UE.EHardwareDevicePrimaryType.Gamepad or deviceType == UE.EHardwareDevicePrimaryType.Touch then
      unitDelta = SubModuleConfig.ScrollControl_GamepadUnitDelta
    end
    if 0 ~= unitDelta then
      local oldOffset = self.ScrollOffsetAccumulator
      local newOffset = oldOffset + unitDelta * accDelta
      newOffset = math.max(SubModuleConfig.ScrollControl_OffsetMin, math.min(SubModuleConfig.ScrollControl_OffsetMax, newOffset))
      self.ScrollOffsetAccumulator = newOffset
    end
  end
  local StateFlowItem = self.InterActingObjectStateMap[InteractingObjectID]
  if nil ~= StateFlowItem then
    return StateFlowItem:OnInteractingObjectCaptureTick(self:GetCaptureTargetPosition(InteractingObjectID))
  end
  return false, false
end

function s_InteractingObject_StateFlowSystem:GetCaptureTargetPosition(InteractingObjectID)
  local TargetPos
  local ScrollOffset = self.ScrollOffsetAccumulator
  local StateFlowItem = self.InterActingObjectStateMap[InteractingObjectID]
  if nil ~= StateFlowItem and StateFlowItem.IsPhysicsActor and nil ~= StateFlowItem.InteractingObjectActor then
    if StateFlowItem.InteractingObjectActor:IsScrollPositionControlDisabled() then
      ScrollOffset = 0
    end
    local PerActorPos = StateFlowItem.InteractingObjectActor:GetCaptureTargetPosition(ScrollOffset)
    if 0 ~= PerActorPos.X or 0 ~= PerActorPos.Y or 0 ~= PerActorPos.Z then
      TargetPos = PerActorPos
    end
  end
  if nil == TargetPos then
    local InteractingObjectActor
    if nil ~= StateFlowItem then
      InteractingObjectActor = StateFlowItem.InteractingObjectActor
    end
    TargetPos = UE.USPGameLuaFunctionLibrary.GetInteractingObjectPickUpPositionByOffsetVector(_SP.GetWorld(), SubModuleConfig.PhysicsCapturePointX + ScrollOffset, SubModuleConfig.PhysicsCapturePointY, SubModuleConfig.PhysicsCapturePointZ, InteractingObjectActor, true, self.bEnableAllInteractingObjectDebug)
  end
  return TargetPos
end

function s_InteractingObject_StateFlowSystem:TickCapturedPhysicsTarget()
  if self.InCaptureHolding ~= true or not self:HasValidCapture() then
    return
  end
  local StateFlowItem = self.InterActingObjectStateMap[self.CaptureInteractingObjectID]
  if not (nil ~= StateFlowItem and StateFlowItem:IsActive() and StateFlowItem.IsPhysicsActor) or true == StateFlowItem.bResetOverlapProtectionActive or self.DeActiveModule[StateFlowItem.ModuleName] or self.BlackListSet[StateFlowItem.ModuleName] or nil == StateFlowItem.InteractingObjectActor or not StateFlowItem.InteractingObjectActor:IsValid() then
    return
  end
  for _, Group in pairs(StateFlowItem.CurrentConditionList) do
    local Condition = Group[SubModuleConfig.ConditionType.Physics_Grab]
    if nil ~= Condition and Condition.ConditionState == SubModuleConfig.ConditionState.Active then
      Condition:UpdateHandleTarget(self:GetCaptureTargetPosition(self.CaptureInteractingObjectID))
      return
    end
  end
end

function s_InteractingObject_StateFlowSystem:IsCapturable(InteractingObjectID)
  if self.InterActingObjectStateMap[InteractingObjectID] ~= nil then
    return self.InterActingObjectStateMap[InteractingObjectID]:CheckCanCapture()
  end
end

function s_InteractingObject_StateFlowSystem:IsCaptureCanKeepHolding(InteractingObjectID)
  if self.InterActingObjectStateMap[InteractingObjectID] ~= nil then
    return self.InterActingObjectStateMap[InteractingObjectID]:IsActive()
  end
  return false
end

function s_InteractingObject_StateFlowSystem:ReleaseCapturedObject(InteractingObjectID)
  if self.InterActingObjectStateMap[InteractingObjectID] ~= nil then
    local bFinish = self.InterActingObjectStateMap[InteractingObjectID]:OnInteractingObjectCaptureEnd(false)
    if false == bFinish then
      table.insert(self.CaptureReleaseMap, self.InterActingObjectStateMap[InteractingObjectID])
    end
    return true
  end
  return false
end

function s_InteractingObject_StateFlowSystem:ThrowCapturedObject(InteractingObjectID)
  if self.InterActingObjectStateMap[InteractingObjectID] ~= nil then
    return self.InterActingObjectStateMap[InteractingObjectID]:OnInteractingObjectCaptureThrow()
  end
  return false
end

function s_InteractingObject_StateFlowSystem:ClearCaptureState(needRelease)
  if true == needRelease and self:HasValidCapture() then
    self:ReleaseCapturedObject(self.CaptureInteractingObjectID)
  end
  self.InCapture = false
  self.InCaptureHolding = false
  self.CaptureInteractingObjectID = -1
  self.ScrollOffsetAccumulator = 0
end

function s_InteractingObject_StateFlowSystem:SwitchCaptureTarget(newID)
  if self:HasValidCapture() and self.CaptureInteractingObjectID ~= newID then
    self:ReleaseCapturedObject(self.CaptureInteractingObjectID)
  end
  self.InCapture = false
  self.InCaptureHolding = false
  self.CaptureInteractingObjectID = newID
end

function s_InteractingObject_StateFlowSystem:CaptureTrace()
  local TracedNum, RetIDs, TargetTransforms = UE.USPGameTraceSystem.LuaPhysicsCaptureConeTraceMulti(_SP.GetWorld(), SubModuleConfig.AbsorbRadius, SubModuleConfig.AbsorbDistance, SubModuleConfig.AbsorbConeApexOffset, SubModuleConfig.AbsorbConeLeftOffset, nil, nil, self.bEnableAllInteractingObjectDebug)
  if TracedNum > 0 then
    local RetIDs_lua = _SP.TypeConversion.toLuaTArray(RetIDs)
    for _, ID in ipairs(RetIDs_lua) do
      if ID > 0 and self:IsCapturable(ID) then
        return ID
      end
    end
  end
  return -1
end

function s_InteractingObject_StateFlowSystem:GetCaptureLimitDrop(InteractingObjectID)
  local StateFlowItem = self.InterActingObjectStateMap[InteractingObjectID]
  if nil ~= StateFlowItem and StateFlowItem.IsPhysicsActor == true and nil ~= StateFlowItem.InteractingObjectActor then
    return true == StateFlowItem.InteractingObjectActor.bLimitDropAfterGrab
  end
  return false
end

function s_InteractingObject_StateFlowSystem:InteractingObjectActionIn(DeviceType, AccDelta)
  self.FrameDeviceType = DeviceType
  self.FrameAccDelta = AccDelta
  local bInCapture, CaptureID, bInHolding = self:InteractingObjectActionInInternal()
  if self.bEnableAsyncTraceDuringHolding ~= false or true ~= bInHolding then
    self.FocusAsyncTraceFrameCount = self.FocusAsyncTraceFrameCount + 1
    local FocusAsyncTraceFrameInterval = SubModuleConfig.FocusAsyncTraceFrameInterval or 1
    if FocusAsyncTraceFrameInterval <= self.FocusAsyncTraceFrameCount then
      self.FocusAsyncTraceFrameCount = 0
      UE.USPGameTraceSystem.LuaFocusAsyncTraceConeTraceMulti(_SP.GetWorld(), SubModuleConfig.AbsorbRadius, SubModuleConfig.FocusAsyncTraceDistance, SubModuleConfig.AbsorbConeApexOffset, SubModuleConfig.AbsorbConeLeftOffset, self.bEnableAllInteractingObjectDebug)
    end
  end
  if true == bInHolding then
    return true, CaptureID, self:GetCaptureLimitDrop(CaptureID)
  end
  self.FrameAccDelta = 0
  return false, -1, false
end

function s_InteractingObject_StateFlowSystem:InteractingObjectActionInInternal()
  if self:HasValidCapture() and self.InCaptureHolding == true then
    if self:IsCaptureCanKeepHolding(self.CaptureInteractingObjectID) == false then
      self:ClearCaptureState(true)
      return false, -1, false
    end
    local stillCapture, stillHolding = self:DriveCaptureTick(self.CaptureInteractingObjectID)
    if true == stillCapture then
      self:InteractingObjectAbsorbedOut()
      return true, self.CaptureInteractingObjectID, stillHolding
    else
      self:ClearCaptureState(true)
    end
  end
  local candidateID = self:CaptureTrace()
  if candidateID > 0 and self:IsCapturable(candidateID) then
    if candidateID ~= self.CaptureInteractingObjectID then
      self:SwitchCaptureTarget(candidateID)
    end
    local inCapture, inHolding = self:DriveCaptureTick(candidateID)
    if true == inHolding and self:IsCaptureCanKeepHolding(candidateID) == false then
      self:ClearCaptureState(true)
      return false, -1, false
    end
    if true == inCapture then
      self:InteractingObjectAbsorbedOut()
      return true, self.CaptureInteractingObjectID, inHolding
    else
      self:ClearCaptureState(false)
    end
  else
    self:ClearCaptureState(true)
  end
  self:InteractingObjectAbsorbedIn()
  return false, -1, false
end

function s_InteractingObject_StateFlowSystem:InteractingObjectActionOut()
  if self:HasValidCapture() then
    self:ReleaseCapturedObject(self.CaptureInteractingObjectID)
  end
  self:InteractingObjectAbsorbedOut()
  self.InCapture = false
  self.InCaptureHolding = false
  self.CaptureInteractingObjectID = -1
  self.ScrollOffsetAccumulator = 0
  self.FocusAsyncTraceFrameCount = 0
end

function s_InteractingObject_StateFlowSystem:InteractingObjectActionThrowOut()
  if self:HasValidCapture() then
    self:ThrowCapturedObject(self.CaptureInteractingObjectID)
  end
  self:InteractingObjectAbsorbedOut()
  self.InCapture = false
  self.InCaptureHolding = false
  self.CaptureInteractingObjectID = -1
  self.ScrollOffsetAccumulator = 0
end

function s_InteractingObject_StateFlowSystem:TryActivePhysics(physicsItem)
  if self.LimitPhysicsNum == false then
    self.ActivePhysicsNum = self.ActivePhysicsNum + 1
    return true
  end
  if self.ActivePhysicsNum >= SubModuleConfig.ActivePhysicsMaxNum then
    return false
  end
  self.ActivePhysicsNum = self.ActivePhysicsNum + 1
  self.ActivePhysicsItem = physicsItem
  return true
end

function s_InteractingObject_StateFlowSystem:TryDeActivePhysics(physicsItem)
  self.ActivePhysicsNum = self.ActivePhysicsNum - 1
  if self.ActivePhysicsNum < 0 then
    self.ActivePhysicsNum = 0
  end
  if physicsItem == self.ActivePhysicsItem then
    self.ActivePhysicsItem = nil
  end
  return true
end

function s_InteractingObject_StateFlowSystem:OnInteractingObjectCreated(InteractingInstanceID)
  local NewStateFlowItem = self:GetStateFlowItemFromPool()
  local StartState = self:GetSubModuleOtherSystem("ObjectLoaderSystem"):GetInteractingStartState(InteractingInstanceID)
  if nil == StartState then
    StartState = 0
  end
  local ObjectHandle = self:GetSubModuleOtherSystem("ObjectLoaderSystem"):GetTargetObjectHandle(InteractingInstanceID)
  if nil == ObjectHandle then
    _SP.Logger.LogError("s_InteractingObject_StateFlowSystem:OnInteractingObjectCreated fail! GetTargetObjectHandle is null, id : " .. tostring(InteractingInstanceID))
    self:ReturnStateFlowItemToPool(NewStateFlowItem)
    return
  end
  local bAutoActive = ObjectHandle.bAutoActive
  if nil == bAutoActive then
    bAutoActive = true
  end
  local ModuleName = ObjectHandle.ModuleName
  local SpawnTransform = ObjectHandle.InteractingObjectTransform
  NewStateFlowItem:OnInitialize(StartState, self.ParentSubModule:GetViewModel(), self.ParentSubModule, InteractingInstanceID, bAutoActive, ModuleName, SpawnTransform)
  self.InterActingObjectStateMap[InteractingInstanceID] = NewStateFlowItem
  if nil == self.ModuleInteractingObjects[ModuleName] then
    self.ModuleInteractingObjects[ModuleName] = {}
  end
  self.ModuleInteractingObjects[ModuleName][InteractingInstanceID] = NewStateFlowItem
  if nil ~= ObjectHandle then
    local ConditionConfigTable = self:MakeConditionConfigAssetTable(NewStateFlowItem)
    self.Delegate_InteractingObjectCreateFinish:Broadcast(InteractingInstanceID, ObjectHandle, ConditionConfigTable)
    ObjectHandle:OnInteractingObjectCreated()
  end
  NewStateFlowItem:ResetToStartState(true)
  if self.ModulePlotActorTickDisable[ModuleName] == true then
    NewStateFlowItem:SetDisablePlotActorTick()
  end
  self:AssignItemToBucket(NewStateFlowItem)
  if NewStateFlowItem:IsActive() then
    NewStateFlowItem:TickCondition()
    NewStateFlowItem:CheckEnterState()
  end
  if nil ~= ObjectHandle then
    ObjectHandle:OnInteractingObjectReady()
  end
end

function s_InteractingObject_StateFlowSystem:OnInteractingObjectLogicEvent(InteractingObjectInstanceID)
  local ObjectLoaderSystem = self:GetSubModuleOtherSystem("ObjectLoaderSystem")
  if nil == ObjectLoaderSystem then
    return
  end
  local ObjectHandle = ObjectLoaderSystem:GetTargetObjectHandle(InteractingObjectInstanceID)
  if nil == ObjectHandle or nil == ObjectHandle.StateFlowItem or nil == ObjectHandle.StateFlowItem.InteractingObjectActor then
    return
  end
  local LogicEventKeys = _SP.TypeConversion.toLuaTArray(ObjectHandle.StateFlowItem.InteractingObjectActor:ConsumePendingLogicEvents())
  for _, LogicEventKey in ipairs(LogicEventKeys) do
    ObjectHandle:SendLogicEvent(LogicEventKey)
  end
end

function s_InteractingObject_StateFlowSystem:MakeConditionConfigAssetTable(NewStateFlowItem)
  local ConfigAssetTable = {}
  ConfigAssetTable.ActionShowNameIDs = {}
  ConfigAssetTable.IconIDs = {}
  for _, Config in pairs(NewStateFlowItem.StateFlowLoader.StateFlowConfig) do
    for _, ConditionConfig in pairs(Config.ConditionGroup) do
      if ConditionConfig.ActionShowNameID ~= nil then
        ConfigAssetTable.ActionShowNameIDs[#ConfigAssetTable.ActionShowNameIDs + 1] = ConditionConfig.ActionShowNameID
      end
      if nil ~= ConditionConfig.IconID then
        ConfigAssetTable.IconIDs[#ConfigAssetTable.IconIDs + 1] = ConditionConfig.IconID
      end
    end
  end
  return ConfigAssetTable
end

function s_InteractingObject_StateFlowSystem:RegisterInteractingObjectCreateFinishDelegate(luaobject, callback, ...)
  if self.Delegate_InteractingObjectCreateFinish then
    return self.Delegate_InteractingObjectCreateFinish:Register(luaobject, callback, ...)
  else
    return nil
  end
end

function s_InteractingObject_StateFlowSystem:UnregisterInteractingObjectCreateFinishDelegate(bind_id)
  if self.Delegate_InteractingObjectCreateFinish then
    self.Delegate_InteractingObjectCreateFinish:UnRegister(bind_id)
  end
end

function s_InteractingObject_StateFlowSystem:RegisterInteractingObjectPreDestroyDelegate(luaObject, callback, ...)
  return self.Delegate_InteractingObjectPreDestroy:Register(luaObject, callback, ...)
end

function s_InteractingObject_StateFlowSystem:UnregisterInteractingObjectPreDestroyDelegate(BindID)
  self.Delegate_InteractingObjectPreDestroy:UnRegister(BindID)
end

function s_InteractingObject_StateFlowSystem:RegisterAlwaysTick(InteractingInstanceID)
  local Item = self.InterActingObjectStateMap[InteractingInstanceID]
  if nil == Item then
    _SP.Logger.LogWarn("s_InteractingObject_StateFlowSystem:RegisterAlwaysTick Item is nil ID : %s", tostring(InteractingInstanceID))
    return
  end
  local ModuleName = Item.ModuleName
  if nil == self.AlwaysTickItems[ModuleName] then
    self.AlwaysTickItems[ModuleName] = {}
  end
  self.AlwaysTickItems[ModuleName][InteractingInstanceID] = true
end

function s_InteractingObject_StateFlowSystem:UnregisterAlwaysTick(InteractingInstanceID)
  local Item = self.InterActingObjectStateMap[InteractingInstanceID]
  if nil == Item then
    for ModuleName, sub in pairs(self.AlwaysTickItems) do
      if sub[InteractingInstanceID] then
        sub[InteractingInstanceID] = nil
        if nil == next(sub) then
          self.AlwaysTickItems[ModuleName] = nil
        end
        break
      end
    end
    return
  end
  local ModuleName = Item.ModuleName
  local sub = self.AlwaysTickItems[ModuleName]
  if nil ~= sub then
    sub[InteractingInstanceID] = nil
    if nil == next(sub) then
      self.AlwaysTickItems[ModuleName] = nil
    end
  end
end

function s_InteractingObject_StateFlowSystem:CleanupAlwaysTick(InteractingInstanceID, ModuleName)
  if nil == ModuleName then
    return
  end
  local sub = self.AlwaysTickItems[ModuleName]
  if nil ~= sub then
    sub[InteractingInstanceID] = nil
    if nil == next(sub) then
      self.AlwaysTickItems[ModuleName] = nil
    end
  end
end

function s_InteractingObject_StateFlowSystem:GetStateFlowItem(InteractingInstanceID)
  return self.InterActingObjectStateMap[InteractingInstanceID]
end

function s_InteractingObject_StateFlowSystem:SetAlwaysTickInBattle(InteractingInstanceID, bEnable)
  if bEnable then
    local Item = self.InterActingObjectStateMap[InteractingInstanceID]
    if nil == Item then
      _SP.Logger.LogWarn("s_InteractingObject_StateFlowSystem:SetAlwaysTickInBattle Item is nil ID : %s", tostring(InteractingInstanceID))
      return
    end
    self.AlwaysTickInBattleItems[InteractingInstanceID] = true
    if self.InBattle then
      Item:SetBattleTickSuppressed(false)
    end
  else
    local Item = self.InterActingObjectStateMap[InteractingInstanceID]
    self.AlwaysTickInBattleItems[InteractingInstanceID] = nil
    if self.InBattle and nil ~= Item then
      Item:SetBattleTickSuppressed(true)
    end
  end
end

function s_InteractingObject_StateFlowSystem:SetAllBattleActorTick(bSuppressed)
  if self.ModuleInteractingObjects == nil then
    return
  end
  for _, Objects in pairs(self.ModuleInteractingObjects) do
    for InstanceID, Item in pairs(Objects) do
      if not self.AlwaysTickInBattleItems[InstanceID] then
        Item:SetBattleTickSuppressed(bSuppressed)
      end
    end
  end
end

function s_InteractingObject_StateFlowSystem:DestroyAndReturnToPool(InteractingInstanceID)
  local item = self.InterActingObjectStateMap[InteractingInstanceID]
  if nil == item then
    return
  end
  self.Delegate_InteractingObjectPreDestroy:Broadcast(InteractingInstanceID)
  self:CleanupAlwaysTick(InteractingInstanceID, item.ModuleName)
  self.AlwaysTickInBattleItems[InteractingInstanceID] = nil
  self:MarkPendingBucketRemoval(InteractingInstanceID)
  self.EveryFrameTickItems[InteractingInstanceID] = nil
  self:ReturnStateFlowItemToPool(item)
  self.InterActingObjectStateMap[InteractingInstanceID] = nil
  for k, v in pairs(self.ModuleInteractingObjects) do
    v[InteractingInstanceID] = nil
  end
end

function s_InteractingObject_StateFlowSystem:OnInteractingObjectDestroyed(InteractingObjectID)
  if self.InterActingObjectStateMap[InteractingObjectID] == nil then
    return
  end
  self:DestroyAndReturnToPool(InteractingObjectID)
end

function s_InteractingObject_StateFlowSystem:GetInteractingObjectActor(InteractingObjectID)
  if self.InterActingObjectStateMap[InteractingObjectID] ~= nil then
    return self.InterActingObjectStateMap[InteractingObjectID]:GetInteractingObjectActor()
  end
end

function s_InteractingObject_StateFlowSystem:GetInteractingObjectConditionProperty(InteractingObjectInstanceID, ConditionType, PropertyName)
  if self.InterActingObjectStateMap[InteractingObjectInstanceID] ~= nil then
    return self.InterActingObjectStateMap[InteractingObjectInstanceID]:GetInteractingObjectConditionProperty(ConditionType, PropertyName)
  end
end

function s_InteractingObject_StateFlowSystem:SetInteractingObjectParamValue(InteractingInstanceID, InValue)
  if self.InterActingObjectStateMap[InteractingInstanceID] ~= nil then
    return self.InterActingObjectStateMap[InteractingInstanceID]:SetParamValue(InValue)
  end
end

function s_InteractingObject_StateFlowSystem:GetInteractingObjectTransform(InteractingObjectID)
  if self.InterActingObjectStateMap[InteractingObjectID] ~= nil then
    return self.InterActingObjectStateMap[InteractingObjectID]:GetInteractingObjectTransform()
  else
    _SP.Logger.LogWarn("s_InteractingObject_StateFlowSystem:OnInteractingObjectFocusIn InteractingObjectID is invaild : " .. tostring(InteractingObjectID))
  end
end

function s_InteractingObject_StateFlowSystem:GetCurrentCameraTransform(InteractingInstanceObjectID)
  if self.InterActingObjectStateMap[InteractingInstanceObjectID] ~= nil then
    return self.InterActingObjectStateMap[InteractingInstanceObjectID]:GetCurrentCameraTransform()
  else
    _SP.Logger.LogWarn("s_InteractingObject_StateFlowSystem:GetCurrentCameraTransform InteractingObjectID is invaild : " .. tostring(InteractingInstanceObjectID))
    return false, nil
  end
end

function s_InteractingObject_StateFlowSystem:GetInteractingObjectAngleToPlayerFront(InteractingObjectID)
  if self.InterActingObjectStateMap[InteractingObjectID] ~= nil then
    return self.InterActingObjectStateMap[InteractingObjectID]:GetAngleToPlayerFront()
  else
    _SP.Logger.LogWarn("s_InteractingObject_StateFlowSystem:OnInteractingObjectFocusIn InteractingObjectID is invaild : " .. tostring(InteractingObjectID))
  end
end

function s_InteractingObject_StateFlowSystem:GetInteractingObjectAngleToPlayer(InteractingObjectID)
  if self.InterActingObjectStateMap[InteractingObjectID] ~= nil then
    return self.InterActingObjectStateMap[InteractingObjectID]:GetAngleToPlayer()
  else
    _SP.Logger.LogWarn("s_InteractingObject_StateFlowSystem:OnInteractingObjectFocusIn InteractingObjectID is invaild : " .. tostring(InteractingObjectID))
  end
end

function s_InteractingObject_StateFlowSystem:SetNeedTickDistanceToPlayer(InteractingObjectID, bNeedTickDistanceToPlayer)
  if self.InterActingObjectStateMap[InteractingObjectID] ~= nil then
    return self.InterActingObjectStateMap[InteractingObjectID]:SetNeedTickDistanceToPlayer(bNeedTickDistanceToPlayer)
  else
    _SP.Logger.LogWarn("s_InteractingObject_StateFlowSystem:SetNeedTickDistanceToPlayer InteractingObjectID is invaild : " .. tostring(InteractingObjectID))
  end
end

function s_InteractingObject_StateFlowSystem:GetInteractingObjectHeight(InteractingObjectID)
  if self.InterActingObjectStateMap[InteractingObjectID] ~= nil and self.InterActingObjectStateMap[InteractingObjectID].InteractingObjectActor then
    if self.InterActingObjectStateMap[InteractingObjectID].InteractingObjectActor:IsA(UE.AInteractingPlotActor.StaticClass()) then
      return self.InterActingObjectStateMap[InteractingObjectID].InteractingObjectActor:GetPlotHeight()
    else
      return 180
    end
  else
    _SP.Logger.LogWarn("s_InteractingObject_StateFlowSystem:OnInteractingObjectFocusIn InteractingObjectID is invaild : " .. tostring(InteractingObjectID))
  end
end

function s_InteractingObject_StateFlowSystem:SetSurveyDistance(Distance)
  if Distance > self.SurveyDistance then
    self.SurveyDistance = Distance
  end
end

function s_InteractingObject_StateFlowSystem:SetFocusDistance(Distance)
  if Distance > self.FocusDistance then
    self.FocusDistance = Distance
  end
end

function s_InteractingObject_StateFlowSystem:ShowAllInteractingDebug(InShowDebug)
end

function s_InteractingObject_StateFlowSystem:CloseAsyncTraceDuringHolding(InShowDebug)
end

function s_InteractingObject_StateFlowSystem:ShowInteractingDebugByTypeID(TypeID)
end

function s_InteractingObject_StateFlowSystem:ShowInteractingDebugByConditionType(ConditionType)
end

function s_InteractingObject_StateFlowSystem:InitializeStateFlowLoaderPool()
  local ClassPath = "Module/MainModule_BigWorld/SM_BW_InteractingObject/ModuleSystem/It_BW_InteractingObject_StateFlowLoader"
  self.StateFlowLoaderPool = {}
  for i = 1, self.StateFlowLoaderPoolSize do
    local handle = _SP.MakeClass(ClassPath).New()
    table.insert(self.StateFlowLoaderPool, handle)
  end
end

function s_InteractingObject_StateFlowSystem:GetStateFlowLoaderFromPool()
  if #self.StateFlowLoaderPool > 0 then
    return table.remove(self.StateFlowLoaderPool)
  else
    return _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_InteractingObject/ModuleSystem/It_BW_InteractingObject_StateFlowLoader").New()
  end
end

function s_InteractingObject_StateFlowSystem:ReturnStateFlowLoaderToPool(Loader)
  table.insert(self.StateFlowLoaderPool, Loader)
end

function s_InteractingObject_StateFlowSystem:InitializeStateFlowItemPool()
  local ClassPath = "Module/MainModule_BigWorld/SM_BW_InteractingObject/ModuleSystem/lt_BW_InteractingObject_StateFlowItem"
  self.StateFlowItemPool = {}
  for i = 1, self.StateFlowItemPoolSize do
    local handle = _SP.MakeClass(ClassPath).New()
    table.insert(self.StateFlowItemPool, handle)
  end
end

function s_InteractingObject_StateFlowSystem:GetStateFlowItemFromPool()
  local item
  if #self.StateFlowItemPool > 0 then
    item = table.remove(self.StateFlowItemPool)
  else
    item = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_InteractingObject/ModuleSystem/lt_BW_InteractingObject_StateFlowItem").New()
  end
  item.bReturnedToPool = false
  return item
end

function s_InteractingObject_StateFlowSystem:ReturnStateFlowItemToPool(item)
  if item.bReturnedToPool == true then
    _SP.Logger.Log("s_InteractingObject_StateFlowSystem:ReturnStateFlowItemToPool item already in pool, InstanceID : %s", tostring(item.InteractingInstanceID))
    return
  end
  item:OnUnInitialize()
  item.bReturnedToPool = true
  table.insert(self.StateFlowItemPool, item)
end

function s_InteractingObject_StateFlowSystem:SetRemovePhysicsLimit(removeLimit)
end

function s_InteractingObject_StateFlowSystem:DebugPhysicsOccupy()
end

function s_InteractingObject_StateFlowSystem:GetInteractingObjectCurrentStateFlow(InteractingObjectID)
  if self.InterActingObjectStateMap[InteractingObjectID] ~= nil then
    return self.InterActingObjectStateMap[InteractingObjectID]:GetInteractingObjectCurrentStateFlow()
  else
    _SP.Logger.LogWarn("s_InteractingObject_StateFlowSystem:GetInteractingObjectCurrentStateFlow InteractingObjectID is invaild : " .. tostring(InteractingObjectID))
  end
end

function s_InteractingObject_StateFlowSystem:InitializeCameraAngleLimitGameEffect()
  local InteractingObjectManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UInteractingObjectManager.StaticClass())
  if nil == InteractingObjectManager then
    _SP.Logger.LogWarn("s_InteractingObject_StateFlowSystem:InitializeCameraAngleLimitGameEffect InteractingObjectManager is nil")
    return
  end
  local ConstConfigTableID = _SP.DataManager.DBConfig.TableType.C_InteractingObjectConstConfig
  local CameraAngleLimitGEID = tonumber(_SP.DataManager:GetTablePairValue(ConstConfigTableID, "CameraAngleLimitGEID"))
  _SP.Logger.LogWithGFrameNumber("s_InteractingObject_StateFlowSystem:InitializeCameraAngleLimitGameEffect CameraAngleLimitGEID:%s", tostring(CameraAngleLimitGEID))
  InteractingObjectManager:SetCameraAngleLimitGEID(CameraAngleLimitGEID)
end

function s_InteractingObject_StateFlowSystem:InitPlatform()
  local ScalePlatform = _SP.DynamicScaleSystem:GetScalePlatform()
  local ScaleLevel = _SP.DynamicScaleSystem:GetCurrentScaleLevel()
  local LevelConfig
  local PlatformConfig = SubModuleConfig.DynamicScaleConfig[ScalePlatform]
  if nil ~= PlatformConfig then
    LevelConfig = PlatformConfig[ScaleLevel]
    if nil == LevelConfig then
      _SP.Logger.LogWarn(string.format("s_InteractingObject_StateFlowSystem Not found %d scale platform config, Use default config", ScaleLevel))
    end
  else
    _SP.Logger.LogWarn(string.format("s_InteractingObject_StateFlowSystem Not found %d scale platform config, Use default config ", ScalePlatform))
  end
  local bucketSize = 50
  if nil ~= LevelConfig then
    bucketSize = LevelConfig.BucketSize
  end
  _SP.Logger.Log(string.format("s_InteractingObject_StateFlowSystem GetPlatformParam %s %s bucketSize:%d", ScaleLevel, ScalePlatform, bucketSize))
  self.MaxTickPerFrame = bucketSize
  self.BucketCapacity = bucketSize
  local SignificanceLevelPlatformData = SubModuleConfig.DynamicSignificanceLevelConfig[ScalePlatform]
  local SignificanceLevelDataTable = SignificanceLevelPlatformData and SignificanceLevelPlatformData[ScaleLevel]
  local InteractingObjectManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UInteractingObjectManager.StaticClass())
  local SignificanceSystem = InteractingObjectManager and InteractingObjectManager:GetSignificanceManager()
  if SignificanceLevelDataTable and SignificanceSystem then
    local SignificanceLevelArray = UE.TArray(UE.FSPInteractingObjectSignificanceLevelDetail)
    for _, SignificanceLevelData in ipairs(SignificanceLevelDataTable) do
      local SignificanceLevelDetail = UE.FSPInteractingObjectSignificanceLevelDetail()
      SignificanceLevelDetail.SignificanceScale = SignificanceLevelData.SignificanceScale
      SignificanceLevelDetail.TickInterval = SignificanceLevelData.TickInterval
      SignificanceLevelArray:Add(SignificanceLevelDetail)
    end
    SignificanceSystem:SetSignificanceLevelData(SignificanceLevelArray)
  end
end

function s_InteractingObject_StateFlowSystem:AssignItemToBucket(item)
  local ModuleName = item.ModuleName
  local InstanceID = item.InteractingInstanceID
  if nil == InstanceID or nil == ModuleName then
    return
  end
  if self.EveryFrameTickModules[ModuleName] then
    return
  end
  if self.ItemBucketMapping[InstanceID] then
    return
  end
  if nil == self.FrameSplitBuckets[ModuleName] then
    self.FrameSplitBuckets[ModuleName] = {
      {}
    }
    self.FrameSplitBucketIndex[ModuleName] = 1
    local listIdx = #self.FrameSplitModuleList + 1
    self.FrameSplitModuleList[listIdx] = ModuleName
    self.FrameSplitModuleSet[ModuleName] = listIdx
  end
  local buckets = self.FrameSplitBuckets[ModuleName]
  local targetBucketIdx = #buckets
  local bucket = buckets[targetBucketIdx]
  if #bucket >= self.BucketCapacity then
    targetBucketIdx = targetBucketIdx + 1
    buckets[targetBucketIdx] = {}
    bucket = buckets[targetBucketIdx]
  end
  local pos = #bucket + 1
  bucket[pos] = item
  self.ItemBucketMapping[InstanceID] = {
    moduleName = ModuleName,
    bucketIdx = targetBucketIdx,
    posInBucket = pos
  }
end

function s_InteractingObject_StateFlowSystem:RemoveItemFromBucket(InstanceID)
  local mapping = self.ItemBucketMapping[InstanceID]
  if nil == mapping then
    return
  end
  local buckets = self.FrameSplitBuckets[mapping.moduleName]
  if nil == buckets then
    self.ItemBucketMapping[InstanceID] = nil
    return
  end
  local bucket = buckets[mapping.bucketIdx]
  if nil == bucket then
    self.ItemBucketMapping[InstanceID] = nil
    return
  end
  local bucketLen = #bucket
  local pos = mapping.posInBucket
  if pos < 1 or bucketLen < pos or nil == bucket[pos] or bucket[pos].InteractingInstanceID ~= InstanceID then
    pos = nil
    for i = 1, bucketLen do
      if bucket[i] and bucket[i].InteractingInstanceID == InstanceID then
        pos = i
        break
      end
    end
  end
  if nil == pos then
    self.ItemBucketMapping[InstanceID] = nil
    return
  end
  table.remove(bucket, pos)
  for i = pos, #bucket do
    local shiftedItem = bucket[i]
    if shiftedItem and shiftedItem.InteractingInstanceID then
      local shiftedMapping = self.ItemBucketMapping[shiftedItem.InteractingInstanceID]
      if shiftedMapping then
        shiftedMapping.posInBucket = i
      end
    end
  end
  self.ItemBucketMapping[InstanceID] = nil
end

function s_InteractingObject_StateFlowSystem:MarkPendingBucketRemoval(InstanceID)
  if self.ItemBucketMapping[InstanceID] == nil then
    return
  end
  self.PendingBucketRemovalCount = self.PendingBucketRemovalCount + 1
  self.PendingBucketRemovals[self.PendingBucketRemovalCount] = InstanceID
end

function s_InteractingObject_StateFlowSystem:CancelPendingBucketRemoval(InstanceID)
  for i = 1, self.PendingBucketRemovalCount do
    if self.PendingBucketRemovals[i] == InstanceID then
      self.PendingBucketRemovals[i] = self.PendingBucketRemovals[self.PendingBucketRemovalCount]
      self.PendingBucketRemovals[self.PendingBucketRemovalCount] = nil
      self.PendingBucketRemovalCount = self.PendingBucketRemovalCount - 1
      return
    end
  end
end

function s_InteractingObject_StateFlowSystem:FlushPendingBucketRemovals()
  for i = 1, self.PendingBucketRemovalCount do
    self:RemoveItemFromBucket(self.PendingBucketRemovals[i])
    self.PendingBucketRemovals[i] = nil
  end
  self.PendingBucketRemovalCount = 0
end

function s_InteractingObject_StateFlowSystem:AdvanceBucketIndex(moduleName)
  local buckets = self.FrameSplitBuckets[moduleName]
  if nil == buckets then
    return
  end
  local total = #buckets
  if 0 == total then
    return
  end
  local cur = self.FrameSplitBucketIndex[moduleName]
  self.FrameSplitBucketIndex[moduleName] = cur % total + 1
end

function s_InteractingObject_StateFlowSystem:SetItemEveryFrameTick(InstanceID, bEnable)
  if bEnable then
    if not self.EveryFrameTickItems[InstanceID] then
      self.EveryFrameTickItems[InstanceID] = true
    end
  elseif self.EveryFrameTickItems[InstanceID] then
    self.EveryFrameTickItems[InstanceID] = nil
  end
end

function s_InteractingObject_StateFlowSystem:SetDisablePlotActorTickByModule(ModuleName)
  if self.ModuleInteractingObjects == nil or nil == self.ModulePlotActorTickDisable then
    return
  end
  self.ModulePlotActorTickDisable[ModuleName] = true
  local InteractingObjects = self.ModuleInteractingObjects[ModuleName]
  if nil == InteractingObjects then
    return
  end
  for _, Item in pairs(InteractingObjects) do
    Item:SetDisablePlotActorTick()
  end
end

function s_InteractingObject_StateFlowSystem:SetRevertPlotActorTickByModule(ModuleName)
  if self.ModuleInteractingObjects == nil or nil == self.ModulePlotActorTickDisable then
    return
  end
  self.ModulePlotActorTickDisable[ModuleName] = nil
  local InteractingObjects = self.ModuleInteractingObjects[ModuleName]
  if nil == InteractingObjects then
    return
  end
  for _, Item in pairs(InteractingObjects) do
    Item:SetRevertPlotActorTick()
  end
end

function s_InteractingObject_StateFlowSystem:OnBattleStarted(BattleType)
  _SP.Logger.LogWithGFrameNumber("s_InteractingObject_StateFlowSystem:OnBattleStarted")
  self.InBattle = true
  for k, v in pairs(SubModuleConfig.StopTickInBattleModules) do
    self.DeActiveModule[k] = v
    self:SetDisablePlotActorTickByModule(k)
  end
  self:SetAllBattleActorTick(true)
end

function s_InteractingObject_StateFlowSystem:OnBattleFinished(BattleType, BattleResult)
  _SP.Logger.LogWithGFrameNumber("s_InteractingObject_StateFlowSystem:OnBattleFinished")
  self.InBattle = false
  for k, v in pairs(SubModuleConfig.StopTickInBattleModules) do
    self.DeActiveModule[k] = nil
    self:SetRevertPlotActorTickByModule(k)
  end
  self:SetAllBattleActorTick(false)
end

return s_InteractingObject_StateFlowSystem
