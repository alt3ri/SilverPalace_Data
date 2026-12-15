local lt_PuzzleInteractingObject = _SP.MakeClass("Module/CommonSubModule/SubModule_Puzzle/PuzzleInstance/lt_PuzzleObjectBase")
local PuzzleObjectBase = require("Module/CommonSubModule/SubModule_Puzzle/PuzzleInstance/lt_PuzzleObjectBase")
local PuzzleConfig = require("Module/CommonSubModule/SubModule_Puzzle/SMC_Common_Puzzle")
local Phase = PuzzleObjectBase.PuzzleObjectPhase
local ObjectType = PuzzleConfig.ObjectType
local InteractingObjectResetReason = UE.EInteractingObjectResetReason

function lt_PuzzleInteractingObject:OnObjectConstruct(ObjectData)
  self.ObjectType = ObjectType.InteractingObject
  self.InteractingObjectID = ObjectData.InteractingObjectID
  self.FinishStateConfigValid = ObjectData.FinishStateConfigValid == true
  self.ActivateState = ObjectData.ActivateState
  self.FinishState = ObjectData.FinishState
  self.IconInfoID = ObjectData.HeadIconId
  self.IconInfoId = self.IconInfoID
  self.WidgetCompID = nil
  self.WidgetCompId = nil
  self.bHeadIconHidden = false
  self.LoadingHandle = nil
  self.ObjectHandle = nil
  self.ActiveTransform = self:PackInteractingObjectTransform(ObjectData, false)
  self.FinishedTransform = self:PackInteractingObjectTransform(ObjectData, true)
end

function lt_PuzzleInteractingObject:GetInteractingObjectID()
  return self.InteractingObjectID
end

function lt_PuzzleInteractingObject:OnLoadingOver(InstanceID, LoadingHandle, Completion)
  if self.Phase ~= Phase.Loading or self.LoadCompletion ~= Completion or self.LoadingHandle ~= LoadingHandle then
    return
  end
  self.LoadingHandle.OnLoadingOver:UnBind()
  self.LoadingHandle.OnLoadingFailed:UnBind()
  self:CompleteLoad(true, Completion)
end

function lt_PuzzleInteractingObject:OnLoadingFailed(InstanceID, LoadingHandle, Completion)
  if self.Phase ~= Phase.Loading or self.LoadCompletion ~= Completion or self.LoadingHandle ~= LoadingHandle then
    return
  end
  self.LoadingHandle.OnLoadingOver:UnBind()
  self.LoadingHandle.OnLoadingFailed:UnBind()
  self:CompleteLoad(false, Completion)
end

function lt_PuzzleInteractingObject:OnLoad(Context)
  if self.InteractingObjectID == nil then
    return false
  end
  local Owner = self.Owner
  local LoadSystem = Owner.PuzzleManager:GetInteractingSystem()
  local AssetTag = Owner.ParentSubModule.SubModuleConfig.AssetLoadTag
  local LoadingHandle = LoadSystem:LoadInteractingObject(self.InteractingObjectID, AssetTag)
  if nil == LoadingHandle then
    return false
  end
  self.LoadingHandle = LoadingHandle
  LoadingHandle.OnLoadingOver:Bind(self, lt_PuzzleInteractingObject.OnLoadingOver, LoadingHandle, self.LoadCompletion)
  LoadingHandle.OnLoadingFailed:Bind(self, lt_PuzzleInteractingObject.OnLoadingFailed, LoadingHandle, self.LoadCompletion)
  if LoadingHandle:GetIsLoadingFinish() or LoadingHandle.bHaveProcessed == true then
    self:OnLoadingOver(self.InteractingObjectID, LoadingHandle, self.LoadCompletion)
  end
  return true
end

function lt_PuzzleInteractingObject:OnCancelLoad()
  if self.LoadingHandle ~= nil then
    self.LoadingHandle.OnLoadingOver:UnBind()
    self.LoadingHandle.OnLoadingFailed:UnBind()
    self.LoadingHandle:Cancel()
    self.LoadingHandle:OnUnInitialize()
  end
  self.LoadingHandle = nil
end

function lt_PuzzleInteractingObject:OnCancelCreate()
  if self.ObjectHandle then
    self.ObjectHandle.Delegate_OnInteractingCreateOver:UnBind()
    self.ObjectHandle.Delegate_OnInteractingStateChange:UnBind()
    self.ObjectHandle:DestroyInteractingObject()
  end
  self.ObjectHandle = nil
end

function lt_PuzzleInteractingObject:GetCreateTransform(Context)
  if Context.Transform ~= nil then
    return Context.Transform
  end
  local bUseFinished = self.Owner.PuzzleInitState == self.Owner.PuzzleInitStateType.Finish and self.FinishStateConfigValid
  return bUseFinished and self.FinishedTransform or self.ActiveTransform
end

function lt_PuzzleInteractingObject:GetStartState(Context)
  if Context.StartState ~= nil then
    return Context.StartState
  end
  local bUseFinished = self.Owner.PuzzleInitState == self.Owner.PuzzleInitStateType.Finish and self.FinishStateConfigValid
  return bUseFinished and self.FinishState or self.ActivateState
end

function lt_PuzzleInteractingObject:OnCreate(Context)
  local Transform = self:GetCreateTransform(Context)
  local ObjectHandle = self.LoadingHandle:CreateLoadedInteractingObject(Transform, self:GetStartState(Context), false)
  if nil == ObjectHandle then
    return false
  end
  self.ObjectHandle = ObjectHandle
  ObjectHandle.Delegate_OnInteractingCreateOver:Bind(self, self.OnCreateOver, ObjectHandle, self.CreateCompletion)
  ObjectHandle.Delegate_OnInteractingStateChange:Bind(self, self.OnStateChanged)
  if ObjectHandle:IsInteractingObjectCreated() then
    self:OnCreateOver(ObjectHandle.InteractingObjectInstanceID, ObjectHandle, self.CreateCompletion)
  end
  return true
end

function lt_PuzzleInteractingObject:OnCreateOver(InstanceID, ObjectHandle, Completion)
  if self.Phase ~= Phase.Creating or self.ObjectHandle ~= ObjectHandle or self.CreateCompletion ~= Completion or self.bDestroying or not self:IsCallbackTargetCurrent() then
    _SP.Logger.LogWarn("[Puzzle] stale CreateOver ignored: %s", self:GetIdentity())
    return
  end
  self.ObjectHandle.Delegate_OnInteractingCreateOver:UnBind()
  if not self:FinalizeCreate() then
    self:CompleteCreate(false, Completion)
    return
  end
  self:CompleteCreate(true, Completion)
end

function lt_PuzzleInteractingObject:FinalizeCreate()
  if self.ObjectHandle == nil then
    _SP.Logger.LogError("[PuzzleLoading] FinalizeCreate missing ObjectHandle, PuzzleID=%s, ObjectID=%s, Phase=%s", tostring(self.PuzzleID), tostring(self.ObjectID), tostring(self.Phase))
    return false
  end
  local ActualInstanceID = self.ObjectHandle.InteractingObjectInstanceID
  if not self.Owner:RegisterInteractingObject(self, ActualInstanceID) then
    return false
  end
  self.ObjectHandle:SetInteractingActorIdentifier(self.Owner.PuzzleID)
  self:CreateHeadIcon()
  if nil ~= self.PendingVisibility then
    self.ObjectHandle:SetHideInGame(self.PendingVisibility, false)
  end
  return true
end

function lt_PuzzleInteractingObject:OnInteractingObjectCreateOver(InstanceID)
  return self:OnCreateOver(InstanceID, self.ObjectHandle, self.CreateCompletion)
end

function lt_PuzzleInteractingObject:OnStateChanged(ID, LastState, CurrentState)
  if self:IsUninitialized() or self.OwnerSerialNumber ~= self.Owner.SerialNumber then
    return
  end
  self:NotifyStateChanged(ID, LastState, CurrentState)
end

function lt_PuzzleInteractingObject:GetState()
  local Handle = self:GetHandle()
  if nil == Handle then
    return nil
  end
  return Handle:GetCurrentInteractingObjectState()
end

function lt_PuzzleInteractingObject:GetPuzzleState()
  return self.Owner.GameplayState
end

function lt_PuzzleInteractingObject:SetPuzzleState(TargetState)
  self.Owner.GameplayState = TargetState
  return true
end

function lt_PuzzleInteractingObject:GetTransform()
  local Handle = self:GetHandle()
  if nil == Handle then
    return nil
  end
  return Handle:GetInteractingObjectActorTransform()
end

function lt_PuzzleInteractingObject:GetInitialTransform()
  local bUseFinished = self.Owner.PuzzleInitState == self.Owner.PuzzleInitStateType.Finish and self.FinishStateConfigValid
  return bUseFinished and self.FinishedTransform or self.ActiveTransform
end

function lt_PuzzleInteractingObject:GetActiveTransform()
  return self.ActiveTransform
end

function lt_PuzzleInteractingObject:GetHandle()
  return self.ObjectHandle
end

function lt_PuzzleInteractingObject:GetInteractingObjectInstanceID()
  local Handle = self:GetHandle()
  if nil == Handle then
    return nil
  end
  return Handle.InteractingObjectInstanceID
end

function lt_PuzzleInteractingObject:OnCanExecuteLogicEventKey(LogicEventKey)
  local Handle = self:GetHandle()
  return nil ~= Handle and Handle:CheckCurrentStateIsHaveLogicKey(LogicEventKey) == true
end

function lt_PuzzleInteractingObject:OnActive()
  if self.bPaused then
    return true
  end
  local Handle = self:GetHandle()
  if nil == Handle then
    return false
  end
  Handle:SetInteractingObjectActive()
  return true
end

function lt_PuzzleInteractingObject:OnDeActive()
  local Handle = self:GetHandle()
  if nil ~= Handle then
    Handle:SetInteractingObjectDeActive()
  end
end

function lt_PuzzleInteractingObject:OnPause(PauseReason, bFirstPause)
  if bFirstPause then
    self:OnDeActive()
  end
end

function lt_PuzzleInteractingObject:OnResume(PauseReason, bLastResume)
  if bLastResume and self.bActive then
    self:OnActive()
  end
end

function lt_PuzzleInteractingObject:OnSetVisibility(bHidden)
  local Handle = self:GetHandle()
  if nil ~= Handle then
    Handle:SetHideInGame(true == bHidden, false)
  end
end

function lt_PuzzleInteractingObject:OnReset(Transform, bWaitVFX, Reason, Source, ResetSource)
  local FinalReason = Reason or ResetSource or Source or InteractingObjectResetReason.None
  local FinalTransform = Transform or self:GetCreateTransform({})
  return self.ObjectHandle:ResetInteractingObject(FinalTransform, true == bWaitVFX, FinalReason)
end

function lt_PuzzleInteractingObject:OnRestart()
  self.ActiveTransform, self.FinishedTransform = self.Owner:GetPuzzleObjectTransforms(self.Index)
  if self.Phase == Phase.Initialized or self.Phase == Phase.Loaded then
    return true
  end
  if self.Owner.PuzzleInitState == self.Owner.PuzzleInitStateType.Finish and self.FinishStateConfigValid and self.FinishState ~= self.ActivateState then
    _SP.Logger.LogError("[Puzzle] PuzzleObject capability error: %s, Detail=%s", self:GetIdentity(), "existing handle cannot restore a different ActivateState")
    return false
  end
  if not self.ObjectHandle:ResetInteractingObject(self.ActiveTransform, false, InteractingObjectResetReason.Restart) then
    return false
  end
  self:OnDeActive()
  return true
end

function lt_PuzzleInteractingObject:OnFinish(Context)
  self:OnDeActive()
  self:CompleteFinish(true)
  return true
end

function lt_PuzzleInteractingObject:GetHeadIconInfoID()
  return self.IconInfoID
end

function lt_PuzzleInteractingObject:CreateHeadIcon()
  if self.bHeadIconHidden or self.WidgetCompID ~= nil or nil == self.IconInfoID or self.IconInfoID <= 0 then
    return false
  end
  local Manager = self.Owner.PuzzleManager
  local SceneWidgetModule = Manager:GetOtherSubModule("SceneWidgetManager")
  local InstanceID = self.ObjectHandle.InteractingObjectInstanceID
  self.WidgetCompID = SceneWidgetModule:CreateSceneWidget(18, UE.ESPActorType.e_at_Interacting, InstanceID)
  self.WidgetCompId = self.WidgetCompID
  Manager:AddInstanceObjectByWidgetCompID(self.WidgetCompID, self)
  return true
end

function lt_PuzzleInteractingObject:DestroyHeadIcon()
  if self.WidgetCompID == nil then
    return
  end
  local Manager = self.Owner.PuzzleManager
  local SceneWidgetModule = Manager:GetOtherSubModule("SceneWidgetManager")
  SceneWidgetModule:RequestDestroySceneWidget(self.WidgetCompID)
  Manager:RemoveInstanceBySceneWidgetCompID(self.WidgetCompID)
  self.WidgetCompID = nil
  self.WidgetCompId = nil
end

function lt_PuzzleInteractingObject:GetHeadIconWorldLocation()
  local Transform = self:GetTransform()
  if nil == Transform then
    return nil
  end
  local Location = _SP.TypeConversion.toLuaVector(Transform.Translation)
  if nil ~= self.IconInfoID and self.IconInfoID > 0 then
    local IconInfo = self.Owner.PuzzleManager:GetHeadIconInfo(self.IconInfoID)
    if nil ~= IconInfo and nil ~= IconInfo.IconOffset then
      Location.x = Location.x + IconInfo.IconOffset.x
      Location.y = Location.y + IconInfo.IconOffset.y
      Location.z = Location.z + IconInfo.IconOffset.z
    end
  end
  return Location
end

function lt_PuzzleInteractingObject:SetHeadIconHidden(bHidden)
  bHidden = true == bHidden
  if self.bHeadIconHidden == bHidden then
    if not bHidden and self.WidgetCompID == nil then
      return self:CreateHeadIcon()
    end
    return false
  end
  self.bHeadIconHidden = bHidden
  if bHidden then
    self:DestroyHeadIcon()
  else
    self:CreateHeadIcon()
  end
  return true
end

function lt_PuzzleInteractingObject:GetWidgetCompID()
  return self.WidgetCompID
end

function lt_PuzzleInteractingObject:IsHeadIconHidden()
  return self.bHeadIconHidden == true
end

function lt_PuzzleInteractingObject:OnUninitialize()
  self:DestroyHeadIcon()
  if self.ObjectHandle then
    self.ObjectHandle.Delegate_OnInteractingCreateOver:UnBind()
    self.ObjectHandle.Delegate_OnInteractingStateChange:UnBind()
    self.ObjectHandle:DestroyInteractingObject()
  end
  self.ObjectHandle = nil
  self:OnCancelLoad()
end

return lt_PuzzleInteractingObject
