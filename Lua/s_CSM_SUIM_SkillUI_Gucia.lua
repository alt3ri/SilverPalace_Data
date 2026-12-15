local s_CSM_SUIM_SkillUI_Gucia = _SP.MakeClass("Module/CommonSubModule/SubModule_SkillUIMgr/SkillUI_Base/s_CSM_SUIM_SkillUI_Base")
local WeaponIdInfoData = {
  EnergyBar = {WeaponIndex = 0, DepotID = 1},
  ZanShinBarBlur = {WeaponIndex = 0, DepotID = 101},
  ZanShinBar = {WeaponIndex = 0, DepotID = 102}
}

function s_CSM_SUIM_SkillUI_Gucia:OnInitialize()
  self.Super.Super:OnInitialize()
  self.SkillCanBeUsed = false
  self.SkillCanBeUsedPrev = false
  self.VMValueTab = {}
  self.EnergyInfo = {}
  self.WidgetList = self:GetTableReader():GetWidgetList(self.SubSystemName)
end

function s_CSM_SUIM_SkillUI_Gucia:OnUnInitialize()
  self.VMValueTab = {}
  self.EnergyInfo = {}
  self.Super.Super:OnUnInitialize()
end

function s_CSM_SUIM_SkillUI_Gucia:UpdateEnergyInfoByTick(CharacterInfo, TickDeltaTime)
  local bRet, WeaponIdInfo = self:GetWeaponIdInfo(CharacterInfo)
  if bRet then
    self.SkillCanBeUsedPrev = self.SkillCanBeUsed
    self.SkillCanBeUsed = WeaponIdInfo.EnergyBar.Per >= 1 or WeaponIdInfo.ZanShinBarBlur.Per > 0
    if self:TryGetEnergyWidgetLuaObject() then
      self.UMG_Energy:UpdateEnergyInfoByTick(WeaponIdInfo, TickDeltaTime)
    end
  end
end

function s_CSM_SUIM_SkillUI_Gucia:TryGetEnergyWidgetLuaObject()
  self.UMG_Energy = self.ParentSubModule:GetViewModel():GetWidgetLuaObject(self.UMG_NameType.EnergyPercentUI)
  return self.UMG_Energy
end

function s_CSM_SUIM_SkillUI_Gucia:GetWeaponIdInfo(CharacterInfo)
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

function s_CSM_SUIM_SkillUI_Gucia:CheckSkillCanBeUsed()
  return self.SkillCanBeUsedPrev
end

return s_CSM_SUIM_SkillUI_Gucia
