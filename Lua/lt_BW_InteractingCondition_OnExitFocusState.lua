local lt_BW_InteractingCondition_OnExitFocusState = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_ConditionBase"):New()
local SubModuleConfig = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/SMC_BW_InteractingObject")

function lt_BW_InteractingCondition_OnExitFocusState:OnInitialize(ConditionConfig)
end

function lt_BW_InteractingCondition_OnExitFocusState:OnUnInitialize()
  if self.BindID ~= nil then
    _SP.WorldStateSystem:UnRegisterOnWorldStateLeave(self.BindID)
    self.BindID = nil
  end
end

function lt_BW_InteractingCondition_OnExitFocusState:OnConditionActive()
  self.BindID = _SP.WorldStateSystem:RegisterOnWorldStateLeave(self, self.OnExitWorldState)
end

function lt_BW_InteractingCondition_OnExitFocusState:OnConditionDeActive()
  if self.BindID ~= nil then
    _SP.WorldStateSystem:UnRegisterOnWorldStateLeave(self.BindID)
    self.BindID = nil
  end
end

function lt_BW_InteractingCondition_OnExitFocusState:OnCoreTick()
end

function lt_BW_InteractingCondition_OnExitFocusState:NeedTick()
  return false
end

function lt_BW_InteractingCondition_OnExitFocusState:OnExitWorldState(FromWorldState, ToWorldState)
  if FromWorldState.EWS == UE.EWorldState.EWS_Focus then
    self:OnConditionFinish()
  end
end

return lt_BW_InteractingCondition_OnExitFocusState
