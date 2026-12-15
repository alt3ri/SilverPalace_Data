local s_CSM_SUIM_SkillUI_Rosy = _SP.MakeClass("Module/CommonSubModule/SubModule_SkillUIMgr/SkillUI_Base/s_CSM_SUIM_SkillUI_Base")
local WeaponIdInfo = {
  PetalsBar = {WeaponIndex = 0, DepotID = 15042001},
  ThornsBar = {WeaponIndex = 0, DepotID = 101}
}

function s_CSM_SUIM_SkillUI_Rosy:OnInitialize()
  self.Super.Super:OnInitialize()
  self.WidgetList = self:GetTableReader():GetWidgetList(self.SubSystemName)
  self.CanDoSkill = false
end

function s_CSM_SUIM_SkillUI_Rosy:OnUnInitialize()
  self.Super.Super:OnUnInitialize()
end

function s_CSM_SUIM_SkillUI_Rosy:UpdateEnergyInfoByTick(CharacterInfo)
  local UpdateUIInfoParamTab = {}
  local bHasAmmoEnergy, EnergyAmmoCur, EnergyAmmoMax
  bHasAmmoEnergy, EnergyAmmoCur, EnergyAmmoMax = CharacterInfo:GetWeaponDepotAllBulletEnergy(nil, nil, WeaponIdInfo.PetalsBar.DepotID, WeaponIdInfo.PetalsBar.WeaponIndex)
  if bHasAmmoEnergy then
    UpdateUIInfoParamTab[1] = EnergyAmmoCur
    UpdateUIInfoParamTab[2] = EnergyAmmoMax
    if not self.CanDoSkill then
      local CurPetalsPercent = (EnergyAmmoCur or 0) / EnergyAmmoMax
      self.CanDoSkill = CurPetalsPercent >= 0.99
    end
  else
    _SP.Logger.LogWarn(string.format("s_CSM_SUIM__SkillsUIRosy:UpdateEnergyInfoByTick GetWeaponDepotAllBulletEnergy failed PetalsBar"))
    return
  end
  bHasAmmoEnergy, EnergyAmmoCur, EnergyAmmoMax = CharacterInfo:GetWeaponDepotAllBulletEnergy(nil, nil, WeaponIdInfo.ThornsBar.DepotID, WeaponIdInfo.ThornsBar.WeaponIndex)
  if bHasAmmoEnergy then
    UpdateUIInfoParamTab[3] = EnergyAmmoCur
    UpdateUIInfoParamTab[4] = EnergyAmmoMax
  else
    _SP.Logger.LogWarn(string.format("s_CSM_SUIM__SkillsUIRosy:UpdateEnergyInfoByTick GetWeaponDepotAllBulletEnergy failed ThornsBar"))
    return
  end
  local c_UMG_Energy = self.ParentSubModule:GetViewModel():GetWidgetLuaObject(self.UMG_NameType.EnergyPercentUI)
  if c_UMG_Energy then
    c_UMG_Energy:UpdateEnergyInfoByTick(UpdateUIInfoParamTab)
  end
end

function s_CSM_SUIM_SkillUI_Rosy:CheckSkillCanBeUsed(bCost)
  if self.CanDoSkill then
    if bCost then
      self.CanDoSkill = false
    end
    return true
  end
  return false
end

return s_CSM_SUIM_SkillUI_Rosy
