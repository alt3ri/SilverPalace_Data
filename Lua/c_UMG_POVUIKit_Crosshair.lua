local c_UMG_POVUIKit_Crosshair = {}

function c_UMG_POVUIKit_Crosshair:OnConstruct(CrosshairWidgetBP, ParentCrosshairTrait)
  self.CrosshairWidgetBP = CrosshairWidgetBP
  self.ParentCrosshairTrait = ParentCrosshairTrait
  self.CurOverlappingParams = nil
  self.CurInputDevice = _SP.GameSettingSystem:GetCurrentInputDevice()
  self.Delegate_OnInteractionTriggered = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function c_UMG_POVUIKit_Crosshair:ShowOverlayFrame()
  if not self.CrosshairWidgetBP then
    return
  end
  if self.CrosshairWidgetBP.Overlay_Frame then
    self.CrosshairWidgetBP.Overlay_Frame:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_POVUIKit_Crosshair:HideOverlayFrame()
  if not self.CrosshairWidgetBP then
    return
  end
  if self.CrosshairWidgetBP.Overlay_Frame then
    self.CrosshairWidgetBP.Overlay_Frame:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_POVUIKit_Crosshair:SetOverlayFrameStyle(StyleParams)
end

function c_UMG_POVUIKit_Crosshair:PlayCrosshairAnimation(AnimationName)
  if not self.CrosshairWidgetBP then
    _SP.Logger.LogWarn("c_UMG_POVUIKit_Crosshair:PlayCrosshairAnimation CrosshairWidgetBP is nil")
    return
  end
  local Animation = self.CrosshairWidgetBP[AnimationName]
  if not Animation then
    _SP.Logger.LogWarn("c_UMG_POVUIKit_Crosshair:PlayCrosshairAnimation %s not found", AnimationName)
    return
  end
  self.CrosshairWidgetBP:PlayAnimation(Animation)
end

function c_UMG_POVUIKit_Crosshair:StopCrosshairAnimation(AnimationName)
  if not self.CrosshairWidgetBP then
    return
  end
  local Animation = self.CrosshairWidgetBP[AnimationName]
  if not Animation then
    return
  end
  self.CrosshairWidgetBP:StopAnimation(Animation)
end

function c_UMG_POVUIKit_Crosshair:StopAllCrosshairAnimations()
  if not self.CrosshairWidgetBP then
    return
  end
  self.CrosshairWidgetBP:StopAllAnimations()
end

function c_UMG_POVUIKit_Crosshair:OnInputDeviceChanged(InputDeviceType)
  self.CurInputDevice = InputDeviceType
  if 1 == InputDeviceType then
    self:OnPCInput()
  elseif 2 == InputDeviceType then
    self:OnGamepadInput()
  else
    self:OnMobileInput()
  end
end

function c_UMG_POVUIKit_Crosshair:OnPCInput()
end

function c_UMG_POVUIKit_Crosshair:OnGamepadInput()
end

function c_UMG_POVUIKit_Crosshair:OnMobileInput()
end

function c_UMG_POVUIKit_Crosshair:SetOverlappingTrackPointParams(Params)
  self.CurOverlappingParams = Params
end

function c_UMG_POVUIKit_Crosshair:ClearOverlappingTrackPointParams()
  self.CurOverlappingParams = nil
end

function c_UMG_POVUIKit_Crosshair:GetOverlappingTrackPointParams()
  return self.CurOverlappingParams
end

function c_UMG_POVUIKit_Crosshair:OnInteractionButtonClicked()
  if not self.CurOverlappingParams then
    _SP.Logger.LogWarn("c_UMG_POVUIKit_Crosshair:OnInteractionButtonClicked no overlapping TrackPoint")
    return
  end
  self.Delegate_OnInteractionTriggered:Broadcast(self.CurOverlappingParams.InteractionID, self.CurOverlappingParams)
end

function c_UMG_POVUIKit_Crosshair:RegisterOnInteractionTriggered(LuaObject, Callback)
  return self.Delegate_OnInteractionTriggered:Register(LuaObject, Callback)
end

function c_UMG_POVUIKit_Crosshair:UnRegisterOnInteractionTriggered(Handle)
  self.Delegate_OnInteractionTriggered:UnRegister(Handle)
end

function c_UMG_POVUIKit_Crosshair:OnDestruct()
  self.Delegate_OnInteractionTriggered:RemoveAll()
  self:StopAllCrosshairAnimations()
  self.CrosshairWidgetBP = nil
  self.ParentCrosshairTrait = nil
  self.CurOverlappingParams = nil
end

return c_UMG_POVUIKit_Crosshair
