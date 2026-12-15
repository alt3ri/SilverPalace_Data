local c_UMG_Alf_ExtraEffect_V2 = _SP.MakeClass("Module/CommonSubModule/SubModule_SkillUIMgr/SkillUI_Base/Controller/c_UMG_Base_StatusBar_V2")
local killIDs = {4482}
local POWER_BUFF_ID = 100401

function c_UMG_Alf_ExtraEffect_V2:OnInitialize()
  self.Super.Super:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    PB_Power_Percent = _SP.CommonDefine.WidgetLuaBindingType.float
  }
  self.BarMat = self.WidgetBP.Img_Bar_VX_1:GetDynamicMaterial()
  self.BarMat2 = self.WidgetBP.Img_Bar_VX_Lizi:GetDynamicMaterial()
  self.IsAimming = false
  self.IsShooting = false
  self.IsAimAtEnemy = false
  self.IsHit = false
  self.IsKillPlaying = false
  self.bPowerBarShowing = false
  self.AimmingTag = self.WidgetBP.AimmingTag or 10041001
  self.ShootingTag = self.WidgetBP.ShootingTag or 10041002
end

function c_UMG_Alf_ExtraEffect_V2:OnUnInitialize()
  self.Super.Super:OnUnInitialize()
end

function c_UMG_Alf_ExtraEffect_V2:OnShow()
  self.WidgetBP:StopAllAnimations()
  local OutAnim = self.WidgetBP.Anim_Out
  if OutAnim then
    local AnimTime = OutAnim:GetEndTime() - 0.01
    self.WidgetBP:PlayAnimation(OutAnim, AnimTime)
  end
  self:ResetPowerBar()
  self.IsAimming = false
  self.IsShooting = false
  self.IsAimAtEnemy = false
  self.IsHit = false
  self.IsKillPlaying = false
end

function c_UMG_Alf_ExtraEffect_V2:OnHidden()
end

function c_UMG_Alf_ExtraEffect_V2:ActiveExtraCrosshair(CharacterInfo)
  if not self.IsAimming then
    self.WidgetBP:StopAnimation(self.WidgetBP.Anim_Out)
    self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_In)
    self.IsAimming = true
    CharacterInfo:SetWeaponCrosshairOpenState(true)
  end
end

function c_UMG_Alf_ExtraEffect_V2:DeActiveExtraCrosshair(CharacterInfo)
  self.IsShooting = false
  self.IsHit = false
  self.IsKillPlaying = false
  if self.IsAimming then
    self.WidgetBP:StopAnimation(self.WidgetBP.Anim_In)
    self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Out)
    self.IsAimming = false
    CharacterInfo:SetWeaponCrosshairOpenState(false)
  end
end

function c_UMG_Alf_ExtraEffect_V2:UpdateExtraCrosshair(CharacterInfo)
  self:UpdatePowerBar(CharacterInfo)
  local bCrosshair = CharacterInfo:IsCurrentCharacterSpecialTagEnabled(self.AimmingTag)
  if bCrosshair then
    self:ActiveExtraCrosshair(CharacterInfo)
  else
    self:DeActiveExtraCrosshair(CharacterInfo)
    return
  end
  local bShooting = CharacterInfo:IsCurrentCharacterSpecialTagEnabled(self.ShootingTag)
  if bShooting and not self.IsShooting then
    self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Shoot)
    self.IsShooting = true
  elseif not bShooting and self.IsShooting then
    self.WidgetBP:StopAnimation(self.WidgetBP.Anim_Shoot)
    self.IsShooting = false
  end
  local bHas, KillAttackIDList = CharacterInfo:GetCurrentCharacterKillAttackIDList()
  local IsKill = bHas and self:CheckKillAttack(CharacterInfo, KillAttackIDList) or false
  local IsHit = CharacterInfo:IsCurrentWeaponHitEnemy_CPP()
  self:ShowCrosshairHit(IsHit, IsKill)
end

function c_UMG_Alf_ExtraEffect_V2:CheckKillAttack(CharacterInfo, KillAttackIDList)
  KillAttackIDList = _SP.TypeConversion.toLuaTArray(KillAttackIDList)
  for _, KillAttackID in ipairs(KillAttackIDList) do
    for _, KillID in ipairs(killIDs) do
      if KillAttackID == KillID then
        return true
      end
    end
  end
  return false
end

function c_UMG_Alf_ExtraEffect_V2:ShowCrosshairAimAtEnemy(IsAim)
  local Color = IsAim and self.WidgetBP.ImgColor[2] or self.WidgetBP.ImgColor[1]
  self.WidgetBP.Img_Line:SetColorAndOpacity(Color)
  self.WidgetBP.Img_Point:SetColorAndOpacity(Color)
  local ColorLight = IsAim and self.WidgetBP.ImgColorLight[2] or self.WidgetBP.ImgColorLight[1]
  self.WidgetBP.Img_Line_Light:SetColorAndOpacity(ColorLight)
end

function c_UMG_Alf_ExtraEffect_V2:ShowCrosshairHit(IsHit, IsKill)
  if IsKill then
    self:StopAnimation("Anim_Hit")
    self.IsKillPlaying = self:PlayAnimation("Anim_Kill") == true
  elseif IsHit and not self.IsHit and not self.IsKillPlaying then
    self:StopAnimation("Anim_Kill")
    self:PlayAnimation("Anim_Hit")
  end
  self.IsHit = IsHit
end

function c_UMG_Alf_ExtraEffect_V2:Anim_Kill_OnAnimationEnd()
  self.IsKillPlaying = false
end

function c_UMG_Alf_ExtraEffect_V2:UpdatePowerBar(CharacterInfo)
  local BuffData = self:GetPowerBuffData(CharacterInfo)
  if nil == BuffData then
    self.PowerBarMaxExpireTime = nil
    self:SetPowerBarShow(false)
    return
  end
  if self.IsAimming and self.WidgetBP:IsAnimationPlaying(self.WidgetBP.Anim_In) then
    return
  elseif not self.IsAimming then
    self:SetPowerBarShow(false)
    return
  end
  self:SetPowerBarShow(true)
  local RemainTime = BuffData.LifeExpireTime
  local Percent = 1
  if 0 == RemainTime then
    Percent = 0
  elseif RemainTime > 0 then
    if nil == self.PowerBarMaxExpireTime or RemainTime > self.PowerBarMaxExpireTime then
      self.PowerBarMaxExpireTime = RemainTime
    end
    Percent = math.min(1, RemainTime / self.PowerBarMaxExpireTime)
  end
  self:SetWidgetLuaBindingValue("PB_Power_Percent", Percent)
  local matPer = -1 + Percent
  if self.BarMat then
    self.BarMat:SetScalarParameterValue("Mask2_Offset_V", matPer)
  end
  if self.BarMat2 then
    self.BarMat2:SetScalarParameterValue("Mask2_Offset_V", matPer)
  end
end

function c_UMG_Alf_ExtraEffect_V2:GetPowerBuffData(CharacterInfo)
  local HasBuff, BuffArray = CharacterInfo:GetCharacterBuffList()
  if not HasBuff or not BuffArray then
    return nil
  end
  for Index = 1, BuffArray:Length() do
    local BuffData = BuffArray:Get(Index)
    if BuffData and BuffData.BuffID == POWER_BUFF_ID then
      return BuffData
    end
  end
  return nil
end

function c_UMG_Alf_ExtraEffect_V2:SetPowerBarShow(bShow)
  if self.bPowerBarShowing == bShow then
    return
  end
  self.bPowerBarShowing = bShow
  local InAnim, OutAnim = self.WidgetBP.Bar_In, self.WidgetBP.Bar_Out
  if bShow then
    self.WidgetBP:StopAnimation(OutAnim)
    self.WidgetBP:PlayAnimation(InAnim)
  else
    self.WidgetBP:StopAnimation(InAnim)
    self.WidgetBP:PlayAnimation(OutAnim)
  end
end

function c_UMG_Alf_ExtraEffect_V2:ResetPowerBar()
  self.bPowerBarShowing = false
  local OutAnim = self.WidgetBP.Bar_Out
  if OutAnim then
    self.WidgetBP:PlayAnimation(OutAnim, OutAnim:GetEndTime() - 0.01)
  end
end

return c_UMG_Alf_ExtraEffect_V2
