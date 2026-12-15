local SM_Common_SkillsUIArgos = _SP.MakeClass("Module/CommonSubModule/SubModule_CharactorSkillsUI/SM_SkillsUIBase/SM_Common_SkillsUIBase")
SM_Common_SkillsUIArgos.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_CharactorSkillsUI/SM_SkillsUIArgos/SMC_Common_SkillsUIArgos"):New()
local WeaponIdInfo = {
  EnergyBar = {WeaponIndex = 0, DepotID = 10072001}
}

function SM_Common_SkillsUIArgos:OnInitialize(MainModuleConfig)
  self.Super.Super:OnInitialize(MainModuleConfig)
  self.UMG_NameType = {
    EnergyPercentUI = "UMG_SkillPArgos",
    CrosshairUI = "UMG_CrosshairArgos"
  }
  self.EnergyInfo = {}
end

function SM_Common_SkillsUIArgos:OnUnInitialize()
  self.EnergyInfo = {}
  self.Super.Super:OnUnInitialize()
end

function SM_Common_SkillsUIArgos:UpdateEnergyInfoByTick(CharacterInfo)
  local bHasAmmoEnergy, EnergyAmmoCur, EnergyAmmoMax = CharacterInfo:GetWeaponDepotAllBulletEnergy_CPP(WeaponIdInfo.EnergyBar.DepotID, WeaponIdInfo.EnergyBar.WeaponIndex)
  if bHasAmmoEnergy then
    self.EnergyInfo[1] = EnergyAmmoCur
    self.EnergyInfo[2] = EnergyAmmoMax
  else
    _SP.Logger.LogWarn(string.format("lt_StatusBar_SubModule_Base:UpdateEnergyInfoByTick GetWeaponDepotAllBulletEnergy failed"))
  end
  local c_UMG_EnergyBar = self:GetViewModel():GetWidgetLuaObject(self.UMG_NameType.EnergyPercentUI)
  if c_UMG_EnergyBar then
    c_UMG_EnergyBar:UpdateEnergyInfoByTick(self.EnergyInfo)
    local c_UMG_EnergyBar = self:GetViewModel():GetWidgetLuaObject(self.UMG_NameType.CrosshairUI)
    if CharacterInfo:IsArgosStrafeReachSecondStage_CPP() and c_UMG_EnergyBar then
      c_UMG_EnergyBar:SetCrosshairByStrafeStage(true)
    end
  end
end

return SM_Common_SkillsUIArgos
