local InteractingObjectResetReason = UE.EInteractingObjectResetReason
local PuzzleConfig = require("Module/CommonSubModule/SubModule_Puzzle/SMC_Common_Puzzle")
local PuzzleObjectBase = require("Module/CommonSubModule/SubModule_Puzzle/PuzzleInstance/lt_PuzzleObjectBase")
local PuzzleInteractingObject = require("Module/CommonSubModule/SubModule_Puzzle/PuzzleInstance/lt_PuzzleInteractingObject")
local PuzzleChildInstance = require("Module/CommonSubModule/SubModule_Puzzle/PuzzleInstance/lt_PuzzleChildInstance")
local VisibilitySource = PuzzleConfig.VisibilitySource
local ActivationResult = PuzzleConfig.ActivationResult
local ConstructResult = PuzzleConfig.PuzzleConstructResult
local Phase = PuzzleObjectBase.PuzzleObjectPhase
local lt_Common_Puzzle_Instance = {}
lt_Common_Puzzle_Instance.AssetPath = "/Game/LogicRes/DevelopGame/Puzzles/DA_Puzzle_%d.DA_Puzzle_%d"

function lt_Common_Puzzle_Instance:OnConstruct()
  self.ParentSubModule = _SP.ModuleManager:GetSubModule("PuzzleModule")
  self.PuzzleManager = self.ParentSubModule.SubSystems.PuzzleManager
  self.PuzzleInitStateType = self.ParentSubModule.SubModuleConfig.PuzzleInitStateType
end

function lt_Common_Puzzle_Instance:SetPuzzleState(NewState)
  local PuzzleStateType = self.ParentSubModule.SubModuleConfig.PuzzleStateType
  if type(NewState) ~= "number" or NewState < PuzzleStateType.None or NewState >= PuzzleStateType.MAX then
    _SP.Logger.LogError("[Puzzle] lt_Common_Puzzle_Instance:SetPuzzleState, invalid state, PuzzleID=%s, State=%s", tostring(self.PuzzleID), tostring(NewState))
    return false
  end
  local LastState = self.PuzzleState
  if LastState == NewState then
    return false
  end
  self.PuzzleState = NewState
  return true
end

function lt_Common_Puzzle_Instance:Initialize(PuzzleID, InPuzzleInitState, InSpawnType, InitOptions)
  local PuzzleStateType = self.ParentSubModule.SubModuleConfig.PuzzleStateType
  self.SerialNumber = (self.SerialNumber or 0) + 1
  self.bRealDestroy = false
  self.PendingUninitializeObjects = nil
  self.PendingUninitializeCursor = nil
  self.PuzzleID = PuzzleID
  self.InstanceUID = InitOptions.InstanceUID
  self.ChildObject = InitOptions.ChildObject
  self.NestedDepth = InitOptions.NestedDepth or 0
  self.GameplayState = 0
  self:SetPuzzleState(PuzzleStateType.Init)
  self.OnPuzzleObjectsReady = _SP.DeclarationUtil.LuaDelegate()
  self.DataReadyDelegate = InitOptions.DataReadyDelegate
  self.FinishDelegate = InitOptions.FinishDelegate
  self.bFinishResult = nil
  self.RuleList = {}
  self.ConditionList = {}
  self.ActionList = {}
  self.PuzzleObjects = {}
  self.FirstPuzzleObject = nil
  self.LevelSequencesList = {}
  self.bValid = false
  self.PauseReasons = 0
  self.ObjectsPauseReason = 0
  self.bInitRules = false
  self.CountDownTimer = nil
  self.PuzzleHandle = nil
  self.DisableReasons = nil
  self.ValidRange = nil
  self.LimitTime = 0
  self.bBoundWithPOIBox = false
  self.PlayedCheckType = UE.EPuzzlePlayedCheckType.PlayWithPlayer
  self.PuzzleInstanceRotationUE = InitOptions.RotationUE
  self.PuzzleInstanceInvRotationUE = InitOptions.InvRotationUE
  self.PuzzleInstanceLocationUE = InitOptions.LocationUE
  self.FirstPuzzleObjectLocation = nil
  self.bPuzzleObjectsReady = false
  self.bConstructionAborted = false
  self.FinishContext = nil
  self.bPuzzleObjectsFinished = false
  self.CacheShowState = nil
  self.bFinishDeferredWithResult = nil
  self.bFinishingTasksCompleted = nil
  self.HideReasons = 0
  self.bInheritedHidden = false
  self.bRequestedToActivate = InitOptions.bRequestedToActivate == true
  self.PuzzleInitState = InPuzzleInitState
  self.SpawnType = InSpawnType
  self.bPlayWithPlayer = false
  self.PlayStartTime = 0
  self.LastPlayDuration = 0
  self.bLastLayer = true
  _SP.Logger.LogFormat("[Puzzle] lt_Common_Puzzle_Instance:Initialize, instance initialized, PuzzleID=%s, InstanceUID=%s, SpawnType=%s, InitState=%s, SerialNumber=%s", tostring(self.PuzzleID), tostring(self.InstanceUID), tostring(self.SpawnType), tostring(self.PuzzleInitState), tostring(self.SerialNumber))
  return true
end

function lt_Common_Puzzle_Instance:Uninitialize()
  if self.PendingUninitializeObjects ~= nil then
    while self:UninitializeNextObject() do
    end
    self:UninitializeTail()
    return
  end
  _SP.Logger.LogFormat("[Puzzle] lt_Common_Puzzle_Instance:Uninitialize, instance uninitializing, PuzzleID=%s, InstanceUID=%s, State=%s, SerialNumber=%s", tostring(self.PuzzleID), tostring(self.InstanceUID), tostring(self.PuzzleState), tostring(self.SerialNumber))
  self.bRealDestroy = true
  self.bConstructionAborted = true
  self.bRequestedToActivate = false
  self.FinishContext = nil
  if nil ~= self.FinishDelegate then
    self.FinishDelegate:UnBind()
    self.FinishDelegate = nil
  end
  self.PuzzleManager:StopPuzzleRuntime(self)
  if nil ~= self.PuzzleObjects then
    for _, PuzzleObject in pairs(self.PuzzleObjects) do
      PuzzleObject:Uninitialize()
    end
  end
  self.FinishContext = nil
  self.RuleList = nil
  if nil ~= self.ConditionList then
    for _, Condition in pairs(self.ConditionList) do
      Condition:OnDestroy()
    end
  end
  self.ConditionList = nil
  if nil ~= self.ActionList then
    for _, Action in pairs(self.ActionList) do
      Action:OnDestroy()
    end
  end
  self.ActionList = nil
  if nil ~= self.PuzzleHandle then
    self.PuzzleManager:DestroyNativePuzzleInstance(self)
  end
  self.PuzzleHandle = nil
  self.PuzzleObjects = nil
  self.FirstPuzzleObject = nil
  self.ValidRange = nil
  self.LevelSequencesList = nil
  self.OnPuzzleObjectsReady = nil
  if nil ~= self.DataReadyDelegate then
    self.DataReadyDelegate:UnBind()
  end
  self.DataReadyDelegate = nil
  self.InstanceUID = nil
  self.ChildObject = nil
  self.NestedDepth = nil
  self.GameplayState = nil
  self.PuzzleID = nil
end

function lt_Common_Puzzle_Instance:UninitializeDetached()
  if self.bRealDestroy then
    return
  end
  self.bRealDestroy = true
  self.bConstructionAborted = true
  self.bRequestedToActivate = false
  self.FinishContext = nil
  if nil ~= self.FinishDelegate then
    self.FinishDelegate:UnBind()
    self.FinishDelegate = nil
  end
  self.PuzzleManager:StopPuzzleRuntime(self)
  local ObjectOrder = {}
  if nil ~= self.PuzzleObjects then
    for _, PuzzleObject in pairs(self.PuzzleObjects) do
      ObjectOrder[#ObjectOrder + 1] = PuzzleObject
    end
  end
  self.PendingUninitializeObjects = ObjectOrder
  self.PendingUninitializeCursor = 1
  self.RuleList = nil
  if nil ~= self.ConditionList then
    for _, Condition in pairs(self.ConditionList) do
      Condition:OnDestroy()
    end
  end
  self.ConditionList = nil
  if nil ~= self.ActionList then
    for _, Action in pairs(self.ActionList) do
      Action:OnDestroy()
    end
  end
  self.ActionList = nil
end

function lt_Common_Puzzle_Instance:UninitializeNextObject()
  local ObjectOrder = self.PendingUninitializeObjects
  if nil == ObjectOrder then
    return false
  end
  local Cursor = self.PendingUninitializeCursor or 1
  if Cursor > #ObjectOrder then
    return false
  end
  local PuzzleObject = ObjectOrder[Cursor]
  self.PendingUninitializeCursor = Cursor + 1
  if nil ~= PuzzleObject then
    PuzzleObject:Uninitialize()
  end
  return self.PendingUninitializeCursor <= #ObjectOrder
end

function lt_Common_Puzzle_Instance:GetPendingUninitializeObjectCount()
  local ObjectOrder = self.PendingUninitializeObjects
  if nil == ObjectOrder then
    return 0
  end
  local Remaining = #ObjectOrder - ((self.PendingUninitializeCursor or 1) - 1)
  if Remaining < 0 then
    return 0
  end
  return Remaining
end

function lt_Common_Puzzle_Instance:UninitializeTail()
  self.PendingUninitializeObjects = nil
  self.PendingUninitializeCursor = nil
  self.PuzzleHandle = nil
  self.PuzzleObjects = nil
  self.FirstPuzzleObject = nil
  self.ValidRange = nil
  self.LevelSequencesList = nil
  self.OnPuzzleObjectsReady = nil
  if nil ~= self.DataReadyDelegate then
    self.DataReadyDelegate:UnBind()
  end
  self.DataReadyDelegate = nil
  self.InstanceUID = nil
  self.ChildObject = nil
  self.NestedDepth = nil
  self.GameplayState = nil
  self.PuzzleID = nil
end

function lt_Common_Puzzle_Instance:GetPuzzleContainer()
  return self.PuzzleManager:GetPuzzleInstanceContainer(self)
end

function lt_Common_Puzzle_Instance:FinishPuzzleInstanceConstruct(PuzzleAsset)
  if self.bRealDestroy == true then
    _SP.Logger.LogFormat("[Puzzle] lt_Common_Puzzle_Instance:TryFinishConstruct, instance is destroyed, PuzzleID=%d", self.PuzzleID)
    return ConstructResult.Failed
  end
  if nil == PuzzleAsset then
    return ConstructResult.Failed
  end
  if self.SpawnType == PuzzleConfig.ESpawnType.Static then
    local bContinueSpawn = true
    if self.PuzzleInitState == self.PuzzleInitStateType.Finish and self:IsRootInstance() then
      bContinueSpawn = false
      local PuzzleObjectDataArray = PuzzleAsset.PuzzleObjects
      for ObjectIndex = 1, PuzzleObjectDataArray:Length() do
        local PuzzleObjectData = PuzzleObjectDataArray:GetRef(ObjectIndex)
        if PuzzleObjectData.bPermanentExist then
          bContinueSpawn = true
          break
        end
      end
    end
    if not bContinueSpawn then
      _SP.Logger.LogFormat("[Puzzle] lt_Common_Puzzle_Instance:FinishConstruct, skip finished static root, PuzzleID=%d", self.PuzzleID)
      return ConstructResult.Skip
    end
  end
  self:SetPuzzleState(self.ParentSubModule.SubModuleConfig.PuzzleStateType.DataReady)
  if self:IsRootInstance() then
    local PuzzleRotation = PuzzleAsset.Rotation
    self.PuzzleInstanceRotationUE = UE.FRotator(PuzzleRotation.Pitch, PuzzleRotation.Yaw, PuzzleRotation.Roll)
    local PuzzleLocation = PuzzleAsset.Location
    self.PuzzleInstanceLocationUE = UE.FVector(PuzzleLocation.X, PuzzleLocation.Y, PuzzleLocation.Z)
  end
  self.PuzzleInstanceInvRotationUE = self.PuzzleInstanceRotationUE * -1
  self.DisableReasons = PuzzleAsset.DisableReasons
  self.bBoundWithPOIBox = PuzzleAsset.bBoundWithPOIBox
  self.PlayedCheckType = PuzzleAsset.PlayedCheckType
  self.ValidRange = {
    min = _SP.TypeConversion.toLuaVector(PuzzleAsset.ValidRange.Min),
    max = _SP.TypeConversion.toLuaVector(PuzzleAsset.ValidRange.Max)
  }
  self.LimitTime = PuzzleAsset.LimitTime
  self.bValid = true
  if not self:BuildPuzzleObjects(PuzzleAsset) then
    _SP.Logger.LogError("[Puzzle] lt_Common_Puzzle_Instance:FinishConstruct, BuildPuzzleObjects failed, PuzzleID=%s", tostring(self.PuzzleID))
    return ConstructResult.Failed
  end
  local FirstPuzzleObject = self.FirstPuzzleObject
  if nil ~= FirstPuzzleObject then
    local FirstTransform = FirstPuzzleObject:GetInitialTransform()
    if nil ~= FirstTransform then
      local PuzzleObjectLocation = FirstTransform.Translation
      self.FirstPuzzleObjectLocation = _SP.BaseType.FVector:new(PuzzleObjectLocation.X, PuzzleObjectLocation.Y, PuzzleObjectLocation.Z)
    end
  end
  return ConstructResult.Success
end

function lt_Common_Puzzle_Instance:GetInstanceRotator()
  local InstanceRotationLua = _SP.TypeConversion.toLuaRotator(self.PuzzleInstanceRotationUE)
  return InstanceRotationLua
end

function lt_Common_Puzzle_Instance:GetInstanceLocation()
  local InstanceLocationLua = _SP.TypeConversion.toLuaVector(self.PuzzleInstanceLocationUE)
  return InstanceLocationLua
end

function lt_Common_Puzzle_Instance:IsRootInstance()
  return self.ChildObject == nil
end

function lt_Common_Puzzle_Instance:IsChildInstance()
  return not self:IsRootInstance()
end

function lt_Common_Puzzle_Instance:IsLastLayerInstance()
  return self.bLastLayer and self:IsChildInstance()
end

function lt_Common_Puzzle_Instance:GetParentPuzzle(bIsTopParent)
  local ParentInstance = self
  while ParentInstance:IsChildInstance() do
    ParentInstance = ParentInstance.ChildObject.Owner
    if not bIsTopParent then
      break
    end
  end
  return ParentInstance
end

function lt_Common_Puzzle_Instance:GetInstanceTransform()
  return _SP.TypeConversion.NewTransformX(self.PuzzleInstanceLocationUE, self.PuzzleInstanceRotationUE)
end

function lt_Common_Puzzle_Instance:SetInstanceTransform(Location, Rotation)
  self.PuzzleInstanceLocationUE = Location
  self.PuzzleInstanceRotationUE = Rotation
  self.PuzzleInstanceInvRotationUE = Rotation * -1
end

function lt_Common_Puzzle_Instance:ShouldBuildPuzzleObject(PuzzleObjectData)
  if nil == PuzzleObjectData then
    return false
  end
  if self.SpawnType == PuzzleConfig.ESpawnType.Static and self.PuzzleInitState == self.PuzzleInitStateType.Finish and PuzzleObjectData.bPermanentExist ~= true then
    return false
  end
  return true
end

function lt_Common_Puzzle_Instance:CreatePuzzleObject(PuzzleObjectData, Index)
  if nil == PuzzleObjectData then
    return nil
  end
  local ObjectType = PuzzleObjectData.Type
  local ConstructorClass
  if 0 == ObjectType or ObjectType == UE.ESPPuzzleObjectType.InteractingObject then
    ConstructorClass = PuzzleInteractingObject
  elseif 1 == ObjectType or ObjectType == UE.ESPPuzzleObjectType.PuzzleObject then
    ConstructorClass = PuzzleChildInstance
  else
    _SP.Logger.LogError("[Puzzle] lt_Common_Puzzle_Instance:CreatePuzzleObject, invalid object type, PuzzleID=%s, ObjectID=%s, Type=%s", tostring(self.PuzzleID), tostring(PuzzleObjectData.PuzzleObjectID), tostring(ObjectType))
    return nil
  end
  local Constructor = _SP.LuaClass_CustomConstruct(ConstructorClass, "OnConstruct_Base")
  return Constructor.New(self, self.SerialNumber, Index, PuzzleObjectData.PuzzleObjectID, PuzzleObjectData)
end

function lt_Common_Puzzle_Instance:BuildPuzzleObjects(PuzzleAsset)
  PuzzleAsset = PuzzleAsset or self:GetPuzzleContainer()
  if nil == PuzzleAsset or nil == PuzzleAsset.PuzzleObjects then
    return false
  end
  self.PuzzleObjects = {}
  self.FirstPuzzleObject = nil
  local ObjectDataArray = PuzzleAsset.PuzzleObjects
  for Index = 1, ObjectDataArray:Length() do
    local ObjectData = ObjectDataArray:GetRef(Index)
    if self:ShouldBuildPuzzleObject(ObjectData) then
      local PuzzleObject = self:CreatePuzzleObject(ObjectData, Index)
      if nil == PuzzleObject then
        _SP.Logger.LogError("[Puzzle] BuildPuzzleObjects failed to construct object, PuzzleID=%s, Index=%s", tostring(self.PuzzleID), tostring(Index))
        return false
      end
      local ObjectID = PuzzleObject:GetObjectID()
      if nil == ObjectID then
        _SP.Logger.LogError("[Puzzle] BuildPuzzleObjects skipped object with nil ObjectID, PuzzleID=%s, Index=%s", tostring(self.PuzzleID), tostring(Index))
        return false
      elseif nil ~= self.PuzzleObjects[ObjectID] then
        _SP.Logger.LogError("[Puzzle] BuildPuzzleObjects duplicate ObjectID, PuzzleID=%s, ObjectID=%s", tostring(self.PuzzleID), tostring(ObjectID))
        return false
      else
        self.PuzzleObjects[ObjectID] = PuzzleObject
        if nil == self.FirstPuzzleObject then
          self.FirstPuzzleObject = PuzzleObject
        end
      end
    end
  end
  return true
end

function lt_Common_Puzzle_Instance:IsPuzzleObjectsReady()
  return self.bPuzzleObjectsReady == true and not self.bConstructionAborted and self:ArePuzzleObjectsReady()
end

function lt_Common_Puzzle_Instance:ArePuzzleObjectsReady()
  for _, PuzzleObject in pairs(self.PuzzleObjects) do
    if not PuzzleObject:IsReady() then
      return false
    end
  end
  return true
end

function lt_Common_Puzzle_Instance:GetPuzzleObject(PuzzleObjectID)
  return self.PuzzleObjects[PuzzleObjectID]
end

function lt_Common_Puzzle_Instance:GetPuzzleObjects()
  return self.PuzzleObjects
end

function lt_Common_Puzzle_Instance:GetPuzzleObjectState(PuzzleObjectID)
  local PuzzleObject = self:GetPuzzleObject(PuzzleObjectID)
  if nil == PuzzleObject then
    return nil
  end
  return PuzzleObject:GetState()
end

function lt_Common_Puzzle_Instance:GetPuzzleObjectTransform(PuzzleObjectID)
  local PuzzleObject = self:GetPuzzleObject(PuzzleObjectID)
  if nil == PuzzleObject then
    return nil
  end
  return PuzzleObject:GetTransform()
end

function lt_Common_Puzzle_Instance:GetPuzzleObjectHandle(PuzzleObjectID)
  local PuzzleObject = self:GetPuzzleObject(PuzzleObjectID)
  if nil == PuzzleObject then
    return nil
  end
  return PuzzleObject:GetHandle()
end

function lt_Common_Puzzle_Instance:OnPuzzleObjectStateChanged(ID, LastState, CurrentState, InPuzzleObjectID)
  local PuzzleObject = self.PuzzleObjects[InPuzzleObjectID]
  if nil == PuzzleObject then
    _SP.Logger.LogWarn(string.format("[Puzzle] lt_Common_Puzzle_Instance:OnPuzzleObjectStateChanged, PuzzleObject is invalid"))
    return
  end
  self.PuzzleManager:BroadcastPuzzleObjectStateChange(self.PuzzleID, InPuzzleObjectID, ID, LastState, CurrentState)
  local ConfigData = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_PuzzleSystemConfig)
  if nil == ConfigData then
    _SP.Logger.LogCfgError("C_PuzzleSystemConfig", nil, nil, "[Puzzle] lt_Common_Puzzle_Instance:OnPuzzleObjectStateChanged, C_PuzzleSystemConfig is nil")
    return
  end
  if CurrentState == tonumber(ConfigData.FadeOutEndState) then
    local ObjectTransformUE = self:GetPuzzleObjectOriginTransform(PuzzleObject)
    if ObjectTransformUE then
      PuzzleObject:Reset(ObjectTransformUE, true, InteractingObjectResetReason.ObjectOutOfBoundary)
    else
      _SP.Logger.LogError("[Puzzle] lt_Common_Puzzle_Instance:OnPuzzleObjectStateChanged, empty transform, puzzle id:%d, object index:%s", self.PuzzleID, tostring(PuzzleObject:GetIndex()))
    end
  elseif CurrentState == tonumber(ConfigData.FadeInEndState) then
  end
  if self:IsActive() then
    self.bPlayWithPlayer = true
  end
end

function lt_Common_Puzzle_Instance:CheckHasPlayed()
  return self.bPlayWithPlayer
end

function lt_Common_Puzzle_Instance:PuzzleObjectOutOfBoundary(InPuzzleObjectID)
  local PuzzleObject = self.PuzzleObjects[InPuzzleObjectID]
  if nil == PuzzleObject then
    _SP.Logger.LogWarn(string.format("[Puzzle] lt_Common_Puzzle_Instance:PuzzleActorFadeOut, PuzzleObject is invalid"))
    return
  end
  local ConfigData = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_PuzzleSystemConfig)
  if nil == ConfigData then
    _SP.Logger.LogCfgError("C_PuzzleSystemConfig", nil, nil, "[Puzzle] lt_Common_Puzzle_Instance:PuzzleObjectOutOfBoundary, C_PuzzleSystemConfig is nil")
    return
  end
  local ObjectTransformUE = self:GetPuzzleObjectOriginTransform(PuzzleObject)
  if ObjectTransformUE then
    _SP.Logger.Log(string.format("lt_Common_Puzzle_Instance:puzzle object out of boundary,reset,PuzzleObjectID:[%d]", InPuzzleObjectID))
    PuzzleObject:Reset(ObjectTransformUE, true, InteractingObjectResetReason.ObjectOutOfBoundary)
  end
end

function lt_Common_Puzzle_Instance:RegisterInteractingObject(PuzzleObject, InteractingObjectInstanceID)
  local ObjectID = PuzzleObject:GetObjectID()
  if nil == ObjectID then
    return false
  end
  return self.PuzzleManager:RegisterNativePuzzleObject(self, InteractingObjectInstanceID, ObjectID)
end

function lt_Common_Puzzle_Instance:SetAllPuzzleObjects()
  if self.PuzzleObjects == nil or self.bPuzzleObjectsReady then
    return
  end
  for _, PuzzleObject in pairs(self.PuzzleObjects) do
    PuzzleObject:SetVisibility(VisibilitySource.InstanceLocal, false)
    PuzzleObject:SetVisibility(VisibilitySource.Disable, 0 ~= self.HideReasons & PuzzleConfig.PuzzleHideReason.Disable)
    PuzzleObject:SetVisibility(VisibilitySource.Visibility, 0 ~= self.HideReasons & PuzzleConfig.PuzzleHideReason.Visibility)
    PuzzleObject:SetVisibility(VisibilitySource.Inherited, self.bInheritedHidden == true)
  end
  self:UpdateInteractingObjectCreateState()
end

function lt_Common_Puzzle_Instance:UpdateInteractingObjectCreateState()
  if self.bPuzzleObjectsReady then
    _SP.Logger.LogWarn("[Puzzle] duplicate PuzzleObjectsReady notification ignored, PuzzleID=%s", tostring(self.PuzzleID))
    return false
  end
  self.bPuzzleObjectsReady = true
  local ReadyState = self.ParentSubModule.SubModuleConfig.PuzzleStateType.PuzzleObjectsReady
  self:SetPuzzleState(ReadyState)
  local ReadyDelegate = self.OnPuzzleObjectsReady
  self.OnPuzzleObjectsReady = nil
  if nil ~= ReadyDelegate then
    ReadyDelegate:ExecuteIfBind(true)
    ReadyDelegate:UnBind()
  end
  if true == self.CacheShowState then
    self:ShowPuzzle()
  elseif self.CacheShowState == false then
    self:HidePuzzle()
  end
  self.CacheShowState = nil
  return true
end

function lt_Common_Puzzle_Instance:NotifyLoadFailed()
  local DataReadyDelegate = self.DataReadyDelegate
  if nil ~= DataReadyDelegate then
    self.DataReadyDelegate = nil
    DataReadyDelegate:ExecuteIfBind(false)
    DataReadyDelegate:UnBind()
    return
  end
  if nil ~= self.ChildObject and nil ~= self.OnPuzzleObjectsReady then
    local ReadyDelegate = self.OnPuzzleObjectsReady
    self.OnPuzzleObjectsReady = nil
    ReadyDelegate:ExecuteIfBind(false)
    ReadyDelegate:UnBind()
  end
end

function lt_Common_Puzzle_Instance:SetAllInteractingObjectActive()
  self:SyncPauseToObjects()
  local bAllActive = true
  for _, PuzzleObject in pairs(self.PuzzleObjects) do
    local bActive = PuzzleObject:Active()
    bAllActive = bActive and bAllActive
  end
  return bAllActive
end

function lt_Common_Puzzle_Instance:SetAllInteractingObjectDeActive()
  for _, PuzzleObject in pairs(self.PuzzleObjects) do
    PuzzleObject:DeActive()
  end
end

function lt_Common_Puzzle_Instance:SetPlayingSeqenceID(SeqID)
  table.insert(self.LevelSequencesList, SeqID)
end

function lt_Common_Puzzle_Instance:UpdatePuzzleDisable(InDisableFlag)
  InDisableFlag = InDisableFlag or 0
  if self.DisableReasons == nil or 0 == self.DisableReasons then
    return
  end
  local NeedDisable = 0 ~= self.DisableReasons & InDisableFlag
  self:SetHideByDisable(NeedDisable)
end

function lt_Common_Puzzle_Instance:SetHideByDisable(bHide)
  local Bit = self.ParentSubModule.SubModuleConfig.PuzzleHideReason.Disable
  local HideReasonsCache = self.HideReasons
  if bHide then
    self.HideReasons = self.HideReasons | Bit
  else
    self.HideReasons = self.HideReasons & ~Bit
  end
  for _, PuzzleObject in pairs(self.PuzzleObjects) do
    PuzzleObject:SetVisibility(VisibilitySource.Disable, bHide)
  end
  if HideReasonsCache ~= self.HideReasons then
    self:RefreshShowState(HideReasonsCache)
  end
end

function lt_Common_Puzzle_Instance:SetHideByVisibility(bHide)
  local Bit = self.ParentSubModule.SubModuleConfig.PuzzleHideReason.Visibility
  local HideReasonsCache = self.HideReasons
  if bHide then
    self.HideReasons = self.HideReasons | Bit
  else
    self.HideReasons = self.HideReasons & ~Bit
  end
  for _, PuzzleObject in pairs(self.PuzzleObjects) do
    PuzzleObject:SetVisibility(VisibilitySource.Visibility, bHide)
  end
  if HideReasonsCache ~= self.HideReasons then
    self:RefreshShowState(HideReasonsCache)
  end
end

function lt_Common_Puzzle_Instance:RefreshShowState(InHideReasionCache)
  local bShouldHideCache = 0 ~= InHideReasionCache
  local bShouldHide = 0 ~= self.HideReasons
  if bShouldHideCache ~= bShouldHide and self.bPuzzleObjectsReady and next(self.LevelSequencesList) ~= nil then
    local SPSequenceManager = self.PuzzleManager:GetOtherSubModule("SPSequenceManager")
    local SPSequenceSystem = SPSequenceManager:GetSubModuleSystem("SPSequenceManager")
    for _, SeqId in pairs(self.LevelSequencesList) do
      if bShouldHide then
        SPSequenceSystem:HideSPSequence(SeqId)
      elseif not self.bInheritedHidden then
        SPSequenceSystem:PlaySPSequence(SeqId)
      end
    end
  end
end

function lt_Common_Puzzle_Instance:EnsureInteractingObjectsLoaded()
  self.ParentSubModule.SubSystems.PuzzleLoadingSystem:RequestImmediateLoad(self)
end

function lt_Common_Puzzle_Instance:HidePuzzle()
  self.bInheritedHidden = true
  if not self.bPuzzleObjectsReady then
    self.CacheShowState = false
    return
  end
  for _, PuzzleObject in pairs(self.PuzzleObjects) do
    PuzzleObject:SetVisibility(VisibilitySource.Inherited, true)
  end
  if self.LevelSequencesList and next(self.LevelSequencesList) ~= nil then
    local SPSequenceManager = self.PuzzleManager:GetOtherSubModule("SPSequenceManager")
    local SPSequenceSystem = SPSequenceManager:GetSubModuleSystem("SPSequenceManager")
    for _, SeqId in pairs(self.LevelSequencesList) do
      SPSequenceSystem:HideSPSequence(SeqId)
    end
  end
end

function lt_Common_Puzzle_Instance:ShowPuzzle()
  self.bInheritedHidden = false
  if not self.bPuzzleObjectsReady then
    self.CacheShowState = true
    return
  end
  for _, PuzzleObject in pairs(self.PuzzleObjects) do
    PuzzleObject:SetVisibility(VisibilitySource.Inherited, false)
  end
  if self.LevelSequencesList and next(self.LevelSequencesList) ~= nil then
    local SPSequenceManager = self.PuzzleManager:GetOtherSubModule("SPSequenceManager")
    local SPSequenceSystem = SPSequenceManager:GetSubModuleSystem("SPSequenceManager")
    for _, SeqId in pairs(self.LevelSequencesList) do
      SPSequenceSystem:PlaySPSequence(SeqId)
    end
  end
end

function lt_Common_Puzzle_Instance:MarkPauseBits(PauseBits)
  if 0 == PauseBits & ~self.PauseReasons then
    return false
  end
  local bFirstPause = 0 == self.PauseReasons
  self.PauseReasons = self.PauseReasons | PauseBits
  _SP.Logger.LogFormat("lt_Common_Puzzle_Instance:MarkPauseBits, PuzzleID:%s, InstanceUID:%s, PauseBits:%d, PauseReasons:%d, Frame:%s", tostring(self.PuzzleID), tostring(self.InstanceUID), PauseBits, self.PauseReasons, tostring(_SP.GEnv.GameFrameNumber))
  if bFirstPause then
    if self.CountDownTimer then
      self.CountDownTimer:Pause()
    end
    self.PuzzleManager.OnPuzzlePauseEvent:Broadcast(self, true)
  end
  if self.PuzzleObjects ~= nil then
    for _, PuzzleObject in pairs(self.PuzzleObjects) do
      local ChildInstance = PuzzleObject.ChildInstance
      if nil ~= ChildInstance and ChildInstance.SerialNumber == PuzzleObject.ChildInstanceSerialNumber then
        ChildInstance:MarkPauseBits(PauseBits)
      end
    end
  end
  return true
end

function lt_Common_Puzzle_Instance:MarkResumeBits(PauseBits)
  if 0 == PauseBits & self.PauseReasons then
    return false
  end
  local bLastResume = 0 == self.PauseReasons & ~PauseBits
  self.PauseReasons = self.PauseReasons & ~PauseBits
  _SP.Logger.LogFormat("lt_Common_Puzzle_Instance:MarkResumeBits, PuzzleID:%s, InstanceUID:%s, PauseBits:%d, PauseReasons:%d, Frame:%s", tostring(self.PuzzleID), tostring(self.InstanceUID), PauseBits, self.PauseReasons, tostring(_SP.GEnv.GameFrameNumber))
  if bLastResume then
    if self.CountDownTimer then
      self.CountDownTimer:Continue()
    end
    self.PuzzleManager.OnPuzzlePauseEvent:Broadcast(self, false)
  end
  if self.PuzzleObjects ~= nil then
    for _, PuzzleObject in pairs(self.PuzzleObjects) do
      local ChildInstance = PuzzleObject.ChildInstance
      if nil ~= ChildInstance and ChildInstance.SerialNumber == PuzzleObject.ChildInstanceSerialNumber then
        ChildInstance:MarkResumeBits(PauseBits)
      end
    end
  end
  return true
end

function lt_Common_Puzzle_Instance:SyncPauseToObjects()
  if self.PuzzleObjects == nil then
    return
  end
  local Want = self.PauseReasons
  local Have = self.ObjectsPauseReason
  if Want == Have then
    return
  end
  local AddBits = Want & ~Have
  local RemoveBits = Have & ~Want
  self.ObjectsPauseReason = Want
  local bFirstPause = 0 == Have
  local bLastResume = 0 == Want
  if 0 ~= AddBits then
    for _, PuzzleObject in pairs(self.PuzzleObjects) do
      PuzzleObject:Pause(AddBits, bFirstPause)
    end
  end
  if 0 ~= RemoveBits then
    for _, PuzzleObject in pairs(self.PuzzleObjects) do
      PuzzleObject:Resume(RemoveBits, bLastResume)
    end
  end
end

function lt_Common_Puzzle_Instance:PausePuzzle(PauseBits)
  local bChanged = self:MarkPauseBits(PauseBits)
  if self:IsObjectPauseSyncPending() then
    self.PuzzleManager:EnqueuePauseSync(self)
  end
  return bChanged
end

function lt_Common_Puzzle_Instance:ResumePuzzle(PauseBits)
  local bChanged = self:MarkResumeBits(PauseBits)
  if self:IsObjectPauseSyncPending() then
    self.PuzzleManager:EnqueuePauseSync(self)
  end
  return bChanged
end

function lt_Common_Puzzle_Instance:CreateRuleObject(ClassPath, PuzzleObject, Parameters)
  if nil == ClassPath then
    _SP.Logger.LogError("[Puzzle] CreateRuleObject, ClassPath is nil, PuzzleID=%s", tostring(self.PuzzleID))
    return nil
  end
  local RuleClass = require(ClassPath)
  return self:ConstructRuleObject(RuleClass, PuzzleObject, Parameters)
end

function lt_Common_Puzzle_Instance:ConstructRuleObject(RuleClass, PuzzleObject, Parameters)
  return _SP.LuaClass_CustomConstruct(RuleClass, "OnConstruct_Base").New(self, PuzzleObject, Parameters)
end

function lt_Common_Puzzle_Instance:CreatePuzzleRules()
  if self.bInitRules then
    return
  end
  self.bInitRules = true
  local PuzzleAsset = self:GetPuzzleContainer()
  if nil == PuzzleAsset then
    _SP.Logger.LogError("[Puzzle] lt_Common_Puzzle_Instance:CreatePuzzleRules, PuzzleAsset is nil, PuzzleID=%d", self.PuzzleID or -1)
    return
  end
  local PuzzleObjectDataArray = PuzzleAsset.PuzzleObjects
  for ID, PuzzleObject in pairs(self.PuzzleObjects) do
    local ObjectIndex = PuzzleObject:GetIndex()
    local ObjectData = nil ~= ObjectIndex and PuzzleObjectDataArray:GetRef(ObjectIndex) or nil
    if ObjectData then
      local ConditionArray = ObjectData.Conditions
      if nil ~= ConditionArray then
        for Index = 1, ConditionArray:Length() do
          local ConditionInstanceStruct = ConditionArray:GetRef(Index)
          local ConditionData = ConditionInstanceStruct:Get()
          local ConditionPath = ConditionData and self.ParentSubModule.SubModuleConfig.PuzzleConditionLuaTablePath[ConditionData.IdentityName] or nil
          if nil == ConditionData or nil == ConditionPath then
            _SP.Logger.LogError("[Puzzle] CreatePuzzleRules, invalid condition config, PuzzleID=%s, ObjectID=%s", tostring(self.PuzzleID), tostring(PuzzleObject:GetObjectID()))
          else
            local ConditionObject = self:CreateRuleObject(ConditionPath, PuzzleObject, ConditionData)
            self:AddCondition(ConditionData.ConditionID, ConditionObject)
          end
        end
      end
      local ActionArray = ObjectData.Actions
      if nil ~= ActionArray then
        for Index = 1, ActionArray:Length() do
          local ActionInstanceStruct = ActionArray:GetRef(Index)
          local ActionData = ActionInstanceStruct:Get()
          local ActionPath = ActionData and self.ParentSubModule.SubModuleConfig.PuzzleActionLuaTablePath[ActionData.IdentityName] or nil
          if nil == ActionData or nil == ActionPath then
            _SP.Logger.LogError("[Puzzle] CreatePuzzleRules, invalid action config, PuzzleID=%s, ObjectID=%s", tostring(self.PuzzleID), tostring(PuzzleObject:GetObjectID()))
          else
            local ActionObject = self:CreateRuleObject(ActionPath, PuzzleObject, ActionData)
            self:AddAction(ActionData.ActionID, ActionObject)
            if nil ~= ActionData.LogicKey then
              PuzzleObject:RegisterLogicEventKeyAction(ActionData.LogicKey, ActionObject)
            end
          end
        end
      end
    else
      _SP.Logger.LogError("[Puzzle] lt_Common_Puzzle_Instance:CreatePuzzleRules, invalid puzzle object data, puzzle id:%d, puzzle index:%s", self.PuzzleID, tostring(PuzzleObject:GetIndex()))
    end
  end
  local FinishAction = self:CreateRuleObject(self.ParentSubModule.SubModuleConfig.PuzzleActionLuaTablePath.Finish, nil)
  self:AddAction(0, FinishAction)
  local InterruptPuzzleAction = self:CreateRuleObject(self.ParentSubModule.SubModuleConfig.PuzzleActionLuaTablePath.InterruptPuzzle, nil)
  self:AddAction(-1, InterruptPuzzleAction)
  local AlwaysMeetCondition = self:CreateRuleObject(self.ParentSubModule.SubModuleConfig.PuzzleConditionLuaTablePath.AlwaysMeet, nil, {IdentityName = "AlwaysMeet"})
  self:AddCondition(0, AlwaysMeetCondition)
  local RuleDataArray = PuzzleAsset.Rules
  for i = 1, RuleDataArray:Length() do
    local RuleData = RuleDataArray:GetRef(i)
    local ConditionInstances = {}
    local ConditionIDs = RuleData.ConditionIDs:ToTable()
    for _, ConditionID in ipairs(ConditionIDs) do
      local ConditionInstance = self.ConditionList[ConditionID]
      if nil ~= ConditionInstance then
        ConditionInstances[#ConditionInstances + 1] = ConditionInstance
      else
        _SP.Logger.LogWarn(string.format("[Puzzle] lt_Common_Puzzle_Instance:CreatePuzzleRules, ConditionID=%d not exist in RuleID=%d, PuzzleID=%d", ConditionID, RuleData.RuleID, self.PuzzleID))
      end
    end
    local ActionInstances = {}
    local ActionIDs = RuleData.ActionIDs:ToTable()
    for _, ActionID in ipairs(ActionIDs) do
      local ActionInstance = self.ActionList[ActionID]
      if nil ~= ActionInstance then
        ActionInstances[#ActionInstances + 1] = ActionInstance
      else
        _SP.Logger.LogWarn(string.format("[Puzzle] lt_Common_Puzzle_Instance:CreatePuzzleRules, ActionID=%d not exist in RuleID=%d, PuzzleID=%d", ActionID, RuleData.RuleID, self.PuzzleID))
      end
    end
    self.RuleList[RuleData.RuleID] = {
      RuleID = RuleData.RuleID,
      Once = RuleData.Once,
      Conditions = ConditionInstances,
      Actions = ActionInstances,
      bExecutedOnce = false
    }
  end
end

function lt_Common_Puzzle_Instance:AddCondition(ID, Condition)
  if self.ConditionList[ID] ~= nil then
    _SP.Logger.LogWarn(string.format("[Puzzle] lt_Common_Puzzle_Instance:AddCondition, ID=%d already exist", ID))
    return false
  end
  self.ConditionList[ID] = Condition
  return true
end

function lt_Common_Puzzle_Instance:AddAction(ID, Action)
  if self.ActionList[ID] ~= nil then
    _SP.Logger.LogWarn(string.format("[Puzzle] lt_Common_Puzzle_Instance:AddAction, ID=%d already exist", ID))
    return false
  end
  self.ActionList[ID] = Action
  return true
end

function lt_Common_Puzzle_Instance:ExecuteLogicEventKeyAction(Object, LogicEventKey, ...)
  return Object:ExecuteLogicEventKeyAction(LogicEventKey, ...)
end

function lt_Common_Puzzle_Instance:GetCommonFuncEvent(EventName)
  if nil == EventName then
    return nil
  end
  local PuzzleAsset = self:GetPuzzleContainer()
  if nil == PuzzleAsset then
    return nil
  end
  local CommonEventArray = PuzzleAsset.CommonEventsConfig.CommonEvents
  for i = 1, CommonEventArray:Length() do
    local CommonEvent = CommonEventArray:GetRef(i)
    if CommonEvent.EventName == EventName then
      return CommonEvent
    end
  end
  return nil
end

function lt_Common_Puzzle_Instance:ExecuteCommonFuncEvent(EventName)
  if nil == EventName then
    return
  end
  local PuzzleAsset = self:GetPuzzleContainer()
  if nil == PuzzleAsset then
    return
  end
  local CommonEventArray = PuzzleAsset.CommonEventsConfig.CommonEvents
  for i = 1, CommonEventArray:Length() do
    local CommonEvent = CommonEventArray:GetRef(i)
    if CommonEvent.EventName == EventName then
      self.ParentSubModule.SubSystems.PuzzleCommonFunc:ExecuteCommonFunc(self, CommonEvent)
      return
    end
  end
end

function lt_Common_Puzzle_Instance:TriggerCustomEvent(EventName, EventParam, PuzzleObject)
  self:ExecuteCommonFuncEvent(EventName)
  self.PuzzleManager:BroadcastCustomEvent(EventName, EventParam, self, PuzzleObject)
end

function lt_Common_Puzzle_Instance:FinishDeferred(bResult)
  if nil == bResult then
    _SP.Logger.LogError("[Puzzle] lt_Common_Puzzle_Instance:FinishDeferred, invalid result, PuzzleID=%s, bResult=nil", tostring(self.PuzzleID))
    return
  end
  local PuzzleStateType = self.ParentSubModule.SubModuleConfig.PuzzleStateType
  if self.PuzzleState ~= PuzzleStateType.Playing then
    _SP.Logger.LogWarn("[Puzzle] lt_Common_Puzzle_Instance:FinishDeferred, puzzle is not playing, PuzzleID=%s, State=%s", tostring(self.PuzzleID), tostring(self.PuzzleState))
    return
  end
  if nil ~= self.bFinishDeferredWithResult then
    _SP.Logger.LogWarn("[Puzzle] lt_Common_Puzzle_Instance:FinishDeferred, request already exists, PuzzleID=%s", tostring(self.PuzzleID))
    return
  end
  self.bFinishDeferredWithResult = bResult
end

function lt_Common_Puzzle_Instance:ResetPuzzleInstance(bWaitVFX, ResetReason, Source, ResetSource)
  if self.bRealDestroy or self.bConstructionAborted or not self:IsActive() then
    _SP.Logger.LogWarn("[Puzzle] Reset rejected, PuzzleID=%s, InstanceUID=%s, State=%s", tostring(self.PuzzleID), tostring(self.InstanceUID), tostring(self.PuzzleState))
    return false
  end
  local bAllReset = true
  local SerialNumber = self.SerialNumber
  for _, PuzzleObject in pairs(self.PuzzleObjects) do
    local ObjectTransformUE = self:GetPuzzleObjectOriginTransform(PuzzleObject)
    local bReset = PuzzleObject:Reset(ObjectTransformUE, bWaitVFX, ResetReason, Source, ResetSource)
    if self.bRealDestroy or self.SerialNumber ~= SerialNumber or not self:IsActive() then
      return false
    end
    bAllReset = bReset and bAllReset
  end
  if bAllReset then
    self:RestartCountDownTimer()
    for _, Rule in pairs(self.RuleList) do
      Rule.bExecutedOnce = false
    end
  end
  return bAllReset
end

function lt_Common_Puzzle_Instance:DebugDraw()
end

function lt_Common_Puzzle_Instance:DebugLogInteractingObjectNotCreate()
  if not self.bValid then
    _SP.Logger.Log(string.format("[Puzzle] lt_Common_Puzzle_Instance:DebugLogInteractingObjectNotCreate, Waiting JsonData"))
    return
  end
  if self.PuzzleObjects == nil then
    _SP.Logger.Log(string.format("[Puzzle] lt_Common_Puzzle_Instance:DebugLogInteractingObjectNotCreate, PuzzleObjects is nil"))
    return
  end
  local UnloadList = {}
  for id, v in pairs(self.PuzzleObjects) do
    if not v:IsReady() then
      UnloadList[#UnloadList + 1] = id
    end
  end
  if #UnloadList > 0 then
    local LogList = table.concat(UnloadList, ", ")
    _SP.Logger.Log(string.format("[Puzzle] lt_Common_Puzzle_Instance:DebugLogInteractingObjectNotCreate, InstanceID=%d, %s", self.PuzzleID, LogList))
  end
end

function lt_Common_Puzzle_Instance:GetFirstPuzzleObjectLocation()
  return self.FirstPuzzleObjectLocation
end

function lt_Common_Puzzle_Instance:FindPuzzleObjectByInteractingObjectInstanceID(InteractingObjectInstanceID)
  for _, PuzzleObject in pairs(self.PuzzleObjects) do
    local ObjectInstanceID = PuzzleObject:GetInteractingObjectInstanceID()
    if nil ~= ObjectInstanceID and ObjectInstanceID == InteractingObjectInstanceID then
      return PuzzleObject
    end
  end
  return nil
end

function lt_Common_Puzzle_Instance:GetHeadIconWorldLocation(PuzzleObjectId)
  local PuzzleObject = self.PuzzleObjects[PuzzleObjectId]
  if nil == PuzzleObject then
    return nil
  end
  return PuzzleObject:GetHeadIconWorldLocation()
end

function lt_Common_Puzzle_Instance:ShowHeadIcon(PuzzleObjectId)
  local PuzzleObject = self.PuzzleObjects[PuzzleObjectId]
  PuzzleObject:SetHeadIconHidden(false)
end

function lt_Common_Puzzle_Instance:RemoveHeadIcon(PuzzleObjectId)
  local PuzzleObject = self.PuzzleObjects[PuzzleObjectId]
  PuzzleObject:DestroyHeadIcon()
end

function lt_Common_Puzzle_Instance:SetHeadIconHide(PuzzleObjectId, bHide)
  local PuzzleObject = self.PuzzleObjects[PuzzleObjectId]
  PuzzleObject:SetHeadIconHidden(bHide)
end

function lt_Common_Puzzle_Instance:ResetCountDownTimer()
  if self.CountDownTimer ~= nil then
    self.CountDownTimer:UnBind()
    self.CountDownTimer:Reset()
    self.CountDownTimer = nil
  end
end

function lt_Common_Puzzle_Instance:BeginFinishing()
  if not self:IsActive() then
    return false
  end
  local GlobalTimeModule = self.ParentSubModule:GetOtherSubModule("GlobalTime")
  if GlobalTimeModule and self.PlayStartTime > 0 then
    self.LastPlayDuration = GlobalTimeModule:GetSPGameTimeInSeconds() - self.PlayStartTime
    self.PlayStartTime = 0
  end
  self.bFinishDeferredWithResult = nil
  self.bRequestedToActivate = false
  self:SetPuzzleState(PuzzleConfig.PuzzleStateType.Finishing)
  self.bFinishingTasksCompleted = false
  self.bPuzzleObjectsFinished = true
  local Context = {
    SerialNumber = self.SerialNumber,
    Pending = _SP.SPUtil.TableSize(self.PuzzleObjects),
    Results = {},
    Expected = {}
  }
  self.FinishContext = Context
  self.PuzzleManager:StopPuzzleRuntime(self)
  if self.bRealDestroy or self.FinishContext ~= Context or self.SerialNumber ~= Context.SerialNumber then
    return false
  end
  for _, PuzzleObject in pairs(self.PuzzleObjects) do
    Context.Expected[PuzzleObject] = true
  end
  for PuzzleObject in pairs(Context.Expected) do
    local bStarted = PuzzleObject:Finish(Context, self, self.OnPuzzleObjectFinishCompleted)
    if self.bRealDestroy or self.FinishContext ~= Context or self.SerialNumber ~= Context.SerialNumber then
      return false
    end
    if not bStarted and not Context.Results[PuzzleObject] then
      self:OnPuzzleObjectFinishCompleted(PuzzleObject, false, Context)
    end
  end
  if not self.PuzzleManager:BeginNativeFinishing(self) then
    self.bFinishingTasksCompleted = true
    self.bPuzzleObjectsFinished = false
  end
  _SP.Logger.LogFormat("[Puzzle] finishing started, PuzzleID=%s, InstanceUID=%s", tostring(self.PuzzleID), tostring(self.InstanceUID))
  return true
end

function lt_Common_Puzzle_Instance:OnPuzzleObjectFinishCompleted(PuzzleObject, bSuccess, Context)
  local FinishContext = self.FinishContext
  if nil == FinishContext or Context ~= FinishContext or FinishContext.SerialNumber ~= self.SerialNumber or self.bRealDestroy or FinishContext.Results[PuzzleObject] then
    return
  end
  if not FinishContext.Expected[PuzzleObject] then
    return
  end
  FinishContext.Results[PuzzleObject] = true
  FinishContext.Pending = FinishContext.Pending - 1
  if not bSuccess then
    self.bPuzzleObjectsFinished = false
  end
end

function lt_Common_Puzzle_Instance:Finish(bResult)
  local SerialNumber = self.SerialNumber
  local bWasActive = self:IsActive()
  if (bResult or not bWasActive) and self.PuzzleState ~= PuzzleConfig.PuzzleStateType.Finishing then
    return false
  end
  if not bWasActive and (0 ~= self.FinishContext.Pending or not self.bFinishingTasksCompleted) then
    return false
  end
  if bWasActive and not self:ResetPuzzleInstance(false, InteractingObjectResetReason.Failure) then
    _SP.Logger.LogWarn("[Puzzle] failure reset partially rejected, PuzzleID=%s, InstanceUID=%s", tostring(self.PuzzleID), tostring(self.InstanceUID))
  end
  if self.bRealDestroy or self.SerialNumber ~= SerialNumber then
    return false
  end
  self.PuzzleManager:StopPuzzleRuntime(self)
  if self.bRealDestroy or self.SerialNumber ~= SerialNumber then
    return false
  end
  self:SetPuzzleState(PuzzleConfig.PuzzleStateType.Finish)
  self.bRequestedToActivate = false
  self.bFinishDeferredWithResult = nil
  self.bFinishResult = true == bResult
  self:SetAllInteractingObjectDeActive()
  self.FinishContext = nil
  if nil ~= self.FinishDelegate then
    self.FinishDelegate:ExecuteIfBind(self, self.bFinishResult)
  end
  _SP.Logger.LogFormat("[Puzzle] finish completed, PuzzleID=%s, InstanceUID=%s, Result=%s", tostring(self.PuzzleID), tostring(self.InstanceUID), tostring(bResult))
  return true
end

function lt_Common_Puzzle_Instance:RestartCountDownTimer()
  self:ResetCountDownTimer()
  if self.LimitTime > 0 then
    self.CountDownTimer = _SP.DeclarationUtil.LuaTimerEvent()
    self.CountDownTimer:Bind(self, self.OnPuzzlePlayTimeOut)
    self.CountDownTimer:Start(false, self.LimitTime)
    if self:IsPause() then
      self.CountDownTimer:Pause()
    end
  end
end

function lt_Common_Puzzle_Instance:Active()
  if self:PrepareActive() ~= ActivationResult.Ready then
    return false
  end
  if self:IsActive() then
    return true
  end
  if not self:SetAllInteractingObjectActive() then
    return false
  end
  self.bRequestedToActivate = false
  self:SetPuzzleState(PuzzleConfig.PuzzleStateType.Playing)
  self:CreatePuzzleRules()
  self.bPlayWithPlayer = self:IsPlayedOnActivation()
  self.LastPlayDuration = 0
  local GlobalTimeModule = self.ParentSubModule:GetOtherSubModule("GlobalTime")
  if GlobalTimeModule then
    self.PlayStartTime = GlobalTimeModule:GetSPGameTimeInSeconds()
  else
    self.PlayStartTime = 0
    _SP.Logger.Log("lt_Common_Puzzle_Instance:Active, Invalid GlobalTimeModule")
  end
  self:RestartCountDownTimer()
  self:SetHideByVisibility(false)
  self.PuzzleManager:StartPuzzleRuntime(self)
  return true
end

function lt_Common_Puzzle_Instance:IsPlayedOnActivation()
  return self.PlayedCheckType == UE.EPuzzlePlayedCheckType.ActivePuzzle
end

function lt_Common_Puzzle_Instance:PrepareActive()
  if self.bRealDestroy or self.bConstructionAborted or self.PuzzleState == PuzzleConfig.PuzzleStateType.Finishing then
    return ActivationResult.Failed
  end
  if self:IsActive() then
    return ActivationResult.Ready
  end
  self.bRequestedToActivate = true
  if (self.PuzzleState == PuzzleConfig.PuzzleStateType.Finish or self.bPuzzleObjectsReady and self.PuzzleInitState == self.PuzzleInitStateType.Finish) and not self:Restart() then
    return ActivationResult.Failed
  end
  self:EnsureInteractingObjectsLoaded()
  if not self.bPuzzleObjectsReady then
    return ActivationResult.Pending
  end
  local Result = ActivationResult.Ready
  for _, PuzzleObject in pairs(self.PuzzleObjects) do
    local ObjectResult = PuzzleObject:PrepareActive()
    if ObjectResult == ActivationResult.Failed then
      Result = ActivationResult.Failed
    elseif ObjectResult == ActivationResult.Pending and Result ~= ActivationResult.Failed then
      Result = ActivationResult.Pending
    end
  end
  return Result
end

function lt_Common_Puzzle_Instance:DeActive()
  self.bRequestedToActivate = false
  self.ParentSubModule.SubSystems.PuzzleRuleProcessor:RemovePuzzle(self)
  self:SetAllInteractingObjectDeActive()
  local GlobalTimeModule = self.ParentSubModule:GetOtherSubModule("GlobalTime")
  if GlobalTimeModule and self.PlayStartTime > 0 then
    self.LastPlayDuration = GlobalTimeModule:GetSPGameTimeInSeconds() - self.PlayStartTime
  end
  if self:IsActive() then
    self:SetPuzzleState(PuzzleConfig.PuzzleStateType.PuzzleObjectsReady)
    self:ResetCountDownTimer()
  end
end

function lt_Common_Puzzle_Instance:Restart(Transform)
  if self.bRealDestroy or self.bConstructionAborted or self.PuzzleState == PuzzleConfig.PuzzleStateType.Finishing or not self.bPuzzleObjectsReady and self.PuzzleState ~= PuzzleConfig.PuzzleStateType.DataReady then
    return false
  end
  if nil ~= Transform and not self.PuzzleManager:SetPuzzleInstanceTransform(self, Transform) then
    return false
  end
  local bAllRestarted = true
  for _, PuzzleObject in pairs(self.PuzzleObjects) do
    local bRestarted = PuzzleObject:Restart()
    bAllRestarted = bRestarted and bAllRestarted
  end
  if not bAllRestarted then
    return false
  end
  self.PuzzleManager:StopPuzzleRuntime(self)
  self.PuzzleInitState = self.PuzzleInitStateType.Activate
  self.FinishContext = nil
  self.bFinishResult = nil
  self.bFinishingTasksCompleted = nil
  self.bPuzzleObjectsFinished = false
  self.bFinishDeferredWithResult = nil
  for _, Rule in pairs(self.RuleList) do
    Rule.bExecutedOnce = false
  end
  local ObjectDataArray = self:GetPuzzleObjectDataList()
  local bNeedsConstruction = false
  for Index, ObjectData in ipairs(ObjectDataArray) do
    if nil == self.PuzzleObjects[ObjectData.PuzzleObjectID] then
      local PuzzleObject = self:CreatePuzzleObject(ObjectData, Index)
      if nil == PuzzleObject then
        return false
      end
      self.PuzzleObjects[ObjectData.PuzzleObjectID] = PuzzleObject
      self.FirstPuzzleObject = self.FirstPuzzleObject or PuzzleObject
    end
  end
  for _, PuzzleObject in pairs(self.PuzzleObjects) do
    if not PuzzleObject:IsReady() then
      bNeedsConstruction = true
    end
  end
  self.bPuzzleObjectsReady = not bNeedsConstruction
  self.FirstPuzzleObjectLocation = self:GetPuzzleObjectLocation(self.FirstPuzzleObject)
  self:SetPuzzleState(bNeedsConstruction and PuzzleConfig.PuzzleStateType.DataReady or PuzzleConfig.PuzzleStateType.PuzzleObjectsReady)
  if bNeedsConstruction then
    self.ParentSubModule.SubSystems.PuzzleLoadingSystem:RebuildInstanceInternal(self)
  end
  _SP.Logger.LogFormat("[Puzzle] Restart prepared, PuzzleID=%s, InstanceUID=%s", tostring(self.PuzzleID), tostring(self.InstanceUID))
  return true
end

function lt_Common_Puzzle_Instance:OnRuntimeTick(DeltaTime)
  if self.bRealDestroy then
    return
  end
  local SerialNumber = self.SerialNumber
  for _, PuzzleObject in pairs(self.PuzzleObjects) do
    PuzzleObject:OnRuntimeTick(DeltaTime)
    if self.bRealDestroy or self.SerialNumber ~= SerialNumber then
      return
    end
  end
  if self:IsActive() then
    if self.bFinishDeferredWithResult ~= nil then
      self.PuzzleManager:FinishPuzzleInstance(self, self.bFinishDeferredWithResult)
    elseif not self:IsPause() then
      self.PuzzleManager:CheckPuzzleObjectBoundaries(self)
      if nil ~= self.CountDownTimer then
        self.CountDownTimer:TickEvent(DeltaTime)
      end
    end
  elseif self.PuzzleState == PuzzleConfig.PuzzleStateType.Finishing then
    self.PuzzleManager:CompletePuzzleFinishing(self)
  end
end

function lt_Common_Puzzle_Instance:HasRuntimeWork()
  if self.bRequestedToActivate or self:IsActive() or self.PuzzleState == PuzzleConfig.PuzzleStateType.Finishing then
    return true
  end
  for _, PuzzleObject in pairs(self.PuzzleObjects) do
    if PuzzleObject:HasRuntimeWork() then
      return true
    end
  end
  return false
end

function lt_Common_Puzzle_Instance:IsActive()
  return self.PuzzleState == self.ParentSubModule.SubModuleConfig.PuzzleStateType.Playing
end

function lt_Common_Puzzle_Instance:IsPause()
  return 0 ~= self.PauseReasons
end

function lt_Common_Puzzle_Instance:IsObjectPauseSyncPending()
  return self.PauseReasons ~= self.ObjectsPauseReason
end

function lt_Common_Puzzle_Instance:OnPuzzlePlayTimeOut()
  _SP.Logger.Log(string.format("[Puzzle] lt_Common_Puzzle_Instance:OnPuzzlePlayTimeOut, InstanceID=%d", self.PuzzleID))
  self:FinishDeferred(false)
end

function lt_Common_Puzzle_Instance:GetRuleConditionCount()
  local RuleConditionCount = 0
  for _, RuleData in pairs(self.RuleList) do
    RuleConditionCount = RuleConditionCount + _SP.SPUtil.TableSize(RuleData.Conditions)
  end
  return RuleConditionCount
end

function lt_Common_Puzzle_Instance:GetPuzzleObjectTransforms(ObjectIndex)
  local ObjectData = self:GetPuzzleContainer().PuzzleObjects:GetRef(ObjectIndex)
  return self:PackPuzzleObjectTransform(ObjectData, false), self:PackPuzzleObjectTransform(ObjectData, true)
end

function lt_Common_Puzzle_Instance:GetPuzzleObjectDataList()
  return self:GetPuzzleContainer().PuzzleObjects:ToTable()
end

function lt_Common_Puzzle_Instance:GetPuzzleObjectLocation(PuzzleObject)
  if nil == PuzzleObject then
    return nil
  end
  return _SP.TypeConversion.toLuaVector(PuzzleObject:GetInitialTransform().Translation)
end

function lt_Common_Puzzle_Instance:PackPuzzleObjectTransform(ObjectData, bFinished)
  local Location = ObjectData.ObjectRelativeLocation
  local Rotation = ObjectData.ObjectRelativeRotation
  if bFinished and ObjectData.FinishStateConfigValid then
    Location = ObjectData.ObjectFinishRelativeLocation
    Rotation = ObjectData.ObjectFinishRelativeRotation
  end
  local WorldLocation = self.PuzzleInstanceLocationUE + self.PuzzleInstanceRotationUE:RotateVector(Location)
  local WorldRotation = self.PuzzleInstanceRotationUE + Rotation
  return _SP.TypeConversion.NewTransformX(WorldLocation, WorldRotation)
end

function lt_Common_Puzzle_Instance:GetPuzzleObjectOriginTransform(PuzzleObject)
  local InitialTransform = PuzzleObject:GetInitialTransform()
  if nil ~= InitialTransform then
    return InitialTransform
  end
  local bUseFinishedTrans = self.PuzzleInitState == self.PuzzleInitStateType.Finish
  local PuzzleAsset = self:GetPuzzleContainer()
  if PuzzleAsset then
    local PuzzleObjectDataArray = PuzzleAsset.PuzzleObjects
    local ObjectIndex = PuzzleObject:GetIndex()
    local PuzzleObjectData = nil ~= ObjectIndex and PuzzleObjectDataArray:GetRef(ObjectIndex) or nil
    if PuzzleObjectData then
      local DataObjectRelativeLocation, DataObjectRelativeRotation
      if bUseFinishedTrans then
        DataObjectRelativeLocation = PuzzleObjectData.ObjectFinishRelativeLocation
        DataObjectRelativeRotation = PuzzleObjectData.ObjectFinishRelativeRotation
      else
        DataObjectRelativeLocation = PuzzleObjectData.ObjectRelativeLocation
        DataObjectRelativeRotation = PuzzleObjectData.ObjectRelativeRotation
      end
      local ObjectLocationUE = self.PuzzleInstanceLocationUE + self.PuzzleInstanceRotationUE:RotateVector(DataObjectRelativeLocation)
      local ObjectRotationUE = self.PuzzleInstanceRotationUE + DataObjectRelativeRotation
      return _SP.TypeConversion.NewTransformX(ObjectLocationUE, ObjectRotationUE)
    end
  end
  return nil
end

function lt_Common_Puzzle_Instance:GetPlayDuration()
  return self.LastPlayDuration
end

function lt_Common_Puzzle_Instance:GetEnableDebug()
  return false
end

return lt_Common_Puzzle_Instance
