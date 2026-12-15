local s_CSM_SUIM_SkillUI_Cynthia = _SP.MakeClass("Module/CommonSubModule/SubModule_SkillUIMgr/SkillUI_Base/s_CSM_SUIM_SkillUI_Base")
local WeaponIdInfo = {
  SkillEnergyBar = {WeaponIndex = 0, DepotID = 106},
  ChargeEnergyBar = {WeaponIndex = 0, DepotID = 101}
}

function s_CSM_SUIM_SkillUI_Cynthia:OnInitialize()
  self.Super.Super:OnInitialize()
  self.WidgetList = self:GetTableReader():GetWidgetList(self.SubSystemName)
end

function s_CSM_SUIM_SkillUI_Cynthia:OnUnInitialize()
  self.Super.Super:OnUnInitialize()
end

function s_CSM_SUIM_SkillUI_Cynthia:UpdateEnergyInfoByTick(CharacterInfo, TickDeltaTime)
  local UpdateUIInfoParamTab = {}
  local bHasAmmoEnergy, EnergyAmmoCur, EnergyAmmoMax = CharacterInfo:GetWeaponDepotAllBulletEnergy(nil, nil, WeaponIdInfo.SkillEnergyBar.DepotID, WeaponIdInfo.SkillEnergyBar.WeaponIndex)
  if bHasAmmoEnergy then
    UpdateUIInfoParamTab[1] = EnergyAmmoCur
    UpdateUIInfoParamTab[2] = EnergyAmmoMax
  else
    _SP.Logger.LogWarn(string.format("s_CSM_SUIM_SkillUI_Cynthia:UpdateEnergyInfoByTick GetWeaponDepotAllBulletEnergy failed SkillEnergyBar"))
    return
  end
  bHasAmmoEnergy, EnergyAmmoCur, EnergyAmmoMax = CharacterInfo:GetWeaponDepotAllBulletEnergy(nil, nil, WeaponIdInfo.ChargeEnergyBar.DepotID, WeaponIdInfo.ChargeEnergyBar.WeaponIndex)
  if bHasAmmoEnergy then
    UpdateUIInfoParamTab[3] = EnergyAmmoCur
    UpdateUIInfoParamTab[4] = EnergyAmmoMax
  else
    _SP.Logger.LogWarn(string.format("s_CSM_SUIM_SkillUI_Cynthia:UpdateEnergyInfoByTick GetWeaponDepotAllBulletEnergy failed ChargeEnergyBar"))
    return
  end
  local c_UMG_Energy = self.ParentSubModule:GetViewModel():GetWidgetLuaObject(self.UMG_NameType.EnergyPercentUI)
  if not c_UMG_Energy then
    return
  end
  local bIsInUltimateState = CharacterInfo:IsCynthiaInUltimateState()
  c_UMG_Energy:UpdateEnergyInfoByTick(UpdateUIInfoParamTab, bIsInUltimateState, TickDeltaTime, CharacterInfo)
  local c_UMG_ExtraEffect = self.ParentSubModule:GetViewModel():GetWidgetLuaObject(self.UMG_NameType.ExtraEffectUI)
  if not c_UMG_ExtraEffect then
    return
  end
  local HasData, QTEData = CharacterInfo:GetCynthiaQTEUIData()
  if HasData then
    c_UMG_ExtraEffect:UpdateQTE(QTEData, TickDeltaTime)
  end
end

function s_CSM_SUIM_SkillUI_Cynthia:CheckSkillCanBeUsed()
  local c_UMG_EnergyBar = self.ParentSubModule:GetViewModel():GetWidgetLuaObject(self.UMG_NameType.EnergyPercentUI)
  if not c_UMG_EnergyBar then
    return true
  end
  if not c_UMG_EnergyBar.CanDoSkill then
    return true
  end
  return c_UMG_EnergyBar:CanDoSkill()
end

return s_CSM_SUIM_SkillUI_Cynthia
