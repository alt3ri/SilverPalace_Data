local ConflictSourceBase = require("Module/CommonSubModule/SubModule_InstanceConflict/ConflictSources/s_Common_IC_ConflictSourceBase")
local TaskConflictSource = ConflictSourceBase:New()

function TaskConflictSource:GetNPCType()
  return _SP.DataManager.DataEnumTypeConfig.FunctionalNPCType.NormalConversationNPC
end

function TaskConflictSource:OnInitialize(arbitrator)
  self._arbitrator = arbitrator
  local TaskNavModule = arbitrator.ParentSubModule.MainModule:GetSubModule("TaskNavModule")
  if nil ~= TaskNavModule then
    self._trackTaskBindID = TaskNavModule:RegisterOnTrackTaskChange_All(self, self._OnTrackTaskChanged)
  end
end

function TaskConflictSource:OnUnInitialize()
  if self._trackTaskBindID ~= nil then
    local TaskNavModule = self._arbitrator.ParentSubModule.MainModule:GetSubModule("TaskNavModule")
    if nil ~= TaskNavModule then
      TaskNavModule:UnRegisterOnTrackTaskChange_All(self._trackTaskBindID)
    end
    self._trackTaskBindID = nil
  end
  self._taskNavSystem = nil
  self._arbitrator = nil
end

function TaskConflictSource:GetInstancePriority(instanceID)
  local TaskNavModule = self._arbitrator.ParentSubModule.MainModule:GetSubModule("TaskNavModule")
  if nil == TaskNavModule then
    return ConflictSourceBase.Priority.NormalTask
  end
  local curTrackTaskID = TaskNavModule:GetCurTrackTaskID()
  if nil == curTrackTaskID or curTrackTaskID <= 0 then
    return ConflictSourceBase.Priority.NormalTask
  end
  local taskInstanceIDs = self._arbitrator:GetInstanceIDsByTaskID(curTrackTaskID)
  if nil ~= taskInstanceIDs and true == taskInstanceIDs[instanceID] then
    return ConflictSourceBase.Priority.TrackTask
  end
  return ConflictSourceBase.Priority.NormalTask
end

function TaskConflictSource:RegisterOnPriorityChanged(callback)
  self._onPriorityChangedCallback = callback
  return callback
end

function TaskConflictSource:UnregisterOnPriorityChanged(bindID)
  if self._onPriorityChangedCallback == bindID then
    self._onPriorityChangedCallback = nil
  end
end

function TaskConflictSource:_OnTrackTaskChanged(taskType, newTaskID)
  _SP.Logger.Log(string.format("TaskConflictSource:_OnTrackTaskChanged, type=%s, newTaskID=%s", tostring(taskType), tostring(newTaskID)))
  if self._onPriorityChangedCallback ~= nil then
    self._onPriorityChangedCallback()
  end
end

return TaskConflictSource
