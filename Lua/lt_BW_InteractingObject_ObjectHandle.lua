local lt_BW_InteractingObjet_ObjectHandle = {}
local SubModuleConfig = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/SMC_BW_InteractingObject")

function lt_BW_InteractingObjet_ObjectHandle:OnConstruct()
end

function lt_BW_InteractingObjet_ObjectHandle:InitSpawnInfo(InteractingObjectTypeID, StateAsset, ActorAsset, InteractingObjectTransform, StartState)
  self.InteractingObjectTypeID = InteractingObjectTypeID
  self.StateAsset = StateAsset
  self.ActorAsset = ActorAsset
  self.InteractingObjectTransform = InteractingObjectTransform
  self.StartState = StartState
end

function lt_BW_InteractingObjet_ObjectHandle:ClearSpawnInfo()
  self.InteractingObjectTypeID = nil
  self.StateAsset = nil
  self.ActorAsset = nil
  self.InteractingObjectTransform = nil
  self.StartState = nil
end

function lt_BW_InteractingObjet_ObjectHandle:InitObjectInfo(InteractingInstanceID, LoadingHandle, SubModuleConfig, ObjectLoaderSystem, AutoActive, HeavyType)
  self.LoadingHandle = LoadingHandle
  self.InteractingObjectTemplateID = LoadingHandle.InteractingObjectTemplateID
  self.InteractingObjectInstanceID = InteractingInstanceID
  self.SubModuleConfig = SubModuleConfig
  self.HeavyType = HeavyType
  self.Delegate_OnInteractingStateChange = _SP.DeclarationUtil.LuaDelegate()
  self.Delegate_OnInteractingEnterEndState = _SP.DeclarationUtil.LuaDelegate()
  self.Delegate_OnInteractingCreateOver = _SP.DeclarationUtil.LuaDelegate()
  self.Delegate_OnInteractingObjectReady = _SP.DeclarationUtil.LuaDelegate()
  self.Delegate_OnInteractingSurveyStateChange = _SP.DeclarationUtil.LuaDelegate()
  self.Delegate_OnInteractingObjectHideInGame = _SP.DeclarationUtil.LuaDelegate()
  self.Delegate_OnResetComplete = _SP.DeclarationUtil.LuaDelegate()
  self.ObjectLoaderSystem = ObjectLoaderSystem
  self.bAutoActive = AutoActive
  if self.bAutoActive == nil then
    self.bAutoActive = true
  end
  self.ModuleName = LoadingHandle.ModuleName or "Unknown"
  self.bMarkedAsDestroy = false
  self.bMarkedAsCreateSceneWidget = false
end

function lt_BW_InteractingObjet_ObjectHandle:OnInteractingObjectCreated()
  self.StateFlowItem = self.ObjectLoaderSystem:GetSubModuleOtherSystem("StateFlowSystem"):GetStateFlowItem(self.InteractingObjectInstanceID)
  self.StateFlowItem.Delegate_OnStateChange:Bind(self, self.OnStateChange)
  self.StateFlowItem.Delegate_OnStateEnterEnd:Bind(self, self.OnStateEnterEnd)
  self.StateFlowItem.Delegate_OnSurveyStateChange:Bind(self, self.OnSurveyStateChange)
  self.StateFlowItem.Delegate_OnResetVFXComplete:Bind(self, self.OnResetVFXComplete)
  self.Delegate_OnInteractingCreateOver:ExecuteIfBind(self.InteractingObjectInstanceID)
  if self.StateFlowItem.InteractingObjectActor ~= nil and self.StateFlowItem.InteractingObjectActor.bIsHeavy == true then
    self.HeavyType = 2
  end
  if true == self.bMarkedAsDestroy then
    self:DestroyInteractingObject()
  end
end

function lt_BW_InteractingObjet_ObjectHandle:OnInteractingObjectReady()
  if self.StateFlowItem ~= nil and nil ~= self.StateFlowItem.InteractingObjectActor then
    self.StateFlowItem.InteractingObjectActor:SetLogicEventReady(true)
  end
  self.Delegate_OnInteractingObjectReady:ExecuteIfBind(self.InteractingObjectInstanceID)
end

function lt_BW_InteractingObjet_ObjectHandle:GetInteractingObjectActor()
  if self.StateFlowItem == nil then
    return nil
  end
  return self.StateFlowItem.InteractingObjectActor
end

function lt_BW_InteractingObjet_ObjectHandle:IsInteractingObjectCreated()
  if self.StateFlowItem == nil then
    return false
  end
  return true
end

function lt_BW_InteractingObjet_ObjectHandle:OnStateChange(LastState, CurrentState)
  self.Delegate_OnInteractingStateChange:ExecuteIfBind(self.InteractingObjectInstanceID, LastState, CurrentState)
end

function lt_BW_InteractingObjet_ObjectHandle:OnStateEnterEnd()
  self.Delegate_OnInteractingEnterEndState:ExecuteIfBind(self.InteractingObjectInstanceID)
end

function lt_BW_InteractingObjet_ObjectHandle:OnSurveyStateChange(LastState, CurrentState)
  self.Delegate_OnInteractingSurveyStateChange:ExecuteIfBind(self.InteractingObjectInstanceID, LastState, CurrentState)
end

function lt_BW_InteractingObjet_ObjectHandle:OnResetVFXComplete()
  self.Delegate_OnResetComplete:ExecuteIfBind(self.InteractingObjectInstanceID)
end

function lt_BW_InteractingObjet_ObjectHandle:ResetInteractingObject(TransformUE, bWaitVFX, ResetReason)
  if self.StateFlowItem == nil or nil == self.StateFlowItem.InteractingObjectActor then
    return false
  end
  self.StateFlowItem:ResetInteractingItem(TransformUE, bWaitVFX, ResetReason)
  return true
end

function lt_BW_InteractingObjet_ObjectHandle:ResetToStartState()
  if self.StateFlowItem == nil or nil == self.StateFlowItem.InteractingObjectActor then
    return false
  end
  self.StateFlowItem:ResetToStartState(true, nil)
  if self.StateFlowItem:IsActive() then
    self.StateFlowItem:CheckEnterState()
  end
  return true
end

function lt_BW_InteractingObjet_ObjectHandle:SetInteractingObjectActive()
  if self.StateFlowItem ~= nil then
    self.StateFlowItem:OnSetActive()
  end
end

function lt_BW_InteractingObjet_ObjectHandle:SetInteractingObjectDeActive()
  if self.StateFlowItem ~= nil then
    self.StateFlowItem:OnSetDeActive()
  end
end

function lt_BW_InteractingObjet_ObjectHandle:SetDestroyState()
  if self.StateFlowItem ~= nil then
  else
    _SP.Logger.LogWarn("lt_BW_InteractingObjet_ObjectHandle:SetDestroyState call before create")
  end
end

function lt_BW_InteractingObjet_ObjectHandle:SendLogicEvent(LogicEventKey)
  if self.StateFlowItem ~= nil then
    self.StateFlowItem:CallStateConditionFunction(self.SubModuleConfig.ConditionType.LogicEvent, "OnReceiveLogicEvent", LogicEventKey)
  else
    _SP.Logger.LogWarn("lt_BW_InteractingObjet_ObjectHandle:SendLogicEvent LogicEventKey : %s call before create", LogicEventKey)
  end
end

function lt_BW_InteractingObjet_ObjectHandle:TrySendLogicEvent(LogicEventKey)
  if self.StateFlowItem ~= nil then
    self.StateFlowItem:TryCallStateConditionFunction(self.SubModuleConfig.ConditionType.LogicEvent, "OnReceiveLogicEvent", LogicEventKey)
  else
    _SP.Logger.LogWarn("lt_BW_InteractingObjet_ObjectHandle:SendLogicEvent LogicEventKey : %s call before create", LogicEventKey)
  end
end

function lt_BW_InteractingObjet_ObjectHandle:OnInteractiveDamage(DamageSrcType, DamageValueType, DamageValue)
  local StateFlowItem = self.StateFlowItem
  local Actor = nil ~= StateFlowItem and StateFlowItem.InteractingObjectActor or nil
  if nil == Actor or not Actor:IsValid() then
    return false
  end
  Actor:K2_OnInteractiveDamage(DamageSrcType, DamageValueType, DamageValue)
  return true
end

function lt_BW_InteractingObjet_ObjectHandle:GetInteractingObjectActorTransform()
  if self.StateFlowItem ~= nil then
    return self.StateFlowItem:GetInteractingObjectTransform()
  else
    _SP.Logger.LogWarn("lt_BW_InteractingObjet_ObjectHandle:GetInteractingObjectActorTransform call before create")
  end
end

function lt_BW_InteractingObjet_ObjectHandle:SetActorRotation(NewRotator, bTeleport)
  if self.StateFlowItem == nil or nil == self.StateFlowItem.InteractingObjectActor then
    return
  end
  self.StateFlowItem.InteractingObjectActor:K2_SetActorRotation(NewRotator, bTeleport)
end

function lt_BW_InteractingObjet_ObjectHandle:SetActorLocation(NewLocation, bTeleport)
  if self.StateFlowItem == nil or nil == self.StateFlowItem.InteractingObjectActor then
    return
  end
  local SweepResult = UE.FHitResult()
  self.StateFlowItem.InteractingObjectActor:K2_SetActorLocation(NewLocation, false, SweepResult, bTeleport)
end

function lt_BW_InteractingObjet_ObjectHandle:SetActorLocationAndRotation(NewLocation, NewRotator, bTeleport)
  if self.StateFlowItem == nil or nil == self.StateFlowItem.InteractingObjectActor then
    return
  end
  local SweepResult = UE.FHitResult()
  self.StateFlowItem.InteractingObjectActor:K2_SetActorLocationAndRotation(NewLocation, NewRotator, false, SweepResult, bTeleport)
end

function lt_BW_InteractingObjet_ObjectHandle:SetActorTransform(NewTransform, bTeleport)
  if self.StateFlowItem == nil or nil == self.StateFlowItem.InteractingObjectActor then
    return
  end
  local SweepResult = UE.FHitResult()
  self.StateFlowItem.InteractingObjectActor:K2_SetActorTransform(NewTransform, false, SweepResult, bTeleport)
end

function lt_BW_InteractingObjet_ObjectHandle:SetCameraLimit(PlaneCenter, PlaneNormal, PlaneSize, MaxAllowAngle, PullBackInterpSpeed)
  if self.StateFlowItem == nil then
    return
  end
  self.StateFlowItem:SetCameraLimit(PlaneCenter, PlaneNormal, PlaneSize, MaxAllowAngle, PullBackInterpSpeed)
end

function lt_BW_InteractingObjet_ObjectHandle:SetFadeIn()
  if self.StateFlowItem ~= nil then
    self.StateFlowItem:SetFadeIn()
  else
    _SP.Logger.LogWarn("lt_BW_InteractingObjet_ObjectHandle:SetFadeIn call before create")
  end
end

function lt_BW_InteractingObjet_ObjectHandle:SetFadeOut()
  if self.StateFlowItem ~= nil then
    self.StateFlowItem:SetFadeOut()
  else
    _SP.Logger.LogWarn("lt_BW_InteractingObjet_ObjectHandle:SetFadeOut call before create")
  end
end

function lt_BW_InteractingObjet_ObjectHandle:SetRainyWetness(bWet)
  if self.StateFlowItem ~= nil and nil ~= self.StateFlowItem.InteractingObjectActor then
    self.StateFlowItem.InteractingObjectActor:SetRainyWetness(bWet)
  end
end

function lt_BW_InteractingObjet_ObjectHandle:SetAnimBodyActionInteractive(bValue)
  if self.StateFlowItem ~= nil and nil ~= self.StateFlowItem.InteractingObjectActor then
    self.StateFlowItem.InteractingObjectActor:SetAnimBodyActionInteractive(bValue)
  end
end

function lt_BW_InteractingObjet_ObjectHandle:UpdatePlotAnimDataMainStateByState(InState, NewMainStateName)
  if self.StateFlowItem ~= nil and nil ~= self.StateFlowItem.InteractingObjectActor and self.StateFlowItem.InteractingObjectActor.UpdatePlotAnimDataMainStateByState then
    self.StateFlowItem.InteractingObjectActor:UpdatePlotAnimDataMainStateByState(InState, NewMainStateName)
  end
end

function lt_BW_InteractingObjet_ObjectHandle:SetPlotActorForceLOD(bWet)
  if self.StateFlowItem ~= nil and nil ~= self.StateFlowItem.InteractingObjectActor then
    self.StateFlowItem.InteractingObjectActor:SetForceLOD(bWet)
  end
end

function lt_BW_InteractingObjet_ObjectHandle:MarkAsDestroy()
  self.bMarkedAsDestroy = true
end

function lt_BW_InteractingObjet_ObjectHandle:DestroyInteractingObject()
  if SubModuleConfig.bEnableDebug == true then
    _SP.Logger.Log(string.format("lt_BW_InteractingObjet_ObjectHandle:DestroyInteractingObject, TypeID=%s, InstanceID=%s", tostring(self.InteractingObjectTemplateID), tostring(self.InteractingObjectInstanceID)))
  end
  self:SetInteractingObjectDeActive()
  if self.StateFlowItem ~= nil then
    if nil ~= self.StateFlowItem.Delegate_OnStateChange then
      self.StateFlowItem.Delegate_OnStateChange:UnBind()
    end
    if nil ~= self.StateFlowItem.Delegate_OnStateEnterEnd then
      self.StateFlowItem.Delegate_OnStateEnterEnd:UnBind()
    end
    if nil ~= self.StateFlowItem.Delegate_OnSurveyStateChange then
      self.StateFlowItem.Delegate_OnSurveyStateChange:UnBind()
    end
    if nil ~= self.StateFlowItem.Delegate_OnResetVFXComplete then
      self.StateFlowItem.Delegate_OnResetVFXComplete:UnBind()
    end
    self.StateFlowItem:DestroyInteractingObject()
    self.StateFlowItem = nil
  else
    self.bMarkedAsDestroy = true
  end
end

function lt_BW_InteractingObjet_ObjectHandle:SendLogicEvent_LerpPosition(LogicEventKey, TargetPosition, LerpTime, bCheckCollision, bWaitingToFinish)
  if self.StateFlowItem ~= nil then
    if self.StateFlowItem:CheckCurrentStateIsHaveCondition(self.SubModuleConfig.ConditionType.LogicEvent_LerpMove) == true then
      self.StateFlowItem:CallStateConditionFunction(self.SubModuleConfig.ConditionType.LogicEvent_LerpMove, "OnReceiveLogicEvent_LerpMove", LogicEventKey, TargetPosition, LerpTime, bCheckCollision, bWaitingToFinish)
    else
      _SP.Logger.LogWarn("lt_BW_InteractingObjet_ObjectHandle:SendLogicEvent_LerpPosition LogicEventKey : %s Have no condition", LogicEventKey)
    end
  else
    _SP.Logger.LogWarn("lt_BW_InteractingObjet_ObjectHandle:SendLogicEvent_LerpPosition LogicEventKey : %s call before create", LogicEventKey)
  end
end

function lt_BW_InteractingObjet_ObjectHandle:GetDistanceToPlayer()
  if self.StateFlowItem ~= nil then
    return self.StateFlowItem:GetDistanceToPlayer()
  end
  return -1
end

function lt_BW_InteractingObjet_ObjectHandle:SetNeedTickDistanceToPlayer(bNeedTickDistanceToPlayer)
  if self.StateFlowItem ~= nil then
    self.StateFlowItem:SetNeedTickDistanceToPlayer(bNeedTickDistanceToPlayer)
  end
end

function lt_BW_InteractingObjet_ObjectHandle:SetAlwaysTickInBattle(bEnable)
  if self.ObjectLoaderSystem == nil or nil == self.ObjectLoaderSystem.ParentSubModule then
    return
  end
  self.ObjectLoaderSystem.ParentSubModule:SetAlwaysTickInBattle(self.InteractingObjectInstanceID, bEnable)
end

function lt_BW_InteractingObjet_ObjectHandle:SetInteractingObjectState(TargetState)
  if self.StateFlowItem ~= nil then
    return self.StateFlowItem:SetInteractingObjectState(TargetState)
  else
    _SP.Logger.LogWarn("lt_BW_InteractingObjet_ObjectHandle:SetInteractingObjectState StateFlowItem is nil, TargetState : %s", tostring(TargetState))
  end
end

function lt_BW_InteractingObjet_ObjectHandle:SendLogicEvent_LerpPositionMoveOffset(LogicEventKey, TargetPosition, LerpTime, bCheckCollision, bWaitingToFinish)
  if self.StateFlowItem ~= nil then
    if self.StateFlowItem:CheckCurrentStateIsHaveCondition(self.SubModuleConfig.ConditionType.LogicEvent_LerpMoveOffset) == true then
      self.StateFlowItem:CallStateConditionFunction(self.SubModuleConfig.ConditionType.LogicEvent_LerpMoveOffset, "OnReceiveLogicEvent_LerpMoveOffset", LogicEventKey, TargetPosition, LerpTime, bCheckCollision, bWaitingToFinish)
    else
      _SP.Logger.LogWarn("lt_BW_InteractingObjet_ObjectHandle:SendLogicEvent_LerpPosition LogicEventKey : %s Have no condition", LogicEventKey)
    end
  else
    _SP.Logger.LogWarn("lt_BW_InteractingObjet_ObjectHandle:SendLogicEvent_LerpPosition LogicEventKey : %s call before create", LogicEventKey)
  end
end

function lt_BW_InteractingObjet_ObjectHandle:SendLogicEvent_LerpRotation(LogicEventKey, TargetRotation, LerpTime, bWaitingToFinish)
  if self.StateFlowItem ~= nil then
    if self.StateFlowItem:CheckCurrentStateIsHaveCondition(self.SubModuleConfig.ConditionType.LogicEvent_LerpRotate) == true then
      self.StateFlowItem:CallStateConditionFunction(self.SubModuleConfig.ConditionType.LogicEvent_LerpRotate, "OnReceiveLogicEvent_LerpRotate", LogicEventKey, TargetRotation, LerpTime, bWaitingToFinish)
    else
      _SP.Logger.LogWarn("lt_BW_InteractingObjet_ObjectHandle:SendLogicEvent_LerpRotation LogicEventKey : %s Have no condition", LogicEventKey)
    end
  else
    _SP.Logger.LogWarn("lt_BW_InteractingObjet_ObjectHandle:SendLogicEvent_LerpRotation LogicEventKey : %s call before create", LogicEventKey)
  end
end

function lt_BW_InteractingObjet_ObjectHandle:CheckCurrentStateIsHaveCondition(ConditionType)
  if self.StateFlowItem ~= nil then
    return self.StateFlowItem:CheckCurrentStateIsHaveCondition(ConditionType)
  end
  return false
end

function lt_BW_InteractingObjet_ObjectHandle:CheckCurrentStateIsHaveLogicKey(LogicKey)
  if self.StateFlowItem ~= nil then
    return self.StateFlowItem:CheckCurrentStateIsHaveLogicKey(LogicKey)
  end
  return false
end

function lt_BW_InteractingObjet_ObjectHandle:CheckOnlyTargetLogicEventEnterState(LogicEventKey, TargetState)
  if self.StateFlowItem ~= nil then
    return self.StateFlowItem:CheckOnlyTargetLogicEventEnterState(LogicEventKey, TargetState)
  else
    _SP.Logger.LogWarn("lt_BW_InteractingObjet_ObjectHandle:CheckOnlyLogicEventEnter LogicEventKey : %s call before create", LogicEventKey)
  end
  return false, self.SubModuleConfig.CheckLogicOnlyEventKeyEnterResult.CheckBeforeCreate
end

function lt_BW_InteractingObjet_ObjectHandle:CheckOnlyTargetLogicEventLeaveState(LogicEventKey, TargetState)
  if self.StateFlowItem ~= nil then
    return self.StateFlowItem:CheckOnlyTargetLogicEventLeaveState(LogicEventKey, TargetState)
  else
    _SP.Logger.LogWarn("lt_BW_InteractingObjet_ObjectHandle:CheckOnlyLogicEventEnter LogicEventKey : %s call before create", LogicEventKey)
  end
  return false, self.SubModuleConfig.CheckLogicOnlyEventKeyLeaveResult.CheckBeforeCreate
end

function lt_BW_InteractingObjet_ObjectHandle:CheckOnlyLogicEventLeaveState(TargetState)
  if self.StateFlowItem ~= nil then
    return self.StateFlowItem:CheckOnlyLogicEventLeaveState(TargetState)
  else
    _SP.Logger.LogWarn("lt_BW_InteractingObjet_ObjectHandle:CheckOnlyLogicEventLeaveState all before create")
  end
  return false, self.SubModuleConfig.CheckLogicOnlyEventKeyLeaveResult.CheckBeforeCreate
end

function lt_BW_InteractingObjet_ObjectHandle:CheckOnlyTargetLogicEventFromStateToState(LogicEventKey, FromTargetStateIndex, ToTargetStateIndex)
  if self.StateFlowItem ~= nil then
    return self.StateFlowItem:CheckOnlyTargetLogicEventFromStateToState(LogicEventKey, FromTargetStateIndex, ToTargetStateIndex)
  else
    _SP.Logger.LogWarn("lt_BW_InteractingObjet_ObjectHandle:CheckOnlyLogicEventEnter LogicEventKey : %s call before create", LogicEventKey)
  end
  return false, self.SubModuleConfig.CheckLogicOnlyEventKeyLeaveAndEnterResult.CheckBeforeCreate
end

function lt_BW_InteractingObjet_ObjectHandle:SendLogicEvent_LerpRotation_ByRotator(LogicEventKey, TargetRotator, LerpTime, bWaitingToFinish)
  if self.StateFlowItem ~= nil then
    if self.StateFlowItem:CheckCurrentStateIsHaveCondition(self.SubModuleConfig.ConditionType.LogicEvent_LerpRotate) == true then
      self.StateFlowItem:CallStateConditionFunction(self.SubModuleConfig.ConditionType.LogicEvent_LerpRotate, "OnReceiveLogicEvent_LerpRotateByRotator", LogicEventKey, TargetRotator, LerpTime, bWaitingToFinish)
    else
      _SP.Logger.LogWarn("lt_BW_InteractingObjet_ObjectHandle:SendLogicEvent_LerpRotation_ByRotator LogicEventKey : %s Have no condition", LogicEventKey)
    end
  else
    _SP.Logger.LogWarn("lt_BW_InteractingObjet_ObjectHandle:SendLogicEvent_LerpRotation_ByRotator LogicEventKey : %s call before create", LogicEventKey)
  end
end

function lt_BW_InteractingObjet_ObjectHandle:SendLogicEvent_LerpRotation_CubeSymmetry(LogicEventKey, TargetRotator, LerpTime, bWaitingToFinish)
  if self.StateFlowItem ~= nil then
    if self.StateFlowItem:CheckCurrentStateIsHaveCondition(self.SubModuleConfig.ConditionType.LogicEvent_LerpRotate) == true then
      self.StateFlowItem:CallStateConditionFunction(self.SubModuleConfig.ConditionType.LogicEvent_LerpRotate, "OnReceiveLogicEvent_LerpRotateCubeSymmetry", LogicEventKey, TargetRotator, LerpTime, bWaitingToFinish)
    else
      _SP.Logger.LogWarn("lt_BW_InteractingObjet_ObjectHandle:SendLogicEvent_LerpRotation_CubeSymmetry LogicEventKey : %s Have no condition", LogicEventKey)
    end
  else
    _SP.Logger.LogWarn("lt_BW_InteractingObjet_ObjectHandle:SendLogicEvent_LerpRotation_CubeSymmetry LogicEventKey : %s call before create", LogicEventKey)
  end
end

function lt_BW_InteractingObjet_ObjectHandle:GetCurrentInteractingObjectState()
  if self.StateFlowItem ~= nil then
    return self.StateFlowItem:GetInteractingState()
  else
    _SP.Logger.LogWarn("lt_BW_InteractingObjet_ObjectHandle:GetCurrentInteractingObjectState call before create")
  end
  return -1
end

function lt_BW_InteractingObjet_ObjectHandle:SetHideInGame(bIsHide, bChangeCollection)
  if self.StateFlowItem ~= nil then
    self.StateFlowItem:SetHideInGame(bIsHide, bChangeCollection)
    self.Delegate_OnInteractingObjectHideInGame:ExecuteIfBind(bIsHide, self.InteractingObjectInstanceID)
  else
    _SP.Logger.LogWarn("lt_BW_InteractingObjet_ObjectHandle:SetHideInGame call before create")
  end
end

function lt_BW_InteractingObjet_ObjectHandle:SetDisableLogic(bIsDisableLogic)
  if self.StateFlowItem ~= nil then
    self.StateFlowItem:SetDisableLogic(bIsDisableLogic)
  else
    _SP.Logger.LogWarn("lt_BW_InteractingObjet_ObjectHandle:SetDisableLogic call before create")
  end
end

function lt_BW_InteractingObjet_ObjectHandle:RequestLogicKeyEventHandle(LogicEventKey)
  if self.StateFlowItem == nil then
    _SP.Logger.LogWarn("lt_BW_InteractingObjet_ObjectHandle:RequestLogicKeyEventHandle call before create")
    return
  end
  local Condition = self.StateFlowItem:OnRequestLogicKeyEventHandle(LogicEventKey)
  if nil == Condition then
    _SP.Logger.Log("lt_BW_InteractingObjet_ObjectHandle:RequestLogicKeyEventHandle LogicEventKey Can Not Found")
    return
  end
  if Condition.ConditionState ~= self.SubModuleConfig.ConditionState.Active then
    _SP.Logger.Log("lt_BW_InteractingObjet_ObjectHandle:RequestLogicKeyEventHandle ConditionState is not active")
    return
  end
  local RetHandle = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_InteractingObject/ModuleSystem/lt_BW_InteractingObject_LogicEventHandle").New(LogicEventKey, self.StateFlowItem, Condition)
  return RetHandle
end

function lt_BW_InteractingObjet_ObjectHandle:SetInteractingActorIdentifier(Identifier)
  if self.StateFlowItem ~= nil then
    self.StateFlowItem:SetInteractingActorIdentifier(Identifier)
  end
end

function lt_BW_InteractingObjet_ObjectHandle:SetVariantParam(InParamMap)
  if self.StateFlowItem ~= nil then
    self.StateFlowItem:SetVariantParam(InParamMap)
  else
    _SP.Logger.LogWarn("lt_BW_InteractingObjet_ObjectHandle:SetVariantParam StateFlowItem is nil")
  end
end

function lt_BW_InteractingObjet_ObjectHandle:SetParamValue(InValue)
  if self.StateFlowItem ~= nil then
    self.StateFlowItem:SetParamValue(InValue)
  else
    _SP.Logger.LogWarn("lt_BW_InteractingObjet_ObjectHandle:SetParamValue StateFlowItem is nil")
  end
end

function lt_BW_InteractingObjet_ObjectHandle:NotifyBPDelegate(InValue)
  if self.StateFlowItem ~= nil and nil ~= self.StateFlowItem.InteractingObjectActor then
    self.StateFlowItem.InteractingObjectActor:NotifyBPDelegate(InValue)
  else
    _SP.Logger.LogWarn("lt_BW_InteractingObjet_ObjectHandle:NotifyBPDelegate StateFlowItem is nil")
  end
end

function lt_BW_InteractingObjet_ObjectHandle:SetStringArrayParamValue(InValue)
  if self.StateFlowItem ~= nil then
    self.StateFlowItem:SetStringArrayParamValue(InValue)
  else
    _SP.Logger.LogWarn("lt_BW_InteractingObjet_ObjectHandle:SetStringArrayParamValue StateFlowItem is nil")
  end
end

function lt_BW_InteractingObjet_ObjectHandle:ResetAllParam()
  if self.StateFlowItem ~= nil then
    self.StateFlowItem:ResetAllParam()
  else
    _SP.Logger.LogWarn("lt_BW_InteractingObjet_ObjectHandle:SetParamValue StateFlowItem is nil")
  end
end

function lt_BW_InteractingObjet_ObjectHandle:ResetSafePosition()
  if self.StateFlowItem ~= nil then
    self.StateFlowItem:ResetSafePosition()
  else
    _SP.Logger.LogWarn("lt_BW_InteractingObjet_ObjectHandle:ResetSafePosition StateFlowItem is nil")
  end
end

function lt_BW_InteractingObjet_ObjectHandle:UpdateBoxConditionParams(ParamTable)
  if self.StateFlowItem ~= nil then
    self.StateFlowItem:UpdateConditionParams(SubModuleConfig.ConditionType.BoxUIAction, ParamTable)
    self.StateFlowItem:UpdateConditionParams(SubModuleConfig.ConditionType.UIAction_Angle, ParamTable)
    self.StateFlowItem:UpdateConditionParams(SubModuleConfig.ConditionType.PreInteractive, ParamTable)
  else
    _SP.Logger.LogWarn("lt_BW_InteractingObjet_ObjectHandle:UpdateBoxConditionParams StateFlowItem is nil")
  end
end

function lt_BW_InteractingObjet_ObjectHandle:GetActorNameDebug()
end

function lt_BW_InteractingObjet_ObjectHandle:ActivePhysics()
  if self.StateFlowItem ~= nil then
    self.StateFlowItem:ActivePhysics()
  else
    _SP.Logger.LogWarn("lt_BW_InteractingObjet_ObjectHandle:ActivePhysics StateFlowItem is nil")
  end
end

function lt_BW_InteractingObjet_ObjectHandle:DeActivePhysics()
  if self.StateFlowItem ~= nil then
    self.StateFlowItem:DeActivePhysics()
  else
    _SP.Logger.LogWarn("lt_BW_InteractingObjet_ObjectHandle:DeActivePhysics StateFlowItem is nil")
  end
end

function lt_BW_InteractingObjet_ObjectHandle:GetSurveyTransitionType()
  if self.StateFlowItem ~= nil then
    return self.StateFlowItem.SurveyTransitionType
  end
  return nil
end

function lt_BW_InteractingObjet_ObjectHandle:SetDisablePhysicsSleep(bDisablePhysicsSleep)
  if self.StateFlowItem ~= nil then
    self.StateFlowItem:SetDisablePhysicsSleep(bDisablePhysicsSleep)
  end
end

return lt_BW_InteractingObjet_ObjectHandle
