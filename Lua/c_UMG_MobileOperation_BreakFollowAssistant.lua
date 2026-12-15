local c_UMG_MobileOperation_BreakFollowAssistant = _SP.MakeClass("Module/CommonSubModule/SubModule_MobileOperation/Button/c_UMG_MobileOperation_Base")

function c_UMG_MobileOperation_BreakFollowAssistant:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {}
  self.InputSystemModule = self:GetOtherSubModule("InputSystem")
  self.RomanticDateModule = self:GetOtherSubModule("RomanticDate")
  if self.WidgetBP.Skills_Button and self.WidgetBP.Skills_Button.Button_HeadItem then
    _SP.Logger.LogWithGFrameNumber("c_UMG_MobileOperation_BreakFollowAssistant:OnInitialize bind Click")
    self.TouchEventBindID = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Skills_Button.Button_HeadItem.OnClicked, self, self.BindEvent_BtnClickArea_OnPressed)
  end
  if self.WidgetBP.GenericTouchWidget then
    self.WidgetBP.GenericTouchWidget:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_MobileOperation_BreakFollowAssistant:OnUnInitialize()
  if self.TouchEventBindID then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TouchEventBindID)
    self.TouchEventBindID = nil
  end
end

function c_UMG_MobileOperation_BreakFollowAssistant:BindEvent_BtnClickArea_OnPressed()
  _SP.Logger.LogWithGFrameNumber("c_UMG_MobileOperation_BreakFollowAssistant:BindEvent_BtnClickArea_OnPressed")
  if self.RomanticDateModule then
    self.RomanticDateModule:StopRomanticDateAction()
  end
end

return c_UMG_MobileOperation_BreakFollowAssistant
