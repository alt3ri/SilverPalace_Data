local s_CSM_UIC_HorseRiding = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_UIC_HorseRiding:OnConstruct(waitingList)
  self.bIsSprinting = false
  self.bIsDrifting = false
  self.bIsRiding = false
  self.bIsStaminaDecreased = false
  self.bGrounded = false
  self.bGroundFlyUnlocked = false
  self.bAirFlyUnlocked = false
  self.bCoreTick = true
  self.CurGroundStamina = 0
  self.MaxGroundStamina = 0
  self.CurFlyStamina = 0
  self.MaxFlyStamina = 0
  self.CurSpeed = 0
  self.CurBoostBuffRank = -1
  self.RideStaminaPercent_Ground = 0
  self.RideStaminaPercent_Fly = 0
  self.CurVehicleSubstate = nil
  self.PrevOperationTipType = nil
  self.OnRidingChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnRideSprintChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnRideDriftChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnGroundFlyUnlockStateChangedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnAirFlyUnlockStateChangedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnBoostRankChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnRideCoreTickMultiDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function s_CSM_UIC_HorseRiding:OnInitialize(waitingList)
  self.OperationTipController = self.ParentSubModule:GetOperationTipController("FlyingHorseFalling")
  if self.OperationTipController then
    self.OperationTipController:SetOperationType(_SP.DataManager.DataEnumTypeConfig.OperationType.FlyHorseFalling)
  end
  local SM_RoleManager = self:GetOtherSubModule("RoleManager")
  if not SM_RoleManager then
    _SP.Logger.LogError("s_CSM_UIC_HorseRiding:OnInitialize SM_RoleManager is nil pls check")
    return
  end
  self.s_CSM_RM_VehicleManager = SM_RoleManager:GetSubModuleSystem("VehicleManager")
  if not self.s_CSM_RM_VehicleManager then
    _SP.Logger.LogError("s_CSM_UIC_HorseRiding:OnInitialize s_CSM_RM_VehicleManager is nil pls check")
    return
  end
  self.RoleManagerModule = self:GetOtherSubModule("RoleManager")
  self.SystemObserverModule = self:GetOtherSubModule("SystemStateObserver")
  if self.SystemObserverModule then
    self.OnVehicleSubstateChangedHandle = self.SystemObserverModule:RegisterStateChanged(_SP.DataManager.DataEnumTypeConfig.SystemDisableSource.VehicleSubstate, self, self.OnVehicleSubstateChanged)
    self.CurVehicleSubstate = self.SystemObserverModule:GetConditionState(_SP.DataManager.DataEnumTypeConfig.SystemDisableSource.VehicleSubstate)
  end
  self.CharacterInfo = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  self:InitMobileOperationController()
end

function s_CSM_UIC_HorseRiding:OnUnInitialize()
  self:UnInitMobileOperationController()
  if self.OnVehicleSubstateChangedHandle and self.SystemObserverModule then
    self.SystemObserverModule:UnRegisterStateChanged(_SP.DataManager.DataEnumTypeConfig.SystemDisableSource.VehicleSubstate, self.OnVehicleSubstateChangedHandle)
    self.OnVehicleSubstateChangedHandle = nil
  end
  if self.OperationTipController then
    self.OperationTipController:Release()
    self.OperationTipController = nil
  end
end

function s_CSM_UIC_HorseRiding:OnActive()
end

function s_CSM_UIC_HorseRiding:OnClear(waitingList)
  self:UnRegisterFastCoreTick()
end

function s_CSM_UIC_HorseRiding:OnCoreTick(DeltaTime)
  if not self.bCoreTick then
    return
  end
  if not self.CharacterInfo or not self.RoleManagerModule then
    return
  end
  local CurMainModuleType = self.ParentSubModule.MainModule:GetModuleType()
  if CurMainModuleType == _SP.CommonDefine.ModuleType.HorseRace then
    return
  end
  local Ret_Riding, bIsRiding = self.CharacterInfo:GetRidingMode()
  if bIsRiding then
    if not self.bGroundFlyUnlocked then
      local bGroundFlyUnlocked = self:GetHorseGroundFlyUnlocked()
      if self.bGroundFlyUnlocked ~= bGroundFlyUnlocked then
        self.bGroundFlyUnlocked = bGroundFlyUnlocked
        self.OnGroundFlyUnlockStateChangedDelegate:Broadcast(self.bGroundFlyUnlocked)
      end
    end
    if not self.bAirFlyUnlocked then
      local bAirFlyUnlocked = self:GetHorseAirFlyUnlocked()
      if self.bAirFlyUnlocked ~= bAirFlyUnlocked then
        self.bAirFlyUnlocked = bAirFlyUnlocked
        self.OnAirFlyUnlockStateChangedDelegate:Broadcast(self.bAirFlyUnlocked)
      end
    end
  end
  if bIsRiding ~= self.bIsRiding then
    self.bIsRiding = bIsRiding
    if self.bIsRiding then
      local Ret_Drift, bIsDrifting = self.CharacterInfo:GetRidingDrifting()
      local Ret_Sprint, bIsSprinting = self.CharacterInfo:GetRidingSprintMode()
      self.bIsSprinting = bIsSprinting
      self.bIsDrifting = bIsDrifting
      local CurGroundStamina, MaxGroundStamina, CurFlyStamina, MaxFlyStamina = self.CharacterInfo:GetHorseAllStamina_CPP()
      self.CurGroundStamina = CurGroundStamina
      self.MaxGroundStamina = MaxGroundStamina
      self.CurFlyStamina = CurFlyStamina
      self.MaxFlyStamina = MaxFlyStamina
      self:RefreshMobileOperationType()
    else
      self.CurVehicleSubstate = nil
      self.CurBoostBuffRank = -1
      self:RefreshFlyHorseOperationTip()
      self:RefreshMobileOperationType()
      self:UnRegisterFastCoreTick()
    end
    self.OnRidingChanged:Broadcast(self.bIsRiding)
    if self.bIsRiding then
      self:RegisterFastCoreTick()
    else
      self.OnRideSprintChanged:Broadcast(false)
      self.OnRideDriftChanged:Broadcast(false)
    end
  end
  if self.bIsRiding then
    self:UpdateRiderData()
  end
end

function s_CSM_UIC_HorseRiding:RegisterFastCoreTick()
  self:UnRegisterFastCoreTick()
  self.OnFastCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnFastCoreTick)
end

function s_CSM_UIC_HorseRiding:UnRegisterFastCoreTick()
  if self.OnFastCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.OnFastCoreTickHandle)
    self.OnFastCoreTickHandle = nil
  end
end

function s_CSM_UIC_HorseRiding:OnFastCoreTick(DeltaTime)
  if not self.bCoreTick then
    return
  end
  self:UpdateRiderData_FastTick(DeltaTime)
end

function s_CSM_UIC_HorseRiding:UpdateRiderData()
  local bIsRiding, bWithWings, bWithWingsOnGrounded = self.RoleManagerModule:GetRidingStateDetail()
  self.bWithWings = bWithWings
  self.bWithWingsOnGrounded = bWithWingsOnGrounded
  if self.bWithWings and not self.bWithWingsOnGrounded then
    if self.bIsDrifting then
      self.bIsDrifting = false
      self.OnRideDriftChanged:Broadcast(self.bIsDrifting)
    end
  else
    local Ret_Drift, bIsDrifting = self.CharacterInfo:GetRidingDrifting()
    if bIsDrifting ~= self.bIsDrifting then
      self.bIsDrifting = bIsDrifting
      self.OnRideDriftChanged:Broadcast(self.bIsDrifting)
    end
  end
  local Ret_Sprint, bIsSprinting = self.CharacterInfo:GetRidingSprintMode()
  if bIsSprinting ~= self.bIsSprinting then
    self.bIsSprinting = bIsSprinting
    self.OnRideSprintChanged:Broadcast(self.bIsSprinting)
  end
  if self.bIsDrifting then
    local Ret_Step, CurBoostBuffRank = self.CharacterInfo:GetBoostBuffRank()
    if self.CurBoostBuffRank ~= CurBoostBuffRank then
      self.OnBoostRankChanged:Broadcast(CurBoostBuffRank, self.CurBoostBuffRank)
      self.CurBoostBuffRank = CurBoostBuffRank
    end
  elseif -1 ~= self.CurBoostBuffRank then
    self.OnBoostRankChanged:Broadcast(-1, self.CurBoostBuffRank)
    self.CurBoostBuffRank = -1
  end
  self:RefreshMobileOperationType()
  self:RefreshFlyHorseOperationTip()
end

function s_CSM_UIC_HorseRiding:UpdateRiderData_FastTick(DeltaTime)
  local CurGroundStamina, MaxGroundStamina, CurFlyStamina, MaxFlyStamina = self.CharacterInfo:GetHorseAllStamina_CPP()
  if CurGroundStamina and MaxGroundStamina and MaxGroundStamina > 0 then
    self.CurGroundStamina = CurGroundStamina
    self.MaxGroundStamina = MaxGroundStamina
    self.RideStaminaPercent_Ground = CurGroundStamina / MaxGroundStamina
  end
  if CurFlyStamina and MaxFlyStamina and MaxFlyStamina > 0 then
    self.CurFlyStamina = CurFlyStamina
    self.MaxFlyStamina = MaxFlyStamina
    self.RideStaminaPercent_Fly = CurFlyStamina / MaxFlyStamina
  end
  if self.bIsDrifting then
    local BootEnergy, LevelEnergy = self.CharacterInfo:GetHorseBoostEnergyInfo_CPP()
    if BootEnergy and LevelEnergy then
      local CurBoostEnergyPercent = BootEnergy / LevelEnergy
      if 0 == BootEnergy and 0 == LevelEnergy then
        CurBoostEnergyPercent = 1
      end
      self.RideBoostBarPercent = CurBoostEnergyPercent
    end
  end
  self.OnRideCoreTickMultiDelegate:Broadcast(DeltaTime)
end

function s_CSM_UIC_HorseRiding:IsGroundStaminaMax()
  return self.CurGroundStamina and self.CurGroundStamina == self.MaxGroundStamina
end

function s_CSM_UIC_HorseRiding:OnVehicleSubstateChanged(VehicleSubstate)
  self.CurVehicleSubstate = VehicleSubstate
  self:RefreshFlyHorseOperationTip()
end

function s_CSM_UIC_HorseRiding:IsFlyHorseHoverSubstate(VehicleSubstate)
  return nil ~= VehicleSubstate and VehicleSubstate == UE.EVehicleSubstate.Floating
end

function s_CSM_UIC_HorseRiding:IsFlyHorseFallingSubstate(VehicleSubstate)
  if nil == VehicleSubstate or nil == UE.EVehicleSubstate then
    return false
  end
  local bIsFalling = VehicleSubstate == UE.EVehicleSubstate.Falling or VehicleSubstate == UE.EVehicleSubstate.FlyingDown
  return bIsFalling
end

function s_CSM_UIC_HorseRiding:RefreshFlyHorseOperationTip()
  if not self.OperationTipController then
    return
  end
  local OperationType
  if self.bIsRiding and self.RoleManagerModule and not self.bWithWingsOnGrounded then
    local bInFlyHorseFalling = self:IsFlyHorseFallingSubstate(self.CurVehicleSubstate)
    if bInFlyHorseFalling then
      OperationType = _SP.DataManager.DataEnumTypeConfig.OperationType.FlyHorseFalling
    end
  end
  if OperationType then
    if OperationType ~= self.PrevOperationTipType then
      self.OperationTipController:SetOperationType(OperationType)
      if not self.PrevOperationTipType then
        self.OperationTipController:Activate()
      end
      self.PrevOperationTipType = OperationType
    end
  else
    self.PrevOperationTipType = nil
    self.OperationTipController:DeActivate()
  end
end

function s_CSM_UIC_HorseRiding:GetHorseVehicleManager()
  return self.s_CSM_RM_VehicleManager
end

function s_CSM_UIC_HorseRiding:GetCurSpeed()
  return self.CurSpeed or 0
end

function s_CSM_UIC_HorseRiding:GetRideStaminaPercent_Ground()
  return self.RideStaminaPercent_Ground or 0
end

function s_CSM_UIC_HorseRiding:GetRideStaminaPercent_Fly()
  return self.RideStaminaPercent_Fly or 0
end

function s_CSM_UIC_HorseRiding:GetRideBoostBarPercent()
  return self.RideBoostBarPercent or 0
end

function s_CSM_UIC_HorseRiding:GetRideBoostBuffRank()
  return self.CurBoostBuffRank or 0
end

function s_CSM_UIC_HorseRiding:InitMobileOperationController()
  local MobileOperationModule = self:GetOtherSubModule("MobileOperation")
  if not MobileOperationModule then
    return
  end
  self.MobileOperationController = MobileOperationModule:GetMobileOperationController("Ride", {
    _SP.DataManager.DataEnumTypeConfig.EMobileOperationType.Ride,
    _SP.DataManager.DataEnumTypeConfig.EMobileOperationType.FlyHorse
  })
  _SP.Logger.Log("s_CSM_UIC_HorseRiding:InitMobileOperationController")
end

function s_CSM_UIC_HorseRiding:UnInitMobileOperationController()
  if self.MobileOperationController then
    self.MobileOperationController:Release()
    self.MobileOperationController = nil
  end
end

function s_CSM_UIC_HorseRiding:RefreshMobileOperationType()
  if not self.MobileOperationController or not self.RoleManagerModule then
    return
  end
  if not self.bIsRiding then
    self.MobileOperationOperationType = nil
    self.MobileOperationController:DeActivate()
    return
  end
  local MobileOperationOperationType = _SP.DataManager.DataEnumTypeConfig.EMobileOperationType.Ride
  if self.bWithWings and not self.bWithWingsOnGrounded then
    MobileOperationOperationType = _SP.DataManager.DataEnumTypeConfig.EMobileOperationType.FlyHorse
  end
  if self.MobileOperationOperationType ~= MobileOperationOperationType then
    self.MobileOperationOperationType = MobileOperationOperationType
    self.MobileOperationController:SetMobileOperationType(MobileOperationOperationType)
    self.MobileOperationController:Activate()
  end
end

function s_CSM_UIC_HorseRiding:GetHorseGroundFlyUnlocked()
  if not self.s_CSM_RM_VehicleManager then
    return true
  end
  return self.s_CSM_RM_VehicleManager:GetGroundWingJumpUnlocked()
end

function s_CSM_UIC_HorseRiding:GetHorseAirFlyUnlocked()
  if not self.s_CSM_RM_VehicleManager then
    return true
  end
  return self.s_CSM_RM_VehicleManager:GetFlyWingJumpUnlocked()
end

function s_CSM_UIC_HorseRiding:RegisterGroundFlyUnlock(Object, Callback)
  return self.OnGroundFlyUnlockStateChangedDelegate:Register(Object, Callback)
end

function s_CSM_UIC_HorseRiding:UnRegisterGroundFlyUnlock(BindID)
  if BindID then
    self.OnGroundFlyUnlockStateChangedDelegate:UnRegister(BindID)
  end
end

function s_CSM_UIC_HorseRiding:RegisterAirFlyUnlock(Object, Callback)
  return self.OnAirFlyUnlockStateChangedDelegate:Register(Object, Callback)
end

function s_CSM_UIC_HorseRiding:UnRegisterAirFlyUnlock(BindID)
  if BindID then
    self.OnAirFlyUnlockStateChangedDelegate:UnRegister(BindID)
  end
end

return s_CSM_UIC_HorseRiding
