local lt_BW_InteractingCondition_PreInteractive = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_UIAction_Angle"):New()
local SubModuleConfig = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/SMC_BW_InteractingObject")

function lt_BW_InteractingCondition_PreInteractive:OnInitialize(ConditionConfig)
  lt_BW_InteractingCondition_PreInteractive.super.OnInitialize(self, ConditionConfig)
  self.ScenarioID = ConditionConfig.ScenarioID
  self.bOpenSurvey = ConditionConfig.bOpenSurvey
  self.SurveyDistance = ConditionConfig.SurveyDistance
  self.SurveyTime = ConditionConfig.SurveyTime
  self.bFinishOnEnterDistance = ConditionConfig.bFinishOnEnterDistance
  self:InitializeSoftGuidance(ConditionConfig)
  self.bAutoTriggered = false
  self.bIsInSurveyTransition = false
  self.SurveyTransitionStartTime = 0.0
  if self.bOpenSurvey and self.SurveyDistance > 0 then
    self.ParentSubModule:GetSubModuleSystem("StateFlowSystem"):SetSurveyDistance(self.SurveyDistance)
  end
end

function lt_BW_InteractingCondition_PreInteractive:OnUnInitialize()
  self:ClearSoftGuidance()
  local InteractiveSystem = self:GetInteractiveSystem()
  if self.OnPreInteractiveFinishHandle then
    if InteractiveSystem then
      InteractiveSystem.Delegate_OnPreInteractiveFinish:UnRegister(self.OnPreInteractiveFinishHandle)
    end
    self.OnPreInteractiveFinishHandle = nil
  end
  self.bAutoTriggered = false
  lt_BW_InteractingCondition_PreInteractive.super.OnUnInitialize(self)
end

function lt_BW_InteractingCondition_PreInteractive:InitializeSoftGuidance(ConditionConfig)
  self.bUseSoftGuidance = ConditionConfig.bUseSoftGuidance == true
  self.MiddleDistance = ConditionConfig.MiddleDistance or 2000
  self.CloseDistance = ConditionConfig.CloseDistance or 300
  self.SoftGuidanceState = SubModuleConfig.SoftGuidanceState.Hidden
  self.SoftGuidanceAnchorX = nil
  self.SoftGuidanceAnchorY = nil
  self.SoftGuidanceAnchorZ = nil
  if not self.bUseSoftGuidance then
    return
  end
  if self.CloseDistance < 0 or self.CloseDistance >= self.MiddleDistance then
    self.bUseSoftGuidance = false
    _SP.Logger.LogWarn("[IO] Initialize soft guidance | InstanceID:%s ConfigIndex:%s Invalid distances Middle:%s Close:%s; require 0 <= Close < Middle", tostring(self.InteractingInstanceID), tostring(self.ConfigIndex), tostring(self.MiddleDistance), tostring(self.CloseDistance))
    return
  end
  local ConfiguredCount = 0
  for _, Group in pairs(self.OwnerStateFlowItem.CurrentConditionList) do
    local Condition = Group[SubModuleConfig.ConditionType.PreInteractive]
    if Condition and true == Condition.ConditionConfig.bUseSoftGuidance then
      ConfiguredCount = ConfiguredCount + 1
    end
  end
  if ConfiguredCount > 1 then
    self.bUseSoftGuidance = false
    _SP.Logger.LogWarn("[IO] Initialize soft guidance | InstanceID:%s ConfigIndex:%s Multiple configurations in one state:%s; soft guidance disabled for this state", tostring(self.InteractingInstanceID), tostring(self.ConfigIndex), tostring(ConfiguredCount))
  end
end

function lt_BW_InteractingCondition_PreInteractive:OnConditionActive()
  lt_BW_InteractingCondition_PreInteractive.super.OnConditionActive(self)
  self:RefreshSoftGuidance(true)
end

function lt_BW_InteractingCondition_PreInteractive:OnConditionDeActive()
  self:ClearSoftGuidance()
  lt_BW_InteractingCondition_PreInteractive.super.OnConditionDeActive(self)
end

function lt_BW_InteractingCondition_PreInteractive:OnLeaveDistance(bRangeInvalid)
  if self.bIsInDistance == true and self:GetInteractiveSystem() == nil then
    self.bIsInDistance = false
    self.InteractiveHandle = nil
    self.CompensationDistance = 0
    return
  end
  lt_BW_InteractingCondition_PreInteractive.super.OnLeaveDistance(self, bRangeInvalid)
end

function lt_BW_InteractingCondition_PreInteractive:OnConditionFinish()
  self:ClearSoftGuidance()
  lt_BW_InteractingCondition_PreInteractive.super.OnConditionFinish(self)
end

function lt_BW_InteractingCondition_PreInteractive:GetSpatialTickDistance()
  local Distance = lt_BW_InteractingCondition_PreInteractive.super.GetSpatialTickDistance(self)
  if self.bUseSoftGuidance then
    return math.max(Distance or 0, self.MiddleDistance)
  end
  return Distance
end

function lt_BW_InteractingCondition_PreInteractive:IsSpatialTickCondition()
  if self.bUseSoftGuidance then
    return false
  end
  return lt_BW_InteractingCondition_PreInteractive.super.IsSpatialTickCondition(self)
end

function lt_BW_InteractingCondition_PreInteractive:IsLeaveRangeSpatialCondition()
  if self.bUseSoftGuidance then
    return true
  end
  return lt_BW_InteractingCondition_PreInteractive.super.IsLeaveRangeSpatialCondition(self)
end

function lt_BW_InteractingCondition_PreInteractive:GetCurrentSoftGuidanceDistance()
  local GameSystemManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance)
  local RoleManager = GameSystemManager and GameSystemManager:GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  local PlayerCharacter = RoleManager and RoleManager:Ca_GetCurrentCharacter()
  if nil == PlayerCharacter or not PlayerCharacter:IsValid() then
    return -1
  end
  local ActorLocation = self.InteractingActor:K2_GetActorLocation()
  local PlayerLocation = PlayerCharacter:K2_GetActorLocation()
  local X = ActorLocation.X - PlayerLocation.X
  local Y = ActorLocation.Y - PlayerLocation.Y
  local Z = ActorLocation.Z - PlayerLocation.Z
  return math.sqrt(X * X + Y * Y + Z * Z)
end

function lt_BW_InteractingCondition_PreInteractive:GetSoftGuidanceAnchor()
  if self.InteractingActor and self.InteractingActor:IsValid() then
    return self.InteractingActor:GetSoftGuidanceAnchorWorldLocation()
  end
  return UE.FVector(self.SoftGuidanceAnchorX or 0, self.SoftGuidanceAnchorY or 0, self.SoftGuidanceAnchorZ or 0)
end

function lt_BW_InteractingCondition_PreInteractive:RefreshSoftGuidance(bUseCurrentPlayerLocation)
  local GuidanceState = SubModuleConfig.SoftGuidanceState
  if not self.bUseSoftGuidance or self.ConditionState ~= SubModuleConfig.ConditionState.Active or self.InteractingActor == nil or not self.InteractingActor:IsValid() then
    self:ClearSoftGuidance()
    return
  end
  local Distance
  if bUseCurrentPlayerLocation then
    Distance = self:GetCurrentSoftGuidanceDistance()
  else
    Distance = self:GetOwnerDistanceToPlayer()
  end
  if nil == Distance or Distance < 0 or Distance >= self.MiddleDistance then
    self:ClearSoftGuidance()
    return
  end
  local State = Distance >= self.CloseDistance and GuidanceState.Middle or GuidanceState.Close
  self:SetSoftGuidanceState(State, self.InteractingActor:GetSoftGuidanceAnchorWorldLocation())
end

function lt_BW_InteractingCondition_PreInteractive:SetSoftGuidanceState(State, AnchorWorldLocation)
  local bStateChanged = self.SoftGuidanceState ~= State
  if not bStateChanged and State == SubModuleConfig.SoftGuidanceState.Hidden then
    return
  end
  local bAnchorChanged = self.SoftGuidanceAnchorX ~= AnchorWorldLocation.X or self.SoftGuidanceAnchorY ~= AnchorWorldLocation.Y or self.SoftGuidanceAnchorZ ~= AnchorWorldLocation.Z
  self.SoftGuidanceState = State
  self.SoftGuidanceAnchorX = AnchorWorldLocation.X
  self.SoftGuidanceAnchorY = AnchorWorldLocation.Y
  self.SoftGuidanceAnchorZ = AnchorWorldLocation.Z
  if bStateChanged then
    self:NotifySoftGuidanceStateChanged(self.InteractingInstanceID, State, AnchorWorldLocation)
  elseif bAnchorChanged then
    self:NotifySoftGuidanceAnchorChanged(self.InteractingInstanceID, State, AnchorWorldLocation)
  end
end

function lt_BW_InteractingCondition_PreInteractive:ClearSoftGuidance()
  if self.SoftGuidanceState == SubModuleConfig.SoftGuidanceState.Hidden then
    return
  end
  self:SetSoftGuidanceState(SubModuleConfig.SoftGuidanceState.Hidden, self:GetSoftGuidanceAnchor())
end

function lt_BW_InteractingCondition_PreInteractive:NotifySoftGuidanceStateChanged(InteractingInstanceID, State, AnchorWorldLocation)
  local SoftGuidanceSystem = self.ParentSubModule:GetSubModuleSystem("SoftGuidanceSystem")
  if nil == SoftGuidanceSystem then
    _SP.Logger.LogWarn("[IO] Notify soft guidance state changed | SoftGuidanceSystem is nil, InstanceID:%s", tostring(InteractingInstanceID))
    return
  end
  SoftGuidanceSystem:SetSoftGuidance(InteractingInstanceID, State, AnchorWorldLocation)
end

function lt_BW_InteractingCondition_PreInteractive:NotifySoftGuidanceAnchorChanged(InteractingInstanceID, State, AnchorWorldLocation)
  local SoftGuidanceSystem = self.ParentSubModule:GetSubModuleSystem("SoftGuidanceSystem")
  if nil == SoftGuidanceSystem then
    return
  end
  SoftGuidanceSystem:SetSoftGuidance(InteractingInstanceID, State, AnchorWorldLocation)
end

function lt_BW_InteractingCondition_PreInteractive:DrawSoftGuidanceDebug()
end

function lt_BW_InteractingCondition_PreInteractive:CanAutoTrigger()
  if self.bOpenHorseInteraction == true then
    return true
  end
  local InteractiveSystem = self:GetInteractiveSystem()
  if nil == InteractiveSystem then
    return false
  end
  return true == InteractiveSystem.bEnableEnterInteractive
end

function lt_BW_InteractingCondition_PreInteractive:TriggerAutoEnter()
  if self.bAutoTriggered then
    return
  end
  local InteractiveSystem = self:GetInteractiveSystem()
  if nil == InteractiveSystem then
    return
  end
  _SP.Logger.Log("s_InteractingObject_UIActionSystem:RegisterUIAction 2222")
  self.bAutoTriggered = true
  local InteractiveSystem = self:GetInteractiveSystem()
  if nil == InteractiveSystem then
    _SP.Logger.LogError("lt_BW_InteractingCondition_PreInteractive:OnUIActionExecute, Cant Find InteractiveSystem")
    return
  end
  if nil ~= self.OnPreInteractiveFinishHandle then
    _SP.Logger.LogError("lt_BW_InteractingCondition_PreInteractive:TriggerAutoEnter, OnPreInteractiveFinishHandle is not nil")
  else
    self.OnPreInteractiveFinishHandle = InteractiveSystem.Delegate_OnPreInteractiveFinish:Register(self, self.OnPreInteractiveFinish)
  end
  InteractiveSystem:EnterInteractive(self.InteractingInstanceID, self.ScenarioID, true)
end

function lt_BW_InteractingCondition_PreInteractive:OnEnterDistance()
  if self.bFinishOnEnterDistance and self:CanAutoTrigger() then
    self:TriggerAutoEnter()
    return
  end
  if self.bOpenSurvey then
    return
  end
  lt_BW_InteractingCondition_PreInteractive.super.OnEnterDistance(self)
end

function lt_BW_InteractingCondition_PreInteractive:OnSurveyOn(Distance)
  local TransitionType = SubModuleConfig.SurveyTransitionType
  if self.bAutoTriggered then
    return TransitionType.None, 0.0
  end
  if not self.bOpenSurvey or (self.SurveyDistance or 0) <= 0 then
    return TransitionType.None, 0.0
  end
  if Distance > self.SurveyDistance then
    self.bIsInSurveyTransition = false
    self.SurveyTransitionStartTime = 0.0
    return TransitionType.None, 0.0
  end
  if not self:CanAutoTrigger() then
    self.bIsInSurveyTransition = false
    self.SurveyTransitionStartTime = 0.0
    return TransitionType.None, 0.0
  end
  if (self.SurveyTime or 0) <= 0.001 then
    self:TriggerAutoEnter()
    return TransitionType.SurveySuccess, 1.0
  end
  if self.bIsInSurveyTransition == false then
    self.SurveyTransitionStartTime = UE.USPGlobalTimeSystem.GetSPGameTime()
    self.bIsInSurveyTransition = true
    return TransitionType.InSurveyTransition, 0
  else
    local CurrentTime = UE.USPGlobalTimeSystem.GetSPGameTime()
    local Duration = CurrentTime - self.SurveyTransitionStartTime
    if Duration > self.SurveyTime then
      self:TriggerAutoEnter()
      return TransitionType.SurveySuccess, 1.0
    end
    return TransitionType.InSurveyTransition, Duration / self.SurveyTime
  end
end

function lt_BW_InteractingCondition_PreInteractive:OnSurveyOut()
  self.bIsInSurveyTransition = false
  self.SurveyTransitionStartTime = 0.0
end

function lt_BW_InteractingCondition_PreInteractive:OnCoreTick()
  self:RefreshSoftGuidance()
  self:DrawSoftGuidanceDebug()
  lt_BW_InteractingCondition_PreInteractive.super.OnCoreTick(self)
  if self.bAutoTriggered then
    return
  end
  if self.ConditionState ~= SubModuleConfig.ConditionState.Active then
    return
  end
  if not self.bOpenSurvey then
    return
  end
  if self.OwnerStateFlowItem == nil or self.OwnerStateFlowItem.bIsSurveyed ~= true then
    return
  end
  if not self:CanAutoTrigger() then
    return
  end
  self:TriggerAutoEnter()
end

function lt_BW_InteractingCondition_PreInteractive:OnUIActionExecute()
  _SP.Logger.LogFormat("s_CSM_InteractiveSystem:ProcessInteracOnUIActionExecutetive 1")
  local FunctionalNPCModule = _SP.ModuleManager:GetSubModule("FunctionalNPCModule")
  if FunctionalNPCModule then
    FunctionalNPCModule:ReportGlobalEvent_InteractiveNpc(self.InteractingInstanceID)
  end
  local InteractiveSystem = self:GetInteractiveSystem()
  if nil == InteractiveSystem then
    _SP.Logger.LogError("lt_BW_InteractingCondition_PreInteractive:OnUIActionExecute, Cant Find InteractiveSystem")
    return
  end
  self.OnPreInteractiveFinishHandle = InteractiveSystem.Delegate_OnPreInteractiveFinish:Register(self, self.OnPreInteractiveFinish)
  _SP.Logger.LogFormat("s_CSM_InteractiveSystem:ProcessInteracOnUIActionExecutetive 2")
  InteractiveSystem:EnterInteractive(self.InteractingInstanceID, self.ScenarioID)
end

function lt_BW_InteractingCondition_PreInteractive:OnPreInteractiveFinish(Result)
  local InteractiveSystem = self:GetInteractiveSystem()
  if nil == InteractiveSystem then
    _SP.Logger.LogError("lt_BW_InteractingCondition_PreInteractive:OnPreInteractiveFinish, Cant Find InteractiveSystem")
    return
  end
  if self.OnPreInteractiveFinishHandle then
    InteractiveSystem.Delegate_OnPreInteractiveFinish:UnRegister(self.OnPreInteractiveFinishHandle)
    self.OnPreInteractiveFinishHandle = nil
  end
  if Result then
    self.bAutoTriggered = false
    self:OnLeaveDistance()
    self:OnConditionFinish()
  end
end

return lt_BW_InteractingCondition_PreInteractive
