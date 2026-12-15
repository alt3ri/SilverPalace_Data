local lt_PuzzleChildInstance = _SP.MakeClass("Module/CommonSubModule/SubModule_Puzzle/PuzzleInstance/lt_PuzzleObjectBase")
local PuzzleObjectBase = require("Module/CommonSubModule/SubModule_Puzzle/PuzzleInstance/lt_PuzzleObjectBase")
local PuzzleConfig = require("Module/CommonSubModule/SubModule_Puzzle/SMC_Common_Puzzle")
local Phase = PuzzleObjectBase.PuzzleObjectPhase
local ObjectType = PuzzleConfig.ObjectType

function lt_PuzzleChildInstance:OnObjectConstruct(ObjectData)
  self.ObjectType = ObjectType.PuzzleObject
  self.ChildPuzzleID = ObjectData.InteractingObjectID
  self.ChildInstance = nil
  self.ChildInstanceSerialNumber = nil
  self.ChildFinishResult = nil
  self.FinishStateConfigValid = ObjectData.FinishStateConfigValid == true
  self.RelativeLocation = ObjectData.ObjectRelativeLocation
  self.RelativeRotation = ObjectData.ObjectRelativeRotation
  self.FinishRelativeLocation = ObjectData.ObjectFinishRelativeLocation
  self.FinishRelativeRotation = ObjectData.ObjectFinishRelativeRotation
  self.ActiveTransform = self:PackInteractingObjectTransform(ObjectData, false)
  self.FinishedTransform = self:PackInteractingObjectTransform(ObjectData, true)
end

function lt_PuzzleChildInstance:GetChildInstanceLocationUE()
  local Location = self.ActiveTransform.Translation
  if self.Owner.PuzzleInitState == self.Owner.PuzzleInitStateType.Finish and self.FinishStateConfigValid then
    Location = self.FinishedTransform.Translation
  end
  return Location
end

function lt_PuzzleChildInstance:GetChildInstanceRotationUE()
  local Rotation = self.ActiveTransform.Rotation:ToRotator()
  if self.Owner.PuzzleInitState == self.Owner.PuzzleInitStateType.Finish and self.FinishStateConfigValid then
    Rotation = self.FinishedTransform.Rotation:ToRotator()
  end
  return Rotation
end

function lt_PuzzleChildInstance:OnChildDataReady(bSuccess, Completion)
  if self.Phase ~= Phase.Loading or self.LoadCompletion ~= Completion or self.OwnerSerialNumber ~= self.Owner.SerialNumber then
    return
  end
  self:CompleteLoad(bSuccess, Completion)
end

function lt_PuzzleChildInstance:OnLoad(Context)
  local ChildInstance = self.Owner.PuzzleManager:CreateChildPuzzleInternal(self.Owner, self)
  if nil == ChildInstance then
    _SP.Logger.LogError("[Puzzle] ChildInstance OnLoad failed, OwnerUID=%s, ObjectID=%s, ChildPuzzleID=%s", tostring(self.Owner.InstanceUID), tostring(self.ObjectID), tostring(self.ChildPuzzleID))
    return false
  end
  self.ChildInstance = ChildInstance
  self.ChildInstanceSerialNumber = ChildInstance.SerialNumber
  self.Owner.bLastLayer = false
  if ChildInstance.bConstructionAborted then
    return false
  end
  if ChildInstance.PuzzleState == self.Owner.ParentSubModule.SubModuleConfig.PuzzleStateType.DataReady then
    self:OnChildDataReady(true, self.LoadCompletion)
  end
  return true
end

function lt_PuzzleChildInstance:OnCancelLoad()
  if self.ChildInstance ~= nil and nil ~= self.ChildInstance.DataReadyDelegate then
    self.ChildInstance.DataReadyDelegate:UnBind()
    self.ChildInstance.DataReadyDelegate = nil
  end
end

function lt_PuzzleChildInstance:OnChildObjectsReady(bSuccess, Completion)
  if self.Phase ~= Phase.Creating or self.CreateCompletion ~= Completion or self.OwnerSerialNumber ~= self.Owner.SerialNumber then
    return
  end
  self:CompleteCreate(true == bSuccess, Completion)
end

function lt_PuzzleChildInstance:OnCreate(Context)
  if self.ChildInstance:IsPuzzleObjectsReady() then
    local PuzzleStateType = self.Owner.ParentSubModule.SubModuleConfig.PuzzleStateType
    self:CompleteCreate(self.ChildInstance.PuzzleState == PuzzleStateType.PuzzleObjectsReady)
    return true
  end
  self.ChildInstance.OnPuzzleObjectsReady:Bind(self, self.OnChildObjectsReady, self.CreateCompletion)
  self.Owner.ParentSubModule.SubSystems.PuzzleLoadingSystem:CreateChildObjectsInternal(self.ChildInstance)
  if self.ChildInstance:IsPuzzleObjectsReady() then
    local PuzzleStateType = self.Owner.ParentSubModule.SubModuleConfig.PuzzleStateType
    self:OnChildObjectsReady(self.ChildInstance.PuzzleState == PuzzleStateType.PuzzleObjectsReady, self.CreateCompletion)
  end
  return true
end

function lt_PuzzleChildInstance:OnCancelCreate()
  if self.ChildInstance ~= nil and nil ~= self.ChildInstance.OnPuzzleObjectsReady then
    self.ChildInstance.OnPuzzleObjectsReady:UnBind()
  end
end

function lt_PuzzleChildInstance:GetCreateTransform(Context)
  if Context.Transform ~= nil then
    return Context.Transform
  end
  local bFinished = nil ~= self.Owner and self.Owner.PuzzleInitState == self.Owner.PuzzleInitStateType.Finish and self.FinishStateConfigValid
  return bFinished and self.FinishedTransform or self.ActiveTransform
end

function lt_PuzzleChildInstance:GetInitialTransform()
  return self:GetCreateTransform({})
end

function lt_PuzzleChildInstance:GetActiveTransform()
  return self.ActiveTransform
end

function lt_PuzzleChildInstance:GetState()
  local ChildInstance = self:GetChildInstance()
  if not self:IsReady() or nil == ChildInstance then
    return nil
  end
  return ChildInstance.GameplayState
end

function lt_PuzzleChildInstance:GetPuzzleState()
  local ChildInstance = self:GetChildInstance()
  if not self:IsReady() or nil == ChildInstance then
    return nil
  end
  return ChildInstance.GameplayState
end

function lt_PuzzleChildInstance:SetPuzzleState(TargetState)
  local ChildInstance = self:GetChildInstance()
  if nil == ChildInstance or not ChildInstance:IsPuzzleObjectsReady() then
    _SP.Logger.LogError("[Puzzle] PuzzleObject capability error: %s, Detail=%s", self:GetIdentity(), "child instance is not available")
    return false
  end
  ChildInstance.GameplayState = TargetState
  return true
end

function lt_PuzzleChildInstance:IsReady()
  if not PuzzleObjectBase.IsReady(self) then
    return false
  end
  local ChildInstance = self:GetChildInstance()
  return nil ~= ChildInstance and ChildInstance:IsPuzzleObjectsReady()
end

function lt_PuzzleChildInstance:GetChildInstance()
  local ChildInstance = self.ChildInstance
  if nil == ChildInstance or ChildInstance.bRealDestroy or ChildInstance.SerialNumber ~= self.ChildInstanceSerialNumber then
    return nil
  end
  if self.Owner.PuzzleManager:GetPuzzleInstanceInternal(ChildInstance.InstanceUID) ~= ChildInstance then
    return nil
  end
  return ChildInstance
end

function lt_PuzzleChildInstance:GetTransform()
  local ChildInstance = self:GetChildInstance()
  return ChildInstance and ChildInstance:GetInstanceTransform() or nil
end

function lt_PuzzleChildInstance:GetHandle()
  return nil
end

function lt_PuzzleChildInstance:GetInteractingObjectInstanceID()
  return nil
end

function lt_PuzzleChildInstance:OnSetVisibility(bHidden)
  local ChildInstance = self:GetChildInstance()
  if nil == ChildInstance then
    return
  end
  if bHidden then
    ChildInstance:HidePuzzle()
  else
    ChildInstance:ShowPuzzle()
  end
end

function lt_PuzzleChildInstance:OnReset(Transform, bWaitVFX, Reason, Source, ResetSource)
  local ChildInstance = self:GetChildInstance()
  return nil ~= ChildInstance and ChildInstance:ResetPuzzleInstance(bWaitVFX, Reason, Source, ResetSource)
end

function lt_PuzzleChildInstance:OnRestart()
  self.ActiveTransform, self.FinishedTransform = self.Owner:GetPuzzleObjectTransforms(self.Index)
  if self.Phase == Phase.Initialized then
    return true
  end
  local ChildInstance = self:GetChildInstance()
  if nil == ChildInstance then
    return false
  end
  local bRestarted = ChildInstance:Restart(self.ActiveTransform)
  if bRestarted then
    self.ChildFinishResult = nil
  end
  return bRestarted
end

function lt_PuzzleChildInstance:OnPrepareActive()
  local ChildInstance = self:GetChildInstance()
  return ChildInstance and ChildInstance:PrepareActive() or PuzzleConfig.ActivationResult.Failed
end

function lt_PuzzleChildInstance:OnActive()
  local ChildInstance = self:GetChildInstance()
  return nil ~= ChildInstance and ChildInstance:Active()
end

function lt_PuzzleChildInstance:OnDeActive()
  local ChildInstance = self:GetChildInstance()
  if nil ~= ChildInstance then
    ChildInstance:DeActive()
  end
end

function lt_PuzzleChildInstance:OnPause(PauseReason)
  local ChildInstance = self:GetChildInstance()
  if nil ~= ChildInstance then
    ChildInstance:PausePuzzle(PauseReason)
  end
end

function lt_PuzzleChildInstance:OnResume(PauseReason)
  local ChildInstance = self:GetChildInstance()
  if nil ~= ChildInstance then
    ChildInstance:ResumePuzzle(PauseReason)
  end
end

function lt_PuzzleChildInstance:OnRuntimeTick(DeltaTime)
  local ChildInstance = self:GetChildInstance()
  if nil ~= ChildInstance then
    ChildInstance:OnRuntimeTick(DeltaTime)
  end
end

function lt_PuzzleChildInstance:HasRuntimeWork()
  local ChildInstance = self:GetChildInstance()
  return nil ~= ChildInstance and ChildInstance:HasRuntimeWork()
end

function lt_PuzzleChildInstance:OnFinish(Context)
  local ChildInstance = self:GetChildInstance()
  if nil == ChildInstance then
    return false
  end
  if nil ~= self.ChildFinishResult then
    self:CompleteFinish(self.ChildFinishResult)
    return true
  end
  if ChildInstance:IsActive() then
    ChildInstance:FinishDeferred(true)
    return true
  end
  if ChildInstance.PuzzleState == PuzzleConfig.PuzzleStateType.Finishing then
    return true
  end
  return false
end

function lt_PuzzleChildInstance:OnChildFinished(ChildInstance, bResult)
  if self.bDestroying or self:GetChildInstance() ~= ChildInstance or self.OwnerSerialNumber ~= self.Owner.SerialNumber then
    return
  end
  self.ChildFinishResult = bResult
  if self.FinishCompletion ~= nil then
    self:CompleteFinish(bResult)
  end
end

function lt_PuzzleChildInstance:OnUninitialize()
  local ChildInstance = self:GetChildInstance()
  self.ChildInstance = nil
  self.ChildInstanceSerialNumber = nil
  if nil ~= ChildInstance then
    self.Owner.ParentSubModule.SubSystems.PuzzleLoadingSystem:RequestDestroy(ChildInstance.InstanceUID)
  end
end

function lt_PuzzleChildInstance:GetBlackboardOverride()
  local PuzzleContainer = self.Owner:GetPuzzleContainer()
  if PuzzleContainer and PuzzleContainer.PuzzleObjects:IsValidIndex(self.Index) then
    return PuzzleContainer.PuzzleObjects:GetRef(self.Index).ChildPuzzleBlackboardOverride
  else
    return nil
  end
end

return lt_PuzzleChildInstance
