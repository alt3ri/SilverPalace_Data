local s_CSM_SUIM_SkillUI_Munin = _SP.MakeClass("Module/CommonSubModule/SubModule_SkillUIMgr/SkillUI_Base/s_CSM_SUIM_SkillUI_Base")
local WeaponIdInfo = {
  UltSkill = {WeaponIndex = 1, DepotID = 99},
  EnergyBar = {WeaponIndex = 4, DepotID = 102},
  StrongBullet = {WeaponIndex = 4, DepotID = 101}
}

function s_CSM_SUIM_SkillUI_Munin:OnInitialize()
  self.Super.Super:OnInitialize()
  self.VMValueTab = {}
  self.EnergyInfo = {}
  self.CurEnergyPercent = 0
  self.WidgetList = self:GetTableReader():GetWidgetList(self.SubSystemName)
end

function s_CSM_SUIM_SkillUI_Munin:OnUnInitialize()
  self.VMValueTab = {}
  self.EnergyInfo = {}
  self.Super.Super:OnUnInitialize()
end

function s_CSM_SUIM_SkillUI_Munin:UpdateEnergyInfoByTick(CharacterInfo, TickDeltaTime)
  local bHasAmmoEnergy, EnergyAmmoCur, EnergyAmmoMax = CharacterInfo:GetWeaponAmmoInfo_CPP(WeaponIdInfo.EnergyBar.DepotID, WeaponIdInfo.EnergyBar.WeaponIndex)
  if bHasAmmoEnergy then
    self.EnergyInfo[1] = EnergyAmmoCur
    self.EnergyInfo[2] = EnergyAmmoMax
  else
    return
  end
  bHasAmmoEnergy, EnergyAmmoCur, EnergyAmmoMax = CharacterInfo:GetWeaponDepotAllBulletEnergy(nil, nil, WeaponIdInfo.StrongBullet.DepotID, WeaponIdInfo.StrongBullet.WeaponIndex)
  if bHasAmmoEnergy then
    self.EnergyInfo[3] = math.floor(EnergyAmmoCur)
    self.EnergyInfo[4] = math.floor(EnergyAmmoMax)
    if EnergyAmmoMax and EnergyAmmoMax > 0 then
      self.CurEnergyPercent = (EnergyAmmoCur or 0) / EnergyAmmoMax
    end
  else
    return
  end
  local c_UMG_EnergyBar = self.ParentSubModule:GetViewModel():GetWidgetLuaObject(self.UMG_NameType.EnergyPercentUI)
  if c_UMG_EnergyBar then
    c_UMG_EnergyBar:UpdateEnergyInfoByTick(self.EnergyInfo, TickDeltaTime)
  end
  local hasWeapon, WeaponIndex = CharacterInfo:GetCurrentWeaponIndex()
  self.BannedCrosshair = not hasWeapon or 1 ~= WeaponIndex
end

function s_CSM_SUIM_SkillUI_Munin:CheckShowStrengthen(bShowCrosshair)
  local c_UMG_EnergyBar = self.ParentSubModule:GetViewModel():GetWidgetLuaObject(self.UMG_NameType.EnergyPercentUI)
  if c_UMG_EnergyBar then
    c_UMG_EnergyBar:CheckShowStrengthen(bShowCrosshair)
  end
end

function s_CSM_SUIM_SkillUI_Munin:CheckSkillCanBeUsed()
  if self.CurEnergyPercent and self.CurEnergyPercent >= 0.99 then
    return true
  end
  local c_UMG_EnergyBar = self.ParentSubModule:GetViewModel():GetWidgetLuaObject(self.UMG_NameType.EnergyPercentUI)
  if not c_UMG_EnergyBar then
    return true
  end
  if not c_UMG_EnergyBar.CanDoSkill then
    return true
  end
  return c_UMG_EnergyBar:CanDoSkill()
end

function s_CSM_SUIM_SkillUI_Munin:ShowCrosshair(bHas, bSame)
  if self.BannedCrosshair then
    return
  end
  if not self.UMG_NameType.CrosshairUI then
    return
  end
  local c_UMG_Crosshair = self.ParentSubModule:GetViewModel():GetWidgetLuaObject(self.UMG_NameType.CrosshairUI)
  if c_UMG_Crosshair then
    c_UMG_Crosshair:ShowCrosshair(bHas, bSame)
  end
end

function s_CSM_SUIM_SkillUI_Munin:UpdateCrosshairInfoByTick(CharacterInfo)
  if self.BannedCrosshair then
    return
  end
  if not self.UMG_NameType.CrosshairUI then
    return
  end
  local c_UMG_Crosshair = self.ParentSubModule:GetViewModel():GetWidgetLuaObject(self.UMG_NameType.CrosshairUI)
  if c_UMG_Crosshair then
    c_UMG_Crosshair:UpdateCrosshairInfoByTick(CharacterInfo)
  end
end

return s_CSM_SUIM_SkillUI_Munin
