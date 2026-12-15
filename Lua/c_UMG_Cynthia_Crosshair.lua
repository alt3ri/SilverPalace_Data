local c_UMG_Cynthia_Crosshair = _SP.MakeClass("Module/CommonSubModule/SubModule_CharactorSkillsUI/SM_SkillsUIBase/Controller/c_UMG_Base_Crosshair")
local ShowHitImgTime = 0.2
local DefCircleScale = 1.3

function c_UMG_Cynthia_Crosshair:OnInitialize()
end

function c_UMG_Cynthia_Crosshair:OnUnInitialize()
end

function c_UMG_Cynthia_Crosshair:OnShow()
  self.CircleScale = DefCircleScale
  self.needStrafeStageColor = false
  self.needAimColor = false
  self.ViewModel:SetWidgetLuaBindingValueNoControllerID("CrosshairPanelVisi", UE.ESlateVisibility.SelfHitTestInvisible)
  local AnimTime = self.WidgetBP.Anim_Crosshair_Out:GetEndTime() - 0.01
  self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Crosshair_Out, AnimTime)
  self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
end

function c_UMG_Cynthia_Crosshair:OnHidden()
  if self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
end

function c_UMG_Cynthia_Crosshair:OnCoreTick(DeltaTime)
  if self.IsShowState and self.CircleScale > 0.5 then
    self:UpdateCircle(DeltaTime, true)
  elseif self.IsShowState == false and self.CircleScale < DefCircleScale then
    self:UpdateCircle(DeltaTime, false)
  end
end

function c_UMG_Cynthia_Crosshair:UpdateCircle(DeltaTime, isForward)
  if isForward then
    local DeltaScale = DeltaTime / self.WidgetBP.CircleScaleTime * 0.5
    self.CircleScale = self.CircleScale - DeltaScale
    self.CircleScale = self.CircleScale < 0.5 and 0.5 or self.CircleScale
    self.WidgetBP.Img_Circle:SetRenderScale(UE.FVector2D(self.CircleScale, self.CircleScale))
  else
    local DeltaScale = DeltaTime / self.WidgetBP.CircleScaleResetTime * 0.5
    self.CircleScale = self.CircleScale + DeltaScale
    self.CircleScale = self.CircleScale > DefCircleScale and DefCircleScale or self.CircleScale
    self.WidgetBP.Img_Circle:SetRenderScale(UE.FVector2D(self.CircleScale, self.CircleScale))
  end
end

function c_UMG_Cynthia_Crosshair:Anim_FullCharge_Out_OnAnimationEnd()
  self:SetStrafeStageCrosshairColor(false)
end

function c_UMG_Cynthia_Crosshair:ShowCrosshair(bHas, bSame)
  if bSame and bHas then
    if not self.IsShowState then
      self.IsShowState = true
      self.canPlayHitAnim = true
      self.isSecondStage = false
      self.CircleScale = 1
      self.WidgetBP:StopAllAnimations()
      self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Crosshair_In)
      self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_QuickCharge_In)
      self:SetStrafeStageCrosshairColor(false)
    end
  elseif self.IsShowState then
    self.IsShowState = false
    local IsPlaying = self.WidgetBP:IsAnimationPlaying(self.WidgetBP.AN_Aiming_Shot2Out) or self.WidgetBP:IsAnimationPlaying(self.WidgetBP.AN_Aiming_Shot2Out)
    self.WidgetBP:StopAllAnimations()
    self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Crosshair_Out)
  end
end

function c_UMG_Cynthia_Crosshair:ShowCrosshairShot(CharacterInfo)
  if not CharacterInfo then
    return
  end
  local isShot = CharacterInfo:IsCynthiaHandingSummomedSpawn()
  if not isShot then
    return
  end
  if self.isSecondStage then
    self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_FullCharge_Out)
    self.isSecondStage = false
    _SP.Logger.Log(string.format("c_UMG_Cynthia_Crosshair:ShowCrosshairShot IsPowerfulShoot"))
  else
    self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_QuickCharge_Out)
    _SP.Logger.Log(string.format("c_UMG_Cynthia_Crosshair:ShowCrosshairShot IsShoot"))
  end
end

function c_UMG_Cynthia_Crosshair:ShowCrosshairHit(IsShow)
end

function c_UMG_Cynthia_Crosshair:ShowCrosshairAimAtEnemy(IsAim)
  self:SetAimCrosshairColor(IsAim)
end

function c_UMG_Cynthia_Crosshair:SetCrosshairByStrafeStage(IsSecondStage)
  if IsSecondStage ~= self.isSecondStage then
    if IsSecondStage then
      self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_FullCharge_In)
    end
    self.isSecondStage = IsSecondStage
    self:SetStrafeStageCrosshairColor(self.isSecondStage)
    _SP.Logger.Log(string.format("c_UMG_Cynthia_Crosshair:SetCrosshairByStrafeStage IsSecondStage true"))
  end
end

function c_UMG_Cynthia_Crosshair:SetStrafeStageCrosshairColor(IsStrafeStage)
  if self.needStrafeStageColor == IsStrafeStage then
    return
  end
  self.needStrafeStageColor = IsStrafeStage
  self:SetCrosshairColor()
end

function c_UMG_Cynthia_Crosshair:SetAimCrosshairColor(IsAimming)
  if self.needAimColor == IsAimming then
    return
  end
  self.needAimColor = IsAimming
  self:SetCrosshairColor()
end

function c_UMG_Cynthia_Crosshair:SetCrosshairColor()
  local colorType1, colorType2 = self.needStrafeStageColor and 3 or self.needAimColor and 2 or 1, self.needAimColor and 2 or 1
  local color1, color2 = self.WidgetBP.ImageColor[colorType1], self.WidgetBP.ImageColor[colorType2]
  self.WidgetBP.Img_X:SetColorAndOpacity(color1)
  self.WidgetBP.Img_Dot:SetColorAndOpacity(color1)
  self.WidgetBP.Img_LineLeft:SetColorAndOpacity(color1)
  self.WidgetBP.Img_LineRight:SetColorAndOpacity(color1)
  self.WidgetBP.Img_AimCross01:SetColorAndOpacity(color1)
  self.WidgetBP.Img_AimCross02:SetColorAndOpacity(color1)
  self.WidgetBP.Img_AimCross03:SetColorAndOpacity(color1)
  self.WidgetBP.Img_AimCross04:SetColorAndOpacity(color1)
  self.WidgetBP.Img_Circle:SetColorAndOpacity(color2)
  self.WidgetBP.Img_ReferenceLine01:SetColorAndOpacity(color2)
  self.WidgetBP.Img_ReferenceLine02:SetColorAndOpacity(color2)
end

return c_UMG_Cynthia_Crosshair
