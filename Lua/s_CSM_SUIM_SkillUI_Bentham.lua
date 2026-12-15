local s_CSM_SUIM_SkillUI_Bentham = _SP.MakeClass("Module/CommonSubModule/SubModule_SkillUIMgr/SkillUI_Base/s_CSM_SUIM_SkillUI_Base")
local WeaponIdInfo = {
  EnergyBar = {WeaponIndex = 0, DepotID = 10084001},
  PointSkill = {WeaponIndex = 0, DepotID = 10082001}
}
local SkillID = {Skill1 = 10084001, Skill2 = 10084002}

function s_CSM_SUIM_SkillUI_Bentham:OnInitialize()
  self.Super.Super:OnInitialize()
  self.VMValueTab = {}
  self.EnergyInfo = {}
  self.bCanDoSkill = false
  self.WidgetList = self:GetTableReader():GetWidgetList(self.SubSystemName)
end

function s_CSM_SUIM_SkillUI_Bentham:OnUnInitialize()
  self.VMValueTab = {}
  self.EnergyInfo = {}
  self.Super.Super:OnUnInitialize()
end

function s_CSM_SUIM_SkillUI_Bentham:UpdateEnergyInfoByTick(CharacterInfo, TickDeltaTime)
  local bHasAmmoEnergy, EnergyAmmoCur, EnergyAmmoMax = CharacterInfo:GetWeaponDepotAllBulletEnergy_CPP(WeaponIdInfo.EnergyBar.DepotID, WeaponIdInfo.EnergyBar.WeaponIndex)
  if bHasAmmoEnergy then
    self.EnergyInfo[1] = EnergyAmmoCur
    self.EnergyInfo[2] = EnergyAmmoMax
    if not self.bCanDoSkill then
      self.bCanDoSkill = (EnergyAmmoCur or 0) / (EnergyAmmoMax or 1) >= 0.5
    end
  else
    return
  end
  bHasAmmoEnergy, EnergyAmmoCur, EnergyAmmoMax = CharacterInfo:GetWeaponDepotAllBulletEnergy(nil, nil, WeaponIdInfo.PointSkill.DepotID, WeaponIdInfo.PointSkill.WeaponIndex)
  if bHasAmmoEnergy then
    self.EnergyInfo[3] = math.floor(EnergyAmmoCur)
    self.EnergyInfo[4] = math.floor(EnergyAmmoMax)
  else
    return
  end
  local c_UMG_EnergyBar = self.ParentSubModule:GetViewModel():GetWidgetLuaObject(self.UMG_NameType.EnergyPercentUI)
  if c_UMG_EnergyBar then
    local bInSkill1 = CharacterInfo:IsPlayerCastingSkill(SkillID.Skill1, false)
    local bInSkill2 = CharacterInfo:IsPlayerCastingSkill(SkillID.Skill2, false)
    c_UMG_EnergyBar:UpdateEnergyInfoByTick(self.EnergyInfo, TickDeltaTime, bInSkill1, bInSkill2)
  end
end

function s_CSM_SUIM_SkillUI_Bentham:CheckSkillCanBeUsed(bCost)
  if self.bCanDoSkill then
    if bCost then
      self.bCanDoSkill = false
    end
    return true
  end
  return false
end

return s_CSM_SUIM_SkillUI_Bentham
