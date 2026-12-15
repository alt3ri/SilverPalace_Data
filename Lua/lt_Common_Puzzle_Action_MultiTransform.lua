local lt_Common_Puzzle_Action_MultiTransform = _SP.MakeClass("Module/CommonSubModule/SubModule_Puzzle/Action/lt_Common_Puzzle_Action_Base")
lt_Common_Puzzle_Action_MultiTransform.MultiRangeConditionIdentity = "MultiRange"

function lt_Common_Puzzle_Action_MultiTransform:OnConstruct(PuzzleInstance, PuzzleObject, ActionData)
  self.LogicEventKey = ActionData.LogicKey
  local ComposeTransformsFunc = UE.UKismetMathLibrary.ComposeTransforms
  local InteractingObjectWorldTransform = _SP.TypeConversion.NewTransformX(self.PuzzleInstance.PuzzleInstanceLocationUE, self.PuzzleInstance.PuzzleInstanceRotationUE)
  self.WorldTransforms = {}
  local RelativeTransformArray = ActionData.RelativeTransforms
  for i = 1, RelativeTransformArray:Length() do
    local RelativeTransform = RelativeTransformArray:GetRef(i)
    local DeltaTrans = _SP.TypeConversion.NewTransformX(RelativeTransform.Position, RelativeTransform.Rotator)
    local FinalTrans = ComposeTransformsFunc(DeltaTrans, InteractingObjectWorldTransform)
    table.insert(self.WorldTransforms, FinalTrans)
  end
  self.LerpTime = ActionData.LerpTime
  self.ChangeStateImmediately = ActionData.ChangeStateImmediately
  self.AdhereToViewDirection = ActionData.AdhereToViewDirection
  self.RotateUseCubeSymmetry = ActionData.RotateUseCubeSymmetry
end

function lt_Common_Puzzle_Action_MultiTransform:Execute(RuleConditions)
  local Handle = self:GetHandle()
  if nil == Handle then
    return
  end
  local DestTransform
  for _, Condition in ipairs(RuleConditions) do
    if Condition.Identity == lt_Common_Puzzle_Action_MultiTransform.MultiRangeConditionIdentity then
      DestTransform = self.WorldTransforms[Condition.FoundIndex]
      break
    end
  end
  if nil == DestTransform then
    return
  end
  local WaitingToFinish = true
  if self.ChangeStateImmediately == true then
    WaitingToFinish = false
  end
  local WorldLocation = DestTransform.Translation
  if true == self.AdhereToViewDirection then
    local Result, OutLocation = UE.USPPuzzleSystem.GetWorldLocationAdhereToViewDirection(_SP.GetWorld(), WorldLocation)
    if true == Result then
      WorldLocation = OutLocation
    end
  end
  Handle:SendLogicEvent_LerpPosition(self.LogicEventKey, WorldLocation, self.LerpTime, false, WaitingToFinish)
  local WorldRotation = DestTransform.Rotation:ToRotator()
  if self.RotateUseCubeSymmetry then
    Handle:SendLogicEvent_LerpRotation_CubeSymmetry(self.LogicEventKey, WorldRotation, self.LerpTime, WaitingToFinish)
  else
    Handle:SendLogicEvent_LerpRotation_ByRotator(self.LogicEventKey, WorldRotation, self.LerpTime, WaitingToFinish)
  end
  self:MovePlotActor(WorldLocation, WorldRotation)
end

function lt_Common_Puzzle_Action_MultiTransform:MovePlotActor(WorldLocation, WorldRotation)
  local Handle = self:GetHandle()
  if nil == Handle then
    return
  end
  local StateFlowItem = Handle.StateFlowItem
  local InteractingObjectActor = StateFlowItem and StateFlowItem.InteractingObjectActor
  if not InteractingObjectActor then
    _SP.Logger.LogWarn("lt_Common_Puzzle_Action_MultiTransform:MovePlotActor, Invalid Actor")
    return
  end
  if not InteractingObjectActor:IsA(UE.AInteractingPlotActor.StaticClass()) then
    return
  end
  local PlotActorInstanceID = InteractingObjectActor.PlotActorInstanceID
  local SPPlotActorManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  if nil == SPPlotActorManager then
    _SP.Logger.LogWarn("lt_Common_Puzzle_Action_MultiTransform:MovePlotActor, SPPlotActorManagerSystem is nil")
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

function lt_Common_Puzzle_Action_MultiTransform:StartPlotActorLerp(SPPlotActorManager, PlotActorInstanceID, TargetLocation, TargetRotation)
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

function lt_Common_Puzzle_Action_MultiTransform:StopPlotActorLerp()
  if self._PlotActorLerpTickHandle ~= nil then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self._PlotActorLerpTickHandle)
    self._PlotActorLerpTickHandle = nil
  end
end

function lt_Common_Puzzle_Action_MultiTransform:OnDestroy()
  self:StopPlotActorLerp()
end

return lt_Common_Puzzle_Action_MultiTransform
