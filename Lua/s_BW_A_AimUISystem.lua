local s_BW_A_AimUISystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_BW_A_AimUISystem:OnConstruct(waitingList)
end

function s_BW_A_AimUISystem:OnInitialize(waitingList)
  local FocusModule = self:GetOtherSubModule("FocusSubModule")
  if FocusModule then
    self.OnAbsorbStateChangeHandle = FocusModule:RegisterOnAbsorbStateChanged(self, self.OnAbsorbStateChange)
    self.OnCaptureStateChangeHandle = FocusModule:RegisterOnCaptureStateChanged(self, self.OnCaptureStateChange)
    if FocusModule:IsAbsorbing() then
      self:OnAbsorbStateChange(true)
    end
  end
end

function s_BW_A_AimUISystem:OnUnInitialize()
  local FocusModule = self:GetOtherSubModule("FocusSubModule")
  if FocusModule then
    if self.OnAbsorbStateChangeHandle then
      FocusModule:UnRegisterOnAbsorbStateChanged(self.OnAbsorbStateChangeHandle)
      self.OnAbsorbStateChangeHandle = nil
    end
    if self.OnCaptureStateChangeHandle then
      FocusModule:UnRegisterOnCaptureStateChanged(self.OnCaptureStateChangeHandle)
      self.OnCaptureStateChangeHandle = nil
    end
  end
end

function s_BW_A_AimUISystem:OnInitializeNetworkData(waitingList)
end

function s_BW_A_AimUISystem:OnActive()
  local CommonUISubModule = self:GetOtherSubModule("CommonUISubModule")
  if CommonUISubModule then
    self.OperationTipController = CommonUISubModule:GetOperationTipController("Absorb")
  end
  self:InitMobileOperationController()
end

function s_BW_A_AimUISystem:OnClear(waitingList)
  if self.OperationTipController then
    self.OperationTipController:Release()
    self.OperationTipController = nil
  end
  self:UnInitMobileOperationController()
end

function s_BW_A_AimUISystem:OnAbsorbStateChange(bInAbsorbState)
  if self.OperationTipController then
    if bInAbsorbState then
      self.OperationTipController:SetOperationType(_SP.DataManager.DataEnumTypeConfig.OperationType.Absorb)
      self.OperationTipController:Activate()
    else
      self.OperationTipController:DeActivate()
    end
  end
  if self.MobileOperationController then
    if bInAbsorbState then
      self.MobileOperationController:SetMobileOperationType(_SP.DataManager.DataEnumTypeConfig.EMobileOperationType.Absorb)
      self.MobileOperationController:Activate()
    else
      self.MobileOperationController:DeActivate()
    end
  end
end

function s_BW_A_AimUISystem:OnCaptureStateChange(bInCaptureState, ShouldKeepHolding)
  if bInCaptureState then
    if self.OperationTipController then
      if ShouldKeepHolding then
        self.OperationTipController:SetOperationType(_SP.DataManager.DataEnumTypeConfig.OperationType.CaptureNoExit)
      else
        self.OperationTipController:SetOperationType(_SP.DataManager.DataEnumTypeConfig.OperationType.Capture)
      end
      self.OperationTipController:Activate()
    end
    if self.MobileOperationController then
      if ShouldKeepHolding then
        self.MobileOperationController:SetMobileOperationType(_SP.DataManager.DataEnumTypeConfig.EMobileOperationType.CaptureNoExit)
      else
        self.MobileOperationController:SetMobileOperationType(_SP.DataManager.DataEnumTypeConfig.EMobileOperationType.Capture)
      end
      self.MobileOperationController:Activate()
    end
  else
    if self.OperationTipController then
      self.OperationTipController:DeActivate()
    end
    if self.MobileOperationController then
      self.MobileOperationController:DeActivate()
    end
  end
end

function s_BW_A_AimUISystem:InitMobileOperationController()
  local MobileOperationModule = self:GetOtherSubModule("MobileOperation")
  if not MobileOperationModule then
    return
  end
  self.MobileOperationController = MobileOperationModule:GetMobileOperationController("Absorb", {
    _SP.DataManager.DataEnumTypeConfig.EMobileOperationType.Absorb,
    _SP.DataManager.DataEnumTypeConfig.EMobileOperationType.Capture
  })
end

function s_BW_A_AimUISystem:UnInitMobileOperationController()
  if self.MobileOperationController then
    self.MobileOperationController:Release()
    self.MobileOperationController = nil
  end
end

return s_BW_A_AimUISystem
