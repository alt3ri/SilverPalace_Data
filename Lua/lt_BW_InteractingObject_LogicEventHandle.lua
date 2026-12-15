local lt_BW_InteractingObject_LogicEventHandle = {}

function lt_BW_InteractingObject_LogicEventHandle:OnConstruct(LogicEventKey, ParentStateFlowItem, TargetCondition)
  self.LogicEventKey = LogicEventKey
  self.ParentStateFlowItem = ParentStateFlowItem
  self.bTargetConditionHaveFinish = false
end

function lt_BW_InteractingObject_LogicEventHandle:StartLerpActorRotationByTimer_Rotator(TargetRotation, LerpTime)
  self.ParentStateFlowItem:StartLerpActorRotationByTimer_Rotator(TargetRotation, LerpTime)
end

function lt_BW_InteractingObject_LogicEventHandle:StartLerpActorRotationByTimer(Vector3Rotation, LerpTime)
  self.ParentStateFlowItem:StartLerpActorRotationByTimer(Vector3Rotation, LerpTime)
end

function lt_BW_InteractingObject_LogicEventHandle:StartLerpActorMoveOffsetByTimer(TargetMoveOffset, LerpTime, bCheckCollision)
  self.ParentStateFlowItem:StartLerpActorMoveOffsetByTimer(TargetMoveOffset, LerpTime, bCheckCollision)
end

function lt_BW_InteractingObject_LogicEventHandle:StartLerpActorPositionByTimer(TargetPosition, LerpTime, bCheckCollision)
  self.ParentStateFlowItem:StartLerpActorPositionByTimer(TargetPosition, LerpTime, bCheckCollision)
end

function lt_BW_InteractingObject_LogicEventHandle:StartLerpActorRotationByTimer_ApplyQuaternion(ApplyQuat, LerpTime)
  self.ParentStateFlowItem:StartLerpActorRotationByTimer_ApplyQuaternion(ApplyQuat, LerpTime)
end

return lt_BW_InteractingObject_LogicEventHandle
