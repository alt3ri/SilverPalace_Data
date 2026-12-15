local s_CSM_IS_MountBuffer = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local RISING_Z_THRESHOLD = 50.0

function s_CSM_IS_MountBuffer:OnConstruct(waitingList)
  self.InputHubSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPInputHubSystem.StaticClass())
  if self.InputHubSystem == nil then
    _SP.Logger.LogError("s_CSM_IS_MountBuffer:OnConstruct InputHubSystem is nil")
  end
  self.RoleManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  if nil == self.RoleManager then
    _SP.Logger.LogError("s_CSM_IS_MountBuffer:OnConstruct RoleManager is nil")
  end
  self.bToastRestored = false
  self.PollTickHandle = nil
end

function s_CSM_IS_MountBuffer:OnInitialize(waitingList)
  self.SystemStateObserver = self:GetOtherSubModule("SystemStateObserver")
  if self.SystemStateObserver == nil then
    return
  end
  self.InteractStateHandle = self.SystemStateObserver:RegisterStateChanged(_SP.DataManager.DataEnumTypeConfig.SystemDisableSource.VehicleInteractState, self, self.OnVehicleInteractStateChanged)
end

function s_CSM_IS_MountBuffer:OnUnInitialize()
  self:StopPollTick()
  if self.SystemStateObserver ~= nil then
    if self.InteractStateHandle then
      self.SystemStateObserver:UnRegisterStateChanged(_SP.DataManager.DataEnumTypeConfig.SystemDisableSource.VehicleInteractState, self.InteractStateHandle)
      self.InteractStateHandle = nil
    end
    self:SetToastEnabled(true)
    self.SystemStateObserver = nil
  end
  if nil ~= self.InputHubSystem then
    self.InputHubSystem:CloseStickyBuffer(UE.EStickyBufferId.MountVehicle)
  end
  self.InputHubSystem = nil
  self.RoleManager = nil
end

function s_CSM_IS_MountBuffer:OnVehicleInteractStateChanged(InteractState, MonitorType)
  if self.InputHubSystem == nil then
    return
  end
  _SP.Logger.Log("[StickyBuffer] OnVehicleInteractStateChanged InteractState =" .. tostring(InteractState))
  local Status = UE.EVehicleInteractStatus
  local phase = self.InputHubSystem:GetStickyBufferPhase(UE.EStickyBufferId.MountVehicle)
  if InteractState == Status.MountStarted or InteractState == Status.DismountStarted then
    if phase ~= UE.EStickyBufferPhase.None then
      self:CloseAndRestore()
    end
    return
  end
  if InteractState == Status.MountSucceeded or InteractState == Status.DismountSucceeded or InteractState == Status.Aborted or InteractState == Status.RejectSystemDisabled or InteractState == Status.RejectVehicleLocked then
    if phase ~= UE.EStickyBufferPhase.None then
      self:CloseAndRestore()
    end
    return
  end
  if self:IsRetryableReject(InteractState) then
    if phase == UE.EStickyBufferPhase.None then
      if self:IsAirMountReject(InteractState) and self:IsGroundJumpRising() then
        return
      end
      self:OpenAndSuppress()
    end
    return
  end
end

function s_CSM_IS_MountBuffer:IsRetryableReject(InteractState)
  local Status = UE.EVehicleInteractStatus
  return InteractState == Status.RejectAirObstructed or InteractState == Status.RejectHorseSpecialMove
end

function s_CSM_IS_MountBuffer:IsAirMountReject(InteractState)
  local Status = UE.EVehicleInteractStatus
  return InteractState == Status.RejectAirTooLow or InteractState == Status.RejectAirObstructed
end

function s_CSM_IS_MountBuffer:IsGroundJumpRising()
  if self.RoleManager == nil then
    return false
  end
  local vel = self.RoleManager:Sq_GetPlayerCharacterVelocity()
  return nil ~= vel and vel.Z > RISING_Z_THRESHOLD
end

function s_CSM_IS_MountBuffer:OpenAndSuppress()
  self.InputHubSystem:OpenStickyBuffer(UE.EStickyBufferId.MountVehicle)
  self:SetToastEnabled(false)
  self.bToastRestored = false
  self:StartPollTick()
end

function s_CSM_IS_MountBuffer:CloseAndRestore()
  self.InputHubSystem:CloseStickyBuffer(UE.EStickyBufferId.MountVehicle)
  self:SetToastEnabled(true)
  self.bToastRestored = true
  self:StopPollTick()
end

function s_CSM_IS_MountBuffer:SetToastEnabled(bEnable)
  if self.SystemStateObserver ~= nil then
    self.SystemStateObserver:SetMonitorToastEnabled(_SP.DataManager.DataEnumTypeConfig.SystemDisableSource.VehicleInteractState, bEnable)
  end
end

function s_CSM_IS_MountBuffer:StartPollTick()
  if self.PollTickHandle == nil then
    self.PollTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnPollTick)
  end
end

function s_CSM_IS_MountBuffer:StopPollTick()
  if self.PollTickHandle ~= nil then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.PollTickHandle)
    self.PollTickHandle = nil
  end
end

function s_CSM_IS_MountBuffer:OnPollTick(DeltaTime)
  if self.InputHubSystem == nil then
    self:StopPollTick()
    return
  end
  local phase = self.InputHubSystem:GetStickyBufferPhase(UE.EStickyBufferId.MountVehicle)
  if phase == UE.EStickyBufferPhase.FinalTry then
    if not self.bToastRestored then
      self:SetToastEnabled(true)
      self.bToastRestored = true
    end
  elseif phase == UE.EStickyBufferPhase.None then
    self:SetToastEnabled(true)
    self.bToastRestored = true
    self:StopPollTick()
  end
end

return s_CSM_IS_MountBuffer
