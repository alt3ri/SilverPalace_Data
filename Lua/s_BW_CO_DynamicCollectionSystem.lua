local s_BW_CO_DynamicCollectionSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local LogPrefixStr = "[CollectionObjSystem][Dynamic]"
local SubModuleConfig = require("Module/MainModule_BigWorld/SM_BW_CollectionObject/SMC_BW_CollectionObject")
local lt_BW_CO_InstanceRecycler = require("Module/MainModule_BigWorld/SM_BW_CollectionObject/ModuleSystem/lt_BW_CO_InstanceRecycler")
local Util = require("Module/MainModule_BigWorld/SM_BW_CollectionObject/ModuleSystem/lt_BW_CO_CollectionUtil")

function s_BW_CO_DynamicCollectionSystem:OnConstruct(WaitingList)
  self.Recycler = lt_BW_CO_InstanceRecycler:New(self, SubModuleConfig.DestroyQueueSize)
  self.DynamicBoxServerItemMap = {}
  self.DynamicBattleServerItemMap = {}
  self.DynamicTaskServerItemMap = {}
  self.CollectionObjList = {}
  self.RadarObjList = {}
  self.PendingLockObjects = {}
  self.PendingCreateObjects = {}
  self.PendingCreateObjectList = {}
  self.PendingDynamicCandidates = {}
  self.SpawnFlyTimers = {}
  self.CollectFlyingObjIDs = {}
  self.AutoCollectFlyCount = 0
end

function s_BW_CO_DynamicCollectionSystem:OnInitialize(WaitingList)
  self.CollectionSystem = self:GetSubModuleOtherSystem("CollectionSystem")
  self.UISystem = self:GetSubModuleOtherSystem("CollectionUISystem")
  self.CollectionObjectTable = self.CollectionSystem.CollectionObjectTable
  self.WorldClientDataTable = self.CollectionSystem.WorldClientDataTable
  self.Recycler:InitializeInstancePool(SubModuleConfig.EntityPoolSize)
end

function s_BW_CO_DynamicCollectionSystem:OnClear(waitingList)
  self:Log(string.format("Clear all %d", #self.CollectionObjList))
  for uuid, _ in pairs(self.CollectionObjList) do
    self:DestroyObjectInternal(uuid, true)
  end
  self.CollectionObjList = {}
  self.RadarObjList = {}
  self.DynamicBoxServerItemMap = {}
  self.DynamicBattleServerItemMap = {}
  self.DynamicTaskServerItemMap = {}
  self.PendingCreateObjects = {}
  self.PendingCreateObjectList = {}
  self.PendingDynamicCandidates = {}
  self.PendingLockObjects = {}
  self.SpawnFlyTimers = {}
  self.CollectFlyingObjIDs = {}
  self.AutoCollectFlyCount = 0
  self.Recycler:Clear()
end

function s_BW_CO_DynamicCollectionSystem:OnUnInitialize()
  self.CollectionSystem = nil
  self.UISystem = nil
  self.CollectionObjectTable = nil
  self.WorldClientDataTable = nil
end

function s_BW_CO_DynamicCollectionSystem:GetCollectionSystem()
  if self.CollectionSystem == nil then
    self.CollectionSystem = self:GetSubModuleOtherSystem("CollectionSystem")
  end
  return self.CollectionSystem
end

function s_BW_CO_DynamicCollectionSystem:GetUISystem()
  return self.UISystem
end

function s_BW_CO_DynamicCollectionSystem:IsDynamicItem(itemInfo)
  local fromType = SubModuleConfig.EnmCollectionFromType
  return nil ~= itemInfo and (itemInfo.from_type == fromType.ECOLLECT_FROM_COLLECTION or itemInfo.from_type == fromType.ECOLLECT_FROM_BATTLE or itemInfo.from_type == fromType.ECOLLECT_FROM_TASK)
end

function s_BW_CO_DynamicCollectionSystem:IsOwnedUUID(uuid)
  return self.DynamicBoxServerItemMap[uuid] ~= nil or nil ~= self.DynamicBattleServerItemMap[uuid] or nil ~= self.DynamicTaskServerItemMap[uuid] or nil ~= self.CollectionObjList[uuid]
end

function s_BW_CO_DynamicCollectionSystem:AddServerItem(itemInfo)
  if not self:IsDynamicItem(itemInfo) or Util.IsDestroyedStatus(itemInfo.status) then
    return
  end
  local localItemInfo = {}
  _SP.CopyTable(itemInfo, localItemInfo)
  local fromType = SubModuleConfig.EnmCollectionFromType
  if localItemInfo.from_type == fromType.ECOLLECT_FROM_COLLECTION then
    self.DynamicBoxServerItemMap[localItemInfo.uniq_id] = localItemInfo
  elseif localItemInfo.from_type == fromType.ECOLLECT_FROM_BATTLE then
    self.DynamicBattleServerItemMap[localItemInfo.uniq_id] = localItemInfo
  elseif localItemInfo.from_type == fromType.ECOLLECT_FROM_TASK then
    self.DynamicTaskServerItemMap[localItemInfo.uniq_id] = localItemInfo
  end
  self.PendingDynamicCandidates[localItemInfo.uniq_id] = localItemInfo
end

function s_BW_CO_DynamicCollectionSystem:UpdateServerItemData(uuid, itemInfo)
  if not self:IsDynamicItem(itemInfo) then
    return
  end
  local fromType = SubModuleConfig.EnmCollectionFromType
  self.DynamicBoxServerItemMap[uuid] = nil
  self.DynamicBattleServerItemMap[uuid] = nil
  self.DynamicTaskServerItemMap[uuid] = nil
  if itemInfo.from_type == fromType.ECOLLECT_FROM_COLLECTION then
    self.DynamicBoxServerItemMap[uuid] = itemInfo
  elseif itemInfo.from_type == fromType.ECOLLECT_FROM_BATTLE then
    self.DynamicBattleServerItemMap[uuid] = itemInfo
  elseif itemInfo.from_type == fromType.ECOLLECT_FROM_TASK then
    self.DynamicTaskServerItemMap[uuid] = itemInfo
  end
  if nil == self.CollectionObjList[uuid] and nil == self.PendingCreateObjects[uuid] then
    self.PendingDynamicCandidates[uuid] = itemInfo
  else
    self.PendingDynamicCandidates[uuid] = nil
  end
end

function s_BW_CO_DynamicCollectionSystem:RemoveServerItem(uuid)
  self.DynamicBoxServerItemMap[uuid] = nil
  self.DynamicBattleServerItemMap[uuid] = nil
  self.DynamicTaskServerItemMap[uuid] = nil
  self.PendingDynamicCandidates[uuid] = nil
end

function s_BW_CO_DynamicCollectionSystem:OnCollectionNtfItem(itemInfo)
  if not self:IsDynamicItem(itemInfo) then
    return
  end
  local uuid = itemInfo.uniq_id
  if Util.IsDestroyedStatus(itemInfo.status) then
    self:DestroyObjectInternal(uuid, true)
  elseif self:IsOwnedUUID(uuid) then
    self:UpdateCollectionObjectInfo(uuid, itemInfo)
  else
    local CollectionSystem = self:GetCollectionSystem()
    if nil == CollectionSystem or CollectionSystem:FilterWantedPoster(itemInfo) == false then
      self:AddServerItem(itemInfo)
    end
  end
end

function s_BW_CO_DynamicCollectionSystem:IsCreatedOrPending(UniqueID)
  return self.CollectionObjList[UniqueID] ~= nil or nil ~= self.PendingCreateObjects[UniqueID]
end

function s_BW_CO_DynamicCollectionSystem:TryCreateObject(ItemInfo)
  if nil ~= ItemInfo and self:IsCreatedOrPending(ItemInfo.uniq_id) == false then
    self.PendingCreateObjects[ItemInfo.uniq_id] = ItemInfo
  end
end

function s_BW_CO_DynamicCollectionSystem:CreateCollectionObject(ItemInfo)
  _SP.SPUtil.BeginProfile("DynamicCollectionSystem_CreateCollectionObject")
  if Util.IsDestroyedStatus(ItemInfo.status) then
    return nil
  end
  local CollectionConfig = self.CollectionObjectTable[ItemInfo.cfg_id]
  if nil ~= CollectionConfig and Util.IsCollectedStatus(ItemInfo.status) and CollectionConfig.AutoDestroy == true then
    return nil
  end
  local ClientConfig = self.WorldClientDataTable[ItemInfo.from_id]
  local instance = self.Recycler:AllocateInstance()
  local InteractingObjectSystem = self:GetInteractingObjectSystem()
  instance:Initialize(ItemInfo, ClientConfig, InteractingObjectSystem)
  instance.Delegate_OnEnterOperateState:Bind(self, self.OnCollectObjEnterOperateState)
  instance.Delegate_OnEnterDestroyState:Bind(self, self.OnCollectObjEnterDestroyState)
  instance.Delegate_OnStartSpawnFly:Bind(self, self.OnCollectObjStartSpawnFly)
  self:OnNewItemCreated(ItemInfo.uniq_id, instance)
  _SP.SPUtil.EndProfile()
  return instance
end

function s_BW_CO_DynamicCollectionSystem:OnNewItemCreated(uuid, NewItem)
  if nil ~= NewItem then
    self.CollectionObjList[uuid] = NewItem
    if NewItem.RadarID > 0 then
      self.RadarObjList[uuid] = NewItem
    end
    local CollectionSystem = self:GetCollectionSystem()
    if CollectionSystem.ShouldLockAllInstances == true and CollectionSystem.InWantedPoster == false then
      self:LockSingleObject(NewItem)
    end
  end
end

function s_BW_CO_DynamicCollectionSystem:DestroyObjectInternal(uuid, clearData)
  if self.PendingCreateObjects[uuid] ~= nil then
    self.PendingCreateObjects[uuid] = nil
  end
  local IsOperateExceedLimit = false
  if nil ~= self.CollectionObjList[uuid] then
    local CollectionObj = self.CollectionObjList[uuid]
    IsOperateExceedLimit = CollectionObj.OperateExceedLimit
    self.Recycler:ReleaseInstance(CollectionObj)
    self.CollectionObjList[uuid] = nil
    self.RadarObjList[uuid] = nil
    self.PendingLockObjects[uuid] = nil
  end
  if nil ~= self.SpawnFlyTimers[uuid] then
    self.SpawnFlyTimers[uuid] = nil
  end
  if nil ~= self.CollectFlyingObjIDs[uuid] then
    self.CollectFlyingObjIDs[uuid] = nil
  end
  if true == IsOperateExceedLimit then
  end
  if clearData and false == IsOperateExceedLimit then
    self:RemoveServerItem(uuid)
  end
  self.Recycler:ClearPendingForceDestroy(uuid)
end

function s_BW_CO_DynamicCollectionSystem:ScheduleDestroy(uuid, clearData)
  self.Recycler:ScheduleDestroy(uuid, clearData)
end

function s_BW_CO_DynamicCollectionSystem:AddPendingCreate(instance)
  table.insert(self.PendingCreateObjectList, instance)
end

function s_BW_CO_DynamicCollectionSystem:CreateCollectionObjectInternal()
  if #self.PendingCreateObjectList <= 0 then
    return
  end
  for _, Object in ipairs(self.PendingCreateObjectList) do
    if nil ~= Object then
      Object:CreateCollectionObject()
    end
  end
  self.PendingCreateObjectList = {}
end

function s_BW_CO_DynamicCollectionSystem:GetInteractingObjectSystem()
  if self.CachedInteractingObjectSystem ~= nil then
    return self.CachedInteractingObjectSystem
  end
  local InteractingSubModule = self.ParentSubModule.MainModule:GetSubModule("InteractingObjectSubModule")
  if nil ~= InteractingSubModule then
    self.CachedInteractingObjectSystem = InteractingSubModule:GetSubModuleSystem("ObjectLoaderSystem")
  end
  return self.CachedInteractingObjectSystem
end

function s_BW_CO_DynamicCollectionSystem:OnCoreTick(DeltaTime)
  if self.ParentSubModule:IsGlobalSystemPauseActive(UE.ESPGameSystemPauseType.UIOpen) then
    return
  end
  self:CreateCollectionObjectInternal()
  local fromType = SubModuleConfig.EnmCollectionFromType
  local retainedCandidates = {}
  for uuid, item in pairs(self.PendingDynamicCandidates) do
    if self:IsCreatedOrPending(uuid) == false then
      if item.from_type == fromType.ECOLLECT_FROM_BATTLE then
        if self:CanCreateBattleCO(item) then
          self:TryCreateObject(item)
        else
          retainedCandidates[uuid] = item
        end
      else
        self:TryCreateObject(item)
      end
    end
  end
  self.PendingDynamicCandidates = retainedCandidates
  for uuid, timer in pairs(self.SpawnFlyTimers) do
    self.SpawnFlyTimers[uuid] = timer - DeltaTime
    if self.SpawnFlyTimers[uuid] < -SubModuleConfig.FlyTime * 5 then
      self:LogWarn(string.format("Battle Collect object %d has not been auto collected within %f seconds!", uuid, -self.SpawnFlyTimers[uuid]))
      self.SpawnFlyTimers[uuid] = nil
    elseif self.SpawnFlyTimers[uuid] <= 0 and nil ~= self.CollectionObjList[uuid] then
      self.CollectionObjList[uuid]:TryAutoCollect()
      local DistToPlayer = self.CollectionObjList[uuid]:GetDistanceToPlayer()
      if DistToPlayer <= SubModuleConfig.AutoOperateFlyRange and self.AutoCollectFlyCount < SubModuleConfig.AutoOperateFlyNum then
        self.AutoCollectFlyCount = self.AutoCollectFlyCount + 1
        self.CollectionObjList[uuid]:SetEnableCollectFly()
        self.CollectFlyingObjIDs[uuid] = true
      end
    end
  end
  if nil ~= next(self.CollectFlyingObjIDs) then
    local RoleManagerModule = _SP.ModuleManager:GetSubModule("RoleManager")
    if nil ~= RoleManagerModule then
      local X, Y, Z = RoleManagerModule:GetCurrentCharacterLocation()
      local luaPlayerLocation = _SP.BaseType.FVector:new(X, Y, Z)
      for uuid, _ in pairs(self.CollectFlyingObjIDs) do
        if nil ~= self.CollectionObjList[uuid] then
          self.CollectionObjList[uuid]:UpdateCollectFlyLocation(luaPlayerLocation)
        end
      end
    else
      self:LogWarn("Update Flying objects RoleManagerModule is nil")
    end
  else
    self.AutoCollectFlyCount = 0
  end
  self.Recycler:Tick(DeltaTime)
  local SpawnedObjectNum = 0
  for uuid, Item in pairs(self.PendingCreateObjects) do
    local SpawnedObject = self:CreateCollectionObject(Item)
    self.PendingCreateObjects[uuid] = nil
    if nil ~= SpawnedObject then
      SpawnedObjectNum = SpawnedObjectNum + 1
      if SpawnedObjectNum >= SubModuleConfig.SpawnQueueSize then
        break
      end
    end
  end
  if SpawnedObjectNum > 0 then
  end
end

function s_BW_CO_DynamicCollectionSystem:CanCreateBattleCO(ItemInfo)
  if self.CollectionObjectTable == nil then
    return true
  end
  local config = self.CollectionObjectTable[ItemInfo.cfg_id]
  if nil == config then
    return true
  end
  if config.CollectionType == SubModuleConfig.EnmCollectionType.CHEST and _SP.WorldStateSystem:GetCurrentWorldState() ~= UE.EWorldState.EWS_Normal then
    return false
  end
  return true
end

function s_BW_CO_DynamicCollectionSystem:RequeueRetainedBattleCandidates()
  for uuid, item in pairs(self.DynamicBattleServerItemMap) do
    if self:IsCreatedOrPending(uuid) == false then
      self.PendingDynamicCandidates[uuid] = item
    end
  end
end

function s_BW_CO_DynamicCollectionSystem:ClearSpawnFlyTimer(InServerID)
  self.SpawnFlyTimers[InServerID] = nil
end

function s_BW_CO_DynamicCollectionSystem:OnCollectObjEnterDestroyState(InServerID)
  self:Log(string.format("OnCollectObjEnterDestroyState Obj:%d", InServerID))
  local tempCO = self.CollectionObjList[InServerID]
  if nil ~= tempCO then
    if tempCO.AutoDestroy == true then
      tempCO.Delegate_OnEnterDestroyState:UnBind()
      self:ScheduleDestroy(InServerID, true)
    end
  else
    self:LogWarn(string.format("OnCollectObjEnterDestroyState Obj:%d is nil", InServerID))
  end
end

function s_BW_CO_DynamicCollectionSystem:OnCollectObjStartSpawnFly(InServerID)
  if self.DynamicBattleServerItemMap[InServerID] ~= nil then
    self.SpawnFlyTimers[InServerID] = SubModuleConfig.FlyTime
  end
  if nil ~= self.CollectionObjList[InServerID] then
    self.CollectionObjList[InServerID].Delegate_OnStartSpawnFly:UnBind()
  end
end

function s_BW_CO_DynamicCollectionSystem:UpdateCollectionObjectInfo(uuid, itemInfo)
  if not self:IsDynamicItem(itemInfo) then
    return
  end
  self:UpdateServerItemData(uuid, itemInfo)
  if self.CollectionObjList[uuid] ~= nil then
    local tmp_co = self.CollectionObjList[uuid]
    if nil ~= tmp_co then
      if Util.IsCollectedStatus(itemInfo.status) and tmp_co.AutoDestroy == true then
        tmp_co:RefreshCollectionItemInfo(itemInfo)
        self.Recycler:ScheduleForceDestroy(uuid, SubModuleConfig.ForceDestroyTime)
      elseif Util.IsDestroyedStatus(itemInfo.status) then
        self:DestroyObjectInternal(uuid, true)
      else
        tmp_co:RefreshCollectionItemInfo(itemInfo)
      end
    end
  end
end

function s_BW_CO_DynamicCollectionSystem:OperateCollectionObjectInfo(uuid, itemInfo)
  if not self:IsDynamicItem(itemInfo) then
    return
  end
  self:UpdateServerItemData(uuid, itemInfo)
  if self.CollectionObjList[uuid] ~= nil then
    local tmp_co = self.CollectionObjList[uuid]
    if nil ~= tmp_co then
      if Util.IsCompletedStatus(itemInfo.status) and tmp_co.AutoDestroy == true then
        tmp_co:OperateCollectionItemInfo(itemInfo)
        self.Recycler:ScheduleForceDestroy(uuid, SubModuleConfig.ForceDestroyTime)
      else
        tmp_co:OperateCollectionItemInfo(itemInfo)
      end
    end
  end
end

function s_BW_CO_DynamicCollectionSystem:OnOperateExceedLimit(uuid)
  if not self:IsOwnedUUID(uuid) then
    return
  end
  if self.CollectionObjList[uuid] ~= nil then
    self.CollectionObjList[uuid]:SetOperateExceedLimit()
  end
  self.Recycler:ScheduleForceDestroy(uuid, 5)
end

function s_BW_CO_DynamicCollectionSystem:OnOperateFailed(uuid)
  if not self:IsOwnedUUID(uuid) then
    return
  end
  if self.CollectFlyingObjIDs[uuid] ~= nil then
    self.CollectFlyingObjIDs[uuid] = nil
  end
  if nil ~= self.CollectionObjList[uuid] then
    self.CollectionObjList[uuid]:ResetOnOperateFailed()
    self.CollectionObjList[uuid].Delegate_OnEnterOperateState:Bind(self, self.OnCollectObjEnterOperateState)
  end
end

function s_BW_CO_DynamicCollectionSystem:OnOperateServerFail(uuid)
  if not self:IsOwnedUUID(uuid) then
    return
  end
  if self.CollectionObjList[uuid] ~= nil then
    local tmp_co = self.CollectionObjList[uuid]
    tmp_co:ReturnToPreviousStateOnFaild()
    tmp_co.Delegate_OnEnterOperateState:Bind(self, self.OnCollectObjEnterOperateState)
  end
end

function s_BW_CO_DynamicCollectionSystem:OnRetryPendingOperateObject(InServerID)
  if self:IsOwnedUUID(InServerID) then
    self:OnCollectObjEnterOperateState(InServerID)
  end
end

function s_BW_CO_DynamicCollectionSystem:OnCollectObjEnterOperateState(InServerID)
  self:Log(string.format("Try Claim Collect Obj:%d", InServerID))
  self:ClearSpawnFlyTimer(InServerID)
  local CollectionObject = self.CollectionObjList[InServerID]
  if nil == CollectionObject then
    self:GetCollectionSystem():ClearPendingOperateObject(InServerID)
    self:LogWarn(string.format("OnCollectObjEnterOperateState Obj:%d is nil", InServerID))
    return
  end
  local UISystem = self:GetUISystem()
  if nil ~= UISystem and UISystem:TryOpenRedeemRewardUI(CollectionObject) then
    return
  end
  self:GetCollectionSystem():Send_CS_COLLECTION_OPERATE_Req(CollectionObject)
end

function s_BW_CO_DynamicCollectionSystem:LockAllObjects()
  for _, v in pairs(self.CollectionObjList) do
    if v:IsNeedLock() == true then
      self:LockSingleObject(v)
    end
  end
end

function s_BW_CO_DynamicCollectionSystem:UnlockAllObjects()
  for _, v in pairs(self.PendingLockObjects) do
    if nil ~= v then
      v:TryUnLockObject()
    end
  end
  self.PendingLockObjects = {}
end

function s_BW_CO_DynamicCollectionSystem:LockSingleObject(Object)
  if nil ~= Object and Object:TryLockObject() then
    self.PendingLockObjects[Object.ServerID] = Object
  end
end

function s_BW_CO_DynamicCollectionSystem:OnGlobalHide(bHide)
  if bHide then
    for _, v in pairs(self.CollectionObjList) do
      if nil ~= v then
        v:DeActiveObject()
      end
    end
  else
    for _, v in pairs(self.CollectionObjList) do
      if nil ~= v then
        v:ActiveObject()
      end
    end
  end
end

function s_BW_CO_DynamicCollectionSystem:GetNearestCandidate()
  local ResultTrans, MinDist
  for _, v in pairs(self.CollectionObjList) do
    if nil ~= v and v:IsAvailable() == true then
      local Dist = v:GetDistanceToPlayer()
      if Dist >= 0 and (nil == MinDist or MinDist > Dist) then
        MinDist = Dist
        ResultTrans = v:GetObjectTransform()
      end
    end
  end
  return ResultTrans, MinDist
end

function s_BW_CO_DynamicCollectionSystem:GetNearestRadarCandidate()
  local ResultInstanceID, MinDist
  for _, v in pairs(self.RadarObjList) do
    if nil ~= v and v:IsAvailable() == true then
      local Dist = v:GetDistanceToPlayer()
      if Dist >= 0 and (nil == MinDist or MinDist > Dist) then
        MinDist = Dist
        ResultInstanceID = v:GetInteractingObjectInstanceID()
      end
    end
  end
  return ResultInstanceID, MinDist
end

function s_BW_CO_DynamicCollectionSystem:GetObjTransformByLocateID(InLocateID)
  for _, v in pairs(self.CollectionObjList) do
    if nil ~= v and v.FromID == InLocateID then
      return v:GetObjectTransform()
    end
  end
  for _, v in pairs(self.DynamicTaskServerItemMap) do
    if nil ~= v and v.from_id == InLocateID then
      return _SP.TypeConversion.NewTransform(_SP.BaseType.FVector:new(v.location.x, v.location.y, v.location.z), _SP.BaseType.FRotator:new(0, 0, 0))
    end
  end
  return nil
end

function s_BW_CO_DynamicCollectionSystem:GetCollectionObjByUUID(uuid)
  return self.CollectionObjList[uuid]
end

function s_BW_CO_DynamicCollectionSystem:SpawnCollectObjDropChest(InChestTemplateID)
  local ChestTemplateID = InChestTemplateID or 204
  local fromType = SubModuleConfig.EnmCollectionFromType
  local status = SubModuleConfig.EnmCollectionStatus
  local SpawnX, SpawnY, SpawnZ = 0, 0, 0
  local RoleManagerModule = _SP.ModuleManager:GetSubModule("RoleManager")
  if nil ~= RoleManagerModule then
    SpawnX, SpawnY, SpawnZ = RoleManagerModule:GetCurrentCharacterLocation()
  end
  local testUniqueID = Util.DYNAMIC_BEGIN_UID + math.random(1, 999999)
  local mockBattleItem = {
    uniq_id = testUniqueID,
    cfg_id = ChestTemplateID,
    status = status.ECS_CAN_COLLECT,
    status_time = 0,
    block_id = 0,
    location = {
      x = SpawnX + 200,
      y = SpawnY,
      z = SpawnZ
    },
    rotation = {
      roll = 0,
      pitch = 0,
      yaw = 0
    },
    from_type = fromType.ECOLLECT_FROM_BATTLE,
    from_id = 0,
    from_location = {
      x = SpawnX,
      y = SpawnY,
      z = SpawnZ
    }
  }
  self:AddServerItem(mockBattleItem)
  self:TryCreateObject(self.DynamicBattleServerItemMap[testUniqueID])
  local createdObj = self:CreateCollectionObject(self.PendingCreateObjects[testUniqueID])
  self.PendingCreateObjects[testUniqueID] = nil
  if nil ~= createdObj then
    self:Log(string.format("SpawnDropChest success, cfg_id=%d, uniq_id=%d", ChestTemplateID, testUniqueID))
  else
    self:LogWarn(string.format("SpawnDropChest failed, cfg_id=%d", ChestTemplateID))
  end
  return nil ~= createdObj
end

function s_BW_CO_DynamicCollectionSystem:Log(LogString)
  _SP.Logger.LogWithGFrameNumber(LogPrefixStr .. " " .. LogString)
end

function s_BW_CO_DynamicCollectionSystem:LogWarn(LogString)
  _SP.Logger.LogWarn(LogPrefixStr .. " " .. LogString)
end

function s_BW_CO_DynamicCollectionSystem:LogError(LogString)
  _SP.Logger.LogError(LogPrefixStr .. " " .. LogString)
end

return s_BW_CO_DynamicCollectionSystem
