local SM_Common_SkillsUIAlf = _SP.MakeClass("Module/CommonSubModule/SubModule_CharactorSkillsUI/SM_SkillsUIBase/SM_Common_SkillsUIBase")
SM_Common_SkillsUIAlf.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_CharactorSkillsUI/SM_SkillsUIAlf/SMC_Common_SkillsUIAlf"):New()
local WeaponIdInfo = {
  ShotGun = {WeaponIndex = 0, DepotID = 4001},
  ShotGunBack = {WeaponIndex = 0, DepotID = 4002},
  Flamethrower = {WeaponIndex = 1, DepotID = 10044002}
}

function SM_Common_SkillsUIAlf:OnInitialize(MainModuleConfig)
  self.Super.Super:OnInitialize(MainModuleConfig)
  self.UMG_NameType = {
    EnergyPercentUI = "UMG_SkillPAlf",
    CrosshairUI = "UMG_CrosshairAlf"
  }
end

function SM_Common_SkillsUIAlf:OnUnInitialize()
  self.Super.Super:OnUnInitialize()
end

function SM_Common_SkillsUIAlf:UpdateEnergyInfoByTick(CharacterInfo)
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
  bHasAmmoEnergy, EnergyAmmoCur, EnergyAmmoMax = CharacterInfo:GetWeaponAmmoInfo(EnergyDepotId, nil, nil, EnergyWeaponIndex)
  if bHasAmmoEnergy then
    UpdateUIInfoParamTab[4] = EnergyAmmoCur
    UpdateUIInfoParamTab[5] = EnergyAmmoMax
  else
    _SP.Logger.LogWarn(string.format("SM_Common_SkillsUIAshley:UpdateEnergyInfoByTick GetWeaponDepotAllBulletEnergy failed Back"))
    return
  end
  local c_UMG_Energy = self:GetViewModel():GetWidgetLuaObject(self.UMG_NameType.EnergyPercentUI)
  if c_UMG_Energy then
    c_UMG_Energy:UpdateEnergyInfoByTick(UpdateUIInfoParamTab)
  end
  local c_UMG_Crosshair = self:GetViewModel():GetWidgetLuaObject(self.UMG_NameType.CrosshairUI)
  if c_UMG_Crosshair then
    c_UMG_Crosshair:UpdateEnergyInfoByTick(UpdateUIInfoParamTab)
  end
  local bFireFail = CharacterInfo:GetAlfShotGunIsFireFail()
  local canShowFail = 0 == WeaponIndex and 0 == UpdateUIInfoParamTab[2] and bFireFail
  if c_UMG_Energy then
    c_UMG_Energy:SetShotGunIsFireFail(canShowFail)
  end
  if c_UMG_Crosshair then
    c_UMG_Crosshair:SetShotGunIsFireFail(canShowFail)
  end
end

function SM_Common_SkillsUIAlf:OverrideUltSkillCD(CharacterInfo)
  if 1 == self.WeaponIndex then
    return true, 0, 0
  else
    return CharacterInfo:GetWeaponDepotAllBulletEnergy_CPP(99, 0)
  end
end

function SM_Common_SkillsUIAlf:ShowCrosshairKillEnemy(KillAttackIDList)
  local c_UMG_Crosshair = self:GetViewModel():GetWidgetLuaObject(self.UMG_NameType.CrosshairUI)
  if c_UMG_Crosshair then
    c_UMG_Crosshair:ShowCrosshairKillEnemy(KillAttackIDList)
  end
end

function SM_Common_SkillsUIAlf:UpdateChargingState(IsChargingState)
  local c_UMG_Crosshair = self:GetViewModel():GetWidgetLuaObject(self.UMG_NameType.CrosshairUI)
  if c_UMG_Crosshair then
    c_UMG_Crosshair:UpdateChargingState(IsChargingState)
  end
end

return SM_Common_SkillsUIAlf
