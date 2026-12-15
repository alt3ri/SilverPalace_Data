local lt_Common_TS_ActionTimeoutWatcher = {}

function lt_Common_TS_ActionTimeoutWatcher:OnConstruct()
  self.ActionTimeoutList = {}
  self.ActionTimeoutList_PendingAdd = {}
  self.ActionTimeoutList_PendingRemove = {}
end

function lt_Common_TS_ActionTimeoutWatcher:OnCoreTick(DeltaTime)
  self:ApplyRemoveTimeoutWatcher()
  self:ApplyAddTimeoutWatcher()
  for k, v in pairs(self.ActionTimeoutList) do
    v.Timer = v.Timer - DeltaTime
    if v.Timer <= 0 and self.ActionTimeoutList_PendingRemove[k] ~= true then
      local ActionObject = v.Object
      ActionObject:OnActionTimeout()
      self:RemoveTimeoutWatcher(ActionObject)
    end
  end
end

function lt_Common_TS_ActionTimeoutWatcher:AddTimeoutWatcher(ActionObject, State, Timer)
  local ActionID = ActionObject.ActionID
  self.ActionTimeoutList_PendingAdd[ActionID] = {
    Object = ActionObject,
    State = State,
    ActionID = ActionID,
    Timer = Timer
  }
end

function lt_Common_TS_ActionTimeoutWatcher:ApplyAddTimeoutWatcher()
  for k, v in pairs(self.ActionTimeoutList_PendingAdd) do
    if self.ActionTimeoutList[k] ~= nil then
      _SP.Logger.LogError("lt_Common_TS_ActionTimeoutWatcher:ApplyAddTimeoutWatcher ActionID : %s State %s Already Exist", tostring(k), self.ActionTimeoutList[k].State)
    else
      self.ActionTimeoutList[k] = v
    end
    self.ActionTimeoutList_PendingAdd[k] = nil
  end
end

function lt_Common_TS_ActionTimeoutWatcher:RemoveTimeoutWatcher(ActionObject)
  local ActionID = ActionObject.ActionID
  if self.ActionTimeoutList_PendingAdd[ActionID] ~= nil then
    self.ActionTimeoutList_PendingAdd[ActionID] = nil
  elseif nil ~= self.ActionTimeoutList[ActionID] then
    self.ActionTimeoutList_PendingRemove[ActionID] = true
  end
end

function lt_Common_TS_ActionTimeoutWatcher:ApplyRemoveTimeoutWatcher()
  for k, v in pairs(self.ActionTimeoutList_PendingRemove) do
    if self.ActionTimeoutList[k] ~= nil then
      self.ActionTimeoutList[k] = nil
    else
      _SP.Logger.LogError("lt_Common_TS_ActionTimeoutWatcher:ApplyRemoveTimeoutWatcher ActionID : %s Not Exist", tostring(k))
    end
    self.ActionTimeoutList_PendingRemove[k] = nil
  end
end

function lt_Common_TS_ActionTimeoutWatcher:OnActionStartLoading(ActionObject)
  self:AddTimeoutWatcher(ActionObject, "Loading", ActionObject.TimeOutTime_Loading)
end

function lt_Common_TS_ActionTimeoutWatcher:OnActionEndLoading(ActionObject)
  self:RemoveTimeoutWatcher(ActionObject)
end

function lt_Common_TS_ActionTimeoutWatcher:OnActionStartCreating(ActionObject)
  self:AddTimeoutWatcher(ActionObject, "Creating", ActionObject.TimeOutTime_Creating)
end

function lt_Common_TS_ActionTimeoutWatcher:OnActionEndCreating(ActionObject)
  self:RemoveTimeoutWatcher(ActionObject)
end

function lt_Common_TS_ActionTimeoutWatcher:OnActionStartSettlement(ActionObject)
  self:AddTimeoutWatcher(ActionObject, "Settlement", ActionObject.TimeOutTime_Settlement)
end

function lt_Common_TS_ActionTimeoutWatcher:OnActionEndSettlement(ActionObject)
  self:RemoveTimeoutWatcher(ActionObject)
end

return lt_Common_TS_ActionTimeoutWatcher
