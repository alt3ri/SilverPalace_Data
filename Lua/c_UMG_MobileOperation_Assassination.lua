local c_UMG_MobileOperation_Assassination = _SP.MakeClass("Module/CommonSubModule/SubModule_MobileOperation/Button/c_UMG_MobileOperation_Base")

function c_UMG_MobileOperation_Assassination:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {}
  self.InputSystemModule = self:GetOtherSubModule("InputSystem")
  if self.WidgetBP.Skills_Button then
    self.TouchEventBindID = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Skills_Button.Button_HeadItem.OnClicked, self, self.OnSkillButtonTouched)
  end
end

function c_UMG_MobileOperation_Assassination:OnUnInitialize()
  if self.TouchEventBindID then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TouchEventBindID)
  end
end

function c_UMG_MobileOperation_Assassination:OnSkillButtonTouched()
  if self.InputSystemModule then
    _SP.Logger.Log("c_UMG_MobileOperation_Assassination:OnSkillButtonTouched")
    self.InputSystemModule:SimulateLogicKeyInput(_SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_F)
  end
end

return c_UMG_MobileOperation_Assassination
