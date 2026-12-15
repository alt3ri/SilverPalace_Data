local s_CSM_SUIM_SkillUI_Ashley = _SP.MakeClass("Module/CommonSubModule/SubModule_SkillUIMgr/SkillUI_Base/s_CSM_SUIM_SkillUI_Base")
local WeaponIdInfo = {
  NormalSkill = {WeaponIndex = 0, DepotID = 15014101},
  FlareSkill = {WeaponIndex = 0, DepotID = 15014201},
  ChargeSkill = {WeaponIndex = 0, DepotID = 15014102},
  UltSkill = {WeaponIndex = 0, DepotID = 99},
  FlareTime = {WeaponIndex = 2, DepotID = 3001}
}
local BulletSpecialTag = {Load = 94101, Shoot = 94102}

function s_CSM_SUIM_SkillUI_Ashley:OnInitialize()
  self.Super.Super:OnInitialize()
  self.VMValueTab = {}
  self.EnergyInfo = {}
  self.WidgetList = self:GetTableReader():GetWidgetList(self.SubSystemName)
  self.bInCombo = false
  self.SkillCanBeUsed = false
  self.AutoCostDelay = 0
end

function s_CSM_SUIM_SkillUI_Ashley:OnUnInitialize()
  self.VMValueTab = {}
  self.EnergyInfo = {}
  self.Super.Super:OnUnInitialize()
end

function s_CSM_SUIM_SkillUI_Ashley:UpdateEnergyInfoByTick(CharacterInfo, TickDeltaTime)
  local UpdateUIInfoParamTab = {}
  local EnergyDepotId, EnergyWeaponIndex = 0, 0
  local hasWeapon, WeaponIndex = CharacterInfo:GetCurrentWeaponIndex()
  if not hasWeapon then
    return
  end
  if 0 == WeaponIndex then
    EnergyDepotId = WeaponIdInfo.NormalSkill.DepotID
    EnergyWeaponIndex = WeaponIdInfo.NormalSkill.WeaponIndex
  else
    EnergyDepotId = WeaponIdInfo.FlareSkill.DepotID
    EnergyWeaponIndex = WeaponIdInfo.FlareSkill.WeaponIndex
  end
  if self.WeaponIndex ~= WeaponIndex then
    self.WeaponIndex = WeaponIndex
    local UISkillButton = self:GetOtherSubModule("UISkillButton")
    if UISkillButton then
      UISkillButton:UpdateSkillIcon()
    end
  end
  local c_UMG_Energy = self.ParentSubModule:GetViewModel():GetWidgetLuaObject(self.UMG_NameType.EnergyPercentUI)
  if not c_UMG_Energy then
    return
  end
  local bInSkillState = CharacterInfo:IsCurrentCharacterSpecialTagEnabled(94103)
  local bInCombo = CharacterInfo:IsCurrentCharacterSpecialTagEnabled(94104)
  if not self.bInCombo or self.AutoCostDelay > 0.1 then
    self.bInCombo = bInCombo
    self.AutoCostDelay = 0
  elseif self.bInCombo ~= bInCombo then
    self.AutoCostDelay = self.AutoCostDelay + (TickDeltaTime or 0)
  end
  local bHasAmmoEnergy, EnergyAmmoCur, EnergyAmmoMax = CharacterInfo:GetWeaponDepotAllBulletEnergy(nil, nil, EnergyDepotId, EnergyWeaponIndex)
  if bHasAmmoEnergy then
    UpdateUIInfoParamTab[1] = WeaponIndex
    UpdateUIInfoParamTab[2] = EnergyAmmoCur
    UpdateUIInfoParamTab[3] = EnergyAmmoMax
    if 0 == WeaponIndex then
      self.SkillCanBeUsed = EnergyAmmoCur / EnergyAmmoMax > c_UMG_Energy.NodeValue or bInSkillState or self.bInCombo
    elseif 2 == WeaponIndex then
      self.SkillCanBeUsed = EnergyAmmoCur / EnergyAmmoMax >= 1
    end
  else
    return
  end
  EnergyDepotId = WeaponIdInfo.ChargeSkill.DepotID
  EnergyWeaponIndex = WeaponIdInfo.ChargeSkill.WeaponIndex
  bHasAmmoEnergy, EnergyAmmoCur, EnergyAmmoMax = CharacterInfo:GetWeaponDepotAllBulletEnergy(nil, nil, EnergyDepotId, EnergyWeaponIndex)
  if bHasAmmoEnergy then
    UpdateUIInfoParamTab[4] = EnergyAmmoCur
    UpdateUIInfoParamTab[5] = EnergyAmmoMax
  else
    return
  end
  UpdateUIInfoParamTab[6] = bInSkillState
  UpdateUIInfoParamTab[7] = self.SkillCanBeUsed
  c_UMG_Energy:UpdateEnergyInfoByTick(UpdateUIInfoParamTab, TickDeltaTime)
  local bBulletLoad = CharacterInfo:IsCurrentCharacterSpecialTagEnabled(BulletSpecialTag.Load)
  local bBulletShoot = CharacterInfo:IsCurrentCharacterSpecialTagEnabled(BulletSpecialTag.Shoot)
  c_UMG_Energy:UpdateBulletState(bBulletLoad, bBulletShoot)
  local c_UMG_LockMark = self.ParentSubModule:GetViewModel():GetWidgetLuaObject(self.UMG_NameType.LockMarkUI)
  if c_UMG_LockMark then
    c_UMG_LockMark:UpdateEnergyInfoByTick(bInSkillState, UpdateUIInfoParamTab)
  end
end

function s_CSM_SUIM_SkillUI_Ashley:CheckSkillCanBeUsed(needCost)
  if needCost then
    self.bInCombo = false
  end
  return self.SkillCanBeUsed
end

function s_CSM_SUIM_SkillUI_Ashley:OverrideUltSkillPer(CharacterInfo)
  if 2 == self.WeaponIndex then
    local bHasAmmoEnergy, EnergyAmmoCur, EnergyAmmoMax = CharacterInfo:GetWeaponDepotAllBulletEnergy(nil, nil, WeaponIdInfo.FlareTime.DepotID, WeaponIdInfo.FlareTime.WeaponIndex)
    if bHasAmmoEnergy then
      return EnergyAmmoMax, EnergyAmmoCur, false
    end
  else
    return CharacterInfo:GetUltimateAmmoDepot_CPP()
  end
  return 0, 0
end

function s_CSM_SUIM_SkillUI_Ashley:OverrideUltSkillCD(CharacterInfo)
  if 2 == self.WeaponIndex then
    return true, 0, 0
  else
    return CharacterInfo:GetWeaponDepotAllBulletEnergy_CPP(WeaponIdInfo.UltSkill.DepotID, WeaponIdInfo.UltSkill.WeaponIndex)
  end
end

return s_CSM_SUIM_SkillUI_Ashley
