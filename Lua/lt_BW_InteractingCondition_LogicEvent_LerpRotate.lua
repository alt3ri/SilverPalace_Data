local lt_BW_InteractingCondition_LogicEvent_LerpRotate = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_ConditionBase"):New()
local SubModuleConfig = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/SMC_BW_InteractingObject")

function lt_BW_InteractingCondition_LogicEvent_LerpRotate:OnInitialize(ConditionConfig)
  self.TargetLogicEventKey = ConditionConfig.LogicEventKey
  self.bStartCheck = false
end

function lt_BW_InteractingCondition_LogicEvent_LerpRotate:OnCoreTick()
  _SP.Logger.Log(" lt_BW_InteractingCondition_LogicEvent_LerpRotate:OnCoreTick() bStartCheck %s, bStartMoving %s ", tostring(self.bStartCheck), tostring(self.InteractingActor.bStartMoving))
  if self.bStartCheck == true and self.InteractingActor.bStartRotate == false then
    self.bStartCheck = false
    self:OnConditionFinish()
  end
end

function lt_BW_InteractingCondition_LogicEvent_LerpRotate:OnReceiveLogicEvent_LerpRotate(LogicEventKey, TargetRotation, LerpTime, bWaitingToFinish)
  if self.InteractingActor.bStartRotate == true then
  end
  if nil == bWaitingToFinish then
    bWaitingToFinish = true
  end
  if LogicEventKey == self.TargetLogicEventKey then
    self.InteractingActor:StartLerpActorRotationByTimer(TargetRotation, LerpTime)
    if true == bWaitingToFinish then
      self.bStartCheck = true
    else
      self:OnConditionFinish()
    end
  end
end

function lt_BW_InteractingCondition_LogicEvent_LerpRotate:OnReceiveLogicEvent_LerpRotateByRotator(LogicEventKey, TargetRotator, LerpTime, bWaitingToFinish)
  _SP.Logger.Log("OnReceiveLogicEvent_LerpRotateByRotator LogicEventKey %s, LerpTime %s ", tostring(LogicEventKey), tostring(LerpTime))
  if self.InteractingActor.bStartRotate == true then
  end
  if nil == bWaitingToFinish then
    bWaitingToFinish = true
  end
  if LogicEventKey == self.TargetLogicEventKey then
    self.InteractingActor:StartLerpActorRotationByTimer_Rotator(TargetRotator, LerpTime)
    if true == bWaitingToFinish then
      self.bStartCheck = true
    else
      self:OnConditionFinish()
    end
  end
end

function lt_BW_InteractingCondition_LogicEvent_LerpRotate:OnReceiveLogicEvent_LerpRotateCubeSymmetry(LogicEventKey, TargetRotator, LerpTime, bWaitingToFinish)
  _SP.Logger.Log("OnReceiveLogicEvent_LerpRotateCubeSymmetry LogicEventKey %s, LerpTime %s ", tostring(LogicEventKey), tostring(LerpTime))
  if self.InteractingActor.bStartRotate == true then
  end
  if nil == bWaitingToFinish then
    bWaitingToFinish = true
  end
  if LogicEventKey == self.TargetLogicEventKey then
    self.InteractingActor:StartLerpActorRotationByTimer_CubeSymmetry(TargetRotator, LerpTime)
    if true == bWaitingToFinish then
      self.bStartCheck = true
    else
      self:OnConditionFinish()
    end
  end
end

return lt_BW_InteractingCondition_LogicEvent_LerpRotate
