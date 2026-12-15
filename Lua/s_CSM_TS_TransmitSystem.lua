local s_CSM_TS_TransmitSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local FunctionalNPCType = _SP.DataManager.DataEnumTypeConfig.FunctionalNPCType
local TransmitReqType = {
  ByID = 1,
  ByTransform = 2,
  ByMapID = 3,
  ByDirectly = 4,
  ByShort = 5
}
local TransmitReqTypeName = {}
for k, v in pairs(TransmitReqType) do
  TransmitReqTypeName[v] = k
end

function s_CSM_TS_TransmitSystem:OnConstruct()
  self.bTransmitting = false
  self.GameplaySystemPre = false
  self.bGameplaySystemActiveStart = false
  self.RequestTransmitHandle = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnRequestTransmit, self, self.OnRequestTransmit)
  self.TransmitFinishHandle = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnTransmitFinish, self, self.OnDirectlyTransmitFinish)
  self.CheckTeleportRspHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_RES_CHECK_TELEPORT.cmd, self, self.Rsp_OnCheckTeleport)
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.CheckTeleportEstablishHandle = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.OnNetEstablish_ResendCheckTeleport)
  self.CheckTeleportContext = nil
  self.bDebugUseNewTransmit = false
  self.bInTick = false
  self.TransmittingUseTime = -1
  self.PendingSavePoint = nil
  self.SavePointChairExit = nil
  self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnCoreTick)
  self.bDebugHLODTest = false
  self.bFindFeetBase = false
  self.bPlayFadeIn = true
  self.CameraResetMode = UE.ECameraResetMode.ResetAndClearBlend
  self.bUseBirdEffect = true
  self.TransitionStyleID = _SP.DataManager.DataEnumTypeConfig.ETransitionWidgetStyle.BlackBoard
  self.FadeInDuration = 0.2
  self.bCombatFailure = false
  self.bDirectlyTransmit = false
  self.bTransmitToSubLevel = false
  self.TargetMapID = -1
  self._pending_request = nil
  self._pending_requests = {}
  self._pending_frame = -1
  self._frame_PushRequest = false
  self._last_transmit_data = nil
  self.TeleportArriveAudioID = nil
  self.TransmitRequestNum = 0
  local GameplaySystemDispatcher = self.ParentSubModule.MainModule:GetSubModule("GameplaySystemDispatcher")
  if GameplaySystemDispatcher then
    self.GameplaySystemHandle = GameplaySystemDispatcher:RequestSystemPipeline(_SP.SystemFunctionController.Config.SystemFunctionType.Transmit)
    self.GameplaySystemHandle:RegistSystemActivePrepare(self, self.OnGameSystemActivePrepare)
    self.GameplaySystemHandle:RegistSystemActiveStart(self, self.OnGameSystemActiveStart)
    self.GameplaySystemHandle:RegistSystemDeActivePrepare(self, self.OnGameSystemDeActivePrepare)
    self.GameplaySystemHandle:RegistSystemDeActiveStart(self, self.OnGameSystemDeActiveStart)
  end
  self.OnTransmitSwitchStateChange = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnTransmitFinishWithData = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnTransmitStart = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function s_CSM_TS_TransmitSystem:OnInitialize()
end

function s_CSM_TS_TransmitSystem:OnCoreTick(DeltaTime)
  if self.SavePointChairExit then
    self:UpdateSavePointChairExit(DeltaTime, false)
  end
  local CanExitGSD = self.GameplaySystemHandle == nil or self.bGameplaySystemActiveStart
  local CheckTeleportContext = self.CheckTeleportContext
  if nil ~= CheckTeleportContext and CheckTeleportContext.reqType == TransmitReqType.ByID and CheckTeleportContext.bAckReceived and 0 ~= CheckTeleportContext.result and CanExitGSD then
    self:_CancelTransmitByCheck(CheckTeleportContext.result)
  end
  local currentFrame = _SP.GEnv.GameFrameNumber
  if nil ~= self._pending_request and currentFrame > self._pending_frame then
    local req = self._pending_request
    if not self._frame_PushRequest == true then
      self:_ExecutePendingRequest(req)
    end
    self._pending_request = nil
    self._pending_frame = -1
  end
  self._frame_PushRequest = false
  if nil ~= self.CurrentSwitcher and type(self.CurrentSwitcher) == "table" and type(self.CurrentSwitcher.OnCoreTick) == "function" then
    self.CurrentSwitcher.OnCoreTick(self.CurrentSwitcher, DeltaTime)
  end
end

function s_CSM_TS_TransmitSystem:OnTimerTick()
  if self.TransmittingUseTime > 0 then
    _SP.UIManager:HideToastWidget()
    _SP.UIManager:ShowToastWidget("Transmitting : " .. self.TransmittingUseTime)
    self.TransmittingUseTime = self.TransmittingUseTime - 1
  elseif 0 == self.TransmittingUseTime then
    _SP.UIManager:ShowToastWidget("TransmittingFinish")
    self.TransmittingUseTime = -1
  end
end

function s_CSM_TS_TransmitSystem:OnUnInitialize()
  if self.RequestTransmitHandle then
    _SP.CppEventCenter:UnRegisterCppEvent(self.RequestTransmitHandle)
    self.RequestTransmitHandle = nil
  end
  if self.CheckTeleportRspHandle then
    _SP.NetWork:UnRegisterNetHandler(self.CheckTeleportRspHandle)
    self.CheckTeleportRspHandle = nil
  end
  if self.CheckTeleportEstablishHandle then
    _SP.NetWork:UnRegisterNetHandler(self.CheckTeleportEstablishHandle)
    self.CheckTeleportEstablishHandle = nil
  end
  self.CheckTeleportContext = nil
  if self.TransmitFinishHandle then
    _SP.CppEventCenter:UnRegisterCppEvent(self.TransmitFinishHandle)
    self.TransmitFinishHandle = nil
  end
  _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.CoreTickHandle)
  self.CoreTickHandle = nil
  self.OnTransmitSwitchStateChange = nil
  self.OnTransmitFinishWithData = nil
  self.OnTransmitStart = nil
  self._last_transmit_data = nil
  self.CameraResetMode = UE.ECameraResetMode.ResetAndClearBlend
  self.PendingSavePoint = nil
  self.SavePointChairExit = nil
  self.bFindFeetBase = false
  self.bPlayFadeIn = true
  self.bUseBirdEffect = true
  self.TransitionStyleID = _SP.DataManager.DataEnumTypeConfig.ETransitionWidgetStyle.BlackBoard
  self.FadeInDuration = 0.2
  self.bCombatFailure = false
  self.bDirectlyTransmit = false
  self.bTransmitToSubLevel = false
  self.TargetMapID = -1
  self._pending_request = nil
  self._pending_requests = {}
  self._pending_frame = -1
  self._frame_PushRequest = false
  self.TeleportArriveAudioID = nil
  self.GameplaySystemPre = false
  self.TransmitRequestNum = 0
end

function s_CSM_TS_TransmitSystem:OnClear()
  self.PendingSavePoint = nil
  self.SavePointChairExit = nil
  self.GameplaySystemHandle = nil
  if self.bTransmitting then
    if nil ~= self.CurrentSwitcher then
      self.CurrentSwitcher:OnUnInitialize()
      self.CurrentSwitcher = nil
    end
    self.bDirectlyTransmit = false
    self.bTransmitting = false
    self.GameplaySystemPre = false
    self.bCombatFailure = false
    self.bTransmitToSubLevel = false
    self.TargetMapID = -1
    self.TeleportArriveAudioID = nil
    _SP.LoadManager:SetAsyncLoadType(_SP.LoadManager.DataManagerConfig.TimingType.Normal)
    self.TransmittingUseTime = -1
    local TransmitSystemUE = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPTransmitSystem.StaticClass())
    if TransmitSystemUE then
      TransmitSystemUE:OnClear()
    end
  end
end

function s_CSM_TS_TransmitSystem:ParseTransmitOpts(opts)
  self.bPlayFadeIn = nil == opts or opts.bPlayFadeIn ~= false
  self.CameraResetMode = nil ~= opts and opts.CameraResetMode or UE.ECameraResetMode.ResetAndClearBlend
  self.bCombatFailure = nil ~= opts and opts.bCombatFailure == true
  self.bUseBirdEffect = nil == opts or false ~= opts.bUseBirdEffect
  self.TransitionStyleID = self.bUseBirdEffect and _SP.DataManager.DataEnumTypeConfig.ETransitionWidgetStyle.Bird or _SP.DataManager.DataEnumTypeConfig.ETransitionWidgetStyle.BlackBoard
  if nil ~= opts and nil ~= opts.TransitionStyleID then
    self.TransitionStyleID = opts.TransitionStyleID
  end
  if opts and opts.FadeInDuration then
    self.FadeInDuration = opts.FadeInDuration
  end
  self.BroadcastState = opts and opts.BroadcastState
end

function s_CSM_TS_TransmitSystem:OnRequestTransmit(InRequestDataIndex)
  if self.bTransmitting then
    _SP.Logger.LogWarn(string.format("s_CSM_TS_TransmitSystem:OnRequestTransmit is bTransmitting, Index:%d", InRequestDataIndex or -1))
    return
  end
  local TransmitSystemUE = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPTransmitSystem.StaticClass())
  if not TransmitSystemUE then
    _SP.Logger.LogWarn(string.format("s_CSM_TS_TransmitSystem:OnRequestTransmit TransmitSystemUE is null, Index:%d", InRequestDataIndex or -1))
    return
  end
  local TargetTransform = TransmitSystemUE:GetTransmitRequestTransform(InRequestDataIndex)
  local bFindeFeetBase = TransmitSystemUE:GetTransmitRequestFindFeetBase(InRequestDataIndex)
  local CameraResetMode = TransmitSystemUE:GetTransmitRequestCameraResetMode(InRequestDataIndex)
  local TransmitRequestType = TransmitSystemUE:GetTransmitRequestType(InRequestDataIndex)
  if TransmitRequestType == UE.ESPTransmitRequestType.OnlyTransmit then
    local request = {
      reqType = TransmitReqType.ByShort,
      args = {
        TargetTransform,
        bFindeFeetBase,
        CameraResetMode,
        nil
      }
    }
    self:_ExecutePendingRequest(request)
    return
  end
  local transmitOpts = {
    bPlayFadeIn = TransmitRequestType == UE.ESPTransmitRequestType.WithFadeIn,
    CameraResetMode = CameraResetMode
  }
  self:TransmitByTransform(TargetTransform, transmitOpts)
end

function s_CSM_TS_TransmitSystem:CallDirectlyTransmit(InUETransform, bFindFeetBase, CameraResetMode, bMaintainMovement)
  if self.bTransmitting then
    _SP.Logger.LogWarn("[Directly] s_CSM_TS_TransmitSystem:CallDirectlyTransmit is bTransmitting")
    return
  end
  local TransmitSystemUE = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPTransmitSystem.StaticClass())
  if TransmitSystemUE then
    TransmitSystemUE:PrepareTransmit(InUETransform, bFindFeetBase, CameraResetMode, true == bMaintainMovement)
    _SP.LoadManager:SetAsyncLoadType(_SP.LoadManager.DataManagerConfig.TimingType.LoadTransmit)
    self.bDirectlyTransmit = true
    self.bPlayFadeIn = false
    self.bTransmitting = true
    self.TransmittingUseTime = 10
    TransmitSystemUE:DirectlyTransmitWithPreparedData()
  end
end

function s_CSM_TS_TransmitSystem:DirectlyTransmit(InUETransform, bFindFeetBase, CameraResetMode, bMaintainMovement)
  if self.bTransmitting then
    _SP.Logger.LogWarn(string.format("s_CSM_TS_TransmitSystem:DirectlyTransmit is bTransmitting"))
    return
  end
  self:_SetPendingRequest(TransmitReqType.ByDirectly, InUETransform, bFindFeetBase, CameraResetMode, bMaintainMovement)
end

function s_CSM_TS_TransmitSystem:PrepareTransmit()
  if self.bTransmitting then
    _SP.Logger.LogWarn(string.format("s_CSM_TS_TransmitSystem:PrepareTransmit is bTransmitting"))
    return
  end
  local GameplaySystemDispatcher = self.ParentSubModule.MainModule:GetSubModule("GameplaySystemDispatcher")
  if GameplaySystemDispatcher then
    self:StartTransmit(self.SpawnTransform, self.bFindFeetBase)
  end
end

function s_CSM_TS_TransmitSystem:ExitGamplaySystem()
  _SP.Logger.Log("s_CSM_TS_TransmitSystem:ExitGamplaySystem")
  if self.GameplaySystemHandle then
    self.GameplaySystemHandle:OnSystemActiveFinished()
    self.GameplaySystemHandle:TryExit()
  end
end

function s_CSM_TS_TransmitSystem:StartTransmit(Transform, FindFeetBase)
  if self.bTransmitting then
    _SP.Logger.LogWarn(string.format("s_CSM_TS_TransmitSystem:StartTransmit is bTransmitting"))
    return
  end
  local TransmitSystemUE = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPTransmitSystem.StaticClass())
  if TransmitSystemUE then
    _SP.LoadManager:SetAsyncLoadType(_SP.LoadManager.DataManagerConfig.TimingType.LoadTransmit)
    TransmitSystemUE:PrepareTransmit(Transform, FindFeetBase, self.CameraResetMode, false)
    self.bTransmitting = true
    self.TransmittingUseTime = 10
  end
end

function s_CSM_TS_TransmitSystem:OnDirectlyTransmitFinish()
  if not self.bDirectlyTransmit then
    return
  end
  self:OnTransmitFinish()
end

function s_CSM_TS_TransmitSystem:OnTransmitFinish()
  _SP.Logger.LogWithGFrameNumber("s_CSM_TS_TransmitSystem:OnTransmitFinish")
  if self.CurrentSwitcher ~= nil then
    self.CurrentSwitcher:OnUnInitialize()
    self.CurrentSwitcher = nil
  end
  if self.bTransmitToSubLevel then
    self:NotifyTransmitSubLevelFinsihToWorldRegion()
  end
  local TransmitSystemUE = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPTransmitSystem.StaticClass())
  if TransmitSystemUE then
    TransmitSystemUE:TruelyEndTrasmit()
  end
  self.bDirectlyTransmit = false
  self.bTransmitting = false
  self.GameplaySystemPre = false
  self.bTransmitToSubLevel = false
  self.TargetMapID = -1
  _SP.LoadManager:SetAsyncLoadType(_SP.LoadManager.DataManagerConfig.TimingType.Normal)
  self.TransmittingUseTime = -1
  local SavePoint = self.PendingSavePoint
  self.PendingSavePoint = nil
  if self.OnTransmitFinishWithData then
    self.OnTransmitFinishWithData:Broadcast(self._last_transmit_data)
  end
  self._last_transmit_data = nil
  if self.bCombatFailure == true then
    local RoleManager = self.ParentSubModule.MainModule.SubModules.RoleManager
    if RoleManager then
      RoleManager:TryTeamDie(false)
    end
    self.bCombatFailure = false
  end
  self:PlayGameEffect(SavePoint)
end

function s_CSM_TS_TransmitSystem:RegisterOnTransmitFinishWithData(Target, Func)
  if self.OnTransmitFinishWithData then
    return self.OnTransmitFinishWithData:Register(Target, Func)
  end
end

function s_CSM_TS_TransmitSystem:UnRegisterOnTransmitFinishWithData(BindID)
  if self.OnTransmitFinishWithData then
    self.OnTransmitFinishWithData:UnRegister(BindID)
  end
end

function s_CSM_TS_TransmitSystem:RegisterOnTransmitStart(Target, Func)
  if self.OnTransmitStart then
    return self.OnTransmitStart:Register(Target, Func)
  end
end

function s_CSM_TS_TransmitSystem:UnRegisterOnTransmitStart(BindID)
  if self.OnTransmitStart then
    self.OnTransmitStart:UnRegister(BindID)
  end
end

function s_CSM_TS_TransmitSystem:MakeTransmitSwitcher()
  local TransmitSwitcher = _SP.MakeClass("CommonSubModule/SubModule_TransmitSystem/ModuleSystem/s_CSM_TS_TransmitSwitcher").New()
  TransmitSwitcher:OnInitialize(self.OnTransmitFinish, self, self.ParentSubModule)
  self.CurrentSwitcher = TransmitSwitcher
end

function s_CSM_TS_TransmitSystem:NotifyTransmitSubLevelFinsihToWorldRegion()
  local WorldRegionModule = self.ParentSubModule:GetOtherSubModule("WorldRegionModule")
  WorldRegionModule:UpdateMapIDByTransmitFinish(self.TargetMapID)
end

function s_CSM_TS_TransmitSystem:OnTransmitSwitchBreakOut(BreakOutReason)
  self.PendingSavePoint = nil
  _SP.Logger.Log("s_CSM_TS_TransmitSystem:OnTransmitSwitchBreakOut start")
  _SP.Logger.LogWithGFrameNumber("s_CSM_TS_TransmitSystem:OnTransmitSwitchBreakOut BreakOutReason : %s", tostring(BreakOutReason))
  if nil ~= self.CurrentSwitcher then
    self.CurrentSwitcher:OnUnInitialize()
    self.CurrentSwitcher = nil
  end
  _SP.Logger.Log("s_CSM_TS_TransmitSystem:OnTransmitSwitchBreakOut ends")
  local WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
  if WorldRegionModule then
    WorldRegionModule:RefreshPlayerClosedLIState()
  end
end

function s_CSM_TS_TransmitSystem:TransmitByID(TransmitID, opts)
  if nil == TransmitID then
    _SP.Logger.LogWarn(string.format("s_CSM_TS_TransmitSystem:TransmitByID is nil"))
    return false
  end
  if self.bTransmitting then
    _SP.Logger.LogWarn(string.format("[ByID] s_CSM_TS_TransmitSystem:TransmitByID is bTransmitting, ID:%d", TransmitID or -1))
    return false
  end
  local FunctionNPCModule = self.ParentSubModule:GetOtherSubModule("FunctionalNPCModule")
  if not FunctionNPCModule:IsIDValid(TransmitID) then
    _SP.Logger.LogWarn(string.format("s_CSM_TS_TransmitSystem:TransmitByID, TransmitID %d is not invalid", TransmitID))
    return false
  end
  local NPCType = FunctionNPCModule:GetFunctionNPCType(TransmitID)
  if NPCType ~= FunctionalNPCType.SavePoint and NPCType ~= FunctionalNPCType.TeleportPoint then
    _SP.Logger.LogWarn(string.format("s_CSM_TS_TransmitSystem:TransmitByID, TransmitID %d is not valid type: %d", TransmitID, NPCType))
    return false
  end
  local LocationPointModule = self.ParentSubModule:GetOtherSubModule("LocationPointModule")
  if not LocationPointModule:CheckTransmitPointUnLockState(TransmitID, NPCType) then
    _SP.Logger.Log(string.format("s_CSM_TS_TransmitSystem:TransmitByID, TransmitID %d is locked", TransmitID))
    return false
  end
  local TargetMapID = LocationPointModule:GetMapIDFromTransmitPoint(TransmitID, NPCType)
  if not TargetMapID then
    _SP.Logger.LogWarn(string.format("s_CSM_TS_TransmitSystem:TransmitByID, TransmitID %d has no valid map ID", TransmitID))
    return false
  end
  local WorldRegionModule = self.ParentSubModule:GetOtherSubModule("WorldRegionModule")
  local WorldID = WorldRegionModule:GetHostWorldID(TargetMapID)
  local CurrentWorldID = WorldRegionModule:GetCurrentHostWorldID()
  if WorldID == CurrentWorldID then
    _SP.Logger.Log(string.format("[ByID] s_CSM_TS_TransmitSystem:TransmitByID pending, ID:%d, NewWorldID : %d, CurrentWorldID : %d", TransmitID, WorldID, CurrentWorldID))
    self:_SetPendingRequest(TransmitReqType.ByID, TransmitID, opts)
  else
    _SP.Logger.Log(string.format("[ByID] s_CSM_TS_TransmitSystem:TransmitByID TravelToTransmitID, ID:%d, NewWorldID : %d, CurrentWorldID : %d", TransmitID, WorldID, CurrentWorldID))
    WorldRegionModule:TravelToTransmitID(TransmitID)
  end
  return true
end

function s_CSM_TS_TransmitSystem:TransmitToSubLevelByMapID(TransmitMapID, opts)
  if self.bTransmitting then
    _SP.Logger.LogWarn(string.format("[ByMapID] s_CSM_TS_TransmitSystem:TransmitToSubLevelByMapID is bTransmitting, MapID:%d", TransmitMapID or -1))
    return false
  end
  local WorldRegionModule = self.ParentSubModule:GetOtherSubModule("WorldRegionModule")
  local WorldID = WorldRegionModule:GetWorldID(TransmitMapID)
  local CurrentWorldID = WorldRegionModule:GetCurrentWorldID()
  if WorldID == CurrentWorldID then
    _SP.Logger.Log(string.format("[ByMapID] s_CSM_TS_TransmitSystem:TransmitToSubLevelByMapID pending, MapID:%d", TransmitMapID))
    self:_SetPendingRequest(TransmitReqType.ByMapID, TransmitMapID, opts)
  else
    _SP.Logger.LogWarn(string.format("[ByMapID] s_CSM_TS_TransmitSystem:TransmitToSubLevelByMapID, MapID:%d is not in current world:%d", TransmitMapID, CurrentWorldID))
  end
end

function s_CSM_TS_TransmitSystem:RealTransmitByID(TransmitID, opts)
  local FunctionNPCModule = self.ParentSubModule:GetOtherSubModule("FunctionalNPCModule")
  if not FunctionNPCModule:IsIDValid(TransmitID) then
    _SP.Logger.LogWarn(string.format("s_CSM_TS_TransmitSystem:RealTransmitByID, TransmitID %d is not invalid", TransmitID))
    return false
  end
  local NPCType = FunctionNPCModule:GetFunctionNPCType(TransmitID)
  if NPCType ~= FunctionalNPCType.SavePoint and NPCType ~= FunctionalNPCType.TeleportPoint then
    _SP.Logger.LogWarn(string.format("s_CSM_TS_TransmitSystem:RealTransmitByID, TransmitID %d is not valid type: %d", TransmitID, NPCType))
    return false
  end
  local LocationPointModule = self.ParentSubModule:GetOtherSubModule("LocationPointModule")
  if not LocationPointModule:CheckTransmitPointUnLockState(TransmitID, NPCType) then
    _SP.Logger.LogWarn(string.format("s_CSM_TS_TransmitSystem:RealTransmitByID, TransmitID %d is locked", TransmitID))
    return false
  end
  self.TeleportArriveAudioID = nil
  if NPCType == FunctionalNPCType.TeleportPoint then
    local TeleportPointSystem = LocationPointModule:GetSubModuleSystem("TeleportPoint")
    if TeleportPointSystem then
      self.TeleportArriveAudioID = TeleportPointSystem:GetArriveAudioIDFromTeleportPoint(TransmitID)
    end
  end
  self.bFindFeetBase = false
  self.SpawnTransform = LocationPointModule:GetTransformFromTransmitPoint(TransmitID, NPCType)
  if nil == self.SpawnTransform then
    _SP.Logger.LogWarn(string.format("s_CSM_TS_TransmitSystem:RealTransmitByID, TransmitID %d is invalid transform", TransmitID))
    return false
  end
  if NPCType == FunctionalNPCType.SavePoint then
    local SavePointSystem = LocationPointModule:GetSubModuleSystem("SavePoint")
    local Instance = SavePointSystem.SavePointInstanceTable[TransmitID]
    local Template = Instance and SavePointSystem.SavePointTemplateTable[Instance.TemplateID]
    local SavePoint = {
      id = TransmitID,
      transform = self.SpawnTransform,
      gameEffectID = Template and Template.LoginGameEffectID,
      gameEffectLength = Template and Template.LoginGameEffectLength
    }
    self.PendingSavePoint = SavePoint
    local RoleManager = self:GetOtherSubModule("RoleManager")
    if RoleManager and SavePoint.gameEffectID and SavePoint.gameEffectLength then
      RoleManager:RequestObserveGameEffectPreload(SavePoint.gameEffectID)
    end
    _SP.Logger.LogWithGFrameNumber("[Transmit][SavePointGetUp] Prepare ID=%s Target=%s GE=%s CombatFailure=%s", tostring(TransmitID), tostring(SavePoint.transform), tostring(SavePoint.gameEffectID), tostring(nil ~= opts and opts.bCombatFailure == true))
  end
  self:ParseTransmitOpts(opts)
  self:MakeTransmitSwitcher()
end

function s_CSM_TS_TransmitSystem:RealTransmitToSubLevelByMapID(TransmitMapID, opts)
  local WorldRegionModule = self.ParentSubModule:GetOtherSubModule("WorldRegionModule")
  local TargetMapData = WorldRegionModule:GetMapDataForID(TransmitMapID)
  if nil == TargetMapData then
    _SP.Logger.LogWarn(string.format("s_CSM_TS_TransmitSystem:RealTransmitToSubLevelByMapID, TransmitMapID %d is not invalid", TransmitMapID))
    return
  end
  self.SpawnTransform = _SP.TypeConversion.NewTransform(TargetMapData.DefaultPos, TargetMapData.DefaultRot)
  self.TargetMapID = TransmitMapID
  self:ParseTransmitOpts(opts)
  self.bFindFeetBase = false
  self.bTransmitToSubLevel = true
  self:MakeTransmitSwitcher()
end

function s_CSM_TS_TransmitSystem:TransmitByTransform(InUETransform, opts)
  if self.bTransmitting then
    _SP.Logger.LogWarn("[ByTransform] s_CSM_TS_TransmitSystem:TransmitByTransform is bTransmitting")
    return false
  end
  _SP.Logger.Log("[ByTransform] s_CSM_TS_TransmitSystem:TransmitByTransform pending")
  self:_SetPendingRequest(TransmitReqType.ByTransform, InUETransform, opts)
  return true
end

function s_CSM_TS_TransmitSystem:_SetPendingRequest(reqType, ...)
  local currentFrame = _SP.GEnv.GameFrameNumber
  if self._pending_request ~= nil and self._pending_frame == currentFrame then
    _SP.Logger.Log(string.format("s_CSM_TS_TransmitSystem:_SetPendingRequest same-frame [%s] dropped, replaced by [%s]", TransmitReqTypeName[self._pending_request.reqType], TransmitReqTypeName[reqType]))
  end
  self.TransmitRequestNum = self.TransmitRequestNum + 1
  local request = {
    reqType = reqType,
    args = {
      ...
    }
  }
  if reqType ~= TransmitReqType.ByDirectly then
    local TargetTransform = self:_GetTargetTransformForRequest(request)
    local bIsShortDistanceTransmit = self:_IsShortDistanceTransmit(request, TargetTransform)
    if not bIsShortDistanceTransmit then
      local GameplaySystemDispatcher = self.ParentSubModule.MainModule:GetSubModule("GameplaySystemDispatcher")
      if GameplaySystemDispatcher then
        if GameplaySystemDispatcher:CheckIsExclusivityStartedAndQueue("TransmitSystem TryPushRequest") then
          return
        end
        self._frame_PushRequest = true
        self._pending_requests[self.TransmitRequestNum] = request
        _SP.Logger.Log(string.format("s_CSM_TS_TransmitSystem:_SetPendingRequest frame push request [%s]", TransmitReqTypeName[reqType]))
        local Params = {
          TransmitRequestNum = self.TransmitRequestNum,
          FrameNumber = currentFrame
        }
        GameplaySystemDispatcher:PushRequest(_SP.SystemFunctionController.Config.SystemFunctionType.Transmit, Params)
      end
    end
  end
  self._pending_request = request
  self._pending_frame = currentFrame
end

function s_CSM_TS_TransmitSystem:_GetTargetTransformForRequest(req)
  if req.reqType == TransmitReqType.ByID then
    local TransmitID = req.args[1]
    local FunctionNPCModule = self.ParentSubModule:GetOtherSubModule("FunctionalNPCModule")
    if not FunctionNPCModule then
      _SP.Logger.LogError("s_CSM_TS_TransmitSystem:_GetTargetTransformForRequest FunctionNPCModule is nil")
      return nil
    end
    local NPCType = FunctionNPCModule:GetFunctionNPCType(TransmitID)
    local LocationPointModule = self.ParentSubModule:GetOtherSubModule("LocationPointModule")
    if not LocationPointModule then
      _SP.Logger.LogError("s_CSM_TS_TransmitSystem:_GetTargetTransformForRequest LocationPointModule is nil")
      return nil
    end
    return LocationPointModule:GetTransformFromTransmitPoint(TransmitID, NPCType)
  elseif req.reqType == TransmitReqType.ByTransform or req.reqType == TransmitReqType.ByDirectly or req.reqType == TransmitReqType.ByShort then
    return req.args[1]
  elseif req.reqType == TransmitReqType.ByMapID then
    local TransmitMapID = req.args[1]
    local WorldRegionModule = self.ParentSubModule:GetOtherSubModule("WorldRegionModule")
    if not WorldRegionModule then
      _SP.Logger.LogError("s_CSM_TS_TransmitSystem:_GetTargetTransformForRequest WorldRegionModule is nil")
      return nil
    end
    local TargetMapData = WorldRegionModule:GetMapDataForID(TransmitMapID)
    if TargetMapData then
      return _SP.TypeConversion.NewTransform(TargetMapData.DefaultPos, TargetMapData.DefaultRot)
    end
  end
  return nil
end

function s_CSM_TS_TransmitSystem:_IsShortDistanceTransmit(req, TargetTransform)
  if nil == TargetTransform then
    return false
  end
  if req.reqType == TransmitReqType.ByMapID then
    return false
  end
  if req.reqType == TransmitReqType.ByShort then
    return true
  end
  if req.reqType == TransmitReqType.ByID or req.reqType == TransmitReqType.ByTransform then
    local opts = req.args[2]
    local bPlayFadeIn = nil ~= opts and opts.bPlayFadeIn ~= false or nil == opts
    local bCombatFailure = nil ~= opts and opts.bCombatFailure == true
    if bPlayFadeIn or bCombatFailure then
      return false
    end
  end
  local TransmitSystemUE = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPTransmitSystem.StaticClass())
  local IsWPWorld = TransmitSystemUE and TransmitSystemUE:IsWPWorld()
  if IsWPWorld then
    local IsSewerReady = true
    local SewerRegionModule = self.ParentSubModule:GetOtherSubModule("SewerRegionModule")
    if SewerRegionModule then
      IsSewerReady = SewerRegionModule:CheckTransformReady(TargetTransform)
    end
    local IsWPRead = TransmitSystemUE:IsLocationStreamingCompletedInWP(TargetTransform)
    return IsWPRead and IsSewerReady
  else
    local SubLevelStreaming = self.ParentSubModule:GetOtherSubModule("SubLevelStreaming")
    if SubLevelStreaming then
      return SubLevelStreaming:CheckTransformReady(TargetTransform)
    end
    return true
  end
end

function s_CSM_TS_TransmitSystem:_ExecutePendingRequest(req)
  self.PendingSavePoint = nil
  if self.SavePointChairExit then
    self:UpdateSavePointChairExit(0, true)
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_TS_TransmitSystem:_ExecutePendingRequest type:[%s]", TransmitReqTypeName[req.reqType])
  if self.OnTransmitStart then
    self.OnTransmitStart:Broadcast()
  end
  local TargetTransform = self:_GetTargetTransformForRequest(req)
  self:_ReqCheckTeleport(req, TargetTransform)
  self.BroadcastState = nil
  if req.reqType == TransmitReqType.ByID or req.reqType == TransmitReqType.ByTransform then
    self:ParseTransmitOpts(req.args[2])
  end
  self._last_transmit_data = {
    reqType = req.reqType,
    targetTransform = TargetTransform,
    transmitID = req.reqType == TransmitReqType.ByID and req.args[1] or nil
  }
  if self:_IsShortDistanceTransmit(req, TargetTransform) then
    _SP.Logger.LogWithGFrameNumber("[%s] s_CSM_TS_TransmitSystem:_ExecutePendingRequest short-distance -> FastTransmitByTransform", TransmitReqTypeName[req.reqType])
    self._last_transmit_data.bShortDistance = true
    self.CheckTeleportContext = nil
    local FindFeetBase = false
    local ShortCameraResetMode = self.CameraResetMode
    local ShortMaintainMovement = false
    if req.reqType == TransmitReqType.ByDirectly or req.reqType == TransmitReqType.ByShort then
      FindFeetBase = req.args[2]
      ShortCameraResetMode = req.args[3]
      ShortMaintainMovement = req.args[4] == true
    end
    self:FastTransmitByTransform(TargetTransform, FindFeetBase, ShortCameraResetMode, ShortMaintainMovement)
    return
  end
  if req.reqType == TransmitReqType.ByID then
    self:RealTransmitByID(req.args[1], req.args[2])
  elseif req.reqType == TransmitReqType.ByTransform then
    local InUETransform = req.args[1]
    local WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
    if nil ~= WorldRegionModule then
      self.TargetMapID = WorldRegionModule:GetCurrentMapID()
    end
    self.SpawnTransform = InUETransform
    self.bFindFeetBase = true
    self:MakeTransmitSwitcher()
  elseif req.reqType == TransmitReqType.ByMapID then
    self:RealTransmitToSubLevelByMapID(req.args[1], req.args[2])
  elseif req.reqType == TransmitReqType.ByDirectly then
    self:CallDirectlyTransmit(req.args[1], req.args[2], req.args[3], req.args[4])
  end
end

function s_CSM_TS_TransmitSystem:_ReqCheckTeleport(req, TargetTransform)
  self.CheckTeleportContext = nil
  if not _SP.NetWork:IsNetMode() or nil == TargetTransform then
    return
  end
  local bIsTeleportPoint = false
  if req.reqType == TransmitReqType.ByID then
    local FunctionNPCModule = self.ParentSubModule:GetOtherSubModule("FunctionalNPCModule")
    bIsTeleportPoint = FunctionNPCModule:GetFunctionNPCType(req.args[1]) == FunctionalNPCType.TeleportPoint
  end
  local Location = TargetTransform.Translation
  local body = {
    teleport_id = bIsTeleportPoint and req.args[1] or 0,
    location = _SP.TypeConversion.NewProtoVector3Int(Location.X, Location.Y, Location.Z)
  }
  if bIsTeleportPoint then
    self.CheckTeleportContext = {
      reqType = req.reqType,
      body = body,
      bAckReceived = false,
      bWaitingGSD = false,
      result = 0
    }
  end
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_REQ_CHECK_TELEPORT, body, false)
  _SP.Logger.LogWithGFrameNumber("s_CSM_TS_TransmitSystem:_ReqCheckTeleport teleport_id:%s type:%s wait:%s", tostring(body.teleport_id), tostring(req.reqType), tostring(bIsTeleportPoint))
end

function s_CSM_TS_TransmitSystem:_ShouldWaitCheckTeleport()
  return self.CurrentSwitcher ~= nil and nil ~= self.CheckTeleportContext and self.CheckTeleportContext.reqType == TransmitReqType.ByID
end

function s_CSM_TS_TransmitSystem:_OnCheckTeleportPassed()
  self.CheckTeleportContext = nil
  if nil ~= self.CurrentSwitcher and type(self.CurrentSwitcher.OnFadeInSwitchOver) == "function" then
    self.CurrentSwitcher:OnFadeInSwitchOver()
  end
end

function s_CSM_TS_TransmitSystem:Rsp_OnCheckTeleport(Msg)
  local CheckTeleportContext = self.CheckTeleportContext
  if nil == CheckTeleportContext or nil == Msg or CheckTeleportContext.reqType ~= TransmitReqType.ByID then
    return
  end
  CheckTeleportContext.bAckReceived = true
  CheckTeleportContext.result = Msg.result
  _SP.Logger.LogWithGFrameNumber("s_CSM_TS_TransmitSystem:Rsp_OnCheckTeleport teleport_id:%s type:%s result:%s", tostring(Msg.teleport_id), tostring(CheckTeleportContext.reqType), tostring(Msg.result))
  if 0 == Msg.result and CheckTeleportContext.bWaitingGSD then
    self:_OnCheckTeleportPassed()
  end
end

function s_CSM_TS_TransmitSystem:OnNetEstablish_ResendCheckTeleport()
  local CheckTeleportContext = self.CheckTeleportContext
  if nil == CheckTeleportContext or CheckTeleportContext.reqType ~= TransmitReqType.ByID then
    return
  end
  if CheckTeleportContext.bAckReceived or nil == self.CurrentSwitcher then
    return
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_TS_TransmitSystem:OnNetEstablish_ResendCheckTeleport teleport_id:%s", tostring(CheckTeleportContext.body.teleport_id))
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_REQ_CHECK_TELEPORT, CheckTeleportContext.body, false)
end

function s_CSM_TS_TransmitSystem:_CancelTransmitByCheck(InResult)
  self.PendingSavePoint = nil
  _SP.Logger.LogWithGFrameNumber("s_CSM_TS_TransmitSystem:_CancelTransmitByCheck result:%s", tostring(InResult))
  if nil ~= self.CurrentSwitcher then
    self.CurrentSwitcher:OnUnInitialize()
    self.CurrentSwitcher = nil
  end
  local TransmitSystemUE = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPTransmitSystem.StaticClass())
  if TransmitSystemUE then
    TransmitSystemUE:TruelyEndTrasmit()
  end
  _SP.LoadManager:SetAsyncLoadType(_SP.LoadManager.DataManagerConfig.TimingType.Normal)
  self:ExitGamplaySystem()
  self.CheckTeleportContext = nil
  self.GameplaySystemPre = false
  self.bTransmitting = false
  self.bDirectlyTransmit = false
  self.bTransmitToSubLevel = false
  self.TargetMapID = -1
  self.TransmittingUseTime = -1
  local WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
  if WorldRegionModule then
    WorldRegionModule:RefreshPlayerClosedLIState()
  end
  if self.OnTransmitFinishWithData then
    self.OnTransmitFinishWithData:Broadcast(self._last_transmit_data)
  end
  self._last_transmit_data = nil
  _SP.UIManager:ShowToastWidget(_SP.NetWork:GetErrorMessage(InResult))
end

function s_CSM_TS_TransmitSystem:FastTransmitByTransform(InUETransform, FindFeetBase, CameraResetMode, bMaintainMovement)
  if self.bTransmitting then
    _SP.Logger.LogWarn("[FastTrans] s_CSM_TS_TransmitSystem:FastTransmitByTransform is bTransmitting")
    return false
  end
  local TransmitSystemUE = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPTransmitSystem.StaticClass())
  if not TransmitSystemUE then
    _SP.Logger.LogWarn("[FastTrans] s_CSM_TS_TransmitSystem:FastTransmitByTransform TransmitSystemUE is nil")
    return false
  end
  _SP.Logger.LogWithGFrameNumber("[FastTrans] s_CSM_TS_TransmitSystem:FastTransmitByTransform start")
  TransmitSystemUE:PrepareTransmit(InUETransform, true == FindFeetBase, CameraResetMode or self.CameraResetMode, true == bMaintainMovement)
  _SP.LoadManager:SetAsyncLoadType(_SP.LoadManager.DataManagerConfig.TimingType.LoadTransmit)
  self.bDirectlyTransmit = true
  self.bPlayFadeIn = false
  self.bTransmitting = true
  self.TransmittingUseTime = 10
  TransmitSystemUE:ImmediateTransmitWithPreparedData()
  return true
end

function s_CSM_TS_TransmitSystem:OnGameSystemActivePrepare(Params, OutActivePrepareParams)
  if nil ~= Params[1] then
    local LastFrameNumber = Params[1].FrameNumber
    local TransmitRequestNum = Params[1].TransmitRequestNum
    if nil ~= TransmitRequestNum then
      local Req = self._pending_requests[TransmitRequestNum]
      if nil ~= Req then
        _SP.Logger.LogWithGFrameNumber("s_CSM_TS_TransmitSystem:OnGameSystemActivePrepare TryExecute")
        self.GameplaySystemPre = true
        self:_ExecutePendingRequest(Req)
      elseif nil ~= self._pending_request and self._pending_frame == LastFrameNumber then
        _SP.Logger.LogWithGFrameNumber("s_CSM_TS_TransmitSystem:OnGameSystemActivePrepare TryExecute")
        self.GameplaySystemPre = true
        self:_ExecutePendingRequest(self._pending_request)
        self._pending_request = nil
        self._pending_frame = -1
      end
      self._pending_requests[TransmitRequestNum] = nil
    end
  end
  OutActivePrepareParams.PlayFadeIn = self.bPlayFadeIn
  if self.bPlayFadeIn then
    OutActivePrepareParams.TransitionStyleID = self.TransitionStyleID
  end
  if self.bPlayFadeIn and self.TransitionStyleID ~= _SP.DataManager.DataEnumTypeConfig.ETransitionWidgetStyle.Bird then
    OutActivePrepareParams.FadeInDuration = self.FadeInDuration
  end
  OutActivePrepareParams.EnterWorldState = UE.EWorldState.EWS_Transmit
  if not self.GameplaySystemPre and nil ~= self.CurrentSwitcher and nil ~= self.CurrentSwitcher.OnBeforeFadeInOver and type(self.CurrentSwitcher.OnBeforeFadeInOver) == "function" then
    self.CurrentSwitcher:OnBeforeFadeInOver()
  end
end

function s_CSM_TS_TransmitSystem:OnGameSystemActiveStart(Params)
  _SP.Logger.Log(string.format("s_CSM_TS_TransmitSystem:OnGameSystemActiveStart"))
  self.bGameplaySystemActiveStart = true
  if self:_ShouldWaitCheckTeleport() then
    local CheckTeleportContext = self.CheckTeleportContext
    if not CheckTeleportContext.bAckReceived then
      CheckTeleportContext.bWaitingGSD = true
      self.TransmittingUseTime = -1
      _SP.Logger.LogWithGFrameNumber("s_CSM_TS_TransmitSystem:OnGameSystemActiveStart waiting check teleport, teleport_id:%s", tostring(CheckTeleportContext.body.teleport_id))
      return
    end
    if 0 == CheckTeleportContext.result then
      self:_OnCheckTeleportPassed()
    end
    return
  end
  if self.CurrentSwitcher ~= nil and nil ~= self.CurrentSwitcher.OnFadeInSwitchOver and type(self.CurrentSwitcher.OnFadeInSwitchOver) == "function" then
    self.CurrentSwitcher:OnFadeInSwitchOver()
  end
end

function s_CSM_TS_TransmitSystem:OnGameSystemDeActivePrepare(Params, OutDeActivePrepareParams)
  OutDeActivePrepareParams.PlayFadeIn = false
  OutDeActivePrepareParams.LeaveWorldState = UE.EWorldState.EWS_Transmit
  OutDeActivePrepareParams.FadeInDuration = 0.2
end

function s_CSM_TS_TransmitSystem:OnGameSystemDeActiveStart(Params)
  _SP.Logger.Log(string.format("s_CSM_TS_TransmitSystem:OnGameSystemDeActiveStart"))
  self.bGameplaySystemActiveStart = false
  if self.GameplaySystemHandle ~= nil then
    self.GameplaySystemHandle:OnSystemDeActiveFinished()
  end
end

function s_CSM_TS_TransmitSystem:PlaySavePointGetUp(SavePoint)
  local WorldRegion = self:GetOtherSubModule("WorldRegionModule")
  local MapData = WorldRegion and WorldRegion:GetCurrentMapData()
  local ScenarioModule = self:GetOtherSubModule("ScenarioModule")
  local Scenario = ScenarioModule and ScenarioModule:GetSubModuleSystem("ScenarioSys")
  local RoleManager = self:GetOtherSubModule("RoleManager")
  local SkipReason
  if not SavePoint.gameEffectID then
    SkipReason = "NoGameEffect"
  elseif not MapData or 0 == MapData.bManipulateRole then
    SkipReason = "MapNotPlayable"
  elseif Scenario and Scenario.bInGameplaySystemControl then
    SkipReason = "ScenarioControl"
  elseif not RoleManager then
    SkipReason = "NoRoleManager"
  end
  if SkipReason then
    _SP.Logger.LogWithGFrameNumber("[Transmit][SavePointGetUp] ID=%s Route=Skip Reason=%s", tostring(SavePoint.id), SkipReason)
    return
  end
  local CharacterID = RoleManager:GetCurrentCharacterID()
  local SavePointSystem = self:GetOtherSubModule("LocationPointModule"):GetSubModuleSystem("SavePoint")
  local bUseGameEffect, GETransform = SavePointSystem:ResolveSavePointGameEffect(SavePoint.transform)
  if bUseGameEffect and GETransform and SavePoint.gameEffectLength then
    _SP.Logger.LogWithGFrameNumber("[Transmit][SavePointGetUp] ID=%s Role=%s Route=GameEffect GE=%s Target=%s", tostring(SavePoint.id), tostring(CharacterID), tostring(SavePoint.gameEffectID), tostring(GETransform))
    RoleManager:TeleportCurrentCharacter(GETransform, true, UE.ECameraResetMode.None)
    RoleManager:PlayerGetUpFromSavePoint(SavePoint.gameEffectID)
    return
  end
  local bRequested = RoleManager:RequestAutoStandUp(SavePoint.transform)
  local State = UE.USPSystemFunctionLibrary.GetPlayerInteractionState(_SP.OwningGameInstance)
  local bEnteredSitChair = bRequested and State == UE.ECharacterInteractionState.SitChair
  _SP.Logger.LogWithGFrameNumber("[Transmit][SavePointGetUp] ID=%s Role=%s Route=AutoStandUp EnteredSitChair=%s State=%s", tostring(SavePoint.id), tostring(CharacterID), tostring(bEnteredSitChair), tostring(State))
  if bEnteredSitChair then
    self.SavePointChairExit = {
      id = SavePoint.id,
      characterID = CharacterID,
      characterInstID = RoleManager:GetCurrentCharacterInstID(),
      remaining = 1.0
    }
  end
end

function s_CSM_TS_TransmitSystem:UpdateSavePointChairExit(DeltaTime, bNextTransmit)
  local Exit = self.SavePointChairExit
  local RoleManager = self:GetOtherSubModule("RoleManager")
  local CurrentCharacterID = RoleManager and RoleManager:GetCurrentCharacterID()
  local CurrentInstID = RoleManager and RoleManager:GetCurrentCharacterInstID()
  local bRoleChanged = not RoleManager or Exit.characterID ~= CurrentCharacterID or Exit.characterInstID and Exit.characterInstID > 0 and Exit.characterInstID ~= CurrentInstID
  local State = UE.USPSystemFunctionLibrary.GetPlayerInteractionState(_SP.OwningGameInstance)
  if bRoleChanged or State ~= UE.ECharacterInteractionState.SitChair then
    self.SavePointChairExit = nil
    _SP.Logger.LogWithGFrameNumber("[Transmit][SavePointGetUp] ID=%s ExitCancelled Role=%s CurrentRole=%s InstID=%s CurrentInstID=%s State=%s", tostring(Exit.id), tostring(Exit.characterID), tostring(CurrentCharacterID), tostring(Exit.characterInstID), tostring(CurrentInstID), tostring(State))
    return
  end
  Exit.remaining = Exit.remaining - DeltaTime
  if Exit.remaining > 0 and not bNextTransmit then
    return
  end
  self.SavePointChairExit = nil
  RoleManager:TryExitSitChair()
end

function s_CSM_TS_TransmitSystem:PlayGameEffect(SavePoint)
  if SavePoint then
    self:PlaySavePointGetUp(SavePoint)
  end
  if self.TeleportArriveAudioID ~= nil and 0 ~= self.TeleportArriveAudioID then
    _SP.AudioUtil.PlayAudioAt2DSync(self.TeleportArriveAudioID)
    self.TeleportArriveAudioID = nil
  end
end

function s_CSM_TS_TransmitSystem:DebugPlayGameEffect(InGameEffectID)
  if InGameEffectID then
    local RoleManager = self.ParentSubModule.MainModule.SubModules.RoleManager
    if RoleManager then
      RoleManager:PlayerGetUpFromSavePoint(InGameEffectID)
    end
  end
end

function s_CSM_TS_TransmitSystem:GMTransmitByTransform(InTransform)
end

return s_CSM_TS_TransmitSystem
