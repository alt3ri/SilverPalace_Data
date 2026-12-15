local s_CSM_CA_CoverAbility = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local PSM_NAME = "Interact_Cover"
local STANDALONE_OWNER = "Standalone"

function s_CSM_CA_CoverAbility:OnConstruct()
  self.RoleManager = nil
  self.CppRoleManager = nil
  self.PlayerDetailDataModule = nil
  self.LoadedCharacterIDs = {}
  self.PreloadOwners = {}
  self.CharacterCreatedEventID = nil
  self.ActiveSourceID = nil
  self.WorldStateEnterHandle = nil
end

function s_CSM_CA_CoverAbility:OnInitialize()
  self.RoleManager = _SP.ModuleManager:GetSubModule("RoleManager")
  self.PlayerDetailDataModule = _SP.ModuleManager:GetSubModule("PlayerDetailDataModule")
  local GameSystemManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance)
  self.CppRoleManager = GameSystemManager and GameSystemManager:GetGameSystem(UE.USPRoleManagerSystem.StaticClass()) or nil
  if _SP.CppEventCenter then
    self.CharacterCreatedEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnRoleManagerCharacterCreated, self, self.OnRoleManagerCharacterCreated)
  end
  self.WorldStateEnterHandle = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnWorldStateEnter)
end

function s_CSM_CA_CoverAbility:OnActive()
  if not _SP.NetWork:IsNetMode() then
    self:RequestPreload(STANDALONE_OWNER)
  end
end

function s_CSM_CA_CoverAbility:OnUnInitialize()
  self:ForceExitCover()
  self.PreloadOwners = {}
  self:_UnloadAll()
  if self.WorldStateEnterHandle then
    _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.WorldStateEnterHandle)
    self.WorldStateEnterHandle = nil
  end
  if self.CharacterCreatedEventID and _SP.CppEventCenter then
    _SP.CppEventCenter:UnRegisterCppEvent(self.CharacterCreatedEventID)
    self.CharacterCreatedEventID = nil
  end
end

function s_CSM_CA_CoverAbility:_HasPreloadOwner()
  return next(self.PreloadOwners) ~= nil
end

function s_CSM_CA_CoverAbility:RequestPreload(OwnerTag)
  if not OwnerTag or "" == OwnerTag then
    _SP.Logger.LogError("CoverAbility:RequestPreload invalid OwnerTag")
    return false
  end
  self.PreloadOwners[OwnerTag] = true
  self:_RefreshPreload()
  return true
end

function s_CSM_CA_CoverAbility:ReleasePreload(OwnerTag)
  if not OwnerTag or "" == OwnerTag then
    _SP.Logger.LogError("CoverAbility:ReleasePreload invalid OwnerTag")
    return false
  end
  if not self.PreloadOwners[OwnerTag] then
    return true
  end
  self.PreloadOwners[OwnerTag] = nil
  if not self:_HasPreloadOwner() then
    self:ForceExitCover()
    self:_UnloadAll()
  end
  return true
end

function s_CSM_CA_CoverAbility:_ComputePreloadTargetCharacterIDs()
  local Targets = {}
  if not self.PlayerDetailDataModule then
    return Targets
  end
  local TeamData = self.PlayerDetailDataModule.SubSystems and self.PlayerDetailDataModule.SubSystems.TeamData
  if not TeamData or not TeamData.GetCurrentTeamCharacterCharacterIDsConst then
    return Targets
  end
  local MaleID = self.PlayerDetailDataModule:GetMainCharacterID_Male()
  local FemaleID = self.PlayerDetailDataModule:GetMainCharacterID_Female()
  local TeamCharacterIDs = TeamData:GetCurrentTeamCharacterCharacterIDsConst()
  if not TeamCharacterIDs then
    return Targets
  end
  for _, CharacterID in pairs(TeamCharacterIDs) do
    if MaleID and CharacterID == MaleID or FemaleID and CharacterID == FemaleID then
      Targets[CharacterID] = true
    end
  end
  return Targets
end

function s_CSM_CA_CoverAbility:_RefreshPreload()
  if not (self:_HasPreloadOwner() and self.RoleManager) or not self.RoleManager.RequestExtraPSMLoadForCharacter then
    return
  end
  local Targets = self:_ComputePreloadTargetCharacterIDs()
  if self.RoleManager.RequestExtraPSMUnLoadForCharacter then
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
      else
        _SP.Logger.LogWarn(string.format("CoverAbility: failed to preload %s for CharacterID=%d", PSM_NAME, NewID))
      end
    end
  end
end

function s_CSM_CA_CoverAbility:_UnloadAll()
  if self.RoleManager and self.RoleManager.RequestExtraPSMUnLoadForCharacter then
    for CharacterID, _ in pairs(self.LoadedCharacterIDs) do
      self.RoleManager:RequestExtraPSMUnLoadForCharacter(CharacterID, PSM_NAME)
    end
  end
  self.LoadedCharacterIDs = {}
end

function s_CSM_CA_CoverAbility:OnRoleManagerCharacterCreated()
  if self:_HasPreloadOwner() then
    self:_RefreshPreload()
  end
end

function s_CSM_CA_CoverAbility:TryEnterCover(OccupyParam, SourceID)
  if not self.RoleManager or not self.CppRoleManager then
    return false, "role_manager_nil"
  end
  if not OccupyParam or not SourceID then
    return false, "invalid_param"
  end
  if self.ActiveSourceID then
    if self.ActiveSourceID == SourceID then
      return true, "already_requested"
    end
    return false, "occupied_by_other_source"
  end
  if self:IsCoverActive() then
    return false, "cover_already_active"
  end
  if not self.RoleManager:WasExtraPSMLoadCompleted(PSM_NAME) then
    if self:_HasPreloadOwner() then
      self:_RefreshPreload()
    end
    return false, "psm_not_loaded"
  end
  local Message = UE.UPSM_InteractOccupy.MakeEnterCoverMessage(OccupyParam, SourceID)
  self.ActiveSourceID = SourceID
  if not self.CppRoleManager:ActivateExtraPSM(PSM_NAME) then
    self.ActiveSourceID = nil
    return false, "activate_failed"
  end
  if not self.CppRoleManager:AddCurrentCharacterPostureGameplayMessage(Message) then
    self.CppRoleManager:DeactivateExtraPSM(PSM_NAME)
    self.ActiveSourceID = nil
    return false, "message_rejected"
  end
  _SP.WorldStateSystem:EnterState(UE.EWorldState.EWS_Interactive)
  return true, nil
end

function s_CSM_CA_CoverAbility:TryExitCover(SourceID)
  if not self.CppRoleManager then
    return false, "role_manager_nil"
  end
  if not self.ActiveSourceID then
    self.CppRoleManager:DeactivateExtraPSM(PSM_NAME)
    return true, "already_exited"
  end
  if self.ActiveSourceID ~= SourceID then
    return false, "source_mismatch"
  end
  self.CppRoleManager:DeactivateExtraPSM(PSM_NAME)
  self.ActiveSourceID = nil
  _SP.WorldStateSystem:LeaveState(UE.EWorldState.EWS_Interactive)
  return true, nil
end

function s_CSM_CA_CoverAbility:OnWorldStateEnter(FromState, ToState)
  if ToState and ToState.EWS == UE.EWorldState.EWS_Transmit then
    self:ForceExitCover()
  end
end

function s_CSM_CA_CoverAbility:ForceExitCover()
  local bWasRequested = self.ActiveSourceID ~= nil
  if self.CppRoleManager then
    self.CppRoleManager:DeactivateExtraPSM(PSM_NAME)
  end
  self.ActiveSourceID = nil
  if bWasRequested then
    _SP.WorldStateSystem:LeaveState(UE.EWorldState.EWS_Interactive)
  end
  return true
end

function s_CSM_CA_CoverAbility:IsCoverRequested()
  return self.ActiveSourceID ~= nil
end

function s_CSM_CA_CoverAbility:IsCoverActive()
  return self.RoleManager ~= nil and self.RoleManager:GetActivatedExtraPSMName() == PSM_NAME
end

return s_CSM_CA_CoverAbility
