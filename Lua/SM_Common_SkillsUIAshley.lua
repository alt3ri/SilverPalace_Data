local SM_Common_SkillsUIAshley = _SP.MakeClass("Module/CommonSubModule/SubModule_CharactorSkillsUI/SM_SkillsUIBase/SM_Common_SkillsUIBase")
SM_Common_SkillsUIAshley.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_CharactorSkillsUI/SM_SkillsUIAshley/SMC_Common_SkillsUIAshley"):New()
local WeaponIdInfo = {
  bOverHeating = {WeaponIndex = 0, DepotID = 102},
  bInFlareMode = {WeaponIndex = 2, DepotID = 100},
  UltSkill = {WeaponIndex = 0, DepotID = 99},
  FlareSkill = {WeaponIndex = 2, DepotID = 200}
}

function SM_Common_SkillsUIAshley:OnInitialize(MainModuleConfig)
  self.Super.Super:OnInitialize(MainModuleConfig)
  self.UMG_NameType = {
    EnergyPercentUI = "UMG_SkillPAshley",
    CrosshairUI = "UMG_CrosshairAshley",
    ExtraEffectUI = "UMG_SkillExAshley"
  }
end

function SM_Common_SkillsUIAshley:OnUnInitialize()
  self.Super.Super:OnUnInitialize()
end

function SM_Common_SkillsUIAshley:UpdateEnergyInfoByTick(CharacterInfo)
  local UpdateUIInfoParamTab = {}
  local EnergyDepotId, EnergyWeaponIndex = 0, 0
  local EnergyState1, EnergyState2
  EnergyState1, EnergyState2 = CharacterInfo:GetAshleyEnergyState(EnergyState1, EnergyState2)
  if EnergyState2 then
    EnergyDepotId = WeaponIdInfo.bInFlareMode.DepotID
    EnergyWeaponIndex = WeaponIdInfo.bInFlareMode.WeaponIndex
  else
    EnergyDepotId = WeaponIdInfo.bOverHeating.DepotID
    EnergyWeaponIndex = WeaponIdInfo.bOverHeating.WeaponIndex
  end
  if self.WeaponIndex ~= EnergyWeaponIndex then
    self.WeaponIndex = EnergyWeaponIndex
    local UISkillButton = self:GetOtherSubModule("UISkillButton")
    if UISkillButton then
      UISkillButton:UpdateSkillIcon()
    end
  end
  local bHasAmmoEnergy, EnergyAmmoCur, EnergyAmmoMax = CharacterInfo:GetWeaponDepotAllBulletEnergy(nil, nil, EnergyDepotId, EnergyWeaponIndex)
  if bHasAmmoEnergy then
    UpdateUIInfoParamTab[1] = EnergyState1
    UpdateUIInfoParamTab[2] = EnergyState2
    UpdateUIInfoParamTab[3] = EnergyAmmoCur
    UpdateUIInfoParamTab[4] = EnergyAmmoMax
    local ShowVX_RightKey = not EnergyState2 and 0 == EnergyAmmoCur
  else
    _SP.Logger.LogWarn(string.format("SM_Common_SkillsUIAshley:UpdateEnergyInfoByTick GetWeaponDepotAllBulletEnergy failed"))
    return
  end
  EnergyDepotId = WeaponIdInfo.FlareSkill.DepotID
  EnergyWeaponIndex = WeaponIdInfo.FlareSkill.WeaponIndex
  bHasAmmoEnergy, EnergyAmmoCur, EnergyAmmoMax = CharacterInfo:GetWeaponDepotAllBulletEnergy(nil, nil, EnergyDepotId, EnergyWeaponIndex)
  if bHasAmmoEnergy then
    UpdateUIInfoParamTab[5] = EnergyAmmoCur
    UpdateUIInfoParamTab[6] = EnergyAmmoMax
  else
    _SP.Logger.LogWarn(string.format("SM_Common_SkillsUIAshley:UpdateEnergyInfoByTick GetWeaponDepotAllBulletEnergy failed FlareSkill"))
    return
  end
  local c_UMG_Energy = self:GetViewModel():GetWidgetLuaObject(self.UMG_NameType.EnergyPercentUI)
  if not c_UMG_Energy then
    return
  end
  c_UMG_Energy:UpdateEnergyInfoByTick(UpdateUIInfoParamTab)
  local speedValue = CharacterInfo:GetAshleyConsumeEnergySpeedDuringFlareMode()
  c_UMG_Energy:SetFireBarSpeed(speedValue)
  local c_UMG_Crosshair = self:GetViewModel():GetWidgetLuaObject(self.UMG_NameType.CrosshairUI)
  if not c_UMG_Crosshair then
    return
  end
  c_UMG_Crosshair:UpdateEnergyInfoByTick(UpdateUIInfoParamTab)
  local bFireFail = CharacterInfo:IsAshleyHeroReTriggerMachineGunSkillFailed()
  local canShowFail = 0 == self.WeaponIndex and EnergyState1 and bFireFail
  if c_UMG_Energy then
    c_UMG_Energy:SetIsFireFail(canShowFail)
  end
  if c_UMG_Crosshair then
    c_UMG_Crosshair:SetIsFireFail(canShowFail)
  end
end

function SM_Common_SkillsUIAshley:OverrideUltSkillPer(CharacterInfo)
  local EnergyState1, EnergyState2
  EnergyState1, EnergyState2 = CharacterInfo:GetAshleyEnergyState(EnergyState1, EnergyState2)
  if EnergyState2 then
    local bHasAmmoEnergy, EnergyAmmoCur, EnergyAmmoMax = CharacterInfo:GetWeaponDepotAllBulletEnergy(nil, nil, WeaponIdInfo.FlareSkill.DepotID, WeaponIdInfo.FlareSkill.WeaponIndex)
    if bHasAmmoEnergy then
      return EnergyAmmoMax, EnergyAmmoCur
    end
  else
    return CharacterInfo:GetUltimateAmmoDepot_CPP()
  end
  return 0, 0
end

function SM_Common_SkillsUIAshley:OverrideUltSkillCD(CharacterInfo)
  local EnergyState1, EnergyState2
  EnergyState1, EnergyState2 = CharacterInfo:GetAshleyEnergyState(EnergyState1, EnergyState2)
  if EnergyState2 then
    return true, 0, 0
  else
    return CharacterInfo:GetWeaponDepotAllBulletEnergy_CPP(WeaponIdInfo.UltSkill.DepotID, WeaponIdInfo.UltSkill.WeaponIndex)
  end
end

return SM_Common_SkillsUIAshley
