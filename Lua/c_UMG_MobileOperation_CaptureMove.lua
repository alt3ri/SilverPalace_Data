local c_UMG_MobileOperation_CaptureMove = _SP.MakeClass("Module/CommonSubModule/SubModule_MobileOperation/Button/c_UMG_MobileOperation_Base")

function c_UMG_MobileOperation_CaptureMove:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {}
  self.SimulateLogicKey_Top = UE.ELogicKey.LK_Gamepad_D_Up
  self.SimulateLogicKey_Bottom = UE.ELogicKey.LK_Gamepad_D_Down
  self.InputSystemModule = self:GetOtherSubModule("InputSystem")
  self.bPressTop = false
  self.bPressBottom = false
  self.HandleList = {}
  if self.WidgetBP.OnAreaEnter then
    self.HandleList[#self.HandleList + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.OnAreaEnter, self, self.OnAreaEnter)
  end
  if self.WidgetBP.OnAreaLeave then
    self.HandleList[#self.HandleList + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.OnAreaLeave, self, self.OnAreaLeave)
  end
end

function c_UMG_MobileOperation_CaptureMove:OnUnInitialize()
  self:StopSimulateInput()
end

function c_UMG_MobileOperation_CaptureMove:OnShow()
end

function c_UMG_MobileOperation_CaptureMove:OnHidden()
  self:StopSimulateInput()
end

function c_UMG_MobileOperation_CaptureMove:NotifyParentShownChanged(bIsShow)
  if not bIsShow then
    self:StopSimulateInput()
  end
end

function c_UMG_MobileOperation_CaptureMove:OnAreaEnter()
  local AreaName = self.WidgetBP.AreaName
  if not AreaName then
    return
  end
  if "Top" == AreaName then
    self:SimulatePressTop(true)
  elseif "Bottom" == AreaName then
    self:SimulatePressBottom(true)
  end
end

function c_UMG_MobileOperation_CaptureMove:OnAreaLeave()
  local AreaName = self.WidgetBP.AreaName
  if not AreaName then
    return
  end
  if "Top" == AreaName then
    self:SimulatePressTop(false)
  elseif "Bottom" == AreaName then
    self:SimulatePressBottom(false)
  end
end

function c_UMG_MobileOperation_CaptureMove:StopSimulateInput()
  if self.bPressTop then
    self.bPressTop = false
    self:SimpleSimulateLogicKeyInput(self.SimulateLogicKey_Top, false)
  end
  if self.bPressBottom then
    self.bPressBottom = false
    self:SimpleSimulateLogicKeyInput(self.SimulateLogicKey_Bottom, false)
  end
end

function c_UMG_MobileOperation_CaptureMove:NotifyParentShownChanged(bIsShow)
  if not bIsShow then
    self:StopSimulateInput()
  end
end

function c_UMG_MobileOperation_CaptureMove:SimulatePressTop(bIsPress)
  self.bPressTop = bIsPress
  self:SimpleSimulateLogicKeyInput(self.SimulateLogicKey_Top, bIsPress)
end

function c_UMG_MobileOperation_CaptureMove:SimulatePressBottom(bIsPress)
  self.bPressBottom = bIsPress
  self:SimpleSimulateLogicKeyInput(self.SimulateLogicKey_Bottom, bIsPress)
end

function c_UMG_MobileOperation_CaptureMove:SimpleSimulateLogicKeyInput(ELogicKey, bIsPress)
  if self.InputSystemModule then
    local InputTriggerType = UE.ESPInputTriggerType.Pressed
    if not bIsPress then
      InputTriggerType = UE.ESPInputTriggerType.Released
    end
    self.InputSystemModule:SimulateLogicKeyInput(ELogicKey, 0, 0, true, InputTriggerType)
  end
end

return c_UMG_MobileOperation_CaptureMove
