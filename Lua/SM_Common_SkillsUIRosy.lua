local SM_Common_SkillsUIRosy = _SP.MakeClass("Module/CommonSubModule/SubModule_CharactorSkillsUI/SM_SkillsUIBase/SM_Common_SkillsUIBase")
SM_Common_SkillsUIRosy.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_CharactorSkillsUI/SM_SkillsUIRosy/SMC_Common_SkillsUIRosy"):New()
local WeaponIdInfo = {
  PetalsBar = {WeaponIndex = 0, DepotID = 15042001},
  ThornsBar = {WeaponIndex = 0, DepotID = 101}
}

function SM_Common_SkillsUIRosy:OnInitialize(MainModuleConfig)
  self.Super.Super:OnInitialize(MainModuleConfig)
  self.UMG_NameType = {
    EnergyPercentUI = "UMG_SkillPRosy"
  }
end

function SM_Common_SkillsUIRosy:OnUnInitialize()
  self.Super.Super:OnUnInitialize()
end

function SM_Common_SkillsUIRosy:UpdateEnergyInfoByTick(CharacterInfo)
  local UpdateUIInfoParamTab = {}
  local bHasAmmoEnergy, EnergyAmmoCur, EnergyAmmoMax
  bHasAmmoEnergy, EnergyAmmoCur, EnergyAmmoMax = CharacterInfo:GetWeaponDepotAllBulletEnergy(nil, nil, WeaponIdInfo.PetalsBar.DepotID, WeaponIdInfo.PetalsBar.WeaponIndex)
  if bHasAmmoEnergy then
    UpdateUIInfoParamTab[1] = EnergyAmmoCur
    UpdateUIInfoParamTab[2] = EnergyAmmoMax
  else
    _SP.Logger.LogWarn(string.format("SM_Common_SkillsUIRosy:UpdateEnergyInfoByTick GetWeaponDepotAllBulletEnergy failed PetalsBar"))
    return
  end
  bHasAmmoEnergy, EnergyAmmoCur, EnergyAmmoMax = CharacterInfo:GetWeaponDepotAllBulletEnergy(nil, nil, WeaponIdInfo.ThornsBar.DepotID, WeaponIdInfo.ThornsBar.WeaponIndex)
  if bHasAmmoEnergy then
    UpdateUIInfoParamTab[3] = EnergyAmmoCur
    UpdateUIInfoParamTab[4] = EnergyAmmoMax
  else
    _SP.Logger.LogWarn(string.format("SM_Common_SkillsUIRosy:UpdateEnergyInfoByTick GetWeaponDepotAllBulletEnergy failed ThornsBar"))
    return
  end
  local c_UMG_Energy = self:GetViewModel():GetWidgetLuaObject(self.UMG_NameType.EnergyPercentUI)
  if c_UMG_Energy then
    c_UMG_Energy:UpdateEnergyInfoByTick(UpdateUIInfoParamTab)
  end
end

return SM_Common_SkillsUIRosy
