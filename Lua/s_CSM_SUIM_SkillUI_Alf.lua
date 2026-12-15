local s_CSM_SUIM_SkillUI_Alf = _SP.MakeClass("Module/CommonSubModule/SubModule_SkillUIMgr/SkillUI_Base/s_CSM_SUIM_SkillUI_Base")
local WeaponIdInfo = {
  ShotGun = {WeaponIndex = 0, DepotID = 4001},
  ShotGunBack = {WeaponIndex = 0, DepotID = 4003},
  Flamethrower = {WeaponIndex = 1, DepotID = 10044002}
}
local CHARACTER_ID = 1004

function s_CSM_SUIM_SkillUI_Alf:OnInitialize()
  self.Super.Super:OnInitialize()
  self.WidgetList = self:GetTableReader():GetWidgetList(self.SubSystemName)
  local RoleManagerModule = self:GetOtherSubModule("RoleManager")
  if RoleManagerModule then
    self.CharacterOperatorSystem = RoleManagerModule:GetSubModuleSystem("CharacterOperatorSystem")
    if self.CharacterOperatorSystem then
      self.OnRoleChangedHandle = self.CharacterOperatorSystem.onCurrentCharacterChangedEvent:Register(self, self.OnRoleChanged)
    else
      _SP.Logger.LogError("s_CSM_SUIM_SkillUI_Alf:OnInitialize CharacterOperatorSystem is nil")
    end
  end
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogFormat("s_CSM_SUIM_SkillUI_Alf:OnInitialize PlayerDetailDataModule nil")
    return
  end
  self.OnCharacterToBackStageHandle = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnCharacterToBackStage, self, self.OnCharacterToBackStage)
  self.OnCharacterToForegroundHandle = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnCharacterToForeground, self, self.OnCharacterToForeground)
end

function s_CSM_SUIM_SkillUI_Alf:OnUnInitialize()
  if self.CharacterOperatorSystem and self.OnRoleChangedHandle then
    self.CharacterOperatorSystem.onCurrentCharacterChangedEvent:UnRegister(self.OnRoleChangedHandle)
    self.OnRoleChangedHandle = nil
  end
  if self.OnCharacterToBackStageHandle then
    _SP.CppEventCenter:UnRegisterCppEvent(self.OnCharacterToBackStageHandle)
    self.OnCharacterToBackStageHandle = nil
  end
  if self.OnCharacterToForegroundHandle then
    _SP.CppEventCenter:UnRegisterCppEvent(self.OnCharacterToForegroundHandle)
    self.OnCharacterToForegroundHandle = nil
  end
  self:ClearNavTrack()
  self.Super.Super:OnUnInitialize()
end

function s_CSM_SUIM_SkillUI_Alf:ClearNavTrack()
  local NavModule = self:GetOtherSubModule("NavigationSubModule")
  if not NavModule then
    return
  end
  if self.initSticker and self.instID then
    NavModule:RemoveNavigationPoint(_SP.DataManager.DataEnumTypeConfig.NavType.AlfSticker, self.instID)
    self.initSticker = false
  end
end

function s_CSM_SUIM_SkillUI_Alf:IsAlfPawnID(PawnID)
  return PawnID == self:GetCharacterPawnID(CHARACTER_ID)
end

function s_CSM_SUIM_SkillUI_Alf:OnCharacterToForeground(PawnID)
  if self:IsAlfPawnID(PawnID) and not self.initSticker then
    self:InitSticker(true)
  end
end

function s_CSM_SUIM_SkillUI_Alf:OnCharacterToBackStage(PawnID)
  if self:IsAlfPawnID(PawnID) and self.initSticker then
    self:InitSticker(false)
  end
end

function s_CSM_SUIM_SkillUI_Alf:OnRoleChanged(index)
  if not self.CharacterOperatorSystem or not self.PlayerDetailDataModule then
    return
  end
  local curRoleID = self.CharacterOperatorSystem:GetCurRoleID()
  if not curRoleID then
    return
  end
  local curCharacterData = self.PlayerDetailDataModule:GetCharacterData(curRoleID)
  if not curCharacterData then
    return
  end
  if curCharacterData.character_id == CHARACTER_ID then
  elseif curCharacterData.character_id ~= CHARACTER_ID then
  end
end

function s_CSM_SUIM_SkillUI_Alf:InitSticker(bInit)
  if not self.PlayerDetailDataModule then
    return
  end
  if bInit then
    local NewInstID = self:GetCurrentCharacterInstID(CHARACTER_ID)
    if not NewInstID or 0 == NewInstID then
      _SP.Logger.LogFormat("s_CSM_SUIM_SkillUI_Alf:InitSticker instID nil")
      return
    end
    local NavModule = self:GetOtherSubModule("NavigationSubModule")
    self.instID = NewInstID
    local NavParam = NavModule:GetNavParam()
    NavParam.WorldID = _SP.ModuleManager:GetSubModule("WorldRegionModule"):GetCurrentWorldID()
    NavParam.bAutoExitNav = false
    NavParam.bTrackOnBorder = true
    NavParam.ConsumerID = self.instID
    NavParam.SocketName = "soc_head_effect"
    NavParam.FunctionConsumerType = UE.ESPActorType.e_at_Player
    NavModule:SetNavigationPoint(_SP.DataManager.DataEnumTypeConfig.NavType.AlfSticker, self.instID, NavParam)
    self.initSticker = true
  else
    local NavModule = self:GetOtherSubModule("NavigationSubModule")
    if self.instID then
      NavModule:RemoveNavigationPoint(_SP.DataManager.DataEnumTypeConfig.NavType.AlfSticker, self.instID)
    end
    self.initSticker = false
  end
end

function s_CSM_SUIM_SkillUI_Alf:UpdateEnergyInfoByTick(CharacterInfo)
  if self.UMG_NameType.ExtraEffectUI then
    local c_UMG_Extra = self.ParentSubModule:GetViewModel():GetWidgetLuaObject(self.UMG_NameType.ExtraEffectUI)
    if c_UMG_Extra then
      c_UMG_Extra:UpdateExtraCrosshair(CharacterInfo)
    end
  end
  local UpdateUIInfoParamTab = {}
  local EnergyDepotId, EnergyWeaponIndex = 0, 0
  local hasWeapon, WeaponIndex
  hasWeapon, WeaponIndex = CharacterInfo:GetCurrentWeaponIndex()
  if not hasWeapon then
    return
  end
  if self.WeaponIndex ~= WeaponIndex then
    self.WeaponIndex = WeaponIndex
    local UISkillButton = self:GetOtherSubModule("UISkillButton")
    if UISkillButton then
      UISkillButton:UpdateSkillIcon()
    end
  end
  local bHasAmmoEnergy, EnergyAmmoCur, EnergyAmmoMax
  if 0 == WeaponIndex then
    EnergyDepotId = WeaponIdInfo.ShotGun.DepotID
    EnergyWeaponIndex = WeaponIdInfo.ShotGun.WeaponIndex
    bHasAmmoEnergy, EnergyAmmoCur, EnergyAmmoMax = CharacterInfo:GetWeaponAmmoInfo(EnergyDepotId, nil, nil, EnergyWeaponIndex)
  elseif 1 == WeaponIndex then
    EnergyDepotId = WeaponIdInfo.Flamethrower.DepotID
    EnergyWeaponIndex = WeaponIdInfo.Flamethrower.WeaponIndex
    bHasAmmoEnergy, EnergyAmmoCur, EnergyAmmoMax = CharacterInfo:GetWeaponDepotAllBulletEnergy(nil, nil, EnergyDepotId, EnergyWeaponIndex)
  else
    EnergyDepotId = WeaponIdInfo.ShotGun.DepotID
    EnergyWeaponIndex = WeaponIdInfo.ShotGun.WeaponIndex
    bHasAmmoEnergy, EnergyAmmoCur, EnergyAmmoMax = CharacterInfo:GetWeaponAmmoInfo(EnergyDepotId, nil, nil, EnergyWeaponIndex)
  end
  if bHasAmmoEnergy then
    UpdateUIInfoParamTab[1] = WeaponIndex
    UpdateUIInfoParamTab[2] = EnergyAmmoCur
    UpdateUIInfoParamTab[3] = EnergyAmmoMax
  else
    _SP.Logger.LogWarn(string.format("SM_Common_SkillsUIAshley:UpdateEnergyInfoByTick GetWeaponDepotAllBulletEnergy failed"))
    return
  end
  EnergyDepotId = WeaponIdInfo.ShotGunBack.DepotID
  EnergyWeaponIndex = WeaponIdInfo.ShotGunBack.WeaponIndex
  bHasAmmoEnergy, EnergyAmmoCur, EnergyAmmoMax = CharacterInfo:GetWeaponDepotAllBulletEnergy(nil, nil, EnergyDepotId, EnergyWeaponIndex)
  if bHasAmmoEnergy then
    UpdateUIInfoParamTab[4] = EnergyAmmoCur
    UpdateUIInfoParamTab[5] = EnergyAmmoMax
  else
    _SP.Logger.LogWarn(string.format("SM_Common_SkillsUIAshley:UpdateEnergyInfoByTick GetWeaponDepotAllBulletEnergy failed Back"))
    return
  end
  local c_UMG_Energy = self.ParentSubModule:GetViewModel():GetWidgetLuaObject(self.UMG_NameType.EnergyPercentUI)
  if c_UMG_Energy then
    c_UMG_Energy:UpdateEnergyInfoByTick(UpdateUIInfoParamTab)
  end
end

function s_CSM_SUIM_SkillUI_Alf:OverrideUltSkillCD(CharacterInfo)
  if 1 == self.WeaponIndex then
    return true, 0, 0
  else
    return CharacterInfo:GetWeaponDepotAllBulletEnergy_CPP(99, 0)
  end
end

function s_CSM_SUIM_SkillUI_Alf:ShowCrosshairKillEnemy(KillAttackIDList)
  local c_UMG_Crosshair = self.ParentSubModule:GetViewModel():GetWidgetLuaObject(self.UMG_NameType.CrosshairUI)
  if c_UMG_Crosshair then
    c_UMG_Crosshair:ShowCrosshairKillEnemy(KillAttackIDList)
  end
end

function s_CSM_SUIM_SkillUI_Alf:UpdateChargingState(IsChargingState)
  local c_UMG_Crosshair = self.ParentSubModule:GetViewModel():GetWidgetLuaObject(self.UMG_NameType.CrosshairUI)
  if c_UMG_Crosshair then
    c_UMG_Crosshair:UpdateChargingState(IsChargingState)
  end
end

return s_CSM_SUIM_SkillUI_Alf
