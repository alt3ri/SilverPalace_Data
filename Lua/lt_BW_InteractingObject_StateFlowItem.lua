local lt_BW_InteractingObject_StateFlowItem = {}
local SubModuleConfig = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/SMC_BW_InteractingObject")
local InteractingObjectResetReason = UE.EInteractingObjectResetReason
local SpatialTickDistanceScale = 2
local ResetVFXState = {None = 0, Playing = 1}
local PhysicsSettleCancelReason = {
  ActorInvalid = 1,
  Reset = 2,
  OnSetActive = 3,
  OnSetDeActive = 4,
  ResetOverlapProtection = 5,
  UnInitialize = 6
}

function lt_BW_InteractingObject_StateFlowItem:OnInitialize(CurrentInteractingState, ParentViewModel, ParentSubModule, InteractingInstanceID, bAutoActive, ModuleName, SpawnTransform)
  self.InteractingInstanceID = InteractingInstanceID
  self.InteractingObjectStartState = CurrentInteractingState
  self.ParentViewModel = ParentViewModel
  self.ParentSubModule = ParentSubModule
  self.SpawnTransform = SpawnTransform
  self.CurrentConditionList = {}
  self.EnableDebug = false
  self.IsPhysicsActor = false
  self.IsPhysicsActive = false
  self.IsVariantActor = false
  self.bHasCameraLimit = false
  self.InteractingObjectManager = UE.UInteractingObjectManager.Get(_SP.GetWorld())
  local InteractingObjectInfo = self.InteractingObjectManager.GetInterActingObjectInfo_CPP(_SP.GetWorld(), InteractingInstanceID)
  if nil ~= InteractingObjectInfo then
    self.InteractingObjectTypeID = InteractingObjectInfo.InteractingObjectTypeID
    local StateFlowLoader
    local StateFlowSystem = self.ParentSubModule:GetSubModuleSystem("StateFlowSystem")
    if nil ~= StateFlowSystem then
      StateFlowLoader = StateFlowSystem:GetStateFlowLoaderFromPool()
    else
      StateFlowLoader = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_InteractingObject/ModuleSystem/It_BW_InteractingObject_StateFlowLoader").New()
      _SP.Logger.LogWarn("lt_BW_InteractingObject_StateFlowItem:OnInitialize StateFlowSystem is Invalid")
    end
    StateFlowLoader:CopyParams(InteractingObjectInfo.StateFlowLoader)
    self.StateFlowLoader = StateFlowLoader
    self.InteractingObjectActor = InteractingObjectInfo.InteractingObjectActor
    self.InteractingObjectID = InteractingObjectInfo.InteractingObjectInstanceID
    self.InteractingObjectManager:ResetStateFlowLoaderByInstanceID(InteractingInstanceID)
    self.IsPlotActor = false
    self.IsPhysicsActive = false
    self.IsVariantActor = false
    if nil ~= self.InteractingObjectActor then
      if self.InteractingObjectActor:IsA(UE.AInteractingPlotActor.StaticClass()) then
        self.IsPlotActor = true
      elseif self.InteractingObjectActor:IsA(UE.AInteractingPhysicsActor.StaticClass()) then
        self.IsPhysicsActor = true
      elseif self.InteractingObjectActor:IsA(UE.AInteractingVariantActor.StaticClass()) then
        self.IsVariantActor = true
      end
    else
      _SP.Logger.LogWarn("lt_BW_InteractingObject_StateFlowItem:OnInitialize InteractingObjectActor is nil InstanceID : %s, TypeID : %s", tostring(InteractingInstanceID), tostring(self.InteractingObjectTypeID))
    end
  else
    _SP.Logger.LogWarn("lt_BW_InteractingObject_StateFlowItem:OnInitialize UE.UInteractingObjectManager.GetInterActingObjectInfo_CPP InteractingInstanceID : %s is nil", tostring(InteractingInstanceID))
  end
  self:SetActive(bAutoActive)
  self.InteractingParamSetter = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_InteractingObject/ModuleSystem/lt_BW_InteractingObject_ParamSetter").New(InteractingInstanceID)
  self.IsInCapture = false
  self.DisablePhysicsSleep = false
  self.bIsSurveyed = false
  self.SurveyTransitionType = SubModuleConfig.SurveyTransitionType.None
  self.SurveyProgress = 0.0
  self.bIsLanternLit = false
  self.LanternLightTransitionType = SubModuleConfig.LanternLightTransitionType.None
  self.LanternLightProgress = 0.0
  self.bIsFocused = false
  self.RefreshNeedTickDistanceToPlayerCounter = 0
  self.RefreshNeedTickDistanceToCameraCounter = 0
  self.Delegate_OnStateChange = _SP.DeclarationUtil.LuaDelegate()
  self.Delegate_OnStateEnterEnd = _SP.DeclarationUtil.LuaDelegate()
  self.Delegate_OnSurveyStateChange = _SP.DeclarationUtil.LuaDelegate()
  self.ModuleName = ModuleName
  self.ConditionGroupTable = {}
  self.CurrentConditionTickPolicy = nil
  self.TickDistanceToPlayerCache = nil
  self.TickHorizontalDistanceToPlayerCache = nil
  self.LastSpatialTickSkip = {}
  self.IsPulling = false
  self.bWaitingEnterNextState = false
  self.ResetVFXState = ResetVFXState.None
  self.ResetVFXStartTime = 0
  self.ResetVFXDuration = SubModuleConfig.ResetVFXDuration
  self.ResetVFXScale = SubModuleConfig.ResetVFXScale
  self.ResetTargetTransform = nil
  self.ResetReason = InteractingObjectResetReason.None
  self.ResetVFXActiveDisappearHandle = -1
  self.ResetVFXActiveAppearHandle = -1
  self.Delegate_OnResetVFXComplete = _SP.DeclarationUtil.LuaDelegate()
  self.bResetOverlapProtectionActive = false
  self.bResetOverlapProtectionRestoreActive = false
  self.bPendingPhysicsSettle = false
  self.bPhysicsSettleRestoreActive = false
  self.PhysicsSettleCheckFrame = 0
  self.PhysicsSettleStartTime = 0
  self.bPhysicsNoQuota = false
end

function lt_BW_InteractingObject_StateFlowItem:GetInteractingState()
  return self.InteractingState
end

function lt_BW_InteractingObject_StateFlowItem:ResetInteractingItem(TransformUE, bWaitVFX, ResetReason)
  if self.ResetVFXState ~= ResetVFXState.None then
    return
  end
  self.ResetTargetTransform = TransformUE
  self.ResetReason = ResetReason or InteractingObjectResetReason.None
  if false == bWaitVFX or false == self.IsPhysicsActor then
    self:ResetInteractingItem_Impl()
    return
  end
  self:PlayResetDisappearVFX()
  self:ResetInteractingItem_Impl()
  self:PlayResetAppearVFX()
end

function lt_BW_InteractingObject_StateFlowItem:ResetToStartState(isInit, ResetReason)
  if nil == isInit then
    isInit = false
  end
  if true == isInit then
    ResetReason = InteractingObjectResetReason.None
  else
    ResetReason = ResetReason or InteractingObjectResetReason.None
  end
  if nil ~= self.InteractingObjectActor then
    self.InteractingObjectActor.InteractingObjectCurrentStateIndex = -1
    self.InteractingObjectActor.InteractingObjectLastStateIndex = -1
    self.InteractingObjectActor.InteractingObjectNextStateIndex = self.InteractingObjectStartState
    self.bWaitingEnterNextState = self.InteractingObjectActor.InteractingObjectNextStateIndex >= 0
    self.InteractingObjectActor:K2_OnActionInit(not isInit, ResetReason)
  else
    _SP.Logger.Log("lt_BW_InteractingObject_StateFlowItem:ResetToStartState InteractingObjectActor is nil InstanceID : %s, TypeID : %s", tostring(self.InteractingInstanceID), tostring(self.InteractingObjectTypeID))
  end
end

function lt_BW_InteractingObject_StateFlowItem:EndCaptureForReset()
  local StateFlowSystem
  if self.ParentSubModule ~= nil then
    StateFlowSystem = self.ParentSubModule:GetSubModuleSystem("StateFlowSystem")
  end
  local bOwnerCapturing = nil ~= StateFlowSystem and StateFlowSystem.CaptureInteractingObjectID == self.InteractingInstanceID
  if self.IsInCapture ~= true and true ~= bOwnerCapturing then
    return
  end
  self:OnInteractingObjectCaptureEnd(false)
  if true == bOwnerCapturing then
    StateFlowSystem:ClearCaptureState(false)
  end
end

function lt_BW_InteractingObject_StateFlowItem:ResetToSpawnTransform()
  if self.InteractingObjectActor ~= nil and nil ~= self.SpawnTransform then
    self.InteractingObjectActor:ResetToTransform(self.SpawnTransform)
  end
end

function lt_BW_InteractingObject_StateFlowItem:ResetInteractingItem_Impl()
  if self.InteractingObjectActor == nil then
    return
  end
  if self.bPendingPhysicsSettle == true then
    self:CancelPendingPhysicsSettle(PhysicsSettleCancelReason.Reset)
    self:ApplyActiveState(self.bPhysicsSettleRestoreActive)
  end
  local bOffset = false
  if self.IsPhysicsActor then
    local bFound, OutTransform, OutOffset = self.InteractingObjectActor:FindValidResetTransform(self.ResetTargetTransform)
    if false == bFound then
      _SP.Logger.LogWarn("lt_BW_InteractingObject_StateFlowItem:ResetInteractingItem_Impl no valid reset position InstanceID : %s TypeID : %s Location : %s", tostring(self.InteractingInstanceID), tostring(self.InteractingObjectTypeID), tostring(self.ResetTargetTransform.Translation))
    end
    if true == OutOffset then
      bOffset = true
      self.ResetTargetTransform = OutTransform
    end
  end
  self:EndCaptureForReset()
  self.DisablePhysicsSleep = false
  self.InteractingObjectActor:ResetToTransform(self.ResetTargetTransform)
  self:ResetToStartState(false, self.ResetReason)
  if self.IsPhysicsActive then
    self:DeActivePhysics()
  end
  local bActiveBeforePhysicsSettle = self:IsActive()
  if bActiveBeforePhysicsSettle then
    self:ClearStateInfo()
  end
  if bOffset then
    self.CacheActivePhysics = false
    self:ActivePhysicsWithoutQuota()
    self.bPendingPhysicsSettle = true
    self.bPhysicsSettleRestoreActive = bActiveBeforePhysicsSettle
    self.PhysicsSettleCheckFrame = 0
    self.PhysicsSettleStartTime = UE.USPGlobalTimeSystem.GetSPGameTime()
    _SP.Logger.LogWithGFrameNumber("lt_BW_InteractingObject_StateFlowItem:PhysicsSettle begin InstanceID:%s TypeID:%s Location:%s", tostring(self.InteractingInstanceID), tostring(self.InteractingObjectTypeID), tostring(self.ResetTargetTransform.Translation))
  end
  self:TryStartResetOverlapProtection()
  if bOffset then
    if self.bPendingPhysicsSettle == true then
      self:ApplyActiveState(false)
    end
  elseif self:IsActive() then
    self:CheckEnterState()
  end
end

function lt_BW_InteractingObject_StateFlowItem:TryStartResetOverlapProtection()
  if self.IsPhysicsActor == false then
    return
  end
  if self.InteractingObjectActor == nil or not self.InteractingObjectActor:IsValid() then
    return
  end
  if self.bResetOverlapProtectionActive == true then
    self:CancelPendingPhysicsSettle(PhysicsSettleCancelReason.ResetOverlapProtection)
    self:OnSetDeActive()
    _SP.Logger.LogWithGFrameNumber("lt_BW_InteractingObject_StateFlowItem:TryStartResetOverlapProtection already protecting, skip begin InstanceID : %s TypeID : %s RestoreActive : %s", tostring(self.InteractingInstanceID), tostring(self.InteractingObjectTypeID), tostring(self.bResetOverlapProtectionRestoreActive))
    return
  end
  if true ~= self.InteractingObjectActor:IsOverlappingPlayerForResetProtection() then
    return
  end
  _SP.Logger.LogWithGFrameNumber("lt_BW_InteractingObject_StateFlowItem:TryStartResetOverlapProtection overlap detected InstanceID : %s TypeID : %s", tostring(self.InteractingInstanceID), tostring(self.InteractingObjectTypeID))
  local bRestoreActive = self:IsActive()
  if true ~= self.InteractingObjectActor:BeginResetOverlapProtection() then
    _SP.Logger.LogWarn("lt_BW_InteractingObject_StateFlowItem:TryStartResetOverlapProtection begin failed InstanceID : %s TypeID : %s", tostring(self.InteractingInstanceID), tostring(self.InteractingObjectTypeID))
    return
  end
  self.bResetOverlapProtectionActive = true
  self.bResetOverlapProtectionRestoreActive = bRestoreActive
  self:CancelPendingPhysicsSettle(PhysicsSettleCancelReason.ResetOverlapProtection)
  self:OnSetDeActive()
  _SP.Logger.Log("lt_BW_InteractingObject_StateFlowItem:TryStartResetOverlapProtection begin InstanceID : %s TypeID : %s RestoreActive : %s", tostring(self.InteractingInstanceID), tostring(self.InteractingObjectTypeID), tostring(bRestoreActive))
end

function lt_BW_InteractingObject_StateFlowItem:TickResetOverlapProtection()
  if self.bResetOverlapProtectionActive ~= true then
    return
  end
  if self.InteractingObjectActor == nil or not self.InteractingObjectActor:IsValid() then
    _SP.Logger.LogWarn("lt_BW_InteractingObject_StateFlowItem:TickResetOverlapProtection invalid actor InstanceID : %s TypeID : %s", tostring(self.InteractingInstanceID), tostring(self.InteractingObjectTypeID))
    self:ClearResetOverlapProtectionState(false)
    return
  end
  if true == self.InteractingObjectActor:IsResetOverlapProtectionStillOverlappingPlayer() then
    return
  end
  self.InteractingObjectActor:EndResetOverlapProtection()
  if true == self.bResetOverlapProtectionRestoreActive then
    self:OnSetActive()
  else
    self:SetActive(false)
  end
  _SP.Logger.Log("lt_BW_InteractingObject_StateFlowItem:TickResetOverlapProtection end InstanceID : %s TypeID : %s RestoreActive : %s", tostring(self.InteractingInstanceID), tostring(self.InteractingObjectTypeID), tostring(self.bResetOverlapProtectionRestoreActive))
  self:ClearResetOverlapProtectionState(false)
end

function lt_BW_InteractingObject_StateFlowItem:ClearResetOverlapProtectionState(bRestoreActor)
  if true == bRestoreActor and self.InteractingObjectActor ~= nil and self.InteractingObjectActor:IsValid() then
    self.InteractingObjectActor:EndResetOverlapProtection()
  end
  self.bResetOverlapProtectionActive = false
  self.bResetOverlapProtectionRestoreActive = false
end

function lt_BW_InteractingObject_StateFlowItem:PlayResetDisappearVFX()
  local Actor = self.InteractingObjectActor
  if nil == Actor or nil == self.InteractingObjectManager or not Actor:IsValid() then
    self.ResetVFXActiveDisappearHandle = -1
    return
  end
  self.ResetVFXActiveDisappearHandle = self.InteractingObjectManager:SpawnResetDisappearVFX(Actor:GetTransform(), Actor, self.ResetVFXScale)
end

function lt_BW_InteractingObject_StateFlowItem:PlayResetAppearVFX()
  local Actor = self.InteractingObjectActor
  if nil == Actor or nil == self.InteractingObjectManager or not Actor:IsValid() then
    self.ResetVFXActiveAppearHandle = -1
    return
  end
  self.ResetVFXActiveAppearHandle = self.InteractingObjectManager:SpawnResetAppearVFX(self.ResetTargetTransform, Actor, self.ResetVFXScale)
  if -1 == self.ResetVFXActiveDisappearHandle and -1 == self.ResetVFXActiveAppearHandle then
    return
  end
  self.ResetVFXStartTime = UE.USPGlobalTimeSystem.GetSPGameTime()
  self.ResetVFXState = ResetVFXState.Playing
end

function lt_BW_InteractingObject_StateFlowItem:CancelResetVFXFlow()
  if self.ResetVFXState == ResetVFXState.None then
    return
  end
  if self.InteractingObjectManager ~= nil then
    if -1 ~= self.ResetVFXActiveDisappearHandle then
      self.InteractingObjectManager:DestroyResetVFX(self.ResetVFXActiveDisappearHandle)
      self.ResetVFXActiveDisappearHandle = -1
    end
    if -1 ~= self.ResetVFXActiveAppearHandle then
      self.InteractingObjectManager:DestroyResetVFX(self.ResetVFXActiveAppearHandle)
      self.ResetVFXActiveAppearHandle = -1
    end
  end
  self.ResetVFXState = ResetVFXState.None
  self.ResetTargetTransform = nil
  self.ResetReason = InteractingObjectResetReason.None
  self:ClearResetOverlapProtectionState(true)
end

function lt_BW_InteractingObject_StateFlowItem:TickResetVFX()
  if self.ResetVFXState == ResetVFXState.None then
    return
  end
  local Elapsed = UE.USPGlobalTimeSystem.GetSPGameTime() - self.ResetVFXStartTime
  if Elapsed < self.ResetVFXDuration then
    return
  end
  if -1 ~= self.ResetVFXActiveDisappearHandle then
    self.InteractingObjectManager:DestroyResetVFX(self.ResetVFXActiveDisappearHandle)
    self.ResetVFXActiveDisappearHandle = -1
  end
  if -1 ~= self.ResetVFXActiveAppearHandle then
    self.InteractingObjectManager:DestroyResetVFX(self.ResetVFXActiveAppearHandle)
    self.ResetVFXActiveAppearHandle = -1
  end
  self.ResetVFXState = ResetVFXState.None
  self.ResetTargetTransform = nil
  self.ResetReason = InteractingObjectResetReason.None
  self.Delegate_OnResetVFXComplete:ExecuteIfBind()
end

function lt_BW_InteractingObject_StateFlowItem:GetConditionGroup(InteractingState)
  if self.ConditionGroupTable[InteractingState] ~= nil then
    return self.ConditionGroupTable[InteractingState]
  elseif nil ~= self.StateFlowLoader then
    local LuaConditionGroupTable = {}
    local CurrentConditions = self.StateFlowLoader:GetLeaveStateConditions(InteractingState)
    for _, CurrentCondition in ipairs(CurrentConditions) do
      local ConditionGroup = CurrentCondition.ConditionGroup
      if nil == ConditionGroup then
        _SP.Logger.LogWarn("lt_BW_InteractingObject_StateFlowItem:GetConditionGroup State : %s TemplateID : %s ConditionGroup is nil", tostring(InteractingState), tostring(self.InteractingInstanceID))
        return
      end
      local ConfigIndex = CurrentCondition.ConfigIndex
      LuaConditionGroupTable[ConfigIndex] = {}
      for _, Condition in ipairs(ConditionGroup) do
        if nil == Condition then
          break
        end
        local EnumType = Condition.EnumType
        local ConditionClass = self.ParentSubModule.ConditionClass[EnumType]
        if nil ~= ConditionClass then
          local ConditionObject = ConditionClass:New()
          ConditionObject.ParentViewModel = self.ParentViewModel
          ConditionObject.InteractingActor = self.InteractingObjectActor
          ConditionObject.ParentSubModule = self.ParentSubModule
          ConditionObject:OnCreate(Condition, self, self.InteractingInstanceID, ConfigIndex)
          LuaConditionGroupTable[ConfigIndex][EnumType] = ConditionObject
        end
      end
    end
    self.ConditionGroupTable[InteractingState] = LuaConditionGroupTable
    return LuaConditionGroupTable
  end
end

function lt_BW_InteractingObject_StateFlowItem:OnEnterNewState()
  if self.BIsActive == false then
    _SP.Logger.LogWarn("lt_BW_InteractingObject_StateFlowItem:OnEnterNewState State : %s", tostring(self.InteractingState))
  end
  if self.InteractingObjectActor ~= nil and self.InteractingObjectActor:IsValid() and nil ~= self.StateFlowLoader then
    self.InteractingObjectActor.InteractingObjectLastStateIndex = self.InteractingObjectActor.InteractingObjectCurrentStateIndex
    self.InteractingObjectActor.InteractingObjectCurrentStateIndex = self.InteractingState
    self.bWaitingEnterNextState = false
    self.InteractingObjectActor:NotifyActionStateChanged()
    local LuaConditionGroup = self:GetConditionGroup(self.InteractingState)
    self.CurrentConditionList = LuaConditionGroup
    for ConfigIndex, ConditionObjects in pairs(LuaConditionGroup) do
      for EnumType, ConditionObject in pairs(ConditionObjects) do
        ConditionObject:OnInitialize_Base()
      end
    end
    self:BuildConditionTickPolicy()
    if self:GetbIsInEndState() and nil ~= self.Delegate_OnStateEnterEnd then
      self.Delegate_OnStateEnterEnd:ExecuteIfBind()
    end
    if nil ~= self.Delegate_OnStateChange then
      self.Delegate_OnStateChange:ExecuteIfBind(self.InteractingObjectActor.InteractingObjectLastStateIndex, self.InteractingObjectActor.InteractingObjectCurrentStateIndex)
    end
  else
    _SP.Logger.LogWarn("lt_BW_InteractingObject_StateFlowItem:RefreshConditionRegister StateFlowLoader is nil InteractingObjectID : " .. tostring(self.InteractingObjectID))
  end
end

function lt_BW_InteractingObject_StateFlowItem:GetInteractingObjectActor()
  return self.InteractingObjectActor
end

function lt_BW_InteractingObject_StateFlowItem:CreatePlotActor()
end

function lt_BW_InteractingObject_StateFlowItem:OnInteractingObjectFocusIn()
  self.bIsFocused = true
  for key, value in pairs(self.CurrentConditionList) do
    if value[SubModuleConfig.ConditionType.FocusOn] ~= nil then
      local tbl = value[SubModuleConfig.ConditionType.FocusOn]
      tbl:OnFocusedOn()
    end
    if nil ~= value[SubModuleConfig.ConditionType.FocusOut] then
      local tbl = value[SubModuleConfig.ConditionType.FocusOut]
      tbl:OnFocusedOn()
    end
    if nil ~= value[SubModuleConfig.ConditionType.Observe] then
      local tbl = value[SubModuleConfig.ConditionType.Observe]
      tbl:OnFocusedOn()
    end
  end
end

function lt_BW_InteractingObject_StateFlowItem:OnInteractingObjectFocusOut()
  self.bIsFocused = false
  for key, value in pairs(self.CurrentConditionList) do
    if value[SubModuleConfig.ConditionType.FocusOn] ~= nil then
      local tbl = value[SubModuleConfig.ConditionType.FocusOn]
      if nil ~= tbl then
        tbl:OnFocusedOut()
      end
    end
    if nil ~= value[SubModuleConfig.ConditionType.FocusOut] then
      local tbl = value[SubModuleConfig.ConditionType.FocusOut]
      if nil ~= tbl then
        tbl:OnFocusedOut()
      end
    end
    if nil ~= value[SubModuleConfig.ConditionType.Observe] then
      local tbl = value[SubModuleConfig.ConditionType.Observe]
      if nil ~= tbl then
        tbl:OnFocusedOut()
      end
    end
  end
end

function lt_BW_InteractingObject_StateFlowItem:OnInteractingObjectSurveyIn(Distance)
  local LastSurveyTransitionType = self.SurveyTransitionType
  self.bIsSurveyed = false
  self.SurveyTransitionType = SubModuleConfig.SurveyTransitionType.None
  self.SurveyProgress = 0.0
  for key, value in pairs(self.CurrentConditionList) do
    if value[SubModuleConfig.ConditionType.SurveyOn] ~= nil then
      local tbl = value[SubModuleConfig.ConditionType.SurveyOn]
      self.SurveyTransitionType, self.SurveyProgress = tbl:OnSurveyOn(Distance)
      if self.SurveyTransitionType == SubModuleConfig.SurveyTransitionType.SurveySuccess then
        self.bIsSurveyed = true
      end
    end
    if nil ~= value[SubModuleConfig.ConditionType.SurveyOut] then
      local tbl = value[SubModuleConfig.ConditionType.SurveyOut]
      tbl:OnSurveyOn(Distance)
      self.bIsSurveyed = true
      self.SurveyTransitionType = SubModuleConfig.SurveyTransitionType.SurveySuccess
      self.SurveyProgress = 1.0
    end
    if nil ~= value[SubModuleConfig.ConditionType.PreInteractive] then
      local tbl = value[SubModuleConfig.ConditionType.PreInteractive]
      self.SurveyTransitionType, self.SurveyProgress = tbl:OnSurveyOn(Distance)
      if self.SurveyTransitionType == SubModuleConfig.SurveyTransitionType.SurveySuccess then
        self.bIsSurveyed = true
      end
    end
  end
  if LastSurveyTransitionType ~= self.SurveyTransitionType and nil ~= self.Delegate_OnSurveyStateChange then
    self.Delegate_OnSurveyStateChange:ExecuteIfBind(LastSurveyTransitionType, self.SurveyTransitionType)
  end
  return self.SurveyTransitionType, self.SurveyProgress
end

function lt_BW_InteractingObject_StateFlowItem:OnInteractingObjectSurveyOut()
  local LastSurveyTransitionType = self.SurveyTransitionType
  self.bIsSurveyed = false
  for key, value in pairs(self.CurrentConditionList) do
    if value[SubModuleConfig.ConditionType.SurveyOn] ~= nil then
      local tbl = value[SubModuleConfig.ConditionType.SurveyOn]
      tbl:OnSurveyOut()
    end
    if nil ~= value[SubModuleConfig.ConditionType.SurveyOut] then
      local tbl = value[SubModuleConfig.ConditionType.SurveyOut]
      tbl:OnSurveyOut()
    end
    if nil ~= value[SubModuleConfig.ConditionType.PreInteractive] then
      local tbl = value[SubModuleConfig.ConditionType.PreInteractive]
      tbl:OnSurveyOut()
    end
  end
  self.SurveyTransitionType = SubModuleConfig.SurveyTransitionType.None
  if LastSurveyTransitionType ~= self.SurveyTransitionType and nil ~= self.Delegate_OnSurveyStateChange then
    self.Delegate_OnSurveyStateChange:ExecuteIfBind(LastSurveyTransitionType, self.SurveyTransitionType)
  end
end

function lt_BW_InteractingObject_StateFlowItem:OnInteractingObjectLanternLightIn()
  self.bIsLanternLit = false
  self.LanternLightTransitionType = SubModuleConfig.LanternLightTransitionType.None
  self.LanternLightProgress = 0.0
  for key, value in pairs(self.CurrentConditionList) do
    if value[SubModuleConfig.ConditionType.LanternLightOn] ~= nil then
      local tbl = value[SubModuleConfig.ConditionType.LanternLightOn]
      self.LanternLightTransitionType, self.LanternLightProgress = tbl:OnLanternLightIn()
      if self.LanternLightTransitionType == SubModuleConfig.LanternLightTransitionType.LightOnSuccess then
        self.bIsLanternLit = true
      end
    end
  end
  return self.LanternLightTransitionType, self.LanternLightProgress
end

function lt_BW_InteractingObject_StateFlowItem:OnInteractingObjectLanternLightOut()
  self.bIsLanternLit = false
  self.LanternLightTransitionType = SubModuleConfig.LanternLightTransitionType.None
  self.LanternLightProgress = 0.0
  for key, value in pairs(self.CurrentConditionList) do
    if value[SubModuleConfig.ConditionType.LanternLightOn] ~= nil then
      local tbl = value[SubModuleConfig.ConditionType.LanternLightOn]
      tbl:OnLanternLightOut()
    end
  end
end

function lt_BW_InteractingObject_StateFlowItem:OnInteractingObjectAbsorbedIn()
  for key, value in pairs(self.CurrentConditionList) do
    if value[SubModuleConfig.ConditionType.StartAbsorbed] ~= nil then
      local tbl = value[SubModuleConfig.ConditionType.StartAbsorbed]
      tbl:OnAbsorbedIn()
    end
    if nil ~= value[SubModuleConfig.ConditionType.AbsorbedSuccess] then
      local tbl = value[SubModuleConfig.ConditionType.AbsorbedSuccess]
      tbl:OnAbsorbedIn()
    end
    if nil ~= value[SubModuleConfig.ConditionType.AbsorbedFailed] then
      local tbl = value[SubModuleConfig.ConditionType.AbsorbedFailed]
      tbl:OnAbsorbedIn()
    end
  end
end

function lt_BW_InteractingObject_StateFlowItem:OnInteractingObjectAbsorbedOut()
  for key, value in pairs(self.CurrentConditionList) do
    if value[SubModuleConfig.ConditionType.StartAbsorbed] ~= nil then
      local tbl = value[SubModuleConfig.ConditionType.StartAbsorbed]
      tbl:OnAbsorbedOut()
    end
    if nil ~= value[SubModuleConfig.ConditionType.AbsorbedSuccess] then
      local tbl = value[SubModuleConfig.ConditionType.AbsorbedSuccess]
      tbl:OnAbsorbedOut()
    end
    if nil ~= value[SubModuleConfig.ConditionType.AbsorbedFailed] then
      local tbl = value[SubModuleConfig.ConditionType.AbsorbedFailed]
      tbl:OnAbsorbedOut()
    end
  end
end

function lt_BW_InteractingObject_StateFlowItem:CheckCanCapture()
  for key, value in pairs(self.CurrentConditionList) do
    if value[SubModuleConfig.ConditionType.Physics_Control] ~= nil then
      return true
    end
    if nil ~= value[SubModuleConfig.ConditionType.Physics_Pulling] then
      return true
    end
    if nil ~= value[SubModuleConfig.ConditionType.Physics_StartGrab] then
      return true
    end
    if nil ~= value[SubModuleConfig.ConditionType.Physics_GrabSuccess] then
      return true
    end
    if nil ~= value[SubModuleConfig.ConditionType.Physics_Grab] then
      return true
    end
    if nil ~= value[SubModuleConfig.ConditionType.FocusOn] then
      return true
    end
    if nil ~= value[SubModuleConfig.ConditionType.Capture_PickUp] then
      return true
    end
    if nil ~= value[SubModuleConfig.ConditionType.Capture_StartPick] then
      return true
    end
    if nil ~= value[SubModuleConfig.ConditionType.Capture_PickUpEnd] then
      return true
    end
    if nil ~= value[SubModuleConfig.ConditionType.Capture_HoldingRelease] then
      return true
    end
    if nil ~= value[SubModuleConfig.ConditionType.Capture_FallDown] then
      return true
    end
  end
  return false
end

function lt_BW_InteractingObject_StateFlowItem:OnInteractingObjectCaptureTick(TargetPos)
  if self.ResetVFXState ~= ResetVFXState.None then
    return false, false
  end
  self.IsInCapture = true
  if self.IsPhysicsActor then
    return self:OnPhysicsObjectCaptureTick(TargetPos)
  else
    return self:OnSimulateObjectCaptureTick(TargetPos)
  end
end

function lt_BW_InteractingObject_StateFlowItem:OnPhysicsObjectCaptureTick(TargetPos)
  for key, value in pairs(self.CurrentConditionList) do
    if value[SubModuleConfig.ConditionType.Physics_Control] ~= nil then
      local condition = value[SubModuleConfig.ConditionType.Physics_Control]
      local controlSuccess = condition:OnCaptureTick(TargetPos)
      if true == controlSuccess then
        return true, false
      end
    end
    if nil ~= value[SubModuleConfig.ConditionType.Physics_StartGrab] then
      local condition = value[SubModuleConfig.ConditionType.Physics_StartGrab]
      local grabSuccess = condition:OnCaptureTick(TargetPos)
      if true == grabSuccess then
        return true, false
      end
    end
    if nil ~= value[SubModuleConfig.ConditionType.Physics_Pulling] then
      local condition = value[SubModuleConfig.ConditionType.Physics_Pulling]
      local pullingSuccess = condition:OnCaptureTick(TargetPos)
      if true == pullingSuccess then
        return true, false
      end
    end
    if nil ~= value[SubModuleConfig.ConditionType.Physics_Grab] then
      local condition = value[SubModuleConfig.ConditionType.Physics_Grab]
      local grabSuccess = condition:OnCaptureTick(TargetPos)
      if true == grabSuccess then
        return true, true
      end
    end
    if nil ~= value[SubModuleConfig.ConditionType.Physics_GrabSuccess] then
      return true, false
    end
  end
  return false, false
end

function lt_BW_InteractingObject_StateFlowItem:OnSimulateObjectCaptureTick(TargetPos)
  for key, value in pairs(self.CurrentConditionList) do
    if value[SubModuleConfig.ConditionType.FocusOn] ~= nil then
      self.bIsFocused = true
      local condition = value[SubModuleConfig.ConditionType.FocusOn]
      condition:OnFocusedOn()
      return true, false
    end
    if nil ~= value[SubModuleConfig.ConditionType.Capture_PickUp] then
      local condition = value[SubModuleConfig.ConditionType.Capture_PickUp]
      condition:OnPickUpStart(TargetPos)
      return true, false
    end
    if nil ~= value[SubModuleConfig.ConditionType.Capture_StartPick] then
      local condition = value[SubModuleConfig.ConditionType.Capture_StartPick]
      condition:OnCaptureStartPickTimerOn()
      return true, false
    end
    if nil ~= value[SubModuleConfig.ConditionType.Capture_PickUpEnd] then
      local condition = value[SubModuleConfig.ConditionType.Capture_PickUpEnd]
      condition:OnPickUpEnd()
      return true, true
    end
    if nil ~= value[SubModuleConfig.ConditionType.Capture_HoldingRelease] then
      if UE.USPGameLuaFunctionLibrary.CheckInteractingObjectIsTraceOtherBlock(_SP.GetWorld(), self.InteractingInstanceID) == false then
        return false, false
      end
      local condition = value[SubModuleConfig.ConditionType.Capture_HoldingRelease]
      condition:OnHolding(TargetPos)
      return true, true
    end
  end
  return false, false
end

function lt_BW_InteractingObject_StateFlowItem:OnCaptureReleaseTick()
  return self:OnInteractingObjectCaptureEnd(true)
end

function lt_BW_InteractingObject_StateFlowItem:OnInteractingObjectCaptureEnd(InPendingList)
  self.IsInCapture = false
  if self.IsPhysicsActor then
    return self:OnPhysicsObjectCaptureEnd(InPendingList)
  else
    return self:OnSimulateObjectCaptureEnd()
  end
end

function lt_BW_InteractingObject_StateFlowItem:OnPhysicsObjectCaptureEnd(InPendingList)
  if self.InteractingObjectActor ~= nil and self.InteractingObjectActor:IsValid() then
    self.InteractingObjectActor:SetLastReleaseType(UE.EPhysicsActorReleaseType.Released)
    self:DisableCameraLimit()
    self.InteractingObjectActor:DestroyTrajectoryPreview()
  end
  for key, value in pairs(self.CurrentConditionList) do
    if nil ~= value[SubModuleConfig.ConditionType.Physics_Pulling] then
      local condition = value[SubModuleConfig.ConditionType.Physics_Pulling]
      condition:OnCaptureEnd()
      return true
    end
    if nil ~= value[SubModuleConfig.ConditionType.Physics_Grab] then
      local condition = value[SubModuleConfig.ConditionType.Physics_Grab]
      condition:OnCaptureEnd()
      return condition.ConditionState ~= SubModuleConfig.ConditionState.Active
    end
    if nil ~= value[SubModuleConfig.ConditionType.Physics_GrabFailed] then
      local condition = value[SubModuleConfig.ConditionType.Physics_GrabFailed]
      condition:OnCaptureEnd()
      return condition.ConditionState ~= SubModuleConfig.ConditionState.Active
    end
    if nil ~= value[SubModuleConfig.ConditionType.Physics_GrabSuccess] then
      return true
    end
  end
  if false == InPendingList then
    self:DeActivePhysics()
  end
  return true
end

function lt_BW_InteractingObject_StateFlowItem:OnSimulateObjectCaptureEnd()
  for key, value in pairs(self.CurrentConditionList) do
    if value[SubModuleConfig.ConditionType.FocusOn] ~= nil then
      local condition = value[SubModuleConfig.ConditionType.FocusOn]
      condition:OnFocusedOut()
      return true
    end
    if nil ~= value[SubModuleConfig.ConditionType.FocusOut] then
      local condition = value[SubModuleConfig.ConditionType.FocusOut]
      condition:OnFocusedOut()
      return false
    end
    if nil ~= value[SubModuleConfig.ConditionType.Capture_PickUp] then
      local condition = value[SubModuleConfig.ConditionType.Capture_PickUp]
      condition:OnBreakOut()
      return false
    end
    if nil ~= value[SubModuleConfig.ConditionType.Capture_StartPick] then
      local condition = value[SubModuleConfig.ConditionType.Capture_StartPick]
      condition:OnBreakOut()
      return false
    end
    if nil ~= value[SubModuleConfig.ConditionType.Capture_PickUpEnd] then
      local condition = value[SubModuleConfig.ConditionType.Capture_PickUpEnd]
      condition:OnBreakOut()
      return false
    end
    if nil ~= value[SubModuleConfig.ConditionType.Capture_HoldingRelease] then
      local condition = value[SubModuleConfig.ConditionType.Capture_HoldingRelease]
      condition:OnHoldingRelease()
      return false
    end
    if nil ~= value[SubModuleConfig.ConditionType.Capture_FallDown] then
      local condition = value[SubModuleConfig.ConditionType.Capture_FallDown]
      condition:OnFallDown()
      return true
    end
  end
  return true
end

function lt_BW_InteractingObject_StateFlowItem:OnInteractingObjectCaptureThrow()
  self.IsInCapture = false
  if self.IsPhysicsActor then
    return self:OnPhysicsObjectCaptureThrow()
  else
    return self:OnSimulateObjectCaptureEnd()
  end
end

function lt_BW_InteractingObject_StateFlowItem:OnPhysicsObjectCaptureThrow()
  if self.InteractingObjectActor ~= nil and self.InteractingObjectActor:IsValid() then
    self:DisableCameraLimit()
    self.InteractingObjectActor:DestroyTrajectoryPreview()
  end
  for key, value in pairs(self.CurrentConditionList) do
    if nil ~= value[SubModuleConfig.ConditionType.Physics_Pulling] then
      local condition = value[SubModuleConfig.ConditionType.Physics_Pulling]
      condition:OnCaptureEnd()
      return true
    end
    if nil ~= value[SubModuleConfig.ConditionType.Physics_Throw] then
      local condition = value[SubModuleConfig.ConditionType.Physics_Throw]
      condition:OnCaptureThrow()
      return true
    end
  end
  return false
end

function lt_BW_InteractingObject_StateFlowItem:OnCoreTick(DeltaTime)
  if self.InteractingObjectActor == nil or not self.InteractingObjectActor:IsValid() then
    if self.bResetOverlapProtectionActive == true then
      self:ClearResetOverlapProtectionState(false)
    end
    return
  end
  self:TickResetVFX()
  if self.bResetOverlapProtectionActive == true then
    self:TickResetOverlapProtection()
    return
  end
  self:TickPendingPhysicsSettle()
  if self.BIsActive == false then
    return
  end
  self:TickCondition()
  self:CheckEnterState()
  self:TickCheckDestroy(DeltaTime)
  if nil ~= self.InteractingParamSetter then
    self.InteractingParamSetter:OnCoreTick()
  end
end

function lt_BW_InteractingObject_StateFlowItem:TickDebug(PlayerX, PlayerY, PlayerZ)
  if self.EnableDebug then
    if self.InteractingObjectActor == nil or not self.InteractingObjectActor:IsValid() then
      return
    end
    local ActiveColor = SubModuleConfig.DebugActiveColor
    if self.BIsActive ~= true then
      ActiveColor = SubModuleConfig.DebugDeActiveColor
    end
    local InteractingActorLocation = self.InteractingObjectActor:K2_GetActorLocation()
    local DistanceX = PlayerX - InteractingActorLocation.X
    local DistanceY = PlayerY - InteractingActorLocation.Y
    local DistanceZ = PlayerZ - InteractingActorLocation.Z
    local DistanceSquare = DistanceX * DistanceX + DistanceY * DistanceY + DistanceZ * DistanceZ
    if DistanceSquare < 1000000 then
    end
  end
end

function lt_BW_InteractingObject_StateFlowItem:CheckEnterState()
  if self.InteractingObjectActor == nil or not self.InteractingObjectActor:IsValid() then
    return
  end
  if self.bWaitingEnterNextState then
    local NextState = self.InteractingObjectActor.InteractingObjectNextStateIndex or 0
    self.InteractingState = NextState
    self:OnEnterNewState()
  end
end

function lt_BW_InteractingObject_StateFlowItem:BuildConditionTickPolicy()
  self.CurrentConditionTickPolicy = {}
  self.LastSpatialTickSkip = {}
  for ConfigIndex, Group in pairs(self.CurrentConditionList) do
    self.CurrentConditionTickPolicy[ConfigIndex] = {
      ActiveTickList = {},
      SpatialTickList = {},
      MaxSpatialTickDistance = 0,
      HasLeaveRangeSpatialCondition = false,
      RangeCheckType = 0
    }
    self.LastSpatialTickSkip[ConfigIndex] = false
    for _, ConditionObject in pairs(Group) do
      if ConditionObject:NeedTick() then
        if ConditionObject:IsSpatialTickCondition() then
          self.CurrentConditionTickPolicy[ConfigIndex].SpatialTickList[#self.CurrentConditionTickPolicy[ConfigIndex].SpatialTickList + 1] = ConditionObject
          local SpatialDistance = ConditionObject:GetSpatialTickDistance()
          if nil ~= SpatialDistance and SpatialDistance > self.CurrentConditionTickPolicy[ConfigIndex].MaxSpatialTickDistance then
            self.CurrentConditionTickPolicy[ConfigIndex].MaxSpatialTickDistance = SpatialDistance
            self.CurrentConditionTickPolicy[ConfigIndex].RangeCheckType = ConditionObject.RangeCheckType
          end
          if ConditionObject:IsLeaveRangeSpatialCondition() then
            self.CurrentConditionTickPolicy[ConfigIndex].HasLeaveRangeSpatialCondition = true
          end
        else
          self.CurrentConditionTickPolicy[ConfigIndex].ActiveTickList[#self.CurrentConditionTickPolicy[ConfigIndex].ActiveTickList + 1] = ConditionObject
        end
      end
    end
  end
end

function lt_BW_InteractingObject_StateFlowItem:TickCondition()
  local bBreakLoop = false
  self:ClearTickDistanceToPlayerCache()
  if self.CurrentConditionTickPolicy == nil then
    self:BuildConditionTickPolicy()
  end
  for key, Group in pairs(self.CurrentConditionList) do
    if false == bBreakLoop then
      local bIsAllFinished = true
      for index, ivalue in pairs(Group) do
        if ivalue.ConditionState ~= SubModuleConfig.ConditionState.Finish then
          bIsAllFinished = false
        end
      end
      local GroupPolicy = self.CurrentConditionTickPolicy and self.CurrentConditionTickPolicy[key]
      if self.BIsActive == true and nil ~= GroupPolicy then
        self:TickConditionList(GroupPolicy.ActiveTickList)
        self:TickSpatialConditionList(key, GroupPolicy)
      end
      if true == bIsAllFinished and false == self:GetbIsInEndState() then
        local TargetIndex = self.StateFlowLoader:GetConditionGroupSwitchToIndex(key)
        if TargetIndex >= 0 then
          self.InteractingObjectActor.InteractingObjectNextStateIndex = TargetIndex
          self.bWaitingEnterNextState = self.InteractingObjectActor.InteractingObjectNextStateIndex >= 0
        end
        self:ClearStateInfo()
        bBreakLoop = true
      end
    end
  end
  self:ClearTickDistanceToPlayerCache()
end

function lt_BW_InteractingObject_StateFlowItem:TickConditionList(ConditionList)
  for _, ConditionObject in ipairs(ConditionList) do
    if ConditionObject.ConditionState == SubModuleConfig.ConditionState.Active then
      ConditionObject:OnCoreTick()
    end
  end
end

function lt_BW_InteractingObject_StateFlowItem:TickSpatialConditionList(GroupPolicyIndex, GroupPolicy)
  local SpatialTickList = GroupPolicy.SpatialTickList
  if #SpatialTickList <= 0 then
    return
  end
  local bSkipSpatialTick = false
  if GroupPolicy.HasLeaveRangeSpatialCondition ~= true and GroupPolicy.MaxSpatialTickDistance > 0 then
    local CurrentDistance = self:GetTickDistanceToPlayer(GroupPolicy.RangeCheckType)
    bSkipSpatialTick = CurrentDistance >= 0 and CurrentDistance > GroupPolicy.MaxSpatialTickDistance * SpatialTickDistanceScale
  end
  if bSkipSpatialTick and true == self.LastSpatialTickSkip[GroupPolicyIndex] then
    return
  end
  self:TickConditionList(SpatialTickList)
  self.LastSpatialTickSkip[GroupPolicyIndex] = bSkipSpatialTick
end

function lt_BW_InteractingObject_StateFlowItem:GetConditionName(ConditionType)
  if ConditionType and SubModuleConfig.ConditionPath[ConditionType] then
    local ClassPath = SubModuleConfig.ConditionPath[ConditionType]
    local Splits = _SP.SPUtil.split(ClassPath, "_")
    if #Splits > 0 then
      return Splits[#Splits]
    end
  end
  return ""
end

function lt_BW_InteractingObject_StateFlowItem:TickCheckDestroy(DeltaTime)
  if self:GetbIsInDestroyState() == true then
    self.DestroyTime = self.DestroyTime - DeltaTime
    if self.DestroyTime < 0 then
      self:DestroyInteractingObject()
    end
  end
end

function lt_BW_InteractingObject_StateFlowItem:OnSetActive()
  self:CancelPendingPhysicsSettle(PhysicsSettleCancelReason.OnSetActive)
  self:ApplyActiveState(true)
  self:CheckEnterState()
  self:TryRestorePhysics()
end

function lt_BW_InteractingObject_StateFlowItem:ApplyActiveState(InActive)
  for key, Group in pairs(self.CurrentConditionList) do
    for index, ivalue in pairs(Group) do
      if InActive then
        ivalue:SetConditionActive()
      else
        ivalue:SetConditionDeActive()
      end
    end
  end
  self:SetActive(InActive)
end

function lt_BW_InteractingObject_StateFlowItem:TryRestorePhysics()
  if self.CacheActivePhysics ~= true then
    return
  end
  self.CacheActivePhysics = false
  if false == self.IsPhysicsActor then
    return
  end
  local InteractingObjectSubModule = _SP.ModuleManager.CurrentModule:GetSubModule("InteractingObjectSubModule")
  if nil == InteractingObjectSubModule then
    return
  end
  local StateFlowSystem = InteractingObjectSubModule:GetSubModuleSystem("StateFlowSystem")
  if nil == StateFlowSystem then
    return
  end
  if true == StateFlowSystem.LimitPhysicsNum then
    return
  end
  self:ActivePhysics()
end

function lt_BW_InteractingObject_StateFlowItem:OnSetDeActive()
  self:CancelPendingPhysicsSettle(PhysicsSettleCancelReason.OnSetDeActive)
  self:ApplyActiveState(false)
  self.CacheActivePhysics = self.IsPhysicsActive
  self:DeActivePhysics()
end

function lt_BW_InteractingObject_StateFlowItem:SetActive(InActive)
  self.BIsActive = InActive
  if self.InteractingObjectActor ~= nil and self.InteractingObjectActor:IsValid() then
    self.InteractingObjectActor.bIsInteractingObjectActive = self.BIsActive
    self.InteractingObjectActor:K2_OnActiveStateChange(InActive)
  end
end

function lt_BW_InteractingObject_StateFlowItem:IsActive()
  return self.BIsActive == true
end

function lt_BW_InteractingObject_StateFlowItem:SetHideInGame(bIsHide, bChangeCollection)
  if self.InteractingObjectManager ~= nil then
    self.InteractingObjectManager:SetInteractingObjectHideInGame(self.InteractingInstanceID, bIsHide, bChangeCollection)
  end
end

function lt_BW_InteractingObject_StateFlowItem:SetDisableLogic(bIsDisableLogic)
  if self.InteractingObjectManager ~= nil then
    self.InteractingObjectManager:SetInteractingObjectDisableLogic(self.InteractingInstanceID, bIsDisableLogic)
  end
end

function lt_BW_InteractingObject_StateFlowItem:ClearStateInfo()
  for key, Group in pairs(self.CurrentConditionList) do
    for index, ivalue in pairs(Group) do
      ivalue:OnUnInitialize_Base()
    end
  end
  self.CurrentConditionList = {}
  self.CurrentConditionTickPolicy = nil
  self:ClearTickDistanceToPlayerCache()
end

function lt_BW_InteractingObject_StateFlowItem:OnUnInitialize()
  self:CancelResetVFXFlow()
  self:ClearResetOverlapProtectionState(true)
  self:CancelPendingPhysicsSettle(PhysicsSettleCancelReason.UnInitialize)
  self:OnSetDeActive()
  self:ClearStateInfo()
  if self.ParentSubModule ~= nil then
    local StateFlowSystem = self.ParentSubModule:GetSubModuleSystem("StateFlowSystem")
    if nil ~= StateFlowSystem and nil ~= self.StateFlowLoader then
      self.StateFlowLoader:Reset()
      StateFlowSystem:ReturnStateFlowLoaderToPool(self.StateFlowLoader)
    end
  end
  self.InteractingInstanceID = nil
  self.InteractingObjectID = nil
  self.InteractingState = nil
  self.InteractingObjectStartState = nil
  self.InteractingObjectTypeID = nil
  self.StateFlowLoader = nil
  self.InteractingObjectActor = nil
  self.InteractingObjectManager = nil
  self.ParentViewModel = nil
  self.ParentSubModule = nil
  self.SpawnTransform = nil
  self.ModuleName = nil
  self.InteractingParamSetter = nil
  self.Delegate_OnStateChange = nil
  self.Delegate_OnStateEnterEnd = nil
  self.Delegate_OnSurveyStateChange = nil
  self.Delegate_OnResetVFXComplete = nil
  self.ConditionGroupTable = nil
end

function lt_BW_InteractingObject_StateFlowItem:GetbIsInEndState()
  return self.InteractingState == self.StateFlowLoader.EndStateIndex
end

function lt_BW_InteractingObject_StateFlowItem:GetbIsInDestroyState()
  if self.InteractingObjectActor then
    return self.InteractingObjectActor.bInDestroyState
  end
  return false
end

function lt_BW_InteractingObject_StateFlowItem:GetDistanceToPlayer()
  if self.InteractingObjectManager == nil then
    return -1
  end
  local InteractingObjectInfo = self.InteractingObjectManager.GetInterActingObjectInfo_CPP(_SP.GetWorld(), self.InteractingInstanceID)
  if nil ~= InteractingObjectInfo then
    return InteractingObjectInfo.DistanceToPlayer
  end
  return -1
end

function lt_BW_InteractingObject_StateFlowItem:GetHorizontalDistanceToPlayer()
  if self.InteractingObjectManager == nil then
    return -1
  end
  local InteractingObjectInfo = self.InteractingObjectManager.GetInterActingObjectInfo_CPP(_SP.GetWorld(), self.InteractingInstanceID)
  if nil ~= InteractingObjectInfo then
    return InteractingObjectInfo.HorizontalDistanceToPlayer
  end
  return -1
end

function lt_BW_InteractingObject_StateFlowItem:ClearTickDistanceToPlayerCache()
  self.TickDistanceToPlayerCache = nil
  self.TickHorizontalDistanceToPlayerCache = nil
end

function lt_BW_InteractingObject_StateFlowItem:GetTickDistanceToPlayer(RangeCheckType)
  if RangeCheckType == SubModuleConfig.RangeCheckType.Cylindrical then
    if self.TickHorizontalDistanceToPlayerCache == nil then
      self.TickHorizontalDistanceToPlayerCache = self:GetHorizontalDistanceToPlayer()
    end
    return self.TickHorizontalDistanceToPlayerCache
  end
  if nil == self.TickDistanceToPlayerCache then
    self.TickDistanceToPlayerCache = self:GetDistanceToPlayer()
  end
  return self.TickDistanceToPlayerCache
end

function lt_BW_InteractingObject_StateFlowItem:GetDistanceToCamera()
  local InteractingObjectInfo = self.InteractingObjectManager.GetInterActingObjectInfo_CPP(_SP.GetWorld(), self.InteractingInstanceID)
  if nil ~= InteractingObjectInfo then
    return InteractingObjectInfo.DistanceToCamera
  end
  return -1
end

function lt_BW_InteractingObject_StateFlowItem:GetHorizontalDistanceToCamera()
  local InteractingObjectInfo = self.InteractingObjectManager.GetInterActingObjectInfo_CPP(_SP.GetWorld(), self.InteractingInstanceID)
  if nil ~= InteractingObjectInfo then
    return InteractingObjectInfo.HorizontalDistanceToCamera
  end
  return -1
end

function lt_BW_InteractingObject_StateFlowItem:GetVerticalDistanceToCamera()
  local InteractingObjectInfo = self.InteractingObjectManager.GetInterActingObjectInfo_CPP(_SP.GetWorld(), self.InteractingInstanceID)
  if nil ~= InteractingObjectInfo then
    return InteractingObjectInfo.VerticalDistanceToCamera
  end
  return -1
end

function lt_BW_InteractingObject_StateFlowItem:DestroyInteractingObject()
  if self.InteractingObjectManager ~= nil then
    local isSuccess = self.InteractingObjectManager:DestroyInteractingEntry(self.InteractingInstanceID)
    if false == isSuccess then
      _SP.Logger.LogWithGFrameNumber("lt_BW_InteractingObject_StateFlowItem:DestroyInteractingObject Failed InteractingInstanceID : %s InteractingObjectTypeID : %s ", tostring(self.InteractingInstanceID), tostring(self.InteractingObjectTypeID))
    end
  end
  if nil ~= self.ParentSubModule then
    local StateFlowSystem = self.ParentSubModule:GetSubModuleSystem("StateFlowSystem")
    if nil ~= StateFlowSystem then
      StateFlowSystem:DestroyAndReturnToPool(self.InteractingInstanceID)
    else
      _SP.Logger.LogWarn("lt_BW_InteractingObject_StateFlowItem:DestroyInteractingObject StateFlowSystem nil")
    end
  end
end

function lt_BW_InteractingObject_StateFlowItem:SetInteractingActorIdentifier(Identifier)
  if self.InteractingObjectManager ~= nil then
    self.InteractingObjectManager:SetInteractingActorIdentifier(self.InteractingInstanceID, Identifier)
  end
end

function lt_BW_InteractingObject_StateFlowItem:SendConditionLogicEvent(LogicEventKey)
  self:CallStateConditionFunction(SubModuleConfig.ConditionType.LogicEvent, "OnReceiveLogicEvent", LogicEventKey)
end

function lt_BW_InteractingObject_StateFlowItem:CheckCanBeObserve()
  for key, value in pairs(self.CurrentConditionList) do
    for enumtype, condition in pairs(value) do
      local type = condition.ConditionType
      local BCanBeObserve = type == SubModuleConfig.ConditionType.Observe
      if true == BCanBeObserve then
        return BCanBeObserve
      end
    end
  end
  return false
end

function lt_BW_InteractingObject_StateFlowItem:CallStateConditionFunction(ConditionID, FunctionName, ...)
  for key, Group in pairs(self.CurrentConditionList) do
    if nil ~= Group[ConditionID] and type(Group[ConditionID][FunctionName]) == "function" then
      if Group[ConditionID].ConditionState == SubModuleConfig.ConditionState.Active then
        Group[ConditionID][FunctionName](Group[ConditionID], ...)
      else
        _SP.Logger.LogWithGFrameNumber("lt_BW_InteractingObject_StateFlowItem:CallStateConditionFunction ConditionID : %s FunctionName : %s InteractingObject is not Active InteractingObjectTypeID : %s, state : %s", tostring(ConditionID), tostring(FunctionName), tostring(self.InteractingObjectTypeID), tostring(self.InteractingState))
      end
    end
  end
end

function lt_BW_InteractingObject_StateFlowItem:TryCallStateConditionFunction(ConditionID, FunctionName, ...)
  for key, Group in pairs(self.CurrentConditionList) do
    if nil ~= Group[ConditionID] and type(Group[ConditionID][FunctionName]) == "function" and Group[ConditionID].ConditionState == SubModuleConfig.ConditionState.Active then
      Group[ConditionID][FunctionName](Group[ConditionID], ...)
    end
  end
end

function lt_BW_InteractingObject_StateFlowItem:UpdateConditionParams(ConditionType, ParamTable)
  local bNeedRefreshTickPolicy = false
  for key, Group in pairs(self.CurrentConditionList) do
    if nil ~= Group[ConditionType] and type(Group[ConditionType].UpdateConfigParams) == "function" then
      Group[ConditionType]:UpdateConfigParams(ParamTable)
      bNeedRefreshTickPolicy = true
    end
  end
  if bNeedRefreshTickPolicy then
    self:BuildConditionTickPolicy()
  end
end

function lt_BW_InteractingObject_StateFlowItem:CheckCurrentStateIsHaveCondition(ConditionType)
  for key, value in pairs(self.CurrentConditionList) do
    for enumtype, condition in pairs(value) do
      if condition.ConditionState == SubModuleConfig.ConditionState.Active then
        local type = condition.ConditionType
        local bHaveTargetCondition = type == ConditionType
        if true == bHaveTargetCondition then
          return bHaveTargetCondition
        end
      end
    end
  end
  return false
end

function lt_BW_InteractingObject_StateFlowItem:CheckCurrentStateIsHaveLogicKey(LogicKey)
  for key, value in pairs(self.CurrentConditionList) do
    for enumtype, condition in pairs(value) do
      if condition.ConditionState == SubModuleConfig.ConditionState.Active then
        local type = condition.ConditionType
        if (type == self.ParentSubModule.SubModuleConfig.ConditionType.LogicEvent or type == self.ParentSubModule.SubModuleConfig.ConditionType.LogicEvent_LerpMove or type == self.ParentSubModule.SubModuleConfig.ConditionType.LogicEvent_LerpRotate or type == self.ParentSubModule.SubModuleConfig.ConditionType.LogicEvent_LerpMoveOffset) and condition.TargetLogicEventKey == LogicKey then
          return true
        end
      end
    end
  end
  return false
end

function lt_BW_InteractingObject_StateFlowItem:CheckCurrentStateConditionIsActive(ConditionType)
  for key, value in pairs(self.CurrentConditionList) do
    for enumtype, condition in pairs(value) do
      local TempConditionType = condition.ConditionType
      if ConditionType == TempConditionType then
        local IsActive = condition.ConditionState == self.ParentSubModule.SubModuleConfig.ConditionState.Active
        if true == IsActive then
          return IsActive
        end
      end
    end
  end
  return false
end

function lt_BW_InteractingObject_StateFlowItem:CheckIsControllerBySystem()
  for key, value in pairs(self.CurrentConditionList) do
    for enumtype, condition in pairs(value) do
      local TempConditionType = condition.ConditionType
      if self.ParentSubModule.SubModuleConfig.ConditionType.LogicEvent == TempConditionType then
        local IsActive = condition.bStartCheck == true
        if true == IsActive then
          return IsActive
        end
      end
    end
  end
  return false
end

function lt_BW_InteractingObject_StateFlowItem:CheckOnlyTargetLogicEventEnterState(LogicEventKey, TargetState)
  if self.StateFlowLoader ~= nil then
    local StateFlowConfigArray = self.StateFlowLoader:GetToStateConditions(TargetState)
    for _, StateFlowConfig in ipairs(StateFlowConfigArray) do
      local ItemGroup = StateFlowConfig.ConditionGroup
      for _, Item in ipairs(ItemGroup) do
        if Item.EnumType == SubModuleConfig.ConditionType.LogicEvent or Item.EnumType == SubModuleConfig.ConditionType.LogicEvent_LerpMove or Item.EnumType == SubModuleConfig.ConditionType.LogicEvent_LerpRotate or Item.EnumType == SubModuleConfig.ConditionType.LogicEvent_LerpMoveOffset then
          if Item.LogicEventKey ~= LogicEventKey then
            return false, SubModuleConfig.CheckLogicOnlyEventKeyEnterResult.OtherKeyEnter
          end
        else
          return false, SubModuleConfig.CheckLogicOnlyEventKeyEnterResult.OtherTypeConditionEnter
        end
      end
    end
    return true, SubModuleConfig.CheckLogicOnlyEventKeyEnterResult.NoError
  end
  return false, SubModuleConfig.CheckLogicOnlyEventKeyLeaveResult.GCBeforeCheck
end

function lt_BW_InteractingObject_StateFlowItem:CheckOnlyTargetLogicEventLeaveState(LogicEventKey, TargetState)
  if self.StateFlowLoader ~= nil then
    local StateFlowConfigArray = self.StateFlowLoader:GetLeaveStateConditions(TargetState)
    for _, StateFlowConfig in ipairs(StateFlowConfigArray) do
      local ItemGroup = StateFlowConfig.ConditionGroup
      for _, Item in ipairs(ItemGroup) do
        if Item.EnumType == SubModuleConfig.ConditionType.LogicEvent or Item.EnumType == SubModuleConfig.ConditionType.LogicEvent_LerpMove or Item.EnumType == SubModuleConfig.ConditionType.LogicEvent_LerpRotate or Item.EnumType == SubModuleConfig.ConditionType.LogicEvent_LerpMoveOffset then
          if Item.LogicEventKey ~= LogicEventKey then
            return false, SubModuleConfig.CheckLogicOnlyEventKeyLeaveResult.OtherKeyLeave
          end
        else
          return false, SubModuleConfig.CheckLogicOnlyEventKeyLeaveResult.OtherTypeConditionLeave
        end
      end
    end
    return true, SubModuleConfig.CheckLogicOnlyEventKeyLeaveResult.NoError
  end
  return false, SubModuleConfig.CheckLogicOnlyEventKeyLeaveResult.GCBeforeCheck
end

function lt_BW_InteractingObject_StateFlowItem:CheckOnlyTargetLogicEventFromStateToState(LogicEventKey, FromTargetStateIndex, ToTargetStateIndex)
  if self.StateFlowLoader ~= nil then
    local StateFlowConfigArray = self.StateFlowLoader:GetFromStateToStateConditions(FromTargetStateIndex, ToTargetStateIndex)
    for _, StateFlowConfig in ipairs(StateFlowConfigArray) do
      local ItemGroup = StateFlowConfig.ConditionGroup
      for _, Item in ipairs(ItemGroup) do
        if Item.EnumType == SubModuleConfig.ConditionType.LogicEvent or Item.EnumType == SubModuleConfig.ConditionType.LogicEvent_LerpMove or Item.EnumType == SubModuleConfig.ConditionType.LogicEvent_LerpRotate or Item.EnumType == SubModuleConfig.ConditionType.LogicEvent_LerpMoveOffset then
          if Item.LogicEventKey ~= LogicEventKey then
            return false, SubModuleConfig.CheckLogicOnlyEventKeyLeaveAndEnterResult.OtherKeyLeave
          end
        else
          return false, SubModuleConfig.CheckLogicOnlyEventKeyLeaveAndEnterResult.OtherTypeConditionLeave
        end
      end
    end
    return true, SubModuleConfig.CheckLogicOnlyEventKeyLeaveAndEnterResult.NoError
  end
  return false, SubModuleConfig.CheckLogicOnlyEventKeyLeaveAndEnterResult.GCBeforeCheck
end

function lt_BW_InteractingObject_StateFlowItem:CheckOnlyLogicEventLeaveState(TargetState)
  if self.StateFlowLoader ~= nil then
    local StateFlowConfigArray = self.StateFlowLoader:GetLeaveStateConditions(TargetState)
    for _, StateFlowConfig in ipairs(StateFlowConfigArray) do
      local ItemGroup = StateFlowConfig.ConditionGroup
      for _, Item in ipairs(ItemGroup) do
        if Item.EnumType == SubModuleConfig.ConditionType.LogicEvent or Item.EnumType == SubModuleConfig.ConditionType.LogicEvent_LerpMove or Item.EnumType == SubModuleConfig.ConditionType.LogicEvent_LerpRotate or Item.EnumType == SubModuleConfig.ConditionType.LogicEvent_LerpMoveOffset then
        else
          return false, SubModuleConfig.CheckLogicOnlyEventKeyLeaveResult.OtherTypeConditionLeave
        end
      end
    end
    return true, SubModuleConfig.CheckLogicOnlyEventKeyLeaveResult.NoError
  end
  return false, SubModuleConfig.CheckLogicOnlyEventKeyLeaveResult.GCBeforeCheck
end

function lt_BW_InteractingObject_StateFlowItem:OnRequestLogicKeyEventHandle(LogicEventKey)
  local TargetCondition
  for key, value in pairs(self.CurrentConditionList) do
    for enumtype, condition in pairs(value) do
      local TempConditionType = condition.ConditionType
      if TempConditionType == self.ParentSubModule.SubModuleConfig.ConditionType.LogicEvent then
        local ConditionLogicKey = condition.TargetLogicEventKey
        if LogicEventKey == ConditionLogicKey then
          TargetCondition = condition
        end
      end
    end
  end
  if nil == TargetCondition then
    _SP.Logger.Log("lt_BW_InteractingObject_StateFlowItem:OnRequestLogicKeyEventHandle Request : LogicEventKey can not found")
    return nil
  end
  return TargetCondition
end

function lt_BW_InteractingObject_StateFlowItem:GetInteractingObjectConditionProperty(ConditionType, PropertyName)
  for key, value in pairs(self.CurrentConditionList) do
    for enumtype, condition in pairs(value) do
      local TempConditionType = condition.ConditionType
      if ConditionType == TempConditionType then
        return condition[PropertyName]
      end
    end
  end
end

function lt_BW_InteractingObject_StateFlowItem:StartLerpActorRotationByTimer_Rotator(TargetRotation, LerpTime)
  if self.InteractingObjectActor ~= nil then
    self.InteractingObjectActor:StartLerpActorRotationByTimer_Rotator(TargetRotation, LerpTime)
  else
    _SP.Logger.LogWarn("lt_BW_InteractingObject_StateFlowItem:StartLerpActorRotationByTimer_Rotator Actor is nil")
  end
end

function lt_BW_InteractingObject_StateFlowItem:StartLerpActorRotationByTimer(Vector3Rotation, LerpTime)
  if self.InteractingObjectActor ~= nil then
    self.InteractingObjectActor:StartLerpActorRotationByTimer(Vector3Rotation, LerpTime)
  else
    _SP.Logger.LogWarn("lt_BW_InteractingObject_StateFlowItem:StartLerpActorRotationByTimer Actor is nil")
  end
end

function lt_BW_InteractingObject_StateFlowItem:StartLerpActorMoveOffsetByTimer(TargetMoveOffset, LerpTime, bCheckCollision)
  if self.InteractingObjectActor ~= nil then
    self.InteractingObjectActor:StartLerpActorMoveOffsetByTimer(TargetMoveOffset, LerpTime, bCheckCollision)
  else
    _SP.Logger.LogWarn("lt_BW_InteractingObject_StateFlowItem:StartLerpActorRotationByTimer Actor is nil")
  end
end

function lt_BW_InteractingObject_StateFlowItem:StartLerpActorPositionByTimer(TargetPosition, LerpTime, bCheckCollision)
  if self.InteractingObjectActor ~= nil then
    self.InteractingObjectActor:StartLerpActorPositionByTimer(TargetPosition, LerpTime, bCheckCollision)
  else
    _SP.Logger.LogWarn("lt_BW_InteractingObject_StateFlowItem:StartLerpActorRotationByTimer Actor is nil")
  end
end

function lt_BW_InteractingObject_StateFlowItem:StartLerpActorRotationByTimer_ApplyQuaternion(ApplyQuat, LerpTime)
  if self.InteractingObjectActor ~= nil then
    self.InteractingObjectActor:StartLerpActorRotationByTimer_ApplyQuaternion(ApplyQuat, LerpTime)
  else
    _SP.Logger.LogWarn("lt_BW_InteractingObject_StateFlowItem:StartLerpActorRotationByTimer_ApplyQuaternion Actor is nil")
  end
end

function lt_BW_InteractingObject_StateFlowItem:SetCameraLimit(PlaneCenter, PlaneNormal, PlaneSize, MaxAllowAngle, PullBackInterpSpeed)
  if self.IsPhysicsActor ~= true then
    return
  end
  if self.InteractingObjectActor == nil then
    return
  end
  self.InteractingObjectActor:SetCameraLimit(PlaneCenter, PlaneNormal, PlaneSize, MaxAllowAngle, PullBackInterpSpeed)
  self.bHasCameraLimit = true
end

function lt_BW_InteractingObject_StateFlowItem:EnableCameraLimit()
  if self.bHasCameraLimit ~= true then
    return
  end
  if self.InteractingObjectActor == nil then
    _SP.Logger.LogWarn("lt_BW_InteractingObject_StateFlowItem:EnableCameraLimit InteractingObjectActor is nil")
    return
  end
  self.InteractingObjectActor:EnableCameraLimit()
end

function lt_BW_InteractingObject_StateFlowItem:DisableCameraLimit()
  if self.bHasCameraLimit ~= true then
    return
  end
  if self.InteractingObjectActor == nil then
    _SP.Logger.LogWarn("lt_BW_InteractingObject_StateFlowItem:DisableCameraLimit InteractingObjectActor is nil")
    return
  end
  self.InteractingObjectActor:DisableCameraLimit()
end

function lt_BW_InteractingObject_StateFlowItem:SetNeedTickDistanceToPlayer(bNeedTickDistanceToPlayer)
  if true == bNeedTickDistanceToPlayer then
    self.RefreshNeedTickDistanceToPlayerCounter = self.RefreshNeedTickDistanceToPlayerCounter + 1
  else
    self.RefreshNeedTickDistanceToPlayerCounter = self.RefreshNeedTickDistanceToPlayerCounter - 1
  end
  self:RefreshNeedTickDistanceToPlayer()
end

function lt_BW_InteractingObject_StateFlowItem:SetInteractingObjectState(TargetState)
  _SP.Logger.LogWithGFrameNumber("lt_BW_InteractingObject_StateFlowItem:SetInteractingObjectState InteractingInstanceID : %s InteractingObjectTypeID : %s TargetState : %s", tostring(self.InteractingInstanceID), tostring(self.InteractingObjectTypeID), tostring(TargetState))
  if self.InteractingObjectActor == nil then
    return
  end
  if self.InteractingState == TargetState then
    return
  end
  self.InteractingObjectActor.InteractingObjectNextStateIndex = TargetState
  self.bWaitingEnterNextState = self.InteractingObjectActor.InteractingObjectNextStateIndex >= 0
  self:ClearStateInfo()
end

function lt_BW_InteractingObject_StateFlowItem:SetNeedTickDistanceToCamera(bNeedTickDistanceToCamera)
  if true == bNeedTickDistanceToCamera then
    self.RefreshNeedTickDistanceToCameraCounter = self.RefreshNeedTickDistanceToCameraCounter + 1
  else
    self.RefreshNeedTickDistanceToCameraCounter = self.RefreshNeedTickDistanceToCameraCounter - 1
  end
  self:RefreshNeedTickDistanceToCamera()
end

function lt_BW_InteractingObject_StateFlowItem:RefreshNeedTickDistanceToPlayer()
  if self.InteractingObjectManager ~= nil then
    self.InteractingObjectManager:SetInteractingObjectNeedTickDistanceToPlayer(self.InteractingInstanceID, self.RefreshNeedTickDistanceToPlayerCounter > 0)
  end
end

function lt_BW_InteractingObject_StateFlowItem:RefreshNeedTickDistanceToCamera()
  if self.InteractingObjectManager ~= nil then
    self.InteractingObjectManager:SetInteractingObjectNeedTickDistanceToCamera(self.InteractingInstanceID, self.RefreshNeedTickDistanceToCameraCounter > 0)
  end
end

function lt_BW_InteractingObject_StateFlowItem:SetVariantParam(InParamMap)
  if not self.IsVariantActor then
    local paramKeys = ""
    if nil ~= InParamMap and type(InParamMap) == "table" then
      local keyList = {}
      for k, _ in pairs(InParamMap) do
        keyList[#keyList + 1] = tostring(k)
      end
      paramKeys = table.concat(keyList, ",")
    end
    _SP.Logger.LogWarn("lt_BW_InteractingObject_StateFlowItem:SetVariantParam Not Variant Actor InstanceID : %s, TypeID : %s, ParamKeys : [%s]", tostring(self.InteractingInstanceID), tostring(self.InteractingObjectTypeID), paramKeys)
  elseif nil == self.InteractingObjectActor then
    _SP.Logger.LogWarn("lt_BW_InteractingObject_StateFlowItem:SetVariantParam InteractingObjectActor is null InstanceID : %s, TypeID : %s", tostring(self.InteractingInstanceID), tostring(self.InteractingObjectTypeID))
  else
    UE.UInteractingObjectManager.SetActorVariantParamValue_CPP(_SP.GetWorld(), self.InteractingInstanceID, InParamMap)
  end
end

function lt_BW_InteractingObject_StateFlowItem:SetParamValue(InValue)
  if self.InteractingParamSetter ~= nil then
    self.InteractingParamSetter:SetValue(InValue)
  end
end

function lt_BW_InteractingObject_StateFlowItem:SetStringArrayParamValue(InValue)
  if self.InteractingParamSetter ~= nil then
    self.InteractingParamSetter:SetStringArrayValue(InValue)
  end
end

function lt_BW_InteractingObject_StateFlowItem:ResetAllParam()
  if self.InteractingParamSetter ~= nil then
    self.InteractingParamSetter:ResetAllParam()
  end
end

function lt_BW_InteractingObject_StateFlowItem:DrawDebug_Sphere(Radius, Angle_Start, Angle_End, Color)
  if self.InteractingObjectActor == nil then
    _SP.Logger.LogWarn("lt_BW_InteractingObject_StateFlowItem:DrawDebug_Sphere InteractingObjectActor is nil")
    return
  end
  self.InteractingObjectActor:DrawDebug_Sphere(Radius, Angle_Start, Angle_End, Color)
end

function lt_BW_InteractingObject_StateFlowItem:ResetSafePosition()
  UE.UInteractingObjectManager.ResetSafePositionNearPlayer_CPP(_SP.GetWorld(), self.InteractingInstanceID, 200, 50, 50)
end

function lt_BW_InteractingObject_StateFlowItem:GetInteractingObjectTransform()
  if self.InteractingObjectActor == nil then
    _SP.Logger.LogWarn("lt_BW_InteractingObject_StateFlowItem:GetInteractingObjectTransform InteractingObjectActor is nil")
    return
  end
  return self.InteractingObjectActor:GetTransform()
end

function lt_BW_InteractingObject_StateFlowItem:GetCurrentCameraTransform()
  if self.InteractingObjectActor == nil then
    _SP.Logger.LogWarn("lt_BW_InteractingObject_StateFlowItem:GetCurrentCameraTransform InteractingObjectActor is nil")
    return
  end
  local CameraTransform = UE.FTransform()
  local bSuccess = self.InteractingObjectActor:GetCurrentCameraTransform(CameraTransform)
  return bSuccess, CameraTransform
end

function lt_BW_InteractingObject_StateFlowItem:SetFadeIn()
  if self.InteractingObjectActor == nil then
    _SP.Logger.LogWarn("lt_BW_InteractingObject_StateFlowItem:SetFadeIn InteractingObjectActor is nil")
    return
  end
  self.InteractingObjectActor:FadeIn()
end

function lt_BW_InteractingObject_StateFlowItem:SetFadeOut()
  if self.InteractingObjectActor == nil then
    _SP.Logger.LogWarn("lt_BW_InteractingObject_StateFlowItem:SetFadeOut InteractingObjectActor is nil")
    return
  end
  self.InteractingObjectActor:FadeOut()
end

function lt_BW_InteractingObject_StateFlowItem:GetAngleToPlayerFront()
  if self.InteractingObjectActor == nil then
    _SP.Logger.LogWarn("lt_BW_InteractingObject_StateFlowItem:GetInteractingObjectTransform InteractingObjectActor is nil")
    return
  end
  return self.InteractingObjectActor:GetAngleToPlayerFront()
end

function lt_BW_InteractingObject_StateFlowItem:GetAngleToPlayer()
  if self.InteractingObjectActor == nil then
    _SP.Logger.LogWarn("lt_BW_InteractingObject_StateFlowItem:GetInteractingObjectTransform InteractingObjectActor is nil")
    return
  end
  return self.InteractingObjectActor:GetAngleToPlayer()
end

function lt_BW_InteractingObject_StateFlowItem:ActivePhysicsWithoutQuota()
  if self.IsPhysicsActor == false then
    return
  end
  if self.InteractingObjectActor == nil or not self.InteractingObjectActor:IsValid() then
    return
  end
  self.bPhysicsNoQuota = true
  self.IsPhysicsActive = true
  self.InteractingObjectActor:ActivePhysics()
end

function lt_BW_InteractingObject_StateFlowItem:TickPendingPhysicsSettle()
  if self.bPendingPhysicsSettle ~= true then
    return
  end
  if self.InteractingObjectActor == nil or not self.InteractingObjectActor:IsValid() then
    self:CancelPendingPhysicsSettle(PhysicsSettleCancelReason.ActorInvalid)
    return
  end
  self.PhysicsSettleCheckFrame = self.PhysicsSettleCheckFrame + 1
  if self.PhysicsSettleCheckFrame <= 2 then
    return
  end
  if true == self.InteractingObjectActor:IsPhysicsAwake() then
    return
  end
  self.bPendingPhysicsSettle = false
  self:DeActivePhysics()
  if true == self.bPhysicsSettleRestoreActive then
    self:ApplyActiveState(true)
  end
  _SP.Logger.LogWithGFrameNumber("lt_BW_InteractingObject_StateFlowItem:PhysicsSettle settled InstanceID:%s TypeID:%s PassTime:%s", tostring(self.InteractingInstanceID), tostring(self.InteractingObjectTypeID), tostring(UE.USPGlobalTimeSystem.GetSPGameTime() - self.PhysicsSettleStartTime))
end

function lt_BW_InteractingObject_StateFlowItem:CancelPendingPhysicsSettle(Reason)
  if self.bPendingPhysicsSettle ~= true then
    return
  end
  self.bPendingPhysicsSettle = false
  self.PhysicsSettleCheckFrame = 0
  _SP.Logger.LogWithGFrameNumber("lt_BW_InteractingObject_StateFlowItem:PhysicsSettle canceled InstanceID:%s TypeID:%s Reason:%s", tostring(self.InteractingInstanceID), tostring(self.InteractingObjectTypeID), tostring(Reason))
end

function lt_BW_InteractingObject_StateFlowItem:ActivePhysics()
  if self.InteractingObjectActor == nil then
    _SP.Logger.LogWarn("lt_BW_InteractingObject_StateFlowItem:ActivePhysics InteractingObjectActor is nil")
    return
  end
  if self.IsPhysicsActor == false then
    return
  end
  if self.IsPhysicsActive == true then
    return
  end
  local InteractingObjectSubModule = _SP.ModuleManager.CurrentModule:GetSubModule("InteractingObjectSubModule")
  if nil == InteractingObjectSubModule then
    return
  end
  local StateFlowSystem = InteractingObjectSubModule:GetSubModuleSystem("StateFlowSystem")
  if nil == StateFlowSystem then
    return
  end
  if true == StateFlowSystem:TryActivePhysics(self) then
    self.bPhysicsNoQuota = false
    self.IsPhysicsActive = true
    self.InteractingObjectActor:ActivePhysics()
    StateFlowSystem:SetItemEveryFrameTick(self.InteractingInstanceID, true)
  end
end

function lt_BW_InteractingObject_StateFlowItem:DeActivePhysics()
  if self.IsPhysicsActor == false then
    return
  end
  if false == self.IsPhysicsActive then
    return
  end
  if self.InteractingObjectActor == nil or not self.InteractingObjectActor:IsValid() then
    _SP.Logger.LogWithGFrameNumber("lt_BW_InteractingObject_StateFlowItem:DeActivePhysics InteractingObjectActor is nil")
    return
  end
  if self.bPhysicsNoQuota == true then
    self.bPhysicsNoQuota = false
    self.IsPhysicsActive = false
    self.InteractingObjectActor:DeActivePhysics()
    return
  end
  local InteractingObjectSubModule = _SP.ModuleManager.CurrentModule:GetSubModule("InteractingObjectSubModule")
  if nil == InteractingObjectSubModule then
    return
  end
  local StateFlowSystem = InteractingObjectSubModule:GetSubModuleSystem("StateFlowSystem")
  if nil == StateFlowSystem then
    return
  end
  if true == StateFlowSystem:TryDeActivePhysics(self) then
    _SP.Logger.Log("lt_BW_InteractingObject_StateFlowItem:DeActivePhysics %s", tostring(self.InteractingInstanceID))
    self.IsPhysicsActive = false
    self.InteractingObjectActor:DeActivePhysics()
    StateFlowSystem:SetItemEveryFrameTick(self.InteractingInstanceID, false)
  end
end

function lt_BW_InteractingObject_StateFlowItem:CorrectionActivePhysicsState()
  if self.InteractingObjectActor == nil then
    _SP.Logger.LogWarn("lt_BW_InteractingObject_StateFlowItem:ActivePhysics InteractingObjectActor is nil")
    return
  end
  if self.IsPhysicsActor == false then
    return
  end
  local RealPhysicsState = self.InteractingObjectActor:GetActivePhysicsState()
  if self.IsPhysicsActive == true and false == RealPhysicsState then
    _SP.Logger.LogWithGFrameNumber("lt_BW_InteractingObject_StateFlowItem:CorrectionActivePhysicsState %s", tostring(self.InteractingInstanceID))
    self.InteractingObjectActor:ActivePhysics()
  end
end

function lt_BW_InteractingObject_StateFlowItem:SetDisablePlotActorTick()
  if self.IsPlotActor == false then
    return
  end
  if self.InteractingObjectActor == nil or not self.InteractingObjectActor:IsValid() then
    return
  end
  self.InteractingObjectActor:SetDisablePlotActorTick()
end

function lt_BW_InteractingObject_StateFlowItem:SetRevertPlotActorTick()
  if self.IsPlotActor == false then
    return
  end
  if self.InteractingObjectActor == nil or not self.InteractingObjectActor:IsValid() then
    return
  end
  self.InteractingObjectActor:SetRevertPlotActorTick()
end

function lt_BW_InteractingObject_StateFlowItem:SetDisablePhysicsSleep(bDisablePhysicsSleep)
  self.DisablePhysicsSleep = bDisablePhysicsSleep
end

function lt_BW_InteractingObject_StateFlowItem:SetBattleTickSuppressed(bSuppressed)
  if self.InteractingObjectActor == nil or not self.InteractingObjectActor:IsValid() then
    return
  end
  if bSuppressed then
    self.InteractingObjectActor:SetDisableBattleActorTick()
  else
    self.InteractingObjectActor:SetRevertBattleActorTick()
  end
end

function lt_BW_InteractingObject_StateFlowItem:GetInteractingObjectCurrentStateFlow()
  local Result = {}
  Result.CurrentState = self.InteractingState
  Result.NextStateList = {}
  for key, value in pairs(self.CurrentConditionList) do
    local StateFlowInfo = {}
    StateFlowInfo.NextState = key
    StateFlowInfo.Conditions = {}
    for conditionKey, conditionValue in pairs(value) do
      table.insert(StateFlowInfo.Conditions, conditionKey)
    end
    table.insert(Result.NextStateList, StateFlowInfo)
  end
  return Result
end

function lt_BW_InteractingObject_StateFlowItem:IsKinematicsActor()
  if self.IsPhysicsActor == false then
    return false
  end
  if self.InteractingObjectActor == nil then
    return false
  end
  if nil == self.InteractingObjectActor.PhysicsActorParam then
    return false
  end
  local PhysicsActorParam = self.InteractingObjectActor.PhysicsActorParam
  local bUseKinematics = PhysicsActorParam.bUseKinematics
  return bUseKinematics
end

function lt_BW_InteractingObject_StateFlowItem:RefreshInteractingDebug()
end

function lt_BW_InteractingObject_StateFlowItem:GetEnableDebug()
end

function lt_BW_InteractingObject_StateFlowItem:GetTablePairsCount(t)
  local count = 0
  for _ in pairs(t) do
    count = count + 1
  end
  return count
end

return lt_BW_InteractingObject_StateFlowItem
