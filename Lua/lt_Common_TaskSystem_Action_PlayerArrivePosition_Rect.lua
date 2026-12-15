local lt_Common_TaskSystem_Action_PlayerArrivePosition_Rect = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")
local ORIENTED_RECT_DEBUG_LIFETIME = 0.05

local function sanitizeRectExtentComponent(self, rawValue, axisName, paramIndex)
  local n = tonumber(rawValue)
  if nil == n then
    return 1
  end
  if n < 0 then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_PlayerArrivePosition_Rect: invalid negative rect extent %s (ParamArr[%d]=%s), forced to math.abs; fix task config", axisName, paramIndex, tostring(rawValue))
    return math.abs(n)
  end
  return n
end

function lt_Common_TaskSystem_Action_PlayerArrivePosition_Rect:OnConstruct_CallFromBase(ActionConfig)
  self:LevelActionLog("lt_Common_TaskSystem_Action_PlayerArrivePosition_Rect:OnConstruct_CallFromBase client_param1 : %s ", tostring(ActionConfig.client_param1))
  self.RectConfigValid = false
  local param1 = ActionConfig.client_param1
  if nil == param1 then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_PlayerArrivePosition_Rect:OnConstruct_CallFromBase Error client_param1")
    return
  end
  local param2 = ActionConfig.client_param2
  if nil == param2 then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_PlayerArrivePosition_Rect:OnConstruct_CallFromBase Error param2")
    return
  end
  local param3 = ActionConfig.client_param3
  if nil == param3 then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_PlayerArrivePosition_Rect:OnConstruct_CallFromBase Error param3")
    return
  end
  local ParamArr = _SP.SPUtil.split(param1, ",")
  if nil ~= ParamArr and 3 == #ParamArr then
    self.TargetPosition = _SP.BaseType.FVector:new(tonumber(ParamArr[1]), tonumber(ParamArr[2]), tonumber(ParamArr[3]))
  end
  ParamArr = _SP.SPUtil.split(param2, ",")
  if nil ~= ParamArr and 3 == #ParamArr then
    self.TargetRotation = _SP.BaseType.FRotator:new(tonumber(ParamArr[1]), tonumber(ParamArr[2]), tonumber(ParamArr[3]))
  end
  ParamArr = _SP.SPUtil.split(param3, ",")
  if nil ~= ParamArr and 3 == #ParamArr then
    local sx = sanitizeRectExtentComponent(self, ParamArr[1], "scale.x", 1)
    local sy = sanitizeRectExtentComponent(self, ParamArr[2], "scale.y", 2)
    local sz = sanitizeRectExtentComponent(self, ParamArr[3], "scale.z", 3)
    self.TargetScale = _SP.BaseType.FVector:new(sx, sy, sz)
  end
  if nil ~= self.TargetPosition and nil ~= self.TargetRotation and nil ~= self.TargetScale then
    self.RectConfigValid = true
    self.TickFastDistance = math.max(self.TargetScale.x, self.TargetScale.y, self.TargetScale.z) + 1000
  else
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_PlayerArrivePosition_Rect:OnConstruct_CallFromBase Error: need three vectors as x,y,z (client_param1~3)")
  end
  self.EnableTrack = 1 == tonumber(ActionConfig.client_param4 or 0)
  self.BlockActionFinish = false
  self.TickPassTime = 0
  self.TickMaxTime = 0
  self.TaskNavModule = self.ParentSystem:GetOtherSubModule("TaskNavModule")
end

function lt_Common_TaskSystem_Action_PlayerArrivePosition_Rect:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_PlayerArrivePosition_Rect:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_PlayerArrivePosition_Rect:StartAction_CallFromBase(...)
  if self.EnableTrack then
    self:LevelActionLog("LA - PlayerArrivePosition_Rect:StartAction WITH TASK NAV")
    if self.TaskNavModule ~= nil then
      self.TrackTaskBindID = self.TaskNavModule:RegisterOnTrackTaskChange_All(self, self.TrackTaskChanged)
      self.BlockActionFinish = self.TaskNavModule:GetCurTrackTaskID() ~= self.ParentAction.ParentTaskID
    end
  end
  if self.RectConfigValid then
    local Radius = math.max(self.TargetScale.x, self.TargetScale.y, self.TargetScale.z) * 0.5
    self.ParentSystem.TickManager:RegisterRangeTick(self, self.TargetPosition.x, self.TargetPosition.y, self.TargetPosition.z, Radius)
  end
  if self.ParentSystem:IsActiveFinished() then
    self:OnCoreTick(10)
  elseif self.RectConfigValid then
    self:CheckDistanceAndReact()
  end
end

function lt_Common_TaskSystem_Action_PlayerArrivePosition_Rect:TrackTaskChanged(TaskType, TaskID)
  if tonumber(TaskType) == nil or tonumber(TaskID) == nil then
    self:LevelActionLog("LA - PlayerArrivePosition_Rect:TrackTaskChanged %q, %q", tonumber(TaskType), tonumber(TaskID))
    return
  end
  if self.ParentAction.TaskType ~= TaskType then
    self:LevelActionLog("LA - PlayerArrivePosition_Rect:TrackTaskChanged %q, %q", tonumber(TaskType), tonumber(TaskID))
    return
  end
  self:LevelActionLog("LA - PlayerArrivePosition_Rect:TrackTaskChanged %d, %d", tonumber(TaskType), tonumber(TaskID))
  if self.ParentAction.ParentTaskID == TaskID then
    self.BlockActionFinish = false
  else
    self.BlockActionFinish = true
  end
end

function lt_Common_TaskSystem_Action_PlayerArrivePosition_Rect:ClearData()
  if self.TrackTaskBindID ~= nil then
    self.TaskNavModule:UnRegisterOnTrackTaskChange_All(self.TrackTaskBindID)
    self.TrackTaskBindID = nil
  end
  self.ParentSystem.TickManager:UnRegisterRangeTick(self)
end

function lt_Common_TaskSystem_Action_PlayerArrivePosition_Rect:OnActionEnd_CallFromBase()
  self:ClearData()
end

function lt_Common_TaskSystem_Action_PlayerArrivePosition_Rect:OnUnInitialize_CallFromBase()
  self:ClearData()
end

function lt_Common_TaskSystem_Action_PlayerArrivePosition_Rect:OnCoreTick(DeltaTime)
  if self.BlockActionFinish then
    return
  end
  if not self.RectConfigValid then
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
    self:CheckDistanceAndReact()
  end
end

function lt_Common_TaskSystem_Action_PlayerArrivePosition_Rect:CheckDistanceAndReact()
  local distance = UE.USPGameLuaFunctionLibrary.GetDistanceLocationToPlayer_CPP(self.TargetPosition.x, self.TargetPosition.y, self.TargetPosition.z)
  if distance < self.TickFastDistance then
    self.TickMaxTime = 0
    local bIsInRect
    if self.ParentSystem:GetEnableDebug() == true then
      bIsInRect = UE.USPGameLuaFunctionLibrary.IsPlayerLocationInOrientedRectangle_CPP(self.TargetPosition.x, self.TargetPosition.y, self.TargetPosition.z, self.TargetScale.x, self.TargetScale.y, self.TargetScale.z, self.TargetRotation.pitch, self.TargetRotation.yaw, self.TargetRotation.roll, 1, ORIENTED_RECT_DEBUG_LIFETIME)
    else
      bIsInRect = UE.USPGameLuaFunctionLibrary.IsPlayerLocationInOrientedRectangle_CPP(self.TargetPosition.x, self.TargetPosition.y, self.TargetPosition.z, self.TargetScale.x, self.TargetScale.y, self.TargetScale.z, self.TargetRotation.pitch, self.TargetRotation.yaw, self.TargetRotation.roll)
    end
    if true == bIsInRect then
      self:LevelActionLog("lt_Common_TaskSystem_Action_PlayerArrivePosition_Rect:OnCoreTick PlayerArrive Finish distance : %s", tostring(distance))
      self:OnActionEnd_Base()
    end
  else
    self.TickMaxTime = 1
  end
end

function lt_Common_TaskSystem_Action_PlayerArrivePosition_Rect:DrawDebugBox()
  if self.ParentSystem:GetEnableDebug() == false or self.TaskNavModule == nil or nil == self.TargetPosition or nil == self.TargetScale or nil == self.TargetRotation or self.TaskNavModule:GetCurTrackTaskID() ~= self.ParentAction.ParentTaskID then
    return
  end
  _SP.DebugDrawUtil.DrawBox(self.TargetPosition, self.TargetScale * 0.5, self.DebugLineColor_Pink, self.TargetRotation, 2, 5)
  _SP.DebugDrawUtil.DrawString(self.TargetPosition + self.DebugTextOffset, string.format("%d", self.ParentAction.ActionID), self.DebugLineColor_Pink, 0.5)
end

return lt_Common_TaskSystem_Action_PlayerArrivePosition_Rect
