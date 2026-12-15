local lt_Common_POVUIKit_Crosshair = {}

function lt_Common_POVUIKit_Crosshair:OnConstruct(CrosshairParam)
  self.ParentController = CrosshairParam.ParentController
  self.ParentControllerWidgetBP = CrosshairParam.ParentControllerWidgetBP
  self.CrosshairWidgetBP = CrosshairParam.CrosshairWidgetBP
  self.CrosshairControllerPath = CrosshairParam.CrosshairControllerPath
  self.ParentTrackPanel = CrosshairParam.ParentTrackPanel
  self.ViewModel = self.ParentController.ViewModel
  self.bIsShow = false
  if self.CrosshairWidgetBP then
    self.CrosshairWidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  self.CrosshairController = _SP.MakeClass(self.CrosshairControllerPath).New(self.CrosshairWidgetBP, self)
  self.CurInputDevice = _SP.GameSettingSystem:GetCurrentInputDevice()
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  local POVUIKitSubModule = _SP.ModuleManager.CurrentModule.SubModules.POVUIKitSubModule
  if POVUIKitSubModule then
    local System = POVUIKitSubModule:GetSubModuleSystem("POVUIKitSystem")
    if System then
      System:RegisterCrosshair(self)
    end
  end
end

function lt_Common_POVUIKit_Crosshair:GetCrosshairWidgetBP()
  return self.CrosshairWidgetBP
end

function lt_Common_POVUIKit_Crosshair:GetCrosshairController()
  return self.CrosshairController
end

function lt_Common_POVUIKit_Crosshair:OnInputDeviceChanged(InputDeviceType)
  self.CurInputDevice = InputDeviceType
  if self.CrosshairController then
    self.CrosshairController:OnInputDeviceChanged(InputDeviceType)
  end
end

function lt_Common_POVUIKit_Crosshair:PlayEffect(EffectName)
  if not self.CrosshairWidgetBP then
    _SP.Logger.LogWarn("lt_Common_POVUIKit_Crosshair:PlayEffect CrosshairWidgetBP is nil")
    return
  end
  if not self.CrosshairWidgetBP:IsValid() then
    _SP.Logger.LogWarn("lt_Common_POVUIKit_Crosshair:PlayEffect CrosshairWidgetBP is not valid")
    return
  end
  local Effect = self.CrosshairWidgetBP[EffectName]
  if not Effect then
    _SP.Logger.LogWarn("lt_Common_POVUIKit_Crosshair:PlayEffect %s not found", EffectName)
    return
  end
  self.CrosshairWidgetBP:PlayAnimation(Effect)
end

function lt_Common_POVUIKit_Crosshair:StopEffect(EffectName)
  if not self.CrosshairWidgetBP then
    return
  end
  local Effect = self.CrosshairWidgetBP[EffectName]
  if not Effect then
    return
  end
  self.CrosshairWidgetBP:StopAnimation(Effect)
end

function lt_Common_POVUIKit_Crosshair:IsEffectValid(EffectName)
  if not self.CrosshairWidgetBP then
    return false
  end
  if not self.CrosshairWidgetBP:IsValid() then
    return false
  end
  return self.CrosshairWidgetBP[EffectName] ~= nil
end

function lt_Common_POVUIKit_Crosshair:Show()
  if not self.bIsShow then
    self.bIsShow = true
    if self.CrosshairWidgetBP then
      self.CrosshairWidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      local CommonOut = self.CrosshairWidgetBP.Common_Out
      if CommonOut then
        self.CrosshairWidgetBP:StopAnimation(CommonOut)
      end
      local CommonIn = self.CrosshairWidgetBP.Common_In
      if CommonIn then
        self.CrosshairWidgetBP:PlayAnimation(CommonIn)
      else
        _SP.Logger.LogWarn("lt_Common_POVUIKit_Crosshair:Show Common_In not found")
      end
    end
  end
end

function lt_Common_POVUIKit_Crosshair:Hide()
  if self.bIsShow then
    self.bIsShow = false
    if self.CrosshairWidgetBP then
      local CommonIn = self.CrosshairWidgetBP.Common_In
      if CommonIn then
        self.CrosshairWidgetBP:StopAnimation(CommonIn)
      end
      local CommonOut = self.CrosshairWidgetBP.Common_Out
      if CommonOut then
        self.CrosshairWidgetBP:PlayAnimation(CommonOut)
        local AnimEndTime = CommonOut:GetEndTime()
        self.ViewModel:StartTimer_Callback(AnimEndTime, self, self.OnHideAnimationEnd, {})
      else
        _SP.Logger.LogWarn("lt_Common_POVUIKit_Crosshair:Hide Common_Out not found")
        self.CrosshairWidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
    end
  end
end

function lt_Common_POVUIKit_Crosshair:OnHideAnimationEnd()
  if self.CrosshairWidgetBP and self.CrosshairWidgetBP:IsValid() and not self.bIsShow then
    self.CrosshairWidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function lt_Common_POVUIKit_Crosshair:Reset()
  self.bIsShow = false
  if self.CrosshairWidgetBP then
    self.CrosshairWidgetBP:StopAllAnimations()
    self.CrosshairWidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function lt_Common_POVUIKit_Crosshair:OnDestruct()
  local POVUIKitSubModule = _SP.ModuleManager.CurrentModule.SubModules.POVUIKitSubModule
  if POVUIKitSubModule then
    local System = POVUIKitSubModule:GetSubModuleSystem("POVUIKitSystem")
    if System then
      System:ClearCrosshair()
    end
  end
  if self.CrosshairController then
    self.CrosshairController:OnDestruct()
    self.CrosshairController = nil
  end
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
  self.CrosshairWidgetBP = nil
  self.ParentController = nil
  self.ParentControllerWidgetBP = nil
  self.ParentTrackPanel = nil
  self.ViewModel = nil
  self.bIsShow = false
end

return lt_Common_POVUIKit_Crosshair
