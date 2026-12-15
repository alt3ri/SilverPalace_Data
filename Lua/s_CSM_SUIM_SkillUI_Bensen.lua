local s_CSM_SUIM_SkillUI_Bensen = _SP.MakeClass("Module/CommonSubModule/SubModule_SkillUIMgr/SkillUI_Base/s_CSM_SUIM_SkillUI_Base")
local WeaponIdInfo = {
  EnergyBar1 = {WeaponIndex = 0, DepotID = 15081001},
  EnergyBar2 = {WeaponIndex = 0, DepotID = 15081002}
}

function s_CSM_SUIM_SkillUI_Bensen:OnInitialize()
  self.Super.Super:OnInitialize()
  self.WidgetList = self:GetTableReader():GetWidgetList(self.SubSystemName)
  self.bIsSpecialUltimate = false
end

function s_CSM_SUIM_SkillUI_Bensen:OnUnInitialize()
  self.Super.Super:OnUnInitialize()
end

function s_CSM_SUIM_SkillUI_Bensen:UpdateEnergyInfoByTick(CharacterInfo, TickDeltaTime)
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
  local c_UMG_Energy = self.ParentSubModule:GetViewModel():GetWidgetLuaObject(self.UMG_NameType.EnergyPercentUI)
  if c_UMG_Energy then
    c_UMG_Energy:UpdateEnergyInfoByTick(UpdateUIInfoParamTab, TickDeltaTime, CharacterInfo)
  end
  local bIsSpecialUltimate = CharacterInfo:IsCurrentCharacterSpecialTagEnabled(15081508)
  local c_UMG_UltimateCustom = self.ParentSubModule:GetViewModel():GetWidgetLuaObject(self.UMG_NameType.UltimateCustomUI)
  if c_UMG_UltimateCustom then
    c_UMG_UltimateCustom:UpdateUltimateCustomState(bIsSpecialUltimate)
  end
end

function s_CSM_SUIM_SkillUI_Bensen:CheckSkillCanBeUsed()
  local c_UMG_EnergyBar = self.ParentSubModule:GetViewModel():GetWidgetLuaObject(self.UMG_NameType.EnergyPercentUI)
  if not c_UMG_EnergyBar then
    return true
  end
  if not c_UMG_EnergyBar.CanDoSkill then
    return true
  end
  return c_UMG_EnergyBar:CanDoSkill()
end

return s_CSM_SUIM_SkillUI_Bensen
