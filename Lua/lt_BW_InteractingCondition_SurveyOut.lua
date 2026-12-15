local lt_BW_InteractingCondition_SurveyOut = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_ConditionBase"):New()
local SubModuleConfig = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/SMC_BW_InteractingObject")

function lt_BW_InteractingCondition_SurveyOut:OnInitialize(ConditionConfig)
end

function lt_BW_InteractingCondition_SurveyOut:OnCoreTick()
  if self.OwnerStateFlowItem.bIsSurveyed == false and self.ConditionState == SubModuleConfig.ConditionState.Active then
    self:OnConditionFinish()
  end
end

function lt_BW_InteractingCondition_SurveyOut:NeedTick()
  return false
end

function lt_BW_InteractingCondition_SurveyOut:OnConditionActive()
  self:OnCoreTick()
end

function lt_BW_InteractingCondition_SurveyOut:OnSurveyOn(Distance)
  self.ConditionState = SubModuleConfig.ConditionState.Active
end

function lt_BW_InteractingCondition_SurveyOut:OnSurveyOut()
  self:OnConditionFinish()
end

function lt_BW_InteractingCondition_SurveyOut:RefreshInteractingDebug_Initialize()
end

function lt_BW_InteractingCondition_SurveyOut:RefreshInteractingDebug_UnInitialize()
end

return lt_BW_InteractingCondition_SurveyOut
