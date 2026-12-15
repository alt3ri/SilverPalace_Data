local s_HD_HD_HomeDecoration = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local lt_HD_HomeDecorationGScenarioDispatcher = require("Module/MainModule_HomeDecoration/SM_HD_HomeDecoration/ModuleSystem/lt_HD_HomeDecorationGScenarioDispatcher")
local lt_HD_DecorationSlotInstance = require("Module/MainModule_HomeDecoration/SM_HD_HomeDecoration/HomeDecoration/Slot/lt_HD_DecorationSlotInstance")
local lt_HD_DecorationSpawner = require("Module/MainModule_HomeDecoration/SM_HD_HomeDecoration/HomeDecoration/Spawner/lt_HD_DecorationSpawner")
local lt_HD_HomeDecorationConfigData = require("Module/MainModule_HomeDecoration/SM_HD_HomeDecoration/HomeDecoration/lt_HD_HomeDecorationConfigData")
local lt_HD_MapTimeSubLevelTOD = require("Module/MainModule_HomeDecoration/SM_HD_HomeDecoration/HomeDecoration/lt_HD_MapTimeSubLevelTOD")
local lt_HD_RuntimeEditStateActor = require("Module/MainModule_HomeDecoration/SM_HD_HomeDecoration/HomeDecoration/lt_HD_RuntimeEditStateActor")

function s_HD_HD_HomeDecoration:OnConstruct(waitingList)
  self.OnLoadStateChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.bRuntimeEditState = false
  self.RuntimeEditCharacterSnapshot = nil
  self.PendingRuntimeEditExit = nil
  self.RuntimeEditStateActorManager = lt_HD_RuntimeEditStateActor:New()
  self.CoreTickHandle = nil
  self.LoadState = self.SubModuleConfig.LoadState.Idle
  self.CurrentMapID = 0
  self.CurrentConfigID = 0
  self.InitializationSlotStateMap = nil
  self.InitializationInviteAIDecorationItemIDs = {}
  self.SlotInstances = {}
  self.InviteAISlotIDs = {}
  self.AIButlerSlotID = nil
  self.ParentToChildSlots = {}
  self.ChildSlotPlacementBases = {}
  self.RuntimeAttachmentStates = {}
  self.bBuildingInitialSlots = false
  self.ErrorSummary = {}
  self.InitialLoadWaitingHandle = nil
  self.InitialLoadElapsedSeconds = nil
  self.bInitialLoadFinalized = false
  self.ConfigData = nil
  self.SlotDependencies = nil
  self.GScenarioDispatcher = nil
  self.MapTimeSubLevelTOD = lt_HD_MapTimeSubLevelTOD:New(self)
  self.MapTimeSubLevelTOD:Initialize()
end

function s_HD_HD_HomeDecoration:OnInitialize(waitingList)
  self:ResolveDependencies()
  if self.GScenarioDispatcher == nil then
    self.GScenarioDispatcher = lt_HD_HomeDecorationGScenarioDispatcher:New(self.ParentSubModule.MainModule, self)
  end
  if nil ~= waitingList then
    self.InitialLoadWaitingHandle = waitingList:RegisterWaitingList("HomeDecorationInitialActors")
  end
  if nil == self.CoreTickHandle then
    self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  end
  self.InitialLoadElapsedSeconds = self.SubModuleConfig.InitialLoadTimeoutSeconds > 0 and 0 or nil
end

function s_HD_HD_HomeDecoration:NormalizeInitializeSlotStates(InitializeData)
  self.InitializationSlotStateMap = nil
  if nil == InitializeData then
    return nil
  end
  local PlayerSlotStates = {}
  self.InitializationSlotStateMap = {}
  for _, SlotState in ipairs(InitializeData.SlotStates or {}) do
    local SlotID = SlotState and tonumber(SlotState.SlotId) or 0
    local DecorationItemID = SlotState and tonumber(SlotState.DecorationItemId) or nil
    if SlotID > 0 then
      local PlayerSlotState = {
        SlotID = SlotID,
        DecorationItemID = DecorationItemID,
        Attachments = SlotState.Attachments
      }
      table.insert(PlayerSlotStates, PlayerSlotState)
      self.InitializationSlotStateMap[SlotID] = PlayerSlotState
    end
  end
  return PlayerSlotStates
end

function s_HD_HD_HomeDecoration:OnCoreTick(DeltaTime)
  if self.PendingRuntimeEditExit ~= nil then
    self:ProcessPendingRuntimeEditExit(DeltaTime)
  end
  if nil ~= self.InitialLoadElapsedSeconds then
    self.InitialLoadElapsedSeconds = self.InitialLoadElapsedSeconds + DeltaTime
    if self.InitialLoadElapsedSeconds >= self.SubModuleConfig.InitialLoadTimeoutSeconds then
      self.InitialLoadElapsedSeconds = nil
      self:OnInitialLoadTimeout()
    end
  end
end

function s_HD_HD_HomeDecoration:OnInitialLoadTimeout()
  if self.LoadState ~= self.SubModuleConfig.LoadState.Loading then
    return
  end
  local PendingSlotIDs = {}
  for _, Slot in pairs(self.SlotInstances) do
    if Slot:IsInitialDecorationPending() then
      local PendingOperation = Slot.PendingSpawnOperation
      local EntryID = PendingOperation and PendingOperation.SpawnSpec and PendingOperation.SpawnSpec.EntryID or nil
      table.insert(PendingSlotIDs, string.format("%s(EntryID=%s)", tostring(Slot:GetSlotID()), tostring(EntryID)))
    end
  end
  if #PendingSlotIDs > 0 then
    _SP.Logger.LogWarn(string.format("[HomeDecoration] s_HD_HD_HomeDecoration=>OnInitialLoadTimeout  loading UI finished while Slot requests continue, MapID=%s, TimeoutSeconds=%s, PendingCount=%s, PendingSlots=%s", tostring(self.CurrentMapID), tostring(self.SubModuleConfig.InitialLoadTimeoutSeconds), tostring(#PendingSlotIDs), table.concat(PendingSlotIDs, "|")))
  end
  self:FinishInitialLoadWaiting()
  self:FinalizeInitialLoad(true)
end

function s_HD_HD_HomeDecoration:OnClear(waitingList)
  self.MapTimeSubLevelTOD:UnInitialize()
  self:ExitRuntimeEditState()
  if self.GScenarioDispatcher ~= nil then
    self.GScenarioDispatcher:UnInitialize()
    self.GScenarioDispatcher = nil
  end
  if nil ~= self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
  self:DestroyMapSlots()
  self:FinishInitialLoadWaiting()
  self.OnLoadStateChanged:RemoveAll()
end

function s_HD_HD_HomeDecoration:OnUnInitialize()
  self.MapTimeSubLevelTOD:UnInitialize()
  self:ExitRuntimeEditState()
  if self.GScenarioDispatcher ~= nil then
    self.GScenarioDispatcher:UnInitialize()
    self.GScenarioDispatcher = nil
  end
  if nil ~= self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
  self:DestroyMapSlots()
  self:FinishInitialLoadWaiting()
  self.OnLoadStateChanged:RemoveAll()
end

function s_HD_HD_HomeDecoration:GetLoadState()
  return self.LoadState
end

function s_HD_HD_HomeDecoration:GetAIButlerSlotTransform()
  local CachedSlot = self.AIButlerSlotID ~= nil and self.SlotInstances[self.AIButlerSlotID] or nil
  if nil ~= CachedSlot then
    return CachedSlot:GetTransform()
  end
  local AIButlerMountType = self.SubModuleConfig:ResolveAIButlerMountType()
  if nil == AIButlerMountType then
    return nil
  end
  local TargetSlotKey, TargetSlotID
  for SlotID, Slot in pairs(self.SlotInstances) do
    local CurrentSlotID = tonumber(SlotID)
    local MountTypes = nil ~= Slot and Slot:GetMountTypes() or {}
    local bAIButlerSlot = nil ~= CurrentSlotID and 1 == #MountTypes and tonumber(MountTypes[1]) == AIButlerMountType
    if bAIButlerSlot and (nil == TargetSlotID or TargetSlotID > CurrentSlotID) then
      TargetSlotKey = SlotID
      TargetSlotID = CurrentSlotID
    end
  end
  self.AIButlerSlotID = TargetSlotKey
  local TargetSlot = nil ~= TargetSlotKey and self.SlotInstances[TargetSlotKey] or nil
  return nil ~= TargetSlot and TargetSlot:GetTransform() or nil
end

function s_HD_HD_HomeDecoration:GetSlotHardDecorationID(SlotID)
  if type(SlotID) ~= "number" or SlotID <= 0 then
    _SP.Logger.LogWarn(string.format("[HomeDecoration] s_HD_HD_HomeDecoration=>GetSlotHardDecorationID  invalid SlotID=%s", tostring(SlotID)))
    return 0
  end
  local Slot = self.SlotInstances[SlotID]
  if nil == Slot then
    _SP.Logger.Log(string.format("[HomeDecoration] s_HD_HD_HomeDecoration=>GetSlotHardDecorationID  slot not found, SlotID=%s", tostring(SlotID)))
    return 0
  end
  return Slot:GetCurrentHardDecorationID()
end

function s_HD_HD_HomeDecoration:ResolveSlotByInteractingObjectInstanceID(InstanceID)
  InstanceID = tonumber(InstanceID)
  if nil == InstanceID or InstanceID <= 0 then
    return nil
  end
  for _, Slot in pairs(self.SlotInstances) do
    local CurrentHandle = Slot.CurrentHandle
    if nil ~= CurrentHandle and tonumber(CurrentHandle.InteractingObjectInstanceID) == InstanceID then
      return Slot
    end
  end
  return nil
end

function s_HD_HD_HomeDecoration:ResolveSlotInteractionIdentity(Slot)
  local CurrentHandle = nil ~= Slot and Slot.CurrentHandle or nil
  if nil == CurrentHandle or nil == CurrentHandle.InteractingObjectInstanceID then
    return nil, 0
  end
  return CurrentHandle.InteractingObjectInstanceID, Slot:GetCurrentDecorationItemID()
end

function s_HD_HD_HomeDecoration:ResolveSoftDecorationInstanceByInstanceID(InstanceID)
  local Slot = self:ResolveSlotByInteractingObjectInstanceID(InstanceID)
  if nil == Slot then
    return nil
  end
  local CurrentHandle = Slot.CurrentHandle
  if nil == CurrentHandle or CurrentHandle:GetSpawnRoute() ~= self.SubModuleConfig.SpawnRoute.Soft then
    return nil
  end
  return CurrentHandle
end

function s_HD_HD_HomeDecoration:IsInteractingObjectDisabled(InstanceID)
  local Slot = self:ResolveSlotByInteractingObjectInstanceID(InstanceID)
  if nil ~= Slot then
    local MountTypes = Slot:GetMountTypes() or {}
    local InviteAIMountType = self.SubModuleConfig:ResolveInviteAIMountType()
    if nil ~= InviteAIMountType and 1 == #MountTypes and tonumber(MountTypes[1]) == InviteAIMountType then
      return true
    end
  end
  local SoftDecorationInstance = self:ResolveSoftDecorationInstanceByInstanceID(InstanceID)
  if nil == SoftDecorationInstance then
    return false
  end
  local CharacterID = self:GetCurrentPlayerCharacterID()
  if nil == CharacterID then
    return false
  end
  return not SoftDecorationInstance:IsCharacterAllowed(CharacterID)
end

function s_HD_HD_HomeDecoration:GetCurrentPlayerCharacterID()
  if self.RoleManager == nil then
    return nil
  end
  local CharacterID = tonumber(self.RoleManager:GetCurrentCharacterID())
  if nil == CharacterID or CharacterID <= 0 then
    return nil
  end
  return CharacterID
end

function s_HD_HD_HomeDecoration:GetActiveInteractiveInstanceID()
  local FunctionalNPCModule = _SP.ModuleManager.CurrentModule:GetSubModule("FunctionalNPCModule")
  local InteractiveSystem = FunctionalNPCModule and FunctionalNPCModule:GetSubModuleSystem("InteractiveSystem") or nil
  return InteractiveSystem and tonumber(InteractiveSystem.ActiveBeInteractorInstanceID) or nil
end

function s_HD_HD_HomeDecoration:BeginPendingRuntimeEditExit()
  local InstanceID = self:GetActiveInteractiveInstanceID()
  local SoftDecorationInstance = InstanceID and self:ResolveSoftDecorationInstanceByInstanceID(InstanceID) or nil
  if nil == SoftDecorationInstance or nil == SoftDecorationInstance.ChairBindingHandle then
    return false
  end
  local StateFlowItem = SoftDecorationInstance.ObjectHandle and SoftDecorationInstance.ObjectHandle.StateFlowItem or nil
  local ClaimState = self.ClaimSystem and self.ClaimSystem.ParentSubModule and self.ClaimSystem.ParentSubModule.SubModuleConfig.ClaimState or nil
  local CurrentState = StateFlowItem and StateFlowItem.CurrentState or nil
  if nil == ClaimState then
    return false
  end
  if CurrentState == ClaimState.Standed then
    return false
  end
  SoftDecorationInstance.ObjectHandle:SendLogicEvent("LeaveChair")
  self.PendingRuntimeEditExit = {
    InstanceID = InstanceID,
    ElapsedSeconds = 0,
    TimeoutSeconds = 5
  }
  return true
end

function s_HD_HD_HomeDecoration:EnterRuntimeEditStateForSlots()
  for _, Slot in pairs(self.SlotInstances) do
    Slot:EnterRuntimeEditState()
  end
end

function s_HD_HD_HomeDecoration:ExitRuntimeEditStateForSlots()
  for _, Slot in pairs(self.SlotInstances) do
    Slot:ExitRuntimeEditState()
  end
end

function s_HD_HD_HomeDecoration:CompleteRuntimeEditStateEntry()
  self.bRuntimeEditState = true
  self.RuntimeEditCharacterSnapshot = self:ClearSceneCharacters()
  self:EnterRuntimeEditStateForSlots()
  self.RuntimeEditStateActorManager:Request()
  _SP.Logger.Log(string.format("[HomeDecoration] s_HD_HD_HomeDecoration=>EnterRuntimeEditState, bPlayerHidden=%s", tostring(self.RuntimeEditCharacterSnapshot.PlayerHidden)))
end

function s_HD_HD_HomeDecoration:ProcessPendingRuntimeEditExit(DeltaTime)
  local PendingExit = self.PendingRuntimeEditExit
  if nil == PendingExit then
    return
  end
  PendingExit.ElapsedSeconds = PendingExit.ElapsedSeconds + (DeltaTime or 0)
  local SoftDecorationInstance = self:ResolveSoftDecorationInstanceByInstanceID(PendingExit.InstanceID)
  if nil == SoftDecorationInstance or not SoftDecorationInstance:IsValid() then
    _SP.Logger.LogWarn(string.format("[HomeDecoration] runtime edit exit cancelled, invalid instance, InstanceID=%s", tostring(PendingExit.InstanceID)))
    self.PendingRuntimeEditExit = nil
    return
  end
  local ObjectHandle = SoftDecorationInstance.ObjectHandle
  if nil == ObjectHandle then
    _SP.Logger.LogWarn(string.format("[HomeDecoration] runtime edit exit cancelled, object handle is invalid, InstanceID=%s", tostring(PendingExit.InstanceID)))
    self.PendingRuntimeEditExit = nil
    return
  end
  local StateFlowItem = ObjectHandle.StateFlowItem
  local ClaimState = self.ClaimSystem and self.ClaimSystem.ParentSubModule and self.ClaimSystem.ParentSubModule.SubModuleConfig.ClaimState or nil
  if StateFlowItem and nil ~= ClaimState and StateFlowItem.CurrentState == ClaimState.Standed then
    self.PendingRuntimeEditExit = nil
    self:CompleteRuntimeEditStateEntry()
    return
  end
  if nil == SoftDecorationInstance or PendingExit.ElapsedSeconds >= PendingExit.TimeoutSeconds then
    _SP.Logger.LogWarn(string.format("[HomeDecoration] runtime edit exit cancelled, InstanceID=%s", tostring(PendingExit.InstanceID)))
    self.PendingRuntimeEditExit = nil
  end
end

function s_HD_HD_HomeDecoration:EnterRuntimeEditState()
  if self.bRuntimeEditState or self.PendingRuntimeEditExit ~= nil then
    return true
  end
  if self:BeginPendingRuntimeEditExit() then
    return true
  end
  self.bRuntimeEditState = true
  self.RuntimeEditCharacterSnapshot = self:ClearSceneCharacters()
  self:EnterRuntimeEditStateForSlots()
  self.RuntimeEditStateActorManager:Request()
  _SP.Logger.Log(string.format("[HomeDecoration] s_HD_HD_HomeDecoration=>EnterRuntimeEditState, bPlayerHidden=%s", tostring(self.RuntimeEditCharacterSnapshot.PlayerHidden)))
  return true
end

function s_HD_HD_HomeDecoration:ExitRuntimeEditState()
  self.PendingRuntimeEditExit = nil
  if not self.bRuntimeEditState then
    return true
  end
  self.RuntimeEditStateActorManager:Destroy()
  self:ExitRuntimeEditStateForSlots()
  self:RestoreSceneCharacters(self.RuntimeEditCharacterSnapshot)
  self.bRuntimeEditState = false
  self.RuntimeEditCharacterSnapshot = nil
  _SP.Logger.Log("[HomeDecoration] s_HD_HD_HomeDecoration=>ExitRuntimeEditState")
  return true
end

function s_HD_HD_HomeDecoration:IsRuntimeEditState()
  return self.bRuntimeEditState == true
end

function s_HD_HD_HomeDecoration:ClearSceneCharacters()
  local Snapshot = {PlayerHidden = false}
  if self.RoleManager ~= nil then
    self.RoleManager:HideCurrentCharacter()
    Snapshot.PlayerHidden = true
  end
  return Snapshot
end

function s_HD_HD_HomeDecoration:RestoreSceneCharacters(Snapshot)
  if nil == Snapshot or nil == self.RoleManager then
    return
  end
  if Snapshot.PlayerHidden == true then
    self.RoleManager:ShowCurrentCharacter()
  end
end

function s_HD_HD_HomeDecoration:SetInviteAIDecorationItem(DecorationItemID)
  local HomeDecorationMountType = self.DataManager.DataEnumTypeConfig.HomeDecorationMountType
  local MountType = self.SubModuleConfig:ResolveInviteAIMountType(HomeDecorationMountType)
  if nil == MountType or type(DecorationItemID) ~= "number" or DecorationItemID <= 0 then
    _SP.Logger.LogError(string.format("[HomeDecoration] s_HD_HD_HomeDecoration=>SetInviteAIDecorationItem, invalid MountType=%s, DecorationItemID=%s", tostring(MountType), tostring(DecorationItemID)))
    return false
  end
  if self.LoadState ~= self.SubModuleConfig.LoadState.Ready and self.LoadState ~= self.SubModuleConfig.LoadState.ReadyWithErrors then
    _SP.Logger.LogError(string.format("[HomeDecoration] s_HD_HD_HomeDecoration=>SetInviteAIDecorationItem, system is not ready, MountType=%s, LoadState=%s", tostring(MountType), tostring(self.LoadState)))
    return false
  end
  local Slot
  for _, SlotID in ipairs(self.InviteAISlotIDs) do
    local CandidateSlot = self.SlotInstances[SlotID]
    if nil ~= CandidateSlot and 0 == CandidateSlot:GetCurrentDecorationItemID() and nil == CandidateSlot.PendingSpawnOperation then
      Slot = CandidateSlot
      break
    end
  end
  if nil == Slot then
    _SP.Logger.LogError(string.format("[HomeDecoration] s_HD_HD_HomeDecoration=>SetInviteAIDecorationItem, no idle slot found, MountType=%s, DecorationItemID=%s", tostring(MountType), tostring(DecorationItemID)))
    return false
  end
  return Slot:ReplaceDecorationItem(DecorationItemID) == true
end

function s_HD_HD_HomeDecoration:RemoveInviteAIDecorationItem(DecorationItemID)
  local HomeDecorationMountType = self.DataManager.DataEnumTypeConfig.HomeDecorationMountType
  local MountType = self.SubModuleConfig:ResolveInviteAIMountType(HomeDecorationMountType)
  DecorationItemID = tonumber(DecorationItemID)
  if nil == MountType or MountType <= 0 or nil == DecorationItemID or DecorationItemID <= 0 then
    return false
  end
  if self.LoadState ~= self.SubModuleConfig.LoadState.Ready and self.LoadState ~= self.SubModuleConfig.LoadState.ReadyWithErrors then
    return false
  end
  for _, SlotID in ipairs(self.InviteAISlotIDs) do
    local Slot = self.SlotInstances[SlotID]
    if nil ~= Slot and Slot:GetCurrentDecorationItemID() == DecorationItemID then
      return Slot:RemoveDecorationItem() == true
    end
  end
  return false
end

function s_HD_HD_HomeDecoration:ReplaceDecorationItem(PositionID, DecorationItemID)
  local OperationName = "ReplaceDecorationItem"
  if type(PositionID) ~= "number" or PositionID <= 0 then
    _SP.Logger.LogError(string.format("[HomeDecoration] s_HD_HD_HomeDecoration=>ReplaceDecorationItem, invalid PositionID=%s", tostring(PositionID)))
    return false
  end
  if self.LoadState ~= self.SubModuleConfig.LoadState.Ready and self.LoadState ~= self.SubModuleConfig.LoadState.ReadyWithErrors then
    _SP.Logger.LogError(string.format("[HomeDecoration] s_HD_HD_HomeDecoration=>ReplaceDecorationItem, system is not ready, PositionID=%s, LoadState=%s", tostring(PositionID), tostring(self.LoadState)))
    return false
  end
  local Slot = self.SlotInstances[PositionID]
  if nil == Slot then
    _SP.Logger.LogError(string.format("[HomeDecoration] s_HD_HD_HomeDecoration=>ReplaceDecorationItem, PositionID=%s was not found", tostring(PositionID)))
    return false
  end
  local bAccepted
  if nil == DecorationItemID or type(DecorationItemID) == "number" and DecorationItemID <= 0 then
    bAccepted = Slot:RemoveDecorationItem()
  else
    bAccepted = Slot:ReplaceDecorationItem(DecorationItemID)
  end
  if not bAccepted then
    _SP.Logger.LogError(string.format("[HomeDecoration] s_HD_HD_HomeDecoration=>ReplaceDecorationItem, replacement failed, PositionID=%s, DecorationItemID=%s", tostring(PositionID), tostring(DecorationItemID)))
    return false
  end
  return true
end

function s_HD_HD_HomeDecoration:ReplacePreviewDecorationItem(PositionID, SlotPath, DecorationItemID)
  if type(PositionID) ~= "number" or PositionID <= 0 or type(DecorationItemID) ~= "number" or DecorationItemID <= 0 then
    return false
  end
  if self.LoadState ~= self.SubModuleConfig.LoadState.Ready and self.LoadState ~= self.SubModuleConfig.LoadState.ReadyWithErrors then
    return false
  end
  local TargetSlotID = PositionID
  for _, ContainerSlotID in ipairs(SlotPath or {}) do
    local ChildSlotID
    for _, CandidateSlotID in ipairs(self.ParentToChildSlots[TargetSlotID] or {}) do
      local CandidateSlot = self.SlotInstances[CandidateSlotID]
      local Snapshot = CandidateSlot and CandidateSlot.SlotConfigSnapshot or nil
      if nil ~= Snapshot and tonumber(Snapshot.ContainerSlotID) == tonumber(ContainerSlotID) then
        ChildSlotID = CandidateSlotID
        break
      end
    end
    if nil == ChildSlotID then
      return false
    end
    TargetSlotID = ChildSlotID
  end
  local TargetSlot = self.SlotInstances[TargetSlotID]
  if nil == TargetSlot then
    return false
  end
  
  local function ClearRuntimeAttachmentStates(SlotID)
    self.RuntimeAttachmentStates[SlotID] = nil
    for _, ChildSlotID in ipairs(self.ParentToChildSlots[SlotID] or {}) do
      ClearRuntimeAttachmentStates(ChildSlotID)
    end
  end
  
  local bAccepted = TargetSlot:ReplaceDecorationItem(DecorationItemID) == true
  if bAccepted then
    ClearRuntimeAttachmentStates(TargetSlotID)
    self:UpdateAttachedSlotsForParent(TargetSlotID)
  end
  return bAccepted
end

function s_HD_HD_HomeDecoration:ResolveDependencies()
  local Dependencies = self.TestDependencies or {}
  self.DataManager = Dependencies.DataManager or _SP.DataManager
  self.LoadManager = Dependencies.LoadManager or _SP.LoadManager
  self.WorldProvider = Dependencies.WorldProvider or _SP.GetWorld
  self.TypeConversion = Dependencies.TypeConversion or _SP.TypeConversion
  self.WorldRegionModule = Dependencies.WorldRegionModule
  self.ObjectLoaderSystem = Dependencies.ObjectLoaderSystem
  self.HomeDecorationActorManager = Dependencies.HomeDecorationActorManager
  self.RoleManager = Dependencies.RoleManager
  self.ClaimSystem = Dependencies.ClaimSystem
  if self.WorldRegionModule == nil and nil ~= _SP.ModuleManager then
    self.WorldRegionModule = _SP.ModuleManager:GetSubModule("WorldRegionModule")
  end
  if self.RoleManager == nil and nil ~= _SP.ModuleManager then
    self.RoleManager = _SP.ModuleManager:GetSubModule("RoleManager")
  end
  if self.HomeDecorationActorManager == nil then
    self.HomeDecorationActorManager = UE.USPHomeDecorationActorManager.Get(self.WorldProvider())
  end
  self.ConfigData = Dependencies.ConfigData or lt_HD_HomeDecorationConfigData:New(self.DataManager, self.SubModuleConfig, self.HomeDecorationActorManager)
  if self.ClaimSystem == nil then
    local ClaimModule = self:GetOtherSubModule("ClaimModule")
    self.ClaimSystem = ClaimModule and ClaimModule:GetSubModuleSystem("ClaimSystem") or nil
  end
  if self.ObjectLoaderSystem == nil and nil ~= _SP.ModuleManager then
    local InteractingObjectSubModule = _SP.ModuleManager:GetSubModule("InteractingObjectSubModule")
    self.ObjectLoaderSystem = InteractingObjectSubModule and InteractingObjectSubModule:GetSubModuleSystem("ObjectLoaderSystem") or nil
  end
  self.RuntimeEditStateActorManager = self.RuntimeEditStateActorManager or lt_HD_RuntimeEditStateActor:New()
  self.RuntimeEditStateActorManager:SetDependencies({
    Config = self.SubModuleConfig,
    LoadManager = self.LoadManager,
    WorldProvider = self.WorldProvider,
    TypeConversion = self.TypeConversion,
    IsRuntimeEditState = function()
      return self.bRuntimeEditState == true
    end
  })
  _SP.Logger.LogFormat("[HomeDecoration] s_HD_HD_HomeDecoration=>ResolveDependencies, WorldRegionModule=%s, ObjectLoaderSystem=%s, HomeDecorationActorManager=%s, bTestDependencies=%s", tostring(self.WorldRegionModule ~= nil), tostring(self.ObjectLoaderSystem ~= nil), tostring(self.HomeDecorationActorManager ~= nil), tostring(self.TestDependencies ~= nil))
end

function s_HD_HD_HomeDecoration:InitializeMap(InitializeData)
  local RequestedMapID = InitializeData and tonumber(InitializeData.MapId) or 0
  if self.LoadState ~= self.SubModuleConfig.LoadState.Idle then
    _SP.Logger.LogFormat("[HomeDecoration] s_HD_HD_HomeDecoration=>InitializeMap, ignore duplicate request, RequestedMapID=%s, CurrentMapID=%s, LoadState=%s", tostring(RequestedMapID), tostring(self.CurrentMapID), tostring(self.LoadState))
    return true
  end
  _SP.SystemFunctionController:SetSystemParam("RepeatableDungeon_HouseReturnMapID", 0)
  local PlayerSlotStates = self:NormalizeInitializeSlotStates(InitializeData)
  self.InitializationInviteAIDecorationItemIDs = {}
  for _, DecorationItemID in ipairs(InitializeData and InitializeData.InviteAIDecorationItemIDs or {}) do
    DecorationItemID = tonumber(DecorationItemID)
    if nil ~= DecorationItemID and DecorationItemID > 0 then
      table.insert(self.InitializationInviteAIDecorationItemIDs, DecorationItemID)
    end
  end
  self.CurrentMapID = RequestedMapID
  self.CurrentConfigID = 0
  self.SlotInstances = {}
  self.InviteAISlotIDs = {}
  self.AIButlerSlotID = nil
  self.bBuildingInitialSlots = false
  self.ErrorSummary = {}
  self:CreateDecorationSpawner()
  if nil == self.HomeDecorationActorManager or self.HomeDecorationActorManager:RebuildActorRegistry() ~= true then
    self:AddError({
      MapID = self.CurrentMapID
    })
  end
  self:SetLoadState(self.SubModuleConfig.LoadState.Loading)
  _SP.Logger.LogFormat("[HomeDecoration] s_HD_HD_HomeDecoration=>InitializeMap, begin, MapID=%s, PlayerSlotStateCount=%s", tostring(self.CurrentMapID), tostring(#(PlayerSlotStates or {})))
  if RequestedMapID <= 0 then
    self:AddError({
      MapID = self.CurrentMapID
    })
    self:FinalizeInitialLoad()
    return false
  end
  self.MapTimeSubLevelTOD:SelectForCurrentMap(RequestedMapID)
  local MapConfig = self.ConfigData:GetHomeDecorationMapConfig(RequestedMapID)
  if nil == MapConfig then
    self:AddError({
      MapID = self.CurrentMapID
    })
    self:FinalizeInitialLoad()
    return false
  end
  self.CurrentConfigID = tonumber(MapConfig.ID) or 0
  if nil == self.DataManager:GetTable(self.DataManager.DBConfig.TableType.P_HomeDecorationSlotTable) then
    self.InitializationSlotStateMap = {}
    self:AddError({
      MapID = self.CurrentMapID
    })
    self:FinalizeInitialLoad()
    return false
  end
  _SP.Logger.LogFormat("[HomeDecoration] s_HD_HD_HomeDecoration, map config resolved, MapID=%s, ConfigID=%s, ConfigSlotCount=%s", tostring(RequestedMapID), tostring(self.CurrentConfigID), tostring(#(MapConfig.SlotIDs or {})))
  local PlayerSlotStateMap = self:BuildPlayerSlotStateMap(MapConfig, PlayerSlotStates)
  self.bBuildingInitialSlots = true
  self.bInitialLoadFinalized = false
  for _, SlotID in ipairs(MapConfig.SlotIDs or {}) do
    self:CreateSlotFromConfig(SlotID, PlayerSlotStateMap[SlotID])
  end
  self.bBuildingInitialSlots = false
  table.sort(self.InviteAISlotIDs)
  self:FinalizeInitialLoad()
  return true
end

function s_HD_HD_HomeDecoration:DestroyMapSlots()
  local bHasRuntimeState = self.LoadState ~= self.SubModuleConfig.LoadState.Idle or self.DecorationSpawner ~= nil or nil ~= next(self.SlotInstances)
  if not bHasRuntimeState then
    if nil ~= self.HomeDecorationActorManager then
      self.HomeDecorationActorManager:ReleaseActorRegistry()
    end
    return
  end
  local DestroyedMapID = self.CurrentMapID
  local SlotCount = 0
  for _ in pairs(self.SlotInstances) do
    SlotCount = SlotCount + 1
  end
  _SP.Logger.LogFormat("[HomeDecoration] s_HD_HD_HomeDecoration=>DestroyMapSlots, begin, MapID=%s, SlotCount=%s", tostring(DestroyedMapID), tostring(SlotCount))
  self:SetLoadState(self.SubModuleConfig.LoadState.Destroying)
  for _, Slot in pairs(self.SlotInstances) do
    Slot:Destroy()
  end
  if self.DecorationSpawner ~= nil then
    self.DecorationSpawner:Destroy()
    self.DecorationSpawner = nil
  end
  if nil ~= self.HomeDecorationActorManager then
    self.HomeDecorationActorManager:ReleaseActorRegistry()
  end
  self.SlotInstances = {}
  self.InviteAISlotIDs = {}
  self.AIButlerSlotID = nil
  self.InitializationInviteAIDecorationItemIDs = {}
  self.ParentToChildSlots = {}
  self.ChildSlotPlacementBases = {}
  self.RuntimeAttachmentStates = {}
  self.SlotDependencies = nil
  self.bBuildingInitialSlots = false
  self.bInitialLoadFinalized = false
  self.ErrorSummary = {}
  self.CurrentMapID = 0
  self.CurrentConfigID = 0
  self.InitializationSlotStateMap = nil
  self:SetLoadState(self.SubModuleConfig.LoadState.Idle)
  _SP.Logger.LogFormat("[HomeDecoration] s_HD_HD_HomeDecoration=>DestroyMapSlots, completed, MapID=%s, SlotCount=%s", tostring(DestroyedMapID), tostring(SlotCount))
end

function s_HD_HD_HomeDecoration:CreateDecorationSpawner()
  local Dependencies = {
    LoadManager = self.LoadManager,
    ActorManager = self.HomeDecorationActorManager,
    ObjectLoaderSystem = self.ObjectLoaderSystem
  }
  local InjectedDecorationSpawner = self.TestDependencies and self.TestDependencies.DecorationSpawner or nil
  self.DecorationSpawner = InjectedDecorationSpawner or lt_HD_DecorationSpawner:New(self.SubModuleConfig, Dependencies)
  self.SlotDependencies = {
    ConfigData = self.ConfigData,
    DecorationSpawner = self.DecorationSpawner,
    ClaimSystem = self.ClaimSystem,
    ActorManager = self.HomeDecorationActorManager,
    LoadManager = self.LoadManager,
    TypeConversion = self.TypeConversion,
    ResultOwner = self,
    InitialSpawnResultCallback = self.OnInitialSlotSpawnCompleted,
    CommittedDecorationCallback = self.OnCommittedDecoration,
    IsRuntimeEditState = function(Owner)
      return nil ~= Owner and Owner.bRuntimeEditState == true
    end
  }
end

function s_HD_HD_HomeDecoration:BuildPlayerSlotStateMap(MapConfig, PlayerSlotStates)
  local MapSlotIDs = {}
  for _, SlotID in ipairs(MapConfig.SlotIDs or {}) do
    MapSlotIDs[SlotID] = true
  end
  local PlayerSlotStateMap = {}
  for _, PlayerSlotState in ipairs(PlayerSlotStates or {}) do
    local SlotID = PlayerSlotState and PlayerSlotState.SlotID or 0
    local bValidSlot = self.ConfigData:GetHomeDecorationSlotConfig(SlotID) ~= nil
    if bValidSlot and not MapSlotIDs[SlotID] then
      self:AddError({
        SlotID = SlotID,
        DecorationItemID = PlayerSlotState and PlayerSlotState.DecorationItemID or nil
      })
    elseif bValidSlot then
      PlayerSlotStateMap[SlotID] = PlayerSlotState
    end
  end
  self.InitializationSlotStateMap = PlayerSlotStateMap
  return PlayerSlotStateMap
end

function s_HD_HD_HomeDecoration:CreateSlotFromConfig(SlotID, PlayerSlotState)
  if self.SlotInstances[SlotID] ~= nil then
    self:AddError({SlotID = SlotID})
    return
  end
  local SlotConfig = self.ConfigData:GetHomeDecorationSlotConfig(SlotID)
  if nil == SlotConfig then
    return
  end
  local DecorationItemID = SlotConfig.DefaultDecorationItemID
  if nil ~= PlayerSlotState then
    DecorationItemID = PlayerSlotState.DecorationItemID
  end
  local SlotConfigSnapshot = {
    SlotID = SlotID,
    SizeType = SlotConfig.SizeType,
    MountTypes = SlotConfig.MountType or {},
    Position = SlotConfig.Position,
    Rotation = SlotConfig.Rotation,
    Transform = self.TypeConversion.NewTransform(SlotConfig.Position, SlotConfig.Rotation),
    DefaultDecorationItemID = SlotConfig.DefaultDecorationItemID,
    ParentSlotID = SlotConfig.ParentSlotID or 0,
    ParentSemantic = tonumber(SlotConfig.ParentSemantic) or 0,
    ContainerSlotID = tonumber(SlotConfig.ContainerSlotID) or 0,
    AttachmentItemID = tonumber(SlotConfig.AttachmentItemID) or 0,
    Anchor = {
      X = SlotConfig.AnchorX or 1,
      Y = SlotConfig.AnchorY or 1,
      Z = SlotConfig.AnchorZ or 2
    }
  }
  local Slot = lt_HD_DecorationSlotInstance:New(SlotConfigSnapshot, self.SubModuleConfig, self.SlotDependencies)
  self.SlotInstances[SlotID] = Slot
  local HomeDecorationMountType = self.DataManager.DataEnumTypeConfig.HomeDecorationMountType
  local InviteAIMountType = self.SubModuleConfig:ResolveInviteAIMountType(HomeDecorationMountType)
  local MountTypes = SlotConfigSnapshot.MountTypes
  if nil ~= InviteAIMountType and 1 == #MountTypes and tonumber(MountTypes[1]) == InviteAIMountType then
    table.insert(self.InviteAISlotIDs, SlotID)
  end
  Slot:InitializeDecoration(DecorationItemID)
end

function s_HD_HD_HomeDecoration:RebuildParentChildSlots()
  self.ParentToChildSlots = {}
  for SlotID, Slot in pairs(self.SlotInstances) do
    local ParentSlotID = tonumber((Slot.SlotConfigSnapshot or {}).ParentSlotID) or 0
    if 0 ~= ParentSlotID and self.SlotInstances[ParentSlotID] ~= nil then
      self.ParentToChildSlots[ParentSlotID] = self.ParentToChildSlots[ParentSlotID] or {}
      table.insert(self.ParentToChildSlots[ParentSlotID], SlotID)
    end
  end
  for _, ChildSlotIDs in pairs(self.ParentToChildSlots) do
    table.sort(ChildSlotIDs)
  end
end

function s_HD_HD_HomeDecoration:UpdateAttachedSlots(ParentSlotID)
  if nil ~= ParentSlotID then
    self:UpdateAttachedSlotsForParent(tonumber(ParentSlotID))
    return
  end
  for CurrentParentSlotID in pairs(self.ParentToChildSlots) do
    self:UpdateAttachedSlotsForParent(CurrentParentSlotID)
  end
end

function s_HD_HD_HomeDecoration:UpdateAttachedSlotsForParent(HostSlotID)
  local HostSlot = self.SlotInstances[HostSlotID]
  if nil == HostSlot then
    return
  end
  local HostHandle = HostSlot.CurrentHandle
  local HostActor = HostHandle and HostHandle.ObjectHandle and HostHandle.ObjectHandle:GetInteractingObjectActor() or nil
  for _, ChildSlotID in ipairs(self.ParentToChildSlots[HostSlotID] or {}) do
    local ChildSlot = self.SlotInstances[ChildSlotID]
    local Snapshot = ChildSlot and ChildSlot.SlotConfigSnapshot or {}
    if tonumber(Snapshot.ParentSlotID) == HostSlotID then
      local ParentSemantic = tonumber(Snapshot.ParentSemantic)
      local bHostActorValid = nil ~= HostActor
      local bChildHandleValid = nil ~= ChildSlot.CurrentHandle
      if bHostActorValid and bChildHandleValid and nil ~= ParentSemantic then
        self:PlaceChildSlotFromBase(ChildSlot, HostSlotID, HostActor, ParentSemantic)
      else
        _SP.Logger.LogWarn(string.format("[HomeDecoration] UpdateAttachedSlotsForParent  child slot placement skipped, parent or child not ready, HostSlotID=%s, ChildSlotID=%s, ParentSemantic=%s, HostActorValid=%s, ChildHandleValid=%s", tostring(HostSlotID), tostring(ChildSlotID), tostring(Snapshot.ParentSemantic), tostring(bHostActorValid), tostring(bChildHandleValid)))
      end
      local DecorationItemID = ChildSlot:GetCurrentDecorationItemID() or 0
      local ContainerSlotID = tonumber(Snapshot.ContainerSlotID) or 0
      if ContainerSlotID > 0 then
        local SlotIndex = self.ConfigData and self.ConfigData:ResolveContainerSlotIndex(ContainerSlotID) or nil
        local RuntimeState = (self.RuntimeAttachmentStates[ChildSlotID] or {})[SlotIndex]
        local AttachmentItemID = RuntimeState and RuntimeState.AttachmentItemID or tonumber(Snapshot.AttachmentItemID) or 0
        local BPClassPath = AttachmentItemID > 0 and self.ConfigData and self.ConfigData:ResolveAttachmentActorClassPath(AttachmentItemID) or ""
        self:UpdateAttachmentModelForSlot(ChildSlotID, DecorationItemID, SlotIndex, AttachmentItemID, BPClassPath)
      end
      self:UpdateAttachedSlotsForParent(ChildSlotID)
    end
  end
end

function s_HD_HD_HomeDecoration:PlaceChildSlotFromBase(ChildSlot, HostSlotID, HostActor, Semantic)
  if ChildSlot:GetCurrentSpawnRoute() ~= self.SubModuleConfig.SpawnRoute.Soft then
    return ChildSlot:ApplyParentRuleTransform(HostActor, Semantic) == true
  end
  local ChildSlotID = ChildSlot:GetSlotID()
  local ChildActor = ChildSlot:GetCurrentActor()
  if nil == ChildActor or not ChildActor:IsValid() then
    return false
  end
  local Base = self.ChildSlotPlacementBases[ChildSlotID]
  if nil == Base or Base.Actor ~= ChildActor then
    local HostTransform = HostActor:GetTransform()
    local SpawnTransform = ChildSlot:GetTransform()
    local ActorTransform = ChildActor:GetTransform()
    if nil == Base or nil == Base.AnchorLocal then
      Base = {
        Actor = ChildActor,
        AnchorLocal = SpawnTransform * HostTransform:Inverse(),
        Transform = ActorTransform * HostTransform:Inverse()
      }
    else
      local AnchorWorld = Base.AnchorLocal * HostTransform
      local AnchorOffset = ActorTransform * SpawnTransform:Inverse()
      Base.Actor = ChildActor
      Base.Transform = AnchorOffset * AnchorWorld * HostTransform:Inverse()
      local SpawnLocation = UE.UKismetMathLibrary.BreakTransform(SpawnTransform)
      local ActorLocation = UE.UKismetMathLibrary.BreakTransform(ActorTransform)
      local BaseLocation = UE.UKismetMathLibrary.BreakTransform(Base.Transform)
      _SP.Logger.Log(string.format("[HomeDecoration] s_HD_HD_HomeDecoration=>PlaceChildSlotFromBase  base resolved, HostSlotID=%s, ChildSlotID=%s, DecorationItemID=%s, SpawnLoc=(%.3f,%.3f,%.3f), AnchorOffset=(%.3f,%.3f,%.3f), BaseParentLocal=(%.3f,%.3f,%.3f)", tostring(HostSlotID), tostring(ChildSlotID), tostring(ChildSlot:GetCurrentDecorationItemID()), SpawnLocation.X, SpawnLocation.Y, SpawnLocation.Z, ActorLocation.X - SpawnLocation.X, ActorLocation.Y - SpawnLocation.Y, ActorLocation.Z - SpawnLocation.Z, BaseLocation.X, BaseLocation.Y, BaseLocation.Z))
    end
    self.ChildSlotPlacementBases[ChildSlotID] = Base
  end
  if true ~= UE.USPHomeDecorationFunctionLibrary.PlaceDecorationChildFromBase(ChildActor, HostActor, Semantic, Base.Transform) then
    local FailedLocation = UE.UKismetMathLibrary.BreakTransform(Base.Transform)
    _SP.Logger.LogWarn(string.format("[HomeDecoration] s_HD_HD_HomeDecoration=>PlaceChildSlotFromBase  placement failed, Mode=from_base, HostSlotID=%s, ChildSlotID=%s, ParentSemantic=%s, BaseParentLocal=(%.3f,%.3f,%.3f)", tostring(HostSlotID), tostring(ChildSlotID), tostring(Semantic), FailedLocation.X, FailedLocation.Y, FailedLocation.Z))
    return false
  end
  local WorldLocation, WorldRotation, WorldScale = UE.UKismetMathLibrary.BreakTransform(ChildActor:GetTransform())
  local BaseLocation = UE.UKismetMathLibrary.BreakTransform(Base.Transform)
  _SP.Logger.Log(string.format("[HomeDecoration] s_HD_HD_HomeDecoration=>PlaceChildSlotFromBase  Mode=from_base, HostSlotID=%s, ChildSlotID=%s, DecorationItemID=%s, ParentSemantic=%s, BaseParentLocal=(%.3f,%.3f,%.3f), FinalWorld=(%.3f,%.3f,%.3f)", tostring(HostSlotID), tostring(ChildSlotID), tostring(ChildSlot:GetCurrentDecorationItemID()), tostring(Semantic), BaseLocation.X, BaseLocation.Y, BaseLocation.Z, WorldLocation.X, WorldLocation.Y, WorldLocation.Z))
  ChildSlot.RuntimeTransform = UE.UKismetMathLibrary.MakeTransform(WorldLocation, WorldRotation, WorldScale)
  return true
end

function s_HD_HD_HomeDecoration:SetRuntimeAttachmentContent(SlotID, ContainerSlotID, AttachmentItemID)
  local TargetSlotID = tonumber(SlotID)
  local Slot = nil ~= TargetSlotID and self.SlotInstances[TargetSlotID] or nil
  if nil == Slot or nil == self.ConfigData then
    return false
  end
  if Slot:GetCurrentSpawnRoute() ~= self.SubModuleConfig.SpawnRoute.Soft or nil == Slot.CurrentHandle then
    return true
  end
  local SlotIndex = self.ConfigData:ResolveContainerSlotIndex(tonumber(ContainerSlotID) or 0)
  if nil == SlotIndex then
    _SP.Logger.LogWarn(string.format("[HomeDecoration] s_HD_HD_HomeDecoration=>SetRuntimeAttachmentContent  slot index unavailable, SlotID=%s, ContainerSlotID=%s", tostring(SlotID), tostring(ContainerSlotID)))
    return false
  end
  local AttachmentID = tonumber(AttachmentItemID) or 0
  local BPClassPath = AttachmentID > 0 and self.ConfigData:ResolveAttachmentActorClassPath(AttachmentID) or ""
  local bApplied = self:UpdateAttachmentModelForSlot(TargetSlotID, Slot:GetCurrentDecorationItemID(), SlotIndex, AttachmentID, BPClassPath or "")
  if not bApplied then
    self.RuntimeAttachmentStates[TargetSlotID] = self.RuntimeAttachmentStates[TargetSlotID] or {}
    self.RuntimeAttachmentStates[TargetSlotID][SlotIndex] = {AttachmentItemID = AttachmentID}
    local ChildSlotID = self:ResolveChildSlotIDByContainerSlot(TargetSlotID, ContainerSlotID)
    if nil ~= ChildSlotID then
      self.RuntimeAttachmentStates[ChildSlotID] = self.RuntimeAttachmentStates[ChildSlotID] or {}
      self.RuntimeAttachmentStates[ChildSlotID][SlotIndex] = {AttachmentItemID = AttachmentID}
    end
    _SP.Logger.LogWarn(string.format("[HomeDecoration] s_HD_HD_HomeDecoration=>SetRuntimeAttachmentContent  applied deferred, SlotID=%s, SlotIndex=%s, AttachmentItemID=%s, ChildSlotID=%s", tostring(TargetSlotID), tostring(SlotIndex), tostring(AttachmentID), tostring(ChildSlotID)))
  end
  return true
end

function s_HD_HD_HomeDecoration:ResolveChildSlotIDByContainerSlot(HostSlotID, ContainerSlotID)
  local TargetContainerSlotID = tonumber(ContainerSlotID)
  if nil == TargetContainerSlotID then
    return nil
  end
  local ChildSlotIDs = self.ParentToChildSlots and self.ParentToChildSlots[HostSlotID] or {}
  for _, ChildSlotID in ipairs(ChildSlotIDs) do
    local ChildSlot = self.SlotInstances[ChildSlotID]
    local Snapshot = ChildSlot and ChildSlot.SlotConfigSnapshot or nil
    if nil ~= Snapshot and tonumber(Snapshot.ContainerSlotID) == TargetContainerSlotID then
      return ChildSlotID
    end
  end
  return nil
end

function s_HD_HD_HomeDecoration:UpdateAttachmentModelForSlot(SlotID, DecorationItemID, SlotIndex, AttachmentItemID, BPClassPath)
  local Slot = self.SlotInstances[SlotID]
  if nil == Slot or Slot:GetCurrentSpawnRoute() ~= self.SubModuleConfig.SpawnRoute.Soft then
    return false
  end
  local SoftDecorationInstance = Slot.CurrentHandle
  if nil == SoftDecorationInstance then
    return false
  end
  if SoftDecorationInstance:SetAttachmentModel(SlotID, DecorationItemID, SlotIndex, AttachmentItemID, BPClassPath or "") ~= true then
    return false
  end
  self.RuntimeAttachmentStates[SlotID] = self.RuntimeAttachmentStates[SlotID] or {}
  self.RuntimeAttachmentStates[SlotID][SlotIndex] = {AttachmentItemID = AttachmentItemID}
  return true
end

function s_HD_HD_HomeDecoration:SetSlotActorVisibility(SlotID, bVisible)
  if type(SlotID) ~= "number" or SlotID <= 0 or type(bVisible) ~= "boolean" then
    return false
  end
  local Slot = self.SlotInstances[SlotID]
  if nil == Slot then
    return false
  end
  return Slot:SetVisibility(bVisible) == true
end

function s_HD_HD_HomeDecoration:SetSlotActorOutline(SlotID, bEnable)
  if type(SlotID) ~= "number" or SlotID <= 0 or type(bEnable) ~= "boolean" then
    return false
  end
  local Slot = self.SlotInstances[SlotID]
  if nil == Slot then
    _SP.Logger.LogError(string.format("[HomeDecoration] s_HD_HD_HomeDecoration=>SetSlotActorOutline  slot not found, SlotID=%s", tostring(SlotID)))
    return false
  end
  local bAccepted = Slot:SetOutline(bEnable) == true
  if not bAccepted then
    _SP.Logger.LogWarn(string.format("[HomeDecoration] s_HD_HD_HomeDecoration=>SetSlotActorOutline  request rejected, SlotID=%s, bEnable=%s", tostring(SlotID), tostring(bEnable)))
  end
  return bAccepted
end

function s_HD_HD_HomeDecoration:PlayGScenario(SlotID, DecorationItemID, ScenarioID, SkinID, bHideSlotActor)
  if self.GScenarioDispatcher == nil then
    return nil
  end
  return self.GScenarioDispatcher:PlayGScenario(SlotID, DecorationItemID, ScenarioID, SkinID, bHideSlotActor)
end

function s_HD_HD_HomeDecoration:OnCommittedDecoration(Slot)
  if nil == Slot or self.SlotInstances[Slot:GetSlotID()] ~= Slot then
    return false
  end
  if nil == self.ParentToChildSlots or nil == next(self.ParentToChildSlots) then
    self:RebuildParentChildSlots()
  end
  local SlotID = Slot:GetSlotID()
  local ParentSlotID = tonumber(Slot.SlotConfigSnapshot and Slot.SlotConfigSnapshot.ParentSlotID) or 0
  if 0 ~= ParentSlotID and nil ~= self.SlotInstances[ParentSlotID] then
    self:UpdateAttachedSlotsForParent(ParentSlotID)
  end
  for SlotIndex, State in pairs(self.RuntimeAttachmentStates[SlotID] or {}) do
    local AttachmentItemID = State.AttachmentItemID
    local BPClassPath = AttachmentItemID > 0 and self.ConfigData:ResolveAttachmentActorClassPath(AttachmentItemID) or ""
    self:UpdateAttachmentModelForSlot(SlotID, Slot:GetCurrentDecorationItemID(), SlotIndex, AttachmentItemID, BPClassPath or "")
  end
  self:UpdateAttachedSlotsForParent(SlotID)
  return true
end

function s_HD_HD_HomeDecoration:OnInitialSlotSpawnCompleted(Slot, DecorationItemID, SourceConfigID, bSuccess)
  if nil == Slot or self.SlotInstances[Slot:GetSlotID()] ~= Slot then
    return
  end
  if not bSuccess then
    self:AddError({
      SlotID = Slot:GetSlotID(),
      DecorationItemID = DecorationItemID,
      SourceConfigID = SourceConfigID
    })
  end
  if self.bInitialLoadFinalized then
    local SlotID = Slot:GetSlotID()
    _SP.Logger.Log(string.format("[HomeDecoration] s_HD_HD_HomeDecoration=>OnInitialSlotSpawnCompleted  late slot ready, SlotID=%s, DecorationItemID=%s, Success=%s", tostring(SlotID), tostring(DecorationItemID), tostring(bSuccess)))
    if nil == self.ParentToChildSlots or nil == next(self.ParentToChildSlots) then
      self:RebuildParentChildSlots()
    end
    self:UpdateAttachedSlotsForParent(SlotID)
    local PlayerSlotState = self.InitializationSlotStateMap and self.InitializationSlotStateMap[SlotID]
    if nil ~= PlayerSlotState then
      for _, AttachmentState in ipairs(PlayerSlotState.Attachments or {}) do
        local ContainerSlotID = tonumber(AttachmentState.ContainerSlotId)
        local AttachmentItemID = tonumber(AttachmentState.AttachmentItemId) or 0
        local SlotIndex = self.ConfigData:ResolveContainerSlotIndex(ContainerSlotID)
        local BPClassPath = AttachmentItemID > 0 and self.ConfigData:ResolveAttachmentActorClassPath(AttachmentItemID) or ""
        if nil ~= Slot.CurrentHandle and Slot:GetCurrentSpawnRoute() == self.SubModuleConfig.SpawnRoute.Soft then
          if not self:UpdateAttachmentModelForSlot(SlotID, Slot:GetCurrentDecorationItemID(), SlotIndex or 0, AttachmentItemID, BPClassPath or "") then
            self:AddError({
              SlotID = SlotID,
              DecorationItemID = PlayerSlotState.DecorationItemID,
              SourceConfigID = AttachmentItemID
            })
          end
        else
          self:AddError({
            SlotID = SlotID,
            DecorationItemID = PlayerSlotState.DecorationItemID,
            SourceConfigID = AttachmentItemID
          })
        end
      end
    end
    return
  end
  self:FinalizeInitialLoad()
end

function s_HD_HD_HomeDecoration:ApplyInitializeAttachments()
  for SlotID, PlayerSlotState in pairs(self.InitializationSlotStateMap or {}) do
    local Slot = self.SlotInstances[SlotID]
    if nil ~= Slot and Slot:IsInitialDecorationPending() then
    else
      for _, AttachmentState in ipairs(PlayerSlotState.Attachments or {}) do
        local SoftDecorationInstance = Slot and Slot.CurrentHandle
        local ContainerSlotID = tonumber(AttachmentState.ContainerSlotId)
        local AttachmentItemID = tonumber(AttachmentState.AttachmentItemId) or 0
        local SlotIndex = self.ConfigData:ResolveContainerSlotIndex(ContainerSlotID)
        local BPClassPath = AttachmentItemID > 0 and self.ConfigData:ResolveAttachmentActorClassPath(AttachmentItemID) or ""
        if nil ~= SoftDecorationInstance and Slot:GetCurrentSpawnRoute() == self.SubModuleConfig.SpawnRoute.Soft then
          if not self:UpdateAttachmentModelForSlot(SlotID, Slot:GetCurrentDecorationItemID(), SlotIndex or 0, AttachmentItemID, BPClassPath or "") then
            self:AddError({
              SlotID = SlotID,
              DecorationItemID = PlayerSlotState.DecorationItemID,
              SourceConfigID = AttachmentItemID
            })
          end
        else
          self:AddError({
            SlotID = SlotID,
            DecorationItemID = PlayerSlotState.DecorationItemID,
            SourceConfigID = AttachmentItemID
          })
        end
      end
    end
  end
end

function s_HD_HD_HomeDecoration:FinalizeInitialLoad(bForce)
  if self.bBuildingInitialSlots or self.bInitialLoadFinalized then
    return
  end
  if true ~= bForce then
    for _, Slot in pairs(self.SlotInstances) do
      if Slot:IsInitialDecorationPending() then
        return
      end
    end
  end
  self.bInitialLoadFinalized = true
  self:RebuildParentChildSlots()
  self:UpdateAttachedSlots()
  self:ApplyInitializeAttachments()
  table.sort(self.ErrorSummary, function(A, B)
    return (A.SlotID or 0) < (B.SlotID or 0)
  end)
  self:SetLoadState(#self.ErrorSummary > 0 and self.SubModuleConfig.LoadState.ReadyWithErrors or self.SubModuleConfig.LoadState.Ready)
  for _, DecorationItemID in ipairs(self.InitializationInviteAIDecorationItemIDs) do
    self:SetInviteAIDecorationItem(DecorationItemID)
  end
  self.InitializationInviteAIDecorationItemIDs = {}
  self:FinishInitialLoadWaiting()
end

function s_HD_HD_HomeDecoration:FinishInitialLoadWaiting()
  self.InitialLoadElapsedSeconds = nil
  if nil == self.InitialLoadWaitingHandle then
    return
  end
  local WaitingHandle = self.InitialLoadWaitingHandle
  self.InitialLoadWaitingHandle = nil
  WaitingHandle:OnWaitingOver()
end

function s_HD_HD_HomeDecoration:SetLoadState(NewState)
  if self.LoadState == NewState then
    return
  end
  local OldState = self.LoadState
  self.LoadState = NewState
  _SP.Logger.LogFormat("[HomeDecoration] s_HD_HD_HomeDecoration=>SetLoadState, OldState=%s, NewState=%s, MapID=%s, ErrorCount=%s", tostring(OldState), tostring(NewState), tostring(self.CurrentMapID), tostring(#self.ErrorSummary))
  self.OnLoadStateChanged:Broadcast(NewState, self.ErrorSummary)
end

function s_HD_HD_HomeDecoration:AddError(Context)
  Context = Context or {}
  local ErrorItem = {
    MapID = Context.MapID or self.CurrentMapID,
    ConfigID = Context.ConfigID or self.CurrentConfigID,
    SlotID = Context.SlotID or 0,
    DecorationItemID = Context.DecorationItemID,
    SourceConfigID = Context.SourceConfigID
  }
  table.insert(self.ErrorSummary, ErrorItem)
  _SP.Logger.LogError(string.format("[HomeDecoration] s_HD_HD_HomeDecoration=>AddError, MapID=%s, SlotID=%s, DecorationItemID=%s, SourceConfigID=%s", tostring(ErrorItem.MapID), tostring(ErrorItem.SlotID), tostring(ErrorItem.DecorationItemID), tostring(ErrorItem.SourceConfigID)))
end

return s_HD_HD_HomeDecoration
