local s_CSM_SUIM_SkillUI_Argos = _SP.MakeClass("Module/CommonSubModule/SubModule_SkillUIMgr/SkillUI_Base/s_CSM_SUIM_SkillUI_Base")
local WeaponIdInfo = {
  EnergyBar = {
    WeaponIndex = 0,
    DepotID = 10072001,
    SkillID = 10074002
  }
}

function s_CSM_SUIM_SkillUI_Argos:OnInitialize()
  self.Super.Super:OnInitialize()
  self.VMValueTab = {}
  self.EnergyInfo = {}
  self.WidgetList = self:GetTableReader():GetWidgetList(self.SubSystemName)
  self.SkillCanBeUsed = false
  self.MinSkillThreshold = nil
end

function s_CSM_SUIM_SkillUI_Argos:OnUnInitialize()
  self.VMValueTab = {}
  self.EnergyInfo = {}
  self.Super.Super:OnUnInitialize()
end

function s_CSM_SUIM_SkillUI_Argos:UpdateEnergyInfoByTick(CharacterInfo, TickDeltaTime)
  local bHasAmmoEnergy, EnergyAmmoCur, EnergyAmmoMax = CharacterInfo:GetWeaponDepotAllBulletEnergy_CPP(WeaponIdInfo.EnergyBar.DepotID, WeaponIdInfo.EnergyBar.WeaponIndex)
  if bHasAmmoEnergy then
    self.EnergyInfo[1] = EnergyAmmoCur
    self.EnergyInfo[2] = EnergyAmmoMax
    self.SkillCanBeUsed = EnergyAmmoCur / EnergyAmmoMax >= 1
  else
    return
  end
  local bIsTransformation, TransformationTime = CharacterInfo:GetArgosTransformationRemainingDuration()
  self.EnergyInfo[3] = bIsTransformation and TransformationTime or 0
  self:TryGetSkillThresholdOnce(CharacterInfo, self.EnergyInfo[2])
  local c_UMG_EnergyBar = self.ParentSubModule:GetViewModel():GetWidgetLuaObject(self.UMG_NameType.EnergyPercentUI)
  if c_UMG_EnergyBar then
    c_UMG_EnergyBar:UpdateEnergyInfoByTick(self.EnergyInfo, TickDeltaTime)
  end
  local c_UMG_Crosshair = self.ParentSubModule:GetViewModel():GetWidgetLuaObject(self.UMG_NameType.CrosshairUI)
  if CharacterInfo:IsArgosStrafeReachSecondStage_CPP() and c_UMG_Crosshair then
    c_UMG_Crosshair:SetCrosshairByStrafeStage(true)
  end
end

function s_CSM_SUIM_SkillUI_Argos:TryGetSkillThresholdOnce(CharacterInfo, EnergyAmmoMax)
  if self.FindMinSkillThresholdEnd and self.MinSkillThresholdEnd then
    return
  end
  local MinSkillThreshold = self.MinSkillThreshold or 0.1666666
  if not self.FindMinSkillThresholdEnd then
    local bRet, SkillThreshold, MinSkillValue = CharacterInfo:GetSkillMinimumDepotMagazineCount(math.tointeger(WeaponIdInfo.EnergyBar.SkillID))
    if bRet then
      if SkillThreshold and SkillThreshold > 0 then
        MinSkillThreshold = SkillThreshold
      elseif MinSkillValue and MinSkillValue > 0 then
        if not EnergyAmmoMax then
          return
        end
        MinSkillThreshold = MinSkillValue / EnergyAmmoMax
      end
      if MinSkillThreshold and self.MinSkillThreshold ~= MinSkillThreshold then
        self.MinSkillThreshold = MinSkillThreshold
      end
      self.FindMinSkillThresholdEnd = true
    end
  end
  local c_UMG_EnergyBar = self.ParentSubModule:GetViewModel():GetWidgetLuaObject(self.UMG_NameType.EnergyPercentUI)
  if c_UMG_EnergyBar and self.MinSkillThreshold then
    c_UMG_EnergyBar:SetSkillThreshold(self.MinSkillThreshold)
    self.MinSkillThresholdEnd = true
  end
end

function s_CSM_SUIM_SkillUI_Argos:GetWeaponIdInfo()
  return _SP.SPUtil.clone(WeaponIdInfo)
end

function s_CSM_SUIM_SkillUI_Argos:CheckSkillCanBeUsed()
  return self.SkillCanBeUsed
end

return s_CSM_SUIM_SkillUI_Argos
