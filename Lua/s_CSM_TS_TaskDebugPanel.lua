local s_CSM_TS_TaskDebugPanel = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local Normal_Action = 1
local Post_Action = 2
local Failed_Action = 3
local Post_FailedAction = 4
local ActionKindStrMap = {
  [Normal_Action] = "",
  [Post_Action] = "(Post)",
  [Failed_Action] = "(Fail)",
  [Post_FailedAction] = "(PostFail)"
}

function s_CSM_TS_TaskDebugPanel:OnConstruct()
  self.TaskDebugSaveKey = "\230\137\147\229\188\128\228\187\187\229\138\161debug\232\190\147\229\135\186"
  self.GMDebugConfig = _SP.FileLoaderHelper.LoadJsonFile("GM/DebugConfig.json", "GMSystem", _SP.PathUtil.DirectoryType.Saved) or {}
end

function s_CSM_TS_TaskDebugPanel:OnInitialize()
  self.TaskSystem = self:GetSubModuleOtherSystem("TaskInfoSystem")
end

function s_CSM_TS_TaskDebugPanel:OnUnInitialize()
end

function s_CSM_TS_TaskDebugPanel:OnCoreTick(DeltaTime)
end

function s_CSM_TS_TaskDebugPanel:InitDebugData()
  local TaskNavModule = self:GetOtherSubModule("TaskNavModule")
  if TaskNavModule then
    self.TaskNavSystem = TaskNavModule:GetSubModuleSystem("TaskNavSystem")
  end
  self.SystemFunctionModule = self:GetOtherSubModule("SystemFunctionController")
  self.SwitchController = self.SystemFunctionModule:GetSubModuleSystem("SystemFunctionSwitchController")
  if not self.SwitchController then
    _SP.Logger.LogError("s_CSM_TS_TaskDebugPanel:InitDebugData, SystemFunctionSwitchController is nil")
  end
  self.TaskStateNameMap = {}
  for k, v in pairs(self.SubModuleConfig.TaskState) do
    self.TaskStateNameMap[v] = k
  end
  self.StepStateNameMap = {}
  for k, v in pairs(self.SubModuleConfig.StepState) do
    self.StepStateNameMap[v] = k
  end
  self.ActionStateNameMap = {}
  for k, v in pairs(self.SubModuleConfig.ActionState) do
    self.ActionStateNameMap[v] = k
  end
  self.WorldStateNameMap = {}
  for k, v in pairs(UE.EWorldState) do
    self.WorldStateNameMap[v] = k
  end
  self.ActionTypeNameMap = {}
  for k, v in pairs(self.SubModuleConfig.ActionTypeMap) do
    local ActionNames = _SP.SPUtil.split(v, "_")
    if ActionNames and #ActionNames > 0 then
      local ActionName = ActionNames[#ActionNames]
      self.ActionTypeNameMap[k] = ActionName
    end
  end
  self:ApplyPanelData()
end

function s_CSM_TS_TaskDebugPanel:ApplyPanelData()
end

function s_CSM_TS_TaskDebugPanel:OnStartBtnClick(result)
  self.bStartDebug = result
  if true == result then
    if self.TaskSystem ~= nil then
      self.TaskSystem:OpenTaskDebug(true)
    end
    self.GMDebugConfig[self.TaskDebugSaveKey] = true
    _SP.FileLoaderHelper.SaveJsonFile("GM/DebugConfig.json", self.GMDebugConfig, _SP.PathUtil.DirectoryType.Saved)
  end
end

function s_CSM_TS_TaskDebugPanel:OnCheckLoadingBlock(result)
  self.bCheckLoadingBlock = result
end

function s_CSM_TS_TaskDebugPanel:OnWrite2FileBtnClick(result)
  if self.TaskSystem ~= nil then
    self.TaskSystem:OpenTaskDebug(result)
  end
  self.GMDebugConfig[self.TaskDebugSaveKey] = result
  _SP.FileLoaderHelper.SaveJsonFile("GM/DebugConfig.json", self.GMDebugConfig, _SP.PathUtil.DirectoryType.Saved)
end

function s_CSM_TS_TaskDebugPanel:OnTaskIDInput(Param1)
  if nil == Param1 or "" == Param1 then
    self.CurQueryTaskType = nil
    self.CurQueryTaskID = nil
    return
  end
  local TaskQueryParam = _SP.SPUtil.split(Param1, "#")
  if #TaskQueryParam < 2 then
    return
  end
  self.CurQueryTaskType = tonumber(TaskQueryParam[1])
  self.CurQueryTaskID = tonumber(TaskQueryParam[2])
end

function s_CSM_TS_TaskDebugPanel:OnLogAllTaskClick()
  self:LogAllTask()
end

function s_CSM_TS_TaskDebugPanel:LogAllTaskWithProtect()
  local Ok, Res = xpcall(function()
    self:LogAllTask()
  end, function(...)
    _SP.Logger.LogWarn(...)
  end)
end

function s_CSM_TS_TaskDebugPanel:LogOneTaskWithProtect(TaskType, TaskID)
  local Ok, Res = xpcall(function()
    self:LogOneTask(TaskType, TaskID)
  end, function(...)
    _SP.Logger.LogWarn(...)
  end)
end

function s_CSM_TS_TaskDebugPanel:LogOneTask(TaskType, TaskID)
  if not self.TaskSystem then
    _SP.Logger.LogError("s_CSM_TS_TaskDebugPanel:LogOneTask, TaskSystem is nil")
    return
  end
  self:InitDebugData()
  _SP.Logger.Log("LogOneTask:Start")
  local TaskTypeData = self.TaskSystem.AllTask[TaskType]
  local TaskObject = TaskTypeData and TaskTypeData[TaskID] or nil
  if nil ~= TaskObject then
    local NotInTaskList = {}
    self:LogTask(TaskType, TaskID, TaskObject, NotInTaskList)
    if #NotInTaskList > 0 then
      _SP.Logger.LogFormat("NotInTaskList: %s", table.concat(NotInTaskList, ", "))
    end
  else
    _SP.Logger.LogFormat("LogOneTask: Task not found, TaskType: %s, TaskID: %s", tostring(TaskType), tostring(TaskID))
  end
  if self.TaskNavSystem then
    _SP.Logger.LogFormat("CurTrackTaskID: %s", tostring(self.TaskNavSystem:GetCurTrackTaskID()))
  end
  _SP.Logger.Log("LogOneTask:End")
end

function s_CSM_TS_TaskDebugPanel:LogTask(TaskType, TaskID, TaskObject, NotInTaskList)
  local TaskInfo = self:InitTaskInfo(TaskType, TaskID, true)
  if TaskInfo then
    local Lines = {}
    self:MakeTaskInfoToString(TaskInfo, Lines)
    _SP.Logger.LogFormat([[

=== Task Start ===
%s
=== Task End ===]], table.concat(Lines, "\n"))
  end
  if TaskObject.CurrentState < self.SubModuleConfig.TaskState.InTask then
    NotInTaskList[#NotInTaskList + 1] = TaskID
  end
end

function s_CSM_TS_TaskDebugPanel:LogAllTask()
  if not self.TaskSystem then
    _SP.Logger.LogError("s_CSM_TS_TaskDebugPanel:OnLogAllTaskClick, TaskSystem is nil")
    return
  end
  self:InitDebugData()
  _SP.Logger.Log("LogAllTask:Start")
  local NotInTaskList = {}
  for TaskType, TaskTypeData in pairs(self.TaskSystem.AllTask) do
    for TaskID, TaskObject in pairs(TaskTypeData) do
      self:LogTask(TaskType, TaskID, TaskObject, NotInTaskList)
    end
  end
  _SP.Logger.LogFormat("NotInTaskList: %s", table.concat(NotInTaskList, ", "))
  if self.TaskNavSystem then
    _SP.Logger.LogFormat("CurTrackTaskID: %s", tostring(self.TaskNavSystem:GetCurTrackTaskID()))
  end
  _SP.Logger.Log("LogAllTask:End")
end

function s_CSM_TS_TaskDebugPanel:UpdatePanelData_LoadingBlock()
  local blockTask = {}
  for taskType, taskTable in ipairs(self.TaskSystem.AllTask) do
    for taskID, taskObj in pairs(taskTable) do
      if taskObj.CurrentState < self.SubModuleConfig.TaskState.Ready and blockTask[taskObj.TaskID] == nil then
        blockTask[taskObj.TaskID] = {
          TaskObj = taskObj,
          StepObjList = {}
        }
      end
    end
  end
  for _, blockTaskObj in pairs(blockTask) do
    for stepIdx, stepID in pairs(blockTaskObj.TaskObj.StepList) do
      local stepObj = self.TaskSystem.AllStep[blockTaskObj.TaskObj.TaskType][stepID]
      if nil ~= stepObj and stepObj.CurrentState < self.SubModuleConfig.StepState.Ready then
        blockTaskObj.StepObjList[stepIdx] = {
          StepObj = stepObj,
          ActionObjList = {}
        }
      end
    end
    for _, blockStepInfo in pairs(blockTaskObj.StepObjList) do
      for _, actID in ipairs(blockStepInfo.StepObj.Actions) do
        local actObj = self.TaskSystem.AllAction[blockTaskObj.TaskObj.TaskType][actID]
        if actObj and actObj.CurrentState < self.SubModuleConfig.ActionState.Ready then
          blockStepInfo.ActionObjList[actID] = actObj
        end
      end
      for _, postActID in ipairs(blockStepInfo.StepObj.PostActions) do
        local actObj = self.TaskSystem.AllAction[blockTaskObj.TaskObj.TaskType][postActID]
        if actObj and actObj.CurrentState < self.SubModuleConfig.ActionState.Ready then
          blockStepInfo.ActionObjList[postActID] = actObj
        end
      end
      for _, failedActID in ipairs(blockStepInfo.StepObj.FailedActions) do
        local actObj = self.TaskSystem.AllAction[blockTaskObj.TaskObj.TaskType][failedActID]
        if actObj and actObj.CurrentState < self.SubModuleConfig.ActionState.Ready then
          blockStepInfo.ActionObjList[failedActID] = actObj
        end
      end
      for _, fpActID in ipairs(blockStepInfo.StepObj.FailedPostActions) do
        local actObj = self.TaskSystem.AllAction[blockTaskObj.TaskObj.TaskType][fpActID]
        if actObj and actObj.CurrentState < self.SubModuleConfig.ActionState.Ready then
          blockStepInfo.ActionObjList[fpActID] = actObj
        end
      end
    end
  end
  local errorLineString = {}
  for _, blockInfo in pairs(blockTask) do
    errorLineString[#errorLineString + 1] = string.format("|<_S_Red36_A>TaskID=[%s]</>\n", tostring(blockInfo.TaskObj.TaskID))
    for _, blockStepInfo in pairs(blockInfo.StepObjList) do
      errorLineString[#errorLineString + 1] = string.format("|<Character_Yellow>--StepID=[%s]</>\n", tostring(blockStepInfo.StepObj.StepID))
      local temp = {}
      for _, actObj in pairs(blockStepInfo.ActionObjList) do
        table.insert(temp, actObj.ActionID)
      end
      temp = table.concat(temp, " | ")
      errorLineString[#errorLineString + 1] = string.format("|<S_Blue_28_A>----ActionID=[%s]</>\n", temp)
    end
  end
  self.TextTrackTaskInfo[3] = table.concat(errorLineString, "")
  self:ApplyPanelData()
end

function s_CSM_TS_TaskDebugPanel:UpdatePanelData()
  self.TextFrame[3] = _SP.GEnv.GameFrameNumber
  local CurrentGroup = "None"
  if self.SwitchController and self.SwitchController.CurrentMutexOrBackgroundContext ~= nil then
    CurrentGroup = string.format("%s (%s)", self.SwitchController.CurrentMutexOrBackgroundContext.SystemFunctionGroup, self.SwitchController:GetGroupStateName(self.SwitchController:GetGroupState(self.SwitchController.CurrentMutexOrBackgroundContext.SystemFunctionGroup)))
    if self.SwitchController.CurrentMutexOrBackgroundContext.SystemFunctionGroup == "GameplaySystemDispatcher" then
      local GSDModule = self:GetOtherSubModule("GameplaySystemDispatcher")
      local DispatcherSystem = GSDModule.SubSystems.Dispatcher
      local GameplayHandle = DispatcherSystem._waiting_active_system or DispatcherSystem._current_system or DispatcherSystem._waiting_deactive_system
      local GameplayParamString = GameplayHandle and self:GetParamString(GameplayHandle.ExecuteParams) or ""
      CurrentGroup = string.format("%s [%s%s]", CurrentGroup, GSDModule:GetWaitOrCurrentSystemTypeName(), GameplayParamString)
    end
  end
  self.TextWorldState[3] = string.format("%s, \231\179\187\231\187\159\231\187\132: %s", self.WorldStateNameMap[_SP.WorldStateSystem:GetCurrentWorldState()], CurrentGroup)
  self.bQueryTrackTask = false
  local TaskIDList = {
    self.CurQueryTaskID
  }
  local TaskType = _SP.DataManager.DataEnumTypeConfig.EGameTaskType.QuestMain
  if not TaskIDList[1] then
    if _SP.ModuleManager.CurrentModule.ModuleType == _SP.DataManager.DataEnumTypeConfig.GameLuaModuleType.WantedPoster then
      local WPHUDMod = self:GetOtherSubModule("WantedPosterHUD")
      local TaskNavSys = WPHUDMod:GetSubModuleSystem("TaskNav")
      TaskIDList = TaskNavSys:GetCurTrackTaskList()
      TaskType = _SP.DataManager.DataEnumTypeConfig.EGameTaskType.Wanted
    elseif self.TaskNavSystem then
      TaskIDList[1] = self.TaskNavSystem:GetCurTrackTaskID()
    end
    self.bQueryTrackTask = true
  else
    TaskType = self.CurQueryTaskType
  end
  if TaskIDList[1] then
    local Lines = {}
    for _, TaskID in ipairs(TaskIDList) do
      local TaskInfo = self:InitTaskInfo(TaskType, TaskID, true)
      if TaskInfo then
        self:MakeTaskInfoToString(TaskInfo, Lines)
        if self.bQueryTrackTask and #Lines > 0 then
          Lines[1] = self.TextTrackInfo .. " " .. Lines[1]
        end
      end
    end
    if 0 == #Lines then
      self.TextTrackTaskInfo[3] = "No Task Info"
    else
      self.TextTrackTaskInfo[3] = table.concat(Lines, "\n")
    end
  else
    self.TextTrackTaskInfo[3] = "No Track Task"
  end
  self:ApplyPanelData()
end

function s_CSM_TS_TaskDebugPanel:MakeTaskInfoToString(TaskInfo, Lines)
  Lines[#Lines + 1] = string.format("TaskID: %d, Type: %d (%s)", TaskInfo.TaskID, TaskInfo.TaskType, self:MaskListToString(TaskInfo.States))
  Lines[#Lines + 1] = "\226\128\148\226\128\148\226\128\148\226\128\148\226\128\148\226\128\148\226\128\148\226\128\148\226\128\148\226\128\148\226\128\148\226\128\148\226\128\148\226\128\148\226\128\148\226\128\148\226\128\148\226\128\148\226\128\148"
  if not TaskInfo.CurStep then
    Lines[#Lines + 1] = "No Current Step Info"
    return
  end
  local StepInfoList = {}
  StepInfoList[#StepInfoList + 1] = TaskInfo.CurStep
  local FinishedStepInfoList = {}
  if TaskInfo.Steps then
    for _, StepInfo in ipairs(TaskInfo.Steps) do
      if StepInfo.StepID ~= TaskInfo.CurStep.StepID then
        if StepInfo.States and StepInfo.States[1] == "Finished" then
          FinishedStepInfoList[#FinishedStepInfoList + 1] = StepInfo
        else
          StepInfoList[#StepInfoList + 1] = StepInfo
        end
      end
    end
  end
  for _, StepInfo in ipairs(FinishedStepInfoList) do
    StepInfoList[#StepInfoList + 1] = StepInfo
  end
  for i, StepInfo in ipairs(StepInfoList) do
    if StepInfo.Actions then
      local RollbackStepStr = ""
      if StepInfo.RollbackStep then
        RollbackStepStr = string.format(", RollbackStepID: %d", StepInfo.RollbackStep)
      end
      Lines[#Lines + 1] = string.format("StepID: %d (%s)%s", StepInfo.StepID, self:MaskListToString(StepInfo.States), RollbackStepStr)
      for _, ActionInfo in ipairs(StepInfo.Actions) do
        Lines[#Lines + 1] = string.format("-->ActionID: %d%s, %s, Map:%s, %s (%s)", ActionInfo.ActionID, ActionKindStrMap[ActionInfo.ActionKind], ActionInfo.bSave == true and "\229\173\152\230\161\163" or "\228\184\141\229\173\152\230\161\163", tostring(ActionInfo.MapID), self:MakeActionTypeString(ActionInfo), self:MaskListToString(ActionInfo.States))
      end
      Lines[#Lines + 1] = "\226\128\148\226\128\148\226\128\148\226\128\148\226\128\148\226\128\148\226\128\148\226\128\148\226\128\148\226\128\148\226\128\148\226\128\148\226\128\148\226\128\148\226\128\148\226\128\148\226\128\148\226\128\148\226\128\148"
    end
  end
end

function s_CSM_TS_TaskDebugPanel:MakeActionTypeString(ActionInfo)
  local Str = ""
  if ActionInfo.ObjectName then
    Str = string.format("%s: %s", ActionInfo.ObjectName, self:MaskListToString(ActionInfo.Params))
  end
  if ActionInfo.ServerActionType then
    if "" ~= Str then
      Str = Str .. " | "
    end
    Str = Str .. string.format("%d: %s", ActionInfo.ServerActionType, self:MaskListToString(ActionInfo.ServerParams))
  end
  return Str
end

function s_CSM_TS_TaskDebugPanel:MaskListToString(List)
  if not List then
    return "nil"
  end
  local StrList = {}
  for _, V in ipairs(List) do
    StrList[#StrList + 1] = tostring(V)
  end
  return table.concat(StrList, ", ")
end

function s_CSM_TS_TaskDebugPanel:CreateTaskInfo()
  return {}
end

function s_CSM_TS_TaskDebugPanel:InitTaskInfo(TaskType, TaskID, bAllStep)
  local TaskData = self.TaskSystem:GetTargetTaskLuaObject(TaskType, TaskID)
  if not TaskData then
    return nil
  end
  local OneTaskInfo = self:CreateTaskInfo()
  OneTaskInfo.TaskID = TaskID
  OneTaskInfo.TaskType = TaskType
  OneTaskInfo.States = {}
  OneTaskInfo.States[#OneTaskInfo.States + 1] = self.TaskStateNameMap[TaskData.CurrentState]
  for _, State in ipairs(TaskData.StateQueue) do
    OneTaskInfo.States[#OneTaskInfo.States + 1] = self.TaskStateNameMap[State]
  end
  OneTaskInfo.CurStep = self:InitStepInfo(TaskType, TaskData.CurrentStepID)
  if true == bAllStep then
    OneTaskInfo.Steps = {}
    for StepIndex, StepID in ipairs(TaskData.StepList) do
      OneTaskInfo.Steps[#OneTaskInfo.Steps + 1] = self:InitStepInfo(TaskType, StepID, StepIndex)
    end
  end
  return OneTaskInfo
end

function s_CSM_TS_TaskDebugPanel:InitStepInfo(TaskType, StepID, StepIndex)
  local CurStep = {}
  CurStep.StepID = StepID
  CurStep.StepIndex = StepIndex
  local StepConfig = self.TaskSystem:GetTargetStepConfig(TaskType, StepID)
  CurStep.RollbackStep = StepConfig.rollback_step_when_fail
  local StepObject = self.TaskSystem:GetTargetStepLuaObject(TaskType, StepID)
  if StepObject then
    CurStep.States = {}
    CurStep.States[#CurStep.States + 1] = self.StepStateNameMap[StepObject.CurrentState]
    for _, State in ipairs(StepObject.StateQueue) do
      CurStep.States[#CurStep.States + 1] = self.StepStateNameMap[State]
    end
    CurStep.Actions = {}
    for _, ActionID in ipairs(StepObject.Actions) do
      CurStep.Actions[#CurStep.Actions + 1] = self:InitActionInfo(TaskType, ActionID, Normal_Action)
    end
    for _, ActionID in ipairs(StepObject.PostActions) do
      CurStep.Actions[#CurStep.Actions + 1] = self:InitActionInfo(TaskType, ActionID, Post_Action)
    end
    for _, ActionID in ipairs(StepObject.FailedActions) do
      CurStep.Actions[#CurStep.Actions + 1] = self:InitActionInfo(TaskType, ActionID, Failed_Action)
    end
    for _, ActionID in ipairs(StepObject.FailedPostActions) do
      CurStep.Actions[#CurStep.Actions + 1] = self:InitActionInfo(TaskType, ActionID, Post_FailedAction)
    end
  end
  return CurStep
end

local function FormatNumStr(NumberStr)
  if not NumberStr or "" == NumberStr then
    return NumberStr
  end
  local Num = tonumber(NumberStr)
  if not Num then
    return NumberStr
  end
  local FloorNum = math.floor(Num)
  if Num == FloorNum then
    return FloorNum
  end
  return NumberStr
end

function s_CSM_TS_TaskDebugPanel:InitActionInfo(TaskType, ActionID, ActionKind)
  local OneActionInfo = {}
  OneActionInfo.ActionID = ActionID
  OneActionInfo.ActionKind = ActionKind
  local ActionCfg = self.TaskSystem:GetTargetActionConfig(TaskType, ActionID)
  OneActionInfo.MapID = ActionCfg.MapID
  OneActionInfo.bSave = ActionCfg.server_save == true or ActionCfg.server_target_type ~= nil
  if ActionCfg.target_type then
    OneActionInfo.ObjectName = self.ActionTypeNameMap[ActionCfg.target_type]
    OneActionInfo.Params = {
      [1] = FormatNumStr(ActionCfg.client_param1),
      [2] = FormatNumStr(ActionCfg.client_param2),
      [3] = FormatNumStr(ActionCfg.client_param3)
    }
  end
  if ActionCfg.server_target_type then
    OneActionInfo.ServerActionType = ActionCfg.server_target_type
    OneActionInfo.ServerParams = {
      [1] = FormatNumStr(ActionCfg.server_param1),
      [2] = FormatNumStr(ActionCfg.server_param2),
      [3] = FormatNumStr(ActionCfg.server_param3)
    }
  end
  local ActionObject = self.TaskSystem:GetTargetActionLuaObject(TaskType, ActionID)
  if ActionObject then
    OneActionInfo.States = {}
    OneActionInfo.States[#OneActionInfo.States + 1] = self.ActionStateNameMap[ActionObject.CurrentState]
    for _, State in ipairs(ActionObject.StateQueue) do
      OneActionInfo.States[#OneActionInfo.States + 1] = self.ActionStateNameMap[State]
    end
  end
  return OneActionInfo
end

function s_CSM_TS_TaskDebugPanel:LogTaskCount()
  local TaskTypes = {
    _SP.DataManager.DataEnumTypeConfig.EGameTaskType.QuestMain,
    _SP.DataManager.DataEnumTypeConfig.EGameTaskType.POIQuest
  }
  local TaskTypeCountMap = {}
  local LogString = ""
  for _, TaskType in ipairs(TaskTypes) do
    local TaskTypeData = self.TaskSystem.AllTask[TaskType]
    if TaskTypeData then
      local Count = 0
      for _, _ in pairs(TaskTypeData) do
        Count = Count + 1
      end
      TaskTypeCountMap[TaskType] = Count
      LogString = string.format("%s%s", LogString, string.format("[TaskType: %d, Count: %d]", TaskType, Count))
    else
      TaskTypeCountMap[TaskType] = 0
      LogString = string.format("%s%s", LogString, string.format("[TaskType: %d, Count: %d]", TaskType, 0))
    end
  end
  _SP.Logger.LogFormat("s_CSM_TS_TaskDebugPanel:LogTaskCount %s", LogString)
  return LogString, TaskTypeCountMap
end

function s_CSM_TS_TaskDebugPanel:ParseTable(Table, Depth, TokenMax)
  if Depth < 1 then
    return "table"
  end
  local TokenList
  for Key, Value in pairs(Table) do
    local ValueStr = type(Value)
    local bSkipKey = false
    if "table" == ValueStr then
      for _, SubValue in pairs(Value) do
        if type(SubValue) == "function" then
          bSkipKey = true
          break
        end
      end
      if not bSkipKey then
        ValueStr = self:ParseTable(Value, Depth - 1, TokenMax - 1)
      end
    elseif "function" == ValueStr then
      bSkipKey = true
    else
      ValueStr = tostring(Value)
    end
    if not bSkipKey then
      if nil == TokenList then
        TokenList = {}
      elseif TokenMax <= #TokenList then
        TokenList[#TokenList + 1] = "..."
        break
      end
      local KeyStr = type(Key)
      if "table" ~= KeyStr and "function" ~= KeyStr then
        KeyStr = tostring(Key)
      end
      TokenList[#TokenList + 1] = string.format("%s=%s", KeyStr, ValueStr)
    end
  end
  if nil ~= TokenList then
    return "{" .. table.concat(TokenList, ", ") .. "}"
  else
    return "{}"
  end
end

function s_CSM_TS_TaskDebugPanel:GetParamString(Params)
  if nil == Params then
    return ""
  end
  if type(Params) ~= "table" then
    return tostring(Params)
  end
  local SectionList
  for _, Param in pairs(Params) do
    if nil == SectionList then
      SectionList = {}
    end
    SectionList[#SectionList + 1] = self:ParseTable(Param, 2, 3)
  end
  if nil ~= SectionList then
    return table.concat(SectionList, "\n")
  else
    return ""
  end
end

return s_CSM_TS_TaskDebugPanel
