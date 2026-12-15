local s_CSM_SUIM_SkillUI_Grimm = _SP.MakeClass("Module/CommonSubModule/SubModule_SkillUIMgr/SkillUI_Base/s_CSM_SUIM_SkillUI_Base")
local WeaponIdInfoData = {
  EnergyBar = {WeaponIndex = 0, DepotID = 10054001},
  Skill = {WeaponIndex = 0, DepotID = 10054002}
}
local SkillID = {Precise = 1005400101, UnPrecise = 1005400102}

function s_CSM_SUIM_SkillUI_Grimm:OnInitialize()
  self.Super.Super:OnInitialize()
  self.VMValueTab = {}
  self.EnergyInfo = {}
  self.WidgetList = self:GetTableReader():GetWidgetList(self.SubSystemName)
  self.SkillCanBeUsed = false
  self.IsPlayExtraEffect = false
end

function s_CSM_SUIM_SkillUI_Grimm:OnUnInitialize()
  self.VMValueTab = {}
  self.EnergyInfo = {}
  self.Super.Super:OnUnInitialize()
end

function s_CSM_SUIM_SkillUI_Grimm:UpdateEnergyInfoByTick(CharacterInfo, TickDeltaTime)
  self:TryPlayerSkillHit(CharacterInfo)
  self:TryPlayExtraEffect(CharacterInfo)
  self:UpdateExtraEffect(TickDeltaTime)
  local bRet, WeaponIdInfo = self:GetWeaponIdInfo(CharacterInfo)
  if bRet then
    self.SkillCanBeUsed = WeaponIdInfo.EnergyBar.Per >= 0.5
    if self:TryGetEnergyWidgetLuaObject() then
      self.UMG_Energy:UpdateEnergyInfoByTick(WeaponIdInfo, TickDeltaTime)
    end
  end
end

function s_CSM_SUIM_SkillUI_Grimm:UpdateBackstageTick(InstID, CharacterInfo, TickDeltaTime)
  local bRet, WeaponIdInfo = self:GetWeaponIdInfo_Backstage(InstID, CharacterInfo)
  if bRet and self:TryGetSkillCuesWidgetLuaObject() then
    self.UMG_SkillCues:UpdateEnergyInfoByTick(WeaponIdInfo.Skill.Per)
  end
end

function s_CSM_SUIM_SkillUI_Grimm:GetWeaponIdInfo(CharacterInfo)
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

function s_CSM_SUIM_SkillUI_Grimm:GetWeaponIdInfo_Backstage(InstID, CharacterInfo)
  local WeaponIdInfo = {}
  local bHasAmmoEnergy, EnergyAmmoCur, EnergyAmmoMax = CharacterInfo:GetWeaponDepotAllEnergyByInstID_CPP(InstID, WeaponIdInfoData.Skill.WeaponIndex, WeaponIdInfoData.Skill.DepotID)
  if bHasAmmoEnergy and EnergyAmmoCur and EnergyAmmoMax and 0 ~= EnergyAmmoMax then
    WeaponIdInfo.Skill = {
      Cur = EnergyAmmoCur,
      Max = EnergyAmmoMax,
      Per = EnergyAmmoCur / EnergyAmmoMax
    }
  else
    return false, {}
  end
  return true, WeaponIdInfo
end

function s_CSM_SUIM_SkillUI_Grimm:TryPlayExtraEffect(CharacterInfo)
  local IsPlayExtraEffect = self:IsPlayerCastingSkill(CharacterInfo)
  if self.IsPlayExtraEffect == IsPlayExtraEffect then
    if IsPlayExtraEffect and CharacterInfo:ConsumeCurrentCharacterSkillEnd() then
      IsPlayExtraEffect = false
    end
    if self.IsPlayExtraEffect == IsPlayExtraEffect then
      return
    end
  end
  self.IsPlayExtraEffect = IsPlayExtraEffect
  self:TryGetExtraEffectWidgetLuaObject()
  if self.UMG_ExtraEffect then
    if IsPlayExtraEffect then
      local SkillTimes = {
        CharacterInfo:GetGrimmPreChargeTime() or 0,
        CharacterInfo:GetGrimmPreciseChargeTime() or 0,
        CharacterInfo:GetGrimmPostChargeTime() or 0
      }
      self.UMG_ExtraEffect:SetSkillShowTime(SkillTimes)
      self.UMG_ExtraEffect:PlayExtraEffect()
    else
      self.UMG_ExtraEffect:StopExtraEffect()
    end
  end
end

function s_CSM_SUIM_SkillUI_Grimm:TryPlayerSkillHit(CharacterInfo)
  if not CharacterInfo or not self.IsPlayExtraEffect then
    return
  end
  self:TryGetExtraEffectWidgetLuaObject()
  if not self.UMG_ExtraEffect then
    return
  end
  local IsPrecise = CharacterInfo:IsCurrentCharacterSpecialTagEnabled(SkillID.Precise)
  if IsPrecise then
    self.UMG_ExtraEffect:PlayerEndSkills(true)
    return
  end
  IsPrecise = CharacterInfo:IsCurrentCharacterSpecialTagEnabled(SkillID.UnPrecise)
  if IsPrecise then
    self.UMG_ExtraEffect:PlayerEndSkills(false)
  end
end

function s_CSM_SUIM_SkillUI_Grimm:UpdateExtraEffect(dt)
  self:TryGetExtraEffectWidgetLuaObject()
  if self.UMG_ExtraEffect then
    self.UMG_ExtraEffect:OnTick(dt)
  end
end

function s_CSM_SUIM_SkillUI_Grimm:OnSkillUIClosed()
  self.IsPlayExtraEffect = false
  if not self.ParentSubModule then
    return
  end
  self:TryGetExtraEffectWidgetLuaObject()
  if self.UMG_ExtraEffect then
    self.UMG_ExtraEffect:ResetExtraEffect()
  end
end

function s_CSM_SUIM_SkillUI_Grimm:IsPlayerCastingSkill(CharacterInfo)
  if not CharacterInfo then
    return false
  end
  return CharacterInfo:IsPlayerCastingSkill(10054001, false)
end

function s_CSM_SUIM_SkillUI_Grimm:TryGetEnergyWidgetLuaObject()
  self.UMG_Energy = self.ParentSubModule:GetViewModel():GetWidgetLuaObject(self.UMG_NameType.EnergyPercentUI)
  return self.UMG_Energy
end

function s_CSM_SUIM_SkillUI_Grimm:TryGetExtraEffectWidgetLuaObject()
  self.UMG_ExtraEffect = self.ParentSubModule:GetViewModel():GetWidgetLuaObject(self.UMG_NameType.ExtraEffectUI)
  return self.UMG_ExtraEffect
end

function s_CSM_SUIM_SkillUI_Grimm:TryGetSkillCuesWidgetLuaObject()
  self.UMG_SkillCues = self.ParentSubModule:GetViewModel():GetWidgetLuaObject(self.UMG_NameType.SkillCues)
  return self.UMG_SkillCues
end

function s_CSM_SUIM_SkillUI_Grimm:CheckSkillCanBeUsed()
  self:TryGetEnergyWidgetLuaObject()
  if not self.UMG_Energy then
    return false
  end
  return self.UMG_Energy:IsCanUseSkill()
end

return s_CSM_SUIM_SkillUI_Grimm
