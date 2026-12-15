local lt_Common_TaskSystem_Action_TransmitToPosition = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_TransmitToPosition:OnConstruct_CallFromBase(ActionConfig)
  self:LevelActionLog("lt_Common_TaskSystem_Action_TransmitToPosition:OnConstruct_CallFromBase client_param1 : %s ", tostring(ActionConfig.client_param1))
  local param1 = ActionConfig.client_param1
  if nil ~= param1 then
    local ParamArr = _SP.SPUtil.split(param1, ",")
    if nil ~= ParamArr and 3 == #ParamArr then
      self.TargetPosition = _SP.BaseType.FVector:new(tonumber(ParamArr[1]), tonumber(ParamArr[2]), tonumber(ParamArr[3]))
    else
      self:LevelActionLogWarn("LA - TransmitToPosition, client_param1 format invalid, client_param1: %s ", tostring(param1))
    end
  else
    self:LevelActionLogWarn("LA - TransmitToPosition, client_param1 invalid, client_param1: %s ", tostring(param1))
  end
  local param2 = ActionConfig.client_param2
  if nil ~= param2 then
    local ParamArr2 = _SP.SPUtil.split(param2, ",")
    if nil ~= ParamArr2 and 3 == #ParamArr2 then
      self.TargetRotation = _SP.BaseType.FRotator:new(tonumber(ParamArr2[1]), tonumber(ParamArr2[2]), tonumber(ParamArr2[3]))
    else
      self:LevelActionLogWarn("LA - TransmitToPosition, client_param2 format invalid, client_param2: %s ", tostring(param2))
    end
  else
    self:LevelActionLogWarn("LA - TransmitToPosition, client_param2 invalid, client_param2: %s ", tostring(param2))
  end
  self.bUseBlackFadeIn = false
  local param3 = ActionConfig.client_param3
  if nil ~= param3 then
    self.bUseBlackFadeIn = 1 == math.tointeger(param3)
  end
end

function lt_Common_TaskSystem_Action_TransmitToPosition:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_TransmitToPosition:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_TransmitToPosition:StartAction_CallFromBase(...)
  self:LevelActionLog("lt_Common_TaskSystem_Action_TransmitToPosition:StartAction_CallFromBase")
  if not self.TargetPosition then
    self:LevelActionLogWarn("s_CSM_A_AssistantNPC:TryTransmitToPosition TargetPosition is nil")
    return
  end
  if not self.TargetRotation then
    self:LevelActionLogWarn("s_CSM_A_AssistantNPC:TryTransmitToPosition TargetRotation is nil")
    return
  end
  self.TransmitModule = self.ParentSubModule:GetOtherSubModule("TransmitSystem")
  if not self.TransmitModule then
    _SP.Logger.LogWarn("lt_Common_TaskSystem_Action_TransmitToPosition:StartAction_CallFromBase TransmitModule is nil")
    return
  end
  self.TaskTransmitHandler = self.TransmitModule:RegisterOnTransmitSwitchStateChangeEvent(self, self.OnTransmitFinished)
  local TransmitTransform = _SP.TypeConversion.NewTransform(self.TargetPosition, self.TargetRotation)
  local transParam = {
    bUseBirdEffect = not self.bUseBlackFadeIn
  }
  self.TransmitModule:TransmitByTransform(TransmitTransform, transParam)
end

function lt_Common_TaskSystem_Action_TransmitToPosition:OnTransmitFinished(ArriveState, WaitState)
  if self.TaskTransmitHandler ~= nil and ArriveState == UE.ESPTransmitState.AfterTransmitEnd then
    self:LevelActionLog("lt_Common_TaskSystem_Action_TransmitToPosition Transmit Finished")
    if nil ~= self.TransmitModule then
      self.TransmitModule:UnRegisterOnTransmitSwitchStateChangeEvent(self.TaskTransmitHandler)
      self.TaskTransmitHandler = nil
    end
    self:OnActionEnd_Base()
  end
end

function lt_Common_TaskSystem_Action_TransmitToPosition:OnUnInitialize_CallFromBase()
  self:LevelActionLog("lt_Common_TaskSystem_Action_TransmitToPosition OnUnInitialize_CallFromBase")
  if self.TaskTransmitHandler ~= nil and nil ~= self.TransmitModule then
    self.TransmitModule:UnRegisterOnTransmitSwitchStateChangeEvent(self.TaskTransmitHandler)
    self.TaskTransmitHandler = nil
  end
  self.TransmitModule = nil
end

return lt_Common_TaskSystem_Action_TransmitToPosition
