local lt_BW_InteractingCondition_ConditionBase = {}
lt_BW_InteractingCondition_ConditionBase.ConditionState = 1

function lt_BW_InteractingCondition_ConditionBase:New(o)
  o = o or {}
  self.__index = self
  o.super = self
  setmetatable(o, self)
  return o
end

function lt_BW_InteractingCondition_ConditionBase:OnCreate(ConditionConfig, OwnerStateFlowItem, InteractingInstanceID, ConfigIndex)
  self.ConditionType = ConditionConfig.EnumType
  self.ConditionPriority = ConditionConfig.ConditionPriority
  self.OwnerStateFlowItem = OwnerStateFlowItem
  self.InteractingInstanceID = InteractingInstanceID
  self.ConfigIndex = ConfigIndex
  self.ConditionConfig = ConditionConfig
  self.InteractingConditionTypes = ConditionConfig.InteractingConditionTypes
end

function lt_BW_InteractingCondition_ConditionBase:OnInitialize_Base()
  self.ConditionState = self.ParentSubModule.SubModuleConfig.ConditionState.None
  self:OnInitialize(self.ConditionConfig)
  if self.OwnerStateFlowItem:IsActive() then
    self:SetConditionActive()
  else
    self:SetConditionDeActive()
  end
end

function lt_BW_InteractingCondition_ConditionBase:OnInitialize(ConditionConfig)
end

function lt_BW_InteractingCondition_ConditionBase:SetConditionActive()
  local ConditionState = self.ParentSubModule.SubModuleConfig.ConditionState
  if self.ConditionState == ConditionState.DeActive then
    self.ConditionState = ConditionState.Active
    self:OnConditionActive()
  elseif self.ConditionState == ConditionState.None then
    self.ConditionState = ConditionState.Active
    self:OnConditionActive()
  elseif self.ConditionState == ConditionState.Active then
  elseif self.ConditionState == ConditionState.Finish then
  end
end

function lt_BW_InteractingCondition_ConditionBase:OnConditionActive()
end

function lt_BW_InteractingCondition_ConditionBase:SetConditionDeActive()
  local ConditionState = self.ParentSubModule.SubModuleConfig.ConditionState
  if self.ConditionState == ConditionState.Active then
    self.ConditionState = ConditionState.DeActive
    self:OnConditionDeActive()
  elseif self.ConditionState == ConditionState.None then
    self.ConditionState = ConditionState.DeActive
    self:OnConditionDeActive()
  elseif self.ConditionState == ConditionState.DeActive then
  elseif self.ConditionState == ConditionState.Finish then
  end
end

function lt_BW_InteractingCondition_ConditionBase:OnConditionDeActive()
end

function lt_BW_InteractingCondition_ConditionBase:OnConditionFinish()
  local ConditionState = self.ParentSubModule.SubModuleConfig.ConditionState
  self.ConditionState = ConditionState.Finish
end

function lt_BW_InteractingCondition_ConditionBase:OnCoreTick()
end

function lt_BW_InteractingCondition_ConditionBase:NeedTick()
  return true
end

function lt_BW_InteractingCondition_ConditionBase:IsSpatialTickCondition()
  return false
end

function lt_BW_InteractingCondition_ConditionBase:GetSpatialTickDistance()
  return nil
end

function lt_BW_InteractingCondition_ConditionBase:IsLeaveRangeSpatialCondition()
  return false
end

function lt_BW_InteractingCondition_ConditionBase:GetOwnerDistanceToPlayer(RangeCheckType)
  if self.OwnerStateFlowItem == nil then
    return -1
  end
  return self.OwnerStateFlowItem:GetTickDistanceToPlayer(RangeCheckType)
end

function lt_BW_InteractingCondition_ConditionBase:OnUnInitialize_Base()
  self:OnUnInitialize()
  self.InteractiveSystem = nil
end

function lt_BW_InteractingCondition_ConditionBase:OnUnInitialize()
end

function lt_BW_InteractingCondition_ConditionBase:OnReceiveLogicEvent(LogicEventKey)
end

function lt_BW_InteractingCondition_ConditionBase:OnConditionBreak(...)
end

function lt_BW_InteractingCondition_ConditionBase:GetInteractiveSystem()
  if self.InteractiveSystem ~= nil then
    return self.InteractiveSystem
  end
  local FunctionalNPCModule = _SP.ModuleManager:GetSubModule("FunctionalNPCModule")
  if nil == FunctionalNPCModule then
    return nil
  end
  self.InteractiveSystem = FunctionalNPCModule:GetSubModuleSystem("InteractiveSystem")
  return self.InteractiveSystem
end

function lt_BW_InteractingCondition_ConditionBase:IsDisabledByConditionTypes()
  local InteractiveSystem = self:GetInteractiveSystem()
  local InteractiveProcessor = InteractiveSystem and InteractiveSystem.InteractiveProcessor or nil
  if nil == InteractiveProcessor then
    return false
  end
  return InteractiveProcessor:CheckDisabledByConditionTypes(self.InteractingConditionTypes, self.InteractingInstanceID)
end

function lt_BW_InteractingCondition_ConditionBase:CheckConditionPriority(CheckTargetCondition)
end

function lt_BW_InteractingCondition_ConditionBase:RefreshInteractingDebug_Base(bInShowDebug)
end

function lt_BW_InteractingCondition_ConditionBase:RefreshInteractingDebug_Initialize()
end

function lt_BW_InteractingCondition_ConditionBase:RefreshInteractingDebug_UnInitialize()
end

return lt_BW_InteractingCondition_ConditionBase
