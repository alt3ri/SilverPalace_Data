local c_UMG_MobileOperation_EnterFlyHorse = _SP.MakeClass("Module/CommonSubModule/SubModule_MobileOperation/Button/c_UMG_MobileOperation_ComboButton_Base")

function c_UMG_MobileOperation_EnterFlyHorse:OnInitialize()
  self.MobileOperationDefaultDispatcher = self:GetSubModuleSystem("MobileOperationDefaultDispatcher")
  if self.MobileOperationDefaultDispatcher then
    self.OnCanEnterFlyingHorseChangeHandle = self.MobileOperationDefaultDispatcher:RegisterOnCanEnterFlyingHorseChange(self, self.OnCanEnterFlyingHorseChange)
  end
end

function c_UMG_MobileOperation_EnterFlyHorse:OnUnInitialize()
  if self.OnCanEnterFlyingHorseChangeHandle then
    self.MobileOperationDefaultDispatcher:UnRegisterOnCanEnterFlyingHorseChange(self.OnCanEnterFlyingHorseChangeHandle)
    self.OnCanEnterFlyingHorseChangeHandle = nil
  end
end

function c_UMG_MobileOperation_EnterFlyHorse:OnCanEnterFlyingHorseChange(CanEnterFlyingHorse)
  if CanEnterFlyingHorse then
    self:TryOpenWidget()
    self:SetIsCombo(true)
  else
    self:SetIsCombo(false)
    self.ViewModel:CloseWidget(self.WidgetName)
  end
end

function c_UMG_MobileOperation_EnterFlyHorse:ShouldOpenWidget()
  return self.MobileOperationDefaultDispatcher.CanEnterFlyingHorse
end

return c_UMG_MobileOperation_EnterFlyHorse
