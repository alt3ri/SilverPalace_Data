local lt_BW_InteractingCondition_UIAction = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_ConditionBase"):New()
local SubModuleConfig = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/SMC_BW_InteractingObject")

function lt_BW_InteractingCondition_UIAction:OnInitialize(ConditionConfig)
  self.ConfigDistance = ConditionConfig.ShowDistance
  self.ActionShowNameID = ConditionConfig.ActionShowNameID
  self.ActionIcon = ""
  self.bIsInDistance = false
  self.UIActionID = 0
  self.OwnerStateFlowItem:SetNeedTickDistanceToPlayer(true)
end

function lt_BW_InteractingCondition_UIAction:IsSpatialTickCondition()
  return true
end

function lt_BW_InteractingCondition_UIAction:GetSpatialTickDistance()
  return self.ConfigDistance
end

function lt_BW_InteractingCondition_UIAction:OnCoreTick()
  self:CheckIsInDistance()
end

function lt_BW_InteractingCondition_UIAction:CheckIsInDistance()
  local currentDistance = self:GetOwnerDistanceToPlayer()
  if currentDistance < 0 then
    return
  end
  if currentDistance <= self.ConfigDistance and self.bIsInDistance == false then
    self:OnEnterDistance()
    self.bIsInDistance = true
  elseif currentDistance > self.ConfigDistance and self.bIsInDistance == true then
    self:OnLeaveDistance()
    self.bIsInDistance = false
  end
end

function lt_BW_InteractingCondition_UIAction:OnConditionDeActive()
  if self.bIsInDistance then
    self:OnLeaveDistance()
    self.bIsInDistance = false
  end
end

function lt_BW_InteractingCondition_UIAction:OnEnterDistance()
  self.UIActionID = self.ParentSubModule:GetSubModuleSystem("UIActionSystem"):RegisterUIAction(self.InteractingInstanceID, self.ActionShowNameID, self.ActionIcon, _, self, self.OnUIActionExecute)
end

function lt_BW_InteractingCondition_UIAction:OnLeaveDistance()
  self.ParentSubModule:GetSubModuleSystem("UIActionSystem"):UnRegisterUIAction(self.InteractingInstanceID, self.UIActionID)
end

function lt_BW_InteractingCondition_UIAction:OnUIActionExecute()
  self:OnConditionFinish()
end

function lt_BW_InteractingCondition_UIAction:GetDistanceToPlayer()
end

function lt_BW_InteractingCondition_UIAction:OnUnInitialize()
  self.OwnerStateFlowItem:SetNeedTickDistanceToPlayer(false)
  if self.UIActionID ~= nil then
    self.ParentSubModule:GetSubModuleSystem("UIActionSystem"):UnRegisterUIAction(self.InteractingInstanceID, self.UIActionID)
  end
end

return lt_BW_InteractingCondition_UIAction
