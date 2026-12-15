local s_CSM_SUIM_SkillUI_Morgane = _SP.MakeClass("Module/CommonSubModule/SubModule_SkillUIMgr/SkillUI_Base/s_CSM_SUIM_SkillUI_Base")
local WeaponIdInfo = {
  EnergyBar = {WeaponIndex = 0, DepotID = 1}
}
local SkillID = {Skill1 = 15074001, Skill2 = 15074002}

function s_CSM_SUIM_SkillUI_Morgane:OnInitialize()
  self.Super.Super:OnInitialize()
  self.VMValueTab = {}
  self.EnergyInfo = {}
  self.WidgetList = self:GetTableReader():GetWidgetList(self.SubSystemName)
end

function s_CSM_SUIM_SkillUI_Morgane:OnUnInitialize()
  self.VMValueTab = {}
  self.EnergyInfo = {}
  self.Super.Super:OnUnInitialize()
end

function s_CSM_SUIM_SkillUI_Morgane:UpdateEnergyInfoByTick(CharacterInfo, TickDeltaTime)
  local UpdateUIInfoParamTab = {}
  local bHasAmmoEnergy, EnergyAmmoCur, EnergyAmmoMax = CharacterInfo:GetWeaponDepotAllBulletEnergy(nil, nil, WeaponIdInfo.EnergyBar.DepotID, WeaponIdInfo.EnergyBar.WeaponIndex)
  if bHasAmmoEnergy then
    UpdateUIInfoParamTab[1] = EnergyAmmoCur
    UpdateUIInfoParamTab[2] = EnergyAmmoMax
  else
    return
  end
  local c_UMG_Energy = self.ParentSubModule:GetViewModel():GetWidgetLuaObject(self.UMG_NameType.EnergyPercentUI)
  if c_UMG_Energy then
    local bGet, CursorPosPer = CharacterInfo:GetMorganeChargeDepotEnergyPercent()
    if bGet then
      c_UMG_Energy:UpdateEnergyCursorPos(CursorPosPer)
    end
    local bInSkill = CharacterInfo:IsPlayerCastingSkill(SkillID.Skill1, false) or CharacterInfo:IsPlayerCastingSkill(SkillID.Skill2, false)
    c_UMG_Energy:SetIsInSkill(bInSkill)
    c_UMG_Energy:UpdateEnergyInfoByTick(UpdateUIInfoParamTab, TickDeltaTime)
  end
end

function s_CSM_SUIM_SkillUI_Morgane:CheckSkillCanBeUsed()
  local c_UMG_EnergyBar = self.ParentSubModule:GetViewModel():GetWidgetLuaObject(self.UMG_NameType.EnergyPercentUI)
  if not c_UMG_EnergyBar then
    return true
  end
  if not c_UMG_EnergyBar.CanDoSkill then
    return true
  end
  return c_UMG_EnergyBar:CanDoSkill()
end

return s_CSM_SUIM_SkillUI_Morgane
