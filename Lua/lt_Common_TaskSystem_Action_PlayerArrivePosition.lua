local lt_Common_TaskSystem_Action_PlayerArrivePosition = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_PlayerArrivePosition:OnConstruct_CallFromBase(ActionConfig)
  self:LevelActionLog("LA - PlayerArrivePosition:OnConstruct client_param1 : %s ", tostring(ActionConfig.client_param1))
  local param1 = ActionConfig.client_param1
  if nil == param1 then
    self:LevelActionLogWarn("LA - PlayerArrivePosition:OnConstruct Error client_param1")
    return
  end
  local ParamArr = _SP.SPUtil.split(param1, ",")
  if nil ~= ParamArr and 3 == #ParamArr then
    self.TargetPosition = _SP.BaseType.FVector:new(tonumber(ParamArr[1]), tonumber(ParamArr[2]), tonumber(ParamArr[3]))
  else
    self:LevelActionLogWarn("LA - PlayerArrivePosition, client_param1 format invalid, client_param1: %s ", tostring(param1))
  end
  self.TargetDistance = tonumber(ActionConfig.client_param2 or 300)
  self.EnableTrack = 1 == tonumber(ActionConfig.client_param3 or 0)
  self.TickFastDistance = self.TargetDistance + 1000
  self.TickPassTime = 0
  self.TickMaxTime = 0
  self.BlockActionFinish = false
  self.TaskNavModule = self.ParentSystem:GetOtherSubModule("TaskNavModule")
end

function lt_Common_TaskSystem_Action_PlayerArrivePosition:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_PlayerArrivePosition:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_PlayerArrivePosition:StartAction_CallFromBase(...)
  if self.EnableTrack then
    self:LevelActionLog("LA - PlayerArrivePosition:StartAction WITH TASK NAV")
    if self.TaskNavModule ~= nil then
      self.TrackTaskBindID = self.TaskNavModule:RegisterOnTrackTaskChange_All(self, self.TrackTaskChanged)
      self.BlockActionFinish = self.TaskNavModule:GetCurTrackTaskID() ~= self.ParentAction.ParentTaskID
    end
  end
  self:LevelActionLog("LA - PlayerArrivePosition:StartAction")
  local TargetPosition = self.TargetPosition
  if nil ~= TargetPosition then
    self.ParentSystem.TickManager:RegisterRangeTick(self, TargetPosition.x, TargetPosition.y, TargetPosition.z, self.TargetDistance)
  end
  if self.ParentSystem:IsActiveFinished() then
    self:OnCoreTick(10)
  elseif nil ~= TargetPosition then
    self:CheckDistance()
  end
end

function lt_Common_TaskSystem_Action_PlayerArrivePosition:TrackTaskChanged(TaskType, TaskID)
  if tonumber(TaskType) == nil or tonumber(TaskID) == nil then
    self:LevelActionLog("LA - PlayerArrivePosition:TrackTaskChanged Warn %q, %q", tonumber(TaskType), tonumber(TaskID))
    return
  end
  if TaskType ~= self.ParentAction.TaskType then
    self:LevelActionLog("LA - PlayerArrivePosition:TrackTaskChanged %q, %q", tonumber(TaskType), tonumber(TaskID))
    return
  end
  self:LevelActionLog("LA - PlayerArrivePosition:TrackTaskChanged %d, %d", tonumber(TaskType), tonumber(TaskID))
  if self.ParentAction.ParentTaskID == TaskID then
    self.BlockActionFinish = false
  else
    self.BlockActionFinish = true
  end
end

function lt_Common_TaskSystem_Action_PlayerArrivePosition:OnActionEnd_CallFromBase()
  self:ClearData()
end

function lt_Common_TaskSystem_Action_PlayerArrivePosition:OnUnInitialize_CallFromBase()
  self:ClearData()
end

function lt_Common_TaskSystem_Action_PlayerArrivePosition:ClearData()
  if self.TrackTaskBindID ~= nil then
    self.TaskNavModule:UnRegisterOnTrackTaskChange_All(self.TrackTaskBindID)
    self.TrackTaskBindID = nil
  end
  self.ParentSystem.TickManager:UnRegisterRangeTick(self)
end

function lt_Common_TaskSystem_Action_PlayerArrivePosition:OnCoreTick(DeltaTime)
  if self.BlockActionFinish then
    return
  end
  if not self.TargetPosition then
    return
  end
  if not self.ParentSystem:IsRoleEffective() then
    return
  end
  self.TickPassTime = self.TickPassTime + DeltaTime
  if self.TickPassTime < self.TickMaxTime then
    return
  end
  self.TickPassTime = 0
  if self.ParentSystem:CheckPlayerArrivePositionRule() then
    self:CheckDistance()
  end
end

function lt_Common_TaskSystem_Action_PlayerArrivePosition:CheckDistance()
  if self.BlockActionFinish or self.TargetPosition == nil then
    return
  end
  local distance = UE.USPGameLuaFunctionLibrary.GetDistanceLocationToPlayer_CPP(self.TargetPosition.x, self.TargetPosition.y, self.TargetPosition.z)
  if distance <= self.TargetDistance then
    self:LevelActionLog("lt_Common_TaskSystem_Action_PlayerArrivePosition:OnCoreTick PlayerArrive Finish distance : %s", tostring(distance))
    self:TryTriggerGuide()
    self:OnActionEnd_Base()
  elseif distance < self.TickFastDistance then
    self.TickMaxTime = 0
  else
    self.TickMaxTime = 1
  end
end

function lt_Common_TaskSystem_Action_PlayerArrivePosition:TryTriggerGuide()
  if not (self.ParentAction and self.ParentAction.ParentTaskID) or not self.ParentAction.ParentSystem then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_PlayerArrivePosition:TryTriggerGuide failed!!! ParentAction is nil")
    return
  end
  if not self.ParentAction.TaskType or self.ParentAction.TaskType ~= _SP.DataManager.DataEnumTypeConfig.EGameTaskType.POIQuest then
    return
  end
  local taskID = self.ParentAction.ParentTaskID
  local guideId
  local poiTaskConfig = self.ParentAction.ParentSystem:GetTargetTaskUIConfig(self.ParentAction.TaskType, taskID)
  if poiTaskConfig and poiTaskConfig.GuideID then
    guideId = poiTaskConfig.GuideID
  end
  if not guideId or guideId <= 0 then
    return
  end
  local guideModule = self.ParentSystem:GetOtherSubModule("Guide")
  if nil == guideModule then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_PlayerArrivePosition:TryTriggerGuide failed!!! guideModule is nil")
    return
  end
  local bFinished = guideModule:IsFinished(guideId)
  if bFinished then
    return
  end
  guideModule:StartGuide(guideId)
end

function lt_Common_TaskSystem_Action_PlayerArrivePosition:DrawDebugLine(deltaTime)
  if self.ParentSystem:GetEnableDebug() == false or self.TaskNavModule == nil or self.TargetDistance > 10000 or nil == self.TargetPosition or self.TaskNavModule:GetCurTrackTaskID() ~= self.ParentAction.ParentTaskID then
    return
  end
  local segment = self.TargetDistance > 10000 and 100 or 20
  _SP.DebugDrawUtil.DrawSphere(self.TargetPosition, self.TargetDistance, segment, self.DebugLineColor_Pink, 2)
  _SP.DebugDrawUtil.DrawString(self.TargetPosition + self.DebugTextOffset, string.format("%d", self.ParentAction.ActionID), self.DebugLineColor_Pink, 0.5)
end

return lt_Common_TaskSystem_Action_PlayerArrivePosition
