local s_CSM_CTUI_TrainCarBattleUISystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local WeaponIdInfo = {
  Cylinder = {WeaponIndex = 8, DepotID = 101},
  Cylinder2 = {WeaponIndex = 9, DepotID = 101}
}
local AmmoChangeDelay = 0.1

function s_CSM_CTUI_TrainCarBattleUISystem:OnConstruct(waitingList)
  self.OnShootTypeChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnDeadEyeChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function s_CSM_CTUI_TrainCarBattleUISystem:OnInitialize(waitingList)
  self.BattleFieldModule = self.ParentSubModule:GetOtherSubModule("BattleFieldModule")
  if self.BattleFieldModule then
    self.TrainCarBattleEventHandle = self.BattleFieldModule:RegisterShootingStageEvent(self, self.OnTrainCarBattleEvent)
  end
  self.bTrainCarBattleHUD = false
  self.MaxBulletNum = 6
  self.AmmoChangeDelayTime = 0
  self.bDeadEye = false
  self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnFastCoreTick)
end

function s_CSM_CTUI_TrainCarBattleUISystem:OnInitializeNetworkData(waitingList)
end

function s_CSM_CTUI_TrainCarBattleUISystem:OnActive()
  self:InitMobileOperationController()
end

function s_CSM_CTUI_TrainCarBattleUISystem:OnClear(waitingList)
  self:ClearLockTrackByTargetList_DeadEye()
  self:UnInitMobileOperationController()
end

function s_CSM_CTUI_TrainCarBattleUISystem:OnFastCoreTick(DeltaTime)
  if self.bTrainCarBattleHUD and _SP.WorldStateSystem:GetCurrentWorldState() == UE.EWorldState.EWS_Fight then
    local CharacterInfo = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
    if not CharacterInfo then
      return
    end
    self:UpdateTrainCarBattleInfoByTick(CharacterInfo, DeltaTime)
    self:UpdateDeadEyeInfoByTick(CharacterInfo, DeltaTime)
  end
end

function s_CSM_CTUI_TrainCarBattleUISystem:OnUnInitialize()
  if self.TrainCarBattleEventHandle then
    self.BattleFieldModule:UnRegisterShootingStageEvent(self.TrainCarBattleEventHandle)
    self.TrainCarBattleEventHandle = nil
  end
  if self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
end

function s_CSM_CTUI_TrainCarBattleUISystem:UpdateTrainCarBattleInfoByTick(CharacterInfo, TickDeltaTime)
  if not self.CurCylinder then
    return
  end
  local bHasAmmoEnergy, EnergyAmmoCur, EnergyAmmoMax = CharacterInfo:GetWeaponDepotAllBulletEnergy(nil, nil, self.CurCylinder.DepotID, self.CurCylinder.WeaponIndex)
  if not bHasAmmoEnergy then
    return
  end
  local c_UMG_Magazine = self.ParentSubModule:GetViewModel():GetWidgetLuaObject("UMG_TrainCarBattle_Magazine")
  if not c_UMG_Magazine then
    return
  end
  if self.AmmoChangeDelayTime > 0 then
    self.AmmoChangeDelayTime = self.AmmoChangeDelayTime - TickDeltaTime
  elseif not self.EnergyAmmoCur then
    self.EnergyAmmoCur = EnergyAmmoCur
    c_UMG_Magazine:UpdateMagazineInfoByTick(self.EnergyAmmoCur, TickDeltaTime)
  else
    local NextAmmoCur = self.EnergyAmmoCur
    if EnergyAmmoCur > self.EnergyAmmoCur then
      NextAmmoCur = self.EnergyAmmoCur + 1
    elseif EnergyAmmoCur < self.EnergyAmmoCur then
      NextAmmoCur = self.EnergyAmmoCur - 1
    end
    if c_UMG_Magazine:UpdateMagazineInfoByTick(NextAmmoCur, TickDeltaTime) then
      if NextAmmoCur > self.EnergyAmmoCur then
        self.AmmoChangeDelayTime = AmmoChangeDelay * 1.5
      elseif NextAmmoCur < self.EnergyAmmoCur then
        self.AmmoChangeDelayTime = AmmoChangeDelay * 0
      end
      self.EnergyAmmoCur = NextAmmoCur
    end
  end
  local c_UMG_Crosshair = self.ParentSubModule:GetViewModel():GetWidgetLuaObject("UMG_TrainCarBattle_Crosshair")
  if not c_UMG_Crosshair then
    return
  end
  c_UMG_Crosshair:UpdateCrosshairInfoByTick(CharacterInfo, TickDeltaTime)
end

function s_CSM_CTUI_TrainCarBattleUISystem:FakeReloadAmmo(TickDeltaTime)
  if self.bLoading == nil then
    self.bLoading = false
  end
  local ReloadTime = 0.5
  self.FakeReloadTme = self.FakeReloadTme or 0
  self.FakeReloadTme = self.FakeReloadTme + TickDeltaTime
  if ReloadTime < self.FakeReloadTme then
    self.FakeReloadTme = self.FakeReloadTme - ReloadTime
    self.AmmoInfo = self.AmmoInfo or 6
    if self.bLoading then
      self.AmmoInfo = self.AmmoInfo + 1
      if self.AmmoInfo >= self.MaxBulletNum then
        self.bLoading = false
      end
    else
      self.AmmoInfo = self.AmmoInfo - 1
      if self.AmmoInfo <= 0 then
        self.bLoading = true
      end
    end
  end
  return self.AmmoInfo or 6
end

function s_CSM_CTUI_TrainCarBattleUISystem:GetCurAmmoCount()
  if self.EnergyAmmoCur ~= nil then
    return self.EnergyAmmoCur
  end
  local CharacterInfo = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  if not CharacterInfo then
    return 0
  end
  local Cylinder = self.CurCylinder or WeaponIdInfo.Cylinder
  local bHasAmmoEnergy, EnergyAmmoCur = CharacterInfo:GetWeaponDepotAllBulletEnergy(nil, nil, Cylinder.DepotID, Cylinder.WeaponIndex)
  if not bHasAmmoEnergy then
    return 0
  end
  return EnergyAmmoCur
end

function s_CSM_CTUI_TrainCarBattleUISystem:OnTrainCarBattleEvent(EventType)
  _SP.Logger.LogWithGFrameNumber("s_CSM_CTUI_TrainCarBattleUISystem: OnTrainCarBattleEvent EventType %s self.ShootingStart %s self.ShootingType %s", tostring(EventType), tostring(self.ShootingStart), tostring(self.ShootingType))
  if EventType == UE.ESPShootingStageLuaEvent.StartShooting then
    if self.ShootingStart == nil or not self.ShootingStart then
      self:OnTrainCarBattleStart()
      self.ShootingStart = true
    end
  elseif EventType == UE.ESPShootingStageLuaEvent.FinishShooting then
    if self.ShootingStart then
      self:OnTrainCarBattleEnd()
      self.ShootingStart = nil
    end
  elseif EventType == UE.ESPShootingStageLuaEvent.CoverShooting then
    if self.ShootingStart and (self.ShootingType == nil or self.ShootingType ~= UE.ESPShootingStageLuaEvent.CoverShooting) then
      self.CurCylinder = WeaponIdInfo.Cylinder
      self:OnTrainCarBattleStartWithCoverShooting()
      self:OnSwitchShootType(UE.ESPShootingStageLuaEvent.CoverShooting)
      self.ShootingType = UE.ESPShootingStageLuaEvent.CoverShooting
    end
  elseif EventType == UE.ESPShootingStageLuaEvent.MoveShooting and self.ShootingStart and (self.ShootingType == nil or self.ShootingType ~= UE.ESPShootingStageLuaEvent.MoveShooting) then
    self.CurCylinder = WeaponIdInfo.Cylinder2
    self:OnTrainCarBattleStartWithMoveShooting()
    self:OnSwitchShootType(UE.ESPShootingStageLuaEvent.MoveShooting)
    self.ShootingType = UE.ESPShootingStageLuaEvent.MoveShooting
  end
end

function s_CSM_CTUI_TrainCarBattleUISystem:OnSwitchShootType(EventType)
  _SP.Logger.LogFormat("testt s_CSM_CTUI_TrainCarBattleUISystem: OnSwitchShootType EventType %s", EventType)
  self.OnShootTypeChanged:Broadcast(EventType)
end

function s_CSM_CTUI_TrainCarBattleUISystem:OnTrainCarBattleStart()
  _SP.Logger.LogFormat("s_CSM_CTUI_TrainCarBattleUISystem: OnTrainCarBattleStart")
  self.SwitcherHandle = _SP.SystemFunctionController:SwitchBackgroundGroup("MainHUD_TrainCarBattle", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic)
  self.bTrainCarBattleHUD = true
end

function s_CSM_CTUI_TrainCarBattleUISystem:OnTrainCarBattleEnd()
  _SP.Logger.LogFormat("s_CSM_CTUI_TrainCarBattleUISystem: OnTrainCarBattleEnd")
  if self.SwitcherHandle then
    self.SwitcherHandle:OnSystemExit()
    self.SwitcherHandle = nil
  end
  self.bTrainCarBattleHUD = false
  self:ClearLockTrackByTargetList_DeadEye()
  if self.bDeadEye then
    self.bDeadEye = false
    self.OnDeadEyeChanged:Broadcast(false)
  end
  self.ViewModel:CloseWidget("UMG_TrainCarBattle_DeadEyeMask")
  if self.MobileOperationController then
    self.MobileOperationController:DeActivate()
  end
end

function s_CSM_CTUI_TrainCarBattleUISystem:OnTrainCarBattleStartWithMoveShooting()
  _SP.Logger.LogFormat("s_CSM_CTUI_TrainCarBattleUISystem: OnTrainCarBattleStartWithMoveShooting")
  if self.MobileOperationController then
    self.MobileOperationController:SetMobileOperationType(_SP.DataManager.DataEnumTypeConfig.EMobileOperationType.TrainCarBattleWithMove)
    self.MobileOperationController:Activate()
  end
end

function s_CSM_CTUI_TrainCarBattleUISystem:OnTrainCarBattleStartWithCoverShooting()
  _SP.Logger.LogFormat("s_CSM_CTUI_TrainCarBattleUISystem: OnTrainCarBattleStartWithCoverShooting")
  if self.MobileOperationController then
    self.MobileOperationController:SetMobileOperationType(_SP.DataManager.DataEnumTypeConfig.EMobileOperationType.TrainCarBattleWithCover)
    self.MobileOperationController:Activate()
  end
end

function s_CSM_CTUI_TrainCarBattleUISystem:UpdateDeadEyeInfoByTick(CharacterInfo, TickDeltaTime)
  local bDeadEye = CharacterInfo:IsCurrentCharacterSpecialTagEnabled(10000)
  if self.bDeadEye ~= bDeadEye then
    self.bDeadEye = bDeadEye
    _SP.Logger.LogFormat("testt s_CSM_CTUI_TrainCarBattleUISystem: UpdateDeadEyeInfoByTick bDeadEye %s", bDeadEye)
    self.OnDeadEyeChanged:Broadcast(bDeadEye)
    if bDeadEye then
      self.ViewModel:OpenWidget("UMG_TrainCarBattle_DeadEyeMask")
    else
      self.ViewModel:CloseWidget("UMG_TrainCarBattle_DeadEyeMask")
    end
  end
  if bDeadEye then
    self:UpdateLockTrackByTargetList_DeadEye(CharacterInfo)
  else
    self:ClearLockTrackByTargetList_DeadEye()
  end
end

function s_CSM_CTUI_TrainCarBattleUISystem:InitMobileOperationController()
  local MobileOperationModule = self:GetOtherSubModule("MobileOperation")
  if not MobileOperationModule then
    return
  end
  self.MobileOperationController = MobileOperationModule:GetMobileOperationController("TrainCarBattleUI", {})
end

function s_CSM_CTUI_TrainCarBattleUISystem:UnInitMobileOperationController()
  if self.MobileOperationController then
    self.MobileOperationController:Release()
    self.MobileOperationController = nil
  end
end

function s_CSM_CTUI_TrainCarBattleUISystem:RegisterOnShootTypeChanged(luaobject, callback, ...)
  return self.OnShootTypeChanged:Register(luaobject, callback, ...)
end

function s_CSM_CTUI_TrainCarBattleUISystem:UnRegisterOnShootTypeChanged(bindID)
  self.OnShootTypeChanged:UnRegister(bindID)
end

function s_CSM_CTUI_TrainCarBattleUISystem:RegisterOnDeadEyeChanged(luaobject, callback, ...)
  return self.OnDeadEyeChanged:Register(luaobject, callback, ...)
end

function s_CSM_CTUI_TrainCarBattleUISystem:UnRegisterOnDeadEyeChanged(bindID)
  self.OnDeadEyeChanged:UnRegister(bindID)
end

function s_CSM_CTUI_TrainCarBattleUISystem:_buildSet(list)
  local set = {}
  for k, v in pairs(list) do
    set[v] = true
  end
  return set
end

function s_CSM_CTUI_TrainCarBattleUISystem:_diffIntList(newList, oldList)
  newList = newList or {}
  oldList = oldList or {}
  local newSet = self:_buildSet(newList)
  local oldSet = self:_buildSet(oldList)
  local added = {}
  local removed = {}
  for k, v in pairs(newList) do
    if not oldSet[v] then
      table.insert(added, v)
    end
  end
  for k, v in pairs(oldList) do
    if not newSet[v] then
      table.insert(removed, v)
    end
  end
  return added, removed
end

function s_CSM_CTUI_TrainCarBattleUISystem:UpdateLockTrackByTargetList_DeadEye(CharacterInfo)
  local NavModule = self:GetOtherSubModule("NavigationSubModule")
  local bHas, UIDList = CharacterInfo:GetNikkeStandPreviewList_CPP()
  if bHas then
    self.LockedUIDList = UIDList
    _SP.Logger.LogFormat("s_CSM_CTUI_TrainCarBattleUISystem:UpdateLockTrackByTargetList_DeadEye self.LockedUIDList len %s", #self.LockedUIDList)
    local AddList, RemoveList = self:_diffIntList(self.LockedUIDList, self.CurLockedList)
    self.CurLockedList = self.LockedUIDList
    for k, v in pairs(RemoveList) do
      NavModule:RemoveNavigationPoint(_SP.DataManager.DataEnumTypeConfig.NavType.TrainCarDeadEye, v)
    end
    for k, v in pairs(AddList) do
      local NavParam = NavModule:GetNavParam()
      NavParam.WorldID = _SP.ModuleManager:GetSubModule("WorldRegionModule"):GetCurrentWorldID()
      NavParam.bAutoExitNav = true
      NavParam.bTrackOnBorder = true
      NavParam.ConsumerID = v
      NavParam.SocketName = "soc_head_effect"
      NavParam.OffsetLocationX = 0
      NavParam.OffsetLocationY = 0
      NavParam.OffsetLocationZ = 0
      NavParam.FunctionConsumerType = UE.ESPActorType.e_at_Monster
      NavModule:SetNavigationPoint(_SP.DataManager.DataEnumTypeConfig.NavType.TrainCarDeadEye, v, NavParam)
    end
  elseif self.CurLockedList and next(self.CurLockedList) ~= nil then
    for k, v in pairs(self.CurLockedList) do
      NavModule:RemoveNavigationPoint(_SP.DataManager.DataEnumTypeConfig.NavType.TrainCarDeadEye, v)
    end
    self.CurLockedList = {}
  end
end

function s_CSM_CTUI_TrainCarBattleUISystem:ClearLockTrackByTargetList_DeadEye()
  if self.CurLockedList and next(self.CurLockedList) ~= nil then
    local NavModule = self:GetOtherSubModule("NavigationSubModule")
    for k, v in pairs(self.CurLockedList) do
      NavModule:RemoveNavigationPoint(_SP.DataManager.DataEnumTypeConfig.NavType.TrainCarDeadEye, v)
    end
    self.CurLockedList = {}
  end
end

return s_CSM_CTUI_TrainCarBattleUISystem
