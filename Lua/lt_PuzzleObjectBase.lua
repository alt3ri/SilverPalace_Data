local lt_PuzzleObjectBase = _SP.LuaClass()
lt_PuzzleObjectBase.PuzzleObjectPhase = {
  Initialized = 1,
  Loading = 2,
  Loaded = 3,
  Creating = 4,
  Ready = 5,
  Finishing = 6,
  Finished = 7,
  Failed = 8,
  Uninitialized = 9
}
lt_PuzzleObjectBase.PuzzleObjectOperation = {
  Load = 1,
  Create = 2,
  Finish = 3,
  Reset = 4,
  Active = 5,
  SetVisibility = 6,
  RegisterLogicEventKeyAction = 8,
  ExecuteLogicEventKeyAction = 9,
  SetHeadIconHidden = 10,
  Restart = 11,
  SetPuzzleState = 12
}
local PuzzleConfig = require("Module/CommonSubModule/SubModule_Puzzle/SMC_Common_Puzzle")
local Phase = lt_PuzzleObjectBase.PuzzleObjectPhase
local PuzzleObjectOperation = lt_PuzzleObjectBase.PuzzleObjectOperation
local ObjectType = PuzzleConfig.ObjectType
local VisibilitySource = PuzzleConfig.VisibilitySource

function lt_PuzzleObjectBase:OnConstruct()
end

function lt_PuzzleObjectBase:OnConstruct_Base(Owner, OwnerSerialNumber, Index, ObjectID, ObjectData)
  self.Owner = Owner
  self.OwnerSerialNumber = OwnerSerialNumber
  self.SerialNumber = self.OwnerSerialNumber
  self.PuzzleID = Owner.PuzzleID
  self.InstanceUID = Owner.InstanceUID
  self.Index = Index
  self.ObjectID = ObjectID
  self.ObjectType = ObjectType.Unknown
  self.Phase = Phase.Initialized
  self.bActive = false
  self.bPaused = false
  self.HiddenSources = {
    [VisibilitySource.InstanceLocal] = false,
    [VisibilitySource.Inherited] = false,
    [VisibilitySource.Disable] = false,
    [VisibilitySource.Visibility] = false
  }
  self.PendingVisibility = nil
  self.bUninitialized = false
  self.bDestroying = false
  self.LoadCompletion = nil
  self.CreateCompletion = nil
  self.FinishCompletion = nil
  self.LogicEventKeyActionMap = {}
  self:OnObjectConstruct(ObjectData)
end

function lt_PuzzleObjectBase:GetOwner()
  return self.Owner
end

function lt_PuzzleObjectBase:Initialize(Owner, OwnerSerialNumber, Index, ObjectID, ObjectData)
  return self:OnConstruct_Base(Owner, OwnerSerialNumber, Index, ObjectID, ObjectData)
end

function lt_PuzzleObjectBase:GetIndex()
  return self.Index
end

function lt_PuzzleObjectBase:GetObjectID()
  return self.ObjectID
end

function lt_PuzzleObjectBase:GetObjectType()
  return self.ObjectType or ObjectType.Unknown
end

function lt_PuzzleObjectBase:GetPhase()
  return self.Phase
end

function lt_PuzzleObjectBase:GetPhaseName()
  for Name, Value in pairs(Phase) do
    if Value == self.Phase then
      return Name
    end
  end
  return tostring(self.Phase)
end

function lt_PuzzleObjectBase:IsLoaded()
  return self.Phase == Phase.Loaded or self.Phase == Phase.Creating or self.Phase == Phase.Ready or self.Phase == Phase.Finishing or self.Phase == Phase.Finished
end

function lt_PuzzleObjectBase:IsReady()
  return self.Phase == Phase.Ready or self.Phase == Phase.Finishing or self.Phase == Phase.Finished
end

function lt_PuzzleObjectBase:IsCreated()
  return self:IsReady()
end

function lt_PuzzleObjectBase:IsFinished()
  return self.Phase == Phase.Finished
end

function lt_PuzzleObjectBase:IsUninitialized()
  return self.Phase == Phase.Uninitialized or self.bUninitialized == true
end

function lt_PuzzleObjectBase:GetDebugContext()
  return {
    PuzzleID = self.PuzzleID,
    InstanceUID = self.InstanceUID,
    PuzzleObjectID = self.ObjectID,
    Index = self.Index,
    ObjectType = self:GetObjectType(),
    OwnerSerialNumber = self.OwnerSerialNumber,
    Phase = self.Phase
  }
end

function lt_PuzzleObjectBase:GetIdentity()
  local Context = self:GetDebugContext()
  return string.format("PuzzleID=%s,InstanceUID=%s,PuzzleObjectID=%s,ObjectType=%s,OwnerSerial=%s", tostring(Context.PuzzleID), tostring(Context.InstanceUID), tostring(Context.PuzzleObjectID), tostring(Context.ObjectType), tostring(Context.OwnerSerialNumber))
end

function lt_PuzzleObjectBase:IsCallbackTargetCurrent()
  if self.Owner == nil or self.OwnerSerialNumber ~= self.Owner.SerialNumber or self.Owner.PuzzleManager:GetPuzzleInstanceInternal(self.InstanceUID) ~= self.Owner then
    return false
  end
  return true
end

function lt_PuzzleObjectBase:InvokeCompletion(Completion, bSuccess)
  if not self:IsCallbackTargetCurrent() then
    _SP.Logger.LogWarn("[Puzzle] stale PuzzleObject completion ignored: %s, Operation=%s", self:GetIdentity(), tostring(Completion.Operation))
    return
  end
  local Target = Completion.CallbackTarget
  if nil ~= Target then
    Completion.Callback(Target, self, bSuccess, Completion.Context)
  else
    Completion.Callback(self, bSuccess, Completion.Context)
  end
end

function lt_PuzzleObjectBase:CompleteLoad(bSuccess, ExpectedCompletion)
  local Completion = self.LoadCompletion
  if nil ~= ExpectedCompletion and Completion ~= ExpectedCompletion then
    return false
  end
  if nil == Completion then
    _SP.Logger.LogWarn("[Puzzle] duplicate PuzzleObject completion ignored: %s, Operation=Load", self:GetIdentity())
    return false
  end
  if not self:IsCallbackTargetCurrent() then
    return false
  end
  self.LoadCompletion = nil
  if bSuccess then
    self.Phase = Phase.Loaded
  elseif self.Phase ~= Phase.Uninitialized then
    self.Phase = Phase.Failed
  end
  self:InvokeCompletion(Completion, bSuccess)
  return true
end

function lt_PuzzleObjectBase:CompleteCreate(bSuccess, ExpectedCompletion)
  local Completion = self.CreateCompletion
  if nil ~= ExpectedCompletion and Completion ~= ExpectedCompletion then
    return false
  end
  if nil == Completion then
    _SP.Logger.LogWarn("[Puzzle] duplicate PuzzleObject completion ignored: %s, Operation=Create", self:GetIdentity())
    return false
  end
  if not self:IsCallbackTargetCurrent() then
    return false
  end
  self.CreateCompletion = nil
  if bSuccess then
    self.Phase = Phase.Ready
  elseif self.Phase ~= Phase.Uninitialized then
    self.Phase = Phase.Failed
  end
  self:InvokeCompletion(Completion, bSuccess)
  return true
end

function lt_PuzzleObjectBase:CompleteFinish(bSuccess, ExpectedCompletion)
  local Completion = self.FinishCompletion
  if nil ~= ExpectedCompletion and Completion ~= ExpectedCompletion then
    return false
  end
  if nil == Completion then
    _SP.Logger.LogWarn("[Puzzle] duplicate PuzzleObject completion ignored: %s, Operation=Finish", self:GetIdentity())
    return false
  end
  if not self:IsCallbackTargetCurrent() then
    return false
  end
  self.FinishCompletion = nil
  bSuccess = true == bSuccess
  if bSuccess then
    self.Phase = Phase.Finished
  elseif self.Phase ~= Phase.Uninitialized then
    self.Phase = Phase.Failed
  end
  self:InvokeCompletion(Completion, bSuccess)
  return true
end

function lt_PuzzleObjectBase:Load(Context, CallbackTarget, CompletionCallback)
  if self.Phase ~= Phase.Initialized then
    _SP.Logger.LogError("[Puzzle] PuzzleObject capability error: %s, Detail=%s", self:GetIdentity(), "invalid phase " .. tostring(self.Phase))
    local Rejected = {
      Operation = PuzzleObjectOperation.Load,
      CallbackTarget = CallbackTarget,
      Callback = CompletionCallback,
      Context = Context
    }
    self:InvokeCompletion(Rejected, false)
    return false
  end
  if self.LoadCompletion ~= nil then
    _SP.Logger.LogWarn("[Puzzle] PuzzleObject operation already pending: %s, Operation=Load", self:GetIdentity())
    return false
  end
  local Completion = {
    Operation = PuzzleObjectOperation.Load,
    CallbackTarget = CallbackTarget,
    Callback = CompletionCallback,
    Context = Context
  }
  self.LoadCompletion = Completion
  self.Phase = Phase.Loading
  local bStarted = self:OnLoad(Context) ~= false
  if not bStarted and self.LoadCompletion == Completion then
    self:CompleteLoad(false)
  end
  return true
end

function lt_PuzzleObjectBase:Create(Context, CallbackTarget, CompletionCallback)
  if self.Phase ~= Phase.Loaded then
    _SP.Logger.LogError("[Puzzle] PuzzleObject capability error: %s, Detail=%s", self:GetIdentity(), "invalid phase " .. tostring(self.Phase))
    local Rejected = {
      Operation = PuzzleObjectOperation.Create,
      CallbackTarget = CallbackTarget,
      Callback = CompletionCallback,
      Context = Context
    }
    self:InvokeCompletion(Rejected, false)
    return false
  end
  if self.CreateCompletion ~= nil then
    _SP.Logger.LogWarn("[Puzzle] PuzzleObject operation already pending: %s, Operation=Create", self:GetIdentity())
    return false
  end
  local Completion = {
    Operation = PuzzleObjectOperation.Create,
    CallbackTarget = CallbackTarget,
    Callback = CompletionCallback,
    Context = Context
  }
  self.CreateCompletion = Completion
  self.Phase = Phase.Creating
  local bStarted = self:OnCreate(Context) ~= false
  if not bStarted and self.CreateCompletion == Completion then
    self:CompleteCreate(false)
  end
  return true
end

function lt_PuzzleObjectBase:Finish(Context, CallbackTarget, CompletionCallback)
  if self.Phase ~= Phase.Ready then
    _SP.Logger.LogError("[Puzzle] PuzzleObject capability error: %s, Detail=%s", self:GetIdentity(), "invalid phase " .. tostring(self.Phase))
    local Rejected = {
      Operation = PuzzleObjectOperation.Finish,
      CallbackTarget = CallbackTarget,
      Callback = CompletionCallback,
      Context = Context
    }
    self:InvokeCompletion(Rejected, false)
    return false
  end
  if self.FinishCompletion ~= nil then
    _SP.Logger.LogWarn("[Puzzle] PuzzleObject operation already pending: %s, Operation=Finish", self:GetIdentity())
    return false
  end
  local Completion = {
    Operation = PuzzleObjectOperation.Finish,
    CallbackTarget = CallbackTarget,
    Callback = CompletionCallback,
    Context = Context
  }
  self.FinishCompletion = Completion
  self.Phase = Phase.Finishing
  local bStarted = self:OnFinish(Context) ~= false
  if not bStarted and self.FinishCompletion == Completion then
    self:CompleteFinish(false)
  end
  return true
end

function lt_PuzzleObjectBase:CancelLoad()
  local Completion = self.LoadCompletion
  if nil == Completion then
    return false
  end
  self:OnCancelLoad()
  return self:CompleteLoad(false)
end

function lt_PuzzleObjectBase:CancelCreate()
  local Completion = self.CreateCompletion
  if nil == Completion then
    return false
  end
  self:OnCancelCreate()
  return self:CompleteCreate(false)
end

function lt_PuzzleObjectBase:CancelFinish()
  local Completion = self.FinishCompletion
  if nil == Completion then
    return false
  end
  self:OnCancelFinish()
  return self:CompleteFinish(false)
end

function lt_PuzzleObjectBase:Cancel(Operation)
  if nil == Operation then
    local bChanged = false
    bChanged = self:CancelLoad() or bChanged
    bChanged = self:CancelCreate() or bChanged
    bChanged = self:CancelFinish() or bChanged
    return bChanged
  end
  if Operation == PuzzleObjectOperation.Load then
    return self:CancelLoad()
  elseif Operation == PuzzleObjectOperation.Create then
    return self:CancelCreate()
  elseif Operation == PuzzleObjectOperation.Finish then
    return self:CancelFinish()
  end
  return false
end

function lt_PuzzleObjectBase:CancelOperation(Operation)
  return self:Cancel(Operation)
end

function lt_PuzzleObjectBase:Reset(Transform, bWaitVFX, Reason, Source, ResetSource)
  if self.bDestroying or self.Phase ~= Phase.Ready or not self.bActive then
    _SP.Logger.LogError("[Puzzle] PuzzleObject capability error: %s, Detail=%s", self:GetIdentity(), "object is not Active")
    return false
  end
  return self:OnReset(Transform, bWaitVFX, Reason, Source, ResetSource) == true
end

function lt_PuzzleObjectBase:Restart()
  if self.bDestroying or self.Phase ~= Phase.Initialized and self.Phase ~= Phase.Loaded and self.Phase ~= Phase.Ready and self.Phase ~= Phase.Finished and self.Phase ~= Phase.Failed then
    _SP.Logger.LogError("[Puzzle] PuzzleObject capability error: %s, Detail=%s", self:GetIdentity(), "invalid phase " .. tostring(self.Phase))
    return false
  end
  if self:OnRestart() ~= true then
    return false
  end
  if self.Phase == Phase.Finished or self.Phase == Phase.Failed then
    self.Phase = Phase.Ready
  end
  self.bActive = false
  return true
end

function lt_PuzzleObjectBase:PrepareActive()
  if self.bDestroying or self.Phase == Phase.Failed or self.Phase == Phase.Finishing or self.Phase == Phase.Finished then
    return PuzzleConfig.ActivationResult.Failed
  end
  if self.Phase ~= Phase.Ready then
    return PuzzleConfig.ActivationResult.Pending
  end
  return self:OnPrepareActive()
end

function lt_PuzzleObjectBase:OnPrepareActive()
  return PuzzleConfig.ActivationResult.Ready
end

function lt_PuzzleObjectBase:OnRuntimeTick(DeltaTime)
end

function lt_PuzzleObjectBase:HasRuntimeWork()
  return false
end

function lt_PuzzleObjectBase:Active()
  if self.Phase ~= Phase.Ready then
    _SP.Logger.LogError("[Puzzle] PuzzleObject capability error: %s, Detail=%s", self:GetIdentity(), "object is not Ready")
    return false
  end
  if self.bActive then
    return true
  end
  self.bActive = true
  local bResult = self:OnActive()
  if false == bResult then
    self.bActive = false
    _SP.Logger.LogError("[Puzzle] PuzzleObject capability error: %s, Detail=%s", self:GetIdentity(), "activation failed")
    return false
  end
  return true
end

function lt_PuzzleObjectBase:DeActive()
  local bWasActive = self.bActive
  self.bActive = false
  self:OnDeActive()
  return bWasActive
end

function lt_PuzzleObjectBase:Deactivate()
  return self:DeActive()
end

function lt_PuzzleObjectBase:SetActive(bActive)
  if true == bActive then
    return self:Active()
  end
  return self:DeActive()
end

function lt_PuzzleObjectBase:IsActive()
  return self.bActive == true
end

function lt_PuzzleObjectBase:IsPaused()
  return self.bPaused == true
end

function lt_PuzzleObjectBase:Pause(PauseReason, bFirstPause)
  self.bPaused = true
  self:OnPause(PauseReason, bFirstPause)
  return bFirstPause
end

function lt_PuzzleObjectBase:Resume(PauseReason, bLastResume)
  if bLastResume then
    self.bPaused = false
  end
  self:OnResume(PauseReason, bLastResume)
  return bLastResume
end

function lt_PuzzleObjectBase:IsHidden()
  for Source, bHidden in pairs(self.HiddenSources) do
    if true == bHidden then
      return true
    end
  end
  return false
end

function lt_PuzzleObjectBase:IsVisible()
  return not self:IsHidden()
end

function lt_PuzzleObjectBase:SetVisibility(Source, bHidden)
  if self.HiddenSources[Source] == nil then
    _SP.Logger.LogError("[Puzzle] PuzzleObject capability error: %s, Detail=%s", self:GetIdentity(), "unknown visibility source " .. tostring(Source))
    return false
  end
  local bOldHidden = self:IsHidden()
  self.HiddenSources[Source] = true == bHidden
  local bNewHidden = self:IsHidden()
  self.PendingVisibility = bNewHidden
  if bOldHidden ~= bNewHidden and self:IsReady() then
    self:OnSetVisibility(bNewHidden)
  end
  return bOldHidden ~= bNewHidden
end

function lt_PuzzleObjectBase:NotifyStateChanged(ID, LastState, CurrentState)
  if self.Owner ~= nil then
    return self.Owner:OnPuzzleObjectStateChanged(ID, LastState, CurrentState, self.ObjectID)
  end
end

function lt_PuzzleObjectBase:GetState()
  return nil
end

function lt_PuzzleObjectBase:GetPuzzleState()
  return nil
end

function lt_PuzzleObjectBase:SetPuzzleState(TargetState)
  _SP.Logger.LogError("[Puzzle] PuzzleObject capability error: %s, Detail=%s", self:GetIdentity(), "SetPuzzleState is not supported")
  return false
end

function lt_PuzzleObjectBase:GetTransform()
  return nil
end

function lt_PuzzleObjectBase:GetInitialTransform()
  return nil
end

function lt_PuzzleObjectBase:GetActiveTransform()
  return self:GetInitialTransform()
end

function lt_PuzzleObjectBase:GetHandle()
  return nil
end

function lt_PuzzleObjectBase:GetInteractingObjectInstanceID()
  return nil
end

function lt_PuzzleObjectBase:GetCurrentState()
  return self:GetState()
end

function lt_PuzzleObjectBase:GetObjectTransform()
  return self:GetTransform()
end

function lt_PuzzleObjectBase:RegisterLogicEventKeyAction(LogicEventKey, Action)
  if nil == LogicEventKey or nil == Action then
    _SP.Logger.LogError("[Puzzle] PuzzleObject capability error: %s, Detail=%s", self:GetIdentity(), "key or action is nil")
    return false
  end
  self.LogicEventKeyActionMap[LogicEventKey] = Action
  return true
end

function lt_PuzzleObjectBase:OnCanExecuteLogicEventKey(LogicEventKey)
  return self:GetHandle() ~= nil
end

function lt_PuzzleObjectBase:ExecuteLogicEventKeyAction(LogicEventKey, ...)
  local Action = self.LogicEventKeyActionMap[LogicEventKey]
  if nil == Action then
    return false, false
  end
  if not self:OnCanExecuteLogicEventKey(LogicEventKey) then
    _SP.Logger.LogWarn("[Puzzle] PuzzleObject capability error: %s, Detail=%s, LogicKey=%s", self:GetIdentity(), "logic key is not supported or object is not Ready", tostring(LogicEventKey))
    return true, false
  end
  return true, Action:Execute(...) ~= false
end

function lt_PuzzleObjectBase:GetHeadIconInfoID()
  return nil
end

function lt_PuzzleObjectBase:GetHeadIconWorldLocation()
  return nil
end

function lt_PuzzleObjectBase:CreateHeadIcon()
  return false
end

function lt_PuzzleObjectBase:DestroyHeadIcon()
end

function lt_PuzzleObjectBase:IsHeadIconHidden()
  return false
end

function lt_PuzzleObjectBase:SetHeadIconHidden(bHidden)
  _SP.Logger.LogError("[Puzzle] PuzzleObject capability error: %s, Detail=%s", self:GetIdentity(), "head icon is not supported")
  return false
end

function lt_PuzzleObjectBase:SetHeadIconHide(bHidden)
  return self:SetHeadIconHidden(bHidden)
end

function lt_PuzzleObjectBase:OnObjectConstruct(Owner, OwnerSerialNumber, Index, ObjectID, ObjectData)
end

function lt_PuzzleObjectBase:OnLoad(Context)
  return false
end

function lt_PuzzleObjectBase:OnCreate(Context)
  return false
end

function lt_PuzzleObjectBase:FinalizeCreate()
  return true
end

function lt_PuzzleObjectBase:OnFinish(Context)
  return true
end

function lt_PuzzleObjectBase:OnCancelLoad()
end

function lt_PuzzleObjectBase:OnCancelCreate()
end

function lt_PuzzleObjectBase:OnCancelFinish()
end

function lt_PuzzleObjectBase:OnReset(Transform, bWaitVFX, Reason, Source, ResetSource)
  return true
end

function lt_PuzzleObjectBase:OnRestart()
  return true
end

function lt_PuzzleObjectBase:OnActive()
  return true
end

function lt_PuzzleObjectBase:OnDeActive()
end

function lt_PuzzleObjectBase:OnPause(PauseReason, bFirstPause)
end

function lt_PuzzleObjectBase:OnResume(PauseReason, bLastResume)
end

function lt_PuzzleObjectBase:OnSetVisibility(bHidden)
end

function lt_PuzzleObjectBase:PackInteractingObjectTransform(PuzzleObjectData, ForceFinished)
  return self.Owner:PackPuzzleObjectTransform(PuzzleObjectData, ForceFinished)
end

function lt_PuzzleObjectBase:OnUninitialize()
end

function lt_PuzzleObjectBase:Uninitialize()
  if self.bUninitialized then
    return
  end
  self.bDestroying = true
  self:CancelLoad()
  self:CancelCreate()
  self:CancelFinish()
  self:OnUninitialize()
  self.Phase = Phase.Uninitialized
  self.bUninitialized = true
  self.LoadCompletion = nil
  self.CreateCompletion = nil
  self.FinishCompletion = nil
  self.LogicEventKeyActionMap = nil
  self.PendingVisibility = nil
  self.Owner = nil
end

function lt_PuzzleObjectBase:Destroy()
  return self:Uninitialize()
end

return lt_PuzzleObjectBase
