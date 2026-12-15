local EParameterValueType = {
  Float = 1,
  Vector = 2,
  Rotator = 3
}
local ETeleportState = {
  None = 1,
  CameraBlending = 2,
  Transmitting = 3
}
local MOVE_CHARACTER_DISABLE_REASON = "PuzzleTeleportPlayerStopMoveCharacter"
local s_Common_PuzzleDataSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
s_Common_PuzzleDataSystem.NavUIWidget = "/Game/UI/Common/Atlas/Icon/Navigation_Hud/T_Navigation_Hud_Task_Event.T_Navigation_Hud_Task_Event"

function s_Common_PuzzleDataSystem:OnConstruct()
  self.InstanceUID = nil
  self.bShowCountdownWidget = false
  self.bShowTipWidget = false
  self.TransIndex = nil
  self.RemainingCountdown = -1
  self.OnRefreshCountdownUIEvent = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnRefreshTipUIEvent = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.CoreTickHandle = nil
  self.OnUpdatePuzzleParameterValuesDelegates = {}
  self.ParameterInfoMapping = {}
  self.NavWidgetLUT = {}
  self.FunctionTable = {
    Puzzle_AddNavUI = self.AddNavWidget,
    Puzzle_RemoveNavUI = self.RemoveNavWidget
  }
  self.TeleportState = ETeleportState.None
  self.PendingTeleportTransform = nil
  self.TeleportTickHandle = nil
  self.TransmitFinishHandle = nil
  self.CameraBlendTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self.CameraBlendTimer:Bind(self, self.OnCameraBlendComplete)
  self.TransmitTimeoutTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self.TransmitTimeoutTimer:Bind(self, self.OnTeleportTimeout)
end

function s_Common_PuzzleDataSystem:OnInitialize(WaitingList)
  self.Handle_LeaveState = _SP.WorldStateSystem:RegisterOnWorldStateLeave(self, self.OnLeaveWorldState)
  local PuzzleManager = self.ParentSubModule.SubSystems.PuzzleManager
  self.PuzzlePauseChangedHandle = PuzzleManager.OnPuzzlePauseEvent:Register(self, self.OnPuzzlePauseChanged)
  self.PuzzleCustomEventHandle = PuzzleManager.OnPuzzleTriggerCustomEvent:Register(self, self.OnTriggerCustomEvent)
  self.PuzzleStateChangeHandle = PuzzleManager.OnPuzzleStateChange:Register(self, self.OnPuzzleStateChange)
  self.PuzzleSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPuzzleSystem.StaticClass())
  self.SendPuzzleParametersHandle = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnSendPuzzleParameters, self, self.OnUpdateParameterValues)
  self.NavModule = self:GetOtherSubModule("NavigationSubModule")
  if not self.NavModule then
    _SP.Logger.Log("s_Common_PuzzleDataSystem:OnInitialize, invalid nav module")
  end
end

function s_Common_PuzzleDataSystem:OnUnInitialize()
  self.bShowTipWidget = false
  self.TransIndex = nil
  self.bShowCountdownWidget = false
  self.RemainingCountdown = -1
  if nil ~= self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
  _SP.WorldStateSystem:UnRegisterOnWorldStateLeave(self.Handle_LeaveState)
  self.Handle_LeaveState = nil
  local PuzzleManager = self.ParentSubModule.SubSystems.PuzzleManager
  if PuzzleManager then
    if self.PuzzlePauseChangedHandle then
      PuzzleManager.OnPuzzlePauseEvent:UnRegister(self.PuzzlePauseChangedHandle)
      self.PuzzlePauseChangedHandle = nil
    end
    if self.PuzzleCustomEventHandle then
      PuzzleManager.OnPuzzleTriggerCustomEvent:UnRegister(self.PuzzleCustomEventHandle)
      self.PuzzleCustomEventHandle = nil
    end
    if self.PuzzleStateChangeHandle then
      PuzzleManager.OnPuzzleStateChange:UnRegister(self.PuzzleStateChangeHandle)
      self.PuzzleStateChangeHandle = nil
    end
  end
  if nil ~= self.SendPuzzleParametersHandle then
    _SP.CppEventCenter:UnRegisterCppEvent(self.SendPuzzleParametersHandle)
    self.SendPuzzleParametersHandle = nil
  end
  self:FinishTeleport()
end

function s_Common_PuzzleDataSystem:SetGlobalPause(bIsPause)
  self.bGlobalPaused = bIsPause
end

function s_Common_PuzzleDataSystem:OnTick(DeltaTime)
  if self.bGlobalPaused then
    return
  end
  if self.RemainingCountdown > 0 then
    self.RemainingCountdown = self.RemainingCountdown - DeltaTime
  else
    self:RefreshTimer(self.InstanceUID, -1, false)
  end
end

function s_Common_PuzzleDataSystem:OnLeaveWorldState(fromState, toState)
  if fromState.EWS == UE.EWorldState.EWS_UISystem and toState.EWS ~= UE.EWorldState.EWS_UISystem then
    if self.bShowTipWidget then
      self.OnRefreshTipUIEvent:Broadcast(true, self.TransIndex)
    end
    if self.bShowCountdownWidget then
      self.OnRefreshCountdownUIEvent:Broadcast(true)
    end
  end
end

function s_Common_PuzzleDataSystem:StopPuzzle(InstanceUID)
  if nil == InstanceUID then
    return
  end
  if self.InstanceUID == InstanceUID then
    if self.bShowTipWidget then
      self:SetTipWidget(InstanceUID, false, nil)
    end
    if self.bShowCountdownWidget then
      self:RefreshTimer(InstanceUID, -1, false)
    end
    self.InstanceUID = nil
  end
  local InteractingObjectInstanceID = self.NavWidgetLUT[InstanceUID]
  if nil ~= InteractingObjectInstanceID then
    self:RemoveNavWidgetInternal(InstanceUID, InteractingObjectInstanceID)
  end
end

function s_Common_PuzzleDataSystem:SetTipWidget(InstanceUID, bShowWidget, TransIndex)
  if nil == InstanceUID then
    _SP.Logger.LogWarn("s_Common_PuzzleDataSystem:SetTipWidget, invalid puzzle id")
    return
  end
  if nil ~= self.InstanceUID and self.InstanceUID ~= InstanceUID then
    _SP.Logger.LogWarn("s_Common_PuzzleDataSystem:SetTipWidget, New puzzle id [%d] not equal exist puzzle id [%d]", InstanceUID, self.InstanceUID)
    return
  end
  self.InstanceUID = InstanceUID
  if self.bShowTipWidget ~= bShowWidget or self.TransIndex ~= TransIndex then
    self.bShowTipWidget = bShowWidget
    self.TransIndex = TransIndex
    self.OnRefreshTipUIEvent:Broadcast(bShowWidget, TransIndex)
    if self.bShowTipWidget == false then
      self.TransIndex = nil
    end
  end
end

function s_Common_PuzzleDataSystem:RefreshTimer(InstanceUID, InCountdown, bInShowUI)
  if nil == InstanceUID then
    _SP.Logger.LogWarn("s_Common_PuzzleDataSystem:RefreshTimer, invalid puzzle id")
    return
  end
  if nil ~= self.InstanceUID and self.InstanceUID ~= InstanceUID then
    _SP.Logger.LogWarn("s_Common_PuzzleDataSystem:RefreshTimer, New puzzle id [%d] not equal exist puzzle id [%d]", InstanceUID, self.InstanceUID)
    return
  end
  self.InstanceUID = InstanceUID
  if self.bShowCountdownWidget ~= bInShowUI or self.RemainingCountdown ~= InCountdown then
    self.bShowCountdownWidget = bInShowUI
    if false == bInShowUI then
      InCountdown = -1
    end
    self.RemainingCountdown = InCountdown
    if self.RemainingCountdown > 0 then
      if nil == self.CoreTickHandle then
        self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnTick)
      end
    elseif nil ~= self.CoreTickHandle then
      _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
      self.CoreTickHandle = nil
    end
    self.OnRefreshCountdownUIEvent:Broadcast(bInShowUI)
  end
end

function s_Common_PuzzleDataSystem:GetCountdown()
  return self:HasValidPuzzle() and math.max(self.RemainingCountdown, 0) or 0
end

function s_Common_PuzzleDataSystem:OnPuzzlePauseChanged(InPuzzleInstance, bPause)
  if self.InstanceUID == InPuzzleInstance.InstanceUID then
    local bVisible = not bPause
    if self.bShowTipWidget then
      self.OnRefreshTipUIEvent:Broadcast(bVisible, self.TransIndex)
    end
    if self.bShowCountdownWidget then
      self.OnRefreshCountdownUIEvent:Broadcast(bVisible)
    end
  end
end

function s_Common_PuzzleDataSystem:OnTriggerCustomEvent(EventName, EventParam, PuzzleInstance, InteractingObjectHandle)
  local Function = self.FunctionTable[EventName]
  if Function then
    Function(self, EventParam, PuzzleInstance, InteractingObjectHandle)
  end
end

function s_Common_PuzzleDataSystem:RegisterUpdateParameterValuesEvent(ParameterFunctionType, luaObject, callback)
  local FoundEvent = self.OnUpdatePuzzleParameterValuesDelegates[ParameterFunctionType]
  if not FoundEvent then
    FoundEvent = _SP.DeclarationUtil.LuaMultiCastDelegate()
    self.OnUpdatePuzzleParameterValuesDelegates[ParameterFunctionType] = FoundEvent
  end
  return FoundEvent:Register(luaObject, callback)
end

function s_Common_PuzzleDataSystem:UnregisterUpdateParameterValuesEvent(ParameterFunctionType, bindID)
  local FoundEvent = self.OnUpdatePuzzleParameterValuesDelegates[ParameterFunctionType]
  if not FoundEvent then
    return
  end
  FoundEvent:UnRegister(bindID)
end

function s_Common_PuzzleDataSystem:UpdateParameterValuesMapping(OutUpdatedParameterValuesMap, CacheParameterValuesUE, ParameterValueType, EqualPredicate, ValueConvertFunc)
  local CacheParameterValues = CacheParameterValuesUE:ToTable()
  for _, ParameterValue in ipairs(CacheParameterValues) do
    local ParameterFunction = ParameterValue.ParameterFunction
    local Value = ParameterValue.Value
    local InteractingObjectID = ParameterValue.InteractingObjectID
    local ParameterInfo = self.ParameterInfoMapping[ParameterFunction]
    if not ParameterInfo then
      ParameterInfo = {}
      ParameterInfo.ParameterValueType = ParameterValueType
      ParameterInfo.ValueMapping = {}
      self.ParameterInfoMapping[ParameterFunction] = ParameterInfo
    end
    if ParameterInfo.ParameterValueType ~= ParameterValueType then
      _SP.Logger.LogError("s_Common_PuzzleDataSystem:OnUpdateParameterValues, Invalid parameter value type, ParameterFunction:%d, Parameter Value Type:%d, Update Parameter Value Type: %d", ParameterFunction, ParameterInfo.ParameterValueType, ParameterValueType)
    else
      local ParameterValueMapping = ParameterInfo.ValueMapping
      local OldValue = ParameterValueMapping[InteractingObjectID]
      if nil == OldValue or not EqualPredicate(OldValue, Value) then
        local ConvertValue = ValueConvertFunc(Value)
        ParameterValueMapping[InteractingObjectID] = ConvertValue
        local UpdatedParameterValues = OutUpdatedParameterValuesMap[ParameterFunction]
        if not UpdatedParameterValues then
          UpdatedParameterValues = {}
          OutUpdatedParameterValuesMap[ParameterFunction] = UpdatedParameterValues
        end
        UpdatedParameterValues[InteractingObjectID] = ConvertValue
      end
    end
  end
end

function s_Common_PuzzleDataSystem:OnUpdateParameterValues()
  local bValidData, ParameterValuesContainer = self.PuzzleSystem:ConsumeParameterValues()
  if bValidData then
    self.UpdatedParameterValuesMap = {}
    self:UpdateParameterValuesMapping(self.UpdatedParameterValuesMap, ParameterValuesContainer.CacheFloatParameters, EParameterValueType.Float, function(OldValue, NowValue)
      return math.abs(NowValue - OldValue) <= 1.0E-4
    end, function(NowValue)
      return NowValue
    end)
    self:UpdateParameterValuesMapping(self.UpdatedParameterValuesMap, ParameterValuesContainer.CacheVectorParameters, EParameterValueType.Vector, function(OldValue, Value)
      return math.abs(OldValue.x - Value.X) <= 1.0E-4 and math.abs(OldValue.y - Value.Y) <= 1.0E-4 and math.abs(OldValue.z - Value.Z) <= 1.0E-4
    end, function(NowValue)
      return _SP.TypeConversion.toLuaVector(NowValue)
    end)
    self:UpdateParameterValuesMapping(self.UpdatedParameterValuesMap, ParameterValuesContainer.CacheRotatorParameters, EParameterValueType.Rotator, function(OldValue, Value)
      return math.abs(OldValue.pitch - Value.Pitch) <= 1.0E-4 and math.abs(OldValue.yaw - Value.Yaw) <= 1.0E-4 and math.abs(OldValue.roll - Value.Roll) <= 1.0E-4
    end, function(NowValue)
      return _SP.TypeConversion.toLuaRotator(NowValue)
    end)
    for FunctionType, ParameterValues in pairs(self.UpdatedParameterValuesMap) do
      local UpdateParameterValuesEvent = self.OnUpdatePuzzleParameterValuesDelegates[FunctionType]
      if UpdateParameterValuesEvent then
        UpdateParameterValuesEvent:Broadcast(ParameterValues)
      end
    end
  end
end

function s_Common_PuzzleDataSystem:HasValidPuzzle()
  return self.InstanceUID ~= nil
end

function s_Common_PuzzleDataSystem:AddNavWidget(EventParam, PuzzleInstance, InteractingObjectHandle)
  if not PuzzleInstance then
    _SP.Logger.LogError("s_Common_PuzzleDataSystem:AddNavWidget invalid PuzzleInstance")
    return
  end
  if not InteractingObjectHandle then
    _SP.Logger.LogError("s_Common_PuzzleDataSystem:AddNavWidget, invliad InteractingObjectHandle")
    return
  end
  if self.NavModule then
    local WorldID = 0
    local WorldRegionModule = _SP.ModuleManager:GetSubModule("WorldRegionModule")
    if WorldRegionModule then
      WorldID = WorldRegionModule:GetCurrentWorldID()
    end
    local NavParam = self.NavModule:GetNavParam()
    NavParam.WorldID = WorldID
    local PuzzleTransform = InteractingObjectHandle:GetInteractingObjectActorTransform()
    local Position = PuzzleTransform and PuzzleTransform.Translation or _SP.BaseType.FVector.Zero()
    NavParam.LocationX = Position.X
    NavParam.LocationY = Position.Y
    NavParam.LocationZ = Position.Z
    NavParam.bAutoExitNav = false
    NavParam.bTrackOnBorder = false
    NavParam.IconPath = s_Common_PuzzleDataSystem.NavUIWidget
    NavParam.ConsumerID = InteractingObjectHandle.InteractingObjectInstanceID
    NavParam.FunctionConsumerType = UE.ESPActorType.e_at_Interacting
    NavParam.ObjectSystemType = _SP.DataManager.DataEnumTypeConfig.NavObjectType.FunctionalNPC
    self.NavModule:SetNavigationPoint(_SP.DataManager.DataEnumTypeConfig.NavType.Puzzle, InteractingObjectHandle.InteractingObjectInstanceID, NavParam)
    self.NavWidgetLUT[PuzzleInstance.InstanceUID] = InteractingObjectHandle.InteractingObjectInstanceID
  end
end

function s_Common_PuzzleDataSystem:RemoveNavWidget(EventParam, PuzzleInstance, InteractingObjectHandle)
  if not PuzzleInstance then
    _SP.Logger.LogError("s_Common_PuzzleDataSystem:RemoveNavWidget invalid PuzzleInstance")
    return
  end
  if not InteractingObjectHandle then
    _SP.Logger.LogError("s_Common_PuzzleDataSystem:RemoveNavWidget, invliad InteractingObjectHandle")
    return
  end
  self:RemoveNavWidgetInternal(PuzzleInstance.InstanceUID, InteractingObjectHandle.InteractingObjectInstanceID)
end

function s_Common_PuzzleDataSystem:RemoveNavWidgetInternal(InstanceUID, InteractingObjectInstanceID)
  if self.NavWidgetLUT[InstanceUID] ~= InteractingObjectInstanceID then
    return
  end
  if self.NavModule then
    self.NavModule:RemoveNavigationPoint(_SP.DataManager.DataEnumTypeConfig.NavType.Puzzle, InteractingObjectInstanceID)
  end
  self.NavWidgetLUT[InstanceUID] = nil
end

function s_Common_PuzzleDataSystem:OnPuzzleStateChange(PuzzleID, PuzzleState)
  if PuzzleState == self.ParentSubModule.SubModuleConfig.PuzzleState.FinishFailure then
    local PuzzleInstance = self.ParentSubModule.SubSystems.PuzzleManager:GetPuzzleInstance(PuzzleID)
    if nil == PuzzleInstance then
      return
    end
    local InstanceUID = PuzzleInstance.InstanceUID
    local InteractingObjectInstanceID = self.NavWidgetLUT[InstanceUID]
    if nil ~= InteractingObjectInstanceID then
      self:RemoveNavWidgetInternal(InstanceUID, InteractingObjectInstanceID)
    end
  end
end

function s_Common_PuzzleDataSystem:TeleportPlayer(InNewLocation, InNewRoatator)
  if self.TeleportState ~= ETeleportState.None then
    _SP.Logger.LogWarn("s_Common_PuzzleDataSystem:TeleportPlayer ignored, teleport state: %d", self.TeleportState)
    return
  end
  local TransmitModule = _SP.ModuleManager:GetSubModule("TransmitSystem")
  if nil == TransmitModule then
    _SP.Logger.LogError("s_Common_PuzzleDataSystem:TeleportPlayer, invalid Transmit module")
    return
  end
  local ResetPointModule = self:GetOtherSubModule("ResetPoint")
  if nil ~= ResetPointModule and not ResetPointModule:TryLockDeathTransmit() then
    _SP.Logger.LogWarn("s_Common_PuzzleDataSystem:TeleportPlayer ignored, death volume transmit in progress")
    return
  end
  self.TeleportState = ETeleportState.CameraBlending
  self.PendingTeleportTransform = _SP.TypeConversion.NewTransform(InNewLocation, InNewRoatator)
  local TeleportCameraParams = self.SubModuleConfig.TeleportCameraParams
  _SP.CameraSystem:ActivateKillBoxCamera(TeleportCameraParams.KillBoxCameraDistance, TeleportCameraParams.KillBoxCameraBlendTime)
  _SP.SystemFunctionController:SetSystemFunctionDisable(_SP.SystemFunctionController.Config.SystemFunctionType.MoveCharacter, MOVE_CHARACTER_DISABLE_REASON)
  self.TeleportTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnTeleportTick)
  self.CameraBlendTimer:Start(false, TeleportCameraParams.KillBoxCameraBlendTime)
end

function s_Common_PuzzleDataSystem:OnTeleportTick(DeltaTime)
  self.CameraBlendTimer:TickEvent(DeltaTime)
  self.TransmitTimeoutTimer:TickEvent(DeltaTime)
end

function s_Common_PuzzleDataSystem:OnCameraBlendComplete()
  self.CameraBlendTimer:Reset()
  local TransmitModule = _SP.ModuleManager:GetSubModule("TransmitSystem")
  local TransmitSystem = nil ~= TransmitModule and TransmitModule:GetSubModuleSystem("TransmitSystem") or nil
  if nil == TransmitSystem then
    _SP.Logger.LogWarn("s_Common_PuzzleDataSystem:OnCameraBlendComplete, invalid Transmit system")
    self:FinishTeleport()
    return
  end
  self.TransmitFinishHandle = TransmitModule:RegisterOnTransmitSwitchStateChangeEvent(self, self.OnTransmitFinish)
  local TransmitOpts = {}
  TransmitOpts.bPlayFadeIn = true
  TransmitOpts.bUseBirdEffect = false
  TransmitOpts.FadeInDuration = 0
  TransmitOpts.BroadcastState = UE.ESPTransmitState.AfterTransmitEnd
  if true ~= TransmitSystem:TransmitByTransform(self.PendingTeleportTransform, TransmitOpts) then
    _SP.Logger.LogWarn("s_Common_PuzzleDataSystem:OnCameraBlendComplete, transmit rejected, abort teleport")
    self:FinishTeleport()
    return
  end
  self.PendingTeleportTransform = nil
  self.TeleportState = ETeleportState.Transmitting
  self.TransmitTimeoutTimer:Start(false, self.SubModuleConfig.TeleportTransmitTimeoutSeconds)
end

function s_Common_PuzzleDataSystem:OnTeleportTimeout()
  _SP.Logger.LogWarn("s_Common_PuzzleDataSystem:OnTeleportTimeout, force finish teleport, state: %d", self.TeleportState)
  self:FinishTeleport()
end

function s_Common_PuzzleDataSystem:OnTransmitFinish(ArriveState, WaitingList)
  if self.TeleportState == ETeleportState.None then
    return
  end
  if ArriveState == UE.ESPTransmitState.BeforeFadeOut then
    _SP.Logger.LogWithGFrameNumber("s_Common_PuzzleDataSystem:OnTransmitFinish, transmit started")
    _SP.CameraSystem:DeactivateKillBoxCamera()
    _SP.SystemFunctionController:StopSystemFunctionDisable(_SP.SystemFunctionController.Config.SystemFunctionType.MoveCharacter, MOVE_CHARACTER_DISABLE_REASON)
  elseif ArriveState >= UE.ESPTransmitState.AfterTransmitEnd then
    _SP.Logger.LogWithGFrameNumber("s_Common_PuzzleDataSystem:OnTransmitFinish, transmit end")
    self:FinishTeleport()
  end
end

function s_Common_PuzzleDataSystem:FinishTeleport()
  local bHeldDeathTransmitLock = self.TeleportState ~= ETeleportState.None
  self.CameraBlendTimer:Reset()
  self.TransmitTimeoutTimer:Reset()
  if self.TeleportTickHandle ~= nil then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.TeleportTickHandle)
    self.TeleportTickHandle = nil
  end
  local TransmitModule = _SP.ModuleManager:GetSubModule("TransmitSystem")
  if nil ~= TransmitModule and nil ~= self.TransmitFinishHandle then
    TransmitModule:UnRegisterOnTransmitSwitchStateChangeEvent(self.TransmitFinishHandle)
    self.TransmitFinishHandle = nil
  end
  _SP.CameraSystem:DeactivateKillBoxCamera()
  _SP.SystemFunctionController:StopSystemFunctionDisable(_SP.SystemFunctionController.Config.SystemFunctionType.MoveCharacter, MOVE_CHARACTER_DISABLE_REASON)
  self.PendingTeleportTransform = nil
  self.TeleportState = ETeleportState.None
  if bHeldDeathTransmitLock then
    local ResetPointModule = self:GetOtherSubModule("ResetPoint")
    if nil ~= ResetPointModule then
      ResetPointModule:UnlockDeathTransmit()
    end
  end
end

return s_Common_PuzzleDataSystem
