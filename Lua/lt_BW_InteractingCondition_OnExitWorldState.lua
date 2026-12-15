local lt_BW_InteractingCondition_OnExitWorldState = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_ConditionBase"):New()
local SubModuleConfig = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/SMC_BW_InteractingObject")

function lt_BW_InteractingCondition_OnExitWorldState:OnInitialize(ConditionConfig)
  self.TargetState = ConditionConfig.TargetState
end

function lt_BW_InteractingCondition_OnExitWorldState:OnUnInitialize()
  if self.BindID ~= nil then
    _SP.WorldStateSystem:UnRegisterOnWorldStateLeave(self.BindID)
    self.BindID = nil
  end
end

function lt_BW_InteractingCondition_OnExitWorldState:OnCoreTick()
end

function lt_BW_InteractingCondition_OnExitWorldState:NeedTick()
  return false
end

function lt_BW_InteractingCondition_OnExitWorldState:OnConditionActive()
  self.BindID = _SP.WorldStateSystem:RegisterOnWorldStateLeave(self, self.OnExitWorldState)
end

function lt_BW_InteractingCondition_OnExitWorldState:OnConditionDeActive()
  if self.BindID ~= nil then
    _SP.WorldStateSystem:UnRegisterOnWorldStateLeave(self.BindID)
    self.BindID = nil
  end
end

function lt_BW_InteractingCondition_OnExitWorldState:OnExitWorldState(FromWorldState, ToWorldState)
  if FromWorldState.EWS == self.TargetState then
    self:OnConditionFinish()
  end
end

return lt_BW_InteractingCondition_OnExitWorldState
