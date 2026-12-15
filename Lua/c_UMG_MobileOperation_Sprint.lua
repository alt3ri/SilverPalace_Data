local c_UMG_MobileOperation_Sprint = _SP.MakeClass("Module/CommonSubModule/SubModule_MobileOperation/Button/c_UMG_MobileOperation_ComboButton_Base")

function c_UMG_MobileOperation_Sprint:OnInitialize()
  self.MobileOperationDefaultDispatcher = self:GetSubModuleSystem("MobileOperationDefaultDispatcher")
  if self.MobileOperationDefaultDispatcher then
    self.OnCurMoveStateChangeHandle = self.MobileOperationDefaultDispatcher:RegisterOnCurMoveStateChange(self, self.OnCurMoveStateChange)
  end
end

function c_UMG_MobileOperation_Sprint:OnUnInitialize()
  if self.OnCurMoveStateChangeHandle then
    self.MobileOperationDefaultDispatcher:UnRegisterOnCurMoveStateChange(self.OnCurMoveStateChangeHandle)
    self.OnCurMoveStateChangeHandle = nil
  end
end

function c_UMG_MobileOperation_Sprint:OnCurMoveStateChange(OldMoveState, NewMoveState)
  if OldMoveState == UE.ESPMoveState.Sprint then
    self:SetIsActive(false)
  end
  if NewMoveState == UE.ESPMoveState.Sprint then
    self:SetIsActive(true)
  end
end

return c_UMG_MobileOperation_Sprint
