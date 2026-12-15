local s_CSM_RP_DeathVolume = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local HOOK_MOVE_DISABLE_SOURCE = "DeathVolume"

function s_CSM_RP_DeathVolume:OnConstruct(waitingList)
  self.OverlapBindID = nil
  self.CoreTickHandle = nil
  self.bPendingTransmit = false
  self.bHookMoveDisabled = false
  self.PendingResetTransform = nil
  self.PendingResetPointID = nil
  self.TransmitStateBindID = nil
  self.bWaitingKillBoxCameraRelease = false
  self.bWaitingTransmitEnd = false
  self.bDeathTransmitLocked = false
  self.TransmitDelayTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self.TransmitDelayTimer:Bind(self, self.OnTransmitDelayComplete)
  self.TransmitStateTimeoutTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self.TransmitStateTimeoutTimer:Bind(self, self.OnTransmitStateTimeout)
end

function s_CSM_RP_DeathVolume:OnInitialize(waitingList)
  if self.OverlapBindID == nil then
    self.OverlapBindID = self.ParentSubModule:RegisterOverlapResetPointDelegate(self, self.OnOverlapResetPoint)
  end
  if nil == self.CoreTickHandle then
    self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  end
end

function s_CSM_RP_DeathVolume:OnInitializeNetworkData(waitingList)
end

function s_CSM_RP_DeathVolume:OnActive()
end

function s_CSM_RP_DeathVolume:OnCoreTick(DeltaTime)
  if self.TransmitDelayTimer then
    self.TransmitDelayTimer:TickEvent(DeltaTime)
  end
  if self.TransmitStateTimeoutTimer then
    self.TransmitStateTimeoutTimer:TickEvent(DeltaTime)
  end
end

function s_CSM_RP_DeathVolume:OnClear(waitingList)
  self:ClearPendingDeathVolume()
  self:UnregisterEvents()
end

function s_CSM_RP_DeathVolume:OnUnInitialize()
  self:ClearPendingDeathVolume()
  self.TransmitDelayTimer = nil
  self.TransmitStateTimeoutTimer = nil
  self:UnregisterEvents()
end

function s_CSM_RP_DeathVolume:UnregisterEvents()
  if self.OverlapBindID ~= nil then
    self.ParentSubModule:UnregisterOverlapResetPointDelegate(self.OverlapBindID)
    self.OverlapBindID = nil
  end
  if nil ~= self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
end

function s_CSM_RP_DeathVolume:ClearPendingDeathVolume()
  if self.TransmitDelayTimer ~= nil then
    self.TransmitDelayTimer:Reset()
  end
  self:StopTransmitStateTimeoutTimer()
  self.PendingResetTransform = nil
  self.PendingResetPointID = nil
  self.bPendingTransmit = false
  self.bWaitingKillBoxCameraRelease = false
  self.bWaitingTransmitEnd = false
  self:UnregisterTransmitStateEvent()
  self:UnlockDeathTransmit()
  self:EnableHookMove()
  _SP.CameraSystem:DeactivateKillBoxCamera()
  self.ParentSubModule:ClearLastOverlapInfo(UE.ESPResetPointVolumeType.DeathVolume)
end

function s_CSM_RP_DeathVolume:TryLockDeathTransmit()
  if self.bDeathTransmitLocked then
    return false
  end
  self.bDeathTransmitLocked = true
  return true
end

function s_CSM_RP_DeathVolume:UnlockDeathTransmit()
  self.bDeathTransmitLocked = false
end

function s_CSM_RP_DeathVolume:RegisterTransmitStateEvent(TransmitModule)
  if self.TransmitStateBindID ~= nil then
    return
  end
  self.TransmitStateBindID = TransmitModule:RegisterOnTransmitSwitchStateChangeEvent(self, self.OnTransmitStateChanged)
end

function s_CSM_RP_DeathVolume:UnregisterTransmitStateEvent()
  if self.TransmitStateBindID == nil then
    return
  end
  local TransmitModule = self:GetOtherSubModule("TransmitSystem")
  if nil ~= TransmitModule then
    TransmitModule:UnRegisterOnTransmitSwitchStateChangeEvent(self.TransmitStateBindID)
  end
  self.TransmitStateBindID = nil
end

function s_CSM_RP_DeathVolume:OnTransmitStateChanged(TransmitState)
  if not self.bWaitingTransmitEnd then
    return
  end
  if TransmitState < UE.ESPTransmitState.BeforeFadeOut then
    return
  end
  if self.bWaitingKillBoxCameraRelease then
    self.bWaitingKillBoxCameraRelease = false
    _SP.CameraSystem:DeactivateKillBoxCamera()
  end
  if TransmitState < UE.ESPTransmitState.AfterTransmitEnd then
    return
  end
  self:FinishTransmitWaiting()
  _SP.Logger.Log("[ResetPoint] s_CSM_RP_DeathVolume:OnTransmitStateChanged, transmit end, reset point id: %s", tostring(self.PendingResetPointID))
end

function s_CSM_RP_DeathVolume:FinishTransmitWaiting()
  self.bWaitingTransmitEnd = false
  self:UnregisterTransmitStateEvent()
  self:StopTransmitStateTimeoutTimer()
  self.bWaitingKillBoxCameraRelease = false
  _SP.CameraSystem:DeactivateKillBoxCamera()
  self.bPendingTransmit = false
  self:UnlockDeathTransmit()
  self:EnableHookMove()
  self.ParentSubModule:ClearLastOverlapInfo(UE.ESPResetPointVolumeType.DeathVolume)
end

function s_CSM_RP_DeathVolume:StartTransmitStateTimeoutTimer()
  if self.TransmitStateTimeoutTimer == nil then
    return
  end
  self.TransmitStateTimeoutTimer:Reset()
  self.TransmitStateTimeoutTimer:Start(false, self.SubModuleConfig.TransmitStateTimeoutSeconds)
end

function s_CSM_RP_DeathVolume:StopTransmitStateTimeoutTimer()
  if self.TransmitStateTimeoutTimer ~= nil then
    self.TransmitStateTimeoutTimer:Reset()
  end
end

function s_CSM_RP_DeathVolume:OnTransmitStateTimeout()
  if not self.bWaitingTransmitEnd then
    return
  end
  _SP.Logger.LogWarn("[ResetPoint] s_CSM_RP_DeathVolume:OnTransmitStateTimeout, force finish transmit waiting, reset point id: %s", tostring(self.PendingResetPointID))
  self:FinishTransmitWaiting()
end

function s_CSM_RP_DeathVolume:OnOverlapResetPoint(OverlapLocation, OverlapRotator, ResetPointID, VolumeType)
  if VolumeType ~= UE.ESPResetPointVolumeType.DeathVolume then
    _SP.Logger.Log("[ResetPoint] s_CSM_RP_DeathVolume:OnOverlapResetPoint, ignore, volume type: %s, reset point id: %s", tostring(VolumeType), tostring(ResetPointID))
    return
  end
  self:HandleDeathVolumeEntered(ResetPointID, OverlapLocation, OverlapRotator)
end

function s_CSM_RP_DeathVolume:OnTransmitDelayComplete()
  local ResetTransform = self.PendingResetTransform
  self.PendingResetTransform = nil
  if nil == ResetTransform then
    self:ClearPendingDeathVolume()
    return
  end
  local TransmitModule = self:GetOtherSubModule("TransmitSystem")
  if nil == TransmitModule then
    _SP.Logger.LogWarn("s_CSM_RP_DeathVolume:OnTransmitDelayComplete TransmitSystem is nil")
    self:ClearPendingDeathVolume()
    return
  end
  local TransmitOpts = {
    bPlayFadeIn = true,
    bUseBirdEffect = false,
    BroadcastState = UE.ESPTransmitState.AfterTransmitEnd
  }
  self.bWaitingKillBoxCameraRelease = true
  self.bWaitingTransmitEnd = true
  self:RegisterTransmitStateEvent(TransmitModule)
  self:StartTransmitStateTimeoutTimer()
  local TransmitSystem = TransmitModule:GetSubModuleSystem("TransmitSystem")
  local bTransmitStarted = nil ~= TransmitSystem and true == TransmitSystem:TransmitByTransform(ResetTransform, TransmitOpts)
  if not bTransmitStarted then
    _SP.Logger.LogWarn("[ResetPoint] s_CSM_RP_DeathVolume:OnTransmitDelayComplete, transmit not started, clear pending death volume")
    self:ClearPendingDeathVolume()
  else
    _SP.Logger.Log("[ResetPoint] s_CSM_RP_DeathVolume:OnTransmitDelayComplete, transmit started, keep pending until transmit end, reset point id: %s", tostring(self.PendingResetPointID))
  end
end

function s_CSM_RP_DeathVolume:GetCharacterOperatorSystem()
  local RoleManager = self:GetOtherSubModule("RoleManager")
  if nil == RoleManager then
    return nil
  end
  return RoleManager:GetSubModuleSystem("CharacterOperatorSystem")
end

function s_CSM_RP_DeathVolume:IsInHookMoveState()
  local GameSystemManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance)
  local CharacterInfoFacade = GameSystemManager and GameSystemManager:GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  if nil == CharacterInfoFacade then
    return false
  end
  return CharacterInfoFacade:GetCharacterSpecialMoveState() == UE.ECharacterSpecialMoveState.CS_SM_HookMove
end

function s_CSM_RP_DeathVolume:DisableHookMove()
  if self.bHookMoveDisabled then
    return
  end
  self.bHookMoveDisabled = true
  local CharacterOperator = self:GetCharacterOperatorSystem()
  if nil ~= CharacterOperator then
    CharacterOperator:SetSpecialMoveEnable(UE.ESPSpecialMoveFunction.HookMove, false, HOOK_MOVE_DISABLE_SOURCE)
  end
end

function s_CSM_RP_DeathVolume:EnableHookMove()
  if not self.bHookMoveDisabled then
    return
  end
  self.bHookMoveDisabled = false
  local CharacterOperator = self:GetCharacterOperatorSystem()
  if nil ~= CharacterOperator then
    CharacterOperator:SetSpecialMoveEnable(UE.ESPSpecialMoveFunction.HookMove, true, HOOK_MOVE_DISABLE_SOURCE)
  end
end

function s_CSM_RP_DeathVolume:HandleDeathVolumeEntered(ResetPointID, ResetLocation, ResetRotator)
  if self.bPendingTransmit == true then
    _SP.Logger.Log("[ResetPoint] s_CSM_RP_DeathVolume:HandleDeathVolumeEntered, pending transmit, ignore and release last overlap, reset point id: %s", tostring(ResetPointID))
    self.ParentSubModule:ClearLastOverlapInfo(UE.ESPResetPointVolumeType.DeathVolume)
    return
  end
  if self:IsInHookMoveState() then
    _SP.Logger.Log("[ResetPoint] s_CSM_RP_DeathVolume:HandleDeathVolumeEntered, hook move state, ignore and clear killbox, reset point id: %s", tostring(ResetPointID))
    self:ClearPendingDeathVolume()
    return
  end
  if not self:TryLockDeathTransmit() then
    _SP.Logger.Log("[ResetPoint] s_CSM_RP_DeathVolume:HandleDeathVolumeEntered, death transmit locked by other teleport, ignore and release last overlap, reset point id: %s", tostring(ResetPointID))
    self.ParentSubModule:ClearLastOverlapInfo(UE.ESPResetPointVolumeType.DeathVolume)
    return
  end
  self:DisableHookMove()
  self.PendingResetPointID = ResetPointID
  local bHasKillBoxCameraConfig, KillBoxCameraDistance, KillBoxCameraBlendTime = self.ParentSubModule:GetKillBoxCameraConfigByID(ResetPointID)
  if not bHasKillBoxCameraConfig then
    KillBoxCameraDistance = nil
    KillBoxCameraBlendTime = nil
  end
  _SP.Logger.Log("[ResetPoint] s_CSM_RP_DeathVolume:HandleDeathVolumeEntered, reset point id: %s, has kill box camera config: %s, transmit delay: %s s", tostring(ResetPointID), tostring(bHasKillBoxCameraConfig), tostring(self.SubModuleConfig.TransmitDelaySeconds))
  _SP.CameraSystem:ActivateKillBoxCamera(KillBoxCameraDistance, KillBoxCameraBlendTime)
  self.PendingResetTransform = _SP.TypeConversion.NewTransform(ResetLocation, ResetRotator)
  self.bPendingTransmit = true
  self.TransmitDelayTimer:Start(false, self.SubModuleConfig.TransmitDelaySeconds)
end

return s_CSM_RP_DeathVolume
