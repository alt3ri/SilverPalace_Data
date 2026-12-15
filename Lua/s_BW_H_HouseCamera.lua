local s_BW_H_HouseCamera = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local ORB_PRELOAD_TIMEOUT_SECONDS = 30
local OrbLoadGroups = setmetatable({}, {__mode = "k"})

local function TickOrbLoadGroup(Group, DeltaTime)
  local CameraSystem = Group.CameraRef[1]
  if CameraSystem and CameraSystem == _SP.CameraSystem then
    for CurveID, Record in pairs(Group.Records) do
      if Record.Result == nil then
        Record.ElapsedSeconds = Record.ElapsedSeconds + (DeltaTime or 0)
        if Record.ElapsedSeconds >= ORB_PRELOAD_TIMEOUT_SECONDS then
          Record.Result = false
          Record.bTimedOut = true
          _SP.Logger.LogWarn("[HouseCamera][Orb] Preload timeout CurveID=", CurveID, " ElapsedSeconds=", Record.ElapsedSeconds)
        end
      end
      if Record.Result ~= nil and 0 == Record.RefCount then
        Group.Records[CurveID] = nil
        CameraSystem:UnLoadCommonOrbCameraCurve(CurveID)
        _SP.Logger.Log("[HouseCamera][Orb] UnLoad unused CurveID=", CurveID)
      end
    end
  else
    Group.Records = {}
  end
  if nil == next(Group.Records) then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(Group.TickID)
    Group.TickID = nil
  end
end

local function AcquireOrbLoadRecord(CurveID)
  local CameraSystem = _SP.CameraSystem
  local Group = OrbLoadGroups[CameraSystem]
  if not Group then
    Group = {
      CameraRef = setmetatable({CameraSystem}, {__mode = "v"}),
      Records = {}
    }
    OrbLoadGroups[CameraSystem] = Group
  end
  local Record = Group.Records[CurveID]
  local bNewRecord = nil == Record
  if bNewRecord then
    Record = {
      CurveID = CurveID,
      RefCount = 0,
      ElapsedSeconds = 0,
      CameraRef = Group.CameraRef
    }
    Group.Records[CurveID] = Record
  end
  Record.RefCount = Record.RefCount + 1
  if not Group.TickID then
    Group.TickID = _SP.LuaCoreTicker:RegisterLuaCoreTick(Group, TickOrbLoadGroup)
  end
  return Record, bNewRecord
end

local function ReleaseOrbLoadRecord(Record)
  if Record then
    Record.RefCount = Record.RefCount - 1
  end
end

local function GetSceneStreamingTargetInfo(TargetLocation, Radius)
  local Location = string.format("(%s,%s,%s)", tostring(TargetLocation.x), tostring(TargetLocation.y), tostring(TargetLocation.z))
  return Location, Radius
end

local function IsSameSceneStreamingTarget(Handle, CurrentLocation, CurrentRadius, Location, Radius)
  return nil ~= Handle and CurrentLocation == Location and CurrentRadius == Radius
end

function s_BW_H_HouseCamera:OnConstruct()
  self._cameraID = nil
  self.bTransitionFinished = false
  self.bNotNeedTransition = false
  self._orbCameraSystemActiveId = nil
  self._OrbMoveSerial = 0
  self._OrbMoveRequest = nil
  self._OrbActiveRecord = nil
  self._streamingSourceLoadModule = nil
  self._streamingLoadBindID = nil
  self._cameraStreamingHandle = nil
  self._cameraStreamingState = nil
  self._cameraStreamingLocation = nil
  self._cameraStreamingRadius = nil
  self._silentStreamingHandle = nil
  self._silentStreamingState = nil
  self._silentStreamingLocation = nil
  self._silentStreamingRadius = nil
  self._bCameraStreamingReady = true
  self._bCameraMoveReady = true
  self._bNeedStreamingTransition = false
  self._cameraFlowSerial = 0
  self._activeCameraFlow = nil
  self.bDebugDrawLoadPoint = false
end

function s_BW_H_HouseCamera:OnInitialize()
  self._houseIDToRegionIDTable = {}
  local HouseRegionData = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HouseRegion)
  for RegionID, RegionData in pairs(HouseRegionData) do
    local HouseID = RegionData.HouseId
    self._houseIDToRegionIDTable[HouseID] = RegionID
  end
  self.CameraMoveStartedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.CameraMoveFinishedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.CameraTransitionTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self.CameraTransitionTimer:Bind(self, self.OnTransitionTimerFinished)
  self._streamingSourceLoadModule = self:GetOtherSubModule("StreamingSourceLoad")
  if self._streamingSourceLoadModule then
    self._streamingLoadBindID = self._streamingSourceLoadModule:Register_Delegate_StreamingLoad_StateChange(self, self._OnStreamingLoadStateChange)
  end
end

function s_BW_H_HouseCamera:_ReleaseCameraStreamingHandle(Reason)
  local Handle = self._cameraStreamingHandle
  self._cameraStreamingHandle = nil
  self._cameraStreamingState = nil
  self._cameraStreamingLocation = nil
  self._cameraStreamingRadius = nil
  if not Handle then
    return
  end
  if self._streamingSourceLoadModule then
    self._streamingSourceLoadModule:QuitStreamingSource(Handle)
  end
end

function s_BW_H_HouseCamera:_ReleaseSilentStreamingHandle(Reason)
  local Handle = self._silentStreamingHandle
  self._silentStreamingHandle = nil
  self._silentStreamingState = nil
  self._silentStreamingLocation = nil
  self._silentStreamingRadius = nil
  if not Handle then
    return
  end
  if self._streamingSourceLoadModule then
    self._streamingSourceLoadModule:QuitStreamingSource(Handle)
  end
end

function s_BW_H_HouseCamera:_QuitStreamingHandle(Handle)
  if Handle and self._streamingSourceLoadModule then
    self._streamingSourceLoadModule:QuitStreamingSource(Handle)
  end
end

function s_BW_H_HouseCamera:OnUnInitialize()
  self:_cleanupOrbCamera()
  self:_ReleaseCameraStreamingHandle("HouseCameraUnInitialize")
  self:_ReleaseSilentStreamingHandle("HouseCameraUnInitialize")
  if self._streamingSourceLoadModule and self._streamingLoadBindID then
    self._streamingSourceLoadModule:Unregister_Delegate_StreamingLoad_StateChange(self._streamingLoadBindID)
    self._streamingLoadBindID = nil
  end
  self._streamingSourceLoadModule = nil
  self._bCameraStreamingReady = true
  self._bCameraMoveReady = true
  self._bNeedStreamingTransition = false
  if self.CameraTransitionTimer then
    self.CameraTransitionTimer:UnBind()
    self.CameraTransitionTimer:Reset()
    self.CameraTransitionTimer = nil
  end
end

function s_BW_H_HouseCamera:OnTransitionTimerFinished()
  self.bTransitionFinished = true
  if self.CameraTransitionTimer then
    self.CameraTransitionTimer:Reset()
  end
  _SP.Logger.Log("s_BW_H_HouseCamera:OnTransitionTimerFinished: Camera transition timer finished")
end

function s_BW_H_HouseCamera:OnCoreTick(DeltaTime)
  if self.bDebugDrawLoadPoint and self._DebugLoadPointLocation then
    local CamManager = UE.UGameplayStatics.GetPlayerCameraManager(_SP.GetWorld(), 0)
    if CamManager then
      local CamLoc = CamManager:GetCameraLocation()
      UE.UKismetSystemLibrary.DrawDebugLine(_SP.GetWorld(), CamLoc, self._DebugLoadPointLocation, UE.FLinearColor(1, 1, 0, 1), 0, 2)
    end
    UE.UKismetSystemLibrary.DrawDebugSphere(_SP.GetWorld(), self._DebugLoadPointLocation, 20000, 12, UE.FLinearColor(0, 1, 0, 1), 0)
  end
  if not self.CameraTransitionTimer then
    return
  end
  if self:_ProcessOrbMoveRequest() then
    return
  end
  self.CameraTransitionTimer:TickEvent(DeltaTime)
  if self.bTransitionFinished then
    self.bTransitionFinished = false
    self:_finishOrbCamera()
    self:_CompleteCameraMove()
  end
end

function s_BW_H_HouseCamera:_CompleteCameraMove()
  if self._bNeedStreamingTransition then
    self._bCameraMoveReady = true
    self:_TryFinishStreamingTransition()
  else
    if self.ActiveTransitionID then
      _SP.UIManager:EndTransition(self.ActiveTransitionID, nil, "HouseCamera:OnUnInitialize")
      self.ActiveTransitionID = nil
      _SP.UIManager:EnableInput("HouseCamera:Transition")
    end
    if self.CameraMoveFinishedDelegate then
      self.CameraMoveFinishedDelegate:Broadcast()
    end
    _SP.Logger.Log("s_BW_H_HouseCamera: Camera transition completed")
  end
end

function s_BW_H_HouseCamera:StartTransTimer(Time)
  self.bTransitionFinished = false
  if self.CameraTransitionTimer then
    self.CameraTransitionTimer:Reset()
    self.CameraTransitionTimer:Start(false, Time)
    _SP.Logger.Log("s_BW_H_HouseCamera:StartTransTimer: Started timer for ", Time, " seconds")
  else
    _SP.Logger.LogWarn("s_BW_H_HouseCamera:StartTransTimer: CameraTransitionTimer is nil, immediately setting finished state")
    self.bTransitionFinished = true
  end
end

function s_BW_H_HouseCamera:_moveCameraToPoint(Transform, Fov, BlendTime, Duration)
  self:_cleanupOrbCamera()
  if self._cameraID then
    _SP.CameraSystem:DeactivateAnimCamera(self._cameraID)
    self._cameraID = nil
  end
  if self.CameraTransitionTimer then
    self.CameraTransitionTimer:Reset()
  end
  self.bTransitionFinished = false
  local BaseLocation = _SP.BaseType.FVector:new(0, 0, 0)
  local BaseRotator = _SP.BaseType.FRotator:new(0, 0, 0)
  local PlayLocation = _SP.TypeConversion.NewTransform(BaseLocation, BaseRotator)
  local FOV = Fov
  local BlendInTime = BlendTime
  local BlendOutTime = BlendTime
  self._cameraID = _SP.CameraSystem:ActivateAnimCameraBySinglePoint(PlayLocation, FOV, Transform, BlendInTime, BlendOutTime, UE.EAnimCamViewRotMode.None)
  _SP.Logger.Log("s_BW_H_HouseCamera:_moveCameraToPoint: CameraID = ", self._cameraID)
  self.CameraMoveStartedDelegate:Broadcast()
  local TotalTime = BlendInTime + 0.2 + (Duration or 0)
  self:StartTransTimer(TotalTime)
end

function s_BW_H_HouseCamera:_moveCameraFromPointToPoint(StartTransform, EndTransform, Fov, Duration, BlendTime)
  self:_cleanupOrbCamera()
  local BaseLocation = _SP.BaseType.FVector:new(0, 0, 0)
  local BaseRotator = _SP.BaseType.FRotator:new(0, 0, 0)
  local PlayLocation = _SP.TypeConversion.NewTransform(BaseLocation, BaseRotator)
  self._cameraID = _SP.CameraSystem:ActivateAnimCameraByStartAndEndPoints(PlayLocation, Fov, StartTransform, EndTransform, Duration, BlendTime, BlendTime, UE.EAnimCamViewRotMode.None)
  self.CameraMoveStartedDelegate:Broadcast()
  local TotalTime = Duration + 0.2
  self:StartTransTimer(TotalTime)
end

function s_BW_H_HouseCamera:_moveCameraByCurve(OrbCurveID)
  if self.CameraTransitionTimer then
    self.CameraTransitionTimer:Reset()
  end
  self.bTransitionFinished = false
  self._OrbMoveSerial = self._OrbMoveSerial + 1
  if self._OrbMoveRequest then
    ReleaseOrbLoadRecord(self._OrbMoveRequest.Record)
  end
  local Record, bNewRecord = AcquireOrbLoadRecord(OrbCurveID)
  local Request = {
    Serial = self._OrbMoveSerial,
    Record = Record
  }
  self._OrbMoveRequest = Request
  _SP.Logger.Log("[HouseCamera][Orb] Request=", Request.Serial, " CurveID=", OrbCurveID, " Reuse=", not bNewRecord)
  self.CameraMoveStartedDelegate:Broadcast()
  if bNewRecord then
    local function Delegate(_, bSuccess)
      if Record.Result == nil then
        Record.Result = true == bSuccess
        
        _SP.Logger.Log("[HouseCamera][Orb] Loaded CurveID=", Record.CurveID, " Success=", bSuccess)
      end
    end
    
    _SP.CameraSystem:PreLoadCommonOrbCameraCurve(OrbCurveID, Delegate)
  end
end

function s_BW_H_HouseCamera:_ProcessOrbMoveRequest()
  local Request = self._OrbMoveRequest
  if not Request or Request.Record.Result == nil then
    return false
  end
  local Record = Request.Record
  local ActiveID
  if Record.Result and Record.CameraRef[1] == _SP.CameraSystem then
    ActiveID = _SP.CameraSystem:ActivateCommonOrbCamera(Record.CurveID, self.ParentSubModule.SubModuleConfig.DefaultBlendTime, 0)
  end
  self._OrbMoveRequest = nil
  if ActiveID and ActiveID > 0 then
    self._orbCameraSystemActiveId = ActiveID
    self._cameraID = nil
    ReleaseOrbLoadRecord(self._OrbActiveRecord)
    self._OrbActiveRecord = Record
    _SP.Logger.Log("[HouseCamera][Orb] Activated Request=", Request.Serial, " CurveID=", Record.CurveID, " ActiveID=", ActiveID)
    self:StartTransTimer(self.ParentSubModule.SubModuleConfig.DefaultDuration)
  else
    ReleaseOrbLoadRecord(Record)
    _SP.Logger.LogWarn("[HouseCamera][Orb] Failed, keep camera Request=", Request.Serial, " CurveID=", Record.CurveID, " ActiveID=", ActiveID)
    self:_CompleteCameraMove()
  end
  return true
end

function s_BW_H_HouseCamera:_cleanupOrbCamera()
  self._OrbMoveSerial = self._OrbMoveSerial + 1
  if self._OrbMoveRequest then
    ReleaseOrbLoadRecord(self._OrbMoveRequest.Record)
    self._OrbMoveRequest = nil
  end
  if self.CameraTransitionTimer then
    self.CameraTransitionTimer:Reset()
  end
  self.bTransitionFinished = false
  if self._orbCameraSystemActiveId then
    _SP.Logger.Log("s_BW_H_HouseCamera:_cleanupOrbCamera: Deactivate orb camera, ActiveId = ", self._orbCameraSystemActiveId)
    _SP.CameraSystem:DeactivateCommonOrbCamera(self._orbCameraSystemActiveId)
    self._orbCameraSystemActiveId = nil
  end
  ReleaseOrbLoadRecord(self._OrbActiveRecord)
  self._OrbActiveRecord = nil
end

function s_BW_H_HouseCamera:_finishOrbCamera()
  ReleaseOrbLoadRecord(self._OrbActiveRecord)
  self._OrbActiveRecord = nil
end

function s_BW_H_HouseCamera:StartTransitionLogic()
  if self.bNotNeedTransition then
    self.bNotNeedTransition = false
    return
  end
  local SubModuleConfig = self.ParentSubModule.SubModuleConfig
  local BlendTime = SubModuleConfig.EnterBlendTime
  local StyleRowID = SubModuleConfig.EnterTransitionID
  if self.ActiveTransitionID then
    _SP.Logger.LogError("[Realty][Guide] Repeated start transition: StartTransitionLogic. ")
  else
    self.ActiveTransitionID = _SP.UIManager:StartTransition(StyleRowID, BlendTime, "HouseCamera:StartTransitionLogic")
  end
  if self.ActiveTransitionID then
    _SP.UIManager:DisableInput("HouseCamera:Transition")
  end
end

function s_BW_H_HouseCamera:_RequestStreamingLoad(TargetLocation, bStartTransition)
  if not self._streamingSourceLoadModule then
    return nil
  end
  local Location, Radius = GetSceneStreamingTargetInfo(TargetLocation, self.ParentSubModule.SubModuleConfig.CameraStreamingRadius)
  if IsSameSceneStreamingTarget(self._cameraStreamingHandle, self._cameraStreamingLocation, self._cameraStreamingRadius, Location, Radius) then
    return self._cameraStreamingHandle
  end
  local bHadStreamingTransition = self._bNeedStreamingTransition
  if nil == bStartTransition then
    bStartTransition = true
  end
  if bStartTransition and not bHadStreamingTransition then
    local SubModuleConfig = self.ParentSubModule.SubModuleConfig
    if self.ActiveTransitionID then
      _SP.Logger.LogError("[Realty][Guide] Repeated start transition: RequestStreamingLoad. ")
    else
      self.ActiveTransitionID = _SP.UIManager:StartTransition(SubModuleConfig.EnterTransitionID, SubModuleConfig.EnterBlendTime, "HouseCamera:RequestStreamingLoad")
    end
    if self.ActiveTransitionID then
      _SP.UIManager:DisableInput("HouseCamera:Transition")
    end
  end
  if bStartTransition then
    self._bCameraStreamingReady = false
    self._bCameraMoveReady = false
    self._bNeedStreamingTransition = true
  end
  local bOk, Handle = self._streamingSourceLoadModule:RequestStreamingSource("House", TargetLocation, Radius, false, 10, false, true)
  if bOk then
    if Handle then
      local OldHandle = self._cameraStreamingHandle
      self._cameraStreamingHandle = Handle
      self._cameraStreamingState = UE.ESPLoadingStateType.Loading
      self._cameraStreamingLocation = Location
      self._cameraStreamingRadius = Radius
      self._DebugLoadPointLocation = UE.FVector(TargetLocation.x, TargetLocation.y, TargetLocation.z)
      if OldHandle and OldHandle ~= Handle then
        self:_QuitStreamingHandle(OldHandle)
      end
      return Handle
    end
    if bStartTransition then
      self._bCameraStreamingReady = true
    end
    return nil
  end
  if bStartTransition then
    self._bCameraStreamingReady = true
  end
  return nil
end

function s_BW_H_HouseCamera:_RequestSilentStreamingLoad(TargetLocation)
  if not self._streamingSourceLoadModule then
    return nil
  end
  local Location, Radius = GetSceneStreamingTargetInfo(TargetLocation, self.ParentSubModule.SubModuleConfig.CameraStreamingRadius)
  if IsSameSceneStreamingTarget(self._silentStreamingHandle, self._silentStreamingLocation, self._silentStreamingRadius, Location, Radius) then
    return self._silentStreamingHandle
  end
  local bOk, Handle = self._streamingSourceLoadModule:RequestStreamingSource("House", TargetLocation, Radius, false, 10, false, true)
  if bOk and Handle then
    local OldHandle = self._silentStreamingHandle
    self._silentStreamingHandle = Handle
    self._silentStreamingState = UE.ESPLoadingStateType.Loading
    self._silentStreamingLocation = Location
    self._silentStreamingRadius = Radius
    self._DebugLoadPointLocation = UE.FVector(TargetLocation.x, TargetLocation.y, TargetLocation.z)
    if OldHandle and OldHandle ~= Handle then
      self:_QuitStreamingHandle(OldHandle)
    end
    return Handle
  end
  return nil
end

function s_BW_H_HouseCamera:_OnStreamingLoadStateChange(state, handle)
  if self._silentStreamingHandle and handle and handle == self._silentStreamingHandle then
    self._silentStreamingState = state
    return
  end
  if self._cameraStreamingHandle and handle and handle == self._cameraStreamingHandle then
    self._cameraStreamingState = state
    if not self._bNeedStreamingTransition then
      return
    end
    self._bCameraStreamingReady = true
    self:_TryFinishStreamingTransition()
  end
end

function s_BW_H_HouseCamera:_TryFinishStreamingTransition()
  if not self._bNeedStreamingTransition then
    return
  end
  if self._bCameraStreamingReady and self._bCameraMoveReady then
    self._bNeedStreamingTransition = false
    if self.ActiveTransitionID then
      _SP.UIManager:EndTransition(self.ActiveTransitionID, nil, "HouseCamera:TryFinishStreamingTransition")
      self.ActiveTransitionID = nil
      _SP.UIManager:EnableInput("HouseCamera:Transition")
    end
    if self.CameraMoveFinishedDelegate then
      self.CameraMoveFinishedDelegate:Broadcast()
    end
    local Flow = self._activeCameraFlow
    if Flow and (Flow.Operation == "HouseJump" or Flow.bForceTransition) then
      _SP.Logger.Log("[RealtyCameraFlow] OpID=", Flow.ID, " Op=", Flow.Operation, " Zone=", Flow.FromZoneID, "->", Flow.ToZoneID, " Policy=ForceTransition Result=Completed Streaming=Ready Camera=Ready")
    end
    self._activeCameraFlow = nil
  end
end

function s_BW_H_HouseCamera:_CancelStreamingTransition(Reason)
  if self.CameraTransitionTimer then
    self.CameraTransitionTimer:Reset()
  end
  self.bTransitionFinished = false
  if self.ActiveTransitionID then
    _SP.UIManager:EndTransition(self.ActiveTransitionID, nil, Reason or "HouseCamera:CancelStreamingTransition")
    self.ActiveTransitionID = nil
    _SP.UIManager:EnableInput("HouseCamera:Transition")
  end
  self._bNeedStreamingTransition = false
  self._bCameraStreamingReady = true
  self._bCameraMoveReady = true
  local Flow = self._activeCameraFlow
  if Flow and (Flow.Operation == "HouseJump" or Flow.bForceTransition) then
    _SP.Logger.Log("[RealtyCameraFlow] OpID=", Flow.ID, " Op=", Flow.Operation, " Zone=", Flow.FromZoneID, "->", Flow.ToZoneID, " Result=Cancelled Reason=", Reason or "Unknown")
  end
  self._activeCameraFlow = nil
end

function s_BW_H_HouseCamera:_ResetActiveTransition(Reason)
  if self.ActiveTransitionID then
    _SP.UIManager:EndTransition(self.ActiveTransitionID, nil, Reason or "HouseCamera:ResetActiveTransition")
    self.ActiveTransitionID = nil
    _SP.UIManager:EnableInput("HouseCamera:Transition")
  end
end

function s_BW_H_HouseCamera:MoveCameraWhenExitHouseSystem()
  if self._cameraID then
    _SP.CameraSystem:DeactivateAnimCamera(self._cameraID)
    self._cameraID = nil
  end
  self:_cleanupOrbCamera()
  self:_ReleaseCameraStreamingHandle("ExitHouseSystem")
  self:_ReleaseSilentStreamingHandle("ExitHouseSystem")
  self._bNeedStreamingTransition = false
  self._bCameraStreamingReady = true
  self._bCameraMoveReady = true
  local ExitBlendTime = self.ParentSubModule.SubModuleConfig.DefaultBlendTime
  self:StartTransTimer(ExitBlendTime + 0.2)
end

function s_BW_H_HouseCamera:MoveCameraWhenEnterHouseSystem(ZoneID)
  local CameraTransform, Fov = self:GetZoneCameraTransform(ZoneID)
  if not CameraTransform then
    _SP.Logger.LogError("s_BW_H_HouseCamera:MoveCameraWhenEnterHouseSystem: Failed to get camera transform for ZoneID = ", ZoneID)
    return
  end
  local LoadPoint = self:GetZoneStreamingTarget(ZoneID)
  if LoadPoint then
    self:_RequestStreamingLoad(LoadPoint)
  else
    self:StartTransitionLogic()
  end
  local SubModuleConfig = self.ParentSubModule.SubModuleConfig
  self:_moveCameraToPoint(CameraTransform, Fov, SubModuleConfig.EnterBlendTime, SubModuleConfig.EnterDuration)
end

function s_BW_H_HouseCamera:MoveCameraFromZoneToZone(FromZoneID, ToZoneID, bForceTransition, Operation)
  if FromZoneID == ToZoneID then
    return
  end
  self._cameraFlowSerial = self._cameraFlowSerial + 1
  local OperationID = self._cameraFlowSerial
  self._activeCameraFlow = {
    ID = OperationID,
    Operation = Operation or "ZoneSwitch",
    FromZoneID = FromZoneID,
    ToZoneID = ToZoneID,
    bForceTransition = true == bForceTransition
  }
  local ZoneTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HouseZone)
  local FromSubRegionID = ZoneTable and ZoneTable[FromZoneID] and ZoneTable[FromZoneID].MapID
  local ToSubRegionID = ZoneTable and ZoneTable[ToZoneID] and ZoneTable[ToZoneID].MapID
  local bCrossSubRegion = nil ~= FromSubRegionID and nil ~= ToSubRegionID and FromSubRegionID ~= ToSubRegionID
  local LoadPoint = self:GetZoneStreamingTarget(ToZoneID)
  local bStartedStreamingTransition = false
  if bCrossSubRegion or bForceTransition then
    local Policy = bForceTransition and "ForceTransition" or "CrossSubRegionTransition"
    self._bCameraStreamingReady = nil == LoadPoint
    self._bCameraMoveReady = false
    self._bNeedStreamingTransition = true
    if self.ActiveTransitionID then
      self:_ResetActiveTransition("HouseCamera:ReplaceZoneStreamingTransition")
    end
    self:StartTransitionLogic()
    bStartedStreamingTransition = true
    if bForceTransition and not self.ActiveTransitionID then
      _SP.Logger.Log("[RealtyCameraFlow] OpID=", OperationID, " Op=", self._activeCameraFlow.Operation, " Zone=", FromZoneID, "->", ToZoneID, " Policy=", Policy, " Stage=Begin Result=NoTransition")
    end
    if LoadPoint then
      local PreviousCameraHandle = self._cameraStreamingHandle
      local CameraHandle = self:_RequestStreamingLoad(LoadPoint, false)
      if not CameraHandle then
        self._bCameraStreamingReady = true
      elseif CameraHandle == PreviousCameraHandle and (self._cameraStreamingState == UE.ESPLoadingStateType.Finish or self._cameraStreamingState == UE.ESPLoadingStateType.TimeOut) then
        self._bCameraStreamingReady = true
      end
      if CameraHandle then
        self:_ReleaseSilentStreamingHandle("ZoneCameraSourceActivated")
      end
    end
  elseif LoadPoint then
    if self._bNeedStreamingTransition then
      self:_CancelStreamingTransition("HouseCamera:ZoneSwitchToSameSubRegion")
    end
    local SilentHandle = self:_RequestSilentStreamingLoad(LoadPoint)
    if SilentHandle then
      self:_ReleaseCameraStreamingHandle("ZoneSilentSourceActivated")
    end
  elseif self._bNeedStreamingTransition then
    self:_CancelStreamingTransition("HouseCamera:ZoneSwitchToSameSubRegionNoLoadPoint")
  end
  local OrbCurveID = self.ParentSubModule:GetOrbCurveID(false, FromZoneID, false, ToZoneID)
  if OrbCurveID > 0 then
    _SP.Logger.Log("s_BW_H_HouseCamera:MoveCameraFromZoneToZone: \228\189\191\231\148\168\232\189\168\233\129\147\230\155\178\231\186\191, CurveID = ", OrbCurveID)
    self:_moveCameraByCurve(OrbCurveID)
    if not bCrossSubRegion then
      _SP.AudioUtil.PlayAudioAt2DSync(self.ParentSubModule.SubModuleConfig.CameraZoneToHouseAudioID)
    end
    return
  end
  local TransformTo, FovTo = self:GetZoneCameraTransform(ToZoneID)
  if not TransformTo then
    _SP.Logger.LogError("s_BW_H_HouseCamera:MoveCameraFromZoneToZone: Failed to get camera transform for ZoneID = ", ToZoneID)
    if bCrossSubRegion or bForceTransition then
      self._bCameraMoveReady = true
      local Flow = self._activeCameraFlow
      if Flow and (Flow.Operation == "HouseJump" or Flow.bForceTransition) then
        _SP.Logger.Log("[RealtyCameraFlow] OpID=", Flow.ID, " Op=", Flow.Operation, " Zone=", Flow.FromZoneID, "->", Flow.ToZoneID, " Result=Failed Reason=MissingCameraTransform")
        self._activeCameraFlow = nil
      end
      self:_TryFinishStreamingTransition()
    end
    return
  end
  local BlendTime = self.ParentSubModule.SubModuleConfig.DefaultBlendTime
  self:_moveCameraToPoint(TransformTo, FovTo, BlendTime)
  if not bStartedStreamingTransition then
    _SP.AudioUtil.PlayAudioAt2DSync(self.ParentSubModule.SubModuleConfig.CameraZoneToHouseAudioID)
  end
end

function s_BW_H_HouseCamera:MoveCameraFromZoneToHouse(FromZoneID, ToHouseID)
  local TargetLocation = self:GetHouseStreamingTarget(ToHouseID)
  if TargetLocation then
    self:_RequestSilentStreamingLoad(TargetLocation)
  end
  local SMConfig = self.ParentSubModule.SubModuleConfig
  local OrbCurveID = self.ParentSubModule:GetOrbCurveID(false, FromZoneID, true, ToHouseID)
  if OrbCurveID > 0 then
    _SP.Logger.Log("s_BW_H_HouseCamera:MoveCameraFromZoneToHouse: \228\189\191\231\148\168\232\189\168\233\129\147\230\155\178\231\186\191, CurveID = ", OrbCurveID)
    self:_moveCameraByCurve(OrbCurveID)
    _SP.AudioUtil.PlayAudioAt2DSync(SMConfig.CameraZoneToHouseAudioID)
    return
  end
  local TransformTo, FovTo = self:GetHouseCameraTransform(ToHouseID)
  if not TransformTo then
    _SP.Logger.LogError("s_BW_H_HouseCamera:MoveCameraFromZoneToHouse: Failed to get camera transform for HouseID = ", ToHouseID)
    return
  end
  local BlendTime = SMConfig.DefaultBlendTime
  self:_moveCameraToPoint(TransformTo, FovTo, BlendTime)
  _SP.AudioUtil.PlayAudioAt2DSync(SMConfig.CameraZoneToHouseAudioID)
end

function s_BW_H_HouseCamera:MoveCameraFromHouseToHouse(FromHouseID, ToHouseID, CurZoneID)
  local TargetLocation = self:GetHouseStreamingTarget(ToHouseID)
  if TargetLocation then
    self:_RequestSilentStreamingLoad(TargetLocation)
  end
  local SMConfig = self.ParentSubModule.SubModuleConfig
  local OrbCurveID = self.ParentSubModule:GetOrbCurveID(true, FromHouseID, true, ToHouseID)
  if OrbCurveID > 0 then
    _SP.Logger.Log("s_BW_H_HouseCamera:MoveCameraFromHouseToHouse: \228\189\191\231\148\168\232\189\168\233\129\147\230\155\178\231\186\191, CurveID = ", OrbCurveID)
    self:_moveCameraByCurve(OrbCurveID)
    _SP.AudioUtil.PlayAudioAt2DSync(SMConfig.CameraZoneToHouseAudioID)
    return
  end
  local TransformFrom = self:GetZoneCameraTransform(CurZoneID)
  if not TransformFrom then
    _SP.Logger.LogError("s_BW_H_HouseCamera:MoveCameraFromHouseToHouse: Failed to get camera transform for ZoneID = ", CurZoneID)
    return
  end
  local TransformTo, FovTo = self:GetHouseCameraTransform(ToHouseID)
  if not TransformTo then
    _SP.Logger.LogError("s_BW_H_HouseCamera:MoveCameraFromHouseToHouse: Failed to get camera transform for HouseID = ", ToHouseID)
    return
  end
  local BlendTime = SMConfig.DefaultBlendTime
  local Duration = SMConfig.DefaultDuration
  self:_moveCameraFromPointToPoint(TransformFrom, TransformTo, FovTo, Duration, BlendTime)
  _SP.AudioUtil.PlayAudioAt2DSync(SMConfig.CameraZoneToHouseAudioID)
end

function s_BW_H_HouseCamera:MoveCameraFromHouseToZone(FromHouseID, ToZoneID)
  local TargetLocation = self:GetZoneStreamingTarget(ToZoneID)
  if TargetLocation then
    self:_RequestSilentStreamingLoad(TargetLocation)
  end
  local OrbCurveID = self.ParentSubModule:GetOrbCurveID(true, FromHouseID, false, ToZoneID)
  if OrbCurveID > 0 then
    _SP.Logger.Log("s_BW_H_HouseCamera:MoveCameraFromHouseToZone: \228\189\191\231\148\168\232\189\168\233\129\147\230\155\178\231\186\191, CurveID = ", OrbCurveID)
    self:_moveCameraByCurve(OrbCurveID)
    return
  end
  local TransformTo, FovTo = self:GetZoneCameraTransform(ToZoneID)
  if not TransformTo then
    _SP.Logger.LogError("s_BW_H_HouseCamera:MoveCameraFromHouseToZone: Failed to get camera transform for ZoneID = ", ToZoneID)
    return
  end
  local SMConfig = self.ParentSubModule.SubModuleConfig
  local BlendTime = SMConfig.DefaultBlendTime
  self:_moveCameraToPoint(TransformTo, FovTo, BlendTime)
  _SP.AudioUtil.PlayAudioAt2DSync(SMConfig.CameraHouseToZoneAudioID)
end

function s_BW_H_HouseCamera:GetDotAndDistanceInfo(Location, Direction, CameraLocation)
  local DirectionNormalized = Direction:GetNormalized()
  local ZoneLocation = CameraLocation
  local RelativePos = ZoneLocation - Location
  local Distance = RelativePos:length()
  local RelativePosNormalized = RelativePos:GetNormalized()
  local Dot = DirectionNormalized:dot(RelativePosNormalized)
  return Dot, Distance
end

function s_BW_H_HouseCamera:GetHouseCameraTransform(HouseID)
  local RegionID = self._houseIDToRegionIDTable[HouseID]
  if not RegionID then
    _SP.Logger.LogError("s_BW_H_HouseCamera:GetHouseCameraTransform: \230\151\160\230\179\149\230\137\190\229\136\176\229\187\186\231\173\145ID\229\175\185\229\186\148\231\154\132\229\140\186\229\159\159ID\239\188\140HouseID = ", HouseID)
    return
  end
  local RegionData = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HouseRegion)[RegionID]
  if not RegionData then
    _SP.Logger.LogCfgError("C_HouseRegion", RegionID, nil, "s_BW_H_HouseCamera:MoveCameraWhenEnterHouseSystem: \230\151\160\230\179\149\230\137\190\229\136\176\230\136\191\229\177\139ID\229\175\185\229\186\148\231\154\132\230\136\191\229\177\139\230\149\176\230\141\174\239\188\140HouseID=%s RegionID=%s", tostring(HouseID), tostring(RegionID))
    return
  end
  local CameraLocation = RegionData.CameraLocation
  local CameraRot = RegionData.CameraRotator
  local CameraTransform = _SP.TypeConversion.NewTransform(CameraLocation, CameraRot)
  return CameraTransform, RegionData.CameraFOV
end

function s_BW_H_HouseCamera:GetHouseStreamingTarget(HouseID)
  local RegionID = self._houseIDToRegionIDTable[HouseID]
  if not RegionID then
    _SP.Logger.LogError("s_BW_H_HouseCamera:GetHouseStreamingTarget: \230\151\160\230\179\149\230\137\190\229\136\176\229\187\186\231\173\145ID\229\175\185\229\186\148\231\154\132\229\140\186\229\159\159ID\239\188\140HouseID = ", HouseID)
    return nil
  end
  local RegionData = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HouseRegion)[RegionID]
  if not RegionData then
    _SP.Logger.LogCfgError("C_HouseRegion", RegionID, nil, "s_BW_H_HouseCamera:GetHouseStreamingTarget: \230\151\160\230\179\149\230\137\190\229\136\176\230\136\191\229\177\139ID\229\175\185\229\186\148\231\154\132\230\136\191\229\177\139\230\149\176\230\141\174\239\188\140HouseID=%s RegionID=%s", tostring(HouseID), tostring(RegionID))
    return nil
  end
  return RegionData.RegionLocation
end

function s_BW_H_HouseCamera:GetZoneCameraTransform(ZoneID)
  local ZonePointData = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HouseZonePoint)[ZoneID]
  if ZonePointData then
    local CameraLocation = ZonePointData.CameraLocation
    local CameraRot = ZonePointData.CameraRotator
    local CameraTransform = _SP.TypeConversion.NewTransform(CameraLocation, CameraRot)
    return CameraTransform, ZonePointData.CameraFOV
  end
  local ZoneData = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HouseZone)[ZoneID]
  if not ZoneData then
    _SP.Logger.LogCfgError("C_HouseZone", ZoneID, nil, "s_BW_H_HouseCamera:GetZoneCameraTransform: \230\151\160\230\179\149\230\137\190\229\136\176\229\140\186\229\159\159ID\229\175\185\229\186\148\231\154\132\229\140\186\229\159\159\230\149\176\230\141\174\239\188\140ZoneID=%s", tostring(ZoneID))
    return
  end
  local CameraLocation = ZoneData.CameraLocation
  local CameraRot = ZoneData.CameraRotator
  local CameraTransform = _SP.TypeConversion.NewTransform(CameraLocation, CameraRot)
  return CameraTransform, ZoneData.CameraFOV
end

function s_BW_H_HouseCamera:GetZoneStreamingTarget(ZoneID)
  local ZonePointData = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HouseZonePoint)[ZoneID]
  return ZonePointData and ZonePointData.LoadPoint or nil
end

function s_BW_H_HouseCamera:SetNotNeedTransition(bNotNeed)
  self.bNotNeedTransition = bNotNeed
end

function s_BW_H_HouseCamera:ClearNotNeedTransition()
  self.bNotNeedTransition = false
end

return s_BW_H_HouseCamera
