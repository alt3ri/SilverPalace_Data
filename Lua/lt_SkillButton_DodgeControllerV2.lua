local lt_SkillButton_DodgeControllerV2 = {}

function lt_SkillButton_DodgeControllerV2:OnConstruct(WidgetBP, ParentController)
  self.WidgetBP = WidgetBP
  self.ParentController = ParentController
  self.bInIncreaseAnimation = false
  self.bInDecreaseAnimation = false
  self.bPlayingRedAnimLoop = false
  self.TimeToDelayChange = self.WidgetBP.TimeToDelayChange or 1
  self.Timer_DelayChange = _SP.DeclarationUtil.LuaTimerEvent()
  self.Timer_DelayChange:Bind(self, self.OnDelayChange)
  self.TimeToCatchUp = self.WidgetBP.TimeToCatchUp or 0.5
  self.Timer_CatchUp = _SP.DeclarationUtil.LuaTimerEvent()
  self.Timer_CatchUp:Bind(self, self.OnCatchUpEnd)
  self.TopProgress = 0
  self.IncreaseProgress = 0
  self.DecreaseProgress = 0
  self.bCoreTick = false
  self.CurStamina = 0
  self.MaxStamina = 0
  self.bAddStamina = false
  self.bConsumeStamina = false
  self.bHasChange = false
  self.ActualProgress = 0
end

function lt_SkillButton_DodgeControllerV2:OnDestruct()
  if self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
end

function lt_SkillButton_DodgeControllerV2:OnShow()
  self:Reset()
  self:UpdateCurStaminaInfo()
  self.TopProgress = self.ActualProgress
  self:UpdateTopProgressView()
  self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnCoreTick)
end

function lt_SkillButton_DodgeControllerV2:OnHidden()
  self:Reset()
  if self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
end

function lt_SkillButton_DodgeControllerV2:OnCoreTick(DeltaTime)
  if not self.WidgetBP or not self.WidgetBP:IsValid() then
    return
  end
  self:UpdateCurStaminaInfo()
  self:CheckAnimationPlayingState()
  self.Timer_DelayChange:TickEvent(DeltaTime)
  self.Timer_CatchUp:TickEvent(DeltaTime)
  self:CatchUpEvent()
  self:UpdateTail()
  self:CheckAnimationShouldPlay()
end

function lt_SkillButton_DodgeControllerV2:UpdateCurStaminaInfo()
  local CharacterInfoFacade = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  if not CharacterInfoFacade then
    return
  end
  local Ret, CurStamina, MaxStamina, bAddStamina, bConsumeStamina = CharacterInfoFacade:GetTeamResourcesStamina()
  if Ret then
    self.CurStamina = CurStamina or 0
    self.MaxStamina = MaxStamina or 0
    self.bAddStamina = bAddStamina or false
    self.bConsumeStamina = bConsumeStamina or false
  end
  if self.MaxStamina > 0 then
    self.ActualProgress = self.CurStamina / self.MaxStamina
  end
end

function lt_SkillButton_DodgeControllerV2:CheckAnimationPlayingState()
  if self.bAddStamina then
    if self.bInDecreaseAnimation then
      self.DecreaseProgress = 0
      self.bInDecreaseAnimation = false
      self:UpdateDecreaseProgressView()
    end
    self.bInIncreaseAnimation = true
    self:ResetTimer()
    self.Timer_DelayChange:Start(false, self.TimeToDelayChange)
  elseif self.bConsumeStamina then
    if self.bInIncreaseAnimation then
      self.IncreaseProgress = 0
      self.bInIncreaseAnimation = false
      self:UpdateIncreaseProgressView()
    end
    if not self.bInDecreaseAnimation then
      self.DecreaseProgress = self.TopProgress
      self.bInDecreaseAnimation = true
      self:UpdateDecreaseProgressView()
    end
    self:ResetTimer()
    self.Timer_DelayChange:Start(false, self.TimeToDelayChange)
  end
  if not self.bInIncreaseAnimation then
    self.TopProgress = self.ActualProgress
    self:UpdateTopProgressView()
  else
    self.IncreaseProgress = self.ActualProgress
    self:UpdateIncreaseProgressView()
  end
  if not self.bHasChange and 1 ~= self.ActualProgress then
    self.bHasChange = true
  end
end

function lt_SkillButton_DodgeControllerV2:CatchUpEvent()
  if not self.Timer_CatchUp:IsStart() then
    return
  end
  if self.bInIncreaseAnimation then
    self.TopProgress = UE.UKismetMathLibrary.Lerp(self.TopProgress, self.IncreaseProgress, self.Timer_CatchUp:GetTimerPercent())
    self:UpdateTopProgressView()
  elseif self.bInDecreaseAnimation then
    self.DecreaseProgress = UE.UKismetMathLibrary.Lerp(self.DecreaseProgress, self.TopProgress, self.Timer_CatchUp:GetTimerPercent())
    self:UpdateDecreaseProgressView()
  end
end

function lt_SkillButton_DodgeControllerV2:OnDelayChange()
  self.Timer_CatchUp:Reset()
  self.Timer_CatchUp:Start(false, self.TimeToCatchUp)
end

function lt_SkillButton_DodgeControllerV2:OnCatchUpEnd()
  if self.bInIncreaseAnimation then
    self.bInIncreaseAnimation = false
    self.IncreaseProgress = 0
    self:UpdateIncreaseProgressView()
  elseif self.bInDecreaseAnimation then
    self.bInDecreaseAnimation = false
    self.DecreaseProgress = 0
    self:UpdateDecreaseProgressView()
  end
end

function lt_SkillButton_DodgeControllerV2:ResetTimer()
  self.Timer_DelayChange:Reset()
  self.Timer_CatchUp:Reset()
end

function lt_SkillButton_DodgeControllerV2:Reset()
  self:ResetTimer()
  self.bInIncreaseAnimation = false
  self.bInDecreaseAnimation = false
  self.bPlayingRedAnimLoop = false
  self.IncreaseProgress = 0
  self.DecreaseProgress = 0
  self.bHasChange = false
  self:UpdateIncreaseProgressView()
  self:UpdateDecreaseProgressView()
  self.WidgetBP:StopAllAnimations()
  self:PlayAnimation("Reset")
end

function lt_SkillButton_DodgeControllerV2:UpdateTopProgressView()
  if not (self.WidgetBP and self.WidgetBP:IsValid() and self.WidgetBP.Image_Sprint) or not self.WidgetBP.Image_Sprint_Light then
    return
  end
  self.WidgetBP.Image_Sprint:GetDynamicMaterial():SetScalarParameterValue("Percent", self.TopProgress)
  self.WidgetBP.Image_Sprint_Light:GetDynamicMaterial():SetScalarParameterValue("Percent", self.TopProgress)
  if self.WidgetBP.Curve_TopProgressBar then
    local LinearColorValue = self.WidgetBP.Curve_TopProgressBar:GetLinearColorValue(self.TopProgress)
    self.WidgetBP.Image_Sprint:SetColorAndOpacity(LinearColorValue)
    self.WidgetBP.Image_Sprint_Light:SetColorAndOpacity(LinearColorValue)
  end
end

function lt_SkillButton_DodgeControllerV2:UpdateIncreaseProgressView()
  if not (self.WidgetBP and self.WidgetBP:IsValid()) or not self.WidgetBP.Image_Sprint_Increase then
    return
  end
  self.WidgetBP.Image_Sprint_Increase:GetDynamicMaterial():SetScalarParameterValue("Percent", self.IncreaseProgress)
end

function lt_SkillButton_DodgeControllerV2:UpdateDecreaseProgressView()
  if not (self.WidgetBP and self.WidgetBP:IsValid()) or not self.WidgetBP.Image_Sprint_Decrease then
    return
  end
  self.WidgetBP.Image_Sprint_Decrease:GetDynamicMaterial():SetScalarParameterValue("Percent", self.DecreaseProgress)
end

function lt_SkillButton_DodgeControllerV2:UpdateTail()
  if not (self.WidgetBP and self.WidgetBP:IsValid()) or not self.WidgetBP.CanvasPanel_Tail then
    return
  end
  local CurRenderOpacity = self.WidgetBP.CanvasPanel_Tail:GetRenderOpacity()
  if not self:IsAnimationPlaying("Anim_HighLight_Flash") then
    if not self.bHasChange and self:IsFloatEqual(CurRenderOpacity, 1) then
      self:PlayAnimation("Anim_HighLight_Flash")
    elseif self.bHasChange and self:IsFloatEqual(CurRenderOpacity, 0) and self.WidgetBP.Anim_HighLight_Flash then
      self.WidgetBP:PlayAnimationReverse(self.WidgetBP.Anim_HighLight_Flash)
    end
  end
  if self:IsFloatEqual(CurRenderOpacity, 0) then
    return
  end
  local Angle = 0
  if self.bInIncreaseAnimation then
    Angle = (1 - self.IncreaseProgress) * 360
  else
    Angle = (1 - self.TopProgress) * 360
  end
  self.WidgetBP.CanvasPanel_Tail:SetRenderTransformAngle(Angle)
end

function lt_SkillButton_DodgeControllerV2:CheckAnimationShouldPlay()
  if self:IsFloatEqual(self.ActualProgress, 0) then
    if self:IsAnimationPlaying("Reset_Button_Bottom_Add") then
      self:StopAnimation("Reset_Button_Bottom_Add")
    end
    if self.bConsumeStamina then
      local args = {
        WidgetBP = self.WidgetBP,
        AnimationName = "Anim_DisableClick_Flash",
        bIsReusable = true,
        LuaObject = self,
        Callback = self.Anim_DisableClick_Flash_OnAnimationEnd
      }
      self.ParentController:PlayUserWidgetAnimation(args)
    end
    if not self.bPlayingRedAnimLoop then
      self:PlayAnimation("Anim_Sprint_UseUp_Loop", 0, 0, 0, 1, false)
      self.bPlayingRedAnimLoop = true
    end
  else
    if self.bPlayingRedAnimLoop then
      self:StopAnimation("Anim_Sprint_UseUp_Loop")
      self.bPlayingRedAnimLoop = false
      self:PlayAnimation("Reset_Button_Bottom_Add")
    end
    if self.bAddStamina then
      self.ParentController:StopUserWidgetAnimation(self.WidgetBP, "Anim_DisableClick_Flash")
    end
    local CDWidget = self.WidgetBP.UMG_Skills_CDover
    if 1 == self.ActualProgress and self.bHasChange and not CDWidget:IsAnimationPlaying(CDWidget.Skill_CDover) then
      self.bHasChange = false
      CDWidget:StopAllAnimations()
      self.ParentController:StopUserWidgetAnimation(self.WidgetBP, "Anim_DisableClick_Flash")
      CDWidget:PlayAnimation(CDWidget.Skill_CDover, 0, 1, 0, 1, false)
    end
  end
end

function lt_SkillButton_DodgeControllerV2:IsAnimationPlaying(AnimationName)
  if not (AnimationName and self.WidgetBP) or not self.WidgetBP[AnimationName] then
    return false
  end
  return self.WidgetBP:IsAnimationPlaying(self.WidgetBP[AnimationName])
end

function lt_SkillButton_DodgeControllerV2:PlayAnimation(AnimationName, ...)
  if not (AnimationName and self.WidgetBP) or not self.WidgetBP[AnimationName] then
    return
  end
  self.WidgetBP:PlayAnimation(self.WidgetBP[AnimationName], ...)
end

function lt_SkillButton_DodgeControllerV2:StopAnimation(AnimationName)
  if not (AnimationName and self.WidgetBP) or not self.WidgetBP[AnimationName] then
    return
  end
  self.WidgetBP:StopAnimation(self.WidgetBP[AnimationName])
end

function lt_SkillButton_DodgeControllerV2:IsFloatEqual(a, b)
  if math.abs(a - b) < 0.001 then
    return true
  end
  return false
end

function lt_SkillButton_DodgeControllerV2:Anim_DisableClick_Flash_OnAnimationEnd()
  if not self.bPlayingRedAnimLoop then
    self:PlayAnimation("Reset_Button_Bottom_Add")
  end
end

return lt_SkillButton_DodgeControllerV2
