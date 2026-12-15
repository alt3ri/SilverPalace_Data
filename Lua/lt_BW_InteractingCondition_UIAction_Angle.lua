local lt_BW_InteractingCondition_UIAction_Angle = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_ConditionBase"):New()
local SubModuleConfig = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/SMC_BW_InteractingObject")

function lt_BW_InteractingCondition_UIAction_Angle:OnInitialize(ConditionConfig)
  self.bUseBoxCheck = ConditionConfig.bUseBoxCheck or false
  self.ConfigDistance = ConditionConfig.ShowDistance
  self.bOpenHorseInteraction = ConditionConfig.bOpenHorseInteraction
  self.ConfigDistanceOnHorse = ConditionConfig.ShowDistanceOnHorse
  self.ActionShowNameID = ConditionConfig.ActionShowNameID
  self.IconID = ConditionConfig.IconID
  self.ShowPriority = ConditionConfig.ShowPriority
  self.ActionIcon = ""
  self.bIsInDistance = false
  self.InteractiveHandle = nil
  self.OwnerStateFlowItem:SetNeedTickDistanceToPlayer(true)
  self.AngleToFront_Start = ConditionConfig.AngleToFront_Start or 0
  self.AngleToFront_End = ConditionConfig.AngleToFront_End or 0
  self.LimitPlayerAngle = ConditionConfig.LimitPlayerAngle or false
  self.bInitIconData = false
  self.CompensationDistance = 0
  self:InitializeBoxCheckParams(ConditionConfig)
  self:UpdateMaxDistance()
  local maxCompensation = math.max(SubModuleConfig.RoleStopDistance or 0, SubModuleConfig.HorseStopDistance or 0)
  local maxConfigDistance = self.ConfigDistance
  if self.bUseBoxCheck then
    maxCompensation = 0
    maxConfigDistance = self.BoxMaxCheckDistance
  elseif self.bOpenHorseInteraction and self.ConfigDistanceOnHorse and maxConfigDistance < self.ConfigDistanceOnHorse then
    maxConfigDistance = self.ConfigDistanceOnHorse
  end
  self.MaxCheckDistanceUpperBound = maxCompensation + maxConfigDistance
  self.RoleManager = _SP.ModuleManager:GetSubModule("RoleManager")
  if not self.RoleManager then
    _SP.Logger.LogWarn("lt_BW_InteractingCondition_UIAction_Angle:OnInitialize RoleManager not found")
    return
  end
end

function lt_BW_InteractingCondition_UIAction_Angle:InitializeBoxCheckParams(ConditionConfig)
  self.HalfLength = ConditionConfig.HalfLength or 200
  self.HalfWidth = ConditionConfig.HalfWidth or 150
  self.HalfHeight = ConditionConfig.HalfHeight or 200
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
  self:RecalcBoxCheckParams()
end

function lt_BW_InteractingCondition_UIAction_Angle:RecalcBoxCheckParams()
  local BoxDiagonal = math.sqrt(self.HalfLength * self.HalfLength + self.HalfWidth * self.HalfWidth + self.HalfHeight * self.HalfHeight)
  local OffsetLength = math.sqrt(self.OffsetX * self.OffsetX + self.OffsetY * self.OffsetY + self.OffsetZ * self.OffsetZ)
  self.BoxMaxCheckDistance = OffsetLength + BoxDiagonal
  self.BoxOffsetTransform = _SP.TypeConversion.NewTransform(UE.FVector(self.OffsetX, self.OffsetY, self.OffsetZ), UE.FRotator(self.BoxPitchOffset, self.BoxYawOffset, self.BoxRollOffset))
end

function lt_BW_InteractingCondition_UIAction_Angle:IsSpatialTickCondition()
  return true
end

function lt_BW_InteractingCondition_UIAction_Angle:GetSpatialTickDistance()
  return self.MaxCheckDistanceUpperBound
end

function lt_BW_InteractingCondition_UIAction_Angle:OnCoreTick()
  local currentDistance = self:GetOwnerDistanceToPlayer()
  if currentDistance < 0 then
    self:OnLeaveDistance(true)
    return
  end
  if currentDistance > self.MaxCheckDistanceUpperBound then
    self:OnLeaveDistance(true)
    return
  end
  if self:IsDisabled() then
    self:OnLeaveDistance()
    return
  end
  if self.bUseBoxCheck then
    local bInBox = self:CheckPlayerInBoxArea()
    if bInBox then
      self:OnEnterDistance()
    else
      self:OnLeaveDistance(true)
    end
  else
    self:UpdateMaxDistance()
    if currentDistance > self.MaxCheckDistance then
      self:OnLeaveDistance(true)
    else
      local valid, angle, PlayerAngle = UE.UInteractingObjectManager.GetTwoActorFrontTwoAngle_CPP(_SP.GetWorld(), self.InteractingActor)
      if false == valid then
        self:OnLeaveDistance(true)
        return
      end
      if angle < self.AngleToFront_End and angle > self.AngleToFront_Start then
        if self.LimitPlayerAngle == true then
          if PlayerAngle < 90 and PlayerAngle > -90 then
            self:OnEnterDistance()
          else
            self:OnLeaveDistance(true)
          end
        else
          self:OnEnterDistance()
        end
      else
        self:OnLeaveDistance(true)
      end
    end
  end
end

function lt_BW_InteractingCondition_UIAction_Angle:IsDisabled()
  if self:IsDisabledByConditionTypes() then
    return true
  end
  if not self.RoleManager or self.RoleManager:GetRoleOuterState() == UE.ESPRoleState.StandUp then
    return true
  end
  return false
end

function lt_BW_InteractingCondition_UIAction_Angle:CheckPlayerInBoxArea()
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

function lt_BW_InteractingCondition_UIAction_Angle:UpdateConfigParams(ParamTable)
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
  self:RecalcBoxCheckParams()
  if self.bUseBoxCheck then
    self.MaxCheckDistanceUpperBound = self.BoxMaxCheckDistance
    self:OnLeaveDistance()
  end
end

function lt_BW_InteractingCondition_UIAction_Angle:OnConditionActive()
  local InteractiveSystem = self:GetInteractiveSystem()
  if nil == InteractiveSystem then
    return
  end
  self.CompensationDistance = 0
  if self.bUseBoxCheck then
    return
  end
  if InteractiveSystem:InInteractive() then
    self.CompensationDistance = SubModuleConfig.RoleStopDistance
    if self.bOpenHorseInteraction and self:IsRoleInRiding() then
      self.CompensationDistance = SubModuleConfig.HorseStopDistance
    end
  end
end

function lt_BW_InteractingCondition_UIAction_Angle:OnConditionDeActive()
  self:OnLeaveDistance()
end

function lt_BW_InteractingCondition_UIAction_Angle:OnEnterDistance()
  if self.bIsInDistance == true then
    return
  end
  local InteractingObjectSubModule = _SP.ModuleManager:GetSubModule("InteractingObjectSubModule")
  InteractingObjectSubModule.SubSystems.StateFlowSystem:SetItemEveryFrameTick(self.InteractingInstanceID, true)
  self:InitIconData()
  local InteractiveSystem = self:GetInteractiveSystem()
  if nil == InteractiveSystem then
    return
  end
  local RegisterData = {}
  RegisterData.InteractingInstanceID = self.InteractingInstanceID
  RegisterData.ActionShowNameID = self.ActionShowNameID
  RegisterData.ActionIcon = self.ActionIcon
  RegisterData.Distance = self.MaxCheckDistance
  if self.bUseBoxCheck then
    RegisterData.Distance = self.BoxMaxCheckDistance
  end
  RegisterData.ShowPriority = self.ShowPriority
  RegisterData.bOpenHorseInteraction = self.bOpenHorseInteraction and not self.bUseBoxCheck
  RegisterData.LuaObj = self
  RegisterData.InteractCallback = self.OnUIActionExecute
  local InteractiveHandle = InteractiveSystem:RegisterInteractiveAction(RegisterData)
  if nil == InteractiveHandle then
    return
  end
  self.InteractiveHandle = InteractiveHandle
  self.bIsInDistance = true
  _SP.Logger.LogWithGFrameNumber("lt_BW_InteractingCondition_UIAction_Angle:OnEnterDistance InteractingObjectTypeID : %s ConfigIndex : %s ActionShowNameID : %s", tostring(self.OwnerStateFlowItem.InteractingObjectTypeID), tostring(self.ConfigIndex), tostring(self.ActionShowNameID))
end

function lt_BW_InteractingCondition_UIAction_Angle:OnLeaveDistance(bRangeInvalid)
  if self.bIsInDistance == false then
    return
  end
  local InteractingObjectSubModule = _SP.ModuleManager:GetSubModule("InteractingObjectSubModule")
  InteractingObjectSubModule.SubSystems.StateFlowSystem:SetItemEveryFrameTick(self.InteractingInstanceID, false)
  self.bIsInDistance = false
  local InteractiveSystem = self:GetInteractiveSystem()
  if self.InteractiveHandle ~= nil then
    InteractiveSystem:UnregisterInteractiveAction(self.InteractiveHandle)
    self.InteractiveHandle = nil
  end
  self.CompensationDistance = 0
  if true == bRangeInvalid and nil ~= InteractiveSystem then
    InteractiveSystem:TryFinishInteractiveOnConditionInvalid(self.InteractingInstanceID)
  end
end

function lt_BW_InteractingCondition_UIAction_Angle:OnUIActionExecute()
  self:OnLeaveDistance()
  self:OnConditionFinish()
end

function lt_BW_InteractingCondition_UIAction_Angle:GetDistanceToPlayer()
end

function lt_BW_InteractingCondition_UIAction_Angle:OnUnInitialize()
  self.OwnerStateFlowItem:SetNeedTickDistanceToPlayer(false)
  self:OnLeaveDistance()
  self.RoleManager = nil
  self.InteractiveSystem = nil
end

function lt_BW_InteractingCondition_UIAction_Angle:InitIconData()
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

function lt_BW_InteractingCondition_UIAction_Angle:UpdateMaxDistance()
  if self.bOpenHorseInteraction then
    self.MaxCheckDistance = self.CompensationDistance + (self:IsRoleInRiding() and self.ConfigDistanceOnHorse or self.ConfigDistance)
  else
    self.MaxCheckDistance = self.CompensationDistance + self.ConfigDistance
  end
end

function lt_BW_InteractingCondition_UIAction_Angle:IsRoleInRiding()
  if self.RoleManager == nil then
    return false
  end
  if self.RoleManager:IsTransitingRidingState() then
    return false
  end
  return self.RoleManager:IsRidingState()
end

return lt_BW_InteractingCondition_UIAction_Angle
