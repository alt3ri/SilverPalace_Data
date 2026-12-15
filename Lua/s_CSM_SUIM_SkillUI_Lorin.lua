local s_CSM_SUIM_SkillUI_Lorin = _SP.MakeClass("Module/CommonSubModule/SubModule_SkillUIMgr/SkillUI_Base/s_CSM_SUIM_SkillUI_Base")
local WeaponIdInfoData = {
  EnergyBar = {WeaponIndex = 0, DepotID = 10062002},
  UltSkill = {WeaponIndex = 0, DepotID = 10062004}
}

function s_CSM_SUIM_SkillUI_Lorin:OnInitialize()
  self.Super.Super:OnInitialize()
  self.VMValueTab = {}
  self.EnergyInfo = {}
  self.WidgetList = self:GetTableReader():GetWidgetList(self.SubSystemName)
  self.SkillCanBeUsed = false
end

function s_CSM_SUIM_SkillUI_Lorin:OnUnInitialize()
  self.VMValueTab = {}
  self.EnergyInfo = {}
  self.Super.Super:OnUnInitialize()
end

function s_CSM_SUIM_SkillUI_Lorin:UpdateEnergyInfoByTick(CharacterInfo, TickDeltaTime)
  self.CharacterInfo = CharacterInfo
  local bRet, WeaponIdInfo = self:GetWeaponIdInfo(CharacterInfo)
  if bRet then
    self.SkillCanBeUsed = WeaponIdInfo.EnergyBar.Per >= 1 or WeaponIdInfo.UltSkill.Per >= 1
    self:TryGetWidgetLuaObject()
    if self.EnergyPercentUI then
      self.EnergyPercentUI:UpdateEnergyInfoByTick(WeaponIdInfo, TickDeltaTime)
    end
  end
end

function s_CSM_SUIM_SkillUI_Lorin:GetWeaponIdInfo(CharacterInfo)
  local WeaponIdInfo = {}
  for k, v in pairs(WeaponIdInfoData) do
    local bHasAmmoEnergy, EnergyAmmoCur, EnergyAmmoMax = CharacterInfo:GetWeaponDepotAllBulletEnergy_CPP(v.DepotID, v.WeaponIndex)
    if bHasAmmoEnergy and EnergyAmmoCur and EnergyAmmoMax and 0 ~= EnergyAmmoMax then
      WeaponIdInfo[k] = {
        Cur = EnergyAmmoCur,
        Max = EnergyAmmoMax,
        Per = EnergyAmmoCur / EnergyAmmoMax
      }
    else
      return false, {}
    end
  end
  return true, WeaponIdInfo
end

function s_CSM_SUIM_SkillUI_Lorin:TryGetWidgetLuaObject()
  self.EnergyPercentUI = self.ParentSubModule:GetViewModel():GetWidgetLuaObject(self.UMG_NameType.EnergyPercentUI)
  return self.EnergyPercentUI
end

function s_CSM_SUIM_SkillUI_Lorin:CheckSkillCanBeUsed(needCost)
  return self.SkillCanBeUsed or false
end

return s_CSM_SUIM_SkillUI_Lorin
