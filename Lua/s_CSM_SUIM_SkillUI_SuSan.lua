local s_CSM_SUIM_SkillUI_SuSan = _SP.MakeClass("Module/CommonSubModule/SubModule_SkillUIMgr/SkillUI_Base/s_CSM_SUIM_SkillUI_Base")
local WeaponIdInfo = {
  EnergyBar1 = {WeaponIndex = 0, DepotID = 10133002},
  EnergyBar2 = {WeaponIndex = 0, DepotID = 10133001},
  EnergyBar3 = {WeaponIndex = 0, DepotID = 10133003}
}

function s_CSM_SUIM_SkillUI_SuSan:OnInitialize()
  self.Super.Super:OnInitialize()
  self.WidgetList = self:GetTableReader():GetWidgetList(self.SubSystemName)
end

function s_CSM_SUIM_SkillUI_SuSan:OnUnInitialize()
  self.Super.Super:OnUnInitialize()
end

function s_CSM_SUIM_SkillUI_SuSan:UpdateEnergyInfoByTick(CharacterInfo, TickDeltaTime)
  local UpdateUIInfoParamTab = {}
  local bHasAmmoEnergy, EnergyAmmoCur, EnergyAmmoMax = CharacterInfo:GetWeaponDepotAllBulletEnergy(nil, nil, WeaponIdInfo.EnergyBar1.DepotID, WeaponIdInfo.EnergyBar1.WeaponIndex)
  if bHasAmmoEnergy then
    UpdateUIInfoParamTab[1] = EnergyAmmoCur
    UpdateUIInfoParamTab[2] = EnergyAmmoMax
  else
    return
  end
  bHasAmmoEnergy, EnergyAmmoCur, EnergyAmmoMax = CharacterInfo:GetWeaponDepotAllBulletEnergy(nil, nil, WeaponIdInfo.EnergyBar2.DepotID, WeaponIdInfo.EnergyBar2.WeaponIndex)
  if bHasAmmoEnergy then
    UpdateUIInfoParamTab[3] = EnergyAmmoCur
    UpdateUIInfoParamTab[4] = EnergyAmmoMax
  else
    return
  end
  bHasAmmoEnergy, EnergyAmmoCur, EnergyAmmoMax = CharacterInfo:GetWeaponDepotAllBulletEnergy(nil, nil, WeaponIdInfo.EnergyBar3.DepotID, WeaponIdInfo.EnergyBar3.WeaponIndex)
  if bHasAmmoEnergy then
    UpdateUIInfoParamTab[5] = EnergyAmmoCur
    UpdateUIInfoParamTab[6] = EnergyAmmoMax
  else
    return
  end
  local c_UMG_Energy = self.ParentSubModule:GetViewModel():GetWidgetLuaObject(self.UMG_NameType.EnergyPercentUI)
  if c_UMG_Energy then
    c_UMG_Energy:UpdateEnergyInfoByTick(UpdateUIInfoParamTab, TickDeltaTime, CharacterInfo)
  end
end

function s_CSM_SUIM_SkillUI_SuSan:CheckSkillCanBeUsed()
  local c_UMG_EnergyBar = self.ParentSubModule:GetViewModel():GetWidgetLuaObject(self.UMG_NameType.EnergyPercentUI)
  if not c_UMG_EnergyBar then
    return true
  end
  if not c_UMG_EnergyBar.CanDoSkill then
    return true
  end
  return c_UMG_EnergyBar:CanDoSkill()
end

return s_CSM_SUIM_SkillUI_SuSan
