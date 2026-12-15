local SM_Common_SkillsUIFirtho = _SP.MakeClass("Module/CommonSubModule/SubModule_CharactorSkillsUI/SM_SkillsUIBase/SM_Common_SkillsUIBase")
SM_Common_SkillsUIFirtho.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_CharactorSkillsUI/SM_SkillsUIFirtho/SMC_Common_SkillsUIFirtho"):New()
local WeaponIdInfo = {
  EnergyBar = {WeaponIndex = 0, DepotID = 101},
  UltSkill = {WeaponIndex = 0, DepotID = 99}
}

function SM_Common_SkillsUIFirtho:OnInitialize(MainModuleConfig)
  self.Super.Super:OnInitialize(MainModuleConfig)
  self.UMG_NameType = {
    EnergyPercentUI = "UMG_SkillPFirtho"
  }
  self.EnergyInfo = {}
end

function SM_Common_SkillsUIFirtho:OnUnInitialize()
  self.EnergyInfo = {}
  self.Super.Super:OnUnInitialize()
end

function SM_Common_SkillsUIFirtho:UpdateEnergyInfoByTick(CharacterInfo)
  local bHasAmmoEnergy, EnergyAmmoCur, EnergyAmmoMax = CharacterInfo:GetWeaponDepotAllBulletEnergy_CPP(WeaponIdInfo.EnergyBar.DepotID, WeaponIdInfo.EnergyBar.WeaponIndex)
  if bHasAmmoEnergy then
    self.EnergyInfo[1] = EnergyAmmoCur
    self.EnergyInfo[2] = EnergyAmmoMax
  else
    return
  end
  local c_UMG_Energy = self:GetViewModel():GetWidgetLuaObject(self.UMG_NameType.EnergyPercentUI)
  if c_UMG_Energy then
    c_UMG_Energy:UpdateEnergyInfoByTick(self.EnergyInfo)
  end
end

return SM_Common_SkillsUIFirtho
