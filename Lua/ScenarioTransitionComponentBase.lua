local ScenarioTransitionComponentBase = _SP.MakeClass("Module/CommonSubModule/SubModule_Scenario/ModuleSystem/Component/ScenarioComponentBase")
ScenarioTransitionComponentBase.ActionEnum = {
  ActivateOrbitalCamera = 1,
  DeactivateOrbitalCamera = 2,
  ActivateDialogueCamera = 3,
  DeactivateDialogueCamera = 4,
  CheckInteract = 5,
  ParallelOrbitalCamera = 6,
  RequestPlayerBinding = 7,
  RequestPlayerExitBinding = 8
}
ScenarioTransitionComponentBase.ActionModNameList = {
  [ScenarioTransitionComponentBase.ActionEnum.ActivateOrbitalCamera] = {
    LuaFile = "Module/CommonSubModule/SubModule_Scenario/ModuleSystem/Component/ScenarioActionActivateOrbitalCamera"
  },
  [ScenarioTransitionComponentBase.ActionEnum.DeactivateOrbitalCamera] = {
    LuaFile = "Module/CommonSubModule/SubModule_Scenario/ModuleSystem/Component/ScenarioActionDeactivateOrbitalCamera"
  },
  [ScenarioTransitionComponentBase.ActionEnum.ActivateDialogueCamera] = {
    LuaFile = "Module/CommonSubModule/SubModule_Scenario/ModuleSystem/Component/ScenarioActionActivateDialogueCamera"
  },
  [ScenarioTransitionComponentBase.ActionEnum.DeactivateDialogueCamera] = {
    LuaFile = "Module/CommonSubModule/SubModule_Scenario/ModuleSystem/Component/ScenarioActionDeactivateDialogueCamera"
  },
  [ScenarioTransitionComponentBase.ActionEnum.CheckInteract] = {
    LuaFile = "Module/CommonSubModule/SubModule_Scenario/ModuleSystem/Component/ScenarioActionCheckInteract"
  },
  [ScenarioTransitionComponentBase.ActionEnum.ParallelOrbitalCamera] = {
    LuaFile = "Module/CommonSubModule/SubModule_Scenario/ModuleSystem/Component/ScenarioActionParallelOrbitalCamera"
  },
  [ScenarioTransitionComponentBase.ActionEnum.RequestPlayerBinding] = {
    LuaFile = "Module/CommonSubModule/SubModule_Scenario/ModuleSystem/Component/ScenarioActionRequestPlayerBinding"
  },
  [ScenarioTransitionComponentBase.ActionEnum.RequestPlayerExitBinding] = {
    LuaFile = "Module/CommonSubModule/SubModule_Scenario/ModuleSystem/Component/ScenarioActionRequestPlayerExitBinding"
  }
}
ScenarioTransitionComponentBase.ActionStatusEnum = {
  None = 1,
  Processing = 2,
  Finished = 3
}

function ScenarioTransitionComponentBase:OnConstruct(ScenarioModule, ScenarioComponentExecutor)
  ScenarioTransitionComponentBase.Super.OnConstruct(self, ScenarioModule, ScenarioComponentExecutor)
  self:ResetAction()
end

function ScenarioTransitionComponentBase:InitPlayerStatusHandlers()
  self:RegisterPlayerStatusHandler(self.StatusEnum.TransitionIn, self.OnTransitionIn)
  self:RegisterPlayerStatusHandler(self.StatusEnum.TransitionOut, self.OnTransitionOut)
end

function ScenarioTransitionComponentBase:OnTransitionIn()
  self:ResetAction()
  self:ConfigTransitionInActions()
  self:ExecuteAction()
end

function ScenarioTransitionComponentBase:ConfigTransitionInActions()
end

function ScenarioTransitionComponentBase:OnTransitionOut()
  self:ResetAction()
  self:ConfigTransitionOutActions()
  self:ExecuteAction()
end

function ScenarioTransitionComponentBase:ConfigTransitionOutActions()
end

function ScenarioTransitionComponentBase:Tick(DeltaTime)
  self:ProcessAction(DeltaTime)
end

function ScenarioTransitionComponentBase:ProcessAction(DeltaTime)
  if self.ActionStatus == self.ActionStatusEnum.Processing then
    if not self.CurrentAction and self.QueueIndex <= #self.ActionQueue then
      self.CurrentAction = self.ActionQueue[self.QueueIndex]
      self.CurrentAction:Execute()
    end
    if self.CurrentAction then
      self.TransitionElapsedTime = self.TransitionElapsedTime + DeltaTime
      if self.CurrentAction:IsFinished() then
        self.CurrentAction = nil
        self.QueueIndex = self.QueueIndex + 1
        if self.QueueIndex > #self.ActionQueue then
          self.ActionStatus = self.ActionStatusEnum.Finished
        end
      elseif self.CurrentAction:IsNeedTick() then
        self.CurrentAction:Tick(DeltaTime)
      end
    end
  end
end

function ScenarioTransitionComponentBase:AddAction(ActionType, Parameter)
  local ActionConfigData = self.ActionModNameList[ActionType]
  if nil == ActionConfigData then
    _SP.Logger.Log(string.format("ScenarioTransitionComponentBase:CreateAction not found ModName %s", ActionType))
    return
  end
  local Action = _SP.LuaClass_CustomConstruct(require(ActionConfigData.LuaFile), "OnConstruct_Base").New(self, Parameter)
  if Action then
    table.insert(self.ActionQueue, Action)
  else
    _SP.Logger.Log(string.format("ScenarioTransitionComponentBase:ConstructAction fail %s", ModName))
  end
end

function ScenarioTransitionComponentBase:OnClear()
  self:ResetAction()
  ScenarioTransitionComponentBase.Super.OnClear(self)
end

function ScenarioTransitionComponentBase:ResetAction()
  if self.ActionQueue ~= nil then
    for _, Action in ipairs(self.ActionQueue) do
      Action:OnReset()
    end
  end
  self.ActionQueue = {}
  self.CurrentAction = nil
  self.QueueIndex = 1
  self.ActionStatus = self.ActionStatusEnum.None
  self.TransitionElapsedTime = 0
end

function ScenarioTransitionComponentBase:ExecuteAction()
  if 0 == #self.ActionQueue then
    self.ActionStatus = self.ActionStatusEnum.Finished
  elseif self.ActionStatus == self.ActionStatusEnum.None then
    self.ActionStatus = self.ActionStatusEnum.Processing
  end
  self:ProcessAction(0)
end

function ScenarioTransitionComponentBase:IsPlayerStatusProcessComplete()
  if self:HasPlayerStatusHandler() then
    return self.ActionStatus == self.ActionStatusEnum.Finished
  end
  return true
end

function ScenarioTransitionComponentBase:GetPrepareCompletionTime()
  local PrepareCompletionTime = 0
  local PlayerParams = self:GetPlayerParams()
  if nil ~= PlayerParams and nil ~= PlayerParams.PrepareCompletionTime then
    PrepareCompletionTime = PlayerParams.PrepareCompletionTime
  end
  return PrepareCompletionTime
end

function ScenarioTransitionComponentBase:GetUEOriginTransform()
  local OriginTransform = _SP.TypeConversion.NewTransform(self:GetPlayer().ClapperPos, self:GetPlayer().ClapperRot)
  return OriginTransform
end

function ScenarioTransitionComponentBase:GetCameraPivotTransform()
  return self:GetPlayer():GetCameraPivotTransform()
end

function ScenarioTransitionComponentBase:GetCameraPivotRotator()
  return self:GetPlayer():GetCameraPivotRotator()
end

function ScenarioTransitionComponentBase:GetDisablePivotCamera()
  return self:GetPlayer():GetDisablePivotCamera()
end

function ScenarioTransitionComponentBase:GetTransitionInCameraHeight()
  return self:GetPlayer():GetTransitionInCameraHeight()
end

function ScenarioTransitionComponentBase:GetCameraTransitionInCurveID()
  return self:GetPlayer().CameraTransitionInCurveID
end

function ScenarioTransitionComponentBase:GetCameraTransitionOutCurveID()
  return self:GetPlayer().CameraTransitionOutCurveID
end

function ScenarioTransitionComponentBase:HasCameraCurveInNode()
  return self:GetPlayer():HasCameraCurveInNode()
end

function ScenarioTransitionComponentBase:IsValidID(ID)
  return nil ~= ID and 0 ~= ID
end

return ScenarioTransitionComponentBase
