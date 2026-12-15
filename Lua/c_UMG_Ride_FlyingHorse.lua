local c_UMG_Ride_FlyingHorse = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicControllerBase)

function c_UMG_Ride_FlyingHorse:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CanvasPanel_Bg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ProgressBar_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    Image_Bg_HighLight_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self:SetWidgetLuaBindingValue("CanvasPanel_Bg_Visibility", UE.ESlateVisibility.Collapsed)
  self.RideSystem = self:GetSubModuleSystem("HorseRiding")
  self:ResetMark()
  self.CurStamina = 0
  self.MaxStamina = 1
  self.HighlightBar_Offset = 0.025
  self.bProgressHighlightShow = false
  self.TimeOfHideBar = self.WidgetBP.TimeOfHideBar or 1.5
  self.Timer_HideRideBar = _SP.DeclarationUtil.LuaTimerEvent()
  self.Timer_HideRideBar:Bind(self, self.HideBar)
  self.OnRideCoreTickHandle = self.RideSystem.OnRideCoreTickMultiDelegate:Register(self, self.OnRideCoreTick)
  self.OnRidingChangedHandle = self.RideSystem.OnRidingChanged:Register(self, self.OnRidingChanged)
  self.OnRidingSprintChangedHandle = self.RideSystem.OnRideSprintChanged:Register(self, self.OnSprintChanged)
  self.OnRideDriftChangedHandle = self.RideSystem.OnRideDriftChanged:Register(self, self.OnDriftStateChanged)
  self:BindInput()
end

function c_UMG_Ride_FlyingHorse:ResetMark()
  self.bConsumeStamina = false
  self.bIsActive = false
  self.bIsShow = false
  self.bInEmptyStamina = false
  self.bIsWingShow = false
  _SP.Logger.Log("c_UMG_Ride_FlyingHorse:ResetMark bIsWingShow Reset false")
  self.bFlyingInFlyAreaRestoreStamina = false
end

function c_UMG_Ride_FlyingHorse:SetParentController(ParentController)
  self.ParentController = ParentController
end

function c_UMG_Ride_FlyingHorse:OnUnInitialize()
  if self.OnRideCoreTickHandle then
    self.RideSystem.OnRideCoreTickMultiDelegate:UnRegister(self.OnRideCoreTickHandle)
    self.OnRideCoreTickHandle = nil
  end
  if self.OnRidingChangedHandle then
    self.RideSystem.OnRidingChanged:UnRegister(self.OnRidingChangedHandle)
    self.OnRidingChangedHandle = nil
  end
  if self.OnRidingSprintChangedHandle then
    self.RideSystem.OnRideSprintChanged:UnRegister(self.OnRidingSprintChangedHandle)
  end
  if self.OnRideDriftChangedHandle then
    self.RideSystem.OnRideDriftChanged:UnRegister(self.OnRideDriftChangedHandle)
  end
  self:UnBindInput()
  self:UnRegisterCoreTick()
end

function c_UMG_Ride_FlyingHorse:OnShow()
end

function c_UMG_Ride_FlyingHorse:OnHidden()
end

function c_UMG_Ride_FlyingHorse:RegisterCoreTick()
  self:UnRegisterCoreTick()
  self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
end

function c_UMG_Ride_FlyingHorse:UnRegisterCoreTick()
  if self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
end

function c_UMG_Ride_FlyingHorse:OnCoreTick(DeltaTime)
  if self.bIsShow and not self.bIsWingShow then
    self.Timer_HideRideBar:TickEvent(DeltaTime)
  end
  self:UpdateStaminaColor()
end

function c_UMG_Ride_FlyingHorse:OnRideCoreTick(DeltaTime)
  self:UpdateData()
end

function c_UMG_Ride_FlyingHorse:OnRidingChanged(bIsRiding)
  if bIsRiding then
    self.WidgetBP:StopAllAnimations()
    self.CurStamina = self.RideSystem.CurFlyStamina
    self.MaxStamina = self.RideSystem.MaxFlyStamina
    self:HideBarImmediately()
    self:ResetMark()
    self.Timer_HideRideBar:Reset()
    self:UpdateStaminaColor()
    self:RegisterCoreTick()
  else
    self:UnRegisterCoreTick()
  end
end

function c_UMG_Ride_FlyingHorse:Common_Out_Wing_OnAnimationEnd()
  self:SetWidgetLuaBindingValue("CanvasPanel_Bg_Visibility", UE.ESlateVisibility.Collapsed)
end

function c_UMG_Ride_FlyingHorse:PlayAnimation(AnimationName, Args)
  if not self.WidgetBP[AnimationName] then
    return
  end
  if not Args then
    Args = {
      WidgetBP = self.WidgetBP,
      AnimationName = AnimationName
    }
  else
    Args.WidgetBP = self.WidgetBP
    Args.AnimationName = AnimationName
  end
  if self[AnimationName .. "_OnAnimationEnd"] then
    Args.LuaObject = self
    Args.Callback = self[AnimationName .. "_OnAnimationEnd"]
  end
  if self.ParentController then
    self.ParentController:PlayUserWidgetAnimation_ReceiveEndByTimer(Args)
  end
end

function c_UMG_Ride_FlyingHorse:_StopAnimation(AnimationName)
  if not self.WidgetBP[AnimationName] then
    return
  end
  _SP.Logger.Log("c_UMG_Ride_FlyingHorse:_StopAnimation AnimationName:%s Success", tostring(AnimationName))
  self:StopAnimation(AnimationName)
end

function c_UMG_Ride_FlyingHorse:SetIsActive(bIsActive)
  if self.bIsActive ~= bIsActive then
    self.bIsActive = bIsActive
    if bIsActive then
      local ActiveState_SwitchAnimArg = {
        AnimationParams = {PlayMode = 1}
      }
      self:PlayAnimation("ActiveState_Switch", ActiveState_SwitchAnimArg)
    else
      self:PlayAnimation("ActiveState_Switch")
    end
  end
end

function c_UMG_Ride_FlyingHorse:UpdateData()
  local bStaminaChange = false
  local bConsumeStamina = false
  local CurStamina = 0
  local MaxStamina = 1
  CurStamina = self.RideSystem.CurFlyStamina
  MaxStamina = self.RideSystem.MaxFlyStamina
  if CurStamina ~= self.CurStamina then
    bStaminaChange = true
    bConsumeStamina = CurStamina < self.CurStamina
  end
  self.bConsumeStamina = bConsumeStamina
  self.CurStamina = CurStamina
  self.MaxStamina = MaxStamina
  if self.bIsWingShow ~= self.RideSystem.bWithWings then
    self:ShowWings(self.RideSystem.bWithWings)
    self.bIsWingShow = self.RideSystem.bWithWings
    if self.RideSystem.bWithWings then
      self:ShowBar()
    end
  end
  self.bFlyingInFlyAreaRestoreStamina = false
  if bStaminaChange then
    if bConsumeStamina then
      self:OnStaminaConsume()
    else
      self:OnStaminaRestore()
    end
  else
    self:ControlBarProgressHighlight(false)
    if not self.bIsWingShow and self.CurStamina == MaxStamina and not self.Timer_HideRideBar:IsStart() then
      self.Timer_HideRideBar:Reset()
      self.Timer_HideRideBar:Start(false, self.TimeOfHideBar)
    end
  end
  self:ControlFlyAreaRestoreEffctShow(self.bFlyingInFlyAreaRestoreStamina)
end

function c_UMG_Ride_FlyingHorse:SetFlyProgressPercent(FlyPercent)
  self:SetWidgetLuaBindingValue("ProgressBar_Percent", FlyPercent)
  self:SetStaminaConsumeEffect(FlyPercent)
end

function c_UMG_Ride_FlyingHorse:UpdateStaminaColor()
  if not self.WidgetBP.BarNull_In then
    return
  end
  if self.WidgetBP:IsAnimationPlaying(self.WidgetBP.BarNull_In) then
    return
  end
  local CurStaminaPercent = self:GetStaminaPercent()
  local LinearColorValue = self.WidgetBP.Curve_StaminaBarColor:GetLinearColorValue(CurStaminaPercent)
  self.WidgetBP.ProgressBar:SetFillColorAndOpacity(LinearColorValue)
end

function c_UMG_Ride_FlyingHorse:GetStaminaPercent()
  return self.RideSystem:GetRideStaminaPercent_Fly()
end

function c_UMG_Ride_FlyingHorse:OnDriftStateChanged(bIsDrifting)
  if bIsDrifting then
    self:HideBarImmediately()
  end
end

function c_UMG_Ride_FlyingHorse:OnStaminaRestore()
  if self.bInEmptyStamina and self.CurStamina > 0 then
    self.bInEmptyStamina = false
    self:_StopAnimation("BarNull_In")
    self:_StopAnimation("BarNull_Loop")
    local ReverseArgs = {
      AnimationParams = {PlayMode = 1}
    }
    self:PlayAnimation("BarNull_In", ReverseArgs)
  end
  if self.CurStamina == self.MaxStamina then
    self:PlayAnimation("BarFull_In")
  end
  if self.RideSystem.bWithWings and self.CurStamina < self.MaxStamina and (self.RideSystem.CurVehicleSubstate == UE.EVehicleSubstate.DuctFlying or self.RideSystem.bWithWingsOnGrounded) then
    self.bFlyingInFlyAreaRestoreStamina = true
  end
  self:ControlBarProgressHighlight(false)
end

function c_UMG_Ride_FlyingHorse:OnStaminaConsume()
  if self.CurStamina <= 0 and not self.bInEmptyStamina then
    self.bInEmptyStamina = true
    self:PlayAnimation("BarNull_In")
  end
  self:ControlBarProgressHighlight(true)
end

function c_UMG_Ride_FlyingHorse:ControlFlyAreaRestoreEffctShow(bShowFlyAreaRestoreEffct)
  if self.bShowFlyAreaRestoreEffct ~= bShowFlyAreaRestoreEffct then
    self.bShowFlyAreaRestoreEffct = bShowFlyAreaRestoreEffct
    self:StopAnimation("Accelerate_In")
    if bShowFlyAreaRestoreEffct then
      self:PlayAnimation("Accelerate_In")
    else
      local AnimArgs = {
        AnimationParams = {PlayMode = 1}
      }
      self:PlayAnimation("Accelerate_In", AnimArgs)
    end
  end
end

function c_UMG_Ride_FlyingHorse:ControlBarProgressHighlight(bShow)
  if self.bProgressHighlightShow ~= bShow then
    self.bProgressHighlightShow = bShow
    self:SetWidgetLuaBindingValue("Image_Bg_HighLight_Visibility", bShow and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_Ride_FlyingHorse:SetStaminaConsumeEffect(Percent)
  if not self.MI_Bar then
    self.MI_Bar = self.WidgetBP.Image_Bg_HighLight:GetDynamicMaterial()
  end
  if self.MI_Bar then
    self.MI_Bar:SetScalarParameterValue("Mask2_Offset_U", 1 - Percent)
  end
end

function c_UMG_Ride_FlyingHorse:Common_Out_2_OnAnimationEnd()
  if not self:GetIsShow() then
    self:HideBarImmediately()
  end
end

function c_UMG_Ride_FlyingHorse:BindInput()
  self.InputModule = self:GetOtherSubModule("InputSystem")
  if self.InputModule then
    self.InputModule:BindInputStateAndInputActionForOtherSystem(_SP.DataManager.DataEnumTypeConfig.InputAction.SpeedUp, true, self, self.OnPressSprint)
  end
end

function c_UMG_Ride_FlyingHorse:UnBindInput()
  if self.InputModule then
    self.InputModule:UnBindInputStateAndInputActionForOtherSystem(_SP.DataManager.DataEnumTypeConfig.InputAction.SpeedUp, true, self)
  end
end

function c_UMG_Ride_FlyingHorse:OnPressSprint()
  if not (self.bIsShow and self.bIsActive) or not self.RideSystem.bIsRiding then
    return
  end
  if self.bInEmptyStamina then
    self:PlayAnimation("BarNull_Loop")
  end
end

function c_UMG_Ride_FlyingHorse:OnSprintChanged(bSprint)
  if not (self.bIsShow and self.bIsActive and self.RideSystem.bIsRiding) or self.RideSystem.bWithWingsOnGrounded then
    return
  end
  if bSprint then
    self:PlayAnimation("Screen_Once")
  end
end

function c_UMG_Ride_FlyingHorse:GetIsShow()
  return self.bIsShow
end

function c_UMG_Ride_FlyingHorse:ShowBar()
  self.bIsShow = true
  self.Timer_HideRideBar:Reset()
  self:OnRideCoreTick()
  self:SetIsActive(true)
  self.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self:StopAllAnimations()
  self:PlayAnimation("Reset")
  self:PlayAnimation("Common_In_2")
end

function c_UMG_Ride_FlyingHorse:HideBar()
  if self.bIsShow then
    self.bIsShow = false
    self:StopAllAnimations()
    self:PlayAnimation("Common_Out_2")
  end
end

function c_UMG_Ride_FlyingHorse:StopAllAnimations()
  self:_StopAnimation("BarNull_In")
  self:_StopAnimation("BarNull_In")
  self:_StopAnimation("BarNull_Loop")
  self:_StopAnimation("Common_In_2")
  self:_StopAnimation("Common_Out_2")
end

function c_UMG_Ride_FlyingHorse:HideBarImmediately()
  self.bIsShow = false
  self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
end

function c_UMG_Ride_FlyingHorse:ShowWings(bShowWings)
  _SP.Logger.Log("c_UMG_Ride_FlyingHorse:ShowWings %s", tostring(bShowWings))
  self.Timer_HideRideBar:Reset()
  self:PlayAnimation(bShowWings and "Common_In_Wing" or "Common_Out_Wing")
  if bShowWings then
    self:SetWidgetLuaBindingValue("CanvasPanel_Bg_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

return c_UMG_Ride_FlyingHorse
