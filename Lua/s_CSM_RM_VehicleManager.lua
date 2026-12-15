local s_CSM_RM_VehicleManager = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_RM_VehicleManager:OnConstruct(waitingList)
  self.RoleManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  if self.RoleManager == nil then
    _SP.Logger.LogError("s_CSM_RM_VehicleManager:OnConstruct RoleManager is nil")
    return
  end
  local InputSys = self:GetOtherSubModule("InputSystem")
  if nil ~= InputSys then
    local inputAction = _SP.DataManager.DataEnumTypeConfig.InputAction
    InputSys:BindInputStateAndInputActionForOtherSystem(inputAction.EnterRiding, true, self, self.OnVehicleInputKey)
    InputSys:BindInputStateAndInputActionForOtherSystem(inputAction.SummonHorse, true, self, self.OnEnterVehicleInputKey)
  end
end

function s_CSM_RM_VehicleManager:OnInitialize(waitingList)
  if self.RoleManager == nil then
    _SP.Logger.LogError("s_CSM_RM_VehicleManager:OnInitialize RoleManager is nil")
    return
  end
  self:RegisterRideSystemFunctionHandle()
  self.InteractStatusHandle = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnVehicleInteractStatusChanged, self, self.OnVehicleInteractStatusChanged)
  if not self.InteractStatusHandle then
    _SP.Logger.LogError("s_CSM_RM_VehicleManager:OnInitialize RegisterCppEvent OnVehicleInteractStatusChanged Failed")
  end
end

function s_CSM_RM_VehicleManager:OnInitializeNetworkData(waitingList)
end

function s_CSM_RM_VehicleManager:OnActive()
end

function s_CSM_RM_VehicleManager:OnClear(waitingList)
end

function s_CSM_RM_VehicleManager:OnUnInitialize()
  if self.InteractStatusHandle then
    _SP.CppEventCenter:UnRegisterCppEvent(self.InteractStatusHandle)
    self.InteractStatusHandle = nil
  end
  self:UnregisterRideSystemFunctionHandle()
end

function s_CSM_RM_VehicleManager:RefreshSystemObserver(disableSource)
  local SystemStateObserver = self:GetOtherSubModule("SystemStateObserver")
  if nil ~= SystemStateObserver then
    SystemStateObserver:ForceUpdateObserverMonitor(disableSource)
  end
end

function s_CSM_RM_VehicleManager:OnVehicleInteractStatusChanged(packed)
  local event = UE.USPVehicleSubsystem.UnpackInteractPayload(packed)
  if event == UE.EVehicleInteractStatus.EnterFlyingMode or event == UE.EVehicleInteractStatus.ExitFlyingMode then
    self:RefreshSystemObserver(_SP.DataManager.DataEnumTypeConfig.SystemDisableSource.RidingFly)
  end
end

function s_CSM_RM_VehicleManager:InteractVehicle(bOnlyTryGetOn, bInAirMountOnly)
  if self.RoleManager == nil then
    _SP.Logger.LogError("s_CSM_RM_VehicleManager:InteractVehicle RoleManager is nil")
    return false, false
  end
  local bInteractSuccess, IsOnVehicleAfterInteract
  if bOnlyTryGetOn then
    bInteractSuccess, IsOnVehicleAfterInteract = self.RoleManager:TryEnterVehicle(false, true == bInAirMountOnly)
  else
    bInteractSuccess, IsOnVehicleAfterInteract = self.RoleManager:TryInteractVehicle()
  end
  if not bInteractSuccess and not IsOnVehicleAfterInteract then
    _SP.Logger.LogWithGFrameNumber("s_CSM_RM_VehicleManager:InteractVehicle TryInteractVehicle failed")
    return false, false
  end
  self:RefreshSystemObserver(_SP.DataManager.DataEnumTypeConfig.SystemDisableSource.Riding)
  return bInteractSuccess, IsOnVehicleAfterInteract
end

function s_CSM_RM_VehicleManager:CanInteractVehicle()
  if self.RoleManager == nil then
    _SP.Logger.LogWarn("s_CSM_RM_VehicleManager:CanInteractVehicle RoleManager is nil")
    return false, false, false
  end
  local bPass, bIsInCD, bIsPerforming = self.RoleManager:CanInteractVehiclePrecheck()
  return bPass, bIsInCD, bIsPerforming
end

function s_CSM_RM_VehicleManager:OnVehicleInputKey()
  if self:IsRidingState() then
    local WorldRegion = self:GetOtherSubModule("WorldRegionModule")
    if WorldRegion then
      WorldRegion:TrackMarkActiveVehicleDismount(true)
    end
  end
  local ok = self:InteractVehicle(false)
  if not ok then
    local WorldRegion = self:GetOtherSubModule("WorldRegionModule")
    if WorldRegion then
      WorldRegion:TrackMarkActiveVehicleDismount(false)
    end
  end
end

function s_CSM_RM_VehicleManager:OnEnterVehicleInputKey()
  if self.RoleManager == nil then
    return
  end
  local CharacterInfo = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  if CharacterInfo and CharacterInfo.GetCharacterSpecialMoveState and CharacterInfo:GetCharacterSpecialMoveState() == UE.ECharacterSpecialMoveState.CS_SM_JumpUp then
    return
  end
  return self:InteractVehicle(true, true)
end

function s_CSM_RM_VehicleManager:SetForbidInteractVehicle(bForbid)
  if self.RoleManager == nil then
    return
  end
  self.RoleManager:SetVehicleForbidden(bForbid, "SetForbidInteractVehicle")
end

function s_CSM_RM_VehicleManager:TryExitVehicle()
  if self.RoleManager == nil then
    _SP.Logger.LogWarn("s_CSM_RM_VehicleManager:TryExitVehicle RoleManager is nil")
    return false
  end
  return self.RoleManager:TryExitVehicle()
end

function s_CSM_RM_VehicleManager:GetOffVehicle()
  if self.RoleManager == nil then
    _SP.Logger.LogWarn("s_CSM_RM_VehicleManager:GetOffVehicle RoleManager is nil")
    return
  end
  self.RoleManager:QuickGetOffVehicle()
end

function s_CSM_RM_VehicleManager:IsRidingState()
  if self.RoleManager == nil then
    _SP.Logger.LogWarn("s_CSM_RM_VehicleManager:IsRidingState RoleManager is nil")
    return false
  end
  return self.RoleManager:Vr_IsRidingState()
end

function s_CSM_RM_VehicleManager:GetRidingStateDetail()
  if self.RoleManager == nil then
    _SP.Logger.LogWarn("s_CSM_RM_VehicleManager:GetRidingStateDetail RoleManager is nil")
    return false, false, false
  end
  local bIsRiding, bWithWings, bGrounded = self.RoleManager:Vr_GetRidingStateDetail()
  return bIsRiding, bWithWings, bGrounded
end

function s_CSM_RM_VehicleManager:CanVehicleEnterFlyingMode()
  if self.RoleManager == nil then
    _SP.Logger.LogWarn("s_CSM_RM_VehicleManager:CanVehicleEnterFlyingMode RoleManager is nil")
    return false
  end
  return self.RoleManager:CanVehicleEnterFlyingMode()
end

function s_CSM_RM_VehicleManager:IsVehicleInFloatState()
  if self.RoleManager == nil then
    _SP.Logger.LogWarn("s_CSM_RM_VehicleManager:IsVehicleInFloatState RoleManager is nil")
    return false
  end
  return self.RoleManager:Vr_IsVehicleInFloatState()
end

function s_CSM_RM_VehicleManager:IsTransitingRidingState()
  if self.RoleManager == nil then
    _SP.Logger.LogWarn("s_CSM_RM_VehicleManager:IsTransitingRidingState RoleManager is nil")
    return false
  end
  return self.RoleManager:Vr_GetRidingTransitionState() ~= UE.ERidingTransitionState.Idle
end

function s_CSM_RM_VehicleManager:GetTalentBuffUnlocked()
  if self.RoleManager == nil then
    _SP.Logger.LogWarn("s_CSM_RM_VehicleManager:GetTalentBuffUnlocked RoleManager is nil")
    return false
  end
  return self.RoleManager:Vr_GetTalentBuffUnlocked()
end

function s_CSM_RM_VehicleManager:GetIsStraightBuffEffective()
  if self.RoleManager == nil then
    _SP.Logger.LogWarn("s_CSM_RM_VehicleManager:GetIsStraightBuffEffective RoleManager is nil")
    return false
  end
  return self.RoleManager:Vr_GetIsStraightBuffEffective()
end

function s_CSM_RM_VehicleManager:GetStraightBuffDetail()
  if self.RoleManager == nil then
    _SP.Logger.LogWarn("s_CSM_RM_VehicleManager:GetStraightBuffDetail RoleManager is nil")
    return false, 0, 0, 0, 0
  end
  return self.RoleManager:Vr_GetStraightBuffDetail()
end

function s_CSM_RM_VehicleManager:GetGroundWingJumpUnlocked()
  if self.RoleManager == nil then
    _SP.Logger.LogWarn("s_CSM_RM_VehicleManager:GetGroundWingJumpUnlocked RoleManager is nil")
    return false
  end
  return self.RoleManager:Vr_GetGroundWingJumpUnlocked()
end

function s_CSM_RM_VehicleManager:CanEnterGroundWingJump()
  if self.RoleManager == nil then
    _SP.Logger.LogWarn("s_CSM_RM_VehicleManager:CanEnterGroundWingJump RoleManager is nil")
    return false
  end
  return self.RoleManager:Vr_CanEnterGroundWingJump()
end

function s_CSM_RM_VehicleManager:GetGroundWingJumpDetail()
  if self.RoleManager == nil then
    _SP.Logger.LogWarn("s_CSM_RM_VehicleManager:GetGroundWingJumpDetail RoleManager is nil")
    return false, false, 0, 0, 0, 0
  end
  return self.RoleManager:Vr_GetGroundWingJumpDetail()
end

function s_CSM_RM_VehicleManager:GetFlyWingJumpUnlocked()
  if self.RoleManager == nil then
    _SP.Logger.LogWarn("s_CSM_RM_VehicleManager:GetFlyWingJumpUnlocked RoleManager is nil")
    return false
  end
  return self.RoleManager:Vr_GetFlyWingJumpUnlocked()
end

function s_CSM_RM_VehicleManager:CanEnterFlyWingJump()
  if self.RoleManager == nil then
    _SP.Logger.LogWarn("s_CSM_RM_VehicleManager:CanEnterFlyWingJump RoleManager is nil")
    return false
  end
  return self.RoleManager:Vr_CanEnterFlyWingJump()
end

function s_CSM_RM_VehicleManager:GetFlyWingJumpDetail()
  if self.RoleManager == nil then
    _SP.Logger.LogWarn("s_CSM_RM_VehicleManager:GetFlyWingJumpDetail RoleManager is nil")
    return false, false, 0, 0, 0, 0
  end
  return self.RoleManager:Vr_GetFlyWingJumpDetail()
end

function s_CSM_RM_VehicleManager:RegisterRideSystemFunctionHandle()
  self.RideSystemHandle = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.Ride)
  if self.RideSystemHandle ~= nil then
    self.RideSystemHandle:RegisterOnSystemFunctionEnable(self, self.OnRideFunctionEnable)
    self.RideSystemHandle:RegisterOnSystemFunctionDisable(self, self.OnRideFunctionDisable)
    self.RideSystemHandle:RegisterOnSystemFunctionLock(self, self.OnRideFunctionLock)
    self.RideSystemHandle:RegisterOnSystemFunctionUnlock(self, self.OnRideFunctionUnLock)
  end
  if self.RoleManager then
    self.RoleManager:SetVehicleLocked(not _SP.SystemFunctionController:IsSystemFunctionUnlock(_SP.SystemFunctionController.Config.SystemFunctionType.Ride), "InitFromSystemFunctionUnlock")
  end
end

function s_CSM_RM_VehicleManager:UnregisterRideSystemFunctionHandle()
  if self.RideSystemHandle then
    self.RideSystemHandle:UnRegisterOnSystemFunctionEnable()
    self.RideSystemHandle:UnRegisterOnSystemFunctionDisable()
    self.RideSystemHandle:UnRegisterOnSystemFunctionLock()
    self.RideSystemHandle:UnRegisterOnSystemFunctionUnLock()
    self.RideSystemHandle = nil
  end
end

function s_CSM_RM_VehicleManager:OnRideFunctionEnable(Params)
  if self.RoleManager == nil then
    return
  end
  self.RoleManager:SetVehicleForbidden(false, "RideFunctionEnable")
  _SP.Logger.Log("s_CSM_RM_VehicleManager:OnRideFunctionEnable")
end

function s_CSM_RM_VehicleManager:OnRideFunctionDisable(Params)
  if self.RoleManager == nil then
    return
  end
  self.RoleManager:SetVehicleForbidden(true, "RideFunctionDisable")
  _SP.Logger.Log("s_CSM_RM_VehicleManager:OnRideFunctionDisable")
end

function s_CSM_RM_VehicleManager:OnRideFunctionLock(Params)
  if self.RoleManager == nil then
    return
  end
  self.RoleManager:SetVehicleLocked(true, "RideFunctionLock")
  _SP.Logger.Log("s_CSM_RM_VehicleManager:OnRideFunctionLock")
end

function s_CSM_RM_VehicleManager:OnRideFunctionUnLock(Params)
  if self.RoleManager == nil then
    return
  end
  self.RoleManager:SetVehicleLocked(false, "RideFunctionUnlock")
  _SP.Logger.Log("s_CSM_RM_VehicleManager:OnRideFunctionUnLock")
end

function s_CSM_RM_VehicleManager:GetVehicleAttrValue(attr_name)
  if self.RoleManager == nil then
    _SP.Logger.LogError("s_CSM_RM_VehicleManager:GetVehicleAttrValue: RoleManager is nil")
    return 0
  end
  local attr_enum = UE.EVehicleAttrType[attr_name]
  if nil == attr_enum or attr_enum < 1 then
    _SP.Logger.LogWarn("s_CSM_RM_VehicleManager:GetVehicleAttrValue: Invalid vehicle attribute name [%s]", tostring(attr_name))
    return 0
  end
  return self.RoleManager:GetVehicleAttrValue(attr_enum)
end

function s_CSM_RM_VehicleManager:ApplyVehicleBuff(buff_id)
  if self.RoleManager == nil then
    _SP.Logger.LogError("s_CSM_RM_VehicleManager:ApplyVehicleBuff: RoleManager is nil")
    return false
  end
  local buff_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_OutsideBuffTable, buff_id)
  if nil == buff_cfg then
    _SP.Logger.LogWarn("s_CSM_RM_VehicleManager:ApplyVehicleBuff: P_OutsideBuffTable row not found by ID = %s", tostring(buff_id))
    return false
  end
  if buff_cfg.TargetType ~= _SP.DataManager.DataEnumTypeConfig.BuffTargetType.Vehicle then
    _SP.Logger.LogWarn("s_CSM_RM_VehicleManager:ApplyVehicleBuff: Attempt to apply buff (ID = %s) to vehicle", tostring(buff_id))
    return false
  end
  local EVehicleAttrType = UE.EVehicleAttrType
  local params = UE.TArray(UE.FSPVehicleAttrParam)
  for i = 1, 3 do
    local attr_name = buff_cfg["TempAttributeType" .. i]
    local attr_value = buff_cfg["TempAttributeValue" .. i]
    if nil ~= attr_name then
      local attr_enum = EVehicleAttrType[attr_name]
      if nil == attr_enum then
        _SP.Logger.LogWarn("s_CSM_RM_VehicleManager:ApplyVehicleBuff: Invalid vehicle attribute name [%s] at P_OutsideBuffTable row with ID = %s", tostring(attr_name), tostring(buff_id))
      elseif type(attr_value) == "number" then
        local param = UE.FSPVehicleAttrParam()
        param.Attr = attr_enum
        param.Value = attr_value * 1.0E-4
        params:Add(param)
      end
    end
  end
  if params:Length() < 1 then
    _SP.Logger.LogWarn("s_CSM_RM_VehicleManager:ApplyVehicleBuff: Failed to apply buff (ID = %s) with no valid attribute", tostring(buff_id))
    return false
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_RM_VehicleManager:ApplyVehicleBuff: ID = %s", tostring(buff_id))
  return self.RoleManager:ApplyVehicleBuff(buff_id, params)
end

function s_CSM_RM_VehicleManager:CancelVehicleBuff(buff_id)
  if self.RoleManager == nil then
    _SP.Logger.LogError("s_CSM_RM_VehicleManager:CancelVehicleBuff: RoleManager is nil")
    return false
  end
  return self.RoleManager:CancelVehicleBuff(buff_id)
end

function s_CSM_RM_VehicleManager:ClearVehicleBuffs()
  if self.RoleManager == nil then
    _SP.Logger.LogError("s_CSM_RM_VehicleManager:ClearVehicleBuffs: RoleManager is nil")
    return
  end
  self.RoleManager:ClearVehicleBuffs()
end

return s_CSM_RM_VehicleManager
