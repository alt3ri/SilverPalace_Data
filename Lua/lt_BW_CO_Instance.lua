local lt_BW_CO_Instance = {}
local LogPrefixStr = "[CollectionObjSystem][Instance]"
local SubModuleConfig = require("Module/MainModule_BigWorld/SM_BW_CollectionObject/SMC_BW_CollectionObject")
local Util = require("Module/MainModule_BigWorld/SM_BW_CollectionObject/ModuleSystem/lt_BW_CO_CollectionUtil")

local function BuildLockBehavior(instance)
  if instance.CollectionType == SubModuleConfig.EnmCollectionType.CHEST then
    return {
      Lock = lt_BW_CO_Instance.TryLockObject_Chest,
      Unlock = lt_BW_CO_Instance.TryUnlockObject_Chest,
      OnCreated = lt_BW_CO_Instance.OnIOCreated_BattleChest
    }
  else
    return {
      Lock = lt_BW_CO_Instance.TryLockObject_Normal,
      Unlock = lt_BW_CO_Instance.TryUnlockObject_Normal,
      OnCreated = nil
    }
  end
end

function lt_BW_CO_Instance:OnConstruct(OwnerSystem)
  self.OwnerSystem = OwnerSystem
  self.Delegate_OnEnterOperateState = _SP.DeclarationUtil.LuaDelegate()
  self.Delegate_OnEnterDestroyState = _SP.DeclarationUtil.LuaDelegate()
  self.Delegate_OnStartSpawnFly = _SP.DeclarationUtil.LuaDelegate()
end

function lt_BW_CO_Instance:Initialize(ItemInfo, ClientConfig, InteractingObjectSystem)
  _SP.SPUtil.BeginProfile("CollectionSystem_CreateCollectionObject_Initialize")
  self.ServerID = ItemInfo.uniq_id
  self.TemplateID = ItemInfo.cfg_id
  self.CollectStatus = ItemInfo.status
  self.StatusTime = ItemInfo.status_time
  self.BlockID = ItemInfo.block_id
  self.SpawnLocation = ItemInfo.location
  self.SpawnDirection = ItemInfo.rotation
  self.FromType = ItemInfo.from_type
  self.FromID = ItemInfo.from_id
  self.FromLocation = ItemInfo.from_location
  self.RadarID = 0
  self.AutoDestroy = false
  self.StartState = 0
  self.CanLockAndUnlock = true
  self.StateBeforeLock = -1
  self.StateIDBeforeOperate = -1
  self.IsServerUnlocked = true
  self.IsDeActive = false
  self.DistanceToPlayer = -1
  self.IsCreated = false
  self.OperateExceedLimit = false
  self.CollectionType = 0
  self.IsWaitCreate = false
  self.ObjectParam = nil
  self.CollectUnlockType = nil
  self.UnlockParam = nil
  self.NeedSkipOperatedTransition = false
  if Util.IsCollectedStatus(self.CollectStatus) and (self.FromType == SubModuleConfig.EnmCollectionFromType.ECOLLECT_FROM_BATTLE or self.FromType == SubModuleConfig.EnmCollectionFromType.ECOLLECT_FROM_TASK) and self.FromLocation ~= nil and (0 ~= self.FromLocation.x or 0 ~= self.FromLocation.y or 0 ~= self.FromLocation.z) then
    self.NeedLerp = true
    self.LerpTargetLocation = _SP.BaseType.FVector:new(self.SpawnLocation.x - self.FromLocation.x, self.SpawnLocation.y - self.FromLocation.y, self.SpawnLocation.z - self.FromLocation.z)
    self.SpawnLocation = self.FromLocation
  end
  if nil ~= ClientConfig then
    self.StartState = ClientConfig.InitialState
    self.ObjectParam = ClientConfig.ObjectParam
  end
  if Util.IsLockedStatus(self.CollectStatus) then
    self.StartState = SubModuleConfig.ServerLockState
    self.IsServerUnlocked = false
  else
    self.StartState = SubModuleConfig.ServerUnlockState
    self.IsServerUnlocked = true
  end
  if Util.IsCollectedStatus(self.CollectStatus) then
    self.StartState = SubModuleConfig.OperatedStartState
    self.NeedSkipOperatedTransition = true
  end
  local CollectionObjectTable = _SP.DataManager.DBConfig.TableType.P_CollectionTable
  local CollectionObjectConfig = _SP.DataManager:GetTableRowByID(CollectionObjectTable, self.TemplateID)
  if nil ~= CollectionObjectConfig then
    self.RadarID = CollectionObjectConfig.RadarID
    self.DropCoreCollection = CollectionObjectConfig.DropCoreCollection
    self.AutoDestroy = CollectionObjectConfig.AutoDestroy
    self.CollectionType = CollectionObjectConfig.CollectionType
    self.RewardLevel = CollectionObjectConfig.RewardLevel
    self.HasIcon = nil ~= CollectionObjectConfig.IconID and CollectionObjectConfig.IconID > 0
    self.TypeBehavior = BuildLockBehavior(self)
    if nil ~= InteractingObjectSystem then
      _SP.SPUtil.BeginProfile("CollectionSystem_CreateCollectionObject_Initialize_Load")
      local LoadingHandle = InteractingObjectSystem:LoadInteractingObject(CollectionObjectConfig.UUID, SubModuleConfig.ModuleName)
      _SP.SPUtil.EndProfile()
      if nil ~= LoadingHandle then
        LoadingHandle.OnLoadingOver:Bind(self, self.OnInteractingObjectLoadOver)
      end
      self.InteractingObjectLoadingHandle = LoadingHandle
    else
      self:LogWarn(string.format("OnConstruct InteractingSystem is nil"))
    end
  else
    self:LogWarn(string.format("OnConstruct can't find Collection Object with ID %s from CollectionObjectInstanceTable Table", tostring(self.TemplateID)))
    return
  end
  local WorldCollectObjTable = _SP.DataManager.DBConfig.TableType.P_WorldCollectObjTable
  local WorldCollectObjConfig = _SP.DataManager:GetTableRowByID(WorldCollectObjTable, self.ServerID)
  if nil ~= WorldCollectObjConfig then
    self.CollectUnlockType = WorldCollectObjConfig.CollectUnlockType
    self.UnlockParam = WorldCollectObjConfig.UnlockParam
  end
  _SP.SPUtil.EndProfile()
  self:Initialize_BattleChest()
end

function lt_BW_CO_Instance:UnInitialize()
  if self.InteractingObjectLoadingHandle ~= nil then
    self.InteractingObjectLoadingHandle.OnLoadingOver:UnBind()
    self.InteractingObjectLoadingHandle:OnUnInitialize()
  end
  self.InteractingObjectLoadingHandle = nil
  if nil ~= self.InteractingObjectHandle then
    self.InteractingObjectHandle.Delegate_OnInteractingCreateOver:UnBind()
    self.InteractingObjectHandle.Delegate_OnInteractingStateChange:UnBind()
  end
  self.InteractingObjectHandle = nil
  self.Delegate_OnEnterOperateState:UnBind()
  self.Delegate_OnEnterDestroyState:UnBind()
  self.Delegate_OnStartSpawnFly:UnBind()
  self.ObjectParam = nil
  self.CollectUnlockType = nil
  self.UnlockParam = nil
  self.TemplateID = nil
  self.ServerID = nil
  self.AutoDestroy = nil
  self.SpawnLocation = nil
  self.SpawnDirection = nil
  self.FromID = nil
  self.FromLocation = nil
  self.StartState = nil
  self.CanLockAndUnlock = nil
  self.StateBeforeLock = nil
  self.StateIDBeforeOperate = nil
  self.IsServerUnlocked = nil
  self.IsDeActive = nil
  self.DistanceToPlayer = nil
  self.IsCreated = nil
  self.IsWaitCreate = false
  self.NeedSkipOperatedTransition = nil
  self.TypeBehavior = nil
  self.CollectionType = nil
  self.OperateExceedLimit = nil
  self.NeedLerp = nil
  self.LerpTargetLocation = nil
  self.RadarID = nil
  self.DropCoreCollection = nil
  self.RewardLevel = nil
  self.HasIcon = nil
  self.CollectStatus = nil
  self.StatusTime = nil
  self.BlockID = nil
  self.FromType = nil
end

function lt_BW_CO_Instance:ResetForPool()
  self:UnInitialize()
end

function lt_BW_CO_Instance:OnInteractingObjectLoadOver(LoadedInteractingObjectID)
  if self.InteractingObjectLoadingHandle ~= nil then
    self.InteractingObjectLoadingHandle.OnLoadingOver:UnBind()
    self.IsWaitCreate = true
    self.OwnerSystem:AddPendingCreate(self)
  else
    self:LogWarn(string.format("OnInteractingObjectLoadOver %d:%d InteractingObjectLoadingHandle is nil", self.FromID, self.ServerID))
  end
end

function lt_BW_CO_Instance:CreateCollectionObject()
  if self.IsWaitCreate == false then
    return
  end
  self.IsWaitCreate = false
  local spawntrans = _SP.TypeConversion.NewTransform(self.SpawnLocation, _SP.BaseType.FRotator:new(self.SpawnDirection.pitch, self.SpawnDirection.yaw, self.SpawnDirection.roll))
  local ObjectHandle = self.InteractingObjectLoadingHandle:CreateLoadedInteractingObject(spawntrans, self.StartState)
  if nil ~= ObjectHandle then
    self.InteractingObjectHandle = ObjectHandle
    self.InteractingObjectHandle.Delegate_OnInteractingCreateOver:Bind(self, self.OnInteractingObjectCreated)
  end
end

function lt_BW_CO_Instance:OnInteractingObjectCreated(InteractingObjectInstanceID)
  self.InteractingObjectHandle.Delegate_OnInteractingCreateOver:UnBind()
  self.InteractingObjectHandle.Delegate_OnInteractingStateChange:Bind(self, self.OnInteractingObjectStateChange)
  if self.CollectionType == SubModuleConfig.EnmCollectionType.CHEST then
    self.InteractingObjectHandle:SetAlwaysTickInBattle(true)
    local InteractingSubModule = _SP.ModuleManager:GetSubModule("InteractingObjectSubModule")
    if InteractingSubModule and self.InteractingObjectHandle then
      InteractingSubModule:RegisterAlwaysTick(self.InteractingObjectHandle.InteractingObjectInstanceID)
    end
  end
  if self.InteractingObjectHandle:CheckOnlyTargetLogicEventEnterState(SubModuleConfig.LockLogicKey, SubModuleConfig.LockState) == false then
    self:LogWarn(string.format("Object can be locked without logic key %s, %d:%d", SubModuleConfig.LockLogicKey, self.FromID, self.ServerID))
  end
  if false == self.AutoDestroy then
    if false == self.InteractingObjectHandle:CheckOnlyTargetLogicEventFromStateToState(SubModuleConfig.LockLogicKey, SubModuleConfig.OperatedStartState, SubModuleConfig.LockState) then
      self:LogWarn(string.format("Object can't be locked from operated start state, %d:%d", self.FromID, self.ServerID))
    end
    if false == self.InteractingObjectHandle:CheckOnlyTargetLogicEventFromStateToState(SubModuleConfig.UnlocLogicKeyPrefix .. tostring(SubModuleConfig.OperatedStartState), SubModuleConfig.LockState, SubModuleConfig.OperatedStartState) then
      self:LogWarn(string.format("Object can't be unlocked to operated start state by key %s, %d:%d", SubModuleConfig.UnlocLogicKeyPrefix .. tostring(SubModuleConfig.OperatedStartState), self.FromID, self.ServerID))
    end
  end
  if self.RewardLevel ~= nil then
    self.InteractingObjectHandle:SetStringArrayParamValue(self.RewardLevel)
  end
  if nil ~= self.ObjectParam and self.ObjectParam ~= "" then
    self.InteractingObjectHandle:NotifyBPDelegate(self.ObjectParam)
  end
  self:NotifySceneIconCreated(InteractingObjectInstanceID)
  if nil ~= self.TypeBehavior and nil ~= self.TypeBehavior.OnCreated then
    self.TypeBehavior.OnCreated(self, InteractingObjectInstanceID)
  end
  self.IsCreated = true
end

function lt_BW_CO_Instance:StartFly()
  if self.InteractingObjectHandle ~= nil and self.NeedLerp == true and nil ~= self.LerpTargetLocation then
    self.NeedLerp = false
    self.Delegate_OnStartSpawnFly:ExecuteIfBind(self.ServerID)
    self.InteractingObjectHandle:SendLogicEvent_LerpPositionMoveOffset(SubModuleConfig.FlyLogicKey, _SP.TypeConversion.toUEVector(self.LerpTargetLocation), SubModuleConfig.FlyTime, false)
  end
end

function lt_BW_CO_Instance:OnCollectSuccess()
  if self.InteractingObjectHandle ~= nil then
    self:Log(string.format("Obj:%d:%d OnCollectSuccess", self.FromID, self.ServerID))
    self.InteractingObjectHandle:SendLogicEvent(SubModuleConfig.CollectSuccessLogicKey)
  end
end

function lt_BW_CO_Instance:OnSimulationCompleted()
  if self.InteractingObjectHandle ~= nil then
    self:Log(string.format("Obj:%d:%d OnSimulationCompleted", self.FromID, self.ServerID))
    self.InteractingObjectHandle:SendLogicEvent(SubModuleConfig.CollectSuccessLogicKey)
  end
end

function lt_BW_CO_Instance:SetOperateExceedLimit()
  self.OperateExceedLimit = true
end

function lt_BW_CO_Instance:ReturnToPreviousStateOnFaild()
  if self.InteractingObjectHandle ~= nil and self.StateIDBeforeOperate >= 0 then
    if self.InteractingObjectHandle:GetCurrentInteractingObjectState() ~= SubModuleConfig.OperatedState then
      self:Log(string.format("ReturnToPreviousStateOnFaild Object %d:%d has not been operated", self.FromID, self.ServerID))
      return
    end
    self:Log(string.format("Obj:%d:%d ReturnToPreviousStateOnFaild TargetState:%d", self.FromID, self.ServerID, self.StateIDBeforeOperate))
    self.InteractingObjectHandle:SendLogicEvent(self:GetRestartLogicKey())
    return
  end
end

function lt_BW_CO_Instance:ResetOnOperateFailed()
  if self.InteractingObjectHandle ~= nil then
    if self.InteractingObjectHandle:GetCurrentInteractingObjectState() ~= SubModuleConfig.OperatedState then
      self:Log(string.format("ResetOnOperateFailed Object %d:%d has not been operated", self.FromID, self.ServerID))
      return
    end
    self:Log(string.format("Obj:%d:%d ResetOnOperateFailed", self.FromID, self.ServerID))
    self.InteractingObjectHandle:ResetAllParam()
    self.InteractingObjectHandle:SendLogicEvent(SubModuleConfig.CollectFailedRestartKey)
    return
  end
end

function lt_BW_CO_Instance:OnInteractingObjectStateChange(InteractingObjectInstanceID, LastState, CurrentState)
  if CurrentState ~= self.StartState then
    self:Log(string.format("Obj:%d:%d State change to : %s", self.FromID, self.ServerID, tostring(CurrentState)))
  else
  end
  if CurrentState == SubModuleConfig.OperatedStartState and self.NeedSkipOperatedTransition == true then
    self.NeedSkipOperatedTransition = false
    self:Log(string.format("Obj:%d:%d skip transition to DestroyState", self.FromID, self.ServerID))
    self.InteractingObjectHandle:SetInteractingObjectState(SubModuleConfig.DestroyState)
  end
  if CurrentState == SubModuleConfig.OperatedState or CurrentState == SubModuleConfig.OperatedStartState or CurrentState == SubModuleConfig.DestroyState then
    self.CanLockAndUnlock = false
  end
  if CurrentState == SubModuleConfig.StartLockPickingStateID and self.CollectUnlockType == _SP.DataManager.DataEnumTypeConfig.CollectUnlockType.LockPicking then
    local LockpickingCommon = _SP.ModuleManager:GetSubModule("LockpickingCommon")
    if nil == LockpickingCommon then
      self:LogError("t_BW_CO_Instance:OnInteractingObjectStateChange LockpickingCommon is nil")
      return
    end
    LockpickingCommon:OpenLockpicking({
      LockInstanceID = self.UnlockParam[1],
      InteractingObjectInstanceID = InteractingObjectInstanceID
    })
  end
  if CurrentState == SubModuleConfig.OperatedState then
    if false == self.IsServerUnlocked then
      self:Log(string.format("Obj:%d:%d Has not been unlocked, operate failed!", self.FromID, self.ServerID))
      self:ResetOnOperateFailed()
    elseif self.OwnerSystem:GetCollectionSystem():IsInFight() then
      self:ResetOnOperateFailed()
    else
      self.StateIDBeforeOperate = LastState
      self.Delegate_OnEnterOperateState:ExecuteIfBind(self.ServerID)
    end
  elseif CurrentState == SubModuleConfig.FlyState then
    self:StartFly()
  elseif CurrentState == SubModuleConfig.DestroyState then
    self.InteractingObjectHandle.Delegate_OnInteractingStateChange:UnBind()
    self.Delegate_OnEnterDestroyState:ExecuteIfBind(self.ServerID)
  elseif CurrentState == SubModuleConfig.ExitInteractiveState then
    local FunctionalNPCModule = _SP.ModuleManager:GetSubModule("FunctionalNPCModule")
    if nil == FunctionalNPCModule then
      self:LogError("t_BW_CO_Instance:OnInteractingObjectStateChange FunctionalNPCModule is nil")
      return
    end
    FunctionalNPCModule:FinishInteractiveAtOne(InteractingObjectInstanceID)
  end
end

function lt_BW_CO_Instance:RefreshCollectionItemInfo(item_info)
  if not Util.IsCollectedStatus(self.CollectStatus) and Util.IsCollectedStatus(item_info.status) then
    self:OnCollectSuccess()
  elseif Util.IsLockedStatus(self.CollectStatus) and Util.IsCanCollectStatus(item_info.status) and self.InteractingObjectHandle ~= nil then
    self.IsServerUnlocked = true
    if true == self.IsDeActive then
      self:Log(string.format("Server Try Unlock Object %d:%d, but is DeActive", self.FromID, self.ServerID))
      self:ActiveObject()
    end
    self.InteractingObjectHandle:SendLogicEvent(SubModuleConfig.ServerUnlockLogicEvent)
  end
  self.CollectStatus = item_info.status
  self.StatusTime = item_info.status_time
end

function lt_BW_CO_Instance:OperateCollectionItemInfo(item_info)
  if not Util.IsCollectedStatus(self.CollectStatus) and Util.IsCollectedStatus(item_info.status) then
    self:OnCollectSuccess()
  elseif not Util.IsDestroyedStatus(self.CollectStatus) and Util.IsDestroyedStatus(item_info.status) and self.AutoDestroy == true then
    self:OnCollectSuccess()
  end
  self.CollectStatus = item_info.status
  self.StatusTime = item_info.status_time
end

function lt_BW_CO_Instance:DestroyObject()
  self:NotifySceneIconDestroyed()
  if self.InteractingObjectHandle ~= nil then
    local InteractingSubModule = _SP.ModuleManager:GetSubModule("InteractingObjectSubModule")
    if InteractingSubModule and self.InteractingObjectHandle then
      InteractingSubModule:UnregisterAlwaysTick(self.InteractingObjectHandle.InteractingObjectInstanceID)
    end
    if self.InteractingObjectHandle:IsInteractingObjectCreated() then
      self.InteractingObjectHandle:DestroyInteractingObject()
    else
      self.InteractingObjectHandle:MarkAsDestroy()
    end
    self.InteractingObjectHandle.Delegate_OnInteractingCreateOver:UnBind()
    self.InteractingObjectHandle.Delegate_OnInteractingStateChange:UnBind()
  end
  self:ResetForPool()
end

function lt_BW_CO_Instance:HasObjectCreated()
  if self.InteractingObjectHandle ~= nil then
    return self.InteractingObjectHandle:IsInteractingObjectCreated()
  end
  return false
end

function lt_BW_CO_Instance:GetDistanceToPlayer()
  if self.IsCreated == false then
    return -1
  end
  if self.InteractingObjectHandle ~= nil then
    local InteractingDistance = self.InteractingObjectHandle:GetDistanceToPlayer()
    if InteractingDistance > 0 then
      return InteractingDistance
    end
    if self.DistanceToPlayer >= 0 then
      return self.DistanceToPlayer
    end
  end
  return -1
end

function lt_BW_CO_Instance:GetObjectTransform()
  if self.InteractingObjectHandle ~= nil then
    return self.InteractingObjectHandle:GetInteractingObjectActorTransform()
  end
  return nil
end

function lt_BW_CO_Instance:GetInteractingObjectInstanceID()
  if self.InteractingObjectHandle ~= nil then
    return self.InteractingObjectHandle.InteractingObjectInstanceID
  end
  return -1
end

function lt_BW_CO_Instance:IsNeedLock()
  if self.IsDeActive == true then
    return false
  end
  return true
end

function lt_BW_CO_Instance:TryLockObject_Normal()
  self:TryDeActiveObject()
  return true
end

function lt_BW_CO_Instance:TryUnlockObject_Normal()
  self:TryActiveObject()
end

function lt_BW_CO_Instance:TryLockObject_Chest()
  if self.CanLockAndUnlock == false then
    return false
  end
  if self.InteractingObjectHandle ~= nil then
    local CurrentState = self.InteractingObjectHandle:GetCurrentInteractingObjectState()
    if CurrentState == SubModuleConfig.LockState then
      self:Log(string.format("Object %d:%d is already local locked", self.FromID, self.ServerID))
      return false
    end
    self.StateBeforeLock = CurrentState
    self.InteractingObjectHandle:TrySendLogicEvent(SubModuleConfig.LockLogicKey)
    return true
  else
    return true
  end
end

function lt_BW_CO_Instance:TryUnlockObject_Chest()
  if self.CanLockAndUnlock == false then
    return
  end
  if self.InteractingObjectHandle ~= nil then
    if self.InteractingObjectHandle:GetCurrentInteractingObjectState() ~= SubModuleConfig.LockState then
      return
    end
    self.InteractingObjectHandle:TrySendLogicEvent(self:GetUnlockLogicKey())
    return
  end
end

function lt_BW_CO_Instance:TryLockObject()
  if self.TypeBehavior ~= nil then
    return self.TypeBehavior.Lock(self)
  end
  return false
end

function lt_BW_CO_Instance:TryUnLockObject()
  if self.TypeBehavior ~= nil then
    self.TypeBehavior.Unlock(self)
  end
end

function lt_BW_CO_Instance:TryActiveObject()
  if self.InteractingObjectHandle ~= nil then
    self.InteractingObjectHandle:SetInteractingObjectActive()
  end
end

function lt_BW_CO_Instance:TryDeActiveObject()
  if self.InteractingObjectHandle ~= nil then
    self.InteractingObjectHandle:SetInteractingObjectDeActive()
  end
end

function lt_BW_CO_Instance:TryAutoCollect()
  self:Log(string.format("TryAutoCollect Object %d:%d", self.FromID, self.ServerID))
  if self.InteractingObjectHandle ~= nil then
    self.InteractingObjectHandle:SendLogicEvent(SubModuleConfig.AutoOperateLogicEvent)
  end
end

function lt_BW_CO_Instance:SetEnableCollectFly()
  self:Log(string.format("SetEnableCollectFly Object %d:%d", self.FromID, self.ServerID))
  if self.InteractingObjectHandle ~= nil then
    self.InteractingObjectHandle:SetParamValue(1)
  end
end

function lt_BW_CO_Instance:UpdateCollectFlyLocation(InLocation)
  if self.InteractingObjectHandle ~= nil then
    self.InteractingObjectHandle:SetParamValue(InLocation)
  end
end

function lt_BW_CO_Instance:GetUnlockLogicKey()
  return SubModuleConfig.UnlocLogicKeyPrefix .. tostring(self.StateBeforeLock)
end

function lt_BW_CO_Instance:GetRestartLogicKey()
  return SubModuleConfig.CollectFailedRestartKey .. "_" .. tostring(self.StateIDBeforeOperate)
end

function lt_BW_CO_Instance:DeActiveObject()
  if self.IsCreated == false then
    return
  end
  if self.IsDeActive == true then
    return
  end
  if self.InteractingObjectHandle ~= nil then
    self.IsDeActive = true
    self.InteractingObjectHandle:SetInteractingObjectDeActive()
    self.InteractingObjectHandle:SetHideInGame(true, true)
  end
end

function lt_BW_CO_Instance:ActiveObject()
  if self.IsCreated == false then
    return
  end
  if false == self.IsDeActive then
    return
  end
  if self.InteractingObjectHandle ~= nil then
    self.IsDeActive = false
    self.InteractingObjectHandle:SetInteractingObjectActive()
    self.InteractingObjectHandle:SetHideInGame(false, true)
  end
end

function lt_BW_CO_Instance:VerifyLockState()
  if self.CanLockAndUnlock == false then
    return true
  end
  if self.InteractingObjectHandle ~= nil and self.InteractingObjectHandle:IsInteractingObjectCreated() then
    if self.InteractingObjectHandle:GetCurrentInteractingObjectState() == SubModuleConfig.LockState then
      self:Log(string.format("Object enters locked state %d:%d", self.FromID, self.ServerID))
      local result, reason = self.InteractingObjectHandle:CheckOnlyTargetLogicEventFromStateToState(self:GetUnlockLogicKey(), SubModuleConfig.LockState, self.StateBeforeLock)
      if false == result then
        self:LogWarn(string.format("Object is locked, but can not be unlocked by key %s, %d:%d", self:GetUnlockLogicKey(), self.FromID, self.ServerID))
      end
      return true
    else
      return not self:TryLockObject()
    end
  else
    return false
  end
end

function lt_BW_CO_Instance:IsAvailable()
  if not Util.IsCompletedStatus(self.CollectStatus) then
    return true
  end
  return false
end

function lt_BW_CO_Instance:IsChestType()
  return self.CollectionType == SubModuleConfig.EnmCollectionType.CHEST
end

function lt_BW_CO_Instance:PrintUnLockWarn()
  if self.InteractingObjectHandle ~= nil and self.InteractingObjectHandle:IsInteractingObjectCreated() and self.InteractingObjectHandle:GetCurrentInteractingObjectState() ~= SubModuleConfig.LockState then
    self:LogWarn(string.format("Failed to lock object from state %d, %d:%d:%d", self.StateBeforeLock, self.FromID, self.ServerID, self.FromID))
  end
end

function lt_BW_CO_Instance:Initialize_BattleChest()
  if not self:IsBattleChest() then
    return
  end
  local FloorZ = self:FindFloorZ()
  if nil ~= FloorZ then
    self.SpawnLocation.z = FloorZ
  end
  local ToPlayerDirection = self:FindPlayerRotation()
  if nil ~= ToPlayerDirection then
    self.SpawnDirection = ToPlayerDirection
  end
end

function lt_BW_CO_Instance:IsBattleChest()
  if self.FromType ~= SubModuleConfig.EnmCollectionFromType.ECOLLECT_FROM_BATTLE then
    return false
  end
  return self:IsChestType()
end

function lt_BW_CO_Instance:FindFloorZ()
  local Start = UE.FVector(self.SpawnLocation.x, self.SpawnLocation.y, self.SpawnLocation.z)
  local Success, FloorZ, HitActorName = UE.USPGameTraceSystem.LuaFindFloorZ(_SP.GetWorld(), Start, 10000, nil, nil, false)
  if Success then
    return FloorZ
  end
  return nil
end

function lt_BW_CO_Instance:FindPlayerRotation()
  local RoleManagerModule = _SP.ModuleManager:GetSubModule("RoleManager")
  if nil ~= RoleManagerModule then
    local pX, pY, pZ = RoleManagerModule:GetCharacterLocation()
    local PlayerLoc = UE.FVector(pX, pY, pZ)
    local ChestLoc = UE.FVector(self.SpawnLocation.x, self.SpawnLocation.y, self.SpawnLocation.z)
    local Rot = UE.UKismetMathLibrary.FindLookAtRotation(ChestLoc, PlayerLoc)
    return {
      pitch = 0,
      yaw = Rot.Yaw,
      roll = 0
    }
  end
  return nil
end

function lt_BW_CO_Instance:OnIOCreated_BattleChest(InteractingObjectInstanceID)
  if not self:IsBattleChest() then
    return
  end
  self.InteractingObjectHandle:ResetSafePosition()
end

function lt_BW_CO_Instance:NotifySceneIconCreated(InteractingObjectInstanceID)
  local CollectionSystem = self.OwnerSystem:GetCollectionSystem()
  local UISystem = CollectionSystem:GetUISystem()
  if nil ~= UISystem then
    UISystem:OnCollectionObjectCreated(self, InteractingObjectInstanceID)
  end
end

function lt_BW_CO_Instance:NotifySceneIconDestroyed()
  local CollectionSystem = self.OwnerSystem:GetCollectionSystem()
  local UISystem = CollectionSystem:GetUISystem()
  if nil ~= UISystem then
    UISystem:OnCollectionObjectDestroyed(self)
  end
end

function lt_BW_CO_Instance:Log(LogString)
  _SP.Logger.LogWithGFrameNumber(LogPrefixStr .. " " .. LogString)
end

function lt_BW_CO_Instance:LogWarn(LogString)
  _SP.Logger.LogWarn(LogPrefixStr .. " " .. LogString)
end

function lt_BW_CO_Instance:GetEnableDebug()
  return false
end

return lt_BW_CO_Instance
