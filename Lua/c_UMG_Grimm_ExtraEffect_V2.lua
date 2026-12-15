local c_UMG_Grimm_ExtraEffect_V2 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local CorrectionAngle = -45

function c_UMG_Grimm_ExtraEffect_V2:OnInitialize()
  self.Material = self.WidgetBP.Image_ProcessBar_Circle:GetDynamicMaterial()
  self.SkillShowTime = {
    1,
    0.3,
    1
  }
  self.SkillShowTimeAll = 10
  self.InAnimLength = self.WidgetBP.LightningWarn_In:GetEndTime() or 0
  self:UpdateExtraEffectShow()
end

function c_UMG_Grimm_ExtraEffect_V2:OnUnInitialize()
  self:ResetExtraEffect()
end

function c_UMG_Grimm_ExtraEffect_V2:OnShow()
  self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
end

function c_UMG_Grimm_ExtraEffect_V2:OnHidden()
  self:ResetExtraEffect()
end

function c_UMG_Grimm_ExtraEffect_V2:SetSkillShowTime(SkillTime)
  if not SkillTime then
    return
  end
  self.SkillShowTime = SkillTime
  self:UpdateExtraEffectShow()
end

function c_UMG_Grimm_ExtraEffect_V2:UpdateExtraEffectShow()
  local AllTime = 0
  for _, v in pairs(self.SkillShowTime) do
    AllTime = AllTime + v
  end
  self.SkillShowTimeAll = AllTime or 10
  local ShowProgress = 1 - self.SkillShowTime[2] / self.SkillShowTimeAll
  if self.Material then
    self.Material:SetScalarParameterValue("Progress", ShowProgress)
    self.Material:SetScalarParameterValue("StartAngle", 90)
  end
  local Angle = (self.SkillShowTime[2] / 2 + self.SkillShowTime[1]) / self.SkillShowTimeAll * -180 - self.WidgetBP.BaseAngle
  local ShowAngle = self.WidgetBP.BaseAngle * -1 + CorrectionAngle
  self.WidgetBP.Overlay_ProcessBar_Circle:SetRenderTransformAngle(Angle)
  self.WidgetBP.CP_Pointer:SetRenderTransformAngle(ShowAngle)
end

function c_UMG_Grimm_ExtraEffect_V2:PlayExtraEffect()
  self.Stage = 1
  self.IsIn = false
  self.IsPlaying = true
  self.PlayTimer = 0
  self.StageTime = self.SkillShowTime[1]
  self.WidgetBP.CP_Pointer:SetRenderTransformAngle(self.WidgetBP.BaseAngle)
  self.WidgetBP:StopAllAnimations()
  self:PlayAnimationLastFrame(self.WidgetBP, "LightningWarn_Out")
  self.WidgetBP:PlayAnimation(self.WidgetBP.Reset)
  self.WidgetBP:PlayAnimation(self.WidgetBP.OuterFrame_In)
  self.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_Grimm_ExtraEffect_V2:OnTick(DeltaTime)
  if not self.IsPlaying or not DeltaTime then
    return
  end
  self.PlayTimer = self.PlayTimer + DeltaTime
  local ShowAngle = self.PlayTimer / self.SkillShowTimeAll * -180 - self.WidgetBP.BaseAngle + CorrectionAngle
  self.WidgetBP.CP_Pointer:SetRenderTransformAngle(ShowAngle)
  if 1 == self.Stage and self.PlayTimer + self.InAnimLength > self.StageTime and not self.IsIn then
    self.WidgetBP:StopAnimation(self.WidgetBP.LightningWarn_Out)
    self.WidgetBP:PlayAnimation(self.WidgetBP.LightningWarn_In)
    self.IsIn = true
  end
  if self.PlayTimer > self.StageTime then
    if 2 == self.Stage and self.IsIn then
      self.WidgetBP:StopAnimation(self.WidgetBP.LightningWarn_In)
      self.WidgetBP:PlayAnimation(self.WidgetBP.LightningWarn_Out)
      self.IsIn = false
    end
    if self.Stage >= #self.SkillShowTime then
      self:StopExtraEffect()
    else
      self.Stage = self.Stage + 1
      self.StageTime = self.StageTime + self.SkillShowTime[self.Stage]
    end
  end
end

function c_UMG_Grimm_ExtraEffect_V2:StopExtraEffect()
  if not self.IsPlaying then
    return
  end
  self.WidgetBP:StopAnimation(self.WidgetBP.OuterFrame_In)
  self.WidgetBP:PlayAnimation(self.WidgetBP.Close_In)
  self.IsPlaying = false
end

function c_UMG_Grimm_ExtraEffect_V2:ResetExtraEffect()
  self.IsPlaying = false
  self.IsIn = false
  self.Stage = nil
  self.PlayTimer = 0
end

function c_UMG_Grimm_ExtraEffect_V2:PlayerEndSkills(IsPrecise)
  if not self.IsPlaying then
    return
  end
  local AnimName = IsPrecise and "PrecisionHit_In" or "PrecisionHit_Failed_In"
  self.WidgetBP:StopAnimation(self.WidgetBP.OuterFrame_In)
  self.WidgetBP:PlayAnimation(self.WidgetBP[AnimName])
  self.IsPlaying = false
end

function c_UMG_Grimm_ExtraEffect_V2:PlayAnimationLastFrame(WidgetBP, AnimationName)
  local anim = AnimationName and WidgetBP and WidgetBP[AnimationName]
  if not anim then
    _SP.Logger.LogError("c_UMG_Grimm_StatusBar_New_V2:PlayAnimationLastFrame \229\138\168\231\148\187\228\184\141\229\173\152\229\156\168: " .. tostring(AnimationName))
    return false
  end
  WidgetBP:PlayAnimation(anim, math.max(anim:GetEndTime() - 0.02, 0))
end

return c_UMG_Grimm_ExtraEffect_V2
