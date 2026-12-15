local s_BW_Elevator_Manager = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local RESET_MIDDLE_KEY = "Elevator_ResetMiddle"
local RESET_BOTTOM_KEY = "Elevator_ResetBottom"
local RESET_TOP_KEY = "Elevator_ResetTop"
local DefaultElevatorConfig = "/Game/LogicRes/DevelopGame/Elevator/DA_ElevatorGlobalConfig.DA_ElevatorGlobalConfig"

function s_BW_Elevator_Manager:OnConstruct(WaitingList)
  self.CabinInteractionRecords = {}
  self.CabinInteractionTokens = {}
  self.FloorCallInteractionRecords = {}
  self.FloorCallInteractionTokens = {}
  self.bAcceptInteractionEvents = false
  self.bAssetsPrepared = false
  self.bSystemPrepared = false
  self.ElevatorAssetsPreparedID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnElevatorAssetsPrepared, self, self.OnElevatorAssetsPrepared)
  self.ElevatorSystemPreparedID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnElevatorSystemPrepared, self, self.OnElevatorSystemPrepared)
  self.ElevatorActorStateChangedID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnElevatorActorStateChanged, self, self.OnElevatorActorStateChanged)
  self.ElevatorMoveFinishedID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnElevatorMoveFinished, self, self.OnElevatorMoveFinished)
  if WaitingList then
    self.WaitingListHandle = WaitingList:RegisterWaitingList("Elevator_Manager")
  end
  self.ElevatorSystem = self:GetElevatorSystem()
  if not self.ElevatorSystem then
    _SP.Logger.LogError("[Elevator] construct failed: ElevatorSystem is invalid")
    return
  end
  local ConfigPath = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_ElevatorSystemConfig, "ElevatorConfigDAPath")
  if not ConfigPath or "" == ConfigPath then
    ConfigPath = DefaultElevatorConfig
  end
  self.ElevatorSystem:SetConfigPath(ConfigPath)
  self.ElevatorSystem:PrepareSystemAssets()
end

function s_BW_Elevator_Manager:OnInitialize(WaitingList)
  if WaitingList then
    self.InitializeWaitingListHandle = WaitingList:RegisterWaitingList("Elevator_ManagerInitialize")
  end
  if not self.ElevatorSystem then
    _SP.Logger.LogError("[Elevator] initialize failed: ElevatorSystem is invalid")
    return
  end
  self.ElevatorSystem:InitializeSystem()
  self.ElevatorSystem:OnSystemPostInitialize()
  self.ElevatorSystem:EnableSystem()
  self.InstanceSystem = self.ParentSubModule.MainModule:GetSubModule("InstanceSystemModule")
  if self.InstanceSystem then
    self.SystemNameIndex = UE.ESPLESystemType.ElevatorEditMode
    self.InstanceStateChangedEventID = self.InstanceSystem:RegisterOnInstanceStateChangeEvent(self.SystemNameIndex, self, self.OnInstanceStateChanged)
  else
    _SP.Logger.LogWarn("[Elevator] InstanceSystemModule is nil, streaming events will not be handled")
  end
  self.SystemStateObserver = self:GetOtherSubModule("SystemStateObserver")
  if self.SystemStateObserver then
    local FunctionalType = _SP.DataManager.DataEnumTypeConfig.GameFunctionalType.Elevator
    self.ElevatorEnableHandle = self.SystemStateObserver:RegisterOnFunctionalStateChanged(FunctionalType, self, self.OnElevatorStateChanged)
    self:OnElevatorStateChanged(self.SystemStateObserver:IsGameFunctionDisabled(FunctionalType))
  end
  self:GMAddDebugPanel()
end

function s_BW_Elevator_Manager:OnActive()
  self.bAcceptInteractionEvents = true
  if self.ElevatorSystem then
    self.ElevatorSystem:ActivateSystem()
  end
end

function s_BW_Elevator_Manager:OnClear(WaitingList)
  self.bAcceptInteractionEvents = false
  self:DestroyAllFloorCallInteractionRecords()
  self:DestroyAllCabinInteractionRecords()
  if self.ElevatorSystem then
    self.ElevatorSystem:DisableSystem()
  end
end

function s_BW_Elevator_Manager:OnUnInitialize()
  self.bAcceptInteractionEvents = false
  if self.SystemStateObserver and self.ElevatorEnableHandle then
    self.SystemStateObserver:UnRegisterOnFunctionalStateChanged(self.ElevatorEnableHandle)
    self.ElevatorEnableHandle = nil
  end
  self.SystemStateObserver = nil
  self:DestroyAllFloorCallInteractionRecords()
  self:DestroyAllCabinInteractionRecords()
  if self.ElevatorAssetsPreparedID then
    _SP.CppEventCenter:UnRegisterCppEvent(self.ElevatorAssetsPreparedID)
    self.ElevatorAssetsPreparedID = nil
  end
  if self.ElevatorSystemPreparedID then
    _SP.CppEventCenter:UnRegisterCppEvent(self.ElevatorSystemPreparedID)
    self.ElevatorSystemPreparedID = nil
  end
  if self.ElevatorActorStateChangedID then
    _SP.CppEventCenter:UnRegisterCppEvent(self.ElevatorActorStateChangedID)
    self.ElevatorActorStateChangedID = nil
  end
  if self.ElevatorMoveFinishedID then
    _SP.CppEventCenter:UnRegisterCppEvent(self.ElevatorMoveFinishedID)
    self.ElevatorMoveFinishedID = nil
  end
  if self.InstanceSystem and self.InstanceStateChangedEventID then
    self.InstanceSystem:UnRegisterOnInstanceStateChangeEvent(self.SystemNameIndex, self.InstanceStateChangedEventID)
    self.InstanceStateChangedEventID = nil
  end
  if self.ElevatorSystem then
    self.ElevatorSystem:DeactivateSystem()
  end
  self.ElevatorSystem = nil
  self.InstanceSystem = nil
  self.SystemNameIndex = nil
end

function s_BW_Elevator_Manager:OnElevatorStateChanged(bDisable)
  self:SetSystemEnabled(not bDisable)
end

function s_BW_Elevator_Manager:SetSystemEnabled(bEnabled)
  if not self.ElevatorSystem then
    return
  end
  self.ElevatorSystem:SetSystemEnaled(bEnabled)
  for _, Record in pairs(self.CabinInteractionRecords) do
    self:UpdateInteractionActorSystemState(Record.ObjectHandle)
  end
  for _, Records in pairs(self.FloorCallInteractionRecords) do
    for _, Record in pairs(Records) do
      self:UpdateInteractionActorSystemState(Record.ObjectHandle)
    end
  end
  _SP.Logger.LogFormat("[Elevator] System enabled: %s", tostring(self.ElevatorSystem:IsSystemEnabled()))
end

function s_BW_Elevator_Manager:UpdateInteractionActorSystemState(ObjectHandle)
  if not self.ElevatorSystem or not ObjectHandle then
    return
  end
  local Actor = ObjectHandle:GetInteractingObjectActor()
  if UE.UKismetSystemLibrary.IsValid(Actor) then
    local bEnabled = self.ElevatorSystem:IsSystemEnabled()
    Actor:SetActorHiddenInGame(not bEnabled)
    Actor:SetActorEnableCollision(bEnabled)
  end
end

function s_BW_Elevator_Manager:OnInstanceStateChanged(InstanceState, SystemNameIndex, InstanceIDs)
  if SystemNameIndex ~= self.SystemNameIndex or not self.ElevatorSystem then
    return
  end
  if not InstanceIDs then
    return
  end
  if InstanceState == UE.ESPLEInstancesState.Active then
    for _, ElevatorID in pairs(InstanceIDs) do
      self.ElevatorSystem:CreateElevatorFromLua(ElevatorID)
    end
  elseif InstanceState == UE.ESPLEInstancesState.Deactive or InstanceState == UE.ESPLEInstancesState.Unload then
    for _, ElevatorID in pairs(InstanceIDs) do
      self.ElevatorSystem:DestroyElevatorFromLua(ElevatorID)
    end
  end
end

function s_BW_Elevator_Manager:GetElevatorSystem()
  local GameSystemManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance)
  if not GameSystemManager then
    _SP.Logger.LogWarn("[Elevator] GameSystemManager is nil")
    return nil
  end
  local ElevatorSystem = GameSystemManager:GetGameSystem(UE.USPElevatorSystem.StaticClass())
  if nil == ElevatorSystem then
    _SP.Logger.LogWarn("[Elevator] SPElevatorSystem is nil")
  end
  return ElevatorSystem
end

function s_BW_Elevator_Manager:CheckPlayerInElevator()
  return self.ElevatorSystem ~= nil and self.ElevatorSystem:CheckPlayerInElevator() == true
end

function s_BW_Elevator_Manager:OnElevatorAssetsPrepared()
  self.bAssetsPrepared = true
  if self.WaitingListHandle then
    self.WaitingListHandle:OnWaitingOver()
    self.WaitingListHandle = nil
  end
end

function s_BW_Elevator_Manager:OnElevatorSystemPrepared()
  self.bSystemPrepared = true
  if self.InitializeWaitingListHandle then
    self.InitializeWaitingListHandle:OnWaitingOver()
    self.InitializeWaitingListHandle = nil
  end
end

function s_BW_Elevator_Manager:OnElevatorActorStateChanged(EncodedState)
  local State = EncodedState % 10
  local ElevatorID = math.floor(EncodedState / 10)
  if 1 == State then
    if not self.bAcceptInteractionEvents or not self.ElevatorSystem then
      return
    end
    if self.ElevatorSystem:IsElevatorCabinInteractionEnabled(ElevatorID) then
      self:CreateCabinInteractionRecord(ElevatorID)
    end
    local bUseExtent = self.ElevatorSystem:IsElevatorUsingExtent(ElevatorID)
    local FloorCount = self.ElevatorSystem:GetElevatorFloorCount(ElevatorID)
    if not bUseExtent then
      for SortedIndex = 0, FloorCount - 1 do
        local FloorID = self.ElevatorSystem:GetElevatorFloorIDByIndex(ElevatorID, SortedIndex)
        self:CreateFloorCallInteractionRecord(ElevatorID, FloorID)
      end
    end
  elseif 2 == State then
    self:DestroyAllFloorCallInteractionRecords(ElevatorID)
    self:DestroyCabinInteractionRecord(ElevatorID)
  end
end

function s_BW_Elevator_Manager:OnElevatorMoveFinished(ElevatorID)
  self:UpdateCabinInteractionState(ElevatorID)
end

function s_BW_Elevator_Manager:CreateCabinInteractionRecord(ElevatorID)
  if not self.bAcceptInteractionEvents then
    _SP.Logger.LogWarn("[Elevator] interaction create ignored: events are not accepted, ElevatorID=%s", tostring(ElevatorID))
    return
  end
  if not self.ElevatorSystem then
    _SP.Logger.LogError("[Elevator] interaction create failed: ElevatorSystem is nil, ElevatorID=%s", tostring(ElevatorID))
    return
  end
  if not self.ElevatorSystem:IsElevatorCabinInteractionEnabled(ElevatorID) then
    _SP.Logger.LogWarn("[Elevator] interaction create ignored: manual interaction is disabled, ElevatorID=%s TemplateID=%s", tostring(ElevatorID), tostring(self.ElevatorSystem:GetElevatorCabinInteractionID(ElevatorID)))
    return
  end
  local ExistingRecord = self.CabinInteractionRecords[ElevatorID]
  if ExistingRecord and (ExistingRecord.LoadingHandle or ExistingRecord.ObjectHandle) then
    _SP.Logger.LogWarn("[Elevator] interaction create ignored: record already exists, ElevatorID=%s Loading=%s Created=%s", tostring(ElevatorID), tostring(ExistingRecord.LoadingHandle ~= nil), tostring(ExistingRecord.ObjectHandle ~= nil))
    return
  end
  local InteractingSubModule = self.ParentSubModule.MainModule:GetSubModule("InteractingObjectSubModule")
  if not InteractingSubModule then
    _SP.Logger.LogError("[Elevator] interaction create failed: InteractingObjectSubModule is nil, ElevatorID=%s", tostring(ElevatorID))
    return
  end
  local TemplateID = self.ElevatorSystem:GetElevatorCabinInteractionID(ElevatorID)
  local LoadingHandle = InteractingSubModule:StartLoadTargetInteractingObject(TemplateID, "BW_Elevator")
  if not LoadingHandle then
    _SP.Logger.LogError("[Elevator] failed to start loading interacting object: ElevatorID=%s TemplateID=%s", tostring(ElevatorID), tostring(TemplateID))
    return
  end
  local Token = self:NextCabinInteractionToken(ElevatorID)
  local Record = {
    LoadingHandle = LoadingHandle,
    ObjectHandle = nil,
    RequestToken = Token
  }
  self.CabinInteractionRecords[ElevatorID] = Record
  LoadingHandle.OnLoadingOver:Bind(self, self.OnCabinInteractionLoadingOver, ElevatorID, Token, LoadingHandle)
  LoadingHandle.OnLoadingFailed:Bind(self, self.OnCabinInteractionLoadingFailed, ElevatorID, Token, LoadingHandle)
end

function s_BW_Elevator_Manager:OnCabinInteractionLoadingOver(TemplateID, ElevatorID, Token, ExpectedLoadingHandle)
  local Record = self.CabinInteractionRecords[ElevatorID]
  local bRequestValid = self:IsCabinInteractionRequestValid(ElevatorID, Token, Record)
  local bHandleMatched = Record and Record.LoadingHandle == ExpectedLoadingHandle
  local bRequestOwned = Record and Record.RequestToken == Token and bHandleMatched
  if not bRequestValid or not bHandleMatched then
    _SP.Logger.LogWarn("[Elevator] loaded interacting object ignored: request is stale, ElevatorID=%s Token=%s", tostring(ElevatorID), tostring(Token))
    if bRequestOwned then
      self:DestroyCabinInteractionRecord(ElevatorID)
    elseif ExpectedLoadingHandle then
      ExpectedLoadingHandle:OnUnInitialize()
    end
    return
  end
  ExpectedLoadingHandle.OnLoadingOver:UnBind()
  ExpectedLoadingHandle.OnLoadingFailed:UnBind()
  local DesiredState = self:GetDesiredInteractionState(ElevatorID)
  local ObjectHandle = ExpectedLoadingHandle:CreateLoadedInteractingObject(self.ElevatorSystem:GetElevatorInteractionTransform(ElevatorID), DesiredState, false)
  if not ObjectHandle then
    _SP.Logger.LogError("[Elevator] CreateLoadedInteractingObject failed: ElevatorID=%s TemplateID=%s DesiredState=%s", tostring(ElevatorID), tostring(TemplateID), tostring(DesiredState))
    self:DestroyCabinInteractionRecord(ElevatorID)
    return
  end
  Record.ObjectHandle = ObjectHandle
  ObjectHandle.Delegate_OnInteractingCreateOver:Bind(self, self.OnCabinInteractingObjectCreated, ElevatorID, Token, ObjectHandle)
end

function s_BW_Elevator_Manager:OnCabinInteractionLoadingFailed(TemplateID, ElevatorID, Token, ExpectedLoadingHandle)
  local Record = self.CabinInteractionRecords[ElevatorID]
  _SP.Logger.LogError("[Elevator] interacting object loading failed: ElevatorID=%s TemplateID=%s Token=%s HasRecord=%s HandleMatched=%s", tostring(ElevatorID), tostring(TemplateID), tostring(Token), tostring(nil ~= Record), tostring(Record and Record.LoadingHandle == ExpectedLoadingHandle))
  if Record and Record.RequestToken == Token and Record.LoadingHandle == ExpectedLoadingHandle then
    self:DestroyCabinInteractionRecord(ElevatorID)
  elseif ExpectedLoadingHandle then
    ExpectedLoadingHandle:OnUnInitialize()
  end
end

function s_BW_Elevator_Manager:OnCabinInteractingObjectCreated(InstanceID, ElevatorID, Token, ExpectedObjectHandle)
  local Record = self.CabinInteractionRecords[ElevatorID]
  local bRequestValid = self:IsCabinInteractionRequestValid(ElevatorID, Token, Record)
  local bHandleMatched = Record and Record.ObjectHandle == ExpectedObjectHandle
  if not bRequestValid or not bHandleMatched then
    _SP.Logger.LogWarn("[Elevator] created interacting object rejected: request is stale, ElevatorID=%s InstanceID=%s", tostring(ElevatorID), tostring(InstanceID))
    ExpectedObjectHandle:DestroyInteractingObject()
    return
  end
  ExpectedObjectHandle.Delegate_OnInteractingCreateOver:UnBind()
  ExpectedObjectHandle.Delegate_OnInteractingStateChange:Bind(self, self.OnCabinInteractingObjectStateChanged, ElevatorID, Token, ExpectedObjectHandle)
  local InteractionActor = ExpectedObjectHandle:GetInteractingObjectActor()
  if InteractionActor then
    self.ElevatorSystem:BindElevatorInteractionActor(ElevatorID, InteractionActor)
  else
    _SP.Logger.LogError("[Elevator] interacting object created without actor: ElevatorID=%s InstanceID=%s", tostring(ElevatorID), tostring(InstanceID))
  end
  ExpectedObjectHandle:SetInteractingObjectActive()
  self:SyncCabinInteractionState(ElevatorID)
  self:UpdateInteractionActorSystemState(ExpectedObjectHandle)
end

function s_BW_Elevator_Manager:OnCabinInteractingObjectStateChanged(InstanceID, LastState, CurrentState, ElevatorID, Token, ExpectedObjectHandle)
  local Record = self.CabinInteractionRecords[ElevatorID]
  if not self:IsCabinInteractionRequestValid(ElevatorID, Token, Record) or Record.ObjectHandle ~= ExpectedObjectHandle then
    return
  end
  local OperationType
  if 10 == CurrentState then
    OperationType = UE.EElevatorOperationType.MoveUp
  elseif 11 == CurrentState then
    OperationType = UE.EElevatorOperationType.MoveDown
  end
  if OperationType and not self.ElevatorSystem:RequestElevatorOperation(ElevatorID, OperationType) then
    self:ResetCabinInteractionState(ElevatorID)
  end
end

function s_BW_Elevator_Manager:IsCabinInteractionRequestValid(ElevatorID, Token, Record)
  return self.bAcceptInteractionEvents and self.ElevatorSystem and Record and Record.RequestToken == Token and self.ElevatorSystem:IsElevatorCabinInteractionEnabled(ElevatorID) and self.ElevatorSystem:FindElevatorActor(ElevatorID) ~= nil
end

function s_BW_Elevator_Manager:GetDesiredInteractionState(ElevatorID)
  local Direction = self.ElevatorSystem:GetElevatorMovementDirection(ElevatorID)
  if Direction > 0 then
    return 10
  elseif Direction < 0 then
    return 11
  end
  local FloorIndex = self.ElevatorSystem:GetElevatorCurrentFloorIndex(ElevatorID)
  local FloorCount = self.ElevatorSystem:GetElevatorFloorCount(ElevatorID)
  if 0 == FloorIndex then
    return 1
  elseif FloorCount > 0 and FloorIndex == FloorCount - 1 then
    return 2
  end
  return 0
end

function s_BW_Elevator_Manager:SyncCabinInteractionState(ElevatorID)
  if 0 == self.ElevatorSystem:GetElevatorMovementDirection(ElevatorID) then
    self:UpdateCabinInteractionState(ElevatorID)
  end
end

function s_BW_Elevator_Manager:UpdateCabinInteractionState(ElevatorID)
  local Record = self.CabinInteractionRecords[ElevatorID]
  if not (Record and Record.ObjectHandle) or not self.ElevatorSystem then
    return
  end
  local CurrentState = Record.ObjectHandle:GetCurrentInteractingObjectState()
  local FloorIndex = self.ElevatorSystem:GetElevatorCurrentFloorIndex(ElevatorID)
  local FloorCount = self.ElevatorSystem:GetElevatorFloorCount(ElevatorID)
  if nil == CurrentState or FloorIndex < 0 or FloorCount <= 0 then
    return
  end
  local TargetState = 0
  if 0 == FloorIndex then
    TargetState = 1
  elseif FloorIndex == FloorCount - 1 then
    TargetState = 2
  end
  if CurrentState == TargetState then
    return
  end
  local LogicEventKey = RESET_MIDDLE_KEY
  if 1 == TargetState then
    LogicEventKey = RESET_BOTTOM_KEY
  elseif 2 == TargetState then
    LogicEventKey = RESET_TOP_KEY
  end
  Record.ObjectHandle:SendLogicEvent(LogicEventKey)
end

function s_BW_Elevator_Manager:ResetCabinInteractionState(ElevatorID)
  self:UpdateCabinInteractionState(ElevatorID)
end

function s_BW_Elevator_Manager:NextCabinInteractionToken(ElevatorID)
  local Token = (self.CabinInteractionTokens[ElevatorID] or 0) + 1
  self.CabinInteractionTokens[ElevatorID] = Token
  return Token
end

function s_BW_Elevator_Manager:DestroyCabinInteractionRecord(ElevatorID)
  local Record = self.CabinInteractionRecords[ElevatorID]
  self:NextCabinInteractionToken(ElevatorID)
  self.CabinInteractionRecords[ElevatorID] = nil
  if not Record then
    return
  end
  if self.ElevatorSystem then
    self.ElevatorSystem:ClearElevatorInteractionActor(ElevatorID)
  end
  if Record.ObjectHandle then
    Record.ObjectHandle.Delegate_OnInteractingCreateOver:UnBind()
    Record.ObjectHandle.Delegate_OnInteractingStateChange:UnBind()
    Record.ObjectHandle:DestroyInteractingObject()
    Record.ObjectHandle = nil
  end
  if Record.LoadingHandle then
    Record.LoadingHandle:OnUnInitialize()
    Record.LoadingHandle = nil
  end
end

function s_BW_Elevator_Manager:DestroyAllCabinInteractionRecords()
  local ElevatorIDs = {}
  for ElevatorID in pairs(self.CabinInteractionRecords) do
    ElevatorIDs[#ElevatorIDs + 1] = ElevatorID
  end
  for _, ElevatorID in ipairs(ElevatorIDs) do
    self:DestroyCabinInteractionRecord(ElevatorID)
  end
end

function s_BW_Elevator_Manager:CreateFloorCallInteractionRecord(ElevatorID, FloorID)
  if not self.bAcceptInteractionEvents then
    _SP.Logger.LogWarn("[Elevator][FloorCall] create ignored: events are not accepted, ElevatorID=%s FloorID=%s", tostring(ElevatorID), tostring(FloorID))
    return
  end
  if not self.ElevatorSystem then
    _SP.Logger.LogError("[Elevator][FloorCall] create failed: ElevatorSystem is nil, ElevatorID=%s FloorID=%s", tostring(ElevatorID), tostring(FloorID))
    return
  end
  local TemplateID = self.ElevatorSystem:GetElevatorFloorCallInteractionID(ElevatorID, FloorID)
  if not TemplateID or TemplateID <= 0 then
    _SP.Logger.LogWarn("[Elevator][FloorCall] invalid template: ElevatorID=%s FloorID=%s TemplateID=%s", tostring(ElevatorID), tostring(FloorID), tostring(TemplateID))
    return
  end
  local Records = self.FloorCallInteractionRecords[ElevatorID] or {}
  self.FloorCallInteractionRecords[ElevatorID] = Records
  if Records[FloorID] then
    _SP.Logger.LogWarn("[Elevator][FloorCall] create ignored: record already exists, ElevatorID=%s FloorID=%s", tostring(ElevatorID), tostring(FloorID))
    return
  end
  local InteractingSubModule = self.ParentSubModule.MainModule:GetSubModule("InteractingObjectSubModule")
  if not InteractingSubModule then
    _SP.Logger.LogError("[Elevator][FloorCall] create failed: InteractingObjectSubModule is nil, ElevatorID=%s FloorID=%s", tostring(ElevatorID), tostring(FloorID))
    return
  end
  local LoadingHandle = InteractingSubModule:StartLoadTargetInteractingObject(TemplateID, "BW_ElevatorFloorCall")
  if not LoadingHandle then
    _SP.Logger.LogError("[Elevator][FloorCall] loading start failed: ElevatorID=%s FloorID=%s TemplateID=%s", tostring(ElevatorID), tostring(FloorID), tostring(TemplateID))
    return
  end
  local Tokens = self.FloorCallInteractionTokens[ElevatorID] or {}
  self.FloorCallInteractionTokens[ElevatorID] = Tokens
  local Token = (Tokens[FloorID] or 0) + 1
  Tokens[FloorID] = Token
  Records[FloorID] = {
    LoadingHandle = LoadingHandle,
    ObjectHandle = nil,
    RequestToken = Token
  }
  LoadingHandle.OnLoadingOver:Bind(self, self.OnFloorCallInteractionLoadingOver, ElevatorID, FloorID, Token, LoadingHandle)
  LoadingHandle.OnLoadingFailed:Bind(self, self.OnFloorCallInteractionLoadingFailed, ElevatorID, FloorID, Token, LoadingHandle)
end

function s_BW_Elevator_Manager:OnFloorCallInteractionLoadingOver(TemplateID, ElevatorID, FloorID, Token, ExpectedLoadingHandle)
  local Records = self.FloorCallInteractionRecords[ElevatorID]
  local Record = Records and Records[FloorID]
  local bHandleMatched = Record and Record.LoadingHandle == ExpectedLoadingHandle
  if not Record or Record.RequestToken ~= Token or not bHandleMatched then
    _SP.Logger.LogWarn("[Elevator][FloorCall] loading result ignored: stale request, ElevatorID=%s FloorID=%s Token=%s", tostring(ElevatorID), tostring(FloorID), tostring(Token))
    if ExpectedLoadingHandle then
      ExpectedLoadingHandle:OnUnInitialize()
    end
    return
  end
  ExpectedLoadingHandle.OnLoadingOver:UnBind()
  ExpectedLoadingHandle.OnLoadingFailed:UnBind()
  local ObjectHandle = ExpectedLoadingHandle:CreateLoadedInteractingObject(self.ElevatorSystem:GetElevatorFloorCallInteractionTransform(ElevatorID, FloorID), 0, false)
  if not ObjectHandle then
    _SP.Logger.LogError("[Elevator][FloorCall] object create request failed: ElevatorID=%s FloorID=%s TemplateID=%s Token=%s", tostring(ElevatorID), tostring(FloorID), tostring(TemplateID), tostring(Token))
    self:DestroyFloorCallInteractionRecord(ElevatorID, FloorID)
    return
  end
  Record.ObjectHandle = ObjectHandle
  ObjectHandle.Delegate_OnInteractingCreateOver:Bind(self, self.OnFloorCallInteractingObjectCreated, ElevatorID, FloorID, Token, ObjectHandle)
end

function s_BW_Elevator_Manager:OnFloorCallInteractionLoadingFailed(TemplateID, ElevatorID, FloorID, Token, ExpectedLoadingHandle)
  local Records = self.FloorCallInteractionRecords[ElevatorID]
  local Record = Records and Records[FloorID]
  _SP.Logger.LogError("[Elevator][FloorCall] loading failed: ElevatorID=%s FloorID=%s TemplateID=%s Token=%s Valid=%s HandleMatched=%s", tostring(ElevatorID), tostring(FloorID), tostring(TemplateID), tostring(Token), tostring(nil ~= Record and Record.RequestToken == Token), tostring(Record and Record.LoadingHandle == ExpectedLoadingHandle))
  if Record and Record.RequestToken == Token and Record.LoadingHandle == ExpectedLoadingHandle then
    self:DestroyFloorCallInteractionRecord(ElevatorID, FloorID)
  elseif ExpectedLoadingHandle then
    ExpectedLoadingHandle:OnUnInitialize()
  end
end

function s_BW_Elevator_Manager:OnFloorCallInteractingObjectCreated(InstanceID, ElevatorID, FloorID, Token, ExpectedObjectHandle)
  local Records = self.FloorCallInteractionRecords[ElevatorID]
  local Record = Records and Records[FloorID]
  if not Record or Record.RequestToken ~= Token or Record.ObjectHandle ~= ExpectedObjectHandle then
    _SP.Logger.LogWarn("[Elevator][FloorCall] created object rejected: stale request, ElevatorID=%s FloorID=%s InstanceID=%s", tostring(ElevatorID), tostring(FloorID), tostring(InstanceID))
    ExpectedObjectHandle:DestroyInteractingObject()
    return
  end
  ExpectedObjectHandle.Delegate_OnInteractingCreateOver:UnBind()
  ExpectedObjectHandle.Delegate_OnInteractingStateChange:Bind(self, self.OnFloorCallInteractingObjectStateChanged, ElevatorID, FloorID, Token, ExpectedObjectHandle)
  ExpectedObjectHandle:SetInteractingObjectActive()
  self:UpdateInteractionActorSystemState(ExpectedObjectHandle)
end

function s_BW_Elevator_Manager:OnFloorCallInteractingObjectStateChanged(InstanceID, LastState, CurrentState, ElevatorID, FloorID, Token, ExpectedObjectHandle)
  local Records = self.FloorCallInteractionRecords[ElevatorID]
  local Record = Records and Records[FloorID]
  local bHandleMatched = Record and Record.ObjectHandle == ExpectedObjectHandle
  if not Record or Record.RequestToken ~= Token or not bHandleMatched then
    _SP.Logger.LogWarn("[Elevator][FloorCall] state change ignored: stale request, ElevatorID=%s FloorID=%s InstanceID=%s", tostring(ElevatorID), tostring(FloorID), tostring(InstanceID))
    return
  end
  if 0 ~= CurrentState then
    self.ElevatorSystem:RequestElevatorToFloor(ElevatorID, FloorID)
  end
end

function s_BW_Elevator_Manager:DestroyFloorCallInteractionRecord(ElevatorID, FloorID)
  local Records = self.FloorCallInteractionRecords[ElevatorID]
  local Record = Records and Records[FloorID]
  local Tokens = self.FloorCallInteractionTokens[ElevatorID] or {}
  Tokens[FloorID] = (Tokens[FloorID] or 0) + 1
  self.FloorCallInteractionTokens[ElevatorID] = Tokens
  if not Record then
    return
  end
  Records[FloorID] = nil
  if Record.ObjectHandle then
    Record.ObjectHandle.Delegate_OnInteractingCreateOver:UnBind()
    Record.ObjectHandle.Delegate_OnInteractingStateChange:UnBind()
    Record.ObjectHandle:DestroyInteractingObject()
  end
  if Record.LoadingHandle then
    Record.LoadingHandle:OnUnInitialize()
  end
end

function s_BW_Elevator_Manager:DestroyAllFloorCallInteractionRecords(ElevatorID)
  if ElevatorID then
    local Records = self.FloorCallInteractionRecords[ElevatorID]
    if Records then
      local FloorIDs = {}
      for FloorID in pairs(Records) do
        FloorIDs[#FloorIDs + 1] = FloorID
      end
      for _, FloorID in ipairs(FloorIDs) do
        self:DestroyFloorCallInteractionRecord(ElevatorID, FloorID)
      end
    end
    self.FloorCallInteractionRecords[ElevatorID] = nil
    self.FloorCallInteractionTokens[ElevatorID] = nil
    return
  end
  local ElevatorIDs = {}
  for ID in pairs(self.FloorCallInteractionRecords) do
    ElevatorIDs[#ElevatorIDs + 1] = ID
  end
  for _, ID in ipairs(ElevatorIDs) do
    self:DestroyAllFloorCallInteractionRecords(ID)
  end
end

function s_BW_Elevator_Manager:PrintPlayerInElevator()
  _SP.Logger.Log("[Elevator] \229\189\147\229\137\141\231\142\169\229\174\182\230\152\175\229\144\166\229\156\168\231\148\181\230\162\175\228\184\173: " .. tostring(self:CheckPlayerInElevator()))
end

function s_BW_Elevator_Manager:GMAddDebugPanel()
  local SystemEnabledBox = {
    type = "scrollbox",
    orientation = "horizontal",
    content = {
      "EnableElevatorSystem",
      "DisableElevatorSystem"
    }
  }
  local MinimapBox = {
    type = "scrollbox",
    orientation = "horizontal",
    content = {
      "DrawElevatorMinimap",
      "HideElevatorMinimap"
    }
  }
  local WorldDebugBox = {
    type = "scrollbox",
    orientation = "horizontal",
    content = {
      "ShowElevatorWorldDebug",
      "HideElevatorWorldDebug"
    }
  }
  local ScaleInput = {
    type = "input",
    hinttext = "input Elevator DrawDebugScale here",
    width = 500,
    value = "0.03"
  }
end

function s_BW_Elevator_Manager:EnableElevatorSystem()
  self:SetSystemEnabled(true)
end

function s_BW_Elevator_Manager:DisableElevatorSystem()
  self:SetSystemEnabled(false)
end

function s_BW_Elevator_Manager:OnElevatorLogDebugCheckbox(bEnable)
  if self.ElevatorSystem then
    self.ElevatorSystem:SetLogDebug(bEnable)
  end
end

function s_BW_Elevator_Manager:DrawElevatorMinimap()
  if self.ElevatorSystem then
    self.ElevatorSystem:DrawMinimap()
  end
end

function s_BW_Elevator_Manager:HideElevatorMinimap()
  if self.ElevatorSystem then
    self.ElevatorSystem:HideMinimap()
  end
end

function s_BW_Elevator_Manager:ShowElevatorWorldDebug()
  if self.ElevatorSystem then
    self.ElevatorSystem:ShowWorldDebug()
  end
end

function s_BW_Elevator_Manager:HideElevatorWorldDebug()
  if self.ElevatorSystem then
    self.ElevatorSystem:HideWorldDebug()
  end
end

function s_BW_Elevator_Manager:SetElevatorDrawDebugScale(Scale)
  local NumericScale = tonumber(Scale)
  if self.ElevatorSystem and NumericScale then
    self.ElevatorSystem:SetDrawDebugScale(NumericScale)
  end
end

return s_BW_Elevator_Manager
