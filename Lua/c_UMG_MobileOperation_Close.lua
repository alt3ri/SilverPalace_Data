local c_UMG_MobileOperation_Close = _SP.MakeClass("Module/CommonSubModule/SubModule_MobileOperation/Button/c_UMG_MobileOperation_Base")

function c_UMG_MobileOperation_Close:OnInitialize()
  self.FocusModule = self:GetOtherSubModule("FocusSubModule")
  self.InputSystemModule = self:GetOtherSubModule("InputSystem")
  self.MobileOperationSystem = self:GetSubModuleSystem("MobileOperation")
end

function c_UMG_MobileOperation_Close:OnUnInitialize()
end

function c_UMG_MobileOperation_Close:BindEvent_Button_OnPressed()
  if self.FocusModule and self.FocusModule:IsCaptureHolding() and self.InputSystemModule then
    self.InputSystemModule:SimulateLogicKeyInput(UE.ELogicKey.LK_Key_Mouse1)
    self.InputSystemModule:SimulateLogicKeyInput(UE.ELogicKey.LK_Key_Mouse1, 0, 0, true, UE.ESPInputTriggerType.Released)
    return
  end
  if self.MobileOperationSystem and self.MobileOperationSystem.CurMobileOperationType == _SP.DataManager.DataEnumTypeConfig.EMobileOperationType.ExitHook then
    self.InputSystemModule:SimulateLogicKeyInput(UE.ELogicKey.LK_Key_F)
    self.InputSystemModule:SimulateLogicKeyInput(UE.ELogicKey.LK_Key_F, 0, 0, true, UE.ESPInputTriggerType.Released)
  end
end

return c_UMG_MobileOperation_Close
