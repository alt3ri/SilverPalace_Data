local s_InteractingObject_ObjectLoader = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local SubModuleConfig = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/SMC_BW_InteractingObject")

function s_InteractingObject_ObjectLoader:OnConstruct()
  self.LoadingHandleList = {}
  self.ObjectHandleList = {}
  self.InteractingTypeConfigMap = {}
  self.NextInteractingObjectID = 1
  self.PendingCreateQueue = {}
  self.CreateCountPerFrame = SubModuleConfig.CreateCountPerFrameInLoading
  self.ObjectHandlePoolSize = SubModuleConfig.ObjectHandlePoolSize
  self.ObjectHandlePoolRecycleFrame = SubModuleConfig.ObjectHandlePoolRecycleFrame
  self.PendingRecycleQueue = {}
  self.PendingLoadQueue = {}
  self.LoadCountPerFrame = SubModuleConfig.LoadCountPerFrameInLoading
  self.LoadObjectHandlePoolSize = SubModuleConfig.LoadObjectHandlePoolSize
  local ScalePlatform = _SP.DynamicScaleSystem:GetScalePlatform()
  if ScalePlatform == _SP.CommonEnumType.EDynamicScalePlatform.Mobile then
    self.IsMobilePlatform = true
  else
    self.IsMobilePlatform = false
  end
  self:InitializeObjectHandlePool()
  self:InitializeLoadObjectHandlePool()
end

function s_InteractingObject_ObjectLoader:OnInitialize(WaitingList)
  self.RegisterHandle_Destroyed = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnDestroyInteractingObjectFinish, self, self.OnInteractingObjectDestroyed)
  local InteractingObjectManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UInteractingObjectManager.StaticClass())
  if nil == InteractingObjectManager then
    return
  end
  InteractingObjectManager.bIsPrintLog = false
  self.InteractingObjectSystemBlackList = _SP.TypeConversion.toLuaTArray(InteractingObjectManager:GetSystemBlackList())
  local ScalePlatform = _SP.DynamicScaleSystem:GetScalePlatform()
  local ScaleLevel = _SP.DynamicScaleSystem:GetCurrentScaleLevel()
  InteractingObjectManager:SetCurrentPlatform(ScalePlatform)
  InteractingObjectManager:SetCurrentScaleLevel(ScaleLevel)
end

function s_InteractingObject_ObjectLoader:OnActive(WaitingList)
  self.CreateCountPerFrame = SubModuleConfig.CreateCountPerFrame
  self.LoadCountPerFrame = SubModuleConfig.LoadCountPerFrame
end

function s_InteractingObject_ObjectLoader:OnUnInitialize()
  _SP.CppEventCenter:UnRegisterCppEvent(self.RegisterHandle_Destroyed)
end

function s_InteractingObject_ObjectLoader:OnCoreTick()
  if #self.PendingCreateQueue > self.CreateCountPerFrame then
    self:SortPendingCreateQueueByDistance()
  end
  local createdCount = 0
  while createdCount < self.CreateCountPerFrame and #self.PendingCreateQueue > 0 do
    local ObjectHandle = table.remove(self.PendingCreateQueue, 1)
    self:CreateInteractingObject_Internal(ObjectHandle)
    createdCount = createdCount + 1
  end
  local loadedCount = 0
  while loadedCount < self.LoadCountPerFrame and #self.PendingLoadQueue > 0 do
    local ObjectHandle = table.remove(self.PendingLoadQueue, 1)
    ObjectHandle:RequestAsyncLoadAsset()
    loadedCount = loadedCount + 1
  end
  for i = #self.PendingRecycleQueue, 1, -1 do
    local ObjectHandle = self.PendingRecycleQueue[i]
    ObjectHandle.RecycleFrame = ObjectHandle.RecycleFrame - 1
    if ObjectHandle.RecycleFrame <= 0 then
      self:ReturnObjectHandleToPool(ObjectHandle)
      table.remove(self.PendingRecycleQueue, i)
    end
  end
end

function s_InteractingObject_ObjectLoader:SortPendingCreateQueueByDistance()
  local RoleManager = self:GetOtherSubModule("RoleManager")
  if nil == RoleManager then
    return
  end
  local PlayerX, PlayerY = RoleManager:GetCharacterLocation()
  local PendingCreateQueue = self.PendingCreateQueue
  for Index = 1, #PendingCreateQueue do
    local ObjectHandle = PendingCreateQueue[Index]
    if nil ~= ObjectHandle.SpawnLocationX then
      local DeltaX = ObjectHandle.SpawnLocationX - PlayerX
      local DeltaY = ObjectHandle.SpawnLocationY - PlayerY
      ObjectHandle.SortDistanceSquared = DeltaX * DeltaX + DeltaY * DeltaY
    else
      ObjectHandle.SortDistanceSquared = math.huge
    end
  end
  table.sort(PendingCreateQueue, function(Left, Right)
    if Left.SortDistanceSquared ~= Right.SortDistanceSquared then
      return Left.SortDistanceSquared < Right.SortDistanceSquared
    end
    return Left.InteractingObjectInstanceID < Right.InteractingObjectInstanceID
  end)
end

function s_InteractingObject_ObjectLoader:OnClear(WaitingList)
  for k, v in pairs(self.LoadingHandleList) do
    v:OnUnInitialize()
  end
  for k, v in pairs(self.ObjectHandleList) do
    _SP.Logger.LogWithGFrameNumber("s_InteractingObject_ObjectLoader:OnClear DestroyInteractingObject InteractingObjectInstanceID : %s InteractingObjectTypeID : %s", tostring(k), tostring(v.InteractingTypeID))
    v:DestroyInteractingObject()
  end
  self.PendingCreateQueue = {}
  self.PendingLoadQueue = {}
end

function s_InteractingObject_ObjectLoader:LoadInteractingObject(InteractingObjectTypeID, ModuleName)
  local InteractingObjectConfig = self:GetInteractingObjectConfig(InteractingObjectTypeID, ModuleName)
  if nil == InteractingObjectConfig then
    return nil
  end
  local ClassPath = "Module/MainModule_BigWorld/SM_BW_InteractingObject/ModuleSystem/lt_BW_InteractingObject_LoadingHandle"
  local StateLoaderPath = InteractingObjectConfig.StateLoaderPath
  local ActorLoadPath = InteractingObjectConfig.ActorLoadPath
  local HeavyType = InteractingObjectConfig.HeavyType
  local LoadingHandle = self:GetLoadObjectHandleFromPool()
  LoadingHandle:InitLoadInfo(StateLoaderPath, ActorLoadPath, InteractingObjectTypeID, InteractingObjectConfig.InteractingTypeID, self, HeavyType, ModuleName)
  self.LoadingHandleList[InteractingObjectTypeID] = LoadingHandle
  table.insert(self.PendingLoadQueue, LoadingHandle)
  return LoadingHandle
end

function s_InteractingObject_ObjectLoader:GetTargetObjectHandle(InteractingObjectInstanceID)
  return self.ObjectHandleList[InteractingObjectInstanceID]
end

function s_InteractingObject_ObjectLoader:CreateInteractingObject(InteractingObjectTypeID, InteractingObjectTransform, LoadingHandle, StartState, bAutoActive, HeavyType, ModuleName, PlotActorID)
  local InteractingObjectManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UInteractingObjectManager.StaticClass())
  if nil ~= InteractingObjectManager then
    local ActorAsset = LoadingHandle.LoadedObject_Actor
    local StateAsset = LoadingHandle.LoadedObject_State
    local InstanceID = self:GenerateInteractingObjectInstanceID()
    local ObjectHandle = self:GetObjectHandleFromPool()
    ObjectHandle:InitSpawnInfo(InteractingObjectTypeID, StateAsset, ActorAsset, InteractingObjectTransform, StartState)
    local SpawnTranslation
    if nil ~= InteractingObjectTransform then
      SpawnTranslation = InteractingObjectTransform.Translation
    end
    ObjectHandle.SpawnLocationX = nil ~= SpawnTranslation and SpawnTranslation.X or nil
    ObjectHandle.SpawnLocationY = nil ~= SpawnTranslation and SpawnTranslation.Y or nil
    ObjectHandle:InitObjectInfo(InstanceID, LoadingHandle, self.SubModuleConfig, self, bAutoActive, HeavyType)
    ObjectHandle.PlotActorID = PlotActorID or 0
    self.ObjectHandleList[InstanceID] = ObjectHandle
    if PlotActorID and PlotActorID > 0 and PlotActorID ~= (LoadingHandle.PlotActorID or 0) then
      InteractingObjectManager:StartLoadPlotActor(ActorAsset, PlotActorID, ModuleName, InteractingObjectTypeID)
    end
    table.insert(self.PendingCreateQueue, ObjectHandle)
    return ObjectHandle
  end
  return nil
end

function s_InteractingObject_ObjectLoader:CreateInteractingObject_Internal(ObjectHandle)
  if nil == ObjectHandle then
    return
  end
  if ObjectHandle.bMarkedAsDestroy == true then
    if true == SubModuleConfig.bEnableDebug then
      _SP.Logger.Log("s_InteractingObject_ObjectLoader:CreateInteractingObject_Internal bMarkedAsDestroy %s : " .. tostring(ObjectHandle.InteractingObjectTypeID))
    end
    return
  end
  local InteractingObjectManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UInteractingObjectManager.StaticClass())
  if nil ~= InteractingObjectManager then
    InteractingObjectManager:CreateInteractingEntry_ByInstanceID(ObjectHandle.InteractingObjectInstanceID, ObjectHandle.InteractingObjectTypeID, ObjectHandle.StateAsset, ObjectHandle.ActorAsset, ObjectHandle.InteractingObjectTransform, ObjectHandle.StartState, ObjectHandle.PlotActorID or 0)
  end
end

function s_InteractingObject_ObjectLoader:GetInteractingObjectConfig(InteractingObjectTypeID, ModuleName)
  if self.InteractingTypeConfigMap[InteractingObjectTypeID] ~= nil then
    return self.InteractingTypeConfigMap[InteractingObjectTypeID]
  end
  local TableTypeID_Entry = _SP.DataManager.DBConfig.TableType.C_InteractingObjectEntryTable
  local InteractingTypeConfig = _SP.DataManager:GetTableRowByID(TableTypeID_Entry, InteractingObjectTypeID)
  if nil == InteractingTypeConfig then
    _SP.Logger.LogCfgError("TableTypeID_Entry", InteractingObjectTypeID, nil, "s_InteractingObject_ObjectLoader:GetInteractingObjectConfig InteractingObjectTypeID : %s can not found in Config", tostring(InteractingObjectTypeID))
    return nil
  end
  local TableTypeID_ObjectType = _SP.DataManager.DBConfig.TableType.C_InteractingObjectTypeTable
  local TableTypeID_ActorType = _SP.DataManager.DBConfig.TableType.C_InteractingActorTypeTable
  local StateLoaderTypeID = InteractingTypeConfig.StateLoaderTypeID
  local InteractingActorTypeID = InteractingTypeConfig.InteractingActorTypeID
  local HeavyType = InteractingTypeConfig.HeavyType
  local StateLoaderConfig = _SP.DataManager:GetTableRowByID(TableTypeID_ObjectType, StateLoaderTypeID)
  if nil == StateLoaderConfig then
    _SP.Logger.LogCfgError("TableTypeID_ObjectType", StateLoaderTypeID, nil, "s_InteractingObject_ObjectLoader:GetInteractingObjectConfig StateLoaderConfig is nil InteractingObjectTypeID : %s , StateLoaderTypeID : %s", tostring(InteractingActorTypeID), tostring(StateLoaderTypeID))
    return
  end
  local InteractingActorConfig = _SP.DataManager:GetTableRowByID(TableTypeID_ActorType, InteractingActorTypeID)
  if nil == InteractingActorConfig then
    _SP.Logger.LogCfgError("TableTypeID_ActorType", InteractingActorTypeID, nil, "s_InteractingObject_ObjectLoader:GetInteractingObjectConfig InteractingActorConfig is nil InteractingObjectTypeID : %s , InteractingActorTypeID : %s", tostring(InteractingActorTypeID), tostring(StateLoaderTypeID))
    return
  end
  local StateLoaderPath = StateLoaderConfig.StateLoaderPath
  local ActorPath = InteractingActorConfig.TargetActorPath
  if self.IsMobilePlatform == true then
    local MobileActorPath = InteractingActorConfig.MobileTargetActorPath
    if nil ~= MobileActorPath and #MobileActorPath > 0 then
      ActorPath = MobileActorPath
    end
  end
  if true == self.ParentSubModule.bReplaceAllInteractingActor then
    _SP.Logger.LogWithGFrameNumber("s_InteractingObject_ObjectLoader:GetInteractingObjectConfig Replace InteractingActorPath : %s", tostring(ActorPath))
    ActorPath = "/Game/InteractableObjectActor/Base/BP_InteractableActorDefault_SingleActor.BP_InteractableActorDefault_SingleActor_C"
  end
  if nil ~= self.InteractingObjectSystemBlackList and self.InteractingObjectSystemBlackList:Contains(ModuleName) then
    _SP.Logger.LogWithGFrameNumber("s_InteractingObject_ObjectLoader:GetInteractingObjectConfig Replace InteractingActorPath : %s", tostring(ActorPath))
    ActorPath = "/Game/InteractableObjectActor/Base/BP_InteractableActorDefault_SingleActor.BP_InteractableActorDefault_SingleActor_C"
  end
  self.InteractingTypeConfigMap[InteractingObjectTypeID] = {
    InteractingObjectTypeID = InteractingObjectTypeID,
    StateLoaderPath = StateLoaderPath,
    ActorLoadPath = ActorPath,
    HeavyType = HeavyType,
    InteractingActorTypeID = InteractingActorTypeID
  }
  return self.InteractingTypeConfigMap[InteractingObjectTypeID]
end

function s_InteractingObject_ObjectLoader:GetInteractingStartState(InteractingObjectInstanceID)
  local ActorInfo = UE.UInteractingObjectManager.GetInterActingObjectInfo_CPP(_SP.GetWorld(), InteractingObjectInstanceID)
  if nil ~= ActorInfo then
    if nil == ActorInfo.StartState then
      return 0
    else
      return ActorInfo.StartState or 0
    end
  end
end

function s_InteractingObject_ObjectLoader:GetInteractingBIsAutoActive(InteractingObjectInstanceID)
  if self.ObjectHandleList[InteractingObjectInstanceID] ~= nil then
    return self.ObjectHandleList[InteractingObjectInstanceID].bAutoActive
  end
end

function s_InteractingObject_ObjectLoader:GetInteractingModuleName(InteractingObjectInstanceID)
  if self.ObjectHandleList[InteractingObjectInstanceID] ~= nil then
    return self.ObjectHandleList[InteractingObjectInstanceID].ModuleName
  end
end

function s_InteractingObject_ObjectLoader:GetInteractingObjectProperty(InteractingObjectInstanceID, PropertyName)
  if self.ObjectHandleList[InteractingObjectInstanceID] ~= nil then
    return self.ObjectHandleList[InteractingObjectInstanceID][PropertyName]
  end
end

function s_InteractingObject_ObjectLoader:GetInteractingObjectHeavyType(InteractingObjectInstanceID)
  if self.ObjectHandleList[InteractingObjectInstanceID] ~= nil then
    return self.ObjectHandleList[InteractingObjectInstanceID].HeavyType
  end
end

function s_InteractingObject_ObjectLoader:GenerateInteractingObjectInstanceID()
  self.NextInteractingObjectID = self.NextInteractingObjectID + 1
  return self.NextInteractingObjectID
end

function s_InteractingObject_ObjectLoader:InitializeObjectHandlePool()
  local ClassPath = "Module/MainModule_BigWorld/SM_BW_InteractingObject/ModuleSystem/lt_BW_InteractingObject_ObjectHandle"
  self.ObjectHandlePool = {}
  for i = 1, self.ObjectHandlePoolSize do
    local handle = _SP.MakeClass(ClassPath).New()
    table.insert(self.ObjectHandlePool, handle)
  end
end

function s_InteractingObject_ObjectLoader:GetObjectHandleFromPool()
  if #self.ObjectHandlePool > 0 then
    return table.remove(self.ObjectHandlePool)
  else
    return _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_InteractingObject/ModuleSystem/lt_BW_InteractingObject_ObjectHandle").New()
  end
end

function s_InteractingObject_ObjectLoader:ReturnObjectHandleToPool(handle)
  table.insert(self.ObjectHandlePool, 1, handle)
end

function s_InteractingObject_ObjectLoader:OnInteractingObjectDestroyed(InteractingObjectID)
  if self.ObjectHandleList[InteractingObjectID] ~= nil then
    local ObjectHandle = self.ObjectHandleList[InteractingObjectID]
    ObjectHandle.RecycleFrame = self.ObjectHandlePoolRecycleFrame
    table.insert(self.PendingRecycleQueue, ObjectHandle)
    self.ObjectHandleList[InteractingObjectID] = nil
  end
end

function s_InteractingObject_ObjectLoader:InitializeLoadObjectHandlePool()
  local ClassPath = "Module/MainModule_BigWorld/SM_BW_InteractingObject/ModuleSystem/lt_BW_InteractingObject_LoadingHandle"
  self.LoadObjectHandlePool = {}
  for i = 1, self.LoadObjectHandlePoolSize do
    local handle = _SP.MakeClass(ClassPath).New()
    table.insert(self.LoadObjectHandlePool, handle)
  end
end

function s_InteractingObject_ObjectLoader:GetLoadObjectHandleFromPool()
  if #self.LoadObjectHandlePool > 0 then
    return table.remove(self.LoadObjectHandlePool)
  else
    return _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_InteractingObject/ModuleSystem/lt_BW_InteractingObject_LoadingHandle").New()
  end
end

function s_InteractingObject_ObjectLoader:ReturnLoadObjectHandleToPool(handle)
  table.insert(self.LoadObjectHandlePool, 1, handle)
end

return s_InteractingObject_ObjectLoader
