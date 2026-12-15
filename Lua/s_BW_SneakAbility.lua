local s_BW_SneakAbility = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local PSM_NAME = "SM_Sneak"

function s_BW_SneakAbility:OnConstruct(waitingList)
  self.RoleManager = nil
  self.PlayerDetailDataModule = nil
  self.LoadedCharacterIDs = {}
  self.CharacterCreatedEventID = nil
  self.SneakFunctionHandle = nil
  self.bSneakRequestedBySystemFunction = false
  self.TransmitFinishHandle = nil
end

function s_BW_SneakAbility:OnInitialize(waitingList)
  self.RoleManager = _SP.ModuleManager:GetSubModule("RoleManager")
  self.PlayerDetailDataModule = _SP.ModuleManager:GetSubModule("PlayerDetailDataModule")
  if self.RoleManager == nil then
    _SP.Logger.LogError("s_BW_SneakAbility:OnInitialize: RoleManager is nil")
  end
  if self.PlayerDetailDataModule == nil then
    _SP.Logger.LogError("s_BW_SneakAbility:OnInitialize: PlayerDetailDataModule is nil")
  end
  if nil ~= _SP.CppEventCenter then
    self.CharacterCreatedEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnRoleManagerCharacterCreated, self, self.OnRoleManagerCharacterCreated)
  else
    _SP.Logger.LogError("s_BW_SneakAbility:OnInitialize: CppEventCenter is nil")
  end
  if nil ~= _SP.SystemFunctionController then
    self.SneakFunctionHandle = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.Sneak)
    if nil ~= self.SneakFunctionHandle then
      self.SneakFunctionHandle:RegisterOnSystemFunctionEnable(self, self.OnSneakFunctionEnable)
      self.SneakFunctionHandle:RegisterOnSystemFunctionDisable(self, self.OnSneakFunctionDisable)
    else
      _SP.Logger.LogError("s_BW_SneakAbility:OnInitialize: RequestSystemFunctionHandle(Sneak) returned nil")
    end
  else
    _SP.Logger.LogError("s_BW_SneakAbility:OnInitialize: SystemFunctionController is nil")
  end
  local TransmitModule = _SP.ModuleManager:GetSubModule("TransmitSystem")
  if nil ~= TransmitModule then
    local TransmitSystem = TransmitModule:GetSubModuleSystem("TransmitSystem")
    if nil ~= TransmitSystem and nil ~= TransmitSystem.RegisterOnTransmitFinishWithData then
      self.TransmitFinishHandle = TransmitSystem:RegisterOnTransmitFinishWithData(self, self.OnTransmitFinish)
    else
      _SP.Logger.LogWarn("s_BW_SneakAbility:OnInitialize: TransmitSystem finish delegate unavailable")
    end
  else
    _SP.Logger.LogWarn("s_BW_SneakAbility:OnInitialize: TransmitSystem module is nil")
  end
  _SP.Logger.Log("s_BW_SneakAbility:OnInitialize done")
end

function s_BW_SneakAbility:OnInitializeNetworkData(waitingList)
end

function s_BW_SneakAbility:OnActive()
  _SP.Logger.Log("s_BW_SneakAbility:OnActive triggering preload")
  self:_RequestPreload()
end

function s_BW_SneakAbility:OnClear(waitingList)
end

function s_BW_SneakAbility:OnUnInitialize()
  self.bSneakRequestedBySystemFunction = false
  if self:IsInSneak() then
    self:TryExitSneak()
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
  if nil ~= self.SneakFunctionHandle then
    self.SneakFunctionHandle:UnRegisterOnSystemFunctionEnable()
    self.SneakFunctionHandle:UnRegisterOnSystemFunctionDisable()
    self.SneakFunctionHandle = nil
  end
  if nil ~= self.TransmitFinishHandle then
    local TransmitModule = _SP.ModuleManager:GetSubModule("TransmitSystem")
    if nil ~= TransmitModule then
      local TransmitSystem = TransmitModule:GetSubModuleSystem("TransmitSystem")
      if nil ~= TransmitSystem and nil ~= TransmitSystem.UnRegisterOnTransmitFinishWithData then
        TransmitSystem:UnRegisterOnTransmitFinishWithData(self.TransmitFinishHandle)
      end
    end
    self.TransmitFinishHandle = nil
  end
  _SP.Logger.Log("s_BW_SneakAbility:OnUnInitialize done")
end

function s_BW_SneakAbility:OnSneakFunctionEnable(Params)
  _SP.Logger.Log("s_BW_SneakAbility:OnSneakFunctionEnable")
  self.bSneakRequestedBySystemFunction = true
  self:TryEnterSneak()
end

function s_BW_SneakAbility:OnSneakFunctionDisable(Params)
  _SP.Logger.Log("s_BW_SneakAbility:OnSneakFunctionDisable")
  self.bSneakRequestedBySystemFunction = false
  self:TryExitSneak()
end

function s_BW_SneakAbility:OnTransmitFinish(TransmitFinishData)
  if not self.bSneakRequestedBySystemFunction then
    return
  end
  if self:IsInSneak() then
    return
  end
  _SP.Logger.Log("s_BW_SneakAbility:OnTransmitFinish restoring SystemFunctionController sneak request")
  local bSuccess, Reason = self:TryEnterSneak()
  if not bSuccess then
    _SP.Logger.LogWarn(string.format("s_BW_SneakAbility:OnTransmitFinish restore failed, reason=%s", tostring(Reason)))
  end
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

function s_BW_SneakAbility:_ComputePreloadTargetCharIDs()
  local Targets = {}
  if self.PlayerDetailDataModule == nil then
    _SP.Logger.LogError("s_BW_SneakAbility:_ComputePreloadTargetCharIDs: PlayerDetailDataModule is nil")
    return Targets
  end
  local TeamData = self.PlayerDetailDataModule.SubSystems and self.PlayerDetailDataModule.SubSystems.TeamData
  if nil == TeamData then
    _SP.Logger.LogWarn("s_BW_SneakAbility:_ComputePreloadTargetCharIDs: TeamData subsystem is nil; will retry on next CharacterCreated")
    return Targets
  end
  if nil == TeamData.GetCurrentTeamCharacterCharacterIDsConst then
    _SP.Logger.LogError("s_BW_SneakAbility:_ComputePreloadTargetCharIDs: TeamData.GetCurrentTeamCharacterCharacterIDsConst missing (API renamed?)")
    return Targets
  end
  local MaleID = self.PlayerDetailDataModule:GetMainCharacterID_Male()
  local FemaleID = self.PlayerDetailDataModule:GetMainCharacterID_Female()
  local TeamCharacterIDs = TeamData:GetCurrentTeamCharacterCharacterIDsConst()
  _SP.Logger.Log(string.format("s_BW_SneakAbility:_ComputePreloadTargetCharIDs MaleID=%s FemaleID=%s TeamCharIDs=[%s]", tostring(MaleID), tostring(FemaleID), _ArrayToString(TeamCharacterIDs)))
  if nil == TeamCharacterIDs then
    _SP.Logger.LogWarn("s_BW_SneakAbility:_ComputePreloadTargetCharIDs: TeamData returned nil; will retry on next CharacterCreated")
    return Targets
  end
  for _, CharID in pairs(TeamCharacterIDs) do
    if MaleID and CharID == MaleID then
      Targets[CharID] = true
      _SP.Logger.Log(string.format("s_BW_SneakAbility:_ComputePreloadTargetCharIDs: matched Male protagonist CharID=%d", CharID))
    elseif FemaleID and CharID == FemaleID then
      Targets[CharID] = true
      _SP.Logger.Log(string.format("s_BW_SneakAbility:_ComputePreloadTargetCharIDs: matched Female protagonist CharID=%d", CharID))
    end
  end
  if nil == next(Targets) then
    _SP.Logger.LogWarn(string.format("s_BW_SneakAbility:_ComputePreloadTargetCharIDs: no protagonist in team (Male=%s Female=%s Team=[%s]); SM_Sneak will not be loaded this round", tostring(MaleID), tostring(FemaleID), _ArrayToString(TeamCharacterIDs)))
  end
  return Targets
end

function s_BW_SneakAbility:_RequestPreload()
  _SP.Logger.Log(string.format("s_BW_SneakAbility:_RequestPreload entry; currently loaded for chars=[%s]", _SetToString(self.LoadedCharacterIDs)))
  if self.RoleManager == nil then
    _SP.Logger.LogError("s_BW_SneakAbility:_RequestPreload: RoleManager is nil")
    return
  end
  if nil == self.PlayerDetailDataModule then
    _SP.Logger.LogError("s_BW_SneakAbility:_RequestPreload: PlayerDetailDataModule is nil")
    return
  end
  if nil == self.RoleManager.RequestExtraPSMLoadForCharacter then
    _SP.Logger.LogError("s_BW_SneakAbility:_RequestPreload: RequestExtraPSMLoadForCharacter unavailable on RoleManager")
    return
  end
  local Targets = self:_ComputePreloadTargetCharIDs()
  _SP.Logger.Log(string.format("s_BW_SneakAbility:_RequestPreload computed targets=[%s]", _SetToString(Targets)))
  if nil ~= self.RoleManager.RequestExtraPSMUnLoadForCharacter then
    for OldID, _ in pairs(self.LoadedCharacterIDs) do
      if not Targets[OldID] then
        self.RoleManager:RequestExtraPSMUnLoadForCharacter(OldID, PSM_NAME)
        self.LoadedCharacterIDs[OldID] = nil
        _SP.Logger.Log(string.format("s_BW_SneakAbility:_RequestPreload SM_Sneak unloaded for MainCharacter=%d", OldID))
      end
    end
  end
  for NewID, _ in pairs(Targets) do
    if not self.LoadedCharacterIDs[NewID] then
      local bDispatched = self.RoleManager:RequestExtraPSMLoadForCharacter(NewID, PSM_NAME)
      if bDispatched then
        self.LoadedCharacterIDs[NewID] = true
        _SP.Logger.Log(string.format("s_BW_SneakAbility:_RequestPreload SM_Sneak dispatched for MainCharacter=%d", NewID))
      else
        _SP.Logger.LogWarn(string.format("s_BW_SneakAbility:_RequestPreload SM_Sneak load NOT dispatched for MainCharacter=%d (will retry on next CharacterCreated)", NewID))
      end
    end
  end
end

function s_BW_SneakAbility:OnRoleManagerCharacterCreated()
  _SP.Logger.Log("s_BW_SneakAbility:OnRoleManagerCharacterCreated")
  self:_RequestPreload()
end

function s_BW_SneakAbility:TryEnterSneak()
  _SP.Logger.Log("s_BW_SneakAbility:TryEnterSneak intent=enter")
  if self.RoleManager == nil then
    _SP.Logger.LogError("s_BW_SneakAbility:TryEnterSneak rm nil")
    return false, "rm_nil"
  end
  if nil ~= self.RoleManager.GetRoleOuterState then
    local OuterState = self.RoleManager:GetRoleOuterState()
    if OuterState ~= UE.ESPRoleState.Free and OuterState ~= UE.ESPRoleState.Sneak then
      _SP.Logger.LogError(string.format("s_BW_SneakAbility:TryEnterSneak gate failed: outer_state=%s (need Free or Sneak)", tostring(OuterState)))
      return false, "outer_state_not_free"
    end
  end
  local bAlreadySneak = self:IsInSneak()
  if nil == self.RoleManager.TryPlayerEnterSneak then
    _SP.Logger.LogError("s_BW_SneakAbility:TryEnterSneak C++ TryPlayerEnterSneak missing")
    return false, "cpp_missing"
  end
  if not self.RoleManager:TryPlayerEnterSneak() then
    _SP.Logger.Log("s_BW_SneakAbility:TryEnterSneak: C++ declined; see RoleManagerParser logs for reason")
    return false, "cpp_rejected"
  end
  if bAlreadySneak then
    _SP.Logger.Log("s_BW_SneakAbility:TryEnterSneak already in sneak, request reaffirmed")
    return true, "already_sneak"
  end
  local UIControllerSubModule = self.ParentSubModule:GetOtherSubModule("CommonUISubModule")
  if UIControllerSubModule then
    self.Handle = UIControllerSubModule:SetHUDBySystemFunctionGroup("MainHUD_StoryStealth", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic, "MainHUD_StoryStealth")
  end
  _SP.Logger.Log("s_BW_SneakAbility:TryEnterSneak ok")
  return true, nil
end

function s_BW_SneakAbility:TryExitSneak()
  _SP.Logger.Log("s_BW_SneakAbility:TryExitSneak intent=exit")
  if self.RoleManager == nil then
    _SP.Logger.LogError("s_BW_SneakAbility:TryExitSneak rm nil")
    return false
  end
  if nil == self.RoleManager.TryPlayerExitSneak then
    _SP.Logger.LogError("s_BW_SneakAbility:TryExitSneak C++ TryPlayerExitSneak missing")
    return false
  end
  if not self:IsInSneak() then
    _SP.Logger.LogWarn("s_BW_SneakAbility:TryExitSneak: not in sneak, no-op")
    return true
  end
  if not self.RoleManager:TryPlayerExitSneak() then
    _SP.Logger.Log("s_BW_SneakAbility:TryExitSneak: C++ declined; see RoleManagerParser logs for reason")
    return false
  end
  local UIControllerSubModule = self.ParentSubModule:GetOtherSubModule("CommonUISubModule")
  if UIControllerSubModule and self.Handle then
    UIControllerSubModule:DisableHUDSystemFunctionGroup(self.Handle)
    self.Handle = nil
  end
  _SP.Logger.Log("s_BW_SneakAbility:TryExitSneak ok")
  return true
end

function s_BW_SneakAbility:IsInSneak()
  if self.RoleManager == nil or nil == self.RoleManager.GetRoleOuterState then
    return false
  end
  return self.RoleManager:GetRoleOuterState() == UE.ESPRoleState.Sneak
end

return s_BW_SneakAbility
