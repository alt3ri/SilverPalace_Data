local lt_CSM_PUI_OperationUIControllerBase = {}

function lt_CSM_PUI_OperationUIControllerBase:SetOperationOnKeyboard(InOperationList)
  self.OperationList_Keyboard = InOperationList or {}
  self:UpdateOperationOnKeyboard()
end

function lt_CSM_PUI_OperationUIControllerBase:SetOperationOnGamepad(InOperationList)
  self.OperationList_Gamepad = InOperationList or {}
  self:UpdateOperationOnGamepad()
end

function lt_CSM_PUI_OperationUIControllerBase:Release()
  self.OperationTipSystem:ClearOperationUIControllerByID(self.ID)
end

function lt_CSM_PUI_OperationUIControllerBase:UpdateOperationOnKeyboard()
end

function lt_CSM_PUI_OperationUIControllerBase:UpdateOperationOnGamepad()
end

function lt_CSM_PUI_OperationUIControllerBase:OnInputDeviceChanged(InputDeviceType)
end

function lt_CSM_PUI_OperationUIControllerBase:OnConstruct_Extend(...)
end

function lt_CSM_PUI_OperationUIControllerBase:OnDestruct_Extend()
end

function lt_CSM_PUI_OperationUIControllerBase:OnConstruct(WidgetBP, ID, OperationTipSystem, PoolHandle, ...)
  self.WidgetBP = WidgetBP
  self.PoolHandle = PoolHandle
  self.ID = ID
  self.OperationTipSystem = OperationTipSystem
  self.OperationList_Keyboard = {}
  self.OperationList_Gamepad = {}
  self:OnConstruct_Extend(...)
end

function lt_CSM_PUI_OperationUIControllerBase:OnDestruct()
  self:OnDestruct_Extend()
  if self.PoolHandle and self.WidgetBP then
    self.PoolHandle:Push(self.WidgetBP)
  end
  self.PoolHandle = nil
  self.WidgetBP = nil
end

return lt_CSM_PUI_OperationUIControllerBase
