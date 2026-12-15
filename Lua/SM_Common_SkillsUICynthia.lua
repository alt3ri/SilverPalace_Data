local SM_Common_SkillsUICynthia = _SP.MakeClass("Module/CommonSubModule/SubModule_CharactorSkillsUI/SM_SkillsUIBase/SM_Common_SkillsUIBase")
SM_Common_SkillsUICynthia.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_CharactorSkillsUI/SM_SkillsUICynthia/SMC_Common_SkillsUICynthia"):New()
local WeaponIdInfo = {
  EnergyBar = {WeaponIndex = 0, DepotID = 101}
}

function SM_Common_SkillsUICynthia:OnInitialize(MainModuleConfig)
  self.Super.Super:OnInitialize(MainModuleConfig)
  self.UMG_NameType = {
    EnergyPercentUI = "UMG_SkillPCynthia",
    CrosshairUI = "UMG_CrosshairCynthia"
  }
end

function SM_Common_SkillsUICynthia:OnUnInitialize()
  self.Super.Super:OnUnInitialize()
end

function SM_Common_SkillsUICynthia:UpdateEnergyInfoByTick(CharacterInfo)
  local UpdateUIInfoParamTab = {}
  local bHasAmmoEnergy, EnergyAmmoCur, EnergyAmmoMax = CharacterInfo:GetWeaponDepotAllBulletEnergy(nil, nil, WeaponIdInfo.EnergyBar.DepotID, WeaponIdInfo.EnergyBar.WeaponIndex)
  if bHasAmmoEnergy then
    UpdateUIInfoParamTab[1] = EnergyAmmoCur
    UpdateUIInfoParamTab[2] = EnergyAmmoMax
    local ShowVX_RightKey = EnergyAmmoCur == EnergyAmmoMax
  else
    _SP.Logger.LogWarn(string.format("SM_Common_SkillsUILorin:UpdateEnergyInfoByTick GetWeaponDepotAllBulletEnergy failed"))
    return
  end
  local c_UMG_Energy = self:GetViewModel():GetWidgetLuaObject(self.UMG_NameType.EnergyPercentUI)
  if c_UMG_Energy then
    local bGet, CursorPosPer = CharacterInfo:GetCynthiaChargeDepotEnergyPercent()
    if bGet then
      c_UMG_Energy:UpdateEnergyCursorPos(CursorPosPer)
    end
    local bIsInUltimateState = CharacterInfo:IsCynthiaInUltimateState()
    c_UMG_Energy:UpdateEnergyInfoByTick(UpdateUIInfoParamTab, bIsInUltimateState)
    local IsSecondStage = CharacterInfo:IsCynthiaStrafeReachSecondStage()
    local c_UMG_Crosshair = self:GetViewModel():GetWidgetLuaObject(self.UMG_NameType.CrosshairUI)
    if not c_UMG_Crosshair then
      return
    end
    c_UMG_Crosshair:SetCrosshairByStrafeStage(IsSecondStage)
  end
end

return SM_Common_SkillsUICynthia
