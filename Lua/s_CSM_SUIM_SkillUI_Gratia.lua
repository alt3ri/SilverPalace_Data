local s_CSM_SUIM_SkillUI_Gratia = _SP.MakeClass("Module/CommonSubModule/SubModule_SkillUIMgr/SkillUI_Base/s_CSM_SUIM_SkillUI_Base")
local WeaponIdInfo = {
  SkillEnergyBar = {WeaponIndex = 0, DepotID = 999},
  ShieldEnergyBar = {WeaponIndex = 0, DepotID = 100}
}

function s_CSM_SUIM_SkillUI_Gratia:OnInitialize()
  self.Super.Super:OnInitialize()
  self.WidgetList = self:GetTableReader():GetWidgetList(self.SubSystemName)
  self.SkillCanBeUsed = false
end

function s_CSM_SUIM_SkillUI_Gratia:OnUnInitialize()
  self.Super.Super:OnUnInitialize()
end

function s_CSM_SUIM_SkillUI_Gratia:UpdateEnergyInfoByTick(CharacterInfo, TickDeltaTime)
  local UpdateUIInfoParamTab = {}
  local bHasAmmoEnergy, EnergyAmmoCur, EnergyAmmoMax = CharacterInfo:GetWeaponDepotAllBulletEnergy(nil, nil, WeaponIdInfo.SkillEnergyBar.DepotID, WeaponIdInfo.SkillEnergyBar.WeaponIndex)
  if bHasAmmoEnergy then
    UpdateUIInfoParamTab[1] = EnergyAmmoCur
    UpdateUIInfoParamTab[2] = EnergyAmmoMax
    if not self.SkillCanBeUsed then
      self.SkillCanBeUsed = EnergyAmmoCur / EnergyAmmoMax >= 1
    end
  else
    _SP.Logger.LogWarn(string.format("SM_Common_SkillsUIGratia:UpdateEnergyInfoByTick GetWeaponDepotAllBulletEnergy failed SkillEnergyBar"))
    return
  end
  local c_UMG_Energy = self.ParentSubModule:GetViewModel():GetWidgetLuaObject(self.UMG_NameType.EnergyPercentUI)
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
  local c_UMG_Extra = self.ParentSubModule:GetViewModel():GetWidgetLuaObject(self.UMG_NameType.ExtraEffectUI)
  if c_UMG_Extra then
    c_UMG_Extra:UpdateEnergyInfoByTick(UpdateUIInfoParamTab)
  end
  local bActive = CharacterInfo:IsGratiaShieldActivate()
  local bCasting1 = CharacterInfo:IsPlayerCastingSkill(15024001, false)
  local bCasting2 = CharacterInfo:IsPlayerCastingSkill(15024003, false)
  if c_UMG_Extra then
    c_UMG_Extra:UpdateShieldActiveState(bActive or bCasting1 or bCasting2)
  end
end

function s_CSM_SUIM_SkillUI_Gratia:CheckSkillCanBeUsed(needCost)
  if needCost then
    local skillCanBeUsed = self.SkillCanBeUsed
    if skillCanBeUsed then
      self.SkillCanBeUsed = false
    end
    return skillCanBeUsed
  end
  return self.SkillCanBeUsed
end

return s_CSM_SUIM_SkillUI_Gratia
