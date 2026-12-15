local c_UMG_MobileOperation_HorseInspect = _SP.MakeClass("Module/CommonSubModule/SubModule_MobileOperation/Button/c_UMG_MobileOperation_JoystickButton_Base")

function c_UMG_MobileOperation_HorseInspect:OnInitialize()
  self:OnInitialize_Base()
  self.InputSystemModule = self:GetOtherSubModule("InputSystem")
  self.bInCloselyObserveState = false
end

function c_UMG_MobileOperation_HorseInspect:OnUnInitialize()
  self:StopCloselyObserve()
  self:OnUnInitialize_Base()
end

function c_UMG_MobileOperation_HorseInspect:OnShow()
end

function c_UMG_MobileOperation_HorseInspect:OnHidden()
  self:StopCloselyObserve()
end

function c_UMG_MobileOperation_HorseInspect:OnTouchedStart()
  self:StartCloselyObserve()
end

function c_UMG_MobileOperation_HorseInspect:OnTouchedEnd()
  self:StopCloselyObserve()
end

function c_UMG_MobileOperation_HorseInspect:NotifyParentShownChanged(bIsShow)
  if not bIsShow then
    self:StopCloselyObserve()
  end
  if not self.WidgetBP.GenericTouchWidget then
    return
  end
  if bIsShow then
    self.WidgetBP.GenericTouchWidget:OnParentVisibilityChanged(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self.WidgetBP.GenericTouchWidget:OnParentVisibilityChanged(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_MobileOperation_HorseInspect:StartCloselyObserve()
  if self.bInCloselyObserveState then
    return
  end
  self.bInCloselyObserveState = true
  self:SetShowSkillsButton(true)
  if self.InputSystemModule then
    self.InputSystemModule:SimulateLogicKeyInput(UE.ELogicKey.LK_Key_Mouse2)
  end
end

function c_UMG_MobileOperation_HorseInspect:StopCloselyObserve()
  if not self.bInCloselyObserveState then
    return
  end
  self.bInCloselyObserveState = false
  self:SetShowSkillsButton(false)
  if self.InputSystemModule then
    self.InputSystemModule:SimulateLogicKeyInput(UE.ELogicKey.LK_Key_Mouse2, 1, 1, true, UE.ESPInputTriggerType.Released)
  end
end

return c_UMG_MobileOperation_HorseInspect
