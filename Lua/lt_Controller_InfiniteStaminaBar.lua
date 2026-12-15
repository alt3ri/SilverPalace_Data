local lt_Controller_InfiniteStaminaBar = {}
local EInfiniteBarState = {
  Idle = "Idle",
  Charging = "Charging",
  Buffing = "Buffing",
  Cooldown = "Cooldown"
}

function lt_Controller_InfiniteStaminaBar:OnConstruct(WidgetBP, ParentController)
  self.WidgetBP = WidgetBP
  self.ParentController = ParentController
  self.RideSystem = self.ParentController:GetSubModuleSystem("HorseRiding")
  if not self.RideSystem then
    _SP.Logger.LogError("lt_Controller_InfiniteStaminaBar:OnConstruct RideSystem is nil pls check")
    return
  end
  local SM_RoleManager = self.ParentController:GetOtherSubModule("RoleManager")
  if not SM_RoleManager then
    _SP.Logger.LogError("lt_Controller_InfiniteStaminaBar:OnConstruct SM_RoleManager is nil pls check")
    return
  end
  self.s_CSM_RM_VehicleManager = SM_RoleManager:GetSubModuleSystem("VehicleManager")
  if not self.s_CSM_RM_VehicleManager then
    _SP.Logger.LogError("lt_Controller_InfiniteStaminaBar:OnConstruct s_CSM_RM_VehicleManager is nil pls check")
    return
  end
  self.InfiniteBar = self.WidgetBP.ProgressBar_InfiniteStamina
  self.bIsShow = false
  self.bIsActive = false
  self.CurState = EInfiniteBarState.Idle
  self.PrevState = EInfiniteBarState.Idle
  self.ChargingPercent = 0
  self.BuffPercent = 1
  self.CDPecent = 0
  self.LastBuffTotal = 0
  self.LastBuffRemain = 0
  self.LastCDRemain = 0
  self.OnRidingChangedHandle = self.RideSystem.OnRidingChanged:Register(self, self.OnRidingChanged)
  self.InfiniteBar:SetPercent(0)
  self.WidgetBP:SetVisibility(UE.ESlateVisibility.Hidden)
  self.FadeOutBaseDuration = self.WidgetBP.FadeOutBaseDuration or 0.2
  self.bFadingOut = false
  self.FadeOutElapsed = 0
  self.FadeOutTotal = 0
  self.FadeOutStartPercent = 0
  local CommonUISubModule = self.ParentController:GetOtherSubModule("CommonUISubModule")
  if CommonUISubModule then
    self.HorseRidingSystem = CommonUISubModule:GetSubModuleSystem("HorseRiding")
    if not self.HorseRidingSystem then
      _SP.Logger.LogError("lt_Controller_InfiniteStaminaBar:OnConstruct HorseRidingSystem is nil pls check")
      return
    end
  end
  self:RegisterCoreTick()
end

function lt_Controller_InfiniteStaminaBar:OnDestruct()
  self:UnRegisterCoreTick()
  self.RideSystem.OnRidingChanged:UnRegister(self.OnRidingChangedHandle)
end

function lt_Controller_InfiniteStaminaBar:RegisterCoreTick()
  self:UnRegisterCoreTick()
  self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnRideCoreTick)
end

function lt_Controller_InfiniteStaminaBar:UnRegisterCoreTick()
  if self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
end

function lt_Controller_InfiniteStaminaBar:OnRideCoreTick(DeltaTime)
  self:UpdateData()
  self:UpdateState()
  self:UpdateUI()
end

function lt_Controller_InfiniteStaminaBar:UpdateData()
  self.bUnlocked = self.s_CSM_RM_VehicleManager:GetTalentBuffUnlocked()
  self.bBuffEffective = self.s_CSM_RM_VehicleManager:GetIsStraightBuffEffective()
  local bValid, BuffRemain, CDRemain, ChargeTime, ChargeTarget = self.s_CSM_RM_VehicleManager:GetStraightBuffDetail()
  self.bDetailValid = bValid
  self.BuffRemain = BuffRemain or 0
  self.CDRemain = CDRemain or 0
  self.ChargeTime = ChargeTime or 0
  self.ChargeTarget = ChargeTarget or 0
end

function lt_Controller_InfiniteStaminaBar:UpdateState()
  local NewState
  self.bFlying_OB = false
  if self.HorseRidingSystem.bWithWings then
    if not (self.bUnlocked and self.bDetailValid) or self.HorseRidingSystem:IsGroundStaminaMax() then
      NewState = EInfiniteBarState.Idle
    elseif self.bBuffEffective then
      NewState = EInfiniteBarState.Buffing
      self.bFlying_OB = true
    elseif self.CDRemain > 0 then
      NewState = EInfiniteBarState.Cooldown
    else
      NewState = EInfiniteBarState.Idle
    end
  elseif not self.bUnlocked or not self.bDetailValid then
    NewState = EInfiniteBarState.Idle
  elseif self.bBuffEffective then
    NewState = EInfiniteBarState.Buffing
  elseif self.CDRemain > 0 then
    NewState = EInfiniteBarState.Cooldown
  elseif self.ChargeTarget > 0 and self.ChargeTime > 0 then
    NewState = EInfiniteBarState.Charging
  else
    NewState = EInfiniteBarState.Idle
  end
  if NewState ~= self.CurState then
    _SP.Logger.Log("lt_Controller_InfiniteStaminaBar:StateChanged NewState :%s, LastState :%s", tostring(NewState), tostring(self.CurState))
    self.PrevState = self.CurState
    self.CurState = NewState
    self:_OnExitState(self.PrevState)
    self:_OnEnterState(NewState)
  end
end

function lt_Controller_InfiniteStaminaBar:IsInfiniteStaminaBuffEffetive()
  return self.CurState == EInfiniteBarState.Buffing
end

function lt_Controller_InfiniteStaminaBar:IsInfiniteBarVisible()
  return self.CurState == EInfiniteBarState.Charging or self.CurState == EInfiniteBarState.Buffing or self.CurState == EInfiniteBarState.Cooldown
end

function lt_Controller_InfiniteStaminaBar:_OnEnterState(State)
  if State == EInfiniteBarState.Idle then
    self.ChargingPercent = 0
    self.BuffPercent = 1
    self.CDPecent = 0
    self.LastBuffTotal = 0
    self.InfiniteBar:SetPercent(0)
    self:HideBar()
  elseif State == EInfiniteBarState.Charging then
    self.ChargingPercent = 0
    self:ShowBar()
  elseif State == EInfiniteBarState.Buffing then
    self.BuffPercent = 1
    self.LastBuffTotal = math.max(self.BuffRemain, 0.001)
    self.InfiniteBar:SetPercent(1)
    self:PlayBuffBarFullAnim()
    self:ShowBar()
  elseif State == EInfiniteBarState.Cooldown then
    if not self.MaxCD or self.CDRemain > self.MaxCD then
      self.MaxCD = self.CDRemain
    end
    self:PlayAnimation("StaminaBar_CD")
    self.CDPecent = (self.MaxCD - self.CDRemain) / self.MaxCD
    self.InfiniteBar:SetPercent(self.CDPecent)
    self:ShowBar()
  end
end

function lt_Controller_InfiniteStaminaBar:_OnExitState(State)
  if State == EInfiniteBarState.Idle then
    self:ShowBar()
  elseif State == EInfiniteBarState.Buffing then
    self:StopBuffBarFullAnim()
  elseif State == EInfiniteBarState.Cooldown then
    self:StopAnimation("StaminaBar_CD")
  end
end

function lt_Controller_InfiniteStaminaBar:OnReverseStaminaBar_CD_AnimEnd()
  self.WidgetBP.StaminaBar_Add:SetRenderOpacity(1)
end

function lt_Controller_InfiniteStaminaBar:_IsInterruptReset()
  return self.bUnlocked and self.RideSystem and self.RideSystem.bIsRiding and self.PrevState == EInfiniteBarState.Charging
end

function lt_Controller_InfiniteStaminaBar:UpdateUI()
  local State = self.CurState
  if State == EInfiniteBarState.Charging then
    local Target = self.ChargeTarget
    local Cur = math.min(self.ChargeTime, Target)
    self.ChargingPercent = Target > 0 and Cur / Target or 0
    self.InfiniteBar:SetPercent(self.ChargingPercent)
  elseif State == EInfiniteBarState.Buffing then
    if self.BuffRemain > self.LastBuffRemain then
      self.LastBuffTotal = math.max(self.BuffRemain, 0.001)
    end
    self.BuffPercent = math.max(self.BuffRemain / self.LastBuffTotal, 0)
    self.InfiniteBar:SetPercent(self.BuffPercent)
  elseif State == EInfiniteBarState.Cooldown then
    self.CDPecent = (self.MaxCD - self.CDRemain) / self.MaxCD
    self.InfiniteBar:SetPercent(self.CDPecent)
  elseif State == EInfiniteBarState.Idle and not self.bFadingOut then
    self.InfiniteBar:SetPercent(0)
  end
  self.LastBuffRemain = self.BuffRemain
  self.LastCDRemain = self.CDRemain
end

function lt_Controller_InfiniteStaminaBar:PlayBuffBarFullAnim()
  self:PlayAnimation("BarFull_In")
end

function lt_Controller_InfiniteStaminaBar:StopBuffBarFullAnim()
  self:StopAnimation("BarFull_In")
  self:PlayAnimation("BarFull_Out")
end

function lt_Controller_InfiniteStaminaBar:GetIsShow()
  return self.bIsShow
end

function lt_Controller_InfiniteStaminaBar:ShowBar()
  if not self.bIsShow then
    self.bIsShow = true
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self:StopAnimation(self.HideAnimName or "StaminaBar_CD_Out")
    self.WidgetBP:StopAllAnimations()
    if 1 ~= self.WidgetBP.StaminaBar_Add:GetRenderOpacity() then
      local CDAnimArgs = {
        AnimationParams = {PlayMode = 1}
      }
      self:PlayAnimation("StaminaBar_CD", self.OnReverseStaminaBar_CD_AnimEnd, CDAnimArgs)
    else
      self:PlayAnimation("StaminaBar_In")
    end
  end
end

function lt_Controller_InfiniteStaminaBar:HideBar()
  if self.bIsShow then
    self.bIsShow = false
    local bBarInAnimPlaying = false
    if self.WidgetBP:IsAnimationPlaying(self.WidgetBP.StaminaBar_In) then
      bBarInAnimPlaying = true
    end
    self:StopAnimation("StaminaBar_In")
    local OutAnim = "StaminaBar_Out"
    if bBarInAnimPlaying or self.PrevState == EInfiniteBarState.Cooldown then
      OutAnim = "StaminaBar_CD_Out"
    end
    self.HideAnimName = OutAnim
    self:PlayAnimation(OutAnim, self.StaminaBar_Out_OnAnimationEnd)
  end
end

function lt_Controller_InfiniteStaminaBar:HideBarImmediately()
  self:StopAnimation("StaminaBar_In")
  self:StopAnimation("StaminaBar_Out")
  self.bIsShow = false
  self.WidgetBP:SetVisibility(UE.ESlateVisibility.Hidden)
end

function lt_Controller_InfiniteStaminaBar:StaminaBar_Out_OnAnimationEnd()
  if not self.bIsShow then
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.Hidden)
  end
end

function lt_Controller_InfiniteStaminaBar:PlayAnimation(AnimationName, CallBack, Args)
  _SP.Logger.Log("lt_Controller_InfiniteStaminaBar:PlayAnimation AnimationName:%s", tostring(AnimationName))
  if not Args then
    Args = {
      WidgetBP = self.WidgetBP,
      AnimationName = AnimationName
    }
  else
    Args.WidgetBP = self.WidgetBP
    Args.AnimationName = AnimationName
  end
  if CallBack then
    Args.LuaObject = self
    Args.Callback = CallBack
  end
  self.ParentController:PlayUserWidgetAnimation(Args)
end

function lt_Controller_InfiniteStaminaBar:StopAnimation(AnimationName)
  self.ParentController:StopUserWidgetAnimation(self.WidgetBP, AnimationName)
end

function lt_Controller_InfiniteStaminaBar:OnRidingChanged(bIsRiding)
  if bIsRiding then
    self.WidgetBP:StopAllAnimations()
    self.CurState = EInfiniteBarState.Idle
    self.PrevState = EInfiniteBarState.Idle
    self.ChargingPercent = 0
    self.BuffPercent = 1
    self.CDPecent = 0
    self.LastBuffTotal = 0
    self.LastBuffRemain = 0
    self.LastCDRemain = 0
    self.bIsActive = false
    self.bIsShow = false
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.Hidden)
    self.InfiniteBar:SetPercent(0)
  end
end

return lt_Controller_InfiniteStaminaBar
