local s_UINT_FNW_Task = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local ProtoCommMacroEnum = require("Global.GlobalSystem.NetWorkManager.ProtoCommMacroEnum")

function s_UINT_FNW_Task:OnConstruct()
  self.C_TaskConfigReadTarget = {}
  self.GlobalEventCfg = {}
  self.TaskStepEvents = {}
  self:InitTaskCfg()
end

function s_UINT_FNW_Task:OnInitialize()
end

function s_UINT_FNW_Task:OnUnInitialize()
  if self.TickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.TickHandle)
    self.TickHandle = nil
  end
end

function s_UINT_FNW_Task:InitTaskCfg()
  self.C_TaskConfigReadTarget = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_TaskConfigReadTarget)
  self.GlobalEventCfg = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_GlobalEventFinish_All)
  for key, value in pairs(self.GlobalEventCfg) do
    if value.SubType == _SP.DataManager.DataEnumTypeConfig.GlobalEventSub.GES_TaskStep then
      local AchievementID = math.tointeger(tonumber(value.Args[1]))
      self.TaskStepEvents[AchievementID] = {ID = key, Finished = false}
    end
  end
end

function s_UINT_FNW_Task:_GetTaskType(taskid)
  local C_TaskConfigReadTarget = self.C_TaskConfigReadTarget
  local TaskType = 0
  local TaskSheetName, StepSheetName
  for _, TaskConfigRow in pairs(C_TaskConfigReadTarget) do
    local _TaskType = TaskConfigRow.ID
    local _TaskSheetName = TaskConfigRow.TaskSheet
    local _TableType = _SP.DataManager.DBConfig.TableType[_TaskSheetName]
    local TaskConfig = _SP.DataManager:GetTableRowByID(_TableType, taskid)
    if TaskConfig then
      TaskType = _TaskType
      TaskSheetName = _SP.DataManager.DBConfig.TableType[_TaskSheetName]
      StepSheetName = _SP.DataManager.DBConfig.TableType[TaskConfigRow.StepSheet]
      break
    end
  end
  return TaskType, TaskSheetName, StepSheetName
end

function s_UINT_FNW_Task:FakeResponse_Task_List(taskid, TargetStepID)
  local msgInfo = {}
  msgInfo.task_data = {}
  local finishTaskInfo = {}
  finishTaskInfo[#finishTaskInfo + 1] = 101004
  msgInfo.task_data.finished_tasks = finishTaskInfo
  local processing_tasks = {}
  local TaskType, TaskSheetName, StepSheetName = self:_GetTaskType(taskid)
  if 0 == TaskType then
    _SP.Logger.LogError("SM_UINT_FakeDataManager:BuildTaskFakeData -- can not find task config for taskid:" .. tostring(taskid))
    return
  end
  local stepList = _SP.DataManager:GetTableRowByID(TaskSheetName, taskid).steps
  local stepid = TargetStepID and TargetStepID or stepList[1]
  local actionList = _SP.DataManager:GetTableRowByID(StepSheetName, stepid).actions
  local actionid = actionList[1]
  local taskInfo = self:BuildTaskInfo(TaskType, taskid, stepid, 0, actionid)
  processing_tasks[#processing_tasks + 1] = taskInfo
  msgInfo.task_data.processing_tasks = processing_tasks
  local EnterMapCore = _SP.ModuleManager.CurrentModule.SubModules.WorldRegionModule.SubSystems.EnterMapCore
  EnterMapCore.LogicMapID = 100001001001
  local TaskSystem = _SP.ModuleManager.CurrentModule.SubModules.GameTaskSystem.SubSystems.TaskInfoSystem
  TaskSystem.bIsInPreLoadTask = false
  TaskSystem:OnGetTaskList(msgInfo)
end

function s_UINT_FNW_Task:BuildTaskInfo(TaskType, taskid, stepid, progress, actionid)
  local taskInfo = {
    task_id = taskid,
    task_type = TaskType,
    current_step = {
      step_id = stepid,
      actions = {
        {
          action_id = actionid,
          progress = progress,
          max_progress = 1
        }
      }
    }
  }
  return taskInfo
end

function s_UINT_FNW_Task:_GetTaskCache(taskid)
  local TaskSystem = _SP.ModuleManager.CurrentModule.SubModules.GameTaskSystem.SubSystems.TaskInfoSystem
  local AllTask = TaskSystem.AllTask
  for TaskType, Tasks in pairs(AllTask) do
    for TaskId, Task in pairs(Tasks) do
      if TaskId == taskid then
        return Task
      end
    end
  end
  return nil
end

function s_UINT_FNW_Task.IndexOf(TargetTable, Value)
  for Index, Val in pairs(TargetTable) do
    if Val == Value then
      return Index
    end
  end
  return -1
end

function s_UINT_FNW_Task:FakeResponse_Task_ProgressUpdate(taskid, targetstepid)
  local TaskCache = self:_GetTaskCache(taskid)
  if not TaskCache then
    _SP.Logger.LogError("s_UINT_FNW_Task:FakeResponse_Task_ProgressUpdate -- can not find task cache for taskid:" .. tostring(taskid))
    return
  end
  local TaskType, TaskSheetName, StepSheetName = self:_GetTaskType(taskid)
  if 0 == TaskType then
    _SP.Logger.LogError("s_UINT_FNW_Task:FakeResponse_Task_ProgressUpdate -- can not find task config for taskid:" .. tostring(taskid))
    return
  end
  local stepList = _SP.DataManager:GetTableRowByID(TaskSheetName, taskid).steps
  local currentStepIndex = s_UINT_FNW_Task.IndexOf(stepList, TaskCache.CurrentStepID)
  local targetStepIndex = s_UINT_FNW_Task.IndexOf(stepList, targetstepid)
  local PushIfTrue = currentStepIndex < targetStepIndex
  local actionList = _SP.DataManager:GetTableRowByID(StepSheetName, targetstepid).actions
  if PushIfTrue then
    for i = 1, targetStepIndex - currentStepIndex do
      local stepid = stepList[currentStepIndex + i]
      local actionList = _SP.DataManager:GetTableRowByID(StepSheetName, stepid).actions
      local taskinfo = self:BuildTaskInfo(TaskType, taskid, stepid, 1, actionList[1])
      local body = {
        updateType = _SP.MsgEnum.EnmTaskActionUpdateType.ETASK_ACTION_UPDATE_TYPE_NORMAL,
        updated_data = taskinfo
      }
      local TaskSystem = _SP.ModuleManager.CurrentModule.SubModules.GameTaskSystem.SubSystems.TaskInfoSystem
      TaskSystem:OnGetTaskProgressNtf(body)
    end
  else
    _SP.Logger.LogError("s_UINT_FNW_Task:FakeResponse_Task_ProgressUpdate -- UINavigationTest_PushTaskStep target stepid:" .. tostring(targetstepid) .. " is not after current stepid:" .. tostring(TaskCache.current_step.step_id))
  end
end

function s_UINT_FNW_Task:FakeResponse_Task_ProgressUpdateByOne(taskid)
  local TaskCache = self:_GetTaskCache(taskid)
  if not TaskCache then
    _SP.Logger.LogError("s_UINT_FNW_Task:FakeResponse_Task_ProgressUpdate -- can not find task cache for taskid:" .. tostring(taskid))
    return
  end
  local NextTaskStepID = TaskCache.StepList[TaskCache.CurrentStepIndex + 1]
  self:FakeResponse_Task_ProgressUpdate(taskid, NextTaskStepID)
end

function s_UINT_FNW_Task:StartAchievementCheck()
  if self.TickHandle then
    return
  end
  self.TickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnTickTaskState)
end

function s_UINT_FNW_Task:OnTickTaskState(dt)
  local TaskSystem = _SP.ModuleManager.CurrentModule.SubModules.GameTaskSystem.SubSystems.TaskInfoSystem
  local Achievement = _SP.ModuleManager.CurrentModule.SubModules.Achievement.SubSystems.Achievement
  local Tasks = TaskSystem.AllFinishedTask
  local Steps = TaskSystem.AllStep
  for TaskType, StepList in pairs(Steps) do
    for StepId, lt_Common_TS_Step in pairs(StepList) do
      if lt_Common_TS_Step.CurrentState >= _SP.ModuleManager.CurrentModule.SubModules.GameTaskSystem.SubModuleConfig.StepState.Finished and self.TaskStepEvents[StepId] and not self.TaskStepEvents[StepId].Finished then
        self.TaskStepEvents[StepId].Finished = true
        local msg = {
          finish_event = {
            id = self.TaskStepEvents[StepId].ID,
            progress = 1,
            finish = true
          }
        }
        Achievement:OnFinishEventUpdateNtf(msg)
      end
    end
  end
end

return s_UINT_FNW_Task
