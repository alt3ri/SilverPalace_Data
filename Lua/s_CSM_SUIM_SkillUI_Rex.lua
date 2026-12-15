local s_CSM_SUIM_SkillUI_Rex = _SP.MakeClass("Module/CommonSubModule/SubModule_SkillUIMgr/SkillUI_Base/s_CSM_SUIM_SkillUI_Base")
local WeaponIdInfo = {
  NormalBar = {WeaponIndex = 0, DepotID = 4001},
  SkillBar = {WeaponIndex = 0, DepotID = 4002}
}

function s_CSM_SUIM_SkillUI_Rex:OnInitialize()
  self.Super.Super:OnInitialize()
  self.WidgetList = self:GetTableReader():GetWidgetList(self.SubSystemName)
  self.LastBarPercent = 0
  self.LastPointCount = 0
  self.SkillPointCount = 3
end

function s_CSM_SUIM_SkillUI_Rex:OnUnInitialize()
  self.Super.Super:OnUnInitialize()
end

function s_CSM_SUIM_SkillUI_Rex:UpdateEnergyInfoByTick(CharacterInfo, TickDeltaTime)
  local UpdateUIInfoParamTab = {}
  local bHasAmmoEnergy, EnergyAmmoCur, EnergyAmmoMax
  bHasAmmoEnergy, EnergyAmmoCur, EnergyAmmoMax = CharacterInfo:GetWeaponDepotAllBulletEnergy(nil, nil, WeaponIdInfo.NormalBar.DepotID, WeaponIdInfo.NormalBar.WeaponIndex)
  if bHasAmmoEnergy then
    UpdateUIInfoParamTab[1] = EnergyAmmoCur
    UpdateUIInfoParamTab[2] = EnergyAmmoMax
  else
    _SP.Logger.LogWarn(string.format("s_CSM_SUIM_SkillUI_Rex:UpdateEnergyInfoByTick GetWeaponDepotAllBulletEnergy failed NormalBar"))
    return
  end
  bHasAmmoEnergy, EnergyAmmoCur, EnergyAmmoMax = CharacterInfo:GetWeaponDepotAllBulletEnergy(nil, nil, WeaponIdInfo.SkillBar.DepotID, WeaponIdInfo.SkillBar.WeaponIndex)
  if bHasAmmoEnergy then
    UpdateUIInfoParamTab[3] = EnergyAmmoCur
    UpdateUIInfoParamTab[4] = EnergyAmmoMax
  else
    _SP.Logger.LogWarn(string.format("s_CSM_SUIM_SkillUI_Rex:UpdateEnergyInfoByTick GetWeaponDepotAllBulletEnergy failed SkillBar"))
    return
  end
  local c_UMG_Energy = self.ParentSubModule:GetViewModel():GetWidgetLuaObject(self.UMG_NameType.EnergyPercentUI)
  if c_UMG_Energy then
    c_UMG_Energy:UpdateEnergyInfoByTick(UpdateUIInfoParamTab, TickDeltaTime)
  end
end

function s_CSM_SUIM_SkillUI_Rex:CheckSkillCanBeUsed()
  local c_UMG_EnergyBar = self.ParentSubModule:GetViewModel():GetWidgetLuaObject(self.UMG_NameType.EnergyPercentUI)
  if not c_UMG_EnergyBar then
    return true
  end
  if not c_UMG_EnergyBar.CanDoSkill then
    return true
  end
  return c_UMG_EnergyBar:CanDoSkill()
end

return s_CSM_SUIM_SkillUI_Rex
