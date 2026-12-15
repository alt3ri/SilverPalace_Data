local s_CSM_SUIM_SkillUI_Tinsley = _SP.MakeClass("Module/CommonSubModule/SubModule_SkillUIMgr/SkillUI_Base/s_CSM_SUIM_SkillUI_Base")
local SkillID = {
  15094001,
  15094011,
  15094021,
  15094031
}

function s_CSM_SUIM_SkillUI_Tinsley:OnInitialize()
  self.Super.Super:OnInitialize()
  self.WidgetList = self:GetTableReader():GetWidgetList(self.SubSystemName)
  self.IsCanUseSkill = false
end

function s_CSM_SUIM_SkillUI_Tinsley:OnUnInitialize()
  self.Super.Super:OnUnInitialize()
end

function s_CSM_SUIM_SkillUI_Tinsley:UpdateEnergyInfoByTick(CharacterInfo, TickDeltaTime)
  local bRet, WeaponInfo = CharacterInfo:GetTinsleyCustomAmmoSlots_CPP()
  if bRet then
    self.IsCanUseSkill = WeaponInfo[1] ~= UE.ESPTinsleyAmmoType.None or WeaponInfo[4] ~= UE.ESPTinsleyAmmoType.None
    if self:TryGetEnergyWidgetLuaObject() then
      self.UMG_Energy:UpdateEnergyInfoByTick(WeaponInfo, TickDeltaTime)
    end
    if self:TryGetSkillCuesWidgetLuaObject() then
      self.UMG_SkillCues:SetShowExtraEffect(self:IsPlayerCastingSkill(CharacterInfo), WeaponInfo, CharacterInfo)
      self.UMG_SkillCues:UpdateEnergyInfoByTick(WeaponInfo, CharacterInfo, TickDeltaTime)
    end
  end
end

function s_CSM_SUIM_SkillUI_Tinsley:IsPlayerCastingSkill(CharacterInfo)
  if not CharacterInfo then
    return false
  end
  return CharacterInfo:IsTinsleySpecialCrosshairTagActive_CPP()
end

function s_CSM_SUIM_SkillUI_Tinsley:TryGetEnergyWidgetLuaObject()
  self.UMG_Energy = self.ParentSubModule:GetViewModel():GetWidgetLuaObject(self.UMG_NameType.EnergyPercentUI)
  return self.UMG_Energy
end

function s_CSM_SUIM_SkillUI_Tinsley:TryGetSkillCuesWidgetLuaObject()
  self.UMG_SkillCues = self.ParentSubModule:GetViewModel():GetWidgetLuaObject(self.UMG_NameType.ExtraEffectUI)
  return self.UMG_SkillCues
end

function s_CSM_SUIM_SkillUI_Tinsley:CheckSkillCanBeUsed()
  return self.IsCanUseSkill
end

return s_CSM_SUIM_SkillUI_Tinsley
