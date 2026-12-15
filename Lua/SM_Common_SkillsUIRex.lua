local SM_Common_SkillsUIRex = _SP.MakeClass("Module/CommonSubModule/SubModule_CharactorSkillsUI/SM_SkillsUIBase/SM_Common_SkillsUIBase")
SM_Common_SkillsUIRex.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_CharactorSkillsUI/SM_SkillsUIRex/SMC_Common_SkillsUIRex"):New()
local WeaponIdInfo = {
  NormalBar = {WeaponIndex = 0, DepotID = 4001},
  SkillBar = {WeaponIndex = 0, DepotID = 4002}
}

function SM_Common_SkillsUIRex:OnInitialize(MainModuleConfig)
  self.Super.Super:OnInitialize(MainModuleConfig)
  self.UMG_NameType = {
    EnergyPercentUI = "UMG_SkillPRex"
  }
end

function SM_Common_SkillsUIRex:OnUnInitialize()
  self.Super.Super:OnUnInitialize()
end

function SM_Common_SkillsUIRex:UpdateEnergyInfoByTick(CharacterInfo, TickDeltaTime)
  local UpdateUIInfoParamTab = {}
  local bHasAmmoEnergy, EnergyAmmoCur, EnergyAmmoMax
  bHasAmmoEnergy, EnergyAmmoCur, EnergyAmmoMax = CharacterInfo:GetWeaponDepotAllBulletEnergy(nil, nil, WeaponIdInfo.NormalBar.DepotID, WeaponIdInfo.NormalBar.WeaponIndex)
  if bHasAmmoEnergy then
    UpdateUIInfoParamTab[1] = EnergyAmmoCur
    UpdateUIInfoParamTab[2] = EnergyAmmoMax
  else
    _SP.Logger.LogWarn(string.format("SM_Common_SkillsUIRex:UpdateEnergyInfoByTick GetWeaponDepotAllBulletEnergy failed NormalBar"))
    return
  end
  bHasAmmoEnergy, EnergyAmmoCur, EnergyAmmoMax = CharacterInfo:GetWeaponDepotAllBulletEnergy(nil, nil, WeaponIdInfo.SkillBar.DepotID, WeaponIdInfo.SkillBar.WeaponIndex)
  if bHasAmmoEnergy then
    UpdateUIInfoParamTab[3] = EnergyAmmoCur
    UpdateUIInfoParamTab[4] = EnergyAmmoMax
  else
    _SP.Logger.LogWarn(string.format("SM_Common_SkillsUIRex:UpdateEnergyInfoByTick GetWeaponDepotAllBulletEnergy failed SkillBar"))
    return
  end
  local c_UMG_Energy = self:GetViewModel():GetWidgetLuaObject(self.UMG_NameType.EnergyPercentUI)
  if c_UMG_Energy then
    c_UMG_Energy:UpdateEnergyInfoByTick(UpdateUIInfoParamTab, TickDeltaTime)
  end
end

return SM_Common_SkillsUIRex
