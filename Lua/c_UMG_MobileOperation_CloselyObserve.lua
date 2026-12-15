local c_UMG_MobileOperation_CloselyObserve = _SP.MakeClass("Module/CommonSubModule/SubModule_MobileOperation/Button/c_UMG_MobileOperation_JoystickButton_Base")

function c_UMG_MobileOperation_CloselyObserve:OnInitialize()
  self:OnInitialize_Base()
  self.InputSystemModule = self:GetOtherSubModule("InputSystem")
  self.bShouldShow = false
  self.bInCloselyObserveState = false
  self.MobileOperationDefaultDispatcher = self:GetSubModuleSystem("MobileOperationDefaultDispatcher")
  if self.MobileOperationDefaultDispatcher then
    self.OnObserveCameraActiveChangeHandle = self.MobileOperationDefaultDispatcher:RegisterOnObserveCameraActiveChange(self, self.OnShowCloselyObserve)
  end
end

function c_UMG_MobileOperation_CloselyObserve:OnUnInitialize()
  if self.OnObserveCameraActiveChangeHandle then
    self.MobileOperationDefaultDispatcher:UnRegisterOnObserveCameraActiveChange(self.OnObserveCameraActiveChangeHandle)
    self.OnObserveCameraActiveChangeHandle = nil
  end
  self:StopCloselyObserve()
  self:OnUnInitialize_Base()
end

function c_UMG_MobileOperation_CloselyObserve:OnShow()
end

function c_UMG_MobileOperation_CloselyObserve:OnHidden()
  self:StopCloselyObserve()
end

function c_UMG_MobileOperation_CloselyObserve:OnTouchedStart()
  self:StartCloselyObserve()
end

function c_UMG_MobileOperation_CloselyObserve:OnTouchedEnd()
  self:StopCloselyObserve()
end

function c_UMG_MobileOperation_CloselyObserve:OnShowCloselyObserve(bIsShow)
  self.bShouldShow = bIsShow
  if self.bShouldShow then
    self:TryOpenWidget()
  else
    self.ViewModel:CloseWidget(self.WidgetName)
  end
end

function c_UMG_MobileOperation_CloselyObserve:ShouldOpenWidget()
  return self.bShouldShow
end

function c_UMG_MobileOperation_CloselyObserve:NotifyParentShownChanged(bIsShow)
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

function c_UMG_MobileOperation_CloselyObserve:StartCloselyObserve()
  if self.bInCloselyObserveState then
    return
  end
  self.bInCloselyObserveState = true
  self:SetShowSkillsButton(true)
  if self.InputSystemModule then
    self.InputSystemModule:SimulateLogicKeyInput(UE.ELogicKey.LK_Key_Mouse2)
  end
end

function c_UMG_MobileOperation_CloselyObserve:StopCloselyObserve()
  if not self.bInCloselyObserveState then
    return
  end
  self.bInCloselyObserveState = false
  self:SetShowSkillsButton(false)
  if self.InputSystemModule then
    self.InputSystemModule:SimulateLogicKeyInput(UE.ELogicKey.LK_Key_Mouse2, 1, 1, true, UE.ESPInputTriggerType.Released)
  end
end

return c_UMG_MobileOperation_CloselyObserve
