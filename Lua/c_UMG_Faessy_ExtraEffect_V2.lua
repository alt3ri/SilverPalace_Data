local c_UMG_Faessy_ExtraEffect_V2 = _SP.MakeClass("Module/CommonSubModule/SubModule_SkillUIMgr/SkillUI_Base/Controller/c_UMG_Base_StatusBar_V2")

function c_UMG_Faessy_ExtraEffect_V2:OnInitialize()
  self.Super.Super:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {}
  self.IsAimming = false
  self.IsShooting = false
  self.AimmingTag = self.WidgetBP.AimmingTag or 1014002
  self.ShootingTag = self.WidgetBP.ShootingTag or 1014003
end

function c_UMG_Faessy_ExtraEffect_V2:OnUnInitialize()
  self.Super.Super:OnUnInitialize()
end

function c_UMG_Faessy_ExtraEffect_V2:OnShow()
  self.WidgetBP:StopAllAnimations()
  local AnimTime = self.WidgetBP.Aim_Out:GetEndTime() - 0.01
  self.WidgetBP:PlayAnimation(self.WidgetBP.Aim_Out, AnimTime)
  self.IsAimming = false
  self.IsShooting = false
end

function c_UMG_Faessy_ExtraEffect_V2:OnHidden()
end

function c_UMG_Faessy_ExtraEffect_V2:ActiveExtraCrosshair(CharacterInfo)
  if not self.IsAimming then
    self.WidgetBP:StopAllAnimations()
    self.WidgetBP:PlayAnimation(self.WidgetBP.Aim_In)
    self.IsAimming = true
    CharacterInfo:SetWeaponCrosshairOpenState(true)
  end
end

function c_UMG_Faessy_ExtraEffect_V2:DeActiveExtraCrosshair(CharacterInfo)
  self.IsShooting = false
  if self.IsAimming then
    self.WidgetBP:StopAllAnimations()
    self.WidgetBP:PlayAnimation(self.WidgetBP.Aim_Out)
    self.IsAimming = false
    CharacterInfo:SetWeaponCrosshairOpenState(false)
  end
end

function c_UMG_Faessy_ExtraEffect_V2:UpdateExtraCrosshair(CharacterInfo)
  local bCrosshair = CharacterInfo:IsCurrentCharacterSpecialTagEnabled(self.AimmingTag)
  if bCrosshair then
    self:ActiveExtraCrosshair(CharacterInfo)
  else
    self:DeActiveExtraCrosshair(CharacterInfo)
    return
  end
  local bShooting = CharacterInfo:IsCurrentCharacterSpecialTagEnabled(self.ShootingTag)
  self:UpdateCrosshairAnim(bShooting)
end

function c_UMG_Faessy_ExtraEffect_V2:UpdateCrosshairAnim(bPlay)
  if bPlay and not self.IsShooting then
    self.WidgetBP:PlayAnimation(self.WidgetBP.Shooting_once, 0, 0)
    self.IsShooting = true
  elseif not bPlay and self.IsShooting then
    self.WidgetBP:StopAnimation(self.WidgetBP.Shooting_once)
    self.IsShooting = false
  end
end

return c_UMG_Faessy_ExtraEffect_V2
