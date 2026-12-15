local SM_BW_InteractingObject = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_BW_InteractingObject.SubModuleConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_InteractingObject/SMC_BW_InteractingObject"):New()
SM_BW_InteractingObject.SystemListConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_InteractingObject/SL_BW_InteractingObject"):New()
local SubModuleConfig = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/SMC_BW_InteractingObject")

function SM_BW_InteractingObject:OnInitialize(MainModuleConfig)
  self:InitConditionClass()
end

function SM_BW_InteractingObject:InitConditionClass()
  self.ConditionClass = {}
  for key, path in pairs(SubModuleConfig.ConditionPath) do
    self.ConditionClass[key] = require(path)
  end
end

function SM_BW_InteractingObject:SetEnableDebug(bEnable)
end

function SM_BW_InteractingObject:NeedAutoTickSystem()
  return true
end

function SM_BW_InteractingObject:TriggerInteractiveDamage(DamageInfo)
  local DamageSystem = self:GetSubModuleSystem("DamageSystem")
  if nil ~= DamageSystem then
    return DamageSystem:ProcessInteractiveDamage(DamageInfo)
  end
  _SP.Logger.LogWarn("SM_BW_InteractingObject:TriggerInteractiveDamage DamageSystem is nil")
  return false
end

function SM_BW_InteractingObject:OnUnInitialize(MainModuleConfig)
end

function SM_BW_InteractingObject:StartLoadInteractingObject(InteractingObjectID)
end

function SM_BW_InteractingObject:GetInteractingObjectActor(InteractingObjectID)
  return self.SubSystems.StateFlowSystem:GetInteractingObjectActor(InteractingObjectID)
end

function SM_BW_InteractingObject:GetInteractingObjectTemplateID(InteractingObjectInstanceID)
  local ObjectLoaderSystem = self:GetSubModuleSystem("ObjectLoaderSystem")
  local ObjectHandle = ObjectLoaderSystem and ObjectLoaderSystem:GetTargetObjectHandle(InteractingObjectInstanceID)
  return ObjectHandle and ObjectHandle.InteractingObjectTemplateID
end

function SM_BW_InteractingObject:OnInteractingObjectFocusIn(InteractingObjectID)
  self.SubSystems.StateFlowSystem:OnInteractingObjectFocusIn(InteractingObjectID)
end

function SM_BW_InteractingObject:CallInteractingConditionFunction(InteractingObjectInstanceID, ConditionType, FunctionName, ...)
  local StateFlowSystem = self:GetSubModuleSystem("StateFlowSystem")
  if nil ~= StateFlowSystem then
    StateFlowSystem:CallInteractingStateConditionFunction(InteractingObjectInstanceID, ConditionType, FunctionName, ...)
  else
    _SP.Logger.LogWarn("SM_BW_InteractingObject:CallInteractingConditionFunction StateFlowSystem is nil")
  end
end

function SM_BW_InteractingObject:CheckInteractingObjectContainsCondition(InteractingObjectInstanceID, ConditionType)
  local StateFlowSystem = self:GetSubModuleSystem("StateFlowSystem")
  if nil ~= StateFlowSystem then
    return StateFlowSystem:CheckInteractingObjectContainsCondition(InteractingObjectInstanceID, ConditionType)
  else
    _SP.Logger.LogWarn("SM_BW_InteractingObject:CallInteractingConditionFunction StateFlowSystem is nil")
  end
end

function SM_BW_InteractingObject:GetInteractingObjectConditionProperty(InteractingObjectInstanceID, ConditionType, PropertyName)
  local StateFlowSystem = self:GetSubModuleSystem("StateFlowSystem")
  if nil ~= StateFlowSystem then
    return StateFlowSystem:GetInteractingObjectConditionProperty(InteractingObjectInstanceID, ConditionType, PropertyName)
  else
    _SP.Logger.LogWarn("SM_BW_InteractingObject:CallInteractingConditionFunction StateFlowSystem is nil")
  end
end

function SM_BW_InteractingObject:GetInteractingObjectHeavyType(InteractingObjectInstanceID)
  local ObjectLoaderSystem = self:GetSubModuleSystem("ObjectLoaderSystem")
  if nil ~= ObjectLoaderSystem then
    if nil ~= ObjectLoaderSystem:GetInteractingObjectHeavyType(InteractingObjectInstanceID) then
      return ObjectLoaderSystem:GetInteractingObjectHeavyType(InteractingObjectInstanceID)
    else
      local StateFlowSystem = self:GetSubModuleSystem("StateFlowSystem")
      if nil ~= StateFlowSystem then
        local bIsHeavy = StateFlowSystem.InterActingObjectStateMap[InteractingObjectInstanceID].InteractingObjectActor.bIsHeavy
        if true == bIsHeavy then
          return 2
        else
          return 1
        end
      end
    end
  else
    _SP.Logger.LogWarn("SM_BW_InteractingObject:CallInteractingConditionFunction StateFlowSystem is nil")
  end
end

function SM_BW_InteractingObject:GetInteractingObjectProperty(InteractingObjectInstanceID, PropertyName)
  local StateFlowSystem = self:GetSubModuleSystem("ObjectLoaderSystem")
  if nil ~= StateFlowSystem then
    return StateFlowSystem:GetInteractingObjectProperty(InteractingObjectInstanceID, PropertyName)
  else
    _SP.Logger.LogWarn("SM_BW_InteractingObject:CallInteractingConditionFunction StateFlowSystem is nil")
  end
end

function SM_BW_InteractingObject:OnInteractingObjectFocusOut(InteractingObjectID)
  self.SubSystems.StateFlowSystem:OnInteractingObjectFocusOut(InteractingObjectID)
end

function SM_BW_InteractingObject:InteractingObjectSurveyIn()
  local InteractingObjectInstanceID, SurveyProgress = self.SubSystems.StateFlowSystem:InteractingObjectSurveyIn()
  return InteractingObjectInstanceID, SurveyProgress
end

function SM_BW_InteractingObject:InteractingObjectSurveyOut()
  self.SubSystems.StateFlowSystem:InteractingObjectSurveyOut()
end

function SM_BW_InteractingObject:InteractingObjectAbsorbedIn(AbsorbRadius, AbsorbDistance, AbsorbConeApexOffset, AbsorbConeLeftOffset)
  self.SubSystems.StateFlowSystem:InteractingObjectAbsorbedIn(AbsorbRadius, AbsorbDistance, AbsorbConeApexOffset, AbsorbConeLeftOffset)
end

function SM_BW_InteractingObject:InteractingObjectAbsorbedOut()
  self.SubSystems.StateFlowSystem:InteractingObjectAbsorbedOut()
end

function SM_BW_InteractingObject:InteractingObjectLanternLightIn()
  self.SubSystems.StateFlowSystem:InteractingObjectLanternLightIn()
end

function SM_BW_InteractingObject:InteractingObjectLanternLightOut()
  self.SubSystems.StateFlowSystem:InteractingObjectLanternLightOut()
end

function SM_BW_InteractingObject:InteractingObjectActionIn(DeviceType, AccDelta)
  return self.SubSystems.StateFlowSystem:InteractingObjectActionIn(DeviceType, AccDelta)
end

function SM_BW_InteractingObject:InteractingObjectActionOut()
  return self.SubSystems.StateFlowSystem:InteractingObjectActionOut()
end

function SM_BW_InteractingObject:InteractingObjectActionThrowOut()
  return self.SubSystems.StateFlowSystem:InteractingObjectActionThrowOut()
end

function SM_BW_InteractingObject:CreateInteractingObject(InteractingObjectID, TargetTransform)
  return self.SubSystems.ObjectLoaderSystem:CreateInteractingObject(InteractingObjectID, TargetTransform)
end

function SM_BW_InteractingObject:StartLoadTargetInteractingObject(InteractingObjectID, ModuleName)
  return self.SubSystems.ObjectLoaderSystem:LoadInteractingObject(InteractingObjectID, ModuleName)
end

function SM_BW_InteractingObject:ResetInteractingObject(InteractingObjectInstanceID, TransformUE, bWaitVFX, ResetReason)
  local ObjectLoaderSystem = self:GetSubModuleSystem("ObjectLoaderSystem")
  if nil == ObjectLoaderSystem then
    _SP.Logger.LogWarn("SM_BW_InteractingObject:ResetInteractingObject ObjectLoaderSystem is nil")
    return false
  end
  local ObjectHandle = ObjectLoaderSystem:GetTargetObjectHandle(InteractingObjectInstanceID)
  if nil == ObjectHandle then
    _SP.Logger.LogWarn("SM_BW_InteractingObject:ResetInteractingObject ObjectHandle is nil, InstanceID : %s", tostring(InteractingObjectInstanceID))
    return false
  end
  return ObjectHandle:ResetInteractingObject(TransformUE, bWaitVFX, ResetReason)
end

function SM_BW_InteractingObject:SetInteractingObjectParamValue(InteractingInstanceID, InValue)
  local StateFlowSystem = self:GetSubModuleSystem("StateFlowSystem")
  if nil ~= StateFlowSystem then
    return StateFlowSystem:SetInteractingObjectParamValue(InteractingInstanceID, InValue)
  else
    _SP.Logger.LogWarn("SM_BW_InteractingObject:SetInteractingObjectParamValue StateFlowSystem is nil")
  end
end

function SM_BW_InteractingObject:GetInteractingObjectTransform(InteractingObjectID)
  local StateFlowSystem = self:GetSubModuleSystem("StateFlowSystem")
  if nil ~= StateFlowSystem then
    return StateFlowSystem:GetInteractingObjectTransform(InteractingObjectID)
  else
    _SP.Logger.LogWarn("SM_BW_InteractingObject:SetInteractingObjectParamValue StateFlowSystem is nil")
  end
end

function SM_BW_InteractingObject:GetCurrentCameraTransform(InteractingInstanceObjectID)
  local StateFlowSystem = self:GetSubModuleSystem("StateFlowSystem")
  if nil ~= StateFlowSystem then
    return StateFlowSystem:GetCurrentCameraTransform(InteractingInstanceObjectID)
  else
    _SP.Logger.LogWarn("SM_BW_InteractingObject:GetCurrentCameraTransform StateFlowSystem is nil")
  end
end

function SM_BW_InteractingObject:GetInteractingObjectAngleToPlayerFront(InteractingObjectID)
  local StateFlowSystem = self:GetSubModuleSystem("StateFlowSystem")
  if nil ~= StateFlowSystem then
    return StateFlowSystem:GetInteractingObjectAngleToPlayerFront(InteractingObjectID)
  else
    _SP.Logger.LogWarn("SM_BW_InteractingObject:SetInteractingObjectParamValue StateFlowSystem is nil")
  end
end

function SM_BW_InteractingObject:GetInteractingObjectAngleToPlayer(InteractingObjectID)
  local StateFlowSystem = self:GetSubModuleSystem("StateFlowSystem")
  if nil ~= StateFlowSystem then
    return StateFlowSystem:GetInteractingObjectAngleToPlayer(InteractingObjectID)
  else
    _SP.Logger.LogWarn("SM_BW_InteractingObject:SetInteractingObjectParamValue StateFlowSystem is nil")
  end
end

function SM_BW_InteractingObject:SetNeedTickDistanceToPlayer(InteractingObjectID, bNeedTickDistanceToPlayer)
  local StateFlowSystem = self:GetSubModuleSystem("StateFlowSystem")
  if nil ~= StateFlowSystem then
    return StateFlowSystem:SetNeedTickDistanceToPlayer(InteractingObjectID, bNeedTickDistanceToPlayer)
  else
    _SP.Logger.LogWarn("SM_BW_InteractingObject:SetNeedTickDistanceToPlayer StateFlowSystem is nil")
  end
end

function SM_BW_InteractingObject:SetInteractingObjectState(InteractingObjectHandle, TargetState)
  if nil ~= InteractingObjectHandle then
    return InteractingObjectHandle:SetInteractingObjectState(TargetState)
  else
    _SP.Logger.LogWarn("SM_BW_InteractingObject:SetInteractingObjectState InteractingObjectHandle is nil, TargetState : %s", tostring(TargetState))
  end
end

function SM_BW_InteractingObject:GetInteractingObjectHeight(InteractingObjectID)
  local StateFlowSystem = self:GetSubModuleSystem("StateFlowSystem")
  if nil ~= StateFlowSystem then
    return StateFlowSystem:GetInteractingObjectHeight(InteractingObjectID)
  else
    _SP.Logger.LogWarn("SM_BW_InteractingObject:GetInteractingObjectHeight StateFlowSystem is nil")
  end
end

function SM_BW_InteractingObject:ActiveModule(MoudleName)
  local StateFlowSystem = self:GetSubModuleSystem("StateFlowSystem")
  if nil ~= StateFlowSystem then
    StateFlowSystem.DeActiveModule[MoudleName] = nil
  end
end

function SM_BW_InteractingObject:DeActiveModule(MoudleName)
  local StateFlowSystem = self:GetSubModuleSystem("StateFlowSystem")
  if nil ~= StateFlowSystem then
    StateFlowSystem.DeActiveModule[MoudleName] = true
  end
end

function SM_BW_InteractingObject:SetDisablePlotActorTickByModule(ModuleName)
  local StateFlowSystem = self:GetSubModuleSystem("StateFlowSystem")
  if nil ~= StateFlowSystem then
    StateFlowSystem:SetDisablePlotActorTickByModule(ModuleName)
  end
end

function SM_BW_InteractingObject:SetRevertPlotActorTickByModule(ModuleName)
  local StateFlowSystem = self:GetSubModuleSystem("StateFlowSystem")
  if nil ~= StateFlowSystem then
    StateFlowSystem:SetRevertPlotActorTickByModule(ModuleName)
  end
end

function SM_BW_InteractingObject:GetInteractingObjectStateFlow(InteractingInstanceID)
  local StateFlowSystem = self:GetSubModuleSystem("StateFlowSystem")
  if nil ~= StateFlowSystem then
    return StateFlowSystem:GetInteractingObjectCurrentStateFlow(InteractingInstanceID)
  end
  return {}
end

function SM_BW_InteractingObject:GetInteractingActorTypeIDByEntityID(entityID)
  if nil == entityID then
    return nil
  end
  local ObjectLoaderSystem = self:GetSubModuleSystem("ObjectLoaderSystem")
  if nil == ObjectLoaderSystem then
    return nil
  end
  local InteractingData = ObjectLoaderSystem:GetInteractingObjectConfig(entityID)
  if InteractingData then
    return InteractingData.InteractingActorTypeID
  end
  return nil
end

function SM_BW_InteractingObject:ShowAllInteractingDebug(InShowDebug)
end

function SM_BW_InteractingObject:CloseAsyncTraceDuringHolding(InShowDebug)
end

function SM_BW_InteractingObject:ShowInteractingDebugByTypeID(TypeID)
end

function SM_BW_InteractingObject:ShowInteractingDebugByConditionType(ConditionType)
end

function SM_BW_InteractingObject:ReplaceAllInteractingActor(bReplace)
end

function SM_BW_InteractingObject:IsInteractingPlotActor(InteractingObjectInstanceID)
  local Actor = self:GetInteractingObjectActor(InteractingObjectInstanceID)
  if nil == Actor then
    return false
  end
  return Actor:IsA(UE.AInteractingPlotActor.StaticClass())
end

function SM_BW_InteractingObject:GetInteractingObjectPlotActorInstanceID(InteractingObjectInstanceID)
  local Actor = self:GetInteractingObjectActor(InteractingObjectInstanceID)
  if nil == Actor then
    return nil
  end
  if not Actor:IsA(UE.AInteractingPlotActor.StaticClass()) then
    return nil
  end
  return Actor.PlotActorInstanceID
end

function SM_BW_InteractingObject:PlotFadeIn(InteractingObjectInstanceID)
  local Actor = self:GetInteractingObjectActor(InteractingObjectInstanceID)
  if nil == Actor then
    _SP.Logger.LogWarn("SM_BW_InteractingObject:PlotFadeIn Actor is nil")
    return
  end
  if Actor:IsA(UE.AInteractingPlotActor.StaticClass()) then
    Actor:FadeIn()
  end
end

function SM_BW_InteractingObject:PlotFadeOut(InteractingObjectInstanceID)
  local Actor = self:GetInteractingObjectActor(InteractingObjectInstanceID)
  if nil == Actor then
    _SP.Logger.LogWarn("SM_BW_InteractingObject:PlotFadeOut Actor is nil")
    return
  end
  if Actor:IsA(UE.AInteractingPlotActor.StaticClass()) then
    Actor:FadeOut()
  end
end

function SM_BW_InteractingObject:GetObserveInfo(InteractingObjectInstanceID)
  local Actor = self:GetInteractingObjectActor(InteractingObjectInstanceID)
  if nil == Actor then
    _SP.Logger.LogWarn("SM_BW_InteractingObject:GetObserveInfo Actor is nil")
    return nil
  end
  if Actor:IsA(UE.AInteractingPlotActor.StaticClass()) then
    return Actor:GetObserveInfo()
  end
  return nil
end

function SM_BW_InteractingObject:RunAway(InteractingObjectInstanceID, RefTargetPoint, Duration)
  local Actor = self:GetInteractingObjectActor(InteractingObjectInstanceID)
  if nil == Actor then
    _SP.Logger.LogWarn("SM_BW_InteractingObject:RunAway Actor is nil")
    return
  end
  Actor:RunAway(RefTargetPoint, Duration)
end

function SM_BW_InteractingObject:SetPlotActorTransform(InteractingObjectInstanceID, Transform)
  local Actor = self:GetInteractingObjectActor(InteractingObjectInstanceID)
  if nil == Actor then
    _SP.Logger.LogWarn("SM_BW_InteractingObject:SetPlotActorTransform Actor is nil")
    return false
  end
  if Actor:IsA(UE.AInteractingPlotActor.StaticClass()) then
    return Actor:SetPlotActorTransform(Transform)
  end
end

function SM_BW_InteractingObject:SetObserveInfoOverride(InteractingObjectInstanceID, SubRegionID, AvatarGroupID)
  local Actor = self:GetInteractingObjectActor(InteractingObjectInstanceID)
  if nil == Actor then
    _SP.Logger.LogWarn("SM_BW_InteractingObject:SetObserveInfoOverride Actor is nil")
    return false
  end
  if Actor:IsA(UE.AInteractingPlotActor.StaticClass()) then
    return Actor:SetObserveInfoOverride(SubRegionID, AvatarGroupID)
  end
end

function SM_BW_InteractingObject:ActivateInteractingObjectDialogueCamera(InteractingObjectInstanceID, ObjectHeight, MaxHeight, MinHeight, CameraLocation, ScenarioDitherRadius, MaxYaw, UpperPitch, LowerPitch)
  local Actor = self:GetInteractingObjectActor(InteractingObjectInstanceID)
  if nil == Actor then
    _SP.Logger.LogWarn("SM_BW_InteractingObject:ActivateInteractingObjectDialogueCamera Actor is nil")
    return
  end
  Actor:ActivateDialogueCamera(ObjectHeight, MaxHeight, MinHeight, CameraLocation, ScenarioDitherRadius, MaxYaw, UpperPitch, LowerPitch)
end

function SM_BW_InteractingObject:DeactivateInteractingObjectDialogueCamera(InteractingObjectInstanceID, ScenarioDitherRadius)
  local Actor = self:GetInteractingObjectActor(InteractingObjectInstanceID)
  if nil == Actor then
    _SP.Logger.LogWarn("SM_BW_InteractingObject:DeactivateInteractingObjectDialogueCamera Actor is nil")
    return
  end
  Actor:DectivateDialogueCamera(ScenarioDitherRadius)
end

function SM_BW_InteractingObject:GetPlayerInteractiveSafePoint(InteractingObjectInstanceID, Radius, GridSize, CheckRadius)
  local Manager = UE.UInteractingObjectManager.Get(_SP.GetWorld())
  if nil == Manager then
    _SP.Logger.LogWarn("SM_BW_InteractingObject:GetPlayerInteractiveSafePoint Manager is nil")
    return nil
  end
  return Manager:GetPlayerInteractiveSafePoint(InteractingObjectInstanceID, Radius, GridSize, CheckRadius)
end

function SM_BW_InteractingObject:SetRainyWetness(InteractingObjectInstanceID, bWet)
  local Actor = self:GetInteractingObjectActor(InteractingObjectInstanceID)
  if nil == Actor then
    _SP.Logger.LogWarn("SM_BW_InteractingObject:SetRainyWetness Actor is nil")
    return
  end
  Actor:SetRainyWetness(bWet)
end

function SM_BW_InteractingObject:GetInteractingObjectAngleFromActorFrontToPlayer(InteractingObjectInstanceID)
  local Actor = self:GetInteractingObjectActor(InteractingObjectInstanceID)
  if nil == Actor then
    _SP.Logger.LogWarn("SM_BW_InteractingObject:GetInteractingObjectAngleFromActorFrontToPlayer Actor is nil")
    return 0
  end
  return Actor:GetAngleFromActorFrontToPlayer()
end

function SM_BW_InteractingObject:GetInteractingObjectAngleFromPlayerFrontToActor(InteractingObjectInstanceID)
  local Actor = self:GetInteractingObjectActor(InteractingObjectInstanceID)
  if nil == Actor then
    _SP.Logger.LogWarn("SM_BW_InteractingObject:GetInteractingObjectAngleFromPlayerFrontToActor Actor is nil")
    return 0
  end
  return Actor:GetAngleFromPlayerFrontToActor()
end

function SM_BW_InteractingObject:DoInteractingObjectAnimActionByString(InteractingObjectInstanceID, ActionName, PlayParam, bResetBodyState)
  local Actor = self:GetInteractingObjectActor(InteractingObjectInstanceID)
  if nil == Actor then
    _SP.Logger.LogWarn("SM_BW_InteractingObject:DoInteractingObjectAnimActionByString Actor is nil")
    return
  end
  Actor:DoAnimActionByString(ActionName, PlayParam or UE.FPlotAnimPlayBasicParam(), bResetBodyState)
end

function SM_BW_InteractingObject:GetInteractingObjectActorRotation(InteractingObjectInstanceID)
  local Actor = self:GetInteractingObjectActor(InteractingObjectInstanceID)
  if nil == Actor then
    _SP.Logger.LogWarn("SM_BW_InteractingObject:GetInteractingObjectActorRotation Actor is nil")
    return nil
  end
  return Actor:K2_GetActorRotation()
end

function SM_BW_InteractingObject:SetInteractingObjectActorRotation(InteractingObjectInstanceID, Rotator, bTeleport)
  local Actor = self:GetInteractingObjectActor(InteractingObjectInstanceID)
  if nil == Actor then
    _SP.Logger.LogWarn("SM_BW_InteractingObject:SetInteractingObjectActorRotation Actor is nil")
    return
  end
  Actor:K2_SetActorRotation(Rotator, bTeleport)
end

function SM_BW_InteractingObject:GetInteractingObjectActorLocation(InteractingObjectInstanceID)
  local Actor = self:GetInteractingObjectActor(InteractingObjectInstanceID)
  if nil == Actor then
    _SP.Logger.LogWarn("SM_BW_InteractingObject:GetInteractingObjectActorLocation Actor is nil")
    return nil
  end
  return Actor:K2_GetActorLocation()
end

function SM_BW_InteractingObject:RegisterAlwaysTick(InteractingObjectInstanceID)
  local StateFlowSystem = self:GetSubModuleSystem("StateFlowSystem")
  if nil ~= StateFlowSystem then
    StateFlowSystem:RegisterAlwaysTick(InteractingObjectInstanceID)
  else
    _SP.Logger.LogWarn("SM_BW_InteractingObject:RegisterAlwaysTick StateFlowSystem is nil")
  end
end

function SM_BW_InteractingObject:UnregisterAlwaysTick(InteractingObjectInstanceID)
  local StateFlowSystem = self:GetSubModuleSystem("StateFlowSystem")
  if nil ~= StateFlowSystem then
    StateFlowSystem:UnregisterAlwaysTick(InteractingObjectInstanceID)
  else
    _SP.Logger.LogWarn("SM_BW_InteractingObject:UnregisterAlwaysTick StateFlowSystem is nil")
  end
end

function SM_BW_InteractingObject:SetAlwaysTickInBattle(InteractingObjectInstanceID, bEnable)
  local StateFlowSystem = self:GetSubModuleSystem("StateFlowSystem")
  if nil ~= StateFlowSystem then
    StateFlowSystem:SetAlwaysTickInBattle(InteractingObjectInstanceID, bEnable)
  else
    _SP.Logger.LogWarn("SM_BW_InteractingObject:SetAlwaysTickInBattle StateFlowSystem is nil")
  end
end

function SM_BW_InteractingObject:RegisterSoftGuidanceStateChange(luaobject, callback, ...)
  local SofGuidanceSystem = self:GetSubModuleSystem("SoftGuidanceSystem")
  if nil ~= SofGuidanceSystem then
    return SofGuidanceSystem:RegisterSoftGuidanceStateChange(luaobject, callback, ...)
  end
  return nil
end

function SM_BW_InteractingObject:UnRegisterSoftGuidanceStateChange(BindID)
  local SofGuidanceSystem = self:GetSubModuleSystem("SoftGuidanceSystem")
  if nil ~= SofGuidanceSystem then
    SofGuidanceSystem:UnRegisterSoftGuidanceStateChange(BindID)
  end
end

function SM_BW_InteractingObject:GetSoftGuidanceState(InteractingInstanceID)
  local SofGuidanceSystem = self:GetSubModuleSystem("SoftGuidanceSystem")
  if nil ~= SofGuidanceSystem then
    return SofGuidanceSystem:GetSoftGuidanceState(InteractingInstanceID)
  end
  return self.SubModuleConfig.SoftGuidanceState.Hidden
end

return SM_BW_InteractingObject
