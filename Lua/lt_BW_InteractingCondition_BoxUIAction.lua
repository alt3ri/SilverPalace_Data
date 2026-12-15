local lt_BW_InteractingCondition_BoxUIAction = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_ConditionBase"):New()
local SubModuleConfig = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/SMC_BW_InteractingObject")

function lt_BW_InteractingCondition_BoxUIAction:OnInitialize(ConditionConfig)
  self.HalfLength = ConditionConfig.HalfLength or 200
  self.HalfWidth = ConditionConfig.HalfWidth or 150
  self.HalfHeight = ConditionConfig.HalfHeight or 200
  self.ActionShowNameID = ConditionConfig.ActionShowNameID
  self.IconID = ConditionConfig.IconID
  self.ShowPriority = ConditionConfig.ShowPriority
  self.ActionIcon = ""
  self.bIsInDistance = false
  self.InteractiveHandle = nil
  self.OwnerStateFlowItem:SetNeedTickDistanceToPlayer(true)
  self.bInitIconData = false
  self.bEnableDebugDraw = false
  if ConditionConfig.BoxOffsetVector then
    local OffsetLoc = ConditionConfig.BoxOffsetVector
    self.OffsetX = OffsetLoc.x or 0
    self.OffsetY = OffsetLoc.y or 0
    self.OffsetZ = OffsetLoc.z or 0
  end
  if ConditionConfig.BoxOffsetRotation then
    local OffsetRot = ConditionConfig.BoxOffsetRotation
    self.BoxPitchOffset = OffsetRot.pitch or 0
    self.BoxYawOffset = OffsetRot.yaw or 0
    self.BoxRollOffset = OffsetRot.roll or 0
  end
  self:RecalcCachedParams()
end

function lt_BW_InteractingCondition_BoxUIAction:RecalcCachedParams()
  local BoxDiagonal = math.sqrt(self.HalfLength * self.HalfLength + self.HalfWidth * self.HalfWidth + self.HalfHeight * self.HalfHeight)
  local OffsetLength = math.sqrt(self.OffsetX * self.OffsetX + self.OffsetY * self.OffsetY + self.OffsetZ * self.OffsetZ)
  self.MaxCheckDistance = OffsetLength + BoxDiagonal
  self.BoxOffsetTransform = _SP.TypeConversion.NewTransform(UE.FVector(self.OffsetX, self.OffsetY, self.OffsetZ), UE.FRotator(self.BoxPitchOffset, self.BoxYawOffset, self.BoxRollOffset))
end

function lt_BW_InteractingCondition_BoxUIAction:IsSpatialTickCondition()
  return true
end

function lt_BW_InteractingCondition_BoxUIAction:GetSpatialTickDistance()
  return self.MaxCheckDistance
end

function lt_BW_InteractingCondition_BoxUIAction:OnCoreTick()
  local currentDistance = self:GetOwnerDistanceToPlayer()
  if currentDistance < 0 then
    return
  end
  if currentDistance > self.MaxCheckDistance then
    self:OnLeaveDistance()
    return
  end
  local bInBox = self:CheckPlayerInBoxArea()
  if bInBox then
    self:OnEnterDistance()
  else
    self:OnLeaveDistance()
  end
end

function lt_BW_InteractingCondition_BoxUIAction:MakeBoxOffsetTransform()
  return self.BoxOffsetTransform
end

function lt_BW_InteractingCondition_BoxUIAction:CheckPlayerInBoxArea()
  if self.InteractingActor == nil then
    return false
  end
  local ActorLoc = self.InteractingActor:K2_GetActorLocation()
  local ActorRot = self.InteractingActor:K2_GetActorRotation()
  local ActorTransform = _SP.TypeConversion.NewTransform(ActorLoc, ActorRot)
  local BoxWorldTransform = UE.UKismetMathLibrary.ComposeTransforms(self.BoxOffsetTransform, ActorTransform)
  local ActorToPlayerVec = self.InteractingActor:GetActorToPlayerVector()
  local PlayerPos = UE.FVector(ActorLoc.X - ActorToPlayerVec.X, ActorLoc.Y - ActorToPlayerVec.Y, ActorLoc.Z - ActorToPlayerVec.Z)
  local LocalPos = BoxWorldTransform:InverseTransformPositionNoScale(PlayerPos)
  return math.abs(LocalPos.X) <= self.HalfLength and math.abs(LocalPos.Y) <= self.HalfWidth and math.abs(LocalPos.Z) <= self.HalfHeight
end

function lt_BW_InteractingCondition_BoxUIAction:UpdateConfigParams(ParamTable)
  if nil == ParamTable then
    return
  end
  if nil ~= ParamTable.HalfLength then
    self.HalfLength = ParamTable.HalfLength
  end
  if nil ~= ParamTable.HalfWidth then
    self.HalfWidth = ParamTable.HalfWidth
  end
  if nil ~= ParamTable.HalfHeight then
    self.HalfHeight = ParamTable.HalfHeight
  end
  if nil ~= ParamTable.BoxOffset then
    local OffsetLoc = ParamTable.BoxOffset.Translation
    self.OffsetX = OffsetLoc.X or 0
    self.OffsetY = OffsetLoc.Y or 0
    self.OffsetZ = OffsetLoc.Z or 0
    local OffsetRot = ParamTable.BoxOffset.Rotation:ToRotator()
    self.BoxPitchOffset = OffsetRot.Pitch or 0
    self.BoxYawOffset = OffsetRot.Yaw or 0
    self.BoxRollOffset = OffsetRot.Roll or 0
  end
  self:RecalcCachedParams()
  self:OnLeaveDistance()
end

function lt_BW_InteractingCondition_BoxUIAction:OnConditionActive()
  local InteractiveSystem = self:GetInteractiveSystem()
  if nil == InteractiveSystem then
    return
  end
end

function lt_BW_InteractingCondition_BoxUIAction:OnConditionDeActive()
  self:OnLeaveDistance()
end

function lt_BW_InteractingCondition_BoxUIAction:OnEnterDistance()
  if self.bIsInDistance == true then
    return
  end
  self:InitIconData()
  self.bIsInDistance = true
  _SP.Logger.LogWithGFrameNumber("lt_BW_InteractingCondition_BoxUIAction:OnEnterDistance InteractingObjectTypeID : %s ConfigIndex : %s ActionShowNameID : %s", tostring(self.OwnerStateFlowItem.InteractingObjectTypeID), tostring(self.ConfigIndex), tostring(self.ActionShowNameID))
  local InteractiveSystem = self:GetInteractiveSystem()
  if nil == InteractiveSystem then
    return
  end
  local RegisterData = {}
  RegisterData.InteractingInstanceID = self.InteractingInstanceID
  RegisterData.ActionShowNameID = self.ActionShowNameID
  RegisterData.ActionIcon = self.ActionIcon
  RegisterData.Distance = self.MaxCheckDistance
  RegisterData.ShowPriority = self.ShowPriority
  RegisterData.bOpenHorseInteraction = false
  RegisterData.LuaObj = self
  RegisterData.InteractCallback = self.OnUIActionExecute
  self.InteractiveHandle = InteractiveSystem:RegisterInteractiveAction(RegisterData)
end

function lt_BW_InteractingCondition_BoxUIAction:OnLeaveDistance()
  if self.bIsInDistance == false then
    return
  end
  self.bIsInDistance = false
  local InteractiveSystem = self:GetInteractiveSystem()
  if self.InteractiveHandle ~= nil then
    InteractiveSystem:UnregisterInteractiveAction(self.InteractiveHandle)
    self.InteractiveHandle = nil
  end
end

function lt_BW_InteractingCondition_BoxUIAction:OnUIActionExecute()
  self:OnLeaveDistance()
  self:OnConditionFinish()
end

function lt_BW_InteractingCondition_BoxUIAction:OnUnInitialize()
  self.OwnerStateFlowItem:SetNeedTickDistanceToPlayer(false)
  self:OnLeaveDistance()
end

function lt_BW_InteractingCondition_BoxUIAction:InitIconData()
  if self.bInitIconData == false then
    self.bInitIconData = true
    if self.ActionShowNameID <= 0 or self.IconID <= 0 then
      local FunctionalNPCModule = _SP.ModuleManager:GetSubModule("FunctionalNPCModule")
      if nil == FunctionalNPCModule then
        return
      end
      local NPCIconData = FunctionalNPCModule:GetNPCIconDataByObjectInstanceID(self.InteractingInstanceID)
      if NPCIconData then
        if self.ActionShowNameID <= 0 then
          self.ActionShowNameID = NPCIconData.IconNameID or 0
        end
        if self.IconID <= 0 then
          self.IconID = NPCIconData.IconType or 0
        end
      end
    end
    if self.IconID > 0 then
      local NPCIconConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_FunctionalNPCIconTable, self.IconID)
      if NPCIconConfig then
        self.ActionIcon = NPCIconConfig.IconPath
      end
    end
  end
end

function lt_BW_InteractingCondition_BoxUIAction:GetInteractiveSystem()
  local FunctionalNPCModule = _SP.ModuleManager:GetSubModule("FunctionalNPCModule")
  if nil == FunctionalNPCModule then
    return nil
  end
  local InteractiveSystem = FunctionalNPCModule:GetSubModuleSystem("InteractiveSystem")
  return InteractiveSystem
end

return lt_BW_InteractingCondition_BoxUIAction
