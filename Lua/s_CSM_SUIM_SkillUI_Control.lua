local s_CSM_SUIM_SkillUI_Control = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_SUIM_SkillUI_Control:OnConstruct(waitingList)
  self.curRoleID = 0
  self.IsRoleSelfUI = nil
  self.CurSkillSystem = nil
  self.CurSystemName = nil
  self.CrosshairHitOpacity = nil
  self.ShowCrosshairHitTime = 1
  self.WorldState = -1
  self.hasValidTeam = false
  self.CurrentSystemMap = {}
  self.CharacterID2SystemName = {}
  self.DefaultSystemName = "Default"
  self.RoleSkillActivateEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnForegroundHeroSkillActivate, self, self.OnRoleSkillActivate)
end

function s_CSM_SUIM_SkillUI_Control:BuildRegistryFromConfig()
  if not self.tableReader then
    _SP.Logger.LogError("s_CSM_SUIM_SkillUI_Control:BuildRegistryFromConfig SkillUITableReader not found")
    return
  end
  self.DefaultSystemName = self.tableReader:GetDefaultSystemName()
  for charID, row in pairs(self.tableReader.ConfigByCharID) do
    self.CharacterID2SystemName[charID] = row.SystemName
  end
end

function s_CSM_SUIM_SkillUI_Control:GetSkillSystemByCharID(characterID)
  local sysName = self.CharacterID2SystemName[characterID] or self.DefaultSystemName
  local system = self.ParentSubModule:GetSubModuleSystem(sysName)
  return system, sysName
end

function s_CSM_SUIM_SkillUI_Control:OnInitialize(waitingList)
  self.tableReader = self.ParentSubModule:GetSubModuleSystem("SkillUITableReader")
  if self.tableReader then
    self:BuildRegistryFromConfig()
    self.StateShowTab = self.tableReader:GetShowWorldState()
  end
  local RoleManagerModule = self.ParentSubModule:GetOtherSubModule("RoleManager")
  if RoleManagerModule then
    self.CharacterOperatorSystem = RoleManagerModule:GetSubModuleSystem("CharacterOperatorSystem")
    if self.CharacterOperatorSystem then
      self.OnRoleIdChangeEventHandle = self.CharacterOperatorSystem.onCurrentCharacterChangedEvent:Register(self, self.OnRoleIdChange)
    else
      _SP.Logger.LogWarn("s_CSM_SUIM_SkillUI_Control: CharacterOperatorSystem is nil")
    end
  else
    _SP.Logger.LogWarn("s_CSM_SUIM_SkillUI_Control: RoleManagerModule is nil")
  end
  self.PlayerDetailDataModule = self.ParentSubModule:GetOtherSubModule("PlayerDetailDataModule")
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogError("s_CSM_SUIM_SkillUI_Control: PlayerDetailDataModule not found")
    return
  end
  self.TeamDataSystem = self.PlayerDetailDataModule:GetSubModuleSystem("TeamData")
  if not self.TeamDataSystem then
    _SP.Logger.LogError("s_CSM_SUIM_SkillUI_Control: TeamDataSystem is nil")
    return
  end
  self.OnActiveTeamChangeHandle = self.TeamDataSystem:RegisterOnActiveTeamCharacterChange(self, self.OnActiveTeamChange)
  self.bindid_EnterState = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnEnterWorldState)
  self.OnDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.RefreshBindKeyState)
  self.UMG_SkillBtnSubModule = self.ParentSubModule:GetOtherSubModule("UISkillButton")
  if not self.UMG_SkillBtnSubModule then
    _SP.Logger.LogError("s_CSM_SUIM_SkillUI_Control: UMG_SkillBtnSubModule is nil")
  end
  self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnFastCoreTick)
end

function s_CSM_SUIM_SkillUI_Control:OnUnInitialize()
  self:DestroySystemWidget()
  if self.TeamDataSystem then
    self.TeamDataSystem:UnRegisterOnActiveTeamCharacterChange(self.OnActiveTeamChangeHandle)
  end
  if self.OnRoleIdChangeEventHandle then
    self.CharacterOperatorSystem.onCurrentCharacterChangedEvent:UnRegister(self.OnRoleIdChangeEventHandle)
    self.OnRoleIdChangeEventHandle = nil
  end
  _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.bindid_EnterState)
  self.CrosshairHitOpacity = nil
  self.ShowCrosshairHitTime = 1
  if self.OnDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.OnDeviceChangedHandle)
  end
  _SP.CppEventCenter:UnRegisterCppEvent(self.RoleSkillActivateEventID)
  self.RoleSkillActivateEventID = nil
  if self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
end

function s_CSM_SUIM_SkillUI_Control:OnActive()
  self.bActive = true
  self:OnActiveTeamChange()
  self:OnRoleIdChange()
end

function s_CSM_SUIM_SkillUI_Control:OnClear(waitingList)
  self.bActive = false
end

function s_CSM_SUIM_SkillUI_Control:OnFastCoreTick(DeltaTime)
  if not self.bActive then
    return
  end
  if self.WorldState == UE.EWorldState.EWS_Fight then
    if self.DeltaTime then
      self:RefreshSkillUI(self.DeltaTime)
    end
    self.DeltaTime = DeltaTime
  else
    self.DeltaTime = nil
  end
end

function s_CSM_SUIM_SkillUI_Control:RefreshSkillUI(TickDeltaTime)
  if not self.PlayerDetailDataModule then
    return
  end
  local RoleList = self.PlayerDetailDataModule:GetCurrentTeamList()
  if not RoleList or 0 == #RoleList then
    return
  end
  local CharacterInfo = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  if not CharacterInfo then
    return
  end
  if self.CurSkillSystem then
    self.CurSkillSystem:UpdateEnergyInfoByTick(CharacterInfo, TickDeltaTime)
    local bHas, IsStrafeMode = CharacterInfo:GetStrafeMode_CPP()
    local IsChargingState = CharacterInfo:IsCurrentWeaponInChargingState()
    if self.CurSkillSystem.UpdateChargingState then
      self.CurSkillSystem:UpdateChargingState(IsChargingState)
    end
    self.CurSkillSystem:ShowCrosshair(bHas, IsStrafeMode or IsChargingState)
    if bHas and (IsStrafeMode or IsChargingState) then
      self.CurSkillSystem:UpdateCrosshairInfoByTick(CharacterInfo)
    end
  end
  self:DispatchBackstageTick(RoleList, CharacterInfo, TickDeltaTime)
end

function s_CSM_SUIM_SkillUI_Control:DispatchBackstageTick(RoleList, CharacterInfo, TickDeltaTime)
  if not RoleList then
    return
  end
  for _, InstID in pairs(RoleList) do
    if InstID and InstID > 0 then
      local roleBaseInfo = self.PlayerDetailDataModule:GetCharacterData(InstID)
      if roleBaseInfo then
        local system = self:GetSkillSystemByCharID(roleBaseInfo.character_id)
        if system then
          system:UpdateBackstageTick(InstID, CharacterInfo, TickDeltaTime)
        end
      end
    end
  end
end

function s_CSM_SUIM_SkillUI_Control:OnRoleIdChange()
  if self.CharacterOperatorSystem then
    self.curRoleID = self.CharacterOperatorSystem:GetCurRoleID()
  else
    self.curRoleID = 0
  end
  local IsRoleSelfUI = self:ChangeSkillUI()
  if self.IsRoleSelfUI ~= IsRoleSelfUI then
    self.IsRoleSelfUI = IsRoleSelfUI
  end
end

function s_CSM_SUIM_SkillUI_Control:ChangeSkillUI()
  if not self.PlayerDetailDataModule then
    _SP.Logger.Log("s_CSM_SUIM_SkillUI_Control:ChangeSkillUI PlayerDetailDataModule is nil")
    return false
  end
  if self.CurSkillSystem then
    self.CurSkillSystem:SetUIOpen(false)
  end
  local characterID = 0
  if self.curRoleID then
    local curCharacterData = self.PlayerDetailDataModule:GetCharacterData(self.curRoleID)
    if curCharacterData then
      characterID = curCharacterData.character_id
    end
  end
  local system, sysName = self:GetSkillSystemByCharID(characterID)
  if not system then
    _SP.Logger.LogWarn("s_CSM_SUIM_SkillUI_Control:ChangeSkillUI System not found for %s", tostring(sysName))
    self.CurSkillSystem = nil
    self.CurSystemName = nil
    return false
  end
  self.CurSkillSystem = system
  self.CurSystemName = sysName
  local WorldState = _SP.WorldStateSystem:GetCurrentWorldState()
  self:ShowByWorldState(WorldState)
  return true
end

function s_CSM_SUIM_SkillUI_Control:ShowByWorldState(WorldState)
  local bShow = self.StateShowTab and self.StateShowTab[WorldState] ~= nil
  self.WorldState = WorldState
  for _, system in pairs(self.CurrentSystemMap) do
    system:SetBackstageUIOpen(bShow)
  end
  if not self.CurSkillSystem then
    _SP.Logger.LogWarn("s_CSM_SUIM_SkillUI_Control:ShowByWorldState CurSkillSystem is nil WS:%s", tostring(WorldState))
    return
  end
  if bShow then
    self:RefreshSkillUI(nil)
    self.CurSkillSystem:SetUIOpen(true)
  else
    self.CurSkillSystem:SetUIOpen(false)
  end
end

function s_CSM_SUIM_SkillUI_Control:OnEnterWorldState(fromState, toState)
  self:ShowByWorldState(toState.EWS)
end

function s_CSM_SUIM_SkillUI_Control:ShowCrosshair(bHas, bSame)
  if self.CurSkillSystem then
    self.CurSkillSystem:ShowCrosshair(bHas, bSame)
  end
end

function s_CSM_SUIM_SkillUI_Control:SetShowVX_LeftKey(IsShow, IsPlayAnimEndTime)
  if not self.UMG_SkillBtnSubModule then
    return
  end
  self.UMG_SkillBtnSubModule:SetShowVX_LeftKey(IsShow, IsPlayAnimEndTime)
end

function s_CSM_SUIM_SkillUI_Control:RefreshBindKeyState()
  if self.UMG_SkillBtnSubModule then
    self.UMG_SkillBtnSubModule:RefreshBindKeyState()
  end
end

function s_CSM_SUIM_SkillUI_Control:ShowSkillButtonByState(SkillButtonStateInfo)
  if not self.UMG_SkillBtnSubModule then
    return
  end
  self.UMG_SkillBtnSubModule:ShowSkillButtonByState(SkillButtonStateInfo)
end

function s_CSM_SUIM_SkillUI_Control:OnRoleSkillActivate(SkillID)
end

function s_CSM_SUIM_SkillUI_Control:GetCurrentSkillSystem()
  return self.CurSkillSystem
end

function s_CSM_SUIM_SkillUI_Control:GetOverrideUltSkillPer()
  if not self.CurSkillSystem then
    _SP.Logger.LogError("s_CSM_SUIM_SkillUI_Control:GetOverrideUltSkillPer: CurSkillSystem is nil")
    return false
  end
  return self.CurSkillSystem:GetOverrideUltSkillPer()
end

function s_CSM_SUIM_SkillUI_Control:GetOverrideUltSkillCD()
  if not self.CurSkillSystem then
    _SP.Logger.LogError("s_CSM_SUIM_SkillUI_Control:GetOverrideUltSkillCD: CurSkillSystem is nil")
    return false
  end
  return self.CurSkillSystem:GetOverrideUltSkillCD()
end

function s_CSM_SUIM_SkillUI_Control:OnActiveTeamChange()
  if not self.PlayerDetailDataModule then
    _SP.Logger.Log("s_CSM_SUIM_SkillUI_Control:OnActiveTeamChange PlayerDetailDataModule is nil")
    return
  end
  local currentTeamList = self.PlayerDetailDataModule:GetCurrentTeamList()
  if not currentTeamList or 0 == #currentTeamList then
    self.hasValidTeam = false
    return
  end
  local newSystemSet = {}
  for _, v in pairs(currentTeamList) do
    if v and 0 ~= v then
      local roleBaseInfo = self.PlayerDetailDataModule:GetCharacterData(v)
      if roleBaseInfo then
        local characterID = roleBaseInfo.character_id
        local system, sysName = self:GetSkillSystemByCharID(characterID)
        if sysName and system then
          newSystemSet[sysName] = system
        end
      end
    end
  end
  for smName, system in pairs(self.CurrentSystemMap) do
    if not newSystemSet[smName] and system then
      system:OnDestroySKillsWidget()
    end
  end
  for smName, system in pairs(newSystemSet) do
    if not self.CurrentSystemMap[smName] and system then
      system:OnLoadSkillsWidget()
    end
  end
  self.CurrentSystemMap = newSystemSet
  self.hasValidTeam = next(newSystemSet) ~= nil
  for _, system in pairs(newSystemSet) do
    system:RefreshBackstageMount()
  end
end

function s_CSM_SUIM_SkillUI_Control:DestroySystemWidget()
  for smName, system in pairs(self.CurrentSystemMap) do
    if system then
      system:OnDestroySKillsWidget()
    end
  end
  self.CurrentSystemMap = {}
  self.hasValidTeam = false
end

return s_CSM_SUIM_SkillUI_Control
