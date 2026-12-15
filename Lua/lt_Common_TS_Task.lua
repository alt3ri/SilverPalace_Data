local lt_Common_TS_Task = {}
local SubModuleConfig = require("Module/CommonSubModule/SubModule_TaskSystem/SMC_Common_TaskSystem")

function lt_Common_TS_Task:OnConstruct(TaskType, TaskID, TaskConfig, TaskInfo)
  self.bMarkAsDestroy = false
  self.bServerFinished = false
  self.TaskType = TaskType
  self.TaskID = TaskID
  self.TaskConfig = TaskConfig
  self.LoadingType = nil
  self.StepList = TaskConfig.steps
  self.CurrentTaskInfo = TaskInfo
  self.TaskActiveState = TaskInfo.is_activated
  self.CurrentStepInfo = TaskInfo.current_step
  self.CurrentStepID = TaskInfo.current_step.step_id
  self.CurrentServerStepID = TaskInfo.current_step.step_id
  self:InitTaskLocalVar(TaskInfo.local_variables)
  self.CurrentState = SubModuleConfig.TaskState.None
  self.StateQueue = {}
  self.StepIndexMapping = {}
  self:MakeStepIndexMapping()
  self.CurrentStepIndex = self:GetStepIDInTaskIndex(self.CurrentStepID)
  _SP.Logger.LogWithGFrameNumber("lt_Common_TS_Task:OnConstruct TaskID : %s, CurrentStepID : %s, CurrentStepIndex : %s", tostring(self.TaskID), tostring(self.CurrentStepID), tostring(self.CurrentStepIndex))
  if self.CurrentStepIndex < 0 then
    _SP.Logger.LogError("lt_Common_TS_Task:OnConstruct CurrentStepID not in Config, TaskID : %s, CurrentStepID : %s", tostring(self.TaskID), tostring(self.CurrentStepID))
    _SP.UIManager:ShowErrorPanel(string.format("TaskID=%s: Config error, StepID=%s Config not found. Maybe server data and client config are not matching. Please create a new account or contact with Task Designer.", tostring(self.TaskID), tostring(self.CurrentStepID)))
  end
  self.bMarkAsDestroy = false
  self.DestroyReason = SubModuleConfig.DestroyTaskReason.NONE
  self.bNeedFailCountdown = true
  self.PreFailCountdownSec = nil
  self.FailCountdownSec = nil
  self.LastIntCountdownSec = nil
end

function lt_Common_TS_Task:InitializePersistentInfo()
  self.TaskPersistentObjectTable, self.TaskPersistentObjectInfo = self:FindTaskPersistentInfoTable()
end

function lt_Common_TS_Task:FindTaskPersistentInfoTable()
  local persistentData = self.ParentSystem.TaskPersistentData[self.TaskType]
  local ConfigTable = {}
  local ObjectTbl = {}
  self.TaskPersistentIDTable = {}
  if nil ~= persistentData and nil ~= persistentData[self.TaskID] then
    local taskPersistentData = persistentData[self.TaskID]
    for k, v in pairs(taskPersistentData) do
      local StepIndexCheck = true
      local StartStepID = v.StepID_Start
      local EndStepID = v.StepID_End
      local StepIndex_Start = self:GetStepIDInTaskIndex(StartStepID)
      local StepIndex_End = self:GetStepIDInTaskIndex(EndStepID)
      if StepIndex_End < 0 then
        StepIndex_End = StepIndex_Start
      end
      if StepIndex_Start > StepIndex_End then
        StepIndexCheck = false
        _SP.Logger.LogWarn("lt_Common_TS_Task:FindTaskPersistentInfoTable StepID_Start > StepID_End , ID: %s , TaskID : %s , StartStepID : %s , EndStepID : %s , StepIndex_Start : %s , StepIndex_End : %s", tostring(v.ID), tostring(self.TaskID), tostring(StartStepID), tostring(EndStepID), tostring(StepIndex_Start), tostring(StepIndex_End))
      end
      if StepIndex_Start < 0 then
        StepIndexCheck = false
        _SP.Logger.LogWarn("lt_Common_TS_Task:FindTaskPersistentInfoTable StepID_Start < 0 , ID: %s , TaskID : %s , StartStepID : %s , EndStepID : %s", tostring(v.ID), tostring(self.TaskID), tostring(StartStepID), tostring(EndStepID))
      end
      if StepIndexCheck then
        self.TaskPersistentIDTable[v.ID] = v
        ConfigTable[v.Index] = ConfigTable[v.Index] or {}
        for i = StepIndex_Start, StepIndex_End do
          if nil ~= ConfigTable[v.Index][i] then
            _SP.Logger.LogWarn("lt_Common_TS_Task:FindTaskPersistentInfoTable This step have saved object -- ID: %s , TaskID : %s , StartStepID : %s Index : %s, EndStepID : %s Index : %s Saved At Index : %s", tostring(v.ID), self.TaskID, StartStepID, tostring(StepIndex_Start), EndStepID, tostring(StepIndex_End), tostring(i))
          end
          if nil == ConfigTable[v.Index][i] then
            ConfigTable[v.Index][i] = v
          elseif tonumber(ConfigTable[v.Index][i].ID or 0) <= tonumber(v.ID or 0) then
            ConfigTable[v.Index][i] = v
          end
        end
        ObjectTbl[v.Index] = {
          Index = v.Index,
          bHaveCreated = false,
          CurrentState = -1
        }
      end
    end
  end
  return ConfigTable, ObjectTbl
end

function lt_Common_TS_Task:GetTaskPersistConfigByID(PersistentTableID)
  if self.TaskPersistentIDTable == nil then
    return nil
  end
  return self.TaskPersistentIDTable[PersistentTableID]
end

function lt_Common_TS_Task:SetCurrentStepID(CurrentStepID)
  local newStepIdx = self:GetStepIDInTaskIndex(CurrentStepID)
  if newStepIdx > self.CurrentStepIndex then
    self.CurrentStepID = CurrentStepID
    self.CurrentStepIndex = newStepIdx
    _SP.Logger.LogWithGFrameNumber("s_Common_TS_TaskInfoSystem:SetCurrentStepID = %s", tostring(CurrentStepID))
  end
end

function lt_Common_TS_Task:MakeStepIndexMapping()
  for idx, stepID in pairs(self.StepList) do
    self.StepIndexMapping[stepID] = idx
  end
end

function lt_Common_TS_Task:GetStepIDInTaskIndex(StepID)
  if self.StepIndexMapping[StepID] ~= nil then
    return self.StepIndexMapping[StepID]
  end
  return -1
end

function lt_Common_TS_Task:GetNextStepID()
  local NextIndex = self.CurrentStepIndex + 1
  if self.StepList[NextIndex] then
    return self.StepList[NextIndex]
  end
  return nil
end

function lt_Common_TS_Task:SetFailCountdownTime(Sec)
  self.PreFailCountdownSec = self.FailCountdownSec
  self.FailCountdownSec = Sec
  local IntSec = math.max(math.ceil(Sec), 0)
  if self.PreFailCountdownSec == nil then
    self.ParentSystem.MultiCastDelegate_OnTaskFailCountdownStart:Broadcast(self.TaskType, self.TaskID, IntSec)
    _SP.Logger.LogWithGFrameNumber("lt_Common_TS_Task:SetFailCountdownTime Start TaskID: %s, FailCountdownSec: %s", tostring(self.TaskID), tostring(IntSec))
  end
  if IntSec <= 0 then
    self.ParentSystem.MultiCastDelegate_OnTaskFailCountdownEnd:Broadcast(self.TaskType, self.TaskID)
    _SP.Logger.LogWithGFrameNumber("lt_Common_TS_Task:SetFailCountdownTime End TaskID: %s, FailCountdownSec: %s", tostring(self.TaskID), tostring(IntSec))
  elseif self.LastIntCountdownSec ~= IntSec then
    self.LastIntCountdownSec = IntSec
    self.ParentSystem.MultiCastDelegate_OnTaskFailCountdownUpdate:Broadcast(self.TaskType, self.TaskID, IntSec)
    if self.ParentSystem.ParentSubModule.bEnableDebug then
      _SP.Logger.LogWithGFrameNumber("lt_Common_TS_Task:SetFailCountdownTime Update TaskID: %s, FailCountdownSec: %s", tostring(self.TaskID), tostring(IntSec))
    end
  end
end

function lt_Common_TS_Task:IsNeedFailCountdown()
  return self.bNeedFailCountdown
end

function lt_Common_TS_Task:SetNeedFailCountdown(bNeed)
  self.bNeedFailCountdown = bNeed
end

function lt_Common_TS_Task:GetFailCountdownTime()
  return self.FailCountdownSec
end

function lt_Common_TS_Task:InitTaskLocalVar(server_Var)
  self.LocalVars = {}
  if nil == server_Var then
    return
  end
  for _, varInfo in ipairs(server_Var) do
    self.LocalVars[varInfo.var_id] = varInfo.value
  end
end

function lt_Common_TS_Task:GetTaskLocalVar(varID)
  return self.LocalVars[varID]
end

function lt_Common_TS_Task:SetTaskLocalVar(varID, value)
  _SP.Logger.LogWithGFrameNumber(string.format("lt_Common_TS_Task:SetTaskLocalVar task[%d] var[%d] value[%d]", self.TaskID, varID, value))
  self.LocalVars[varID] = value
end

function lt_Common_TS_Task:OnUnInitialize()
end

return lt_Common_TS_Task
