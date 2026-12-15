local lt_BW_InteractingCondition_Observe = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_ConditionBase"):New()
local SubModuleConfig = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/SMC_BW_InteractingObject")

function lt_BW_InteractingCondition_Observe:OnInitialize(ConditionConfig)
  self.FocusedOnTime = 0
  self.ObserveTime = ConditionConfig.ObserveTime or 0
  self.ObserveStyleType = ConditionConfig.ObserveStyleType or 0
end

function lt_BW_InteractingCondition_Observe:OnCoreTick()
  if self.FocusedOnTime > 0 then
    local CurrentTime = UE.USPGlobalTimeSystem.GetSPGameTime()
    if CurrentTime - self.FocusedOnTime > self.ObserveTime then
      self:OnConditionFinish()
    end
  end
end

function lt_BW_InteractingCondition_Observe:OnConditionActive()
end

function lt_BW_InteractingCondition_Observe:OnConditionDeActive()
  self.FocusedOnTime = 0
end

function lt_BW_InteractingCondition_Observe:OnFocusedOn()
  self.FocusedOnTime = UE.USPGlobalTimeSystem.GetSPGameTime()
end

function lt_BW_InteractingCondition_Observe:OnFocusedOut()
  self.FocusedOnTime = 0
end

function lt_BW_InteractingCondition_Observe:RefreshInteractingDebug_Initialize()
end

function lt_BW_InteractingCondition_Observe:RefreshInteractingDebug_UnInitialize()
end

return lt_BW_InteractingCondition_Observe
