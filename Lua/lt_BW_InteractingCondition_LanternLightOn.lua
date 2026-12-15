local lt_BW_InteractingCondition_LanternLightOn = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_ConditionBase"):New()
local SubModuleConfig = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/SMC_BW_InteractingObject")

function lt_BW_InteractingCondition_LanternLightOn:OnInitialize(ConditionConfig)
  self.LightOnTime = ConditionConfig.LightOnTime or 0
  self.IsInTransition = false
  self.TransitionStartTime = 0.0
end

function lt_BW_InteractingCondition_LanternLightOn:OnConditionActive()
  self.ParentSubModule:GetSubModuleSystem("StateFlowSystem"):RegisterLanternLightCondition(self.InteractingInstanceID, self)
end

function lt_BW_InteractingCondition_LanternLightOn:OnConditionDeActive()
  self.ParentSubModule:GetSubModuleSystem("StateFlowSystem"):UnregisterLanternLightCondition(self.InteractingInstanceID)
end

function lt_BW_InteractingCondition_LanternLightOn:OnLanternLightIn()
  local TransitionType = SubModuleConfig.LanternLightTransitionType
  if self.LightOnTime <= 0.001 then
    self:LanternLightSuccess()
    return TransitionType.LightOnSuccess, 1.0
  end
  if self.IsInTransition == false then
    self.TransitionStartTime = UE.USPGlobalTimeSystem.GetSPGameTime()
    self.IsInTransition = true
    return TransitionType.InLightTransition, 0
  else
    local CurrentTime = UE.USPGlobalTimeSystem.GetSPGameTime()
    local Duration = CurrentTime - self.TransitionStartTime
    if Duration > self.LightOnTime then
      self:LanternLightSuccess()
      return TransitionType.LightOnSuccess, 1.0
    end
    return TransitionType.InLightTransition, Duration / self.LightOnTime
  end
end

function lt_BW_InteractingCondition_LanternLightOn:OnLanternLightOut()
  self.IsInTransition = false
  self.TransitionStartTime = 0.0
end

function lt_BW_InteractingCondition_LanternLightOn:LanternLightSuccess()
  self.IsInTransition = false
  self.TransitionStartTime = 0.0
  self:OnConditionFinish()
end

function lt_BW_InteractingCondition_LanternLightOn:OnCoreTick()
  if self.OwnerStateFlowItem.bIsLanternLit == true and self.ConditionState == SubModuleConfig.ConditionState.Active then
    self:OnConditionFinish()
  end
end

return lt_BW_InteractingCondition_LanternLightOn
