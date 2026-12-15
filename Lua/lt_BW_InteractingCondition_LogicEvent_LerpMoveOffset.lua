local lt_BW_InteractingCondition_LogicEvent_LerpMoveOffset = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_ConditionBase"):New()
local SubModuleConfig = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/SMC_BW_InteractingObject")

function lt_BW_InteractingCondition_LogicEvent_LerpMoveOffset:OnInitialize(ConditionConfig)
  self.TargetLogicEventKey = ConditionConfig.LogicEventKey
  self.bStartCheck = false
end

function lt_BW_InteractingCondition_LogicEvent_LerpMoveOffset:OnCoreTick()
  if self.bStartCheck == true and self.InteractingActor.bStartMoving == false then
    self.bStartCheck = false
    self:OnConditionFinish()
  end
end

function lt_BW_InteractingCondition_LogicEvent_LerpMoveOffset:OnReceiveLogicEvent_LerpMoveOffset(LogicEventKey, TargetPosition, LerpTime, bCheckCollision, bWaitingToFinish)
  if self.InteractingActor.bStartMoving == true then
    _SP.Logger.LogWarn("lt_BW_InteractingCondition_LogicEvent_LerpMoveOffset:OnReceiveLogicEvent_LerpMove LogicEventKey : %s current is in rotate", LogicEventKey)
  end
  if nil == bWaitingToFinish then
    bWaitingToFinish = true
  end
  if LogicEventKey == self.TargetLogicEventKey then
    self.InteractingActor:StartLerpActorMoveOffsetByTimer(TargetPosition, LerpTime, bCheckCollision)
    if true == bWaitingToFinish then
      self.bStartCheck = true
    else
      self:OnConditionFinish()
    end
  end
end

function lt_BW_InteractingCondition_LogicEvent_LerpMoveOffset:RefreshInteractingDebug_Initialize()
end

function lt_BW_InteractingCondition_LogicEvent_LerpMoveOffset:RefreshInteractingDebug_UnInitialize()
end

return lt_BW_InteractingCondition_LogicEvent_LerpMoveOffset
