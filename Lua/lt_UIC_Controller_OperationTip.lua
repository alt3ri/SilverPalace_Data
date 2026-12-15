local lt_UIC_Controller_OperationTip = {}

function lt_UIC_Controller_OperationTip:OnConstruct(OperationTipSystem, DelegateID, Tag)
  self.OperationTipSystem = OperationTipSystem
  self.DelegateID = DelegateID
  self.Tag = Tag
  self.OperationType = _SP.DataManager.DataEnumTypeConfig.OperationType.Empty
  self.bActive = false
end

function lt_UIC_Controller_OperationTip:OnDestruct()
end

function lt_UIC_Controller_OperationTip:SetOperationType(OperationType)
  if not OperationType then
    return
  end
  self.OperationType = OperationType
  self.OperationTipSystem:SetOperationTypeByDelegateID(self.DelegateID, OperationType)
end

function lt_UIC_Controller_OperationTip:Activate()
  if self.bActive then
    return
  end
  self.bActive = true
  self.OperationTipSystem:ActiveControllerByDelegateID(self.DelegateID)
end

function lt_UIC_Controller_OperationTip:DeActivate()
  if not self.bActive then
    return
  end
  self.bActive = false
  self.OperationTipSystem:DeActivateControllerByDelegateID(self.DelegateID)
end

function lt_UIC_Controller_OperationTip:Release()
  self.OperationTipSystem:ReleaseControllerByDelegateID(self.DelegateID)
end

return lt_UIC_Controller_OperationTip
