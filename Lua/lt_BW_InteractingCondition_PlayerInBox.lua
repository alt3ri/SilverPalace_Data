local lt_BW_InteractingCondition_PlayerInBox = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_ConditionBase"):New()
local SubModuleConfig = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/SMC_BW_InteractingObject")

function lt_BW_InteractingCondition_PlayerInBox:OnInitialize(ConditionConfig)
  self.BoxCenterX = ConditionConfig.BoxCenterX or 0
  self.BoxCenterY = ConditionConfig.BoxCenterY or 0
  self.BoxCenterZ = ConditionConfig.BoxCenterZ or 0
  self.BoxHalfLength = (ConditionConfig.BoxLength or 0) * 0.5
  self.BoxHalfWidth = (ConditionConfig.BoxWidth or 0) * 0.5
  self.BoxHalfHeight = (ConditionConfig.BoxHeight or 0) * 0.5
  local BoxDiagonal = math.sqrt(self.BoxHalfLength * self.BoxHalfLength + self.BoxHalfWidth * self.BoxHalfWidth + self.BoxHalfHeight * self.BoxHalfHeight)
  self.MaxCheckDistance = BoxDiagonal
  if self.InteractingActor ~= nil then
    local ActorLoc = self.InteractingActor:K2_GetActorLocation()
    local dx = self.BoxCenterX - ActorLoc.X
    local dy = self.BoxCenterY - ActorLoc.Y
    local dz = self.BoxCenterZ - ActorLoc.Z
    self.MaxCheckDistance = math.sqrt(dx * dx + dy * dy + dz * dz) + BoxDiagonal
  end
  self.bFinished = false
  self.OwnerStateFlowItem:SetNeedTickDistanceToPlayer(true)
end

function lt_BW_InteractingCondition_PlayerInBox:OnUnInitialize()
  self.OwnerStateFlowItem:SetNeedTickDistanceToPlayer(false)
end

function lt_BW_InteractingCondition_PlayerInBox:NeedTick()
  return true
end

function lt_BW_InteractingCondition_PlayerInBox:IsSpatialTickCondition()
  return true
end

function lt_BW_InteractingCondition_PlayerInBox:GetSpatialTickDistance()
  return self.MaxCheckDistance
end

function lt_BW_InteractingCondition_PlayerInBox:OnConditionActive()
  self.bFinished = false
end

function lt_BW_InteractingCondition_PlayerInBox:OnConditionDeActive()
  self.bFinished = false
end

function lt_BW_InteractingCondition_PlayerInBox:OnCoreTick()
  if self.bFinished == true then
    return
  end
  if self:GetOwnerDistanceToPlayer() < 0 then
    return
  end
  if true == self:IsPlayerInBox() then
    self.bFinished = true
    _SP.Logger.LogWithGFrameNumber("[IO]:Player in box finish InteractingObjectTypeID %s ConfigIndex %s", tostring(self.OwnerStateFlowItem.InteractingObjectTypeID), tostring(self.ConfigIndex))
    self:OnConditionFinish()
    return
  end
end

function lt_BW_InteractingCondition_PlayerInBox:IsPlayerInBox()
  if self.InteractingActor == nil then
    return false
  end
  local ActorLoc = self.InteractingActor:K2_GetActorLocation()
  local ActorToPlayerVector = self.InteractingActor:GetActorToPlayerVector()
  local PlayerX = ActorLoc.X - ActorToPlayerVector.X
  local PlayerY = ActorLoc.Y - ActorToPlayerVector.Y
  local PlayerZ = ActorLoc.Z - ActorToPlayerVector.Z
  return math.abs(PlayerX - self.BoxCenterX) <= self.BoxHalfLength and math.abs(PlayerY - self.BoxCenterY) <= self.BoxHalfWidth and math.abs(PlayerZ - self.BoxCenterZ) <= self.BoxHalfHeight
end

return lt_BW_InteractingCondition_PlayerInBox
