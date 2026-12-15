local s_CSM_SUIM_SkillUI_Skink = _SP.MakeClass("Module/CommonSubModule/SubModule_SkillUIMgr/SkillUI_Base/s_CSM_SUIM_SkillUI_Base")
local WeaponIdInfoData = {
  EnergyBar = {WeaponIndex = 0, DepotID = 1001}
}

function s_CSM_SUIM_SkillUI_Skink:OnInitialize()
  self.Super.Super:OnInitialize()
  self.WidgetList = self:GetTableReader():GetWidgetList(self.SubSystemName)
  self.IsCanUseSkill = false
end

function s_CSM_SUIM_SkillUI_Skink:OnUnInitialize()
  self.Super.Super:OnUnInitialize()
end

function s_CSM_SUIM_SkillUI_Skink:UpdateEnergyInfoByTick(CharacterInfo, TickDeltaTime)
  local bRet, WeaponIdInfo = self:GetWeaponIdInfo(CharacterInfo)
  if bRet then
    self.IsCanUseSkill = WeaponIdInfo.EnergyBar.Per > 0
    if self:TryGetEnergyWidgetLuaObject() then
      self.UMG_Energy:UpdateEnergyInfoByTick(WeaponIdInfo, TickDeltaTime)
    end
  end
end

function s_CSM_SUIM_SkillUI_Skink:GetWeaponIdInfo(CharacterInfo)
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

function s_CSM_SUIM_SkillUI_Skink:TryGetEnergyWidgetLuaObject()
  self.UMG_Energy = self.ParentSubModule:GetViewModel():GetWidgetLuaObject(self.UMG_NameType.EnergyPercentUI)
  return self.UMG_Energy
end

function s_CSM_SUIM_SkillUI_Skink:CheckSkillCanBeUsed()
  return self.IsCanUseSkill
end

return s_CSM_SUIM_SkillUI_Skink
