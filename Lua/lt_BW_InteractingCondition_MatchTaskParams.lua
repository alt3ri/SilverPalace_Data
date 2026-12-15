local lt_BW_InteractingCondition_MatchTaskParams = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_ConditionBase"):New()

function lt_BW_InteractingCondition_MatchTaskParams:OnInitialize(ConditionConfig)
  self.TaskType = ConditionConfig.TaskType
  self.TaskID = ConditionConfig.TaskID
  self.MatchParams = ConditionConfig.MatchParams
  self.MatchType = ConditionConfig.MatchType
  self.TaskSystem = _SP.ModuleManager:GetSubModule("GameTaskSystem")
end

function lt_BW_InteractingCondition_MatchTaskParams:OnCoreTick()
  if self:CheckMatch() then
    self:OnConditionFinish()
  end
end

function lt_BW_InteractingCondition_MatchTaskParams:CheckMatch()
  local bHasMatched = false
  if self.TaskSystem then
    for VarID, Value in pairs(self.MatchParams) do
      local RetValue = self.TaskSystem:GetTaskLocalVar(self.TaskType, self.TaskID, VarID)
      bHasMatched = RetValue == Value
      if self.MatchType == UE.EInteractingConditionMatchType.Or then
        if bHasMatched then
          break
        end
      elseif not (self.MatchType ~= UE.EInteractingConditionMatchType.And or bHasMatched) then
        break
      end
    end
  end
  return bHasMatched
end

return lt_BW_InteractingCondition_MatchTaskParams
