local lt_Common_Puzzle_Action_Transform = _SP.MakeClass("Module/CommonSubModule/SubModule_Puzzle/Action/lt_Common_Puzzle_Action_Base")

function lt_Common_Puzzle_Action_Transform:OnConstruct(PuzzleInstance, PuzzleObject, ActionData)
  self.LogicEventKey = ActionData.LogicKey
  self.RelativeLocation = _SP.TypeConversion.toLuaVector(ActionData.RelativeLocation)
  self.RelativeRotation = _SP.TypeConversion.toLuaRotator(ActionData.RelativeRotation)
  self.LerpTime = ActionData.LerpTime
  self.ChangeStateImmediately = ActionData.ChangeStateImmediately
  self.adhereToViewDirection = ActionData.AdhereToViewDirection
  self.RotateUseCubeSymmetry = ActionData.RotateUseCubeSymmetry
end

function lt_Common_Puzzle_Action_Transform:Execute()
  local Handle = self:GetHandle()
  if nil == Handle then
    return
  end
  local WaitingToFinish = true
  if self.ChangeStateImmediately == true then
    WaitingToFinish = false
  end
  local WorldLocation, WorldRotation
  if nil ~= self.RelativeLocation then
    local RotatedPoint = self.PuzzleInstance.PuzzleInstanceRotationUE:RotateVector(_SP.TypeConversion.toUEVector(self.RelativeLocation))
    WorldLocation = RotatedPoint + self.PuzzleInstance.PuzzleInstanceLocationUE
    if true == self.adhereToViewDirection then
      local Result, OutLocation = UE.USPPuzzleSystem.GetWorldLocationAdhereToViewDirection(_SP.GetWorld(), WorldLocation)
      if true == Result then
        WorldLocation = OutLocation
      end
    end
    Handle:SendLogicEvent_LerpPosition(self.LogicEventKey, WorldLocation, self.LerpTime, false, WaitingToFinish)
  end
  if nil ~= self.RelativeRotation then
    WorldRotation = self.PuzzleInstance.PuzzleInstanceRotationUE + _SP.TypeConversion.toUERotator(self.RelativeRotation)
    if self.RotateUseCubeSymmetry then
      Handle:SendLogicEvent_LerpRotation_CubeSymmetry(self.LogicEventKey, WorldRotation, self.LerpTime, WaitingToFinish)
    else
      Handle:SendLogicEvent_LerpRotation_ByRotator(self.LogicEventKey, WorldRotation, self.LerpTime, WaitingToFinish)
    end
  end
  if nil == self.RelativeLocation and nil == self.RelativeRotation then
    Handle:SendLogicEvent(self.LogicEventKey)
  end
  self:MovePlotActor(WorldLocation, WorldRotation)
end

function lt_Common_Puzzle_Action_Transform:MovePlotActor(WorldLocation, WorldRotation)
  if nil == WorldLocation and nil == WorldRotation then
    return
  end
  local Handle = self:GetHandle()
  if nil == Handle then
    return
  end
  local StateFlowItem = Handle.StateFlowItem
  local InteractingObjectActor = StateFlowItem and StateFlowItem.InteractingObjectActor
  if not InteractingObjectActor then
    _SP.Logger.LogWarn("lt_Common_Puzzle_Action_Transform:MovePlotActor, Invalid Actor")
    return
  end
  if not InteractingObjectActor:IsA(UE.AInteractingPlotActor.StaticClass()) then
    return
  end
  local PlotActorInstanceID = InteractingObjectActor.PlotActorInstanceID
  local SPPlotActorManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  if nil == SPPlotActorManager then
    _SP.Logger.LogWarn("lt_Common_Puzzle_Action_Transform:MovePlotActor, SPPlotActorManagerSystem is nil")
    return
  end
  if self.ChangeStateImmediately == true or self.LerpTime <= 0 then
    local CurrentTransform = SPPlotActorManager:GetObserveInfo(PlotActorInstanceID).WorldTransform
    if nil ~= WorldLocation then
      CurrentTransform.Translation = WorldLocation
    end
    if nil ~= WorldRotation then
      CurrentTransform.Rotation = UE.UKismetMathLibrary.Conv_RotatorToQuaternion(WorldRotation)
    end
    SPPlotActorManager:SetPlotActorTransform(PlotActorInstanceID, CurrentTransform, true)
  else
    self:StartPlotActorLerp(SPPlotActorManager, PlotActorInstanceID, WorldLocation, WorldRotation)
  end
end

function lt_Common_Puzzle_Action_Transform:StartPlotActorLerp(SPPlotActorManager, PlotActorInstanceID, TargetLocation, TargetRotation)
  self:StopPlotActorLerp()
  local StartTransform = SPPlotActorManager:GetObserveInfo(PlotActorInstanceID).WorldTransform
  local StartLocation = nil ~= TargetLocation and UE.FVector(StartTransform.Translation.X, StartTransform.Translation.Y, StartTransform.Translation.Z) or nil
  local StartRotation = nil ~= TargetRotation and StartTransform.Rotation:ToRotator() or nil
  local TargetQuat = nil ~= TargetRotation and UE.UKismetMathLibrary.Conv_RotatorToQuaternion(TargetRotation) or nil
  local Elapsed = 0
  local LerpTime = self.LerpTime
  self._PlotActorLerpTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, function(selfRef, DeltaTime)
    Elapsed = Elapsed + DeltaTime
    local Alpha = math.min(Elapsed / LerpTime, 1.0)
    local CurrentTransform = SPPlotActorManager:GetObserveInfo(PlotActorInstanceID).WorldTransform
    if nil ~= StartLocation and nil ~= TargetLocation then
      CurrentTransform.Translation = UE.UKismetMathLibrary.VLerp(StartLocation, TargetLocation, Alpha)
    end
    if nil ~= TargetQuat then
      CurrentTransform.Rotation = UE.UKismetMathLibrary.Quat_Slerp(UE.UKismetMathLibrary.Conv_RotatorToQuaternion(StartRotation), TargetQuat, Alpha)
    end
    SPPlotActorManager:SetPlotActorTransform(PlotActorInstanceID, CurrentTransform, true)
    if Alpha >= 1.0 then
      selfRef:StopPlotActorLerp()
    end
  end)
end

function lt_Common_Puzzle_Action_Transform:StopPlotActorLerp()
  if self._PlotActorLerpTickHandle ~= nil then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self._PlotActorLerpTickHandle)
    self._PlotActorLerpTickHandle = nil
  end
end

function lt_Common_Puzzle_Action_Transform:OnDestroy()
  self:StopPlotActorLerp()
end

return lt_Common_Puzzle_Action_Transform
