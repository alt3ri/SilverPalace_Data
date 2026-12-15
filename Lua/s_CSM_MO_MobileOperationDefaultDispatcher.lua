local s_CSM_MO_MobileOperationDefaultDispatcher = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local HORSE_DRIFT_ENTRY_ID = 9
local HORSE_RACE_DRIFT_ENTRY_ID = 15

function s_CSM_MO_MobileOperationDefaultDispatcher:OnConstruct(waitingList)
  self.OperationStateMap = {}
  self.CurOperationStateName = ""
  self.CanEnterFlyingHorse = false
  self.OnCanEnterFlyingHorseChange = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.bCanEnterDrift = false
  self.OnRideRunOrSprintChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.CurCharacterMoveState = UE.ESPMoveState.Walk
  self.OnCurMoveStateChange = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.bObserveCameraActive = false
  self.OnObserveCameraActiveChange = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.bIsVaultOrMantleManualValid = false
  self.OnEnterVaultOrMantleManualValid = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.bCoreTick = true
end

function s_CSM_MO_MobileOperationDefaultDispatcher:OnInitialize(waitingList)
  self.MobileOperationSystem = self:GetSubModuleOtherSystem("MobileOperation")
  self.RoleManagerModule = self:GetOtherSubModule("RoleManager")
  self.SpecialMoveSystem_CPP = UE.USPSpecialMoveManager.Get(_SP.GetWorld())
  self.CharacterInfo = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  self.WorldEnemyEncounterModule = self:GetOtherSubModule("WorldEnemyEncounter")
  if self.WorldEnemyEncounterModule then
    self.OnDeclareWarStateChangedHandle = self.WorldEnemyEncounterModule:RegisterOnSelectableTargetStateChange(self, self.OnDeclareWarStateChanged)
  end
  self.RaceCharacterManagerModule = self:GetOtherSubModule("RaceCharacterManager")
  self.SystemObserverModule = self:GetOtherSubModule("SystemStateObserver")
  if self.SystemObserverModule then
    self.OnSystemStateChangedHandle = self.SystemObserverModule:RegisterStateChanged(_SP.DataManager.DataEnumTypeConfig.SystemDisableSource.SpecialMoveAccurate, self, self.OnSpecialMoveChanged)
  end
  local SM_RoleManager = self:GetOtherSubModule("RoleManager")
  if not SM_RoleManager then
    _SP.Logger.LogError("s_CSM_MO_MobileOperationDefaultDispatcher:OnInitialize SM_RoleManager is nil pls check")
    return
  end
  self.s_CSM_RM_VehicleManager = SM_RoleManager:GetSubModuleSystem("VehicleManager")
  if not self.s_CSM_RM_VehicleManager then
    _SP.Logger.LogError("s_CSM_MO_MobileOperationDefaultDispatcher:OnInitialize s_CSM_RM_VehicleManager is nil pls check")
    return
  end
end

function s_CSM_MO_MobileOperationDefaultDispatcher:OnUnInitialize()
  if self.OnSystemStateChangedHandle then
    self.SystemObserverModule:UnRegisterStateChanged(self.OnSystemStateChangedHandle)
    self.OnSystemStateChangedHandle = nil
  end
  if self.OnDeclareWarStateChangedHandle then
    self.WorldEnemyEncounterModule:UnRegisterOnSelectableTargetStateChange(self.OnDeclareWarStateChangedHandle)
    self.OnDeclareWarStateChangedHandle = nil
  end
end

function s_CSM_MO_MobileOperationDefaultDispatcher:OnInitializeNetworkData(waitingList)
end

function s_CSM_MO_MobileOperationDefaultDispatcher:OnActive()
  self:InitMobileOperationController()
end

function s_CSM_MO_MobileOperationDefaultDispatcher:OnClear(waitingList)
  self:UnInitMobileOperationController()
end

function s_CSM_MO_MobileOperationDefaultDispatcher:OnCoreTick(DeltaTime)
  if not self.bCoreTick then
    return
  end
  if self.RoleManagerModule then
    local CanVehicleEnterFlyingMode = self.RoleManagerModule:CanVehicleEnterFlyingMode()
    if CanVehicleEnterFlyingMode ~= self.CanEnterFlyingHorse then
      self.CanEnterFlyingHorse = CanVehicleEnterFlyingMode
      self.OnCanEnterFlyingHorseChange:Broadcast(self.CanEnterFlyingHorse)
    end
  end
  if self.CharacterInfo then
    local CurMoveState = self.CharacterInfo:GetCurControlCharacterMoveState()
    if CurMoveState ~= self.CurCharacterMoveState then
      self.OnCurMoveStateChange:Broadcast(self.CurCharacterMoveState, CurMoveState)
      self.CurCharacterMoveState = CurMoveState
    end
    if _SP.ModuleManager.CurrentModule.ModuleType ~= _SP.CommonDefine.ModuleType.HorseRace then
      local Ret, bCanEnterDrift = self.CharacterInfo:GetRidingCanEnterDrift()
      if bCanEnterDrift ~= self.bCanEnterDrift then
        self.OnRideRunOrSprintChanged:Broadcast(self.bCanEnterDrift, bCanEnterDrift)
        self.bCanEnterDrift = bCanEnterDrift
        self.ParentSubModule:UpdateMobileOperationEntryState({HORSE_DRIFT_ENTRY_ID})
      end
    end
  end
  if _SP.ModuleManager.CurrentModule.ModuleType == _SP.CommonDefine.ModuleType.HorseRace and self.RaceCharacterManagerModule then
    local bCanEnterDrift = self.RaceCharacterManagerModule:GetCurrentRCCanEnterDrift()
    if bCanEnterDrift ~= self.bCanEnterDrift then
      self.OnRideRunOrSprintChanged:Broadcast(self.bCanEnterDrift, bCanEnterDrift)
      self.bCanEnterDrift = bCanEnterDrift
      self.ParentSubModule:UpdateMobileOperationEntryState({HORSE_RACE_DRIFT_ENTRY_ID})
    end
  end
  local bObserveCameraActive = _SP.CameraSystem:IsObserveCameraActive()
  if bObserveCameraActive ~= self.bObserveCameraActive then
    self.bObserveCameraActive = bObserveCameraActive
    self.OnObserveCameraActiveChange:Broadcast(self.bObserveCameraActive)
  end
  local bIsVaultOrMantleManualValid = self.SpecialMoveSystem_CPP:IsVaultOrMantleManualValid()
  if bIsVaultOrMantleManualValid ~= self.bIsVaultOrMantleManualValid then
    self.bIsVaultOrMantleManualValid = bIsVaultOrMantleManualValid
    self.OnEnterVaultOrMantleManualValid:Broadcast(self.bIsVaultOrMantleManualValid)
  end
end

function s_CSM_MO_MobileOperationDefaultDispatcher:InitMobileOperationController()
  self.MobileOperationController = self.ParentSubModule:GetMobileOperationController("Default")
  if self.MobileOperationController then
    local DefaultMobileOperationType = _SP.DataManager.DataEnumTypeConfig.EMobileOperationType.Normal
    local CurMainModuleType = _SP.ModuleManager.CurrentModule.ModuleType
    if CurMainModuleType == _SP.CommonDefine.ModuleType.Dungeon then
      DefaultMobileOperationType = _SP.DataManager.DataEnumTypeConfig.EMobileOperationType.Dungeon
    elseif CurMainModuleType == _SP.CommonDefine.ModuleType.HorseRace then
      DefaultMobileOperationType = _SP.DataManager.DataEnumTypeConfig.EMobileOperationType.HorseRace
    elseif CurMainModuleType == _SP.CommonDefine.ModuleType.WantedPoster then
      DefaultMobileOperationType = _SP.DataManager.DataEnumTypeConfig.EMobileOperationType.WantedPoster
    end
    self.MobileOperationController:SetMobileOperationType(DefaultMobileOperationType)
    self.MobileOperationController:Activate()
  end
end

function s_CSM_MO_MobileOperationDefaultDispatcher:UnInitMobileOperationController()
  if self.MobileOperationController then
    self.MobileOperationController:Release()
    self.MobileOperationController = nil
  end
end

function s_CSM_MO_MobileOperationDefaultDispatcher:OnDeclareWarStateChanged(NPCInstanceID, bDeclareWar, TargetLocation)
  if not self.MobileOperationController then
    return
  end
  if bDeclareWar then
    self.MobileOperationController:SetMobileOperationType(_SP.DataManager.DataEnumTypeConfig.EMobileOperationType.DeclareWar)
  else
    self.MobileOperationController:SetMobileOperationType(_SP.DataManager.DataEnumTypeConfig.EMobileOperationType.Normal)
  end
end

function s_CSM_MO_MobileOperationDefaultDispatcher:OnSpecialMoveChanged(NewState)
  if not self.MobileOperationSystem then
    return
  end
  if NewState == UE.ECharacterSpecialMoveState.CS_SM_NarrowWalking then
    self.bDisableMobileOperationBySpecialMove = true
    self.MobileOperationSystem:DisableAllMobileOperation()
  elseif NewState == UE.ECharacterSpecialMoveState.CS_SM_Crouching then
    self.bDisableMobileOperationBySpecialMove = true
    self.MobileOperationSystem:DisableAllMobileOperation()
  elseif self.bDisableMobileOperationBySpecialMove then
    self.bDisableMobileOperationBySpecialMove = false
    self.MobileOperationSystem:RefreshCurMobileOperation()
  end
end

function s_CSM_MO_MobileOperationDefaultDispatcher:RegisterOnCanEnterFlyingHorseChange(LuaObject, Callback, ...)
  return self.OnCanEnterFlyingHorseChange:Register(LuaObject, Callback, ...)
end

function s_CSM_MO_MobileOperationDefaultDispatcher:UnRegisterOnCanEnterFlyingHorseChange(BindID)
  self.OnCanEnterFlyingHorseChange:UnRegister(BindID)
end

function s_CSM_MO_MobileOperationDefaultDispatcher:RegisterOnRideRunOrSprintChange(LuaObject, Callback, ...)
  return self.OnRideRunOrSprintChanged:Register(LuaObject, Callback, ...)
end

function s_CSM_MO_MobileOperationDefaultDispatcher:UnRegisterOnRideRunOrSprintChange(BindID)
  self.OnRideRunOrSprintChanged:UnRegister(BindID)
end

function s_CSM_MO_MobileOperationDefaultDispatcher:RegisterOnCurMoveStateChange(LuaObject, Callback, ...)
  return self.OnCurMoveStateChange:Register(LuaObject, Callback, ...)
end

function s_CSM_MO_MobileOperationDefaultDispatcher:UnRegisterOnCurMoveStateChange(BindID)
  self.OnCurMoveStateChange:UnRegister(BindID)
end

function s_CSM_MO_MobileOperationDefaultDispatcher:RegisterOnObserveCameraActiveChange(LuaObject, Callback, ...)
  return self.OnObserveCameraActiveChange:Register(LuaObject, Callback, ...)
end

function s_CSM_MO_MobileOperationDefaultDispatcher:UnRegisterOnObserveCameraActiveChange(BindID)
  self.OnObserveCameraActiveChange:UnRegister(BindID)
end

function s_CSM_MO_MobileOperationDefaultDispatcher:RegisterOnEnterVaultOrMantleManualValid(LuaObject, Callback, ...)
  return self.OnEnterVaultOrMantleManualValid:Register(LuaObject, Callback, ...)
end

function s_CSM_MO_MobileOperationDefaultDispatcher:UnRegisterOnEnterVaultOrMantleManualValid(BindID)
  self.OnEnterVaultOrMantleManualValid:UnRegister(BindID)
end

return s_CSM_MO_MobileOperationDefaultDispatcher
