local s_CSM_PortalSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local PortalInstanceClass = _SP.MakeClass("Module/CommonSubModule/SubModule_Portal/Instance/lt_CSM_PortalInstance")
local PortalModuleConfig = require("Module/CommonSubModule/SubModule_Portal/SMC_Common_Portal")
local EPortalCreateResult = PortalModuleConfig.EPortalCreateResult
local EPortalTransmitPolicy = PortalModuleConfig.EPortalTransmitPolicy
local LogPrefixStr = "[PortalSystem]"
local DIRECT_TRANSMIT_REQ_TYPE = 4

local function ToUEVector(Value)
  if nil == Value then
    return nil
  end
  if nil ~= Value.X then
    return Value
  end
  return _SP.TypeConversion.toUEVector(Value)
end

local function ToUERotator(Value)
  if nil == Value then
    return nil
  end
  if nil ~= Value.Pitch then
    return Value
  end
  return _SP.TypeConversion.toUERotator(Value)
end

local function CopyPortalDoorRuntimeData(SourceData)
  local RuntimeData = UE.FSPPortalDoorRuntimeData()
  RuntimeData.Position = SourceData.Position
  RuntimeData.Rotation = SourceData.Rotation
  RuntimeData.TriggerExtent = SourceData.TriggerExtent
  RuntimeData.LandingPosition = SourceData.LandingPosition
  return RuntimeData
end

local function CopyPortalRuntimeData(SourceData)
  local RuntimeData = UE.FSPPortalRuntimeData()
  RuntimeData.InstanceID = SourceData.InstanceID
  RuntimeData.TemplateID = SourceData.TemplateID
  RuntimeData.TemplateBPAssetPath = SourceData.TemplateBPAssetPath
  RuntimeData.DoorA = CopyPortalDoorRuntimeData(SourceData.DoorA)
  RuntimeData.DoorB = CopyPortalDoorRuntimeData(SourceData.DoorB)
  RuntimeData.DirectionMode = SourceData.DirectionMode
  RuntimeData.bAddPortalHalfHeightToPosition = SourceData.bAddPortalHalfHeightToPosition == true
  return RuntimeData
end

function s_CSM_PortalSystem:OnConstruct(WaitingList)
  self.PortalManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPortalManager.StaticClass())
  self:InitializePlatformConfig()
  self.PortalInstances = {}
  self.PendingCreatePortalIDs = {}
  self.ActiveVisibilityPortalIDs = {}
  self.PendingVisibilityCheckIDs = {}
  self.VisiblePortalIDs = {}
  self.PendingTeleportInstanceIDs = {}
  self.TeleportConditionWaitingLists = {}
  self.LoadingConditionWaitingLists = {}
  self.LoadingTransmitStartDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.bLoadingTransmitUnmovable = false
  self.CreateRequests = {}
  self.CreateHandleByInstance = {}
  self.PendingCreateCompletions = {}
  self.RuntimePortalIDRanges = {}
  self.AllocatedRuntimePortalIDs = {}
  self.RuntimePortalInstanceIDRangeSize = nil
  self.NextRuntimePortalRangeStart = nil
  self.NextCreateHandle = 0
  self.ActiveTransmitContext = nil
  self.PortalStateChangedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.ActorCreatedEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnPortalActorCreated, self, self.OnPortalActorCreated)
  self.PortalStateEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnPortalStateChanged, self, self.OnPortalStateChanged)
  self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnCoreTick)
  self:LoadPortalTables(WaitingList)
end

function s_CSM_PortalSystem:OnInitialize()
  if self.PortalManager == nil then
    _SP.Logger.LogError(LogPrefixStr .. " USPPortalManager not found")
    return
  end
  local InstanceSystem = self.ParentSubModule.MainModule:GetSubModule("InstanceSystemModule")
  if nil ~= InstanceSystem then
    self.SystemNameIndex = UE.ESPLESystemType.PortalEditMode
    self.InstanceStateChangeBindID = InstanceSystem:RegisterOnInstanceStateChangeEvent(self.SystemNameIndex, self, self.OnInstanceStateChange)
  else
    _SP.Logger.LogWarn(LogPrefixStr .. " InstanceSystemModule not found")
  end
  self.TransmitModule = self.ParentSubModule.MainModule:GetSubModule("TransmitSystem")
  if nil ~= self.TransmitModule then
    if self.TransmitPolicy == EPortalTransmitPolicy.Direct then
      self.TransmitBindID = self.TransmitModule:RegisterOnTransmitFinishWithData(self, self.OnTransmitFinishWithData)
    else
      self.TransmitBindID = self.TransmitModule:RegisterOnTransmitSwitchStateChangeEvent(self, self.OnTransmitSwitchStateChange)
    end
  else
    _SP.Logger.LogWarn(LogPrefixStr .. " TransmitSystem not found")
  end
end

function s_CSM_PortalSystem:OnClear()
  self:CleanupPortals()
end

function s_CSM_PortalSystem:OnUnInitialize()
  local InstanceSystem = self.ParentSubModule.MainModule:GetSubModule("InstanceSystemModule")
  if nil ~= InstanceSystem and nil ~= self.InstanceStateChangeBindID then
    InstanceSystem:UnRegisterOnInstanceStateChangeEvent(self.SystemNameIndex, self.InstanceStateChangeBindID)
    self.InstanceStateChangeBindID = nil
  end
  if nil ~= self.TransmitModule and nil ~= self.TransmitBindID then
    if self.TransmitPolicy == EPortalTransmitPolicy.Direct then
      self.TransmitModule:UnRegisterOnTransmitFinishWithData(self.TransmitBindID)
    else
      self.TransmitModule:UnRegisterOnTransmitSwitchStateChangeEvent(self.TransmitBindID)
    end
    self.TransmitBindID = nil
  end
  self.TransmitModule = nil
  if nil ~= self.ActorCreatedEventID then
    _SP.CppEventCenter:UnRegisterCppEvent(self.ActorCreatedEventID)
    self.ActorCreatedEventID = nil
  end
  if nil ~= self.PortalStateEventID then
    _SP.CppEventCenter:UnRegisterCppEvent(self.PortalStateEventID)
    self.PortalStateEventID = nil
  end
  if nil ~= self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
  self:CleanupPortals()
  self.PortalStateChangedDelegate = nil
  self.LoadingTransmitStartDelegate = nil
  self.PortalManager = nil
end

function s_CSM_PortalSystem:LoadPortalTables(WaitingList)
  local TableType = _SP.DataManager.DBConfig.TableType
  if TableType.C_PortalInstanceTable == nil or nil == TableType.C_PortalTemplateTable then
    _SP.Logger.LogWarn(LogPrefixStr .. " Portal tables are not generated in DBConfig")
    return
  end
  self.InstanceTableWaitingHandle = WaitingList:RegisterWaitingList("C_PortalInstanceTable")
  self.TemplateTableWaitingHandle = WaitingList:RegisterWaitingList("C_PortalTemplateTable")
  _SP.DataManager:LoadTable(TableType.C_PortalInstanceTable, self, self.OnPortalInstanceTableLoaded)
  _SP.DataManager:LoadTable(TableType.C_PortalTemplateTable, self, self.OnPortalTemplateTableLoaded)
end

function s_CSM_PortalSystem:OnPortalInstanceTableLoaded(TableName)
  self.PortalInstanceTable = _SP.DataManager:GetTable(TableName)
  self:InitializeRuntimePortalIDAllocator()
  if self.InstanceTableWaitingHandle ~= nil then
    self.InstanceTableWaitingHandle:OnWaitingOver()
    self.InstanceTableWaitingHandle = nil
  end
end

function s_CSM_PortalSystem:OnPortalTemplateTableLoaded(TableName)
  self.PortalTemplateTable = _SP.DataManager:GetTable(TableName)
  if self.TemplateTableWaitingHandle ~= nil then
    self.TemplateTableWaitingHandle:OnWaitingOver()
    self.TemplateTableWaitingHandle = nil
  end
end

function s_CSM_PortalSystem:InitializeRuntimePortalIDAllocator()
  if self.NextRuntimePortalRangeStart ~= nil then
    return true
  end
  if nil == self.PortalInstanceTable then
    return false
  end
  local RangeSize = PortalModuleConfig.RuntimePortalInstanceIDRangeSize
  if type(RangeSize) ~= "number" or math.floor(RangeSize) <= 0 then
    _SP.Logger.LogError(string.format("%sInvalid RuntimePortalInstanceIDRangeSize: %s", LogPrefixStr, tostring(RangeSize)))
    return false
  end
  RangeSize = math.floor(RangeSize)
  local MaxTableInstanceID = 0
  for RowID, RowData in pairs(self.PortalInstanceTable) do
    local InstanceID = nil ~= RowData and tonumber(RowData.ID) or tonumber(RowID)
    if nil ~= InstanceID then
      MaxTableInstanceID = math.max(MaxTableInstanceID, InstanceID)
    end
  end
  self.RuntimePortalInstanceIDRangeSize = RangeSize
  self.NextRuntimePortalRangeStart = (math.floor(MaxTableInstanceID / RangeSize) + 1) * RangeSize
  return true
end

function s_CSM_PortalSystem:GenerateInstanceID(ModuleName)
  if type(ModuleName) ~= "string" or ModuleName:match("%S") == nil then
    _SP.Logger.LogWarn(string.format("%sGenerateInstanceID rejected invalid ModuleName: %s", LogPrefixStr, tostring(ModuleName)))
    return nil
  end
  if not self:InitializeRuntimePortalIDAllocator() then
    _SP.Logger.LogWarn(string.format("%sGenerateInstanceID rejected, Portal instance table is not ready: ModuleName=%s", LogPrefixStr, ModuleName))
    return nil
  end
  local Range = self.RuntimePortalIDRanges[ModuleName]
  if nil == Range then
    local RangeStart = self.NextRuntimePortalRangeStart
    Range = {
      NextID = RangeStart,
      EndID = RangeStart + self.RuntimePortalInstanceIDRangeSize - 1
    }
    self.RuntimePortalIDRanges[ModuleName] = Range
    self.NextRuntimePortalRangeStart = Range.EndID + 1
  end
  if Range.NextID > Range.EndID then
    _SP.Logger.LogWarn(string.format("%sGenerateInstanceID rejected, module range exhausted: ModuleName=%s EndID=%s", LogPrefixStr, ModuleName, tostring(Range.EndID)))
    return nil
  end
  local InstanceID = Range.NextID
  Range.NextID = InstanceID + 1
  self.AllocatedRuntimePortalIDs[InstanceID] = ModuleName
  _SP.Logger.Log(string.format("GenerateInstanceID: ModuleName=%s InstanceID=%s", ModuleName, tostring(InstanceID)))
  return InstanceID
end

function s_CSM_PortalSystem:CleanupPortals()
  self:SetLoadingTransmitUnmovable(false)
  if self.PortalInstances ~= nil then
    for InstanceID in pairs(self.PortalInstances) do
      self:DestroyPortalInternal(InstanceID)
    end
  end
  self.PortalInstances = {}
  self.PendingCreatePortalIDs = {}
  self.ActiveVisibilityPortalIDs = {}
  self.PendingVisibilityCheckIDs = {}
  self.VisiblePortalIDs = {}
  self.PendingTeleportInstanceIDs = {}
  if nil ~= self.TeleportConditionWaitingLists then
    for _, WaitingList in pairs(self.TeleportConditionWaitingLists) do
      WaitingList:EmptyWaitingList()
    end
  end
  self.TeleportConditionWaitingLists = {}
  for _, WaitingList in pairs(self.LoadingConditionWaitingLists) do
    WaitingList:EmptyWaitingList()
  end
  self.LoadingConditionWaitingLists = {}
  self.CreateRequests = {}
  self.CreateHandleByInstance = {}
  self.PendingCreateCompletions = {}
  self.ActiveTransmitContext = nil
  if nil ~= self.PortalManager then
    self.PortalManager:ClearPortals()
  end
end

function s_CSM_PortalSystem:GetPortalManager()
  return self.PortalManager
end

function s_CSM_PortalSystem:GetPendingTeleportTimeout()
  return self.ParentSubModule.SubModuleConfig.PendingTeleportTimeout
end

function s_CSM_PortalSystem:OnDebugSwitchChanged(bEnabled)
end

function s_CSM_PortalSystem:InitializePlatformConfig()
  local DynamicConfig = self.ParentSubModule.SubModuleConfig.DynamicScaleConfig
  self.ScalePlatform = _SP.DynamicScaleSystem:GetScalePlatform()
  self.ScaleLevel = _SP.DynamicScaleSystem:GetCurrentScaleLevel()
  local PlatformConfig = DynamicConfig[self.ScalePlatform]
  local LevelConfig = PlatformConfig and PlatformConfig[self.ScaleLevel] or DynamicConfig[-1]
  self.TransmitPolicy = LevelConfig.TransmitPolicy
  self.SurfacePolicy = LevelConfig.SurfacePolicy
  self.RealtimeEnterDistance = math.max(LevelConfig.RealtimeEnterDistance, 0)
  self.RealtimeExitDistance = math.max(LevelConfig.RealtimeExitDistance, self.RealtimeEnterDistance)
  self.NearVisibleRadius = math.max(LevelConfig.NearVisibleRadius, 0)
  self.CalcDistanceMaxNum = math.max(math.floor(LevelConfig.CalcDistanceMaxNum), 1)
  self.RenderTargetWidth = math.max(math.floor(LevelConfig.RenderTargetWidth), 1)
  self.DevicePerfLevel = self:GetDevicePerfLevel()
  if self.DevicePerfLevel == nil then
    _SP.Logger.Log(string.format("%sGetDevicePerfLevel returned nil, keep DynamicScaleConfig TransmitPolicy=%s SurfacePolicy=%s. Platform=%s ScaleLevel=%s", LogPrefixStr, tostring(self.TransmitPolicy), tostring(self.SurfacePolicy), tostring(self.ScalePlatform), tostring(self.ScaleLevel)))
  else
    local PerfConfig = self:GetDevicePerfLevelConfig(self.DevicePerfLevel)
    if nil ~= PerfConfig then
      local OriginalTransmitPolicy = self.TransmitPolicy
      local OriginalSurfacePolicy = self.SurfacePolicy
      self.TransmitPolicy = PerfConfig.TransmitPolicy or self.TransmitPolicy
      self.SurfacePolicy = PerfConfig.SurfacePolicy or self.SurfacePolicy
      _SP.Logger.Log(string.format("%sDevicePerfLevelConfig applied: DevicePerfLevel=%s TransmitPolicy=%s->%s SurfacePolicy=%s->%s", LogPrefixStr, tostring(self.DevicePerfLevel), tostring(OriginalTransmitPolicy), tostring(self.TransmitPolicy), tostring(OriginalSurfacePolicy), tostring(self.SurfacePolicy)))
    end
  end
  if nil ~= self.PortalManager then
    self.PortalManager:SetSurfaceConfig(self.SurfacePolicy, self.RealtimeEnterDistance, self.RealtimeExitDistance, self.RenderTargetWidth)
  end
  _SP.Logger.Log(string.format("%sInitializePlatformConfig: Platform=%s ScaleLevel=%s DevicePerfLevel=%s TransmitPolicy=%s SurfacePolicy=%s RealtimeEnterDistance=%s RealtimeExitDistance=%s VisibleRadius=%s CalcLimit=%s RenderTargetWidth=%s", LogPrefixStr, tostring(self.ScalePlatform), tostring(self.ScaleLevel), tostring(self.DevicePerfLevel), tostring(self.TransmitPolicy), tostring(self.SurfacePolicy), tostring(self.RealtimeEnterDistance), tostring(self.RealtimeExitDistance), tostring(self.NearVisibleRadius), tostring(self.CalcDistanceMaxNum), tostring(self.RenderTargetWidth)))
end

function s_CSM_PortalSystem:GetDevicePerfLevel()
  if _SP.GraphicsSettingSystem == nil then
    return nil
  end
  return _SP.GraphicsSettingSystem:GetDevicePerfLevel()
end

function s_CSM_PortalSystem:GetDevicePerfLevelConfig(DevicePerfLevel)
  if nil == DevicePerfLevel then
    return nil
  end
  return self.ParentSubModule.SubModuleConfig.DevicePerfLevelConfig[DevicePerfLevel]
end

function s_CSM_PortalSystem:GetTransmitPolicy()
  return self.TransmitPolicy
end

function s_CSM_PortalSystem:IsLoadingTransmitPolicy()
  return self.TransmitPolicy == EPortalTransmitPolicy.Loading
end

function s_CSM_PortalSystem:BuildRuntimeData(InstanceID)
  local TableType = _SP.DataManager.DBConfig.TableType
  local InstanceRow = _SP.DataManager:GetTableRowByID(TableType.C_PortalInstanceTable, InstanceID)
  if nil == InstanceRow then
    return nil, EPortalCreateResult.InstanceNotFound
  end
  local TemplateRow = _SP.DataManager:GetTableRowByID(TableType.C_PortalTemplateTable, InstanceRow.TemplateID)
  if nil == TemplateRow then
    return nil, EPortalCreateResult.TemplateNotFound
  end
  if nil == InstanceRow.MapID or InstanceRow.MapID <= 0 or nil == InstanceRow.TemplateID or InstanceRow.TemplateID <= 0 or nil == TemplateRow.BPAssetPath or TemplateRow.BPAssetPath == "" or nil == InstanceRow.DoorAPos or nil == InstanceRow.DoorARot or nil == InstanceRow.DoorATriggerExtent or nil == InstanceRow.LandingAPos or nil == InstanceRow.DoorBPos or nil == InstanceRow.DoorBRot or nil == InstanceRow.DoorBTriggerExtent or nil == InstanceRow.LandingBPos then
    return nil, EPortalCreateResult.InvalidPortalTableData
  end
  local RuntimeData = UE.FSPPortalRuntimeData()
  RuntimeData.InstanceID = InstanceRow.ID or InstanceID
  RuntimeData.TemplateID = InstanceRow.TemplateID
  RuntimeData.TemplateBPAssetPath = UE.UKismetSystemLibrary.MakeSoftClassPath(TemplateRow.BPAssetPath)
  local DoorA = UE.FSPPortalDoorRuntimeData()
  DoorA.Position = ToUEVector(InstanceRow.DoorAPos)
  DoorA.Rotation = ToUERotator(InstanceRow.DoorARot)
  DoorA.TriggerExtent = ToUEVector(InstanceRow.DoorATriggerExtent)
  DoorA.LandingPosition = ToUEVector(InstanceRow.LandingAPos)
  RuntimeData.DoorA = DoorA
  local DoorB = UE.FSPPortalDoorRuntimeData()
  DoorB.Position = ToUEVector(InstanceRow.DoorBPos)
  DoorB.Rotation = ToUERotator(InstanceRow.DoorBRot)
  DoorB.TriggerExtent = ToUEVector(InstanceRow.DoorBTriggerExtent)
  DoorB.LandingPosition = ToUEVector(InstanceRow.LandingBPos)
  RuntimeData.DoorB = DoorB
  RuntimeData.DirectionMode = InstanceRow.DirectionMode
  return RuntimeData, nil
end

function s_CSM_PortalSystem:CreatePortalRequest(InstanceID)
  self.NextCreateHandle = self.NextCreateHandle + 1
  local CreateHandle = self.NextCreateHandle
  self.CreateRequests[CreateHandle] = {
    InstanceID = InstanceID,
    Delegate = _SP.DeclarationUtil.LuaMultiCastDelegate(),
    bCompleted = false
  }
  _SP.Logger.Log(string.format("%sPortal create request queued: Handle=%s InstanceID=%s", LogPrefixStr, tostring(CreateHandle), tostring(InstanceID)))
  return CreateHandle
end

function s_CSM_PortalSystem:FailPortalCreation(InstanceID, Result)
  self.PendingCreatePortalIDs[InstanceID] = nil
  self.ActiveVisibilityPortalIDs[InstanceID] = nil
  self.PendingVisibilityCheckIDs[InstanceID] = nil
  self.VisiblePortalIDs[InstanceID] = nil
  self:DestroyPortalInternal(InstanceID)
  self:QueueCreateCompletionForInstance(InstanceID, false, Result)
end

function s_CSM_PortalSystem:TryStartPortalCreation(RuntimeData)
  local InstanceID = RuntimeData.InstanceID
  local PortalManager = self.PortalManager
  if nil == PortalManager then
    _SP.Logger.LogError(string.format("%sTryStartPortalCreation failed, PortalManager is nil: InstanceID=%s", LogPrefixStr, tostring(InstanceID)))
    self:FailPortalCreation(InstanceID, EPortalCreateResult.CreateRejected)
    return false
  end
  local PortalInstance = self.PortalInstances[InstanceID]
  if nil ~= PortalInstance then
    if nil ~= PortalInstance.ActorRef then
      return true
    end
    if self.PendingCreatePortalIDs[InstanceID] then
      return true
    end
  else
    PortalInstance = PortalInstanceClass:New()
    PortalInstance:OnConstruct(InstanceID, RuntimeData, self)
    self.PortalInstances[InstanceID] = PortalInstance
  end
  local ExistingActor = PortalManager:FindPortalActor(InstanceID)
  if nil ~= ExistingActor then
    PortalInstance:SetActorRef(ExistingActor)
    self:QueueCreateCompletionForInstance(InstanceID, true, EPortalCreateResult.Spawned)
    _SP.Logger.Log(string.format("%sTryStartPortalCreation reused existing Actor: InstanceID=%s Actor=%s", LogPrefixStr, tostring(InstanceID), tostring(ExistingActor)))
    return true
  end
  self.PendingCreatePortalIDs[InstanceID] = true
  if not PortalManager:RegisterPortal(RuntimeData) then
    _SP.Logger.LogWarn(string.format("%sTryStartPortalCreation rejected by PortalManager: InstanceID=%s TemplateID=%s Path=%s", LogPrefixStr, tostring(InstanceID), tostring(RuntimeData.TemplateID), tostring(RuntimeData.TemplateBPAssetPath)))
    self:FailPortalCreation(InstanceID, EPortalCreateResult.CreateRejected)
    return false
  end
  _SP.Logger.Log(string.format("%sPortal creation requested: InstanceID=%s TemplateID=%s Path=%s", LogPrefixStr, tostring(InstanceID), tostring(RuntimeData.TemplateID), tostring(RuntimeData.TemplateBPAssetPath)))
  return true
end

function s_CSM_PortalSystem:TryStartStaticPortalCreation(InstanceID)
  local PortalInstance = self.PortalInstances[InstanceID]
  if nil ~= PortalInstance then
    return self:TryStartPortalCreation(PortalInstance.RuntimeData)
  end
  local RuntimeData, FailureResult = self:BuildRuntimeData(InstanceID)
  if nil == RuntimeData then
    _SP.Logger.LogWarn(string.format("%sTryStartStaticPortalCreation failed to build RuntimeData: InstanceID=%s Result=%s", LogPrefixStr, tostring(InstanceID), tostring(FailureResult)))
    self:FailPortalCreation(InstanceID, FailureResult)
    return false
  end
  return self:TryStartPortalCreation(RuntimeData)
end

function s_CSM_PortalSystem:CreatePortal(InstanceID)
  if type(InstanceID) ~= "number" or InstanceID <= 0 then
    _SP.Logger.LogWarn(string.format("%sCreatePortal rejected invalid InstanceID: InstanceID=%s", LogPrefixStr, tostring(InstanceID)))
    return nil
  end
  if self.PortalInstanceTable == nil or nil == self.PortalTemplateTable then
    _SP.Logger.LogError(string.format("%sCreatePortal rejected before Portal tables are ready: InstanceID=%s", LogPrefixStr, tostring(InstanceID)))
    return nil
  end
  if nil ~= self.PortalInstances[InstanceID] then
    _SP.Logger.LogWarn(string.format("%sCreatePortal rejected, Instance already exists: InstanceID=%s", LogPrefixStr, tostring(InstanceID)))
    return nil
  end
  local ExistingHandle = self.CreateHandleByInstance[InstanceID]
  if nil ~= ExistingHandle and nil ~= self.CreateRequests[ExistingHandle] then
    return ExistingHandle
  end
  local CreateHandle = self:CreatePortalRequest(InstanceID)
  self.CreateHandleByInstance[InstanceID] = CreateHandle
  self.ActiveVisibilityPortalIDs[InstanceID] = true
  self.PendingVisibilityCheckIDs[InstanceID] = false
  self:TryStartStaticPortalCreation(InstanceID)
  return CreateHandle
end

function s_CSM_PortalSystem:CreatePortalDynamic(RuntimeData)
  if nil == RuntimeData or type(RuntimeData.InstanceID) ~= "number" or RuntimeData.InstanceID <= 0 then
    _SP.Logger.LogWarn(string.format("%sCreatePortalDynamic rejected invalid RuntimeData or InstanceID", LogPrefixStr))
    return nil
  end
  local InstanceID = RuntimeData.InstanceID
  local ModuleName = self.AllocatedRuntimePortalIDs[InstanceID]
  if nil == ModuleName then
    _SP.Logger.LogWarn(string.format("%sCreatePortalDynamic rejected unallocated InstanceID: InstanceID=%s", LogPrefixStr, tostring(InstanceID)))
    return nil
  end
  local ExistingHandle = self.CreateHandleByInstance[InstanceID]
  if nil ~= ExistingHandle and nil ~= self.CreateRequests[ExistingHandle] then
    return ExistingHandle
  end
  if nil ~= self.PortalInstances[InstanceID] then
    _SP.Logger.LogError(string.format("%sCreatePortalDynamic rejected, Instance already exists: InstanceID=%s", LogPrefixStr, tostring(InstanceID)))
    return nil
  end
  local RuntimeDataCopy = CopyPortalRuntimeData(RuntimeData)
  local CreateHandle = self:CreatePortalRequest(InstanceID)
  self.CreateHandleByInstance[InstanceID] = CreateHandle
  self.ActiveVisibilityPortalIDs[InstanceID] = true
  self.PendingVisibilityCheckIDs[InstanceID] = false
  _SP.Logger.Log(string.format("%sCreatePortalDynamic accepted: Handle=%s InstanceID=%s ModuleName=%s", LogPrefixStr, tostring(CreateHandle), tostring(InstanceID), ModuleName))
  self:TryStartPortalCreation(RuntimeDataCopy)
  return CreateHandle
end

function s_CSM_PortalSystem:SetPortalEnabled(InstanceID, bEnabled)
  if type(InstanceID) ~= "number" or InstanceID <= 0 or type(bEnabled) ~= "boolean" then
    _SP.Logger.LogWarn(string.format("%sSetPortalEnabled rejected invalid arguments: InstanceID=%s Enabled=%s", LogPrefixStr, tostring(InstanceID), tostring(bEnabled)))
    return false
  end
  if self.PortalManager == nil then
    _SP.Logger.LogWarn(string.format("%sSetPortalEnabled rejected, PortalManager is nil: InstanceID=%s", LogPrefixStr, tostring(InstanceID)))
    return false
  end
  return self.PortalManager:SetPortalEnabled(InstanceID, bEnabled)
end

function s_CSM_PortalSystem:RegisterOnPortalCreated(CreateHandle, LuaObject, Callback, ...)
  local Request = self.CreateRequests[CreateHandle]
  if nil == Request or nil == Request.Delegate then
    return nil
  end
  return Request.Delegate:Register(LuaObject, Callback, ...)
end

function s_CSM_PortalSystem:UnRegisterOnPortalCreated(CreateHandle, BindID)
  local Request = self.CreateRequests[CreateHandle]
  if nil ~= Request and nil ~= Request.Delegate then
    Request.Delegate:UnRegister(BindID)
  end
end

function s_CSM_PortalSystem:QueueCreateCompletion(CreateHandle, bSuccess, Result)
  local Request = self.CreateRequests[CreateHandle]
  if nil == Request or Request.bCompleted then
    return
  end
  Request.bCompleted = true
  Request.bSuccess = bSuccess
  Request.Result = Result
  Request.DispatchFrame = _SP.GEnv.GameFrameNumber + 1
  self.PendingCreateCompletions[CreateHandle] = true
end

function s_CSM_PortalSystem:QueueCreateCompletionForInstance(InstanceID, bSuccess, Result)
  local CreateHandle = self.CreateHandleByInstance[InstanceID]
  if nil == CreateHandle then
    return
  end
  self:QueueCreateCompletion(CreateHandle, bSuccess, Result)
end

function s_CSM_PortalSystem:DispatchCreateCompletions()
  local CurrentFrame = _SP.GEnv.GameFrameNumber
  for CreateHandle in pairs(self.PendingCreateCompletions) do
    local Request = self.CreateRequests[CreateHandle]
    if nil == Request then
      self.PendingCreateCompletions[CreateHandle] = nil
    elseif CurrentFrame >= Request.DispatchFrame then
      _SP.Logger.Log(string.format("%sDispatchCreateCompletions: Handle=%s InstanceID=%s Success=%s Result=%s", LogPrefixStr, tostring(CreateHandle), tostring(Request.InstanceID), tostring(Request.bSuccess), tostring(Request.Result)))
      self.PendingCreateCompletions[CreateHandle] = nil
      if self.CreateHandleByInstance[Request.InstanceID] == CreateHandle then
        self.CreateHandleByInstance[Request.InstanceID] = nil
      end
      Request.Delegate:Broadcast(Request.InstanceID, Request.bSuccess, Request.Result)
      self.CreateRequests[CreateHandle] = nil
    end
  end
end

function s_CSM_PortalSystem:OnPortalActorCreated(SignedInstanceID)
  local bActorCreated = SignedInstanceID > 0
  local InstanceID = math.abs(SignedInstanceID)
  if not bActorCreated then
    _SP.Logger.LogWarn(string.format("%sPortal Actor creation failed: InstanceID=%s", LogPrefixStr, tostring(InstanceID)))
    self:FailPortalCreation(InstanceID, EPortalCreateResult.ActorSpawnFailed)
    return
  end
  local PortalManager = self.PortalManager
  local PortalInstance = self.PortalInstances[InstanceID]
  local ActorRef = nil ~= PortalManager and PortalManager:FindPortalActor(InstanceID) or nil
  if nil == PortalInstance or nil == ActorRef then
    _SP.Logger.LogError(string.format("%sOnPortalActorCreated received invalid success result: InstanceID=%s Instance=%s Manager=%s Actor=%s", LogPrefixStr, tostring(InstanceID), tostring(nil ~= PortalInstance), tostring(nil ~= PortalManager), tostring(nil ~= ActorRef)))
    self:FailPortalCreation(InstanceID, EPortalCreateResult.ActorSpawnFailed)
    return
  end
  self.PendingCreatePortalIDs[InstanceID] = nil
  PortalInstance:SetActorRef(ActorRef)
  if self.ActiveVisibilityPortalIDs[InstanceID] then
    self.PendingVisibilityCheckIDs[InstanceID] = false
  end
  self:QueueCreateCompletionForInstance(InstanceID, true, EPortalCreateResult.Spawned)
  _SP.Logger.Log(string.format("%sPortal creation completed: InstanceID=%s Actor=%s", LogPrefixStr, tostring(InstanceID), tostring(ActorRef)))
end

function s_CSM_PortalSystem:OnPortalStateChanged(InstanceID)
  local PortalInstance = self.PortalInstances[InstanceID]
  if nil == PortalInstance then
    return
  end
  local PortalManager = self.PortalManager
  if nil == PortalManager then
    _SP.Logger.LogError(string.format("%sOnPortalStateChanged event rejected, PortalManager is nil: InstanceID=%s", LogPrefixStr, tostring(InstanceID)))
    return
  end
  PortalInstance:OnPortalStateChanged(PortalManager:GetPortalState(InstanceID))
end

function s_CSM_PortalSystem:RegisterOnPortalStateChanged(LuaObject, Callback, ...)
  return self.PortalStateChangedDelegate:Register(LuaObject, Callback, ...)
end

function s_CSM_PortalSystem:UnRegisterOnPortalStateChanged(BindID)
  self.PortalStateChangedDelegate:UnRegister(BindID)
end

function s_CSM_PortalSystem:BroadcastPortalStateChanged(InstanceID, State)
  self.PortalStateChangedDelegate:Broadcast(InstanceID, State)
end

function s_CSM_PortalSystem:RegisterConditionForTeleport(InstanceID, CallbackObject, CallbackFunc, ...)
  if type(InstanceID) ~= "number" or InstanceID <= 0 then
    _SP.Logger.LogWarn(string.format("%sRegisterConditionForTeleport rejected invalid InstanceID: InstanceID=%s", LogPrefixStr, tostring(InstanceID)))
    return false
  end
  if type(CallbackObject) ~= "table" or type(CallbackFunc) ~= "function" then
    _SP.Logger.LogError(string.format("%sRegisterConditionForTeleport rejected invalid callback: InstanceID=%s", LogPrefixStr, tostring(InstanceID)))
    return false
  end
  local WaitingList = self.TeleportConditionWaitingLists[InstanceID]
  if nil == WaitingList then
    WaitingList = _SP.DeclarationUtil.WaitingList(string.format("PortalTeleportCondition_%s", tostring(InstanceID)))
    self.TeleportConditionWaitingLists[InstanceID] = WaitingList
  end
  CallbackFunc(CallbackObject, WaitingList, ...)
  if WaitingList:CheckWaitingListIsEmpty() then
    self.TeleportConditionWaitingLists[InstanceID] = nil
    _SP.Logger.LogWarn(string.format("%sRegisterConditionForTeleport registered no condition: InstanceID=%s", LogPrefixStr, tostring(InstanceID)))
    return false
  end
  _SP.Logger.Log(string.format("%sRegisterConditionForTeleport completed: InstanceID=%s Conditions=%s", LogPrefixStr, tostring(InstanceID), WaitingList:ToString()))
  return true
end

function s_CSM_PortalSystem:RegisterConditionForLoadingTransmit(InstanceID, CallbackObject, CallbackFunc, ...)
  if type(InstanceID) ~= "number" or InstanceID <= 0 then
    _SP.Logger.LogWarn(string.format("%sRegisterConditionForLoadingTransmit rejected invalid InstanceID: InstanceID=%s", LogPrefixStr, tostring(InstanceID)))
    return false
  end
  if type(CallbackObject) ~= "table" or type(CallbackFunc) ~= "function" then
    _SP.Logger.LogError(string.format("%sRegisterConditionForLoadingTransmit rejected invalid callback: InstanceID=%s", LogPrefixStr, tostring(InstanceID)))
    return false
  end
  local WaitingList = self.LoadingConditionWaitingLists[InstanceID]
  if nil == WaitingList then
    WaitingList = _SP.DeclarationUtil.WaitingList(string.format("PortalLoadingCondition_%s", tostring(InstanceID)))
    self.LoadingConditionWaitingLists[InstanceID] = WaitingList
  end
  CallbackFunc(CallbackObject, WaitingList, ...)
  if WaitingList:CheckWaitingListIsEmpty() then
    self.LoadingConditionWaitingLists[InstanceID] = nil
    _SP.Logger.LogWarn(string.format("%sRegisterConditionForLoadingTransmit registered no condition: InstanceID=%s", LogPrefixStr, tostring(InstanceID)))
    return false
  end
  _SP.Logger.Log(string.format("%sRegisterConditionForLoadingTransmit completed: InstanceID=%s Conditions=%s", LogPrefixStr, tostring(InstanceID), WaitingList:ToString()))
  return true
end

function s_CSM_PortalSystem:RegisterOnLoadingTransmitStart(LuaObject, Callback)
  return self.LoadingTransmitStartDelegate:Register(LuaObject, Callback)
end

function s_CSM_PortalSystem:UnRegisterOnLoadingTransmitStart(BindID)
  self.LoadingTransmitStartDelegate:UnRegister(BindID)
end

function s_CSM_PortalSystem:IsTeleportConditionsReady(InstanceID)
  local WaitingList = self.TeleportConditionWaitingLists[InstanceID]
  if nil == WaitingList then
    return true
  end
  if not WaitingList:CheckWaitingListIsEmpty() then
    return false
  end
  self.TeleportConditionWaitingLists[InstanceID] = nil
  return true
end

function s_CSM_PortalSystem:IsLoadingTransmitConditionsReady(InstanceID)
  local WaitingList = self.LoadingConditionWaitingLists[InstanceID]
  if nil == WaitingList then
    return true
  end
  if not WaitingList:CheckWaitingListIsEmpty() then
    return false
  end
  self.LoadingConditionWaitingLists[InstanceID] = nil
  return true
end

function s_CSM_PortalSystem:TryFinishLoadingTransmitWaiting()
  local Context = self.ActiveTransmitContext
  if nil == Context then
    return
  end
  local Handle = Context.LoadingWaitingHandle
  if nil == Handle then
    return
  end
  local PortalInstance = self.PortalInstances[Context.InstanceID]
  if nil == PortalInstance or not PortalInstance:IsCurrentRequest(Context.RequestID) then
    return
  end
  if not self:IsLoadingTransmitConditionsReady(Context.InstanceID) then
    return
  end
  Context.LoadingWaitingHandle = nil
  _SP.Logger.Log(string.format("%sLoading transmit conditions ready: InstanceID=%s RequestID=%s", LogPrefixStr, tostring(Context.InstanceID), tostring(Context.RequestID)))
  Handle:OnWaitingOver()
end

function s_CSM_PortalSystem:StartPendingTeleportTracking(InstanceID)
  self.PendingTeleportInstanceIDs[InstanceID] = true
end

function s_CSM_PortalSystem:StopPendingTeleportTracking(InstanceID)
  self.PendingTeleportInstanceIDs[InstanceID] = nil
end

function s_CSM_PortalSystem:OnPortalPendingReady(InstanceID, RequestID)
  local PortalManager = self.PortalManager
  if nil == PortalManager then
    self:CancelPendingTeleport(InstanceID, RequestID, "PortalManagerUnavailable")
    return
  end
  _SP.Logger.Log(string.format("%sOnPortalPendingReady: InstanceID=%s RequestID=%s", LogPrefixStr, tostring(InstanceID), tostring(RequestID)))
  local bResolved, Context = PortalManager:ResolvePendingTeleport(InstanceID, RequestID)
  if not bResolved then
    _SP.Logger.LogWarn(string.format("%sOnPortalPendingReady: resolve failed. InstanceID=%s RequestID=%s", LogPrefixStr, tostring(InstanceID), tostring(RequestID)))
    local PortalInstance = self.PortalInstances[InstanceID]
    if nil ~= PortalInstance then
      PortalInstance:ResetPendingTeleportTracking(RequestID)
    end
    return
  end
  local bAccepted, FailureReason = self:MovePlayer(Context)
  if not bAccepted then
    self:CancelPendingTeleport(InstanceID, RequestID, FailureReason)
    return
  end
  if not PortalManager:BeginPortalTeleport(InstanceID, RequestID) then
    self.ActiveTransmitContext = nil
    self:CancelPendingTeleport(InstanceID, RequestID, "BeginTeleportFailed")
  end
end

function s_CSM_PortalSystem:MovePlayer(Context)
  if self.ActiveTransmitContext ~= nil then
    return false, "TransmitBusy"
  end
  if nil == Context or 0 == Context.InstanceID or 0 == Context.RequestID or nil == Context.TargetTransform or nil == Context.MappedVelocity then
    return false, "InvalidTransmitContext"
  end
  if nil == self.TransmitModule then
    return false, "TransmitSystemUnavailable"
  end
  self.ActiveTransmitContext = {
    InstanceID = Context.InstanceID,
    RequestID = Context.RequestID,
    TargetTransform = Context.TargetTransform,
    MappedVelocity = Context.MappedVelocity,
    Elapsed = 0
  }
  if self.TransmitPolicy == EPortalTransmitPolicy.Direct then
    _SP.Logger.Log(string.format("%sMovePlayer: DirectlyTransmit requested. Policy=%s InstanceID=%s RequestID=%s", LogPrefixStr, tostring(self.TransmitPolicy), tostring(Context.InstanceID), tostring(Context.RequestID)))
    self.TransmitModule:DirectlyTransmit(Context.TargetTransform, true, UE.ECameraResetMode.Teleport, true)
  else
    _SP.Logger.Log(string.format("%sMovePlayer: TransmitByTransform requested. Policy=%s InstanceID=%s RequestID=%s", LogPrefixStr, tostring(self.TransmitPolicy), tostring(Context.InstanceID), tostring(Context.RequestID)))
    self.TransmitModule:TransmitByTransform(Context.TargetTransform)
  end
  return true, nil
end

function s_CSM_PortalSystem:SetLoadingTransmitUnmovable(bUnmovable)
  if self.bLoadingTransmitUnmovable == bUnmovable then
    return
  end
  local GameSystemManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance)
  if nil == GameSystemManager then
    _SP.Logger.LogError(LogPrefixStr .. " SetLoadingTransmitUnmovable failed: GameSystemManager is nil")
    return
  end
  local RoleManager = GameSystemManager:GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  if nil == RoleManager then
    _SP.Logger.LogError(LogPrefixStr .. " SetLoadingTransmitUnmovable failed: RoleManager is nil")
    return
  end
  RoleManager:SetCharacterUnmovable(bUnmovable, "PortalLoadingTransmit")
  self.bLoadingTransmitUnmovable = bUnmovable
  _SP.Logger.Log(string.format("%sSetLoadingTransmitUnmovable: Unmovable=%s", LogPrefixStr, tostring(bUnmovable)))
end

function s_CSM_PortalSystem:CompleteActiveTransmit(FinishSource)
  local Context = self.ActiveTransmitContext
  if nil == Context then
    return false
  end
  local PortalManager = self.PortalManager
  if nil == PortalManager then
    _SP.Logger.LogError(string.format("%sCompleteActiveTransmit failed, PortalManager is nil: Source=%s InstanceID=%s RequestID=%s", LogPrefixStr, tostring(FinishSource), tostring(Context.InstanceID), tostring(Context.RequestID)))
    self:CancelPendingTeleport(Context.InstanceID, Context.RequestID, "PortalManagerUnavailable")
    return false
  end
  _SP.Logger.Log(string.format("%sCompleteActiveTransmit matched: Source=%s InstanceID=%s RequestID=%s", LogPrefixStr, tostring(FinishSource), tostring(Context.InstanceID), tostring(Context.RequestID)))
  local bCompleted = PortalManager:CompletePortalTeleport(Context.InstanceID, Context.RequestID, Context.MappedVelocity)
  if not bCompleted then
    _SP.Logger.LogWarn(string.format("%sCompleteActiveTransmit rejected: Source=%s InstanceID=%s RequestID=%s", LogPrefixStr, tostring(FinishSource), tostring(Context.InstanceID), tostring(Context.RequestID)))
    self:CancelPendingTeleport(Context.InstanceID, Context.RequestID, "CompleteTeleportFailed")
    return false
  end
  self:SetLoadingTransmitUnmovable(false)
  self.ActiveTransmitContext = nil
  _SP.Logger.Log(string.format("%sCompleteActiveTransmit completed: Source=%s InstanceID=%s RequestID=%s", LogPrefixStr, tostring(FinishSource), tostring(Context.InstanceID), tostring(Context.RequestID)))
  return true
end

function s_CSM_PortalSystem:OnTransmitFinishWithData(TransmitFinishData)
  local Context = self.ActiveTransmitContext
  if nil == Context then
    return
  end
  if nil == TransmitFinishData then
    _SP.Logger.LogWarn(string.format("%sOnTransmitFinishWithData, data is nil! InstanceID=%s RequestID=%s", LogPrefixStr, tostring(Context.InstanceID), tostring(Context.RequestID)))
    return
  end
  if TransmitFinishData.reqType ~= DIRECT_TRANSMIT_REQ_TYPE then
    return
  end
  if nil == TransmitFinishData.targetTransform then
    _SP.Logger.LogWarn(string.format("%sOnTransmitFinishWithData, target is nil: InstanceID=%s RequestID=%s", LogPrefixStr, tostring(Context.InstanceID), tostring(Context.RequestID)))
    return
  end
  local bSameTarget = UE.UKismetMathLibrary.NearlyEqual_TransformTransform(Context.TargetTransform, TransmitFinishData.targetTransform, 1.0, 0.1, 0.01)
  if not bSameTarget then
    _SP.Logger.LogWarn(string.format("%sOnTransmitFinishWithData,target mismatched: InstanceID=%s RequestID=%s", LogPrefixStr, tostring(Context.InstanceID), tostring(Context.RequestID)))
    return
  end
  self:CompleteActiveTransmit("OnTransmitFinishWithData")
end

function s_CSM_PortalSystem:OnTransmitSwitchStateChange(ArriveState, WaitingList)
  local Context = self.ActiveTransmitContext
  if nil == Context or self.TransmitPolicy ~= EPortalTransmitPolicy.Loading then
    return
  end
  local PortalInstance = self.PortalInstances[Context.InstanceID]
  if nil == PortalInstance or not PortalInstance:IsCurrentRequest(Context.RequestID) then
    return
  end
  if ArriveState == UE.ESPTransmitState.OnFadeIn and nil == WaitingList then
    return
  end
  _SP.Logger.Log(string.format("%sOnTransmitSwitchStateChange: ArriveState=%s WaitingListValid=%s InstanceID=%s RequestID=%s Elapsed=%s", LogPrefixStr, tostring(ArriveState), tostring(nil ~= WaitingList), tostring(Context.InstanceID), tostring(Context.RequestID), tostring(Context.Elapsed)))
  if ArriveState == UE.ESPTransmitState.OnFadeIn then
    local Handle = WaitingList:RegisterWaitingList(string.format("PortalLoadingConditions_%s_%s", tostring(Context.InstanceID), tostring(Context.RequestID)))
    if nil == Handle then
      _SP.Logger.LogError(string.format("%sLoading transmit waiting registration failed: InstanceID=%s RequestID=%s", LogPrefixStr, tostring(Context.InstanceID), tostring(Context.RequestID)))
      return
    end
    self:SetLoadingTransmitUnmovable(true)
    _SP.Logger.Log(string.format("%sLoading transmit start: InstanceID=%s RequestID=%s", LogPrefixStr, tostring(Context.InstanceID), tostring(Context.RequestID)))
    self.LoadingTransmitStartDelegate:Broadcast(Context.InstanceID)
    Context.LoadingWaitingHandle = Handle
    self:TryFinishLoadingTransmitWaiting()
    return
  end
  if ArriveState ~= UE.ESPTransmitState.AfterTransmitEnd then
    return
  end
  self:CompleteActiveTransmit("OnTransmitSwitchStateChange")
end

function s_CSM_PortalSystem:CancelPendingTeleport(InstanceID, RequestID, FailureReason)
  local PortalInstance = self.PortalInstances[InstanceID]
  if nil ~= PortalInstance then
    PortalInstance:ResetPendingTeleportTracking(RequestID)
  end
  if nil ~= self.ActiveTransmitContext and self.ActiveTransmitContext.InstanceID == InstanceID and self.ActiveTransmitContext.RequestID == RequestID then
    self:SetLoadingTransmitUnmovable(false)
    self.ActiveTransmitContext = nil
  end
  local PortalManager = self.PortalManager
  local bCancelled = nil ~= PortalManager and PortalManager:CancelPendingTeleport(InstanceID, RequestID)
  if bCancelled then
    _SP.Logger.Log(string.format("%sCancelPendingTeleport: InstanceID=%s RequestID=%s Reason=%s", LogPrefixStr, tostring(InstanceID), tostring(RequestID), tostring(FailureReason)))
  else
    _SP.Logger.LogWarn(string.format("%sCancelPendingTeleport failed: InstanceID=%s RequestID=%s Reason=%s PortalManagerValid=%s", LogPrefixStr, tostring(InstanceID), tostring(RequestID), tostring(FailureReason), tostring(nil ~= PortalManager)))
  end
  return bCancelled
end

function s_CSM_PortalSystem:OnInstanceStateChange(InstanceState, SystemNameIndex, InstanceIDs)
  if SystemNameIndex ~= self.SystemNameIndex then
    return
  end
  local State = UE.ESPLEInstancesState
  for _, InstanceID in pairs(InstanceIDs) do
    if InstanceState == State.Load then
      self:TryStartStaticPortalCreation(InstanceID)
    elseif InstanceState == State.Active then
      self:TryStartStaticPortalCreation(InstanceID)
      self.ActiveVisibilityPortalIDs[InstanceID] = true
      self.PendingVisibilityCheckIDs[InstanceID] = false
    elseif InstanceState == State.Deactive then
      self:DeactivatePortal(InstanceID)
    elseif InstanceState == State.Unload then
      self:DestroyPortal(InstanceID)
    end
  end
end

function s_CSM_PortalSystem:ApplyPortalVisibility(InstanceID, bVisible)
  local bOldVisible = self.VisiblePortalIDs[InstanceID] == true
  if bOldVisible == bVisible then
    return
  end
  self.VisiblePortalIDs[InstanceID] = bVisible and true or nil
  if self.PortalManager ~= nil then
    self.PortalManager:SetPortalVisible(InstanceID, bVisible)
  end
end

function s_CSM_PortalSystem:DeactivatePortal(InstanceID)
  self.ActiveVisibilityPortalIDs[InstanceID] = nil
  self.PendingVisibilityCheckIDs[InstanceID] = nil
  local PortalInstance = self.PortalInstances[InstanceID]
  if nil ~= PortalInstance and PortalInstance:HasCurrentRequest() then
    self:CancelPendingTeleport(InstanceID, PortalInstance:GetCurrentRequestID(), "Deactive")
  end
  self:ApplyPortalVisibility(InstanceID, false)
end

function s_CSM_PortalSystem:DestroyPortalInternal(InstanceID)
  local PortalInstance = self.PortalInstances[InstanceID]
  if nil ~= PortalInstance then
    PortalInstance:Destroy()
    self.PortalInstances[InstanceID] = nil
  end
  if nil ~= self.PortalManager then
    self.PortalManager:UnregisterPortal(InstanceID)
  end
end

function s_CSM_PortalSystem:DestroyPortal(InstanceID)
  if type(InstanceID) ~= "number" or InstanceID <= 0 then
    _SP.Logger.LogWarn(string.format("%sDestroyPortal rejected invalid InstanceID: InstanceID=%s", LogPrefixStr, tostring(InstanceID)))
    return false
  end
  self.TeleportConditionWaitingLists[InstanceID] = nil
  self.LoadingConditionWaitingLists[InstanceID] = nil
  local CreateHandle = self.CreateHandleByInstance[InstanceID]
  local CreateRequest = nil ~= CreateHandle and self.CreateRequests[CreateHandle] or nil
  local bExists = nil ~= self.PortalInstances[InstanceID] or nil ~= self.PendingCreatePortalIDs[InstanceID] or nil ~= CreateRequest
  if not bExists then
    return false
  end
  self:DeactivatePortal(InstanceID)
  self.PendingTeleportInstanceIDs[InstanceID] = nil
  if nil ~= self.ActiveTransmitContext and self.ActiveTransmitContext.InstanceID == InstanceID then
    self:SetLoadingTransmitUnmovable(false)
    self.ActiveTransmitContext = nil
  end
  self.PendingCreatePortalIDs[InstanceID] = nil
  self:DestroyPortalInternal(InstanceID)
  if nil ~= CreateRequest then
    CreateRequest.bCompleted = true
    CreateRequest.bSuccess = false
    CreateRequest.Result = EPortalCreateResult.Unloaded
    CreateRequest.DispatchFrame = _SP.GEnv.GameFrameNumber + 1
    self.PendingCreateCompletions[CreateHandle] = true
  end
  return true
end

function s_CSM_PortalSystem:UpdatePortalVisibility()
  local VisibilityModule = self.ParentSubModule.MainModule:GetSubModule("VisibilityModule")
  if nil == VisibilityModule then
    return
  end
  for InstanceID in pairs(self.ActiveVisibilityPortalIDs) do
    if nil == self.PendingVisibilityCheckIDs[InstanceID] then
      self.PendingVisibilityCheckIDs[InstanceID] = false
    end
  end
  local CheckedCount = 0
  for InstanceID, bChecked in pairs(self.PendingVisibilityCheckIDs) do
    if not bChecked then
      self.PendingVisibilityCheckIDs[InstanceID] = true
      local PortalInstance = self.PortalInstances[InstanceID]
      local bVisible = false
      if nil ~= PortalInstance and nil ~= PortalInstance.ActorRef and self.ActiveVisibilityPortalIDs[InstanceID] then
        local DoorAPosition, DoorBPosition = PortalInstance:GetDoorPositions()
        local bDoorAVisible = VisibilityModule:CheckStaticObjectVisibility(InstanceID, self.SystemNameIndex, DoorAPosition.X, DoorAPosition.Y, DoorAPosition.Z, self.NearVisibleRadius)
        local bDoorBVisible = false
        if not bDoorAVisible then
          bDoorBVisible = VisibilityModule:CheckStaticObjectVisibility(InstanceID, self.SystemNameIndex, DoorBPosition.X, DoorBPosition.Y, DoorBPosition.Z, self.NearVisibleRadius)
        end
        bVisible = bDoorAVisible or bDoorBVisible
      end
      local bNewVisible = bVisible and self.ActiveVisibilityPortalIDs[InstanceID] == true
      if not bNewVisible and nil ~= PortalInstance and PortalInstance:HasCurrentRequest() then
      else
        self:ApplyPortalVisibility(InstanceID, bNewVisible)
      end
      CheckedCount = CheckedCount + 1
      if CheckedCount >= self.CalcDistanceMaxNum then
        break
      end
    end
  end
  for _, bChecked in pairs(self.PendingVisibilityCheckIDs) do
    if not bChecked then
      return
    end
  end
  self.PendingVisibilityCheckIDs = {}
end

function s_CSM_PortalSystem:OnCoreTick(DeltaTime)
  self:DispatchCreateCompletions()
  self:UpdatePortalVisibility()
  for InstanceID in pairs(self.PendingTeleportInstanceIDs) do
    local PortalInstance = self.PortalInstances[InstanceID]
    if nil ~= PortalInstance then
      PortalInstance:TickPendingTeleport(DeltaTime)
    else
      self.PendingTeleportInstanceIDs[InstanceID] = nil
    end
  end
  self:TryFinishLoadingTransmitWaiting()
  if nil ~= self.ActiveTransmitContext then
    self.ActiveTransmitContext.Elapsed = self.ActiveTransmitContext.Elapsed + DeltaTime
    if self.ActiveTransmitContext.Elapsed >= self.ParentSubModule.SubModuleConfig.TransmitTimeout then
      local Context = self.ActiveTransmitContext
      self:CancelPendingTeleport(Context.InstanceID, Context.RequestID, "TransmitTimeout")
      _SP.Logger.LogWarn(LogPrefixStr .. " Portal transmit timeout, InstanceID=%s RequestID=%s", tostring(Context.InstanceID), tostring(Context.RequestID))
    end
  end
end

return s_CSM_PortalSystem
