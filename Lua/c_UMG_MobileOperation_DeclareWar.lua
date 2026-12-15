local c_UMG_MobileOperation_DeclareWar = _SP.MakeClass("Module/CommonSubModule/SubModule_MobileOperation/Button/c_UMG_MobileOperation_Base")

function c_UMG_MobileOperation_DeclareWar:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {}
  self.InputSystemModule = self:GetOtherSubModule("InputSystem")
end

function c_UMG_MobileOperation_DeclareWar:OnUnInitialize()
end

function c_UMG_MobileOperation_DeclareWar:BindEvent_BtnClickArea_OnPressed()
  if self.InputSystemModule then
    self.InputSystemModule:SimulateLogicKeyInput(UE.ELogicKey.LK_Key_Mouse0)
    self.InputSystemModule:SimulateLogicKeyInput(UE.ELogicKey.LK_Key_Mouse0, 1, 1, true, UE.ESPInputTriggerType.Released)
  end
end

return c_UMG_MobileOperation_DeclareWar
