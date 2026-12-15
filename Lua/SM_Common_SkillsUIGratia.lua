local SM_Common_SkillsUIGratia = _SP.MakeClass("Module/CommonSubModule/SubModule_CharactorSkillsUI/SM_SkillsUIBase/SM_Common_SkillsUIBase")
SM_Common_SkillsUIGratia.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_CharactorSkillsUI/SM_SkillsUIGratia/SMC_Common_SkillsUIGratia"):New()
local WeaponIdInfo = {
  SkillEnergyBar = {WeaponIndex = 0, DepotID = 999},
  ShieldEnergyBar = {WeaponIndex = 0, DepotID = 100}
}

function SM_Common_SkillsUIGratia:OnInitialize(MainModuleConfig)
  self.Super.Super:OnInitialize(MainModuleConfig)
  self.UMG_NameType = {
    EnergyPercentUI = "UMG_SkillPGratia",
    ExtraEffectUI = "UMG_SkillExGratia"
  }
end

function SM_Common_SkillsUIGratia:OnUnInitialize()
  self.Super.Super:OnUnInitialize()
end

function SM_Common_SkillsUIGratia:UpdateEnergyInfoByTick(CharacterInfo, TickDeltaTime)
  local UpdateUIInfoParamTab = {}
  local bHasAmmoEnergy, EnergyAmmoCur, EnergyAmmoMax = CharacterInfo:GetWeaponDepotAllBulletEnergy(nil, nil, WeaponIdInfo.SkillEnergyBar.DepotID, WeaponIdInfo.SkillEnergyBar.WeaponIndex)
  if bHasAmmoEnergy then
    UpdateUIInfoParamTab[1] = EnergyAmmoCur
    UpdateUIInfoParamTab[2] = EnergyAmmoMax
    local ShowVX_RightKey = EnergyAmmoCur == EnergyAmmoMax
  else
    _SP.Logger.LogWarn(string.format("SM_Common_SkillsUIGratia:UpdateEnergyInfoByTick GetWeaponDepotAllBulletEnergy failed SkillEnergyBar"))
    return
  end
  local c_UMG_Energy = self:GetViewModel():GetWidgetLuaObject(self.UMG_NameType.EnergyPercentUI)
  if not c_UMG_Energy then
    return
  end
  c_UMG_Energy:UpdateEnergyInfoByTick(UpdateUIInfoParamTab, TickDeltaTime)
  bHasAmmoEnergy, EnergyAmmoCur, EnergyAmmoMax = CharacterInfo:GetWeaponDepotAllBulletEnergy(nil, nil, WeaponIdInfo.ShieldEnergyBar.DepotID, WeaponIdInfo.ShieldEnergyBar.WeaponIndex)
  if bHasAmmoEnergy then
    UpdateUIInfoParamTab[1] = EnergyAmmoCur
    UpdateUIInfoParamTab[2] = EnergyAmmoMax
  else
    _SP.Logger.LogWarn(string.format("SM_Common_SkillsUIGratia:UpdateEnergyInfoByTick GetWeaponDepotAllBulletEnergy failed ShieldEnergyBar"))
    return
  end
  local c_UMG_Extra = self:GetViewModel():GetWidgetLuaObject(self.UMG_NameType.ExtraEffectUI)
  if c_UMG_Extra then
    c_UMG_Extra:UpdateEnergyInfoByTick(UpdateUIInfoParamTab)
  end
  local bActive = CharacterInfo:IsGratiaShieldActivate()
  if c_UMG_Extra then
    c_UMG_Extra:UpdateShieldActiveState(bActive)
  end
end

return SM_Common_SkillsUIGratia
