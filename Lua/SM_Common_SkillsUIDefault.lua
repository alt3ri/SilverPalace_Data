local SM_Common_SkillsUIDefault = _SP.MakeClass("Module/CommonSubModule/SubModule_CharactorSkillsUI/SM_SkillsUIBase/SM_Common_SkillsUIBase")
SM_Common_SkillsUIDefault.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_CharactorSkillsUI/SM_SkillsUIDefault/SMC_Common_SkillsUIDefault"):New()
local EnergyBarInfo = {
  [1006] = {WeaponIndex = 0, DepotID = 10062002},
  [1007] = {WeaponIndex = 0, DepotID = 10072001}
}

function SM_Common_SkillsUIDefault:OnInitialize(MainModuleConfig)
  self.Super.Super:OnInitialize(MainModuleConfig)
  self.UMG_NameType = {
    EnergyPercentUI = "UMG_SkillPDefault"
  }
end

function SM_Common_SkillsUIDefault:OnUnInitialize()
  self.Super.Super:OnUnInitialize()
end

function SM_Common_SkillsUIDefault:UpdateEnergyInfoByTick(CharacterInfo)
  local curRoleID = self:GetOtherSubModule("RoleManager"):GetSubModuleSystem("CharacterOperatorSystem"):GetCurRoleID()
  if not EnergyBarInfo[curRoleID] then
    return
  end
  local curCharacterID = curRoleID
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if nil ~= PlayerDetailDataModule then
    local characterData = PlayerDetailDataModule:GetCharacterData(curRoleID)
    if nil ~= characterData then
      curCharacterID = characterData.character_id
    end
  end
  local UpdateUIInfoParamTab = {}
  local bHasAmmoEnergy, EnergyAmmoCur, EnergyAmmoMax = CharacterInfo:GetWeaponDepotAllBulletEnergy(nil, nil, EnergyBarInfo[curCharacterID].DepotID, EnergyBarInfo[curCharacterID].WeaponIndex)
  if bHasAmmoEnergy then
    UpdateUIInfoParamTab[1] = EnergyAmmoCur
    UpdateUIInfoParamTab[2] = EnergyAmmoMax
    local ShowVX_RightKey = EnergyAmmoCur == EnergyAmmoMax
  else
    _SP.Logger.LogWarn(string.format("SM_Common_SkillsUIDefault:UpdateEnergyInfoByTick GetWeaponDepotAllBulletEnergy failed"))
    return
  end
  local c_UMG_Energy = self:GetViewModel():GetWidgetLuaObject(self.UMG_NameType.EnergyPercentUI)
  if not c_UMG_Energy then
    return
  end
  c_UMG_Energy:UpdateEnergyInfoByTick(UpdateUIInfoParamTab)
end

return SM_Common_SkillsUIDefault
