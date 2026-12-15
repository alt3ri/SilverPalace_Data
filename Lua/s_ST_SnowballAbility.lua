local s_ST_SnowballAbility = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local PSM_NAME = "SM_Snowball"

function s_ST_SnowballAbility:OnConstruct(waitingList)
  self.RoleManager = nil
  self.PlayerDetailDataModule = nil
  self.InputSystem = nil
  self.LoadedCharacterIDs = {}
  self.CharacterCreatedEventID = nil
  self.Mouse0PressHandle = 0
  self.Mouse0ReleaseHandle = 0
end

function s_ST_SnowballAbility:OnInitialize(waitingList)
  self.RoleManager = _SP.ModuleManager:GetSubModule("RoleManager")
  self.PlayerDetailDataModule = _SP.ModuleManager:GetSubModule("PlayerDetailDataModule")
  if self.RoleManager == nil then
    _SP.Logger.LogError("s_ST_SnowballAbility:OnInitialize: RoleManager is nil")
  end
  if self.PlayerDetailDataModule == nil then
    _SP.Logger.LogError("s_ST_SnowballAbility:OnInitialize: PlayerDetailDataModule is nil")
  end
  if nil ~= _SP.CppEventCenter then
    self.CharacterCreatedEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnRoleManagerCharacterCreated, self, self.OnRoleManagerCharacterCreated)
  end
  self.InputSystem = _SP.ModuleManager:GetSubModule("InputSystem")
  if nil ~= self.InputSystem then
    local InputState = _SP.DataManager.DataEnumTypeConfig.InputState
    local InputLogicKey = _SP.DataManager.DataEnumTypeConfig.InputLogicKey
    self.Mouse0PressHandle = self.InputSystem:BindLogicKeyClickEvent(InputState.BigWorldNormal, InputLogicKey.LK_Key_Mouse0, UE.ESPInputTriggerType.Pressed, self, self.OnChargeStarted)
    self.Mouse0ReleaseHandle = self.InputSystem:BindLogicKeyClickEvent(InputState.BigWorldNormal, InputLogicKey.LK_Key_Mouse0, UE.ESPInputTriggerType.Released, self, self.OnChargeReleased)
  else
    _SP.Logger.LogError("s_ST_SnowballAbility:OnInitialize: InputSystem is nil")
  end
  _SP.Logger.Log("s_ST_SnowballAbility:OnInitialize done")
end

function s_ST_SnowballAbility:OnInitializeNetworkData(waitingList)
end

function s_ST_SnowballAbility:OnActive()
  _SP.Logger.Log("s_ST_SnowballAbility:OnActive triggering preload")
  self:_RequestPreload()
end

function s_ST_SnowballAbility:OnClear(waitingList)
end

function s_ST_SnowballAbility:OnUnInitialize()
  if self:IsInSnowball() then
    self:TryExitSnowball()
  end
  if self.RoleManager ~= nil and nil ~= self.RoleManager.RequestExtraPSMUnLoadForCharacter then
    for CharID, _ in pairs(self.LoadedCharacterIDs) do
      self.RoleManager:RequestExtraPSMUnLoadForCharacter(CharID, PSM_NAME)
    end
  end
  self.LoadedCharacterIDs = {}
  if nil ~= self.CharacterCreatedEventID then
    if nil ~= _SP.CppEventCenter then
      _SP.CppEventCenter:UnRegisterCppEvent(self.CharacterCreatedEventID)
    end
    self.CharacterCreatedEventID = nil
  end
  if nil ~= self.InputSystem then
    if 0 ~= self.Mouse0PressHandle then
      self.InputSystem:UnBindLogicKeyEvent(self.Mouse0PressHandle)
      self.Mouse0PressHandle = 0
    end
    if 0 ~= self.Mouse0ReleaseHandle then
      self.InputSystem:UnBindLogicKeyEvent(self.Mouse0ReleaseHandle)
      self.Mouse0ReleaseHandle = 0
    end
  end
  _SP.Logger.Log("s_ST_SnowballAbility:OnUnInitialize done")
end

function s_ST_SnowballAbility:_RequestPreload()
  if self.RoleManager == nil or nil == self.PlayerDetailDataModule then
    _SP.Logger.LogError("s_ST_SnowballAbility:_RequestPreload: deps nil")
    return
  end
  if nil == self.RoleManager.RequestExtraPSMLoadForCharacter then
    _SP.Logger.LogError("s_ST_SnowballAbility:_RequestPreload: RequestExtraPSMLoadForCharacter unavailable")
    return
  end
  local Targets = self:_ComputePreloadTargetCharIDs()
  if nil ~= self.RoleManager.RequestExtraPSMUnLoadForCharacter then
    for OldID, _ in pairs(self.LoadedCharacterIDs) do
      if not Targets[OldID] then
        self.RoleManager:RequestExtraPSMUnLoadForCharacter(OldID, PSM_NAME)
        self.LoadedCharacterIDs[OldID] = nil
      end
    end
  end
  for NewID, _ in pairs(Targets) do
    if not self.LoadedCharacterIDs[NewID] then
      local bDispatched = self.RoleManager:RequestExtraPSMLoadForCharacter(NewID, PSM_NAME)
      if bDispatched then
        self.LoadedCharacterIDs[NewID] = true
        _SP.Logger.Log(string.format("s_ST_SnowballAbility: SM_Snowball dispatched for CharID=%d", NewID))
      else
        _SP.Logger.LogWarn(string.format("s_ST_SnowballAbility: SM_Snowball NOT dispatched for CharID=%d", NewID))
      end
    end
  end
end

function s_ST_SnowballAbility:_ComputePreloadTargetCharIDs()
  local Targets = {}
  if self.PlayerDetailDataModule == nil then
    return Targets
  end
  local TeamData = self.PlayerDetailDataModule.SubSystems and self.PlayerDetailDataModule.SubSystems.TeamData
  if nil == TeamData or nil == TeamData.GetCurrentTeamCharacterCharacterIDsConst then
    return Targets
  end
  local MaleID = self.PlayerDetailDataModule:GetMainCharacterID_Male()
  local FemaleID = self.PlayerDetailDataModule:GetMainCharacterID_Female()
  local TeamCharacterIDs = TeamData:GetCurrentTeamCharacterCharacterIDsConst()
  if nil == TeamCharacterIDs then
    return Targets
  end
  for _, CharID in pairs(TeamCharacterIDs) do
    if MaleID and CharID == MaleID or FemaleID and CharID == FemaleID then
      Targets[CharID] = true
    end
  end
  return Targets
end

function s_ST_SnowballAbility:OnRoleManagerCharacterCreated()
  _SP.Logger.Log("s_ST_SnowballAbility:OnRoleManagerCharacterCreated")
  self:_RequestPreload()
end

function s_ST_SnowballAbility:TryEnterSnowball()
  _SP.Logger.Log("s_ST_SnowballAbility:TryEnterSnowball")
  if self.RoleManager == nil then
    return false, "rm_nil"
  end
  if self:IsInSnowball() then
    return true, "already_snowball"
  end
  if nil == self.RoleManager.ActiveExtraPosture then
    _SP.Logger.LogError("s_ST_SnowballAbility:TryEnterSnowball: ActiveExtraPosture missing")
    return false, "cpp_missing"
  end
  if not self.RoleManager:ActiveExtraPosture(PSM_NAME, true) then
    _SP.Logger.Log("s_ST_SnowballAbility:TryEnterSnowball: C++ declined")
    return false, "cpp_rejected"
  end
  _SP.Logger.Log("s_ST_SnowballAbility:TryEnterSnowball ok")
  return true, nil
end

function s_ST_SnowballAbility:TryExitSnowball()
  _SP.Logger.Log("s_ST_SnowballAbility:TryExitSnowball")
  if self.RoleManager == nil then
    return false
  end
  if not self:IsInSnowball() then
    return true
  end
  if nil == self.RoleManager.DeActiveExtraPosture then
    _SP.Logger.LogError("s_ST_SnowballAbility:TryExitSnowball: DeActiveExtraPosture missing")
    return false
  end
  self.RoleManager:DeActiveExtraPosture(PSM_NAME)
  _SP.Logger.Log("s_ST_SnowballAbility:TryExitSnowball ok")
  return true
end

function s_ST_SnowballAbility:IsInSnowball()
  if self.RoleManager == nil or nil == self.RoleManager.GetActivatedExtraPSMName then
    return false
  end
  return self.RoleManager:GetActivatedExtraPSMName() == PSM_NAME
end

function s_ST_SnowballAbility:_GetCppRoleManagerSystem()
  if _SP.OwningGameInstance == nil then
    return nil
  end
  local SystemManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance)
  if nil == SystemManager then
    return nil
  end
  return SystemManager:GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
end

function s_ST_SnowballAbility:OnChargeStarted()
  if not self:IsInSnowball() then
    return
  end
  local CppRM = self:_GetCppRoleManagerSystem()
  if nil == CppRM then
    _SP.Logger.LogError("s_ST_SnowballAbility:OnChargeStarted: C++ RoleManagerSystem is nil")
    return
  end
  local Config = self.SubModuleConfig
  local Factor = Config and Config.ChargeRateFactor or 1.0
  local SnowballPSM = UE.UPostureStateMachine_Snowball
  if nil == SnowballPSM or nil == SnowballPSM.MakeChargeStartedMessage then
    _SP.Logger.LogError("s_ST_SnowballAbility:OnChargeStarted: MakeChargeStartedMessage unavailable")
    return
  end
  local Message = SnowballPSM.MakeChargeStartedMessage(Factor)
  CppRM:AddCurrentCharacterPostureGameplayMessage(Message)
end

function s_ST_SnowballAbility:OnChargeReleased()
  if not self:IsInSnowball() then
    return
  end
  local CppRM = self:_GetCppRoleManagerSystem()
  if nil == CppRM then
    _SP.Logger.LogError("s_ST_SnowballAbility:OnChargeReleased: C++ RoleManagerSystem is nil")
    return
  end
  local SnowballPSM = UE.UPostureStateMachine_Snowball
  if nil == SnowballPSM or nil == SnowballPSM.MakeChargeReleasedMessage then
    _SP.Logger.LogError("s_ST_SnowballAbility:OnChargeReleased: MakeChargeReleasedMessage unavailable")
    return
  end
  local Message = SnowballPSM.MakeChargeReleasedMessage()
  CppRM:AddCurrentCharacterPostureGameplayMessage(Message)
end

return s_ST_SnowballAbility
