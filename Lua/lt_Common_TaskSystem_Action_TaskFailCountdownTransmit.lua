local lt_Common_TaskSystem_Action_TaskFailCountdownTransmit = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_TaskFailCountdownTransmit:OnConstruct_CallFromBase(ActionConfig)
  self.CountdownTime = tonumber(ActionConfig.client_param1 or 0)
  self.CountdownTime = math.min(math.max(self.CountdownTime, 0), 60)
  self.AccTime = 0
  local param2 = ActionConfig.client_param2
  if nil ~= param2 then
    local ParamArr = _SP.SPUtil.split(param2, ",")
    if nil ~= ParamArr and 3 == #ParamArr then
      self.TargetPosition = _SP.BaseType.FVector:new(tonumber(ParamArr[1]), tonumber(ParamArr[2]), tonumber(ParamArr[3]))
    else
      self:LevelActionLogWarn("LA - TaskFailCountdownTransmit, client_param2 format invalid, client_param2: %s ", tostring(param2))
    end
  end
  local param3 = ActionConfig.client_param3
  if nil ~= param3 then
    local ParamArr2 = _SP.SPUtil.split(param3, ",")
    if nil ~= ParamArr2 and 3 == #ParamArr2 then
      self.TargetRotation = _SP.BaseType.FRotator:new(tonumber(ParamArr2[1]), tonumber(ParamArr2[2]), tonumber(ParamArr2[3]))
    else
      self:LevelActionLogWarn("LA - TaskFailCountdownTransmit, client_param3 format invalid, client_param3: %s ", tostring(param3))
    end
  end
  self:LevelActionLog("lt_Common_TaskSystem_Action_TaskFailCountdownTransmit:OnConstruct_CallFromBase CountdownTime: %s, Pos: %s, Rot: %s", tostring(self.CountdownTime), tostring(self.TargetPosition), tostring(self.TargetRotation))
end

function lt_Common_TaskSystem_Action_TaskFailCountdownTransmit:OnActionEnd_CallFromBase(...)
  self:ReleaseHandles()
end

function lt_Common_TaskSystem_Action_TaskFailCountdownTransmit:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_TaskFailCountdownTransmit:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_TaskFailCountdownTransmit:StartAction_CallFromBase(...)
  local TaskType = self.ParentAction.TaskType
  local TaskID = self.ParentAction.ParentTaskID
  local TaskObj = self.ParentSystem:GetTargetTaskLuaObject(TaskType, TaskID)
  if nil == TaskObj then
    self:OnActionEnd_Base()
    return
  end
  if not TaskObj:IsNeedFailCountdown() then
    self:LevelActionLog("lt_Common_TaskSystem_Action_TaskFailCountdownTransmit:StartAction_CallFromBase, No need FailCountdown")
    self:DoTransmit()
    self:OnActionEnd_Base()
    return
  end
  self.TickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.DoTick)
  if self.TargetPosition and self.TargetRotation then
    self.TaskNavModule = self.ParentSubModule:GetOtherSubModule("TaskNavModule")
    if self.TaskNavModule then
      self.ResetBindID = self.TaskNavModule:RegisterDelegateOnClickTaskResetPuzzle(self, self.OnPressResetPuzzle)
    end
  end
  self:DoTick(0)
end

function lt_Common_TaskSystem_Action_TaskFailCountdownTransmit:DoTick(DeltaTime)
  local TaskType = self.ParentAction.TaskType
  local TaskID = self.ParentAction.ParentTaskID
  local TaskObj = self.ParentSystem:GetTargetTaskLuaObject(TaskType, TaskID)
  if nil == TaskObj then
    self:OnActionEnd_Base()
    return
  end
  self.AccTime = self.AccTime + DeltaTime
  local Interval = self.CountdownTime - self.AccTime
  TaskObj:SetFailCountdownTime(Interval)
  if Interval <= 0 then
    self:OnActionEnd_Base()
  end
end

function lt_Common_TaskSystem_Action_TaskFailCountdownTransmit:OnUnInitialize_CallFromBase()
  self:ReleaseHandles()
end

function lt_Common_TaskSystem_Action_TaskFailCountdownTransmit:DoTransmit()
  if not self.TargetPosition then
    return
  end
  if not self.TargetRotation then
    return
  end
  self.TransmitModule = self.ParentSubModule:GetOtherSubModule("TransmitSystem")
  if not self.TransmitModule then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_TaskFailCountdownTransmit:DoTransmit TransmitModule is nil")
    return
  end
  local TransmitTransform = _SP.TypeConversion.NewTransform(self.TargetPosition, self.TargetRotation)
  self.TransmitModule:TransmitByTransform(TransmitTransform)
end

function lt_Common_TaskSystem_Action_TaskFailCountdownTransmit:OnPressResetPuzzle(TaskType, TaskID)
  if TaskType ~= self.ParentAction.TaskType or TaskID ~= self.ParentAction.ParentTaskID then
    return
  end
  self:LevelActionLog("lt_Common_TaskSystem_Action_TaskFailCountdownTransmit:OnPressResetPuzzle, TaskType: %s, TaskID: %s", tostring(TaskType), tostring(TaskID))
  self:DoTransmit()
  self:OnActionEnd_Base()
end

function lt_Common_TaskSystem_Action_TaskFailCountdownTransmit:ReleaseHandles()
  if self.TickHandle ~= nil then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.TickHandle)
    self.TickHandle = nil
  end
  if self.ResetBindID then
    self.TaskNavModule:UnRegisterDelegateOnClickTaskResetPuzzle(self.ResetBindID)
    self.ResetBindID = nil
  end
end

return lt_Common_TaskSystem_Action_TaskFailCountdownTransmit
