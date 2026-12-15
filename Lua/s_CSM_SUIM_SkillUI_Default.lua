local s_CSM_SUIM_SkillUI_Default = _SP.MakeClass("Module/CommonSubModule/SubModule_SkillUIMgr/SkillUI_Base/s_CSM_SUIM_SkillUI_Base")
local EnergyBarInfo = {
  [1006] = {WeaponIndex = 0, DepotID = 10062002},
  [1007] = {WeaponIndex = 0, DepotID = 10072001}
}

function s_CSM_SUIM_SkillUI_Default:OnSystemInitialize()
  self.Super.Super:OnInitialize()
  self.WidgetList = self:GetTableReader():GetWidgetList(self.SubSystemName)
end

function s_CSM_SUIM_SkillUI_Default:OnSystemUninitialize()
  self.Super.Super:OnUnInitialize()
end

function s_CSM_SUIM_SkillUI_Default:UpdateEnergyInfoByTick(CharacterInfo)
  local curRoleID = self:GetOtherSubModule("RoleManager"):GetSubModuleSystem("CharacterOperatorSystem"):GetCurRoleID()
  if not EnergyBarInfo[curRoleID] then
    return
  end
  local curCharacterID = curRoleID
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if PlayerDetailDataModule then
    local characterData = PlayerDetailDataModule:GetCharacterData(curRoleID)
    if characterData then
      curCharacterID = characterData.character_id
    end
  end
  if not EnergyBarInfo[curCharacterID] then
    return
  end
  local UpdateUIInfoParamTab = {}
  local bHasAmmoEnergy, EnergyAmmoCur, EnergyAmmoMax = CharacterInfo:GetWeaponDepotAllBulletEnergy(nil, nil, EnergyBarInfo[curCharacterID].DepotID, EnergyBarInfo[curCharacterID].WeaponIndex)
  if bHasAmmoEnergy then
    UpdateUIInfoParamTab[1] = EnergyAmmoCur
    UpdateUIInfoParamTab[2] = EnergyAmmoMax
  else
    return
  end
  local c_UMG_Energy = self.ParentSubModule:GetViewModel():GetWidgetLuaObject(self.UMG_NameType.EnergyPercentUI)
  if not c_UMG_Energy then
    return
  end
  c_UMG_Energy:UpdateEnergyInfoByTick(UpdateUIInfoParamTab)
end

return s_CSM_SUIM_SkillUI_Default
