local lt_Common_TaskSystem_Action_LeavePOIRegionTransmit = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_LeavePOIRegionTransmit:OnConstruct_CallFromBase(ActionConfig)
  local POITaskIDNum = tonumber(ActionConfig.client_param1)
  if nil == POITaskIDNum then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_LeavePOIRegionTransmit: invalid client_param1: %s", tostring(ActionConfig.client_param1))
  else
    self.POITaskID = math.floor(POITaskIDNum)
  end
  local PositionParamList = _SP.SPUtil.split(ActionConfig.client_param2 or "", ",")
  if nil == PositionParamList or 3 ~= #PositionParamList then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_LeavePOIRegionTransmit: invalid client_param2: %s", tostring(ActionConfig.client_param2))
  else
    local PositionX = tonumber(PositionParamList[1])
    local PositionY = tonumber(PositionParamList[2])
    local PositionZ = tonumber(PositionParamList[3])
    if nil == PositionX or nil == PositionY or nil == PositionZ then
      self:LevelActionLogWarn("lt_Common_TaskSystem_Action_LeavePOIRegionTransmit: invalid position: %s", tostring(ActionConfig.client_param2))
    else
      self.TargetPosition = _SP.BaseType.FVector:new(PositionX, PositionY, PositionZ)
    end
  end
  local RotationParamList = _SP.SPUtil.split(ActionConfig.client_param3 or "", ",")
  if nil == RotationParamList or 3 ~= #RotationParamList then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_LeavePOIRegionTransmit: invalid client_param3: %s", tostring(ActionConfig.client_param3))
  else
    local RotationPitch = tonumber(RotationParamList[1])
    local RotationYaw = tonumber(RotationParamList[2])
    local RotationRoll = tonumber(RotationParamList[3])
    if nil == RotationPitch or nil == RotationYaw or nil == RotationRoll then
      self:LevelActionLogWarn("lt_Common_TaskSystem_Action_LeavePOIRegionTransmit: invalid rotation: %s", tostring(ActionConfig.client_param3))
    else
      self.TargetRotation = _SP.BaseType.FRotator:new(RotationPitch, RotationYaw, RotationRoll)
    end
  end
end

function lt_Common_TaskSystem_Action_LeavePOIRegionTransmit:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_LeavePOIRegionTransmit:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_LeavePOIRegionTransmit:StartAction_CallFromBase(...)
  if self.POITaskID == nil or nil == self.TargetPosition or nil == self.TargetRotation then
    return
  end
  self.LocationPointModule = self.ParentSubModule:GetOtherSubModule("LocationPointModule")
  if nil == self.LocationPointModule then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_LeavePOIRegionTransmit: LocationPointModule is nil")
    return
  end
  self.bWaitForPOIEnter = self.LocationPointModule:IsInPOITaskRegion(self.POITaskID) ~= true
  self.ChangePOITaskHandle = self.LocationPointModule:RegisterPOITaskRegionStateChangeDelegate(self, self.OnPOITaskRegionStateChanged)
end

function lt_Common_TaskSystem_Action_LeavePOIRegionTransmit:OnPOITaskRegionStateChanged(bActive, POITaskID)
  if POITaskID ~= self.POITaskID then
    return
  end
  if self.bWaitForPOIEnter then
    if true ~= bActive then
      return
    end
    self.bWaitForPOIEnter = false
    return
  end
  if false ~= bActive then
    return
  end
  self:UnregisterPOITaskRegionDelegate()
  self.TransmitModule = self.ParentSubModule:GetOtherSubModule("TransmitSystem")
  if self.TransmitModule == nil then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_LeavePOIRegionTransmit: TransmitSystem is nil")
    return
  end
  local TransmitTransform = _SP.TypeConversion.NewTransform(self.TargetPosition, self.TargetRotation)
  self.TransmitModule:TransmitByTransform(TransmitTransform)
end

function lt_Common_TaskSystem_Action_LeavePOIRegionTransmit:UnregisterPOITaskRegionDelegate()
  if self.ChangePOITaskHandle ~= nil then
    if nil ~= self.LocationPointModule then
      self.LocationPointModule:UnregisterPOITaskRegionStateChangeDelegate(self.ChangePOITaskHandle)
    end
    self.ChangePOITaskHandle = nil
  end
end

function lt_Common_TaskSystem_Action_LeavePOIRegionTransmit:OnUnInitialize_CallFromBase()
  self:UnregisterPOITaskRegionDelegate()
  self.LocationPointModule = nil
  self.TransmitModule = nil
end

return lt_Common_TaskSystem_Action_LeavePOIRegionTransmit
