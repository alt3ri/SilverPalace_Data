local lt_BW_InteractingCondition_SurveyOn = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_ConditionBase"):New()
local SubModuleConfig = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/SMC_BW_InteractingObject")

function lt_BW_InteractingCondition_SurveyOn:OnInitialize(ConditionConfig)
  self.SurveyDistance = ConditionConfig.SurveyDistance
  if self.SurveyDistance <= 0 then
    self.SurveyDistance = 500
  end
  self.ParentSubModule:GetSubModuleSystem("StateFlowSystem"):SetSurveyDistance(self.SurveyDistance)
  self.SurveyTime = ConditionConfig.SurveyTime
  self.IsInTransition = false
  self.TransitionStartTime = 0.0
end

function lt_BW_InteractingCondition_SurveyOn:OnCoreTick()
  if self.OwnerStateFlowItem.bIsSurveyed == true and self.ConditionState == SubModuleConfig.ConditionState.Active then
    self:OnConditionFinish()
  end
end

function lt_BW_InteractingCondition_SurveyOn:OnSurveyOn(Distance)
  local TransitionType = SubModuleConfig.SurveyTransitionType
  if Distance > self.SurveyDistance then
    self.IsInTransition = false
    self.TransitionStartTime = 0.0
    return TransitionType.None, 0.0
  end
  if self.SurveyTime <= 0.001 then
    self:SurveySuccess()
    return TransitionType.SurveySuccess, 1.0
  end
  if self.IsInTransition == false then
    self.TransitionStartTime = UE.USPGlobalTimeSystem.GetSPGameTime()
    self.IsInTransition = true
    return TransitionType.InSurveyTransition, 0
  else
    local CurrentTime = UE.USPGlobalTimeSystem.GetSPGameTime()
    local Duration = CurrentTime - self.TransitionStartTime
    if Duration > self.SurveyTime then
      self:SurveySuccess()
      return TransitionType.SurveySuccess, 1.0
    end
    return TransitionType.InSurveyTransition, Duration / self.SurveyTime
  end
end

function lt_BW_InteractingCondition_SurveyOn:OnSurveyOut()
  self.ConditionState = SubModuleConfig.ConditionState.Active
  self.IsInTransition = false
  self.TransitionStartTime = 0.0
end

function lt_BW_InteractingCondition_SurveyOn:SurveySuccess()
  self.IsInTransition = false
  self.TransitionStartTime = 0.0
  self:OnConditionFinish()
end

function lt_BW_InteractingCondition_SurveyOn:RefreshInteractingDebug_Initialize()
end

function lt_BW_InteractingCondition_SurveyOn:RefreshInteractingDebug_UnInitialize()
end

return lt_BW_InteractingCondition_SurveyOn
