local s_BW_LanternAbility = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local PSM_NAME = "Tour_FlashLight"
local FOCUS_DISABLE_REASON = "LanternGameplay"
local FOCUS_FAMILY_SYSTEM_NAMES = {
  "Focus",
  "Capture",
  "Observe",
  "Expose"
}

local function GetFocusConfig(Key, Default)
  if _SP == nil or nil == _SP.DataManager or nil == _SP.DataManager.DBConfig then
    return Default
  end
  local ok, Value = pcall(function()
    return _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_FocusConfig, Key)
  end)
  if ok and nil ~= Value then
    local Number = tonumber(Value)
    if nil ~= Number then
      return Number
    end
  end
  return Default
end

local function GetInputHubSystem()
  if UE == nil or nil == UE.USPGameSystemManager or nil == UE.USPInputHubSystem then
    return nil
  end
  return UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPInputHubSystem.StaticClass())
end

function s_BW_LanternAbility:_SetFocusFamilyDisabled(bDisabled)
  local SFC = _SP.SystemFunctionController
  if nil == SFC or nil == SFC.Config or nil == SFC.Config.SystemFunctionType then
    return
  end
  local Types = SFC.Config.SystemFunctionType
  for _, SystemName in ipairs(FOCUS_FAMILY_SYSTEM_NAMES) do
    local FunctionType = Types[SystemName]
    if nil ~= FunctionType then
      if bDisabled then
        SFC:SetSystemFunctionDisable(FunctionType, FOCUS_DISABLE_REASON)
      else
        SFC:StopSystemFunctionDisable(FunctionType, FOCUS_DISABLE_REASON)
      end
    end
  end
end

function s_BW_LanternAbility:_RefreshTimingConfig()
  local C = self.SubModuleConfig or {}
  self.FXEnterDuration = GetFocusConfig("FXEnterDuration", C.FXEnterDuration or 1.46)
  self.FXAppearDuration = GetFocusConfig("FXAppearDuration", C.FXAppearDuration or 1.32)
  self.FXExitDuration = GetFocusConfig("FXExitDuration", C.FXExitDuration or 0.0)
  self.FXDissolveTime = GetFocusConfig("FXDissolveTime", C.FXDissolveTime or 0.0)
  self.MeshEnterDuration = GetFocusConfig("MeshEnterDuration", C.MeshEnterDuration or 0.5)
  self.MeshExitDuration = GetFocusConfig("MeshExitDuration", C.MeshExitDuration or 0.5)
  self.LanternAnimationEnterTime = GetFocusConfig("LanternAnimationEnterTime", C.LanternAnimationEnterTime or 2.03)
  self.LanternAnimationExitTime = GetFocusConfig("LanternAnimationExitTime", C.LanternAnimationExitTime or 2.22)
end

function s_BW_LanternAbility:OnConstruct(waitingList)
  self.RoleManager = nil
  self.PlayerDetailDataModule = nil
  self.InteractingObjectModule = nil
  self.LoadedCharacterIDs = {}
  self.CharacterCreatedEventID = nil
  self.StateFinishEventID = nil
  self.LightTickHandle = nil
  self.LanternFunctionHandle = nil
  self.TickElapsed = 0
  self.InputLockElapsed = 0
  self.bPSMActivated = false
  self.bInputLocked = false
  self.bInputLockArmed = false
  self.bLightEnabled = false
  self.bEnterRequested = false
  self.bExitPending = false
  self.ExitElapsed = 0
  self:_RefreshTimingConfig()
end

function s_BW_LanternAbility:OnInitialize(waitingList)
  self.RoleManager = _SP.ModuleManager:GetSubModule("RoleManager")
  self.PlayerDetailDataModule = _SP.ModuleManager:GetSubModule("PlayerDetailDataModule")
  if self.RoleManager == nil then
    _SP.Logger.LogError("s_BW_LanternAbility:OnInitialize: RoleManager is nil")
  end
  if self.PlayerDetailDataModule == nil then
    _SP.Logger.LogError("s_BW_LanternAbility:OnInitialize: PlayerDetailDataModule is nil")
  end
  if nil ~= _SP.CppEventCenter then
    self.CharacterCreatedEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnRoleManagerCharacterCreated, self, self.OnRoleManagerCharacterCreated)
    self.StateFinishEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnRoleManagerStateFinish, self, self.OnRoleManagerStateFinish)
  else
    _SP.Logger.LogError("s_BW_LanternAbility:OnInitialize: CppEventCenter is nil")
  end
  if nil ~= _SP.SystemFunctionController then
    local LanternType = _SP.SystemFunctionController.Config.SystemFunctionType.Lantern
    if nil ~= LanternType then
      self.LanternFunctionHandle = _SP.SystemFunctionController:RequestSystemFunctionHandle(LanternType)
      if nil ~= self.LanternFunctionHandle then
        self.LanternFunctionHandle:RegisterOnSystemFunctionEnable(self, self.OnLanternFunctionEnable)
        self.LanternFunctionHandle:RegisterOnSystemFunctionDisable(self, self.OnLanternFunctionDisable)
      else
        _SP.Logger.LogWarn("s_BW_LanternAbility:OnInitialize: RequestSystemFunctionHandle(Lantern) returned nil")
      end
    else
      _SP.Logger.LogWarn("s_BW_LanternAbility:OnInitialize: SystemFunctionType.Lantern missing; only the legacy ActiveExtraPosture area path is available")
    end
  else
    _SP.Logger.LogError("s_BW_LanternAbility:OnInitialize: SystemFunctionController is nil")
  end
  _SP.Logger.Log("s_BW_LanternAbility:OnInitialize done")
end

function s_BW_LanternAbility:OnLanternFunctionEnable(Params)
  _SP.Logger.Log("s_BW_LanternAbility:OnLanternFunctionEnable")
  local bOk, Reason = self:TryEnterLantern()
  _SP.Logger.Log(string.format("s_BW_LanternAbility:OnLanternFunctionEnable enter ok:%s reason:%s", tostring(bOk), tostring(Reason)))
end

function s_BW_LanternAbility:OnLanternFunctionDisable(Params)
  _SP.Logger.Log("s_BW_LanternAbility:OnLanternFunctionDisable")
  self:TryExitLantern(false)
end

function s_BW_LanternAbility:OnActive()
  self:_RefreshTimingConfig()
  _SP.Logger.Log("s_BW_LanternAbility:OnActive triggering preload")
  self:_RequestPreload()
end

function s_BW_LanternAbility:OnUnInitialize()
  if self:IsInLantern() or self.bEnterRequested then
    self:TryExitLantern(true)
  end
  if self.RoleManager ~= nil and nil ~= self.RoleManager.RequestExtraPSMUnLoadForCharacter then
    for CharID, _ in pairs(self.LoadedCharacterIDs) do
      self.RoleManager:RequestExtraPSMUnLoadForCharacter(CharID, PSM_NAME)
    end
  end
  self.LoadedCharacterIDs = {}
  self:_StopLightTick()
  self:_SetInputLocked(false)
  self.bExitPending = false
  self:_SetFocusFamilyDisabled(false)
  if nil ~= self.LanternFunctionHandle then
    self.LanternFunctionHandle:UnRegisterOnSystemFunctionEnable()
    self.LanternFunctionHandle:UnRegisterOnSystemFunctionDisable()
    self.LanternFunctionHandle = nil
  end
  if nil ~= self.CharacterCreatedEventID then
    if nil ~= _SP.CppEventCenter then
      _SP.CppEventCenter:UnRegisterCppEvent(self.CharacterCreatedEventID)
    end
    self.CharacterCreatedEventID = nil
  end
  if nil ~= self.StateFinishEventID then
    if nil ~= _SP.CppEventCenter then
      _SP.CppEventCenter:UnRegisterCppEvent(self.StateFinishEventID)
    end
    self.StateFinishEventID = nil
  end
  _SP.Logger.Log("s_BW_LanternAbility:OnUnInitialize done")
end

local function _SetToString(Set)
  local Sorted = {}
  for ID, _ in pairs(Set) do
    table.insert(Sorted, ID)
  end
  table.sort(Sorted)
  if 0 == #Sorted then
    return "<empty>"
  end
  return table.concat(Sorted, ",")
end

local function _ArrayToString(Arr)
  if nil == Arr then
    return "<nil>"
  end
  local Out = {}
  for _, V in pairs(Arr) do
    table.insert(Out, tostring(V))
  end
  if 0 == #Out then
    return "<empty>"
  end
  return table.concat(Out, ",")
end

function s_BW_LanternAbility:_ComputePreloadTargetCharIDs()
  local Targets = {}
  if self.PlayerDetailDataModule == nil then
    _SP.Logger.LogError("s_BW_LanternAbility:_ComputePreloadTargetCharIDs: PlayerDetailDataModule is nil")
    return Targets
  end
  local RoleManagerSystem = self.RoleManager and self.RoleManager.RoleManagerSystem
  if nil == RoleManagerSystem or nil == RoleManagerSystem.Qm_GetCurrentTeamCharacterInstIDs then
    _SP.Logger.LogWarn("s_BW_LanternAbility:_ComputePreloadTargetCharIDs: RoleManagerSystem instID API missing; will retry on next CharacterCreated")
    return Targets
  end
  local InstIDArray = RoleManagerSystem:Qm_GetCurrentTeamCharacterInstIDs()
  local InstIDs = {}
  if nil ~= InstIDArray then
    for Index = 1, InstIDArray:Num() do
      local InstID = InstIDArray:Get(Index)
      if nil ~= InstID and 0 ~= InstID then
        InstIDs[#InstIDs + 1] = InstID
      end
    end
  end
  local CharacterIDs = self.PlayerDetailDataModule:GetCharacterIDListByInstIDList(InstIDs, nil, true)
  local MaleID = self.PlayerDetailDataModule:GetMainCharacterID_Male()
  local FemaleID = self.PlayerDetailDataModule:GetMainCharacterID_Female()
  _SP.Logger.Log(string.format("s_BW_LanternAbility:_ComputePreloadTargetCharIDs MaleID=%s FemaleID=%s InstIDs=[%s] CharacterIDs=[%s]", tostring(MaleID), tostring(FemaleID), _ArrayToString(InstIDs), _ArrayToString(CharacterIDs)))
  for _, CharID in ipairs(CharacterIDs) do
    if MaleID and CharID == MaleID then
      Targets[CharID] = true
    elseif FemaleID and CharID == FemaleID then
      Targets[CharID] = true
    end
  end
  if nil == next(Targets) then
    _SP.Logger.LogWarn(string.format("s_BW_LanternAbility:_ComputePreloadTargetCharIDs: no protagonist in actual roster (Male=%s Female=%s CharacterIDs=[%s]); Tour_FlashLight will not be loaded this round", tostring(MaleID), tostring(FemaleID), _ArrayToString(CharacterIDs)))
  end
  return Targets
end

function s_BW_LanternAbility:_RequestPreload()
  _SP.Logger.Log(string.format("s_BW_LanternAbility:_RequestPreload entry; currently loaded for chars=[%s]", _SetToString(self.LoadedCharacterIDs)))
  if self.RoleManager == nil then
    _SP.Logger.LogError("s_BW_LanternAbility:_RequestPreload: RoleManager is nil")
    return
  end
  if nil == self.PlayerDetailDataModule then
    _SP.Logger.LogError("s_BW_LanternAbility:_RequestPreload: PlayerDetailDataModule is nil")
    return
  end
  if nil == self.RoleManager.RequestExtraPSMLoadForCharacter then
    _SP.Logger.LogError("s_BW_LanternAbility:_RequestPreload: RequestExtraPSMLoadForCharacter unavailable on RoleManager")
    return
  end
  local Targets = self:_ComputePreloadTargetCharIDs()
  _SP.Logger.Log(string.format("s_BW_LanternAbility:_RequestPreload computed targets=[%s]", _SetToString(Targets)))
  if nil ~= self.RoleManager.RequestExtraPSMUnLoadForCharacter then
    for OldID, _ in pairs(self.LoadedCharacterIDs) do
      if not Targets[OldID] then
        self.RoleManager:RequestExtraPSMUnLoadForCharacter(OldID, PSM_NAME)
        self.LoadedCharacterIDs[OldID] = nil
        _SP.Logger.Log(string.format("s_BW_LanternAbility:_RequestPreload Tour_FlashLight unloaded for MainCharacter=%d", OldID))
      end
    end
  end
  for NewID, _ in pairs(Targets) do
    if not self.LoadedCharacterIDs[NewID] then
      local bDispatched = self.RoleManager:RequestExtraPSMLoadForCharacter(NewID, PSM_NAME)
      if bDispatched then
        self.LoadedCharacterIDs[NewID] = true
        _SP.Logger.Log(string.format("s_BW_LanternAbility:_RequestPreload Tour_FlashLight dispatched for MainCharacter=%d", NewID))
      else
        _SP.Logger.Log(string.format("s_BW_LanternAbility:_RequestPreload Tour_FlashLight load not newly dispatched for MainCharacter=%d (may already be streaming; will retry on next CharacterCreated)", NewID))
      end
    end
  end
end

function s_BW_LanternAbility:OnRoleManagerCharacterCreated()
  _SP.Logger.Log("s_BW_LanternAbility:OnRoleManagerCharacterCreated")
  self:_RequestPreload()
end

function s_BW_LanternAbility:HasLanternAbility()
  return next(self.LoadedCharacterIDs) ~= nil
end

function s_BW_LanternAbility:_GetCurrentProtagonistCharacterID()
  local CharID
  if self.RoleManager ~= nil and nil ~= self.RoleManager.GetCurrentCharacterID then
    CharID = self.RoleManager:GetCurrentCharacterID()
  end
  if nil == CharID and nil ~= self.PlayerDetailDataModule then
    CharID = self.PlayerDetailDataModule:GetCurrentMainCharacterID()
  end
  if nil == CharID or nil == self.PlayerDetailDataModule then
    return nil
  end
  if CharID == self.PlayerDetailDataModule:GetMainCharacterID_Male() or CharID == self.PlayerDetailDataModule:GetMainCharacterID_Female() then
    return CharID
  end
  return nil
end

function s_BW_LanternAbility:TryEnterLantern()
  _SP.Logger.Log("s_BW_LanternAbility:TryEnterLantern intent=enter")
  if self.RoleManager == nil then
    _SP.Logger.LogError("s_BW_LanternAbility:TryEnterLantern: RoleManager is nil")
    return false, "rm_nil"
  end
  if self:IsInLantern() then
    _SP.Logger.Log("s_BW_LanternAbility:TryEnterLantern already in lantern (idempotent)")
    return true, "already_lantern"
  end
  if self.bEnterRequested then
    _SP.Logger.Log("s_BW_LanternAbility:TryEnterLantern request already pending")
    return true, "already_requested"
  end
  if self.bExitPending then
    _SP.Logger.Log("s_BW_LanternAbility:TryEnterLantern rejected: exit performance still playing")
    return false, "exit_pending"
  end
  if nil == self.RoleManager.GetRoleOuterState then
    return false, "api_missing"
  end
  if nil ~= self.RoleManager.IsRidingState and self.RoleManager:IsRidingState() then
    _SP.Logger.LogWarn("s_BW_LanternAbility:TryEnterLantern rejected: player is riding")
    return false, "riding"
  end
  local OuterState = self.RoleManager:GetRoleOuterState()
  if OuterState ~= UE.ESPRoleState.Free and OuterState ~= UE.ESPRoleState.Interact then
    _SP.Logger.LogWarn(string.format("s_BW_LanternAbility:TryEnterLantern rejected: outer_state=%s (need Free or Interact)", tostring(OuterState)))
    return false, "outer_state"
  end
  local CharID = self:_GetCurrentProtagonistCharacterID()
  if nil == CharID then
    _SP.Logger.LogWarn("s_BW_LanternAbility:TryEnterLantern rejected: current character is not a protagonist")
    return false, "not_protagonist"
  end
  if nil ~= self.RoleManager.RequestExtraPSMLoadForCharacter then
    self.RoleManager:RequestExtraPSMLoadForCharacter(CharID, PSM_NAME)
  end
  if nil == self.RoleManager.RequestLantern then
    return false, "api_missing"
  end
  local bAccepted = self.RoleManager:RequestLantern(PSM_NAME, self.FXEnterDuration or 1.46, self.FXAppearDuration or 1.32, self.MeshEnterDuration or 0.5)
  if not bAccepted then
    _SP.Logger.LogWarn("s_BW_LanternAbility:TryEnterLantern rejected by C++ (no load handle / missing PSM config / no current character)")
    return false, "request_rejected"
  end
  self.bEnterRequested = true
  self:_SetFocusFamilyDisabled(true)
  self.TickElapsed = 0
  self.InputLockElapsed = 0
  self.bPSMActivated = false
  self.bInputLockArmed = false
  self.bLightEnabled = false
  self:_StartLightTick()
  _SP.Logger.Log("s_BW_LanternAbility:TryEnterLantern ok (PSM may still be streaming)")
  return true, nil
end

function s_BW_LanternAbility:TryExitLantern(bForceExit)
  _SP.Logger.Log(string.format("s_BW_LanternAbility:TryExitLantern intent=exit force=%s", tostring(bForceExit)))
  if self.RoleManager == nil then
    return false
  end
  if self.bExitPending then
    _SP.Logger.Log("s_BW_LanternAbility:TryExitLantern ignored: exit already in progress")
    return true
  end
  if not self:IsInLantern() and not self.bEnterRequested then
    self:_StopLightTick()
    self:_SetInputLocked(false)
    self:_SetFocusFamilyDisabled(false)
    self.bExitPending = false
    self.bLightEnabled = false
    return true
  end
  if nil == self.RoleManager.ExitLantern then
    return false
  end
  local bWasActive = self:IsInLantern()
  self.RoleManager:ExitLantern(PSM_NAME, true == bForceExit, self.FXExitDuration or 0.0, self.FXDissolveTime or 0.0, self.MeshExitDuration or 0.5)
  self.bEnterRequested = false
  self.bExitPending = true
  self.ExitElapsed = 0
  self.ExitHoldTime = not (true ~= bForceExit and bWasActive) and 0 or self.LanternAnimationExitTime or 2.22
  self.bLightEnabled = false
  self:_StartLightTick()
  self:_SetInputLocked(false)
  local Interacting = self.InteractingObjectModule or self:GetOtherSubModule("InteractingObjectSubModule")
  self.InteractingObjectModule = Interacting
  if nil ~= Interacting then
    Interacting:InteractingObjectLanternLightOut()
  end
  _SP.Logger.Log(string.format("s_BW_LanternAbility:TryExitLantern ok, hold focus disable %.2fs", self.ExitHoldTime))
  return true
end

function s_BW_LanternAbility:IsInLantern()
  if self.RoleManager == nil or nil == self.RoleManager.GetActivatedExtraPSMName then
    return false
  end
  return self.RoleManager:GetActivatedExtraPSMName() == PSM_NAME
end

function s_BW_LanternAbility:_IsPSMActivated()
  return self:IsInLantern()
end

function s_BW_LanternAbility:_SetInputLocked(bLocked)
  if self.bInputLocked == bLocked then
    return
  end
  self.bInputLocked = bLocked
  local InputHub = GetInputHubSystem()
  if nil ~= InputHub then
    _SP.Logger.LogWithGFrameNumber("s_BW_LanternAbility:_SetInputLocked bLocked:%s", tostring(bLocked))
  end
end

function s_BW_LanternAbility:_StartLightTick()
  self.TickElapsed = 0
  if self.LightTickHandle == nil then
    self.LightTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnLanternTick)
  end
end

function s_BW_LanternAbility:_StopLightTick()
  if self.LightTickHandle ~= nil then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.LightTickHandle)
    self.LightTickHandle = nil
  end
end

function s_BW_LanternAbility:OnLanternTick(DeltaTime)
  local bActive = self:IsInLantern()
  if self.bExitPending then
    self.ExitElapsed = (self.ExitElapsed or 0) + (DeltaTime or 0)
    if not bActive and self.ExitElapsed >= (self.ExitHoldTime or 0) then
      self.bExitPending = false
      self:_SetFocusFamilyDisabled(false)
      self:_StopLightTick()
      _SP.Logger.Log(string.format("s_BW_LanternAbility:OnLanternTick exit performance finished after %.2fs, focus re-enabled", self.ExitElapsed))
    end
    return
  end
  if bActive then
    self.bEnterRequested = false
  elseif not self.bEnterRequested then
    self:_StopLightTick()
    self:_SetInputLocked(false)
    self:_SetFocusFamilyDisabled(false)
    local Interacting = self.InteractingObjectModule
    if nil ~= Interacting then
      Interacting:InteractingObjectLanternLightOut()
    end
    return
  end
  local Interacting = self.InteractingObjectModule or self:GetOtherSubModule("InteractingObjectSubModule")
  self.InteractingObjectModule = Interacting
  if bActive then
    if not self.bPSMActivated then
      self.bPSMActivated = true
      self.InputLockElapsed = 0
      self.bInputLockArmed = true
    end
    self.InputLockElapsed = (self.InputLockElapsed or 0) + (DeltaTime or 0)
    local EnterLockTime = self.LanternAnimationEnterTime or 2.03
    if self.bInputLockArmed then
      if EnterLockTime > self.InputLockElapsed then
        self:_SetInputLocked(true)
      else
        self:_SetInputLocked(false)
        self.bInputLockArmed = false
        self.bLightEnabled = true
      end
    end
    if self.bLightEnabled and nil ~= Interacting then
      Interacting:InteractingObjectLanternLightIn()
    end
    return
  end
  self.TickElapsed = self.TickElapsed + (DeltaTime or 0)
  local Timeout = self.SubModuleConfig and self.SubModuleConfig.LoadWaitTimeout or 15
  if Timeout < self.TickElapsed then
    _SP.Logger.LogError(string.format("s_BW_LanternAbility:OnLanternTick Tour_FlashLight not activated after %.1fs (load failure?), force exit", self.TickElapsed))
    self:TryExitLantern(true)
  end
end

function s_BW_LanternAbility:OnRoleManagerStateFinish(StateType)
  if self.LightTickHandle ~= nil and not self.bExitPending and not self:IsInLantern() and not self.bEnterRequested then
    self.bLightEnabled = false
    self:_StopLightTick()
    self:_SetInputLocked(false)
    self:_SetFocusFamilyDisabled(false)
    local Interacting = self.InteractingObjectModule
    if nil ~= Interacting then
      Interacting:InteractingObjectLanternLightOut()
    end
  end
end

return s_BW_LanternAbility
