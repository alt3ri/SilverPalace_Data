local s_CSM_SUIM_SkillUI_Cordelia = _SP.MakeClass("Module/CommonSubModule/SubModule_SkillUIMgr/SkillUI_Base/s_CSM_SUIM_SkillUI_Base")
local WeaponIdInfo = {
  EnergyBar = {WeaponIndex = 0, DepotID = 100}
}

function s_CSM_SUIM_SkillUI_Cordelia:OnInitialize()
  self.Super.Super:OnInitialize()
  self.WidgetList = self:GetTableReader():GetWidgetList(self.SubSystemName)
end

function s_CSM_SUIM_SkillUI_Cordelia:OnUnInitialize()
  self.Super.Super:OnUnInitialize()
end

function s_CSM_SUIM_SkillUI_Cordelia:UpdateEnergyInfoByTick(CharacterInfo, TickDeltaTime)
  local UpdateUIInfoParamTab = {}
  local bHasAmmoEnergy, EnergyAmmoCur, EnergyAmmoMax = CharacterInfo:GetWeaponDepotAllBulletEnergy(nil, nil, WeaponIdInfo.EnergyBar.DepotID, WeaponIdInfo.EnergyBar.WeaponIndex)
  if bHasAmmoEnergy then
    UpdateUIInfoParamTab[1] = EnergyAmmoCur
    UpdateUIInfoParamTab[2] = EnergyAmmoMax
  else
    _SP.Logger.LogWarn(string.format("s_CSM_SUIM_SkillUI_Cordelia:UpdateEnergyInfoByTick GetWeaponDepotAllBulletEnergy failed EnergyBar"))
    return
  end
  local c_UMG_Energy = self.ParentSubModule:GetViewModel():GetWidgetLuaObject(self.UMG_NameType.EnergyPercentUI)
  if not c_UMG_Energy then
    return
  end
  c_UMG_Energy:UpdateEnergyInfoByTick(UpdateUIInfoParamTab, TickDeltaTime)
  local canUse = CharacterInfo:IsCurrentCharacterSpecialTagEnabled(101102)
  local bRotating = CharacterInfo:IsCurrentCharacterSpecialTagEnabled(10112011)
  c_UMG_Energy:UpdateChopperCanUseState(canUse)
  c_UMG_Energy:UpdateChopperState(bRotating)
  c_UMG_Energy:UpdateChopperRotate(bRotating, TickDeltaTime)
end

return s_CSM_SUIM_SkillUI_Cordelia
