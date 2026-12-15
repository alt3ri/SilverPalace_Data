local SM_Common_SkillsUIMunin = _SP.MakeClass("Module/CommonSubModule/SubModule_CharactorSkillsUI/SM_SkillsUIBase/SM_Common_SkillsUIBase")
SM_Common_SkillsUIMunin.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_CharactorSkillsUI/SM_SkillsUIMunin/SMC_Common_SkillsUIMunin"):New()
local WeaponIdInfo = {
  UltSkill = {WeaponIndex = 1, DepotID = 99},
  EnergyBar = {WeaponIndex = 4, DepotID = 102},
  StrongBullet = {WeaponIndex = 4, DepotID = 101}
}

function SM_Common_SkillsUIMunin:OnInitialize(MainModuleConfig)
  self.Super.Super:OnInitialize(MainModuleConfig)
  self.UMG_NameType = {
    SkillBtnUI = "UMG_SkillMunin",
    EnergyPercentUI = "UMG_SkillPMunin",
    CrosshairUI = "UMG_CrosshairMunin"
  }
  self.VMValueTab = {}
  self.EnergyInfo = {}
end

function SM_Common_SkillsUIMunin:OnUnInitialize()
  self.VMValueTab = {}
  self.EnergyInfo = {}
  self.Super.Super:OnUnInitialize()
end

function SM_Common_SkillsUIMunin:UpdateEnergyInfoByTick(CharacterInfo, TickDeltaTime)
  local bHasAmmoEnergy, EnergyAmmoCur, EnergyAmmoMax = CharacterInfo:GetWeaponAmmoInfo_CPP(WeaponIdInfo.EnergyBar.DepotID, WeaponIdInfo.EnergyBar.WeaponIndex)
  if bHasAmmoEnergy then
    self.EnergyInfo[1] = EnergyAmmoCur
    self.EnergyInfo[2] = EnergyAmmoMax
  else
    return
  end
  bHasAmmoEnergy, EnergyAmmoCur, EnergyAmmoMax = CharacterInfo:GetWeaponDepotAllBulletEnergy(nil, nil, WeaponIdInfo.StrongBullet.DepotID, WeaponIdInfo.StrongBullet.WeaponIndex)
  if bHasAmmoEnergy then
    self.EnergyInfo[3] = math.floor(EnergyAmmoCur)
    self.EnergyInfo[4] = math.floor(EnergyAmmoMax)
  else
    return
  end
  local c_UMG_EnergyBar = self:GetViewModel():GetWidgetLuaObject(self.UMG_NameType.EnergyPercentUI)
  if c_UMG_EnergyBar then
    c_UMG_EnergyBar:UpdateEnergyInfoByTick(self.EnergyInfo, TickDeltaTime)
  end
end

function SM_Common_SkillsUIMunin:CheckShowStrengthen(bShowCrosshair)
  local c_UMG_EnergyBar = self:GetViewModel():GetWidgetLuaObject(self.UMG_NameType.EnergyPercentUI)
  if c_UMG_EnergyBar then
    c_UMG_EnergyBar:CheckShowStrengthen(bShowCrosshair)
  end
end

return SM_Common_SkillsUIMunin
