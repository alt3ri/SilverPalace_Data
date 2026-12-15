local HouseItemInstanceTemplate = require("Module/CommonSubModule/SubModule_HouseRegion/Instance/lt_CSM_HR_HouseItemInstance")
local s_CSM_HR_HouseContainerSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_HR_HouseContainerSystem:OnConstruct()
  _SP.Logger.Log(string.format("s_CSM_HR_HouseContainerSystem:OnConstruct"))
  self.DoorTag = "HouseDoor"
  self.ItemTablePrefix = "C_HouseItems"
  self.HouseContainerMap = {}
  self.HouseContainerIdLUT = {}
  self.HouseItemsIDLUT = {}
  self.ContainerInstances = {}
  self.WidgetInfoCheckingHouseItem = nil
  self.bLaunchHouseObserveUI = false
  self.PurchasingHouseID = 0
  self.OpeningHouseID = 0
  self.CoreTickHandle = nil
  self.SequencePlayEndHandle = nil
  self.PendingSpawnInstanceInfoList = {}
  self.SpawnLimitNumPerFrame = 10
  self.OnHouseSubStateChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnHouseObserveUILaunched = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.CheckBuyHouseFinishTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self.CheckBuyHouseFinishTimer:Bind(self, self.ForceFinishBuyHouse)
  self.CheckBuyHouseFinishTimer:Reset()
  self.OpenedFinishCallback = nil
  self.ContainerObjectPool = {}
  self:CreateContainerObjectPool()
  self.ItemObjectPool = {}
  self:CreateItemObjectPool()
end

function s_CSM_HR_HouseContainerSystem:OnInitialize(WaitingList)
  _SP.Logger.Log("s_CSM_HR_HouseContainerSystem:OnInitialize")
  local HouseSubModule = self.ParentSubModule:GetOtherSubModule("House")
  if HouseSubModule then
    self.OnUpdateHouseStateHandle = HouseSubModule:RegisterHouseV2ChangeStateDelegate(self, self.OnUpdateHouseState)
  end
  local ContainerTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HouseRegion)
  if ContainerTable then
    for _, ContainerData in pairs(ContainerTable) do
      if self.HouseContainerIdLUT[ContainerData.HouseId] ~= nil then
        _SP.Logger.LogCfgError("C_HouseRegion", ContainerData.HouseId, "HouseId", "s_CSM_HR_HouseContainerSystem:OnInitialize, House id are repeated, id=%s", tostring(ContainerData.HouseId))
      end
      self.HouseContainerIdLUT[ContainerData.HouseId] = ContainerData.ID
    end
  end
  local HouseItemTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HouseItems)
  if HouseItemTable then
    for _, HouseItemData in pairs(HouseItemTable) do
      local HouseItemID = HouseItemData.ID
      local ContainerID = HouseItemID // 100
      local HouseItemRecord = self.HouseItemsIDLUT[ContainerID]
      if not HouseItemRecord then
        HouseItemRecord = {}
        self.HouseItemsIDLUT[ContainerID] = HouseItemRecord
      end
      table.insert(HouseItemRecord, HouseItemID)
    end
  end
  local InstanceSystem = self.ParentSubModule.MainModule:GetSubModule("InstanceSystemModule")
  if nil ~= InstanceSystem then
    self.SystemNameIndex = UE.ESPLESystemType.HouseRegionEditMode
    self.InstanceStateChangeBindID = InstanceSystem:RegisterOnInstanceStateChangeEvent(self.SystemNameIndex, self, self.OnInstanceStateChange)
  end
  self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  self:InitDynamicScaleConfig()
  self.SystemStateObserver = self:GetOtherSubModule("SystemStateObserver")
  if self.SystemStateObserver then
    self.SystemStateObserverHandle = self.SystemStateObserver:RegisterOnFunctionalStateChanged(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.Billboard, self, self.OnStateObserverChanged)
  end
  self.OnWorldStateChangeHandle = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnWorldStateChange)
end

function s_CSM_HR_HouseContainerSystem:SetGlobalPause(bIsPause)
  if bIsPause then
    if self.CoreTickHandle ~= nil then
      _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
      self.CoreTickHandle = nil
    end
  elseif self.CoreTickHandle == nil then
    self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  end
end

function s_CSM_HR_HouseContainerSystem:OnUnInitialize()
  if self.CoreTickHandle ~= nil then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
  if nil ~= self.SequencePlayEndHandle then
    self:OnScenarioPlayEnd()
  end
  local InstanceSystem = self.ParentSubModule.MainModule:GetSubModule("InstanceSystemModule")
  if nil ~= InstanceSystem and nil ~= self.InstanceStateChangeBindID then
    InstanceSystem:UnRegisterOnInstanceStateChangeEvent(self.SystemNameIndex, self.InstanceStateChangeBindID)
    self.InstanceStateChangeBindID = nil
  end
  for _, Instance in pairs(self.ContainerInstances) do
    self:DestroyContainer(Instance.Id)
  end
  self.WidgetInfoCheckingHouseItem = nil
  if self.OnUpdateHouseStateHandle then
    local HouseSubModule = self.ParentSubModule:GetOtherSubModule("House")
    if HouseSubModule then
      HouseSubModule:UnRegisterHouseV2ChangeStateDelegate(self.OnUpdateHouseStateHandle)
      self.OnUpdateHouseStateHandle = nil
    end
  end
  self.PendingSpawnInstanceInfoList = {}
  if nil ~= self.SystemStateObserverHandle then
    self.SystemStateObserver = self:GetOtherSubModule("SystemStateObserver")
    self.SystemStateObserver:UnRegisterOnFunctionalStateChanged(self.SystemStateObserverHandle)
    self.SystemStateObserverHandle = nil
  end
  if nil ~= self.OnWorldStateChangeHandle then
    _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.OnWorldStateChangeHandle)
  end
  self.OnWorldStateChangeHandle = nil
  self.CheckBuyHouseFinishTimer:Reset()
  self.CheckBuyHouseFinishTimer = nil
end

function s_CSM_HR_HouseContainerSystem:CreateContainerObjectPool()
  for i = 1, self.ParentSubModule.SubModuleConfig.ContainerPoolSize do
    local Object = _SP.MakeClass(self.ParentSubModule.SubModuleConfig.HouseContainerInstanceLuaPath).New()
    table.insert(self.ContainerObjectPool, Object)
  end
end

function s_CSM_HR_HouseContainerSystem:GetContainerLuaObjectFromPool()
  if #self.ContainerObjectPool > 0 then
    return table.remove(self.ContainerObjectPool)
  else
    return _SP.MakeClass(self.ParentSubModule.SubModuleConfig.HouseContainerInstanceLuaPath).New()
  end
end

function s_CSM_HR_HouseContainerSystem:ReturnContainerLuaObjectToPool(Object)
  table.insert(self.ContainerObjectPool, 1, Object)
end

function s_CSM_HR_HouseContainerSystem:CreateItemObjectPool()
  for i = 1, self.ParentSubModule.SubModuleConfig.ItemPoolSize do
    local Object = _SP.MakeClass(self.ParentSubModule.SubModuleConfig.HouseItemInstanceLuaPath).New()
    table.insert(self.ItemObjectPool, Object)
  end
end

function s_CSM_HR_HouseContainerSystem:GetItemLuaObjectFromPool()
  if #self.ItemObjectPool > 0 then
    return table.remove(self.ItemObjectPool)
  else
    return _SP.MakeClass(self.ParentSubModule.SubModuleConfig.HouseItemInstanceLuaPath).New()
  end
end

function s_CSM_HR_HouseContainerSystem:ReturnItemLuaObjectToPool(Object)
  table.insert(self.ItemObjectPool, 1, Object)
end

function s_CSM_HR_HouseContainerSystem:InitDynamicScaleConfig()
  local SubModuleConfig = self.ParentSubModule.SubModuleConfig
  local ScalePlatform = _SP.DynamicScaleSystem:GetScalePlatform()
  local ScaleLevel = _SP.DynamicScaleSystem:GetCurrentScaleLevel()
  local LevelConfig
  local PlatformConfig = SubModuleConfig.DynamicScaleConfig[ScalePlatform]
  if nil ~= PlatformConfig then
    LevelConfig = PlatformConfig[ScaleLevel]
  end
  if nil == LevelConfig then
    LevelConfig = {
      LoadRadius = 6400,
      UnloadRadius = 7400,
      FrameCreateNum = 4,
      FrameDestroyNum = 4
    }
  end
  self.LoadRadius = LevelConfig.LoadRadius
  self.UnloadRadius = LevelConfig.UnloadRadius
  self.FrameCreateNum = LevelConfig.FrameCreateNum
  self.FrameDestroyNum = LevelConfig.FrameDestroyNum
  self.DistanceUnloadedContainers = {}
end

function s_CSM_HR_HouseContainerSystem:IsContainerInLoadRange(InContainerId, VisibilityModule)
  if not VisibilityModule then
    return true
  end
  local ContainerData = self:FindOrAddContainerData(InContainerId)
  if not ContainerData or not ContainerData.Position then
    return true
  end
  local IsVisible, _ = VisibilityModule:CheckStaticObjectVisibility(InContainerId, self.SystemNameIndex, ContainerData.Position.x, ContainerData.Position.y, ContainerData.Position.z, self.LoadRadius)
  return IsVisible
end

function s_CSM_HR_HouseContainerSystem:CheckContainerVisibility()
  local VisibilityModule = self.ParentSubModule.MainModule:GetSubModule("VisibilityModule")
  if nil == VisibilityModule then
    return
  end
  local PendingDestroyIds = {}
  for ContainerId, ContainerInstance in pairs(self.ContainerInstances) do
    if #PendingDestroyIds >= self.FrameDestroyNum then
      break
    end
    local HouseLocation = ContainerInstance:GetHouseLocation()
    if HouseLocation then
      local IsVisible, _ = VisibilityModule:CheckStaticObjectVisibility(ContainerId, self.SystemNameIndex, HouseLocation.x, HouseLocation.y, HouseLocation.z, self.UnloadRadius)
      if not IsVisible then
        PendingDestroyIds[#PendingDestroyIds + 1] = ContainerId
      end
    end
  end
  for _, ContainerId in ipairs(PendingDestroyIds) do
    local ContainerInstance = self.ContainerInstances[ContainerId]
    ContainerInstance:Destroy()
    self:ReturnContainerLuaObjectToPool(ContainerInstance)
    self.ContainerInstances[ContainerId] = nil
    self.DistanceUnloadedContainers[ContainerId] = true
  end
  local PendingCreateIds = {}
  for ContainerId, _ in pairs(self.DistanceUnloadedContainers) do
    if #PendingCreateIds >= self.FrameCreateNum then
      break
    end
    local ContainerData = self.HouseContainerMap[ContainerId]
    if ContainerData and ContainerData.Position then
      local IsVisible, _ = VisibilityModule:CheckStaticObjectVisibility(ContainerId, self.SystemNameIndex, ContainerData.Position.x, ContainerData.Position.y, ContainerData.Position.z, self.LoadRadius)
      if IsVisible then
        PendingCreateIds[#PendingCreateIds + 1] = ContainerId
      end
    end
  end
  for _, ContainerId in ipairs(PendingCreateIds) do
    self.DistanceUnloadedContainers[ContainerId] = nil
    self:CreateHouseContainerInstance(ContainerId)
  end
end

function s_CSM_HR_HouseContainerSystem:OnCoreTick(DeltaTime)
  if self.CheckBuyHouseFinishTimer then
    self.CheckBuyHouseFinishTimer:TickEvent(DeltaTime)
  end
  local SpawnCount = 0
  local VisibilityModule = self.ParentSubModule.MainModule:GetSubModule("VisibilityModule")
  for InstanceID, State in pairs(self.PendingSpawnInstanceInfoList) do
    SpawnCount = SpawnCount + 1
    if State ~= UE.ESPHouseItemState.Lock then
      if not self.DistanceUnloadedContainers[InstanceID] then
        if self:IsContainerInLoadRange(InstanceID, VisibilityModule) then
          self:CreateHouseContainerInstance(InstanceID)
        else
          self.DistanceUnloadedContainers[InstanceID] = true
        end
      end
      self.PendingSpawnInstanceInfoList[InstanceID] = nil
      if SpawnCount >= self.SpawnLimitNumPerFrame then
        break
      end
    end
  end
  self:CheckContainerVisibility()
  for _, ContainerInstance in pairs(self.ContainerInstances) do
    ContainerInstance:OnCoreTick(DeltaTime)
  end
end

function s_CSM_HR_HouseContainerSystem:OnWorldStateChange(FromWorldState, ToWorldState)
  if ToWorldState.EWS == UE.EWorldState.EWS_Fight then
    self:SetAllBillboardDisable(HouseItemInstanceTemplate.EDisableReason.InBattle, true)
  elseif FromWorldState.EWS == UE.EWorldState.EWS_Fight then
    self:SetAllBillboardDisable(HouseItemInstanceTemplate.EDisableReason.InBattle, false)
  end
end

function s_CSM_HR_HouseContainerSystem:OnStateObserverChanged(bDisable)
  self:SetAllBillboardDisable(HouseItemInstanceTemplate.EDisableReason.SystemControl, bDisable)
end

function s_CSM_HR_HouseContainerSystem:SetAllBillboardDisable(InReason, bInDisable)
  for _, ContainerInstance in pairs(self.ContainerInstances) do
    ContainerInstance:SetDisableShowReason(InReason, bInDisable)
    if bInDisable and self:IsPurchasingByHouseID(ContainerInstance.Data.HouseId) then
      self:FinishBuyHouse()
    end
  end
end

function s_CSM_HR_HouseContainerSystem:OnInstanceStateChange(InstanceState, SystemNameIndex, InstanceIDs)
  if SystemNameIndex ~= self.SystemNameIndex then
    return
  end
  local SwitchState = UE.ESPLEInstancesState
  for _, id in pairs(InstanceIDs) do
    if InstanceState == SwitchState.Load then
      local ContainerData = self:FindOrAddContainerData(id)
      if ContainerData then
        self.PendingSpawnInstanceInfoList[id] = self:GetHouseState(ContainerData.HouseId)
      end
    elseif InstanceState == SwitchState.Active then
    elseif InstanceState == SwitchState.Deactive then
    elseif InstanceState == SwitchState.Unload then
      self.DistanceUnloadedContainers[id] = nil
      self:DestroyContainer(id)
    end
  end
end

function s_CSM_HR_HouseContainerSystem:CreateHouseContainerInstance(InContainerId)
  local Instance = self.ContainerInstances[InContainerId]
  if Instance then
    return Instance
  end
  local ContainerData = self:FindOrAddContainerData(InContainerId)
  if nil ~= ContainerData then
    local State = self:GetHouseState(ContainerData.HouseId)
    Instance = self:GetContainerLuaObjectFromPool()
    Instance:Initialize(self, InContainerId, ContainerData, State)
    self.ContainerInstances[InContainerId] = Instance
  end
  return Instance
end

function s_CSM_HR_HouseContainerSystem:DestroyContainer(InContainerId)
  local ContainerInst = self.ContainerInstances[InContainerId]
  if ContainerInst then
    ContainerInst:Destroy()
    self:ReturnContainerLuaObjectToPool(self.ContainerInstances[InContainerId])
    self.ContainerInstances[InContainerId] = nil
  end
end

function s_CSM_HR_HouseContainerSystem:FindOrAddContainerData(InContainerId)
  local HouseContainerData = self.HouseContainerMap[InContainerId]
  if nil == HouseContainerData then
    local HouseRegionData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HouseRegion, InContainerId)
    if HouseRegionData then
      HouseContainerData = {}
      HouseContainerData.Id = InContainerId
      HouseContainerData.HouseId = HouseRegionData.HouseId
      HouseContainerData.Position = HouseRegionData.RegionLocation
      local HouseData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HouseTable, HouseRegionData.HouseId)
      if HouseData then
        HouseContainerData.ImportanceType = HouseData.HouseType
      else
        _SP.Logger.LogWarn("s_CSM_HR_HouseContainerSystem:FindOrAddContainerData, HouseData is empty, ContainerID:%d, house id=%d", InContainerId, HouseRegionData.HouseId)
      end
      HouseContainerData.Items = {}
      local ItemsTable = self:GetItemTable(InContainerId)
      if ItemsTable then
        for _, ItemTableEntry in pairs(ItemsTable) do
          local ItemData = {}
          ItemData.Id = ItemTableEntry.ID
          ItemData.CfgId = ItemTableEntry.ItemCfgId
          ItemData.WorldLocation = ItemTableEntry.WorldLocation
          ItemData.WorldRotator = ItemTableEntry.WorldRotator
          ItemData.ExistPhases = ItemTableEntry.ExistPhases
          ItemData.InteractivePhases = ItemTableEntry.InteractivePhases
          ItemData.bIsBillboard = 0 ~= ItemTableEntry.IsBillboard
          ItemData.WidgetOffset = ItemTableEntry.WidgetOffset
          ItemData.InteractPointOffset = ItemTableEntry.InteractPointOffset
          ItemData.InteractPointSize = ItemTableEntry.InteractPointSize
          ItemData.CollisionExtent = ItemTableEntry.CollisionExtent
          ItemData.CollisionLocation = ItemTableEntry.CollisionOffset
          ItemData.CollisionRotation = ItemTableEntry.CollisionRotator
          
          function ItemData:CanExist(TestPhase)
            return 0 ~= self.ExistPhases & TestPhase
          end
          
          function ItemData:CanInteractive(TestPhase)
            if self.bIsBillboard then
              return false
            end
            return 0 ~= self.InteractivePhases & TestPhase
          end
          
          table.insert(HouseContainerData.Items, ItemData)
        end
        self.HouseContainerMap[InContainerId] = HouseContainerData
      end
    else
      self.HouseContainerMap[InContainerId] = false
    end
  end
  if false == HouseContainerData then
    HouseContainerData = nil
  end
  return HouseContainerData
end

function s_CSM_HR_HouseContainerSystem:GetHouseState(InHouseId)
  local HouseState = UE.ESPHouseItemState.None
  local HouseSubModule = self.ParentSubModule:GetOtherSubModule("House")
  if HouseSubModule then
    HouseState = HouseSubModule:GetHouseV2State(InHouseId)
    if HouseState == UE.ESPHouseItemState.None then
      _SP.Logger.LogError("s_CSM_HR_HouseContainerSystem:GetHouseState Invalid HouseState, House id: %d", InHouseId)
    end
  end
  return HouseState
end

function s_CSM_HR_HouseContainerSystem:GetHouseSubState(InHouseID)
  local HouseSubState = self.SubModuleConfig.EHouseSubState.None
  local HouseContainer = self:GetHouseContainerInstByHouseId(InHouseID)
  if HouseContainer then
    HouseSubState = HouseContainer.SubState
  end
  return HouseSubState
end

function s_CSM_HR_HouseContainerSystem:GetItemTable(InContainerId)
  local ItemsDataTable = {}
  local HouseItemRecord = self.HouseItemsIDLUT[InContainerId]
  if HouseItemRecord then
    local HouseItemsTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HouseItems)
    for _, HouseItemID in ipairs(HouseItemRecord) do
      local HouseItemData = HouseItemsTable[HouseItemID]
      if HouseItemData then
        table.insert(ItemsDataTable, HouseItemData)
      else
        _SP.Logger.LogError("s_CSM_HR_HouseContainerSystem:GetItemTable, empty house item data, container id:%d, house item id:%d", InContainerId, HouseItemID)
      end
    end
  else
    _SP.Logger.LogError("s_CSM_HR_HouseContainerSystem:GetItemTable, empty house item record, container id:%d", InContainerId)
  end
  return ItemsDataTable
end

function s_CSM_HR_HouseContainerSystem:OnUpdateHouseState(InHouseId, NewHouseState)
  local ContainerId = self.HouseContainerIdLUT[InHouseId]
  if self.PendingSpawnInstanceInfoList[ContainerId] ~= nil then
    if nil ~= ContainerId then
      self.PendingSpawnInstanceInfoList[ContainerId] = NewHouseState
    else
      _SP.Logger.LogError("s_CSM_HR_HouseContainerSystem:OnUpdateHouseState, invalid instance id, house id: %d", InHouseId)
    end
  else
    local ContainerInst = self:GetHouseContainerInstByHouseId(InHouseId)
    if ContainerInst then
      ContainerInst:UpdateHouseState(NewHouseState)
    end
  end
end

function s_CSM_HR_HouseContainerSystem:GetHouseLocation(HouseId)
  local HouseLocation
  local ContainerInst = self:GetHouseContainerInstByHouseId(HouseId)
  if ContainerInst then
    HouseLocation = ContainerInst:GetHouseLocation()
  end
  return HouseLocation
end

function s_CSM_HR_HouseContainerSystem:NotifyHouseItemFocusOn(HouseItemInstance)
  if self.WidgetInfoCheckingHouseItem ~= nil then
    self.WidgetInfoCheckingHouseItem:TryCloseHouseInfoWidget(true)
  end
  self.WidgetInfoCheckingHouseItem = HouseItemInstance
  local HouseId = HouseItemInstance.ContainerInst.Data.HouseId
  local HouseRegionNavSystem = self:GetSubModuleOtherSystem("HouseRegionNavSystem")
  HouseRegionNavSystem:RemoveNavPoint(HouseId)
  self.bLaunchHouseObserveUI = true
  self.OnHouseObserveUILaunched:Broadcast(HouseId, true)
  local HouseType = HouseItemInstance.ContainerInst.Data.ImportanceType
  self.ParentSubModule:TrackHouseObserve(HouseId, HouseType)
end

function s_CSM_HR_HouseContainerSystem:NotifyHouseItemFocusOut()
  if self.WidgetInfoCheckingHouseItem ~= nil then
    local HouseId = self.WidgetInfoCheckingHouseItem.ContainerInst.Data.HouseId
    self.WidgetInfoCheckingHouseItem = nil
    self.bLaunchHouseObserveUI = false
    self.OnHouseObserveUILaunched:Broadcast(HouseId, false)
  end
end

function s_CSM_HR_HouseContainerSystem:GetFocusHouseID()
  if self.OpeningHouseID ~= nil and self.OpeningHouseID > 0 then
    return self.OpeningHouseID
  end
  if nil ~= self.PurchasingHouseID and self.PurchasingHouseID > 0 then
    return self.PurchasingHouseID
  end
  if self.WidgetInfoCheckingHouseItem then
    return self.WidgetInfoCheckingHouseItem.ContainerInst.Data.HouseId
  end
  return 0
end

function s_CSM_HR_HouseContainerSystem:GetFocusHouseSubItemID()
  return self.WidgetInfoCheckingHouseItem and self.WidgetInfoCheckingHouseItem.ItemData.Id or -1
end

function s_CSM_HR_HouseContainerSystem:StartBuyHouse(HouseID)
  if self:IsPurchasing() then
    return
  end
  local HouseState = self:GetHouseState(HouseID)
  if HouseState ~= UE.ESPHouseItemState.ToBePurchased then
    return
  end
  local HouseSubModule = self.ParentSubModule:GetOtherSubModule("House")
  if not HouseSubModule then
    return
  end
  if HouseSubModule:Req_HouseV2Buy(HouseID) then
    _SP.Logger.LogFormat("s_CSM_HR_HouseContainerSystem:StartBuyHouse, house id: %d", HouseID)
    self.PurchasingHouseID = HouseID
    local ContainerInst = self:GetHouseContainerInstByHouseId(HouseID)
    ContainerInst:StartBuyHouse()
    self.CheckBuyHouseFinishTimer:Start(false, 45)
  else
    _SP.Logger.LogWarn("s_CSM_HR_HouseContainerSystem:StartBuyHouse, not enough money, house id: %d", HouseID)
  end
end

function s_CSM_HR_HouseContainerSystem:FinishBuyHouse()
  self.CheckBuyHouseFinishTimer:Reset()
  if not self:IsPurchasing() then
    return
  end
  local PurchasingHouseIDCache = self.PurchasingHouseID
  _SP.Logger.LogFormat("s_CSM_HR_HouseContainerSystem:FinishBuyHouse, house id: %d", self.PurchasingHouseID)
  self.PurchasingHouseID = 0
  local ContainerInst = self:GetHouseContainerInstByHouseId(PurchasingHouseIDCache)
  if ContainerInst then
    ContainerInst:FinishBuyHouse()
  else
    _SP.Logger.LogError("s_CSM_HR_HouseContainerSystem:FinishBuyHouse, invalid container instance, house id:%d", self.PurchasingHouseID)
  end
end

function s_CSM_HR_HouseContainerSystem:ForceFinishBuyHouse()
  _SP.Logger.LogError("s_CSM_HR_HouseContainerSystem:ForceFinishBuyHouse, purchase failed to complete after timeout")
  self:FinishBuyHouse()
end

function s_CSM_HR_HouseContainerSystem:StartOpening(InteractingObjectInstanceID, OpenedFinishCallback)
  local HouseID, InteractiveContainerInst
  for _, ContainerInst in pairs(self.ContainerInstances) do
    if ContainerInst:FindItemInstanceByObjectInstanceID(InteractingObjectInstanceID) ~= nil then
      HouseID = ContainerInst.Data.HouseId
      InteractiveContainerInst = ContainerInst
      break
    end
  end
  if not (nil ~= HouseID and InteractiveContainerInst) or HouseID == self.OpeningHouseID then
    return false
  end
  if InteractiveContainerInst.State ~= UE.ESPHouseItemState.ToBeOpened then
    _SP.Logger.LogError("s_CSM_HR_HouseContainerSystem:StartOpening, state not match, house id:%d, current state: %d", HouseID, InteractiveContainerInst.State)
    return false
  end
  if nil ~= self.OpenedFinishCallback then
    _SP.Logger.LogWarn("s_CSM_HR_HouseContainerSystem:StartOpening, self.OpenedFinishCallback is not nil, house id: %d", HouseID)
  end
  self.OpenedFinishCallback = OpenedFinishCallback
  if InteractiveContainerInst:IsCentral() then
    _SP.Logger.LogFormat("s_CSM_HR_HouseContainerSystem:StartOpening, house id: %d", HouseID or -1)
    local HouseScenario = self:GetSubModuleOtherSystem("HouseScenario")
    if HouseScenario:PlayOpeningDialogueSequence(HouseID) then
      HouseScenario.OnOpeningDialoguePlayEndEvent:Bind(self, self.OnPlayOpeningDialogueEnd)
    else
      self:OnPlayOpeningDialogueEnd(HouseID)
    end
    self.SequencePlayEndHandle = HouseScenario.OnSequencePlayEndEvent:Register(self, self.OnScenarioPlayEnd)
    HouseScenario:RequestPlayOpeningSequence(HouseID)
  else
    self.OpeningHouseID = HouseID
    self:OnScenarioPlayEndImpl()
  end
  return true
end

function s_CSM_HR_HouseContainerSystem:OnPlayOpeningDialogueEnd(InHouseID)
  local HouseScenario = self:GetSubModuleOtherSystem("HouseScenario")
  HouseScenario.OnOpeningDialoguePlayEndEvent:UnBind()
  local ContainerInst = self:GetHouseContainerInstByHouseId(InHouseID)
  if not ContainerInst:IsCentral() then
    _SP.Logger.LogError("s_CSM_HR_HouseContainerSystem:OnPlayOpeningDialogueEnd, not central house")
    return
  end
  local HouseSubModule = self.ParentSubModule:GetOtherSubModule("House")
  if HouseSubModule then
    self.OpeningHouseID = InHouseID
    _SP.Logger.Log(string.format("s_CSM_HR_HouseContainerSystem:OnPlayOpeningDialogueEnd, house id: %d", InHouseID))
    HouseSubModule:Req_HouseV2Opening(InHouseID)
  end
end

function s_CSM_HR_HouseContainerSystem:OnScenarioPlayEnd()
  if self.SequencePlayEndHandle then
    local HouseScenario = self:GetSubModuleOtherSystem("HouseScenario")
    HouseScenario.OnSequencePlayEndEvent:UnRegister(self.SequencePlayEndHandle)
    self.SequencePlayEndHandle = nil
    self:OnScenarioPlayEndImpl()
  end
end

function s_CSM_HR_HouseContainerSystem:OnScenarioPlayEndImpl()
  _SP.Logger.Log("s_CSM_HR_HouseContainerSystem:OnScenarioPlayEndImpl")
  local ContainerInst = self:GetHouseContainerInstByHouseId(self.OpeningHouseID)
  if ContainerInst then
    ContainerInst:FinishOpening()
  else
    _SP.Logger.LogError("s_CSM_HR_HouseContainerSystem:OnScenarioPlayEndImpl, container instance is nil, house id:%d", self.OpeningHouseID)
  end
  self.OpeningHouseID = 0
  if self.OpenedFinishCallback then
    self.OpenedFinishCallback()
    self.OpenedFinishCallback = nil
  end
end

function s_CSM_HR_HouseContainerSystem:GetHouseContainerInstByHouseId(InHouseId)
  local ContainerId = self.HouseContainerIdLUT[InHouseId]
  return self:GetHouseContainerInst(ContainerId)
end

function s_CSM_HR_HouseContainerSystem:GetHouseContainerInst(InContainerID)
  local ContainerInst = self.ContainerInstances[InContainerID]
  return ContainerInst
end

function s_CSM_HR_HouseContainerSystem:IsPurchasing()
  return 0 ~= self.PurchasingHouseID
end

function s_CSM_HR_HouseContainerSystem:IsPurchasingByHouseID(InHouseID)
  return nil ~= InHouseID and InHouseID > 0 and self.PurchasingHouseID == InHouseID
end

return s_CSM_HR_HouseContainerSystem
