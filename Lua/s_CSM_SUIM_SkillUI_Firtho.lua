local s_CSM_SUIM_SkillUI_Firtho = _SP.MakeClass("Module/CommonSubModule/SubModule_SkillUIMgr/SkillUI_Base/s_CSM_SUIM_SkillUI_Base")
local WeaponIdInfo = {
  EnergyBar = {WeaponIndex = 0, DepotID = 101},
  UltSkill = {WeaponIndex = 0, DepotID = 99}
}
local SkillID = {ShortPress = 10032010, LongPress = 10032011}

function s_CSM_SUIM_SkillUI_Firtho:OnInitialize()
  self.Super.Super:OnInitialize()
  self.VMValueTab = {}
  self.EnergyInfo = {}
  self.CurEnergyPercent = 0
  self.WidgetList = self:GetTableReader():GetWidgetList(self.SubSystemName)
  self.AimmingTime = nil
  self.MinSkillThreshold = 0.55
end

function s_CSM_SUIM_SkillUI_Firtho:OnUnInitialize()
  self.VMValueTab = {}
  self.EnergyInfo = {}
  self.Super.Super:OnUnInitialize()
end

function s_CSM_SUIM_SkillUI_Firtho:UpdateEnergyInfoByTick(CharacterInfo, TickDeltaTime)
  if self.AimmingTime == nil then
    self.AimmingTime = CharacterInfo:GetFirthoFocusSkillDuration()
    if 0 == self.AimmingTime then
      self.AimmingTime = 3
      _SP.Logger.LogWarn("c_UMG_Grimm_Crosshair: self.AimmingTime is 0")
    end
  end
  local bHasAmmoEnergy, EnergyAmmoCur, EnergyAmmoMax = CharacterInfo:GetWeaponDepotAllBulletEnergy_CPP(WeaponIdInfo.EnergyBar.DepotID, WeaponIdInfo.EnergyBar.WeaponIndex)
  if not bHasAmmoEnergy then
    return
  end
  self.EnergyInfo[1] = EnergyAmmoCur
  self.EnergyInfo[2] = EnergyAmmoMax
  self.CurEnergyPercent = (EnergyAmmoCur or 0) / EnergyAmmoMax
  local c_UMG_Energy = self.ParentSubModule:GetViewModel():GetWidgetLuaObject(self.UMG_NameType.EnergyPercentUI)
  if c_UMG_Energy then
    local Percent = EnergyAmmoMax > 0 and EnergyAmmoCur / EnergyAmmoMax or 0
    c_UMG_Energy:UpdateAnimationPlay(Percent, CharacterInfo:IsPlayerCastingSkill(SkillID.LongPress, false), CharacterInfo:IsPlayerCastingSkill(SkillID.ShortPress, false), self.AimmingTime)
    c_UMG_Energy:UpdateEnergyInfoByTick(self.EnergyInfo, TickDeltaTime)
  end
  self:TryGetSkillThresholdOnce(CharacterInfo, EnergyAmmoMax)
end

function s_CSM_SUIM_SkillUI_Firtho:TryGetSkillThresholdOnce(CharacterInfo, EnergyAmmoMax)
  if self.FindMinSkillThresholdEnd and self.MinSkillThresholdEnd then
    return
  end
  local MinSkillThreshold = self.MinSkillThreshold or 0.55
  if not self.FindMinSkillThresholdEnd then
    local bRet, SkillThreshold, MinSkillValue = CharacterInfo:GetSkillMinimumDepotMagazineCount(math.tointeger(SkillID.ShortPress))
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

function s_CSM_SUIM_SkillUI_Firtho:CheckSkillCanBeUsed()
  return self.CurEnergyPercent >= self.MinSkillThreshold
end

return s_CSM_SUIM_SkillUI_Firtho
