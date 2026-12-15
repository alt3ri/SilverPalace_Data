local SM_Common_SkillsUIGrimm = _SP.MakeClass("Module/CommonSubModule/SubModule_CharactorSkillsUI/SM_SkillsUIBase/SM_Common_SkillsUIBase")
SM_Common_SkillsUIGrimm.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_CharactorSkillsUI/SM_SkillsUIGrimm/SMC_Common_SkillsUIGrimm"):New()
local WeaponIdInfo = {
  EnergyBar = {WeaponIndex = 0, DepotID = 10054001}
}

function SM_Common_SkillsUIGrimm:OnInitialize(MainModuleConfig)
  self.Super.Super:OnInitialize(MainModuleConfig)
  self.UMG_NameType = {
    EnergyPercentUI = "UMG_SkillPGrimm",
    CrosshairUI = "UMG_CrosshairGrimm"
  }
end

function SM_Common_SkillsUIGrimm:OnUnInitialize()
  self.Super.Super:OnUnInitialize()
end

function SM_Common_SkillsUIGrimm:SetCrosshairTranslation(Param1)
end

function SM_Common_SkillsUIGrimm:UpdateEnergyInfoByTick(CharacterInfo)
  local UpdateUIInfoParamTab = {}
  local bHasAmmoEnergy, EnergyAmmoCur, EnergyAmmoMax = CharacterInfo:GetWeaponDepotAllBulletEnergy(nil, nil, WeaponIdInfo.EnergyBar.DepotID, WeaponIdInfo.EnergyBar.WeaponIndex)
  if bHasAmmoEnergy then
    UpdateUIInfoParamTab[1] = EnergyAmmoCur
    UpdateUIInfoParamTab[2] = EnergyAmmoMax
  else
    return
  end
  local c_UMG_Energy = self:GetViewModel():GetWidgetLuaObject(self.UMG_NameType.EnergyPercentUI)
  if c_UMG_Energy then
    c_UMG_Energy:UpdateEnergyInfoByTick(UpdateUIInfoParamTab)
  end
end

return SM_Common_SkillsUIGrimm
