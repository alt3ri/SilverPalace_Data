local s_CSM_SUIM_SkillUI_Lisa = _SP.MakeClass("Module/CommonSubModule/SubModule_SkillUIMgr/SkillUI_Base/s_CSM_SUIM_SkillUI_Base")
local WeaponIdInfo = {
  SkillEnergyBar = {WeaponIndex = 0, DepotID = 10091001},
  ChargeEnergyBar = {WeaponIndex = 0, DepotID = 10091002}
}
local ChargeStepSpecialTag = {
  [1] = 1009200201,
  [2] = 1009200202,
  [3] = 1009200203
}

function s_CSM_SUIM_SkillUI_Lisa:OnInitialize()
  self.Super.Super:OnInitialize()
  self.WidgetList = self:GetTableReader():GetWidgetList(self.SubSystemName)
  self.SkillCanBeUsed = false
end

function s_CSM_SUIM_SkillUI_Lisa:OnUnInitialize()
  self.Super.Super:OnUnInitialize()
end

function s_CSM_SUIM_SkillUI_Lisa:UpdateEnergyInfoByTick(CharacterInfo, TickDeltaTime)
  local UpdateUIInfoParamTab = {}
  local bHasAmmoEnergy, EnergyAmmoCur, EnergyAmmoMax = CharacterInfo:GetWeaponDepotAllBulletEnergy(nil, nil, WeaponIdInfo.SkillEnergyBar.DepotID, WeaponIdInfo.SkillEnergyBar.WeaponIndex)
  if bHasAmmoEnergy then
    UpdateUIInfoParamTab[1] = EnergyAmmoCur
    UpdateUIInfoParamTab[2] = EnergyAmmoMax
    if not self.SkillCanBeUsed then
      self.SkillCanBeUsed = EnergyAmmoCur / EnergyAmmoMax >= 1
    end
  else
    _SP.Logger.LogWarn(string.format("s_CSM_SUIM_SkillUI_Lisa:UpdateEnergyInfoByTick GetWeaponDepotAllBulletEnergy failed SkillEnergyBar"))
    return
  end
  bHasAmmoEnergy, EnergyAmmoCur, EnergyAmmoMax = CharacterInfo:GetWeaponDepotAllBulletEnergy(nil, nil, WeaponIdInfo.ChargeEnergyBar.DepotID, WeaponIdInfo.ChargeEnergyBar.WeaponIndex)
  if bHasAmmoEnergy then
    UpdateUIInfoParamTab[3] = EnergyAmmoCur
    UpdateUIInfoParamTab[4] = EnergyAmmoMax
  else
    _SP.Logger.LogWarn(string.format("s_CSM_SUIM_SkillUI_Lisa:UpdateEnergyInfoByTick GetWeaponDepotAllBulletEnergy failed ChargeEnergyBar"))
    return
  end
  local c_UMG_Energy = self.ParentSubModule:GetViewModel():GetWidgetLuaObject(self.UMG_NameType.EnergyPercentUI)
  if not c_UMG_Energy then
    return
  end
  local ChargeTag1 = CharacterInfo:IsCurrentCharacterSpecialTagEnabled(ChargeStepSpecialTag[1])
  local ChargeTag2 = CharacterInfo:IsCurrentCharacterSpecialTagEnabled(ChargeStepSpecialTag[2])
  local ChargeTag3 = CharacterInfo:IsCurrentCharacterSpecialTagEnabled(ChargeStepSpecialTag[3])
  local ChargeStep = ChargeTag3 and 3 or ChargeTag2 and 2 or ChargeTag1 and 1 or 0
  c_UMG_Energy:UpdateChargeStep(ChargeStep)
  c_UMG_Energy:UpdateEnergyInfoByTick(UpdateUIInfoParamTab, TickDeltaTime)
end

function s_CSM_SUIM_SkillUI_Lisa:CheckSkillCanBeUsed(needCost)
  if needCost then
    local skillCanBeUsed = self.SkillCanBeUsed
    if skillCanBeUsed then
      self.SkillCanBeUsed = false
    end
    return skillCanBeUsed
  end
  return self.SkillCanBeUsed
end

return s_CSM_SUIM_SkillUI_Lisa
