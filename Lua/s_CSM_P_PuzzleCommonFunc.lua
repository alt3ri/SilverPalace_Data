local s_CSM_P_PuzzleCommonFunc = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_P_PuzzleCommonFunc:OnConstruct()
end

function s_CSM_P_PuzzleCommonFunc:OnInitialize()
  local ScenarioSubModule = self.ParentSubModule.MainModule:GetSubModule("ScenarioModule")
  if ScenarioSubModule then
    self.ScenarioSystem = ScenarioSubModule:GetSubModuleSystem("ScenarioSys")
  end
  if self.ScenarioSystem == nil then
    _SP.Logger.LogError("s_CSM_P_PuzzleCommonFunc:OnInitialize, ScenarioSystem is nil!")
  end
end

function s_CSM_P_PuzzleCommonFunc:OnUnInitialize()
  self.ScenarioSystem = nil
end

function s_CSM_P_PuzzleCommonFunc:Start(PuzzleInst)
  if nil ~= PuzzleInst then
    if nil ~= PuzzleInst.JsonData then
      self:PrepareCommonFunc(PuzzleInst.JsonData.commonEvents)
    end
  else
    _SP.Logger.LogWarn("s_CSM_P_PuzzleCommonFunc:Start, PuzzleInstance is nil!")
  end
end

function s_CSM_P_PuzzleCommonFunc:End(PuzzleInst)
  if nil ~= PuzzleInst and nil ~= PuzzleInst.JsonData then
    self:ClearCommonFunc(PuzzleInst.JsonData.commonEvents)
  end
end

function s_CSM_P_PuzzleCommonFunc:PrepareCommonFunc(CommonEvents)
  if self.ScenarioSystem == nil then
    return
  end
  for _, EventData in pairs(CommonEvents) do
    if EventData.type == UE.ESPPuzzleCommonFuncType.PlayScenario then
      local ScenarioID = tonumber(EventData.parameter or 0)
      if 0 ~= ScenarioID then
        local PlayerParams = self.ScenarioSystem.GetPlayerParams()
        PlayerParams.ScenarioInstanceID = ScenarioID
        self.ScenarioSystem:PrepareAssets(PlayerParams)
      end
    end
  end
end

function s_CSM_P_PuzzleCommonFunc:ClearCommonFunc(CommonEvents)
  if self.ScenarioSystem == nil then
    return
  end
  for _, EventData in pairs(CommonEvents) do
    if EventData.type == UE.ESPPuzzleCommonFuncType.PlayScenario then
      local ScenarioID = tonumber(EventData.parameter or 0)
      if 0 ~= ScenarioID then
        self.ScenarioSystem:TryUnloadAssets(ScenarioID)
      end
    end
  end
end

function s_CSM_P_PuzzleCommonFunc:ExecuteCommonFunc(PuzzleInst, Data)
  if UE.ESPPuzzleCommonFuncType.SetCamera == Data.type then
    self:SetCameraMode(PuzzleInst, Data.parameter)
  elseif UE.ESPPuzzleCommonFuncType.PlayScenario == Data.type then
    self:PlayScenario(PuzzleInst, Data.parameter)
  end
end

function s_CSM_P_PuzzleCommonFunc:ExecuteFunc(Name, Payload)
  local Function = self[Name]
  if Function and type(Function) == "function" then
    pcall(Function, self, Payload)
  end
end

function s_CSM_P_PuzzleCommonFunc:GetTransformFromParameter(PuzzleInst, Parameter)
  local TransformString = _SP.SPUtil.split(Parameter, "|")
  if nil == TransformString[1] or nil == TransformString[2] or nil == TransformString[3] then
    _SP.Logger.LogError(string.format("s_CSM_P_PuzzleCommonFunc:GetTransformFromParameter, Parameter=%s invalid!", Parameter))
    return nil
  end
  local PositionString = _SP.SPUtil.split(TransformString[1], ",")
  local RotationString = _SP.SPUtil.split(TransformString[2], ",")
  local ScaleString = _SP.SPUtil.split(TransformString[3], ",")
  if 3 ~= #PositionString or 3 ~= #RotationString or 3 ~= #ScaleString then
    _SP.Logger.LogError(string.format("s_CSM_P_PuzzleCommonFunc:GetTransformFromParameter, Parameter=%s invalid!", Parameter))
    return nil
  end
  local Position = _SP.BaseType.FVector:new(tonumber(PositionString[1]), tonumber(PositionString[2]), tonumber(PositionString[3]))
  local Rotation = _SP.BaseType.FRotator:new(tonumber(RotationString[1]), tonumber(RotationString[2]), tonumber(RotationString[3]))
  local RelativeTransform = _SP.TypeConversion.NewTransform(Position, Rotation)
  local InstanceWorldTransform = _SP.TypeConversion.NewTransformX(PuzzleInst.PuzzleInstanceLocationUE, PuzzleInst.PuzzleInstanceRotationUE)
  return UE.UKismetMathLibrary.ComposeTransforms(RelativeTransform, InstanceWorldTransform)
end

function s_CSM_P_PuzzleCommonFunc:GetVector2DFromParameter(Parameter)
  local ParameterList = _SP.SPUtil.split(Parameter, " ")
  if nil == ParameterList[1] or nil == ParameterList[2] then
    _SP.Logger.LogError(string.format("s_CSM_P_PuzzleCommonFunc:GetFVector2DFromParameter, Parameter=%s invalid!", Parameter))
    return nil
  end
  local X = tonumber(string.sub(ParameterList[1], 3))
  local Y = tonumber(string.sub(ParameterList[2], 3))
  return UE.FVector2D(X, Y)
end

function s_CSM_P_PuzzleCommonFunc:SetCameraMode(PuzzleInst, Parameter)
  local ParameterList = _SP.SPUtil.split(Parameter, "#")
  if nil == ParameterList[1] then
    _SP.Logger.LogError(string.format("s_CSM_P_PuzzleCommonFunc:SetCameraMode, Parameter=%s invalid!", Parameter))
    return
  end
  local CameraModeType = tonumber(ParameterList[1])
  if CameraModeType == UE.ESPPuzzleCameraMode.ExitPlane then
    _SP.CameraSystem:DeactiveGameplayCameraMode()
  elseif CameraModeType == UE.ESPPuzzleCameraMode.ExitOrbit then
    _SP.CameraSystem:DeactivateControllableOrbCamera()
  elseif CameraModeType == UE.ESPPuzzleCameraMode.EnterOrbit then
    if 2 ~= #ParameterList then
      _SP.Logger.LogError(string.format("s_CSM_P_PuzzleCommonFunc:SetCameraMode EnterOrbit, Parameter=%s invalid!", Parameter))
      return
    end
    _SP.CameraSystem:ActivateControllableOrbCamera(tonumber(ParameterList[2]))
  elseif CameraModeType == UE.ESPPuzzleCameraMode.EnterPlane then
    if 7 ~= #ParameterList then
      _SP.Logger.LogError(string.format("s_CSM_P_PuzzleCommonFunc:SetCameraMode EnterPlane, Parameter=%s invalid!", Parameter))
      return
    end
    local StartTransform = self:GetTransformFromParameter(PuzzleInst, ParameterList[2])
    local EndTransform = self:GetTransformFromParameter(PuzzleInst, ParameterList[3])
    local StartFOV = tonumber(ParameterList[4])
    local EndFOV = tonumber(ParameterList[5])
    local LerpTime = tonumber(ParameterList[6])
    local Constraint = self:GetVector2DFromParameter(ParameterList[7])
    _SP.CameraSystem:ActiveGameplayCameraMode(StartTransform, StartFOV, EndTransform, EndFOV, LerpTime, Constraint)
  end
end

function s_CSM_P_PuzzleCommonFunc:PlayScenario(PuzzleInst, Parameter)
  local ScenarioID = tonumber(Parameter)
  if nil == ScenarioID then
    _SP.Logger.LogError(string.format("s_CSM_P_PuzzleCommonFunc:PlayScenario, Parameter=%s invalid!"))
    return
  end
  if nil ~= self.ScenarioSystem then
    if nil ~= PuzzleInst and nil ~= PuzzleInst.ParentSubModule and nil ~= PuzzleInst.ParentSubModule.SubSystems then
      local PuzzleRuleProcessor = PuzzleInst.ParentSubModule.SubSystems.PuzzleRuleProcessor
      if PuzzleRuleProcessor then
        if PuzzleRuleProcessor:ShouldSuppressScenarioPlayback(PuzzleInst.InstanceUID, ScenarioID, "PuzzleCommonFunc:PlayScenario") then
          return
        end
        PuzzleRuleProcessor:RegisterPlayingScenario(PuzzleInst.InstanceUID, ScenarioID)
      end
    end
    local Params = self.ScenarioSystem:GetPlayerParams()
    Params.ScenarioInstanceIDs = {ScenarioID}
    Params.PlayReason = "PuzzleCommonFunc:PlayScenario"
    self.ScenarioSystem:ControllerPlay(Params)
  end
end

function s_CSM_P_PuzzleCommonFunc:Test1(MessagePayload)
  local a = MessagePayload.Arc
  local b = 0
end

function s_CSM_P_PuzzleCommonFunc:Test2(MessagePayload)
  local a = MessagePayload.Radius
  local b = 0
end

return s_CSM_P_PuzzleCommonFunc
