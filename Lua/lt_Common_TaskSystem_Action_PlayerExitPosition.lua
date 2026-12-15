local lt_Common_TaskSystem_Action_PlayerExitPosition = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_PlayerExitPosition:OnConstruct_CallFromBase(ActionConfig)
  self:LevelActionLog("lt_Common_TaskSystem_Action_PlayerExitPosition:OnConstruct_CallFromBase client_param1 : %s ", tostring(ActionConfig.client_param1))
  local param1 = ActionConfig.client_param1
  if nil == param1 then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_PlayerExitPosition:OnConstruct_CallFromBase Error client_param1")
    return
  end
  local ParamArr = _SP.SPUtil.split(param1, ",")
  if nil ~= ParamArr and 3 == #ParamArr then
    self.TargetPosition = _SP.BaseType.FVector:new(tonumber(ParamArr[1]), tonumber(ParamArr[2]), tonumber(ParamArr[3]))
  end
  if type(self.TargetPosition) == "number" then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_PlayerExitPosition:OnConstruct_CallFromBase Error self.TargetPosition is Number")
    return
  end
  self.TargetDistance = tonumber(ActionConfig.client_param2 or 300)
  self.EnableTrack = 1 == tonumber(ActionConfig.client_param3 or 0)
  self.BlockActionFinish = false
  self.TaskNavModule = self.ParentSystem:GetOtherSubModule("TaskNavModule")
end

function lt_Common_TaskSystem_Action_PlayerExitPosition:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_PlayerExitPosition:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_PlayerExitPosition:StartAction_CallFromBase(...)
  if self.EnableTrack then
    self:LevelActionLog("LA - PlayerExitPosition:StartAction WITH TASK NAV")
    if self.TaskNavModule ~= nil then
      self.TrackTaskBindID = self.TaskNavModule:RegisterOnTrackTaskChange_All(self, self.TrackTaskChanged)
      self.BlockActionFinish = self.TaskNavModule:GetCurTrackTaskID() ~= self.ParentAction.ParentTaskID
    end
  end
  self.ParentSystem.TickManager:RegisterTickObject(self)
end

function lt_Common_TaskSystem_Action_PlayerExitPosition:TrackTaskChanged(TaskType, TaskID)
  if tonumber(TaskType) == nil or tonumber(TaskID) == nil then
    self:LevelActionLog("LA - PlayerExitPosition:TrackTaskChanged Warn %q, %q", tonumber(TaskType), tonumber(TaskID))
    return
  end
  if TaskType ~= self.ParentAction.TaskType then
    self:LevelActionLog("LA - PlayerExitPosition:TrackTaskChanged %q, %q", tonumber(TaskType), tonumber(TaskID))
    return
  end
  self:LevelActionLog("LA - PlayerExitPosition:TrackTaskChanged %d, %d", tonumber(TaskType), tonumber(TaskID))
  if self.ParentAction.ParentTaskID == TaskID then
    self.BlockActionFinish = false
  else
    self.BlockActionFinish = true
  end
end

function lt_Common_TaskSystem_Action_PlayerExitPosition:OnActionEnd_CallFromBase()
  self:ClearData()
end

function lt_Common_TaskSystem_Action_PlayerExitPosition:OnUnInitialize_CallFromBase()
  self:ClearData()
end

function lt_Common_TaskSystem_Action_PlayerExitPosition:ClearData()
  if self.TrackTaskBindID ~= nil then
    self.TaskNavModule:UnRegisterOnTrackTaskChange_All(self.TrackTaskBindID)
    self.TrackTaskBindID = nil
  end
  self.ParentSystem.TickManager:UnRegisterTickObject(self)
end

function lt_Common_TaskSystem_Action_PlayerExitPosition:OnCoreTick(DeltaTime)
  if self.BlockActionFinish then
    return
  end
  if not self.TargetPosition then
    return
  end
  if not self.ParentSystem:IsRoleEffective() then
    return
  end
  if self.ParentSystem:CheckPlayerArrivePositionRule() then
    local distance = UE.USPGameLuaFunctionLibrary.GetDistanceLocationToPlayer_CPP(self.TargetPosition.x, self.TargetPosition.y, self.TargetPosition.z)
    if distance >= self.TargetDistance then
      self:LevelActionLog("lt_Common_TaskSystem_Action_PlayerExitPosition:OnCoreTick PlayerArrive Finish distance : %s", tostring(distance))
      self:OnActionEnd_Base()
    end
  end
end

return lt_Common_TaskSystem_Action_PlayerExitPosition
