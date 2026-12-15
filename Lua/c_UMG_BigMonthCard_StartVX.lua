local c_UMG_BigMonthCard_StartVX = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BigMonthCard_StartVX:OnInitialize()
  self._commonInEndDelegateID = self:RegisterCommonInAnimationEndDelegate(self, self.OnCommonInAnimationEnd)
  self.OpenBigMonthCardBindID = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.ED_OpenBigMonthCard, self, self.OnOpenBigMonthCard)
end

function c_UMG_BigMonthCard_StartVX:OnUnInitialize()
  if self._commonInEndDelegateID then
    self:UnRegisterCommonInAnimationEndDelegate(self._commonInEndDelegateID)
    self._commonInEndDelegateID = nil
  end
  if self.OpenBigMonthCardBindID then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OpenBigMonthCardBindID)
    self.OpenBigMonthCardBindID = nil
  end
end

function c_UMG_BigMonthCard_StartVX:OnShow()
end

function c_UMG_BigMonthCard_StartVX:OnHidden()
end

function c_UMG_BigMonthCard_StartVX:OnOpenBigMonthCard()
  self.ViewModel:OpenWidget("UMG_BigMonthCard")
  self:TryOpenBuyPage()
end

function c_UMG_BigMonthCard_StartVX:TryOpenBuyPage()
  local UISystem = self:GetSubModuleSystem("System")
  if UISystem and UISystem:ConsumeJumpToBuyPage() then
    UISystem:OpenBigMonthCardBuyUI(1)
  end
end

function c_UMG_BigMonthCard_StartVX:OnCommonInAnimationEnd()
  self.ViewModel:CloseWidget(self.WidgetName)
end

return c_UMG_BigMonthCard_StartVX
