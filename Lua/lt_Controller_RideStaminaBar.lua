local lt_Controller_RideStaminaBar = {}

function lt_Controller_RideStaminaBar:OnConstruct(WidgetBP, ParentController)
  self.WidgetBP = WidgetBP
  self.ParentController = ParentController
  self.bIsFlyHorseBar = self.WidgetBP.bIsFlyHorseBar or false
  self.RideSystem = self.ParentController:GetSubModuleSystem("HorseRiding")
  self.Curve_StaminaBarColor = self.WidgetBP.Curve_StaminaBarColor
  self.bConsumeStamina = false
  self.bIsActive = false
  self.bIsShow = false
  self.bInEmptyStamina = false
  self.bInHighlightFrame = false
  self.bDelayBarActive = false
  self.CurStamina = 0
  self.MaxStamina = 1
  self.HighlightBar_Offset = 0.025
  self.TimeOfHideBar = self.WidgetBP.TimeOfHideBar or 1.5
  self.Timer_HideRideBar = _SP.DeclarationUtil.LuaTimerEvent()
  self.Timer_HideRideBar:Bind(self, self.HideBar)
  self.TimeOfDelayBarStart = self.WidgetBP.TimeOfDelayBarStart or 0.5
  self.Timer_DelayBarStart = _SP.DeclarationUtil.LuaTimerEvent()
  self.Timer_DelayBarStart:Bind(self, self.DelayBarStart)
  self.TimeOfDelayBarReach = self.WidgetBP.TimeOfDelayBarReach or 0.5
  self.Timer_DelayBarReach = _SP.DeclarationUtil.LuaTimerEvent()
  self.Timer_DelayBarReach:Bind(self, self.DelayBarReach)
  self.OnRideCoreTickHandle = self.RideSystem.OnRideCoreTickMultiDelegate:Register(self, self.OnRideCoreTick)
  self.OnRidingChangedHandle = self.RideSystem.OnRidingChanged:Register(self, self.OnRidingChanged)
  self.OnRideDriftChangedHandle = self.RideSystem.OnRideDriftChanged:Register(self, self.OnDriftStateChanged)
  self:BindInput()
  self.WidgetBP.ProgressBar_Delay:SetVisibility(UE.ESlateVisibility.Collapsed)
end

function lt_Controller_RideStaminaBar:OnDestruct()
  self.RideSystem.OnRideDriftChanged:UnRegister(self.OnRideDriftChangedHandle)
  self.RideSystem.OnRideCoreTickMultiDelegate:UnRegister(self.OnRideCoreTickHandle)
  self.RideSystem.OnRidingChanged:UnRegister(self.OnRidingChangedHandle)
  self:UnBindInput()
  self:UnRegisterCoreTick()
end

function lt_Controller_RideStaminaBar:OnCoreTick(DeltaTime)
  self:UpdateStaminaColor()
  self.Timer_HideRideBar:TickEvent(DeltaTime)
end

function lt_Controller_RideStaminaBar:RegisterCoreTick()
  self:UnRegisterCoreTick()
  self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
end

function lt_Controller_RideStaminaBar:UnRegisterCoreTick()
  if self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
end

function lt_Controller_RideStaminaBar:OnRideCoreTick(DeltaTime)
  self:UpdateData()
end

function lt_Controller_RideStaminaBar:OnRidingChanged(bIsRiding)
  if bIsRiding then
    self.WidgetBP:StopAllAnimations()
    self:PlayAnimation("Reset")
    if self.bIsFlyHorseBar then
      self.CurStamina = self.RideSystem.CurFlyStamina
      self.MaxStamina = self.RideSystem.MaxFlyStamina
    else
      self.CurStamina = self.RideSystem.CurGroundStamina
      self.MaxStamina = self.RideSystem.MaxGroundStamina
    end
    self.bConsumeStamina = false
    self.bIsActive = false
    self.bIsShow = false
    self.bInEmptyStamina = false
    self.bInHighlightFrame = false
    self.bDelayBarActive = false
    self.DelayBarStartPercent = 0
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.Hidden)
    self.WidgetBP.Frame:SetColorAndOpacity(self.WidgetBP.Normal_FrameColor)
    self.WidgetBP.ProgressBar_Delay:SetPercent(0)
    self.Timer_HideRideBar:Reset()
    self.Timer_DelayBarStart:Reset()
    self.Timer_DelayBarReach:Reset()
    self:UpdateStaminaColor()
    self:RegisterCoreTick()
  else
    self:UnRegisterCoreTick()
  end
end

function lt_Controller_RideStaminaBar:PlayAnimation(AnimationName)
  local Args = {
    WidgetBP = self.WidgetBP,
    AnimationName = AnimationName
  }
  if self[AnimationName .. "_OnAnimationEnd"] then
    Args.LuaObject = self
    Args.Callback = self[AnimationName .. "_OnAnimationEnd"]
  end
  self.ParentController:PlayUserWidgetAnimation_ReceiveEndByTimer(Args)
end

function lt_Controller_RideStaminaBar:StopAnimation(AnimationName)
  self.ParentController:StopUserWidgetAnimation(self.WidgetBP, AnimationName)
end

function lt_Controller_RideStaminaBar:SetIsActive(bIsActive)
  if self.bIsActive ~= bIsActive then
    self.bIsActive = bIsActive
    if bIsActive then
      self.WidgetBP:SetRenderOpacity(1)
    else
      self.WidgetBP:SetRenderOpacity(0.5)
    end
  end
end

function lt_Controller_RideStaminaBar:GetIsShow()
  return self.bIsShow
end

function lt_Controller_RideStaminaBar:ShowBar()
  self.Timer_HideRideBar:Reset()
  if not self.bIsShow or self.WidgetBP:GetVisibility() == UE.ESlateVisibility.Hidden then
    self.bIsShow = true
    self:SetIsActive(true)
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self:StopAnimation("Common_Out_2")
    self:PlayAnimation("Common_In_2")
    _SP.Logger.Log("lt_Controller_RideStaminaBar:ShowBar", self.bIsFlyHorseBar)
  end
end

function lt_Controller_RideStaminaBar:HideBar()
  if self.bIsShow then
    self.bIsShow = false
    self:StopAnimation("Common_In_2")
    self:PlayAnimation("Common_Out_2")
    _SP.Logger.Log("lt_Controller_RideStaminaBar:HideBar", self.bIsFlyHorseBar)
  end
end

function lt_Controller_RideStaminaBar:HideBarImmediately()
  self.bIsShow = false
  self.WidgetBP:SetVisibility(UE.ESlateVisibility.Hidden)
end

function lt_Controller_RideStaminaBar:UpdateData()
  local bStaminaChange = false
  local bConsumeStamina = false
  local CurStamina = 0
  local MaxStamina = 1
  if self.bIsFlyHorseBar then
    CurStamina = self.RideSystem.CurFlyStamina
    MaxStamina = self.RideSystem.MaxFlyStamina
  else
    CurStamina = self.RideSystem.CurGroundStamina
    MaxStamina = self.RideSystem.MaxGroundStamina
  end
  if CurStamina ~= self.CurStamina then
    bStaminaChange = true
    bConsumeStamina = CurStamina < self.CurStamina
  end
  self.bConsumeStamina = bConsumeStamina
  self.CurStamina = CurStamina
  self.MaxStamina = MaxStamina
  if bStaminaChange then
    if bConsumeStamina then
      self:OnStaminaConsume()
    else
      self:OnStaminaRestore()
    end
    if self.bIsFlyHorseBar then
      if self.RideSystem.bWithWings then
        self:ShowBar()
      end
    else
      self:ShowBar()
    end
    self.WidgetBP.ProgressBar_Highlight:SetPercent(self:GetStaminaPercent() + self.HighlightBar_Offset)
    self.WidgetBP.ProgressBar_Highlight:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    if self.ParentController:IsInfiniteStaminaBuffEffetive() then
      self:SetIsActive(false)
    end
    if self.bInHighlightFrame then
      self.bInHighlightFrame = false
      self.WidgetBP.Frame:SetColorAndOpacity(self.WidgetBP.Normal_FrameColor)
    end
    if self.bIsShow and self.CurStamina == MaxStamina and not self.Timer_HideRideBar:IsStart() then
      if not self.bIsFlyHorseBar and self.RideSystem.bIsDrifting then
        return
      end
      self.Timer_HideRideBar:Reset()
      self.Timer_HideRideBar:Start(false, self.TimeOfHideBar)
    end
    self.WidgetBP.ProgressBar_Highlight:SetVisibility(UE.ESlateVisibility.Hidden)
  end
end

function lt_Controller_RideStaminaBar:IsStaminaMax()
  return self.CurStamina >= self.MaxStamina
end

function lt_Controller_RideStaminaBar:UpdateStaminaColor()
  if self.WidgetBP:IsAnimationPlaying(self.WidgetBP.BarDisable_In) then
    return
  end
  local CurStaminaPercent = self:GetStaminaPercent()
  local LinearColorValue = self.WidgetBP.Curve_StaminaBarColor:GetLinearColorValue(CurStaminaPercent)
  self.WidgetBP.ProgressBar:SetFillColorAndOpacity(LinearColorValue)
end

function lt_Controller_RideStaminaBar:GetStaminaPercent()
  if self.bIsFlyHorseBar then
    return self.RideSystem:GetRideStaminaPercent_Fly()
  else
    return self.RideSystem:GetRideStaminaPercent_Ground()
  end
end

function lt_Controller_RideStaminaBar:OnDriftStateChanged(bIsDrifting)
  if bIsDrifting then
    if self.bIsFlyHorseBar then
      self:HideBarImmediately()
    else
      self:ShowBar()
      self:SetDelayBarActive(false, true)
    end
  end
end

function lt_Controller_RideStaminaBar:DelayBarStart()
  self.Timer_DelayBarReach:Reset()
  self.Timer_DelayBarReach:Start(false, self.TimeOfDelayBarReach)
end

function lt_Controller_RideStaminaBar:DelayBarTick()
  if self.Timer_DelayBarReach:IsStart() then
    local Percent = UE.UKismetMathLibrary.Lerp(self.DelayBarStartPercent, self:GetStaminaPercent(), self.Timer_DelayBarReach:GetTimerPercent())
    self.WidgetBP.ProgressBar_Delay:SetPercent(Percent)
  end
end

function lt_Controller_RideStaminaBar:DelayBarReach()
  if self.RideSystem.bIsSprinting and self.bIsActive and not self.RideSystem.bIsDrifting then
    self.DelayBarStartPercent = self:GetStaminaPercent()
  else
    self.DelayBarStartPercent = 0
    self.WidgetBP.ProgressBar_Delay:SetPercent(0)
  end
end

function lt_Controller_RideStaminaBar:SetDelayBarActive(bActive, bForce)
  self.bDelayBarActive = bActive
  if bActive then
    if bForce then
      self.Timer_DelayBarReach:Reset()
      self.Timer_DelayBarStart:Reset()
      self.DelayBarStartPercent = self:GetStaminaPercent()
      self.WidgetBP.ProgressBar_Delay:SetPercent(self:GetStaminaPercent())
      return
    end
    if self.WidgetBP.ProgressBar_Delay.Percent > 0 and 1 - self:GetStaminaPercent() > 0.01 then
      self.Timer_DelayBarStart:Reset()
      if not self.Timer_DelayBarReach:IsStart() then
        self.Timer_DelayBarReach:Start(false, self.TimeOfDelayBarReach)
      end
      if not self.bIsFlyHorseBar then
      end
    else
      self.Timer_DelayBarReach:Reset()
      self.Timer_DelayBarStart:Reset()
      self.DelayBarStartPercent = self:GetStaminaPercent()
      self.WidgetBP.ProgressBar_Delay:SetPercent(self:GetStaminaPercent())
      if not self.bIsFlyHorseBar then
      end
    end
  else
    if self.Timer_DelayBarReach:IsStart() then
      return
    end
    if self.WidgetBP.ProgressBar_Delay.Percent > 0 then
      if bForce then
        self.Timer_DelayBarStart:Reset()
        self.Timer_DelayBarReach:Start(false, self.TimeOfDelayBarReach)
      else
        self.Timer_DelayBarStart:Reset()
        self.Timer_DelayBarStart:Start(false, self.TimeOfDelayBarStart)
      end
      if not self.bIsFlyHorseBar then
      end
    end
  end
end

function lt_Controller_RideStaminaBar:CheckDelayBarState()
  if not self.bIsShow then
    return
  end
  if self.RideSystem.bIsSprinting then
    if self.bDelayBarActive then
      if not self.bIsActive or not self.bConsumeStamina then
        self:SetDelayBarActive(false)
      end
    elseif not self.bIsActive or not self.bIsFlyHorseBar and self.RideSystem.bIsDrifting then
    else
      self:SetDelayBarActive(true)
    end
  elseif self.bDelayBarActive then
    self:SetDelayBarActive(false)
  end
end

function lt_Controller_RideStaminaBar:OnStaminaRestore()
  self:StopAnimation("BarDisable_In")
  if self.bInEmptyStamina and self.CurStamina > 0 then
    self.bInEmptyStamina = false
    self:StopAnimation("BarNull_In")
    self.WidgetBP:PlayAnimationReverse(self.WidgetBP.BarNull_In)
  end
  if self.CurStamina == self.MaxStamina then
    self:PlayAnimation("BarFull_In")
  end
  if self.bIsFlyHorseBar then
    if self.RideSystem.bWithWings and self.CurStamina < self.MaxStamina then
      self.bInHighlightFrame = true
      self.WidgetBP.Frame:SetColorAndOpacity(self.WidgetBP.Increase_FrameColor)
    elseif self.bInEmptyStamina then
      self.bInHighlightFrame = false
      self.WidgetBP.Frame:SetColorAndOpacity(self.WidgetBP.Normal_FrameColor)
    end
  end
  if not self.bInHighlightFrame then
    local ShouldInHighlightFrame = false
    if self.bIsFlyHorseBar then
      if self.RideSystem.bWithWings and self.CurStamina < self.MaxStamina then
        ShouldInHighlightFrame = true
      end
    elseif self.RideSystem.bIsDrifting and self.CurStamina < self.MaxStamina then
      ShouldInHighlightFrame = true
    end
    if ShouldInHighlightFrame then
      self.bInHighlightFrame = true
      self.WidgetBP.Frame:SetColorAndOpacity(self.WidgetBP.Increase_FrameColor)
    end
  elseif self.bIsFlyHorseBar and not self.RideSystem.bWithWings then
    self.bInHighlightFrame = false
    self.WidgetBP.Frame:SetColorAndOpacity(self.WidgetBP.Normal_FrameColor)
  elseif not self.bIsFlyHorseBar and not self.RideSystem.bIsDrifting then
    self.bInHighlightFrame = false
    self.WidgetBP.Frame:SetColorAndOpacity(self.WidgetBP.Normal_FrameColor)
  end
end

function lt_Controller_RideStaminaBar:OnStaminaConsume()
  if self.bInHighlightFrame then
    self.bInHighlightFrame = false
    self.WidgetBP.Frame:SetColorAndOpacity(self.WidgetBP.Normal_FrameColor)
  end
  if self.CurStamina <= 0 and not self.bInEmptyStamina then
    self.bInEmptyStamina = true
    self:PlayAnimation("BarNull_In")
  end
end

function lt_Controller_RideStaminaBar:Common_Out_2_OnAnimationEnd()
  self.bIsShow = false
  self.WidgetBP:SetVisibility(UE.ESlateVisibility.Hidden)
  _SP.Logger.Log("lt_Controller_RideStaminaBar:Common_Out_2_OnAnimationEnd", self.bIsFlyHorseBar)
end

function lt_Controller_RideStaminaBar:BindInput()
  self.InputModule = self.ParentController:GetOtherSubModule("InputSystem")
  if self.InputModule then
    self.InputModule:BindInputStateAndInputActionForOtherSystem(_SP.DataManager.DataEnumTypeConfig.InputAction.SpeedUp, true, self, self.OnPressSprint)
  end
end

function lt_Controller_RideStaminaBar:UnBindInput()
  if self.InputModule then
    self.InputModule:UnBindInputStateAndInputActionForOtherSystem(_SP.DataManager.DataEnumTypeConfig.InputAction.SpeedUp, true, self)
  end
end

function lt_Controller_RideStaminaBar:OnPressSprint()
  if not (self.bIsShow and self.bIsActive) or not self.RideSystem.bIsRiding then
    return
  end
  if self.bInEmptyStamina then
    self:PlayAnimation("BarDisable_In")
  end
end

function lt_Controller_RideStaminaBar:BarDisable_In_OnAnimationEnd()
  if self.bInHighlightFrame then
    self.WidgetBP.Frame:SetColorAndOpacity(self.WidgetBP.Increase_FrameColor)
  else
    self.WidgetBP.Frame:SetColorAndOpacity(self.WidgetBP.Normal_FrameColor)
  end
  self.WidgetBP.VX_FullGlow:SetRenderOpacity(0)
  local VX_FullGlowColorTable = self.WidgetBP.VX_FullGlow_Table:ToTable()
  if self.bIsFlyHorseBar then
    local LinearColor = UE.UKismetMathLibrary.Conv_ColorToLinearColor(VX_FullGlowColorTable[1])
    self.WidgetBP.VX_FullGlow:SetColorAndOpacity(LinearColor)
  else
    local LinearColor = UE.UKismetMathLibrary.Conv_ColorToLinearColor(VX_FullGlowColorTable[2])
    self.WidgetBP.VX_FullGlow:SetColorAndOpacity(LinearColor)
  end
end

return lt_Controller_RideStaminaBar
