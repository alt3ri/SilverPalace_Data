local c_UMG_BigMonthCard_SecondVX = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BigMonthCard_SecondVX:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {}
  self._commonInEndDelegateID = self:RegisterCommonInAnimationEndDelegate(self, self.OnCommonInAnimationEnd)
  self.OpenBigMonthCardBindID = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.ED_OpenBigMonthCard, self, self.OnOpenBigMonthCard)
end

function c_UMG_BigMonthCard_SecondVX:OnUnInitialize()
  if self.OpenBigMonthCardBindID then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OpenBigMonthCardBindID)
    self.OpenBigMonthCardBindID = nil
  end
end

function c_UMG_BigMonthCard_SecondVX:OnShow()
end

function c_UMG_BigMonthCard_SecondVX:OnHidden()
end

function c_UMG_BigMonthCard_SecondVX:OnOpenBigMonthCard()
  self.ViewModel:OpenWidget("UMG_BigMonthCard")
  self:TryOpenBuyPage()
end

function c_UMG_BigMonthCard_SecondVX:TryOpenBuyPage()
  local UISystem = self:GetSubModuleSystem("System")
  if UISystem and UISystem:ConsumeJumpToBuyPage() then
    UISystem:OpenBigMonthCardBuyUI(1)
  end
end

function c_UMG_BigMonthCard_SecondVX:OnCommonInAnimationEnd()
  self.ViewModel:CloseWidget(self.WidgetName)
end

return c_UMG_BigMonthCard_SecondVX
