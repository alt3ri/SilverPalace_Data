local s_Common_TS_TaskInfoSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/SMC_Common_TaskSystem"):New()
local ProtoCommMacroEnum = require("Global.GlobalSystem.NetWorkManager.ProtoCommMacroEnum")
local TaskInfoUtil = require("Module/CommonSubModule/SubModule_TaskSystem/Util/TaskInfoUtil")
local EGameTaskType = _SP.DataManager.DataEnumTypeConfig.EGameTaskType
local ActionState = SubModuleConfig.ActionState
local CurrentAction_Checker, Reason_Checker, Boolean_Checker, ActionConfig_Checker
local ActionTickCount = 0
local MaxActionTickCount = 30
local ActionTickMakeCount = 0
local MaxActionTickMake = 10
local StepTickMakeCount = 0
local MaxStepTickMake = 5
local StepTickCount = 0
local MaxStepTickCount = 15
local TaskTickCount = 0
local MaxTaskTickCount = 5

function s_Common_TS_TaskInfoSystem:OnConstruct()
  self.DebugTask = true
  self.POIRangeMgr = self.SubModuleConfig.POIRangeMgr.New()
  self.NearPOITaskMap = {}
  self.FastPOITaskMap = {}
  self.POIRangeCheckTimer = 0
  self.bActiveFinished = false
  self.TaskSystemEnable = true
  self.TaskShutdownFinished = false
  self.UnloadTasks = {
    {},
    {},
    {},
    {}
  }
  self.AllTask = {
    {},
    {},
    {},
    {}
  }
  self.AllStep = {
    {},
    {},
    {},
    {}
  }
  self.AllAction = {
    {},
    {},
    {},
    {}
  }
  self.AllFinishedTask = {
    {},
    {},
    {},
    {}
  }
  self.ActionClassName = {}
  self.DLink_InDestroyTaskList = _SP.DeclarationUtil.LuaDoublyLinkedList()
  self.DLink_InDestroyStepList = _SP.DeclarationUtil.LuaDoublyLinkedList()
  self.DLink_InDestroyActionList = _SP.DeclarationUtil.LuaDoublyLinkedList()
  self.bIsInPreLoadTask = true
  self.InNavTaskID = 0
  self.bHaveGetTaskList = false
  self.TickManager = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/ModuleSystem/lt_Common_TS_TickManager"):New()
  self.TimeoutWatcher = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/ModuleSystem/lt_Common_TS_ActionTimeoutWatcher"):New()
  self.TaskSysPoolMgr = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/ModuleSystem/lt_Common_TS_PoolManager"):New()
  self.TaskSysPoolMgr:Register(SubModuleConfig.TaskClassName, SubModuleConfig.TaskLuaTablePath, SubModuleConfig.PoolTaskMax)
  self.TaskSysPoolMgr:Register(SubModuleConfig.StepClassName, SubModuleConfig.StepLuaTablePath, SubModuleConfig.PoolStepMax)
  self.TaskSysPoolMgr:Register(SubModuleConfig.ActionClassName, SubModuleConfig.ActionLuaTablePath, SubModuleConfig.PoolActionMax)
  self.AllPreStartTaskInfoList = {
    {},
    {},
    {},
    {}
  }
  self.bIsInSettlement = false
  self.TaskInfoSystemLoadMode = self.SubModuleConfig.TaskInfoSystemLoadMode.Normal
  MaxActionTickCount = 9999
  MaxActionTickMake = 9999
  MaxStepTickMake = 9999
  MaxStepTickCount = 9999
  MaxTaskTickCount = 9999
  self.MultiCastDelegate_OnTaskStateChange = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.MultiCastDelegate_OnStepStateChange = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.MultiCastDelegate_OnActionStateChange = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.MultiCastDelegate_OnGetTaskList = _SP.DeclarationUtil.LuaMultiCastDelegate()
  local TaskPriorityGroup = SubModuleConfig.TaskPriorityGroup
  self.TaskPriorityGroupOrder = {
    TaskPriorityGroup.QuestMain,
    TaskPriorityGroup.Other,
    TaskPriorityGroup.NewTask,
    TaskPriorityGroup.NewTaskSlow
  }
  self.TaskTypeOrder = {
    EGameTaskType.QuestMain,
    EGameTaskType.POIQuest,
    EGameTaskType.Wanted,
    EGameTaskType.DailyTask
  }
  self.TaskPriorityGroups = {}
  for _, PriorityGroup in ipairs(self.TaskPriorityGroupOrder) do
    self.TaskPriorityGroups[PriorityGroup] = {}
    for _, TaskType in ipairs(self.TaskTypeOrder) do
      self:GetOrCreateTaskTypeStateLists(PriorityGroup, TaskType)
    end
  end
  self.World2NotLoadActionIDs = {}
  self.World2NotLoadPersistTasks = {}
  self.TaskWorldsMap = {}
  self.Queue_NeedMakeStep = _SP.BaseType.LuaQueue:new()
  self.Queue_NeedMakeAction = _SP.BaseType.LuaQueue:new()
  self.Pool_StepTemp = _SP.BaseType.SimpleObjectPool:new({
    TaskType = nil,
    TaskID = nil,
    StepID = nil
  })
  self.Pool_DestroyActionTemp = _SP.BaseType.SimpleObjectPool:new({
    TaskType = nil,
    StepID = nil,
    DestroyReason = nil
  })
  self.Pool_ActionTemp = _SP.BaseType.SimpleObjectPool:new({
    TaskType = nil,
    TaskID = nil,
    StepID = nil,
    ActionID = nil,
    ActionType = nil
  })
  self.MultiCastDelegate_OnTaskPreDestroy = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.MultiCastDelegate_OnTaskDestroy = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.MultiCastDelegate_OnTaskFinished = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.MultiCastDelegate_OnTaskStart = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.MultiCastDelegate_OnTaskSuccess = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.MultiCastDelegate_OnTaskFailed = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.MultiCastDelegate_OnTaskDeleted = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.MultiCastDelegate_OnTaskReset = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.MultiCastDelegate_OnUnloadTaskStart = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.MultiCastDelegate_OnTaskFailCountdownStart = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.MultiCastDelegate_OnTaskFailCountdownUpdate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.MultiCastDelegate_OnTaskFailCountdownEnd = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.MultiCastDelegate_OnActionStart = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.MultiCastDelegate_OnActionFinished = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.MultiCastDelegate_OnActionSettlement = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.MultiCastDelegate_OnActionUpdate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.MultiCastDelegate_OnActionDeleted = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.MultiCastDelegate_OnStepStart = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.MultiCastDelegate_OnStepFinished = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.MultiCastDelegate_OnStepFailed = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.MultiCastDelegate_OnStepDeleted = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.MultiCastDelegate_OnTaskPersistentCreate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.MultiCastDelegate_OnTaskPersistentDestroy = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.NetHandler_TaskList = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_RES_TASK_LIST.cmd, self, self.OnGetTaskList)
  self.NetHandler_TaskList_TaskProgressNtf = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_NTF_TASK_PROGRESS_UPDATE.cmd, self, self.OnGetTaskProgressNtf)
  self.NetHandler_TaskList_ActionUpdate = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_TASK_ACTION_UPDATE.cmd, self, self.OnReceiveActionUpdate)
  self.NetHandler_TaskActivateRsp = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_TASK_ACTIVATE_RSP.cmd, self, self.OnReceiveTaskActivateRsp)
  self.NetHandler_TaskResetRsp = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_TASK_RESET_RSP.cmd, self, self.OnReceiveTaskResetRsp)
  self.IsDisConnected = false
  self.IsRebuildTask = false
  self.ResumeAccTime = 0
  self.PauseAccTime = 0
  self.ResumeMaxTime = 10
  self.PauseDestroyMaxTime = 4
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.NetHandler_NetDisConnected = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.DisConnected, self, self.onDisConnected)
  self.NetHandler_NetEstablished = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.onEstablished)
  self.TaskUpdateTypeNameMap = {}
  for Name, ID in pairs(ProtoCommMacroEnum.EnmTaskActionUpdateType) do
    self.TaskUpdateTypeNameMap[ID] = Name
  end
  self:InitActionHandlers()
  self:FormatTaskPersistentInfo()
end

function s_Common_TS_TaskInfoSystem:OnInitializeNetworkData(WaitingList)
  self.TaskDebugSys = self:GetSubModuleOtherSystem("TaskDebugPanel")
  self.bRecordRoleEffective = nil
  self.SystemStateObserver = self:GetOtherSubModule("SystemStateObserver")
  self.RoleManagerModule = _SP.ModuleManager:GetSubModule("RoleManager")
  self.TaskNav = self:GetOtherSubModule("TaskNavModule")
  self.WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
  if nil == self.WorldRegionModule then
  end
  self.POITaskModule = self:GetOtherSubModule("POITaskModule")
  self:InitLevelActionPool()
  if _SP.NetWork:IsNetMode() then
    self:RequestTaskListInfo(WaitingList)
  end
end

function s_Common_TS_TaskInfoSystem:OnInitialize(WaitingList)
  if _SP.NetWork:IsNetMode() then
    self.WaitingListHandle_Initialize = WaitingList:RegisterWaitingList(self.ParentSubModule.SubModulePath .. tostring("TaskInfoSystem"))
    self:DisableMaxTickCount()
  end
end

function s_Common_TS_TaskInfoSystem:InitLevelActionPool()
  local function formatLAName(path)
    local splitArray = _SP.SPUtil.split(path, "/")
    
    return splitArray[#splitArray]
  end
  
  for classID, classPathName in pairs(self.SubModuleConfig.ActionTypeMap) do
    self.ActionClassName[classID] = formatLAName(classPathName)
    self.TaskSysPoolMgr:Register(self.ActionClassName[classID], classPathName, SubModuleConfig.Pool_LA_Max)
  end
end

function s_Common_TS_TaskInfoSystem:GetLevelActionName(classID)
  if self.ActionClassName[classID] then
    return self.ActionClassName[classID]
  end
  return self.ActionClassName[SubModuleConfig.DefaultActionType]
end

function s_Common_TS_TaskInfoSystem:OnClear(WaitingList)
  self:PreDestroyAllTask(self.SubModuleConfig.DestroyTaskReason.DestroyAll)
end

function s_Common_TS_TaskInfoSystem:OnUnInitialize()
  if self.NetHandler_TaskList ~= nil then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandler_TaskList)
    self.NetHandler_TaskList = nil
  end
  if nil ~= self.NetHandler_TaskList_TaskProgressNtf then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandler_TaskList_TaskProgressNtf)
    self.NetHandler_TaskList_TaskProgressNtf = nil
  end
  if nil ~= self.NetHandler_TaskList_ActionUpdate then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandler_TaskList_ActionUpdate)
    self.NetHandler_TaskList_ActionUpdate = nil
  end
  if nil ~= self.NetHandler_TaskActivateRsp then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandler_TaskActivateRsp)
    self.NetHandler_TaskActivateRsp = nil
  end
  if nil ~= self.NetHandler_TaskResetRsp then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandler_TaskResetRsp)
    self.NetHandler_TaskResetRsp = nil
  end
  if self.NetHandler_NetDisConnected then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandler_NetDisConnected)
    self.NetHandler_NetDisConnected = nil
  end
  if self.NetHandler_NetEstablished then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandler_NetEstablished)
    self.NetHandler_NetEstablished = nil
  end
  if nil ~= self.DelegateHandle_SwitchStateChange then
    _SP.SceneManager.OnMainLevelSwitchStateChange:UnRegister(self.DelegateHandle_SwitchStateChange)
    self.DelegateHandle_SwitchStateChange = nil
  end
  self.World2NotLoadActionIDs = {}
  self.World2NotLoadPersistTasks = {}
  self.TaskWorldsMap = {}
  self.ActionClassName = {}
  self.TaskSysPoolMgr:ClearAllPool()
end

function s_Common_TS_TaskInfoSystem:PreDestroyAllTask(DestroyReason)
  self.World2NotLoadActionIDs = {}
  self.World2NotLoadPersistTasks = {}
  self.TaskWorldsMap = {}
  for TaskType, TaskList in pairs(self.AllTask) do
    for TaskID, TaskObject in pairs(TaskList) do
      self:PreDestroyTargetTask(TaskType, TaskID, DestroyReason)
    end
  end
end

function s_Common_TS_TaskInfoSystem:PreDestroyTargetTask(TaskType, TaskID, DestroyReason)
  local TaskLuaObject = self:GetTargetTaskLuaObject(TaskType, TaskID)
  if not TaskLuaObject then
    _SP.Logger.LogError("s_Common_TS_TaskInfoSystem:PreDestroyTargetTask TaskLuaObject is nil, TaskType : %s TaskID : %s DestroyReason : %s", tostring(TaskType), tostring(TaskID), tostring(DestroyReason))
    return
  end
  if not DestroyReason then
    _SP.Logger.LogError("s_Common_TS_TaskInfoSystem:PreDestroyTargetTask DestroyReason is nil, TaskType : %s TaskID : %s", tostring(TaskType), tostring(TaskID))
    return
  end
  if TaskLuaObject.DestroyReason == DestroyReason then
    return
  end
  if TaskLuaObject.DestroyReason and DestroyReason < TaskLuaObject.DestroyReason then
    _SP.Logger.LogWithGFrameNumber("s_Common_TS_TaskInfoSystem:PreDestroyTargetTask DestroyReason repeat, TaskType : %s TaskID : %s DestroyReason : %s, TaskLuaObject.DestroyReason : %s", tostring(TaskType), tostring(TaskID), tostring(DestroyReason), tostring(TaskLuaObject.DestroyReason))
    return
  end
  if TaskLuaObject.DestroyReason and DestroyReason > TaskLuaObject.DestroyReason then
    _SP.Logger.LogWithGFrameNumber("s_Common_TS_TaskInfoSystem:PreDestroyTargetTask DestroyReason renew, TaskType : %s TaskID : %s DestroyReason : %s, TaskLuaObject.DestroyReason : %s", tostring(TaskType), tostring(TaskID), tostring(DestroyReason), tostring(TaskLuaObject.DestroyReason))
  end
  TaskLuaObject.DestroyReason = DestroyReason
  _SP.Logger.LogWithGFrameNumber("s_Common_TS_TaskInfoSystem:PreDestroyTargetTask TaskType : %s TaskID : %s DestroyReason : %s bMarkAsDestroy : %s", tostring(TaskType), tostring(TaskID), tostring(DestroyReason), tostring(TaskLuaObject.bMarkAsDestroy))
  if TaskLuaObject.bMarkAsDestroy ~= true then
    TaskLuaObject:OnUnInitialize()
    TaskLuaObject.StateQueue = {}
    TaskLuaObject.bMarkAsDestroy = true
    self:AppendTaskStateStack(TaskType, TaskID, self.SubModuleConfig.TaskState.PreDestroy)
  end
  for i = 1, #TaskLuaObject.StepList do
    local StepID = TaskLuaObject.StepList[i]
    local StepLuaObject = self:GetTargetStepLuaObject(TaskType, StepID)
    if StepLuaObject then
      self:PreDestroyTargetStep(TaskType, StepID, DestroyReason)
    end
  end
  self.MultiCastDelegate_OnTaskPreDestroy:Broadcast(TaskType, TaskID)
  self:RemoveNotLoadPersistTask(TaskType, TaskID)
end

function s_Common_TS_TaskInfoSystem:NotifyEditorPersistentObjectState(TaskObject, PersistentObjectIndex)
  local NotifySystem = self:GetSubModuleOtherSystem("TaskEditorNotify")
  if nil == NotifySystem or nil == TaskObject or nil == PersistentObjectIndex then
    return
  end
  local Info = TaskObject.TaskPersistentObjectInfo and TaskObject.TaskPersistentObjectInfo[PersistentObjectIndex]
  if nil == Info then
    return
  end
  NotifySystem:NotifyPersistentObjectChanged(TaskObject.TaskType, TaskObject.TaskID, PersistentObjectIndex, Info.bHaveCreated == true, Info.CurrentState)
end

function s_Common_TS_TaskInfoSystem:ClearTaskPersistentObject(TaskLuaObject, DestroyReason)
  local TaskPersistentObjectTable = TaskLuaObject.TaskPersistentObjectTable
  local TaskPersistentObjectInfo = TaskLuaObject.TaskPersistentObjectInfo
  for k, v in pairs(TaskPersistentObjectInfo) do
    if v.bHaveCreated == true then
      local ConfigTbl = TaskPersistentObjectTable[k]
      if nil ~= ConfigTbl then
        local ConfigRow = ConfigTbl[TaskLuaObject.CurrentStepIndex]
        if ConfigRow then
          local ObjectInstanceID = self:MakeInstanceIDByPersistData(ConfigRow)
          local TargetState = ConfigRow.StartState
          local CurrentState = v.CurrentState
          self.MultiCastDelegate_OnTaskPersistentDestroy:Broadcast(ConfigRow, DestroyReason)
        end
        TaskLuaObject.TaskPersistentObjectInfo[k].bHaveCreated = false
        self:NotifyEditorPersistentObjectState(TaskLuaObject, k)
      end
    end
  end
end

function s_Common_TS_TaskInfoSystem:PreDestroyTargetStep(TaskType, StepID, DestroyReason)
  local StepLuaObject = self:GetTargetStepLuaObject(TaskType, StepID)
  if nil == StepLuaObject then
    _SP.Logger.LogError("s_Common_TS_TaskInfoSystem:PreDestroyTargetStep StepLuaObject is nil, TaskType : %s StepID : %s DestroyReason : %s", tostring(TaskType), tostring(StepID), tostring(DestroyReason))
    return
  end
  local TaskLuaObject = self:GetTargetTaskLuaObject(TaskType, StepLuaObject.ParentTaskID)
  if nil == TaskLuaObject then
    _SP.Logger.LogError("s_Common_TS_TaskInfoSystem:PreDestroyTargetStep TaskLuaObject is nil, TaskType : %s StepID : %s DestroyReason : %s", tostring(TaskType), tostring(StepID), tostring(DestroyReason))
    return
  end
  if not DestroyReason then
    _SP.Logger.LogError("s_Common_TS_TaskInfoSystem:PreDestroyTargetStep DestroyReason is nil, TaskType : %s StepID : %s", tostring(TaskType), tostring(StepID))
    return
  end
  if StepLuaObject.DestroyReason == DestroyReason then
    return
  end
  if StepLuaObject.DestroyReason and DestroyReason < StepLuaObject.DestroyReason then
    _SP.Logger.LogWithGFrameNumber("s_Common_TS_TaskInfoSystem:PreDestroyTargetStep DestroyReason repeat, TaskType : %s StepID : %s DestroyReason : %s, StepLuaObject.DestroyReason : %s", tostring(TaskType), tostring(StepID), tostring(DestroyReason), tostring(StepLuaObject.DestroyReason))
    return
  end
  if StepLuaObject.DestroyReason and DestroyReason > StepLuaObject.DestroyReason then
    _SP.Logger.LogWithGFrameNumber("s_Common_TS_TaskInfoSystem:PreDestroyTargetStep DestroyReason renew, TaskType : %s StepID : %s DestroyReason : %s, StepLuaObject.DestroyReason : %s", tostring(TaskType), tostring(StepID), tostring(DestroyReason), tostring(StepLuaObject.DestroyReason))
  end
  StepLuaObject.DestroyReason = DestroyReason
  _SP.Logger.LogWithGFrameNumber("s_Common_TS_TaskInfoSystem:PreDestroyTargetStep TaskType : %s StepID : %s DestroyReason : %s bMarkAsDestroy : %s", tostring(TaskType), tostring(StepID), tostring(DestroyReason), tostring(StepLuaObject.bMarkAsDestroy))
  if StepLuaObject.bMarkAsDestroy ~= true then
    StepLuaObject:OnUnInitialize()
    StepLuaObject.bMarkAsDestroy = true
    StepLuaObject.StateQueue = {}
    self:AppendStepStateStack(TaskType, StepID, self.SubModuleConfig.StepState.PreDestroy)
  end
  local Config = self:GetTargetStepConfig(TaskType, StepID)
  if nil ~= Config.actions then
    for i = 1, #Config.actions do
      local ActionID = StepLuaObject.Actions[i]
      self:PreDestroyTargetAction(TaskType, ActionID, DestroyReason)
    end
  else
    self:WarningOrErrorPanel("s_Common_TS_TaskInfoSystem:PreDestroyTargetStep StepID : %s actions is nil TaskType : %s", tostring(StepID), tostring(TaskType))
  end
  local bDestroyPostAction = false
  if DestroyReason ~= SubModuleConfig.DestroyTaskReason.Finished then
    bDestroyPostAction = true
  end
  if true == bDestroyPostAction then
    if nil ~= Config.post_id then
      for i = 1, #Config.post_id do
        local PostActionID = StepLuaObject.PostActions[i]
        self:PreDestroyTargetAction(TaskType, PostActionID, DestroyReason)
      end
    end
  else
    _SP.Logger.LogWithGFrameNumber("s_Common_TS_TaskInfoSystem:PreDestroyTargetStep PostAction not destroy StepID : %s TaskType : %s DestroyReason : %s", tostring(StepID), tostring(TaskType), tostring(DestroyReason))
  end
  if DestroyReason == SubModuleConfig.DestroyTaskReason.Failed and TaskLuaObject.CurrentStepID == StepID then
    if #StepLuaObject.FailedPostActions > 0 then
      for i = 1, #StepLuaObject.FailedPostActions do
        self:AppendActionStateStack(TaskType, StepLuaObject.FailedPostActions[i], SubModuleConfig.ActionState.InLevelAction)
      end
    end
  elseif #StepLuaObject.FailedPostActions > 0 then
    for i = 1, #StepLuaObject.FailedPostActions do
      self:PreDestroyTargetAction(TaskType, StepLuaObject.FailedPostActions[i], DestroyReason)
    end
  end
  if nil ~= Config.fail_action then
    local FailedActions = Config.fail_action
    for i = 1, #FailedActions do
      local FailedActionID = StepLuaObject.FailedActions[i]
      self:PreDestroyTargetAction(TaskType, FailedActionID, DestroyReason)
    end
  end
end

function s_Common_TS_TaskInfoSystem:PreDestroyTargetAction(TaskType, ActionID, DestroyReason)
  local ActionLuaObject = self:GetTargetActionLuaObject(TaskType, ActionID)
  if nil == ActionLuaObject then
    return
  end
  if not DestroyReason then
    _SP.Logger.LogError("s_Common_TS_TaskInfoSystem:PreDestroyTargetAction DestroyReason is nil, TaskType : %s ActionID : %s", tostring(TaskType), tostring(ActionID))
    return
  end
  if ActionLuaObject.DestroyReason == DestroyReason then
    return
  end
  if ActionLuaObject.DestroyReason and DestroyReason < ActionLuaObject.DestroyReason then
    _SP.Logger.LogWithGFrameNumber("s_Common_TS_TaskInfoSystem:PreDestroyTargetAction DestroyReason repeat, TaskType : %s ActionID : %s DestroyReason : %s, ActionLuaObject.DestroyReason : %s", tostring(TaskType), tostring(ActionID), tostring(DestroyReason), tostring(ActionLuaObject.DestroyReason))
    return
  end
  if ActionLuaObject.DestroyReason and DestroyReason > ActionLuaObject.DestroyReason then
    _SP.Logger.LogWithGFrameNumber("s_Common_TS_TaskInfoSystem:PreDestroyTargetAction DestroyReason renew, TaskType : %s ActionID : %s DestroyReason : %s, ActionLuaObject.DestroyReason : %s", tostring(TaskType), tostring(ActionID), tostring(DestroyReason), tostring(ActionLuaObject.DestroyReason))
  end
  ActionLuaObject.DestroyReason = DestroyReason
  _SP.Logger.LogWithGFrameNumber("s_Common_TS_TaskInfoSystem:PreDestroyTargetAction TaskType : %s ActionID : %s DestroyReason : %s", tostring(TaskType), tostring(ActionID), tostring(DestroyReason))
  if ActionLuaObject.bMarkAsDestroy ~= true then
    ActionLuaObject:OnUnInitialize()
    ActionLuaObject.bMarkAsDestroy = true
    ActionLuaObject.StateQueue = {}
  end
  self:RemoveNotLoadActionFromWorld(ActionLuaObject.ActionConfig.MapID, ActionID)
  self.TaskSysPoolMgr:RecyclePoolObject(self:GetLevelActionName(ActionLuaObject.ActionTypeID), ActionLuaObject:GetActionIns())
  self:AppendActionStateStack(TaskType, ActionID, self.SubModuleConfig.ActionState.PreDestroy)
end

function s_Common_TS_TaskInfoSystem:onDisConnected()
  _SP.Logger.LogWithGFrameNumber("s_Common_TS_TaskInfoSystem:onDisConnected")
  self.IsDisConnected = true
  if self.WorldRegionModule ~= nil then
    self.WorldRegionModule:RegisterConditionForTravel(self, self.OnTravelConditionCallback)
  end
end

function s_Common_TS_TaskInfoSystem:OnTravelConditionCallback(TravelConditionWaitingList)
  if self.WaitingListHandle_Reconnect then
    return
  end
  self.WaitingListHandle_Reconnect = TravelConditionWaitingList:RegisterWaitingList("TaskSystem_Reconnect")
  _SP.Logger.LogWithGFrameNumber("s_Common_TS_TaskInfoSystem:OnTravelConditionCallback")
end

function s_Common_TS_TaskInfoSystem:onEstablished()
  _SP.Logger.LogWithGFrameNumber("s_Common_TS_TaskInfoSystem:onEstablished")
  if self.IsDisConnected then
    self.IsDisConnected = false
    for TaskType, ActionList in pairs(self.AllAction) do
      for ActionID, ActionObject in pairs(ActionList) do
        if ActionObject.CurrentState == self.SubModuleConfig.ActionState.Settlement then
          self:Req_ChangeActionImmediately(TaskType, ActionID)
        end
      end
    end
  end
end

function s_Common_TS_TaskInfoSystem:OnReceiveActionUpdate(ActionUpdateInfo)
  local ActionID = ActionUpdateInfo.action_id
  local Progress = ActionUpdateInfo.progress
  local TaskType = ActionUpdateInfo.task_type
  local MaxProgress = ActionUpdateInfo.max_progress or 1
  if 0 ~= ActionUpdateInfo.result then
    _SP.Logger.Log("s_Common_TS_TaskInfoSystem:OnReceiveActionUpdate Warning[%s] ActionID : %s,Progress : %s TaskType : %s", tostring(ActionUpdateInfo.result), tostring(ActionID), tostring(Progress), tostring(TaskType))
  end
  _SP.Logger.LogWithGFrameNumber("s_Common_TS_TaskInfoSystem:OnReceiveActionUpdate ActionID : %s,Progress : %s TaskType : %s", tostring(ActionID), tostring(Progress), tostring(TaskType))
  self.bIsInSettlement = false
  if Progress >= MaxProgress and self.TaskSystemEnable then
    self:OnSettlementAction(TaskType, ActionID)
  end
  self.MultiCastDelegate_OnActionUpdate:Broadcast(TaskType, ActionID, Progress, MaxProgress)
end

function s_Common_TS_TaskInfoSystem:OnSettlementAction(TaskType, ActionID)
  local ActionLuaObject = self:GetTargetActionLuaObject(TaskType, ActionID)
  if nil == ActionLuaObject then
    _SP.Logger.LogWithGFrameNumber("s_Common_TS_TaskInfoSystem:OnSettlementAction ActionID : %s,Progress : %s TaskType : %s ActionLuaObject is nil", tostring(ActionID), tostring(Progress), tostring(TaskType))
    return
  end
  if ActionLuaObject.ActionType == SubModuleConfig.ActionType.PostAction then
    _SP.Logger.LogWarn("s_Common_TS_TaskInfoSystem:OnSettlementAction ActionID : %s,Progress : %s TaskType : %s ActionType : %s", tostring(ActionID), tostring(Progress), tostring(TaskType), tostring(ActionLuaObject.ActionType))
    return
  end
  _SP.Logger.LogWithGFrameNumber("s_Common_TS_TaskInfoSystem:OnSettlementAction ActionID [%s]", tostring(ActionID))
  if ActionLuaObject.ActionTypeID == self.SubModuleConfig.DefaultActionType then
    _SP.Logger.LogWithGFrameNumber("s_Common_TS_TaskInfoSystem:OnSettlementDefaultAction ActionID [%s]", tostring(ActionID))
    self:AppendActionStateStack(TaskType, ActionID, SubModuleConfig.ActionState.Finished)
    self:AppendActionStateStack(TaskType, ActionID, SubModuleConfig.ActionState.Settlement)
    self:AppendActionStateStack(TaskType, ActionID, SubModuleConfig.ActionState.SettlementFinish)
  elseif ActionLuaObject.CurrentState == SubModuleConfig.ActionState.Settlement then
    self:AppendActionStateStack(TaskType, ActionID, SubModuleConfig.ActionState.SettlementFinish)
  elseif ActionLuaObject.CurrentState == SubModuleConfig.ActionState.InLevelAction then
    self:AppendActionStateStack(TaskType, ActionID, SubModuleConfig.ActionState.Settlement)
    self:AppendActionStateStack(TaskType, ActionID, SubModuleConfig.ActionState.SettlementFinish)
  end
end

function s_Common_TS_TaskInfoSystem:OnSettlementDefaultTypeAction(TaskType, ServerActions)
  for _, serverActInfo in ipairs(ServerActions) do
    local actObj = self:GetTargetActionLuaObject(TaskType, serverActInfo.action_id)
    if actObj and actObj.ActionTypeID == self.SubModuleConfig.DefaultActionType and serverActInfo.progress > 0 then
      self:OnSettlementAction(TaskType, serverActInfo.action_id)
    end
  end
end

function s_Common_TS_TaskInfoSystem:OnActive(WaitingList)
  self:StartAllTask()
  self:DisableMaxTickCount()
  self:AdvanceTaskExecute()
  self:EnableMaxTickCount()
  self.bActiveFinished = true
end

function s_Common_TS_TaskInfoSystem:AdvanceTaskExecute()
  self:OnCoreTick(0)
  self:OnCoreTick(0)
  self:OnCoreTick(0)
  self:OnCoreTick(0)
  self:OnCoreTick(0)
  self:OnCoreTick(0)
end

function s_Common_TS_TaskInfoSystem:DisableMaxTickCount()
  MaxActionTickCount = 3000
  MaxActionTickMake = 3000
  MaxStepTickMake = 3000
  MaxStepTickCount = 3000
  MaxTaskTickCount = 3000
  _SP.Logger.LogWithGFrameNumber("s_Common_TS_TaskInfoSystem:DisableMaxTickCount")
end

function s_Common_TS_TaskInfoSystem:EnableMaxTickCount()
  MaxActionTickCount = SubModuleConfig.MaxActionTickCount
  MaxActionTickMake = SubModuleConfig.MaxActionTickMake
  MaxStepTickMake = SubModuleConfig.MaxStepTickMake
  MaxStepTickCount = SubModuleConfig.MaxStepTickCount
  MaxTaskTickCount = SubModuleConfig.MaxTaskTickCount
  _SP.Logger.LogWithGFrameNumber("s_Common_TS_TaskInfoSystem:EnableMaxTickCount")
end

local taskPoolSize = 0
local stepPoolSize = 0
local actionPoolSize = 0

function s_Common_TS_TaskInfoSystem:OnCoreTick(DeltaTime)
  self:TickDestroyAction()
  self:TickDestroyStep()
  self:TickDestroyTask()
  if self.TaskShutdownFinished then
    return
  end
  self.TickManager:StartTicking()
  self.TickManager:OnTick(DeltaTime)
  self.TickManager:StopTicking()
  self:CheckPOITaskRange(DeltaTime)
  self.TimeoutWatcher:OnCoreTick(DeltaTime)
  if self.DebugTask == true then
  end
  self:TickAllAction()
  self:TickDestroyAction()
  self:TickDestroyStep()
  self:TickDestroyTask()
  self:TickCheckLoadingOver()
  self:TickCheck_ResumeOver(DeltaTime)
  self:TickCheckStartTask()
  self:TickCheckDestroyAllOver(DeltaTime)
  self:TickHandleNotLoadPersistAndActionByWorld()
end

function s_Common_TS_TaskInfoSystem:CheckPOITaskRange(DeltaTime)
  if self.RoleManagerModule == nil then
    return
  end
  if self.POIRangeMgr:GetItemCnt() <= 0 then
    return
  end
  self.POIRangeCheckTimer = self.POIRangeCheckTimer + DeltaTime
  if self.POIRangeCheckTimer < 0.3 then
    return
  end
  self.POIRangeCheckTimer = 0
  local X, Y, Z = self.RoleManagerModule:GetCharacterLocation()
  if nil == X or nil == Y or nil == Z then
    return
  end
  _SP.SPUtil.ResetTable(self.NearPOITaskMap)
  self.POIRangeMgr:QueryNearIDList(X, Y, Z, self.NearPOITaskMap)
end

function s_Common_TS_TaskInfoSystem:TickCheckStartTask()
  if not self:IsRoleEffective() then
    return
  end
  for TaskType, TaskInfoList in pairs(self.AllPreStartTaskInfoList) do
    for TaskID, TaskInfo in pairs(TaskInfoList) do
      local TaskObject = self:GetTargetTaskLuaObject(TaskType, TaskID)
      if not TaskObject then
        local CreateSuccess = self:StartCreateTask(TaskType, TaskInfo)
        if CreateSuccess then
          TaskInfoList[TaskID] = nil
          if self:GetTargetTaskLuaObject(TaskType, TaskID) then
            self:CheckExecuteTask_OnPersistentStart(TaskType, TaskID, true)
          end
        end
      else
      end
    end
  end
end

function s_Common_TS_TaskInfoSystem:FormatCurrentLoadingActionInfo()
  local Ret = ""
  for TaskType, TaskList in pairs(self.AllAction) do
    for TaskID, TaskLuaObject in pairs(TaskList) do
      if TaskLuaObject.CurrentState < self.SubModuleConfig.ActionState.Ready and TaskLuaObject.CurrentState ~= self.SubModuleConfig.ActionState.None then
        Ret = Ret .. string.format("ActionID : %s State : %s\n", tostring(TaskLuaObject.ActionID), tostring(_SP.FindValueKeyInTbl(self.SubModuleConfig.ActionState, TaskLuaObject.CurrentState)))
      end
    end
  end
  return Ret
end

function s_Common_TS_TaskInfoSystem:DebugDrawCurrentFollowTask()
  local TaskSaveStr = "\n"
  for TaskType, TaskList in pairs(self.AllTask) do
    for TaskID, TaskLuaObject in pairs(TaskList) do
      local StepID, SaveReason = self:GetTaskSaveStep(TaskLuaObject)
      TaskSaveStr = TaskSaveStr .. string.format("TaskType : %s TaskID : %s CurrentStepID : %s SaveStepID : %s SaveReason : %s\n", tostring(TaskType), tostring(TaskID), tostring(TaskLuaObject.CurrentStepID), tostring(StepID), tostring(SaveReason))
    end
  end
  local LoadingActionStr = "\n"
  for TaskType, ActionList in pairs(self.AllAction) do
    for ActionID, ActionObject in pairs(ActionList) do
      if ActionObject.CurrentState == self.SubModuleConfig.ActionState.Loading then
        LoadingActionStr = LoadingActionStr .. string.format("TaskType : %s ActionID : %s State : %s , LoadingInfo : %s \n", tostring(TaskType), tostring(ActionObject.ActionID), tostring(_SP.FindValueKeyInTbl(self.SubModuleConfig.ActionState, ActionObject.CurrentState)), tostring(ActionObject.ActionInstance:GetLoadingLog()))
      end
    end
  end
end

function s_Common_TS_TaskInfoSystem:IsTaskProcessing(TaskType, TaskID)
  if self.AllTask[TaskType] == nil then
    return false
  end
  if self.AllTask[TaskType][TaskID] ~= nil then
    return true
  end
  if self.UnloadTasks[TaskType] and self.UnloadTasks[TaskType][TaskID] then
    return true
  end
  return false
end

function s_Common_TS_TaskInfoSystem:GetTaskCurStepID(TaskType, TaskID)
  local TaskObj = self:GetTargetTaskLuaObject(TaskType, TaskID)
  if nil == TaskObj then
    if self.UnloadTasks[TaskType] and self.UnloadTasks[TaskType][TaskID] then
      return self.UnloadTasks[TaskType][TaskID]
    end
    return 0
  end
  return TaskObj.CurrentStepID
end

function s_Common_TS_TaskInfoSystem:GetTaskCurStepIndex(TaskType, TaskID)
  local TaskObj = self:GetTargetTaskLuaObject(TaskType, TaskID)
  if nil ~= TaskObj then
    return TaskObj.CurrentStepIndex
  end
  local CurrentStepID = self.UnloadTasks[TaskType] and self.UnloadTasks[TaskType][TaskID]
  if nil == CurrentStepID then
    return 0
  end
  local TaskConfig = self:GetTargetTaskConfig(TaskType, TaskID)
  if nil == TaskConfig or nil == TaskConfig.steps then
    return 0
  end
  for StepIndex, StepID in ipairs(TaskConfig.steps) do
    if StepID == CurrentStepID then
      return StepIndex
    end
  end
  return 0
end

function s_Common_TS_TaskInfoSystem:GetTaskStepIndex(TaskType, TaskID, StepID)
  local TaskObj = self:GetTargetTaskLuaObject(TaskType, TaskID)
  if nil ~= TaskObj then
    return TaskObj:GetStepIDInTaskIndex(StepID)
  end
  local TaskConfig = self:GetTargetTaskConfig(TaskType, TaskID)
  if nil == TaskConfig or nil == TaskConfig.steps then
    return 0
  end
  for StepIndex, ConfigStepID in ipairs(TaskConfig.steps) do
    if ConfigStepID == StepID then
      return StepIndex
    end
  end
  return 0
end

function s_Common_TS_TaskInfoSystem:GetUnFinishedTaskIDList(TaskType)
  local TaskIDList = {}
  local TaskIDMap = {}
  for TaskID, _ in pairs(self.AllTask[TaskType] or {}) do
    if not self:IsTaskFinished(TaskType, TaskID) then
      TaskIDMap[TaskID] = true
    end
  end
  for TaskID, _ in pairs(self.UnloadTasks[TaskType] or {}) do
    if not self:IsTaskFinished(TaskType, TaskID) then
      TaskIDMap[TaskID] = true
    end
  end
  for TaskID, _ in pairs(TaskIDMap) do
    table.insert(TaskIDList, TaskID)
  end
  return TaskIDList
end

function s_Common_TS_TaskInfoSystem:IsTaskFinished(TaskType, TaskID)
  if self.AllFinishedTask[TaskType] == nil then
    return false
  end
  return self.AllFinishedTask[TaskType][TaskID] or false
end

function s_Common_TS_TaskInfoSystem:AddFinishedTask(TaskType, TaskID)
  self.AllFinishedTask[TaskType] = self.AllFinishedTask[TaskType] or {}
  if not self:IsTaskFinished(TaskType, TaskID) then
    self.AllFinishedTask[TaskType][TaskID] = true
    if self.bHaveGetTaskList then
      self.MultiCastDelegate_OnTaskFinished:Broadcast(TaskType, TaskID)
    end
  end
end

function s_Common_TS_TaskInfoSystem:RemoveFinishedTask(TaskType, TaskID)
  if self.AllFinishedTask[TaskType] == nil then
    return
  end
  self.AllFinishedTask[TaskType][TaskID] = false
end

function s_Common_TS_TaskInfoSystem:GetTaskState(TaskType, TaskID)
  local taskObj = self:GetTargetTaskLuaObject(TaskType, TaskID)
  if nil == taskObj then
    return nil
  end
  return taskObj.CurrentState
end

function s_Common_TS_TaskInfoSystem:CheckIsTaskStateInTask(TaskType, TaskID)
  local TaskList = self.AllTask[TaskType]
  if nil == TaskList then
    return false
  end
  local TaskObj = TaskList[TaskID]
  if nil == TaskObj then
    return false
  end
  return TaskObj.TaskActiveState == true and TaskObj.CurrentState >= self.SubModuleConfig.TaskState.InTask
end

function s_Common_TS_TaskInfoSystem:IsTaskStepFinish(TaskType, TaskID, StepID)
  if self:IsTaskFinished(TaskType, TaskID) then
    return true
  end
  if self.AllStep[TaskType] == nil then
    return false
  end
  local taskObj = self:GetTargetTaskLuaObject(TaskType, TaskID)
  if nil == taskObj then
    return false
  end
  local targetStepIdx = taskObj:GetStepIDInTaskIndex(StepID)
  return targetStepIdx < taskObj.CurrentStepIndex
end

function s_Common_TS_TaskInfoSystem:IsTaskActionFinish(TaskType, ActionID)
  local actCfg = self:GetTargetActionConfig(TaskType, ActionID)
  if nil == actCfg then
    return false
  end
  local stepCfg = self:GetTargetStepConfig(TaskType, actCfg.origin_step)
  if nil == stepCfg then
    return false
  end
  local taskCfg = self:GetTargetTaskConfig(TaskType, stepCfg.origin_task_id)
  if nil == taskCfg then
    return false
  end
  if self:IsTaskFinished(TaskType, stepCfg.origin_task_id) then
    return true
  end
  if self:IsTaskStepFinish(TaskType, stepCfg.origin_task_id, actCfg.origin_step) then
    return true
  end
  local actObj = self:GetTargetActionLuaObject(TaskType, ActionID)
  if actObj then
    return actObj.CurrentState >= self.SubModuleConfig.ActionState.Settlement
  else
    local taskObj = self:GetTargetTaskLuaObject(TaskType, stepCfg.origin_task_id)
    if nil ~= taskObj and taskObj.CurrentStepID == actCfg.origin_step then
      for _, serverActInfo in ipairs(taskObj.CurrentStepInfo.actions) do
        if serverActInfo.action_id == ActionID and serverActInfo.progress > 0 then
          return true
        end
      end
    end
  end
  return false
end

function s_Common_TS_TaskInfoSystem:IsTaskActivate(TaskType, TaskID)
  local IsTaskActivate = self:IsTaskFinished(TaskType, TaskID)
  if true == IsTaskActivate then
    return true
  end
  local taskObj = self:GetTargetTaskLuaObject(TaskType, TaskID)
  if nil ~= taskObj then
    return taskObj.TaskActiveState
  end
  return false
end

function s_Common_TS_TaskInfoSystem:GetTaskResetPointData(TaskType, TaskID)
  if nil == TaskType or nil == TaskID then
    _SP.Logger.LogError("s_Common_TS_TaskInfoSystem:GetTaskResetPointData Param Error.")
    return 0
  end
  if self:IsTaskFinished(TaskType, TaskID) then
    _SP.Logger.LogFormat("s_Common_TS_TaskInfoSystem:GetTaskResetPointData\239\188\154Task %d Finished", TaskID)
    return 0
  end
  local taskObj = self:GetTargetTaskLuaObject(TaskType, TaskID)
  if nil == taskObj then
    return 0
  end
  if taskObj.CurrentState > self.SubModuleConfig.TaskState.InTask then
    _SP.Logger.LogFormat("s_Common_TS_TaskInfoSystem:GetTaskResetPointData\239\188\154Task State Error %s", tostring(_SP.FindValueKeyInTbl(self.SubModuleConfig.TaskState, taskObj.CurrentState)))
    return 0
  end
  local restPointID = 0
  local logID = 0
  for idx, stepTable in pairs(taskObj.TaskPersistentObjectTable) do
    local persistentData = stepTable[taskObj.CurrentStepIndex]
    if nil ~= persistentData and persistentData.SystemType == _SP.DataManager.DataEnumTypeConfig.ETaskObjectSystemType.ResetPoint then
      restPointID = persistentData.TemplateID
      logID = persistentData.ID
    end
  end
  _SP.Logger.Log("s_Common_TS_TaskInfoSystem:GetTaskResetPointData ConfigID = %s  ResetPoint = %s", tostring(logID), tostring(restPointID))
  return restPointID
end

function s_Common_TS_TaskInfoSystem:GetCurStepPersistConfigBySystemType(TaskType, TaskID, SystemType)
  if nil == TaskType or nil == TaskID or nil == SystemType then
    _SP.Logger.LogError("s_Common_TS_TaskInfoSystem:GetCurStepPersistConfigBySystemType Param Error.")
    return nil
  end
  if self:IsTaskFinished(TaskType, TaskID) then
    _SP.Logger.LogFormat("s_Common_TS_TaskInfoSystem:GetCurStepPersistConfigBySystemType\239\188\154Task %d Finished", TaskID)
    return nil
  end
  local CurrentStepID = self:GetTaskCurStepID(TaskType, TaskID)
  if nil == CurrentStepID or CurrentStepID <= 0 then
    return nil
  end
  local TaskConfig = self:GetTargetTaskConfig(TaskType, TaskID)
  if nil == TaskConfig or nil == TaskConfig.steps then
    return nil
  end
  local StepIDToIndexMap = {}
  for StepIndex, StepID in ipairs(TaskConfig.steps) do
    StepIDToIndexMap[StepID] = StepIndex
  end
  local CurrentStepIndex = StepIDToIndexMap[CurrentStepID]
  if nil == CurrentStepIndex then
    return nil
  end
  local TaskPersistentDataList = self.TaskPersistentData and self.TaskPersistentData[TaskType] and self.TaskPersistentData[TaskType][TaskID]
  if nil == TaskPersistentDataList then
    return nil
  end
  for _, ConfigRow in pairs(TaskPersistentDataList) do
    if nil ~= ConfigRow and ConfigRow.SystemType == SystemType then
      local StartStepIndex = StepIDToIndexMap[ConfigRow.StepID_Start]
      local EndStepIndex = StepIDToIndexMap[ConfigRow.StepID_End]
      StartStepIndex = StartStepIndex or -1
      EndStepIndex = EndStepIndex or -1
      if StartStepIndex >= 0 and EndStepIndex >= 0 and CurrentStepIndex >= StartStepIndex and CurrentStepIndex <= EndStepIndex then
        return ConfigRow
      end
    end
  end
  return nil
end

function s_Common_TS_TaskInfoSystem:GetTaskSaveStep(TaskLuaObject)
  for i = TaskLuaObject.CurrentStepIndex, 1, -1 do
    local StepID = TaskLuaObject.StepList[i]
    if 1 == i then
      return StepID, "First Step"
    end
    local StepLuaObject = self:GetTargetStepLuaObject(TaskLuaObject.TaskType, StepID)
    if nil == StepLuaObject then
      return -1, "StepLuaObject is nil"
    end
    if StepLuaObject.StepConfig.client_step_only == true then
      return StepID, "client_step_only"
    else
      for j = 1, #StepLuaObject.Actions do
        local ActionLuaConfig = self:GetTargetActionConfig(TaskLuaObject.TaskType, StepLuaObject.Actions[j])
        if true == ActionLuaConfig.server_save then
          return StepID, string.format("ActionID : %s server_save", tostring(StepLuaObject.Actions[j]))
        elseif 0 ~= ActionLuaConfig.server_target_type then
          return StepID, string.format("ActionID : %s server_target_type", tostring(StepLuaObject.Actions[j]))
        end
      end
    end
  end
end

function s_Common_TS_TaskInfoSystem:OpenTaskDebug(InValue)
  self.DebugTask = InValue
  self.ParentSubModule.bEnableDebug = InValue
end

function s_Common_TS_TaskInfoSystem:TickCheckLoadingOver()
  if self.bHaveGetTaskList == true and self.WaitingListHandle_Initialize ~= nil then
    local bLoadOver = true
    for TaskType, TaskList in pairs(self.AllTask) do
      for TaskID, TaskObject in pairs(TaskList) do
        if TaskObject.TaskActiveState and TaskObject.CurrentState < SubModuleConfig.TaskState.Ready then
          bLoadOver = false
        end
      end
    end
    if true == bLoadOver then
      self.WaitingListHandle_Initialize:OnWaitingOver()
      if nil == self.WaitingListHandle_Resume then
        self:EnableMaxTickCount()
      end
      self.bIsInPreLoadTask = false
      self.WaitingListHandle_Initialize = nil
      self.TaskInfoSystemLoadMode = self.SubModuleConfig.TaskInfoSystemLoadMode.Normal
    end
  end
end

function s_Common_TS_TaskInfoSystem:TickCheck_ResumeOver(DeltaTime)
  if self.bHaveGetTaskList and self.WaitingListHandle_Resume ~= nil then
    local bResumeOver = true
    for _, TaskList in pairs(self.AllTask) do
      for _, TaskObject in pairs(TaskList) do
        if TaskObject.TaskActiveState and TaskObject.CurrentState < SubModuleConfig.TaskState.InTask then
          bResumeOver = false
        end
      end
    end
    if not bResumeOver then
      self.ResumeAccTime = self.ResumeAccTime + DeltaTime
      if self.ResumeAccTime > self.ResumeMaxTime then
        self.ResumeAccTime = 0
        bResumeOver = true
        _SP.Logger.LogError("s_Common_TS_TaskInfoSystem:TickCheck_ResumeOver TaskSystem Resume Failed, Timeout")
        self.TaskDebugSys:LogAllTaskWithProtect()
      end
    end
    if bResumeOver then
      self.WaitingListHandle_Resume:OnWaitingOver()
      self.WaitingListHandle_Resume = nil
      self:AdvanceTaskExecute()
      self:EnableMaxTickCount()
      _SP.Logger.LogWithGFrameNumber("s_Common_TS_TaskInfoSystem:TickCheck_ResumeOver TaskResumeEnd, CurTime: %s", tostring(_SP.GameTimeClockSystem:GetGameServerTimeInSeconds()))
    end
  end
end

function s_Common_TS_TaskInfoSystem:TickCheckDestroyAllOver(DeltaTime)
  if not self.TaskSystemEnable and not self.TaskShutdownFinished then
    local allClearSucceeded = true
    for _, taskActionTbl in pairs(self.AllAction) do
      if next(taskActionTbl) ~= nil then
        allClearSucceeded = false
      end
    end
    if allClearSucceeded then
      for _, taskStepTbl in pairs(self.AllStep) do
        if next(taskStepTbl) ~= nil then
          allClearSucceeded = false
        end
      end
    end
    if allClearSucceeded then
      for _, taskObjTbl in pairs(self.AllTask) do
        if next(taskObjTbl) ~= nil then
          allClearSucceeded = false
        end
      end
    end
    if not allClearSucceeded then
      self.PauseAccTime = self.PauseAccTime + DeltaTime
      if self.PauseAccTime > self.PauseDestroyMaxTime then
        self.PauseAccTime = 0
        allClearSucceeded = true
        _SP.Logger.LogError("s_Common_TS_TaskInfoSystem:TickCheckDestroyAllOver TaskSystem Pause Destroy Failed, Timeout")
        self.TaskDebugSys:LogAllTaskWithProtect()
        for _, taskActionTbl in pairs(self.AllAction) do
          if next(taskActionTbl) ~= nil then
            for _, ActionObject in pairs(taskActionTbl) do
              if nil ~= ActionObject then
                _SP.Logger.LogError("s_Common_TS_TaskInfoSystem:TickCheckDestroyAllOver Action Timeout, ActionID: %s", tostring(ActionObject.ActionID))
              end
            end
          end
        end
        for _, taskStepTbl in pairs(self.AllStep) do
          if next(taskStepTbl) ~= nil then
            for _, StepObject in pairs(taskStepTbl) do
              if nil ~= StepObject then
                _SP.Logger.LogError("s_Common_TS_TaskInfoSystem:TickCheckDestroyAllOver Step Timeout, StepID: %s", tostring(StepObject.StepID))
              end
            end
          end
        end
        for _, taskObjTbl in pairs(self.AllTask) do
          if next(taskObjTbl) ~= nil then
            for _, TaskObject in pairs(taskObjTbl) do
              if nil ~= TaskObject then
                _SP.Logger.LogError("s_Common_TS_TaskInfoSystem:TickCheckDestroyAllOver Task Timeout, TaskID: %s", tostring(TaskObject.TaskID))
              end
            end
          end
        end
      end
    end
    if allClearSucceeded then
      self.TaskShutdownFinished = true
      if nil ~= self.WaitingListHandle_UnInitialize then
        self.WaitingListHandle_UnInitialize:OnWaitingOver()
        self.WaitingListHandle_UnInitialize = nil
        self:EnableMaxTickCount()
        _SP.Logger.LogWithGFrameNumber("s_Common_TS_TaskInfoSystem:TaskInfoSystem Pause OVER.")
      end
    end
  end
end

function s_Common_TS_TaskInfoSystem:TickDestroyTask()
  if self.DLink_InDestroyTaskList:count() <= 0 then
    return
  end
  for taskID, taskType in pairs(self.DLink_InDestroyTaskList) do
    local bisEmpty = true
    local TaskLuaObject = self:GetTargetTaskLuaObject(taskType, taskID)
    if nil ~= TaskLuaObject then
      local DestroyReason = TaskLuaObject.DestroyReason or SubModuleConfig.DestroyTaskReason.Finished
      if DestroyReason == SubModuleConfig.DestroyTaskReason.Finished and (nil == TaskLuaObject.bServerFinished or TaskLuaObject.bServerFinished == false) then
        bisEmpty = false
      elseif nil ~= TaskLuaObject.StepList then
        for stepIndex, StepID in pairs(TaskLuaObject.StepList) do
          local StepLuaObject = self:GetTargetStepLuaObject(taskType, StepID)
          if nil ~= StepLuaObject then
            bisEmpty = false
            self:PreDestroyTargetStep(taskType, StepID, DestroyReason)
          end
        end
      end
    else
      _SP.Logger.LogWarn("s_Common_TS_TaskInfoSystem:TickDestroyTask task Obj nil %s - %s", tostring(taskType), tostring(taskType))
      self.DLink_InDestroyTaskList:remove(taskID)
    end
    if true == bisEmpty then
      self.MultiCastDelegate_OnTaskDestroy:Broadcast(taskType, taskID, TaskLuaObject.DestroyReason)
      self:ClearTaskPersistentObject(TaskLuaObject, TaskLuaObject.DestroyReason)
      self:RemovePendingAdvanceTarget(SubModuleConfig.TaskStructEnum.Task, taskType, taskID)
      self.AllTask[taskType][taskID] = nil
      self.TaskSysPoolMgr:RecyclePoolObject(SubModuleConfig.TaskClassName, TaskLuaObject)
      self.DLink_InDestroyTaskList:remove(taskID)
    end
  end
end

function s_Common_TS_TaskInfoSystem:TickDestroyStep()
  if self.DLink_InDestroyStepList:count() <= 0 then
    return
  end
  for stepID, taskType in pairs(self.DLink_InDestroyStepList) do
    local bisEmpty = true
    local StepLuaObject = self:GetTargetStepLuaObject(taskType, stepID)
    if nil ~= StepLuaObject then
      local DestroyReason = StepLuaObject.DestroyReason or SubModuleConfig.DestroyTaskReason.Finished
      if nil ~= StepLuaObject.Actions then
        for actionIndex, actionID in pairs(StepLuaObject.Actions) do
          local ActionLuaObject = self:GetTargetActionLuaObject(taskType, actionID)
          if nil ~= ActionLuaObject then
            bisEmpty = false
            self:PreDestroyTargetAction(taskType, actionID, DestroyReason)
          end
        end
        for postActionIndex, postActionID in pairs(StepLuaObject.PostActions) do
          local PostActionLuaObject = self:GetTargetActionLuaObject(taskType, postActionID)
          if nil ~= PostActionLuaObject then
            bisEmpty = false
            if DestroyReason ~= SubModuleConfig.DestroyTaskReason.Finished then
              self:PreDestroyTargetAction(taskType, postActionID, DestroyReason)
            end
          end
        end
        for FailedActionIndex, FailedActionID in pairs(StepLuaObject.FailedActions) do
          local FailedActionLuaObject = self:GetTargetActionLuaObject(taskType, FailedActionID)
          if nil ~= FailedActionLuaObject then
            bisEmpty = false
            if DestroyReason ~= SubModuleConfig.DestroyTaskReason.Failed then
              self:PreDestroyTargetAction(taskType, FailedActionID, DestroyReason)
            end
          end
        end
        for FailedPostActionIndex, FailedPostActionID in pairs(StepLuaObject.FailedPostActions) do
          local FailedPostActionObject = self:GetTargetActionLuaObject(taskType, FailedPostActionID)
          if nil ~= FailedPostActionObject then
            bisEmpty = false
            if DestroyReason ~= SubModuleConfig.DestroyTaskReason.Failed then
              self:PreDestroyTargetAction(taskType, FailedPostActionID, DestroyReason)
            end
          end
        end
      end
    else
      _SP.Logger.LogWarn("s_Common_TS_TaskInfoSystem:TickDestroyStep Step Obj nil %s - %s", tostring(taskType), tostring(stepID))
      self.DLink_InDestroyStepList:remove(stepID)
    end
    if true == bisEmpty then
      self:RemovePendingAdvanceTarget(SubModuleConfig.TaskStructEnum.Step, taskType, stepID)
      self.AllStep[taskType][stepID] = nil
      self.TaskSysPoolMgr:RecyclePoolObject(SubModuleConfig.StepClassName, StepLuaObject)
      self.DLink_InDestroyStepList:remove(stepID)
    end
  end
end

function s_Common_TS_TaskInfoSystem:TickDestroyAction()
  for actionID, taskType in pairs(self.DLink_InDestroyActionList) do
    local ActionLuaObject = self:GetTargetActionLuaObject(taskType, actionID)
    if nil ~= ActionLuaObject then
      local DestroyReason = ActionLuaObject.DestroyReason or SubModuleConfig.DestroyTaskReason.Finished
      self:RemovePendingAdvanceTarget(SubModuleConfig.TaskStructEnum.Action, taskType, actionID)
      self.TaskSysPoolMgr:RecyclePoolObject(SubModuleConfig.ActionClassName, self.AllAction[taskType][actionID])
      self.AllAction[taskType][actionID] = nil
    end
    self.DLink_InDestroyActionList:remove(actionID)
  end
end

function s_Common_TS_TaskInfoSystem:OnTaskStateChange(TaskType, TaskLuaObject, ChangeTarget)
  if TaskLuaObject.CurrentState == ChangeTarget then
    _SP.Logger.LogWarn("s_Common_TS_TaskInfoSystem:OnTaskStateChange TaskID : %s State Is Same : %s", tostring(TaskLuaObject.TaskID), tostring(_SP.FindValueKeyInTbl(self.SubModuleConfig.TaskState, ChangeTarget)))
    return true
  end
  local CurrentState = TaskLuaObject.CurrentState
  if 1 ~= ChangeTarget - CurrentState and ChangeTarget ~= self.SubModuleConfig.TaskState.PreDestroy then
    _SP.Logger.LogWarn("s_Common_TS_TaskInfoSystem:OnTaskStateChange TaskID : %s State : %s", tostring(TaskLuaObject.TaskID), tostring(_SP.FindValueKeyInTbl(self.SubModuleConfig.TaskState, ChangeTarget)))
    return false
  end
  local EnterFunTbl = {
    [self.SubModuleConfig.TaskState.None] = function()
    end,
    [self.SubModuleConfig.TaskState.Loading] = function()
      local InstanceSubModule = self.ParentSubModule:GetOtherSubModule("InstanceSystemModule")
      if nil ~= InstanceSubModule then
        InstanceSubModule:RegisterTaskId(TaskLuaObject.TaskID, TaskType)
      end
      local maxStep = math.min(#TaskLuaObject.StepList, TaskLuaObject.CurrentStepIndex + self.SubModuleConfig.StepPreLoadNum)
      for stepIdx = TaskLuaObject.CurrentStepIndex, maxStep do
        local stepID = TaskLuaObject.StepList[stepIdx]
        if nil ~= stepID and nil == self:GetTargetStepLuaObject(TaskType, stepID) then
          local stepPoolTemp = self.Pool_StepTemp:PopObject()
          stepPoolTemp.TaskType = TaskType
          stepPoolTemp.TaskID = TaskLuaObject.TaskID
          stepPoolTemp.StepID = stepID
          self.Queue_NeedMakeStep:Enqueue(stepPoolTemp)
        end
      end
    end,
    [self.SubModuleConfig.TaskState.LoadingFinish] = function()
      self:AppendTaskStateStack(TaskType, TaskLuaObject.TaskID, SubModuleConfig.TaskState.Creating)
    end,
    [self.SubModuleConfig.TaskState.Creating] = function()
      local CurrentStep = self:GetTargetStepLuaObject(TaskType, TaskLuaObject.CurrentStepID)
      if nil ~= CurrentStep then
        self:AppendStepStateStack(TaskType, TaskLuaObject.CurrentStepID, SubModuleConfig.StepState.Creating)
      end
    end,
    [self.SubModuleConfig.TaskState.CreatingFinish] = function()
    end,
    [self.SubModuleConfig.TaskState.Ready] = function()
      self:OnTaskReady(TaskType, TaskLuaObject.TaskID)
    end,
    [self.SubModuleConfig.TaskState.InTask] = function()
      self:AppendStepStateStack(TaskType, TaskLuaObject.CurrentStepID, SubModuleConfig.StepState.InStep)
    end,
    [self.SubModuleConfig.TaskState.Finished] = function()
      local InstanceSubModule = self.ParentSubModule:GetOtherSubModule("InstanceSystemModule")
      if nil ~= InstanceSubModule then
        InstanceSubModule:UnregisterTaskId(TaskLuaObject.TaskID, TaskType)
      end
      self:OnTaskFinished_CheckDestroyAction(TaskType, TaskLuaObject.TaskID)
      self:AddFinishedTask(TaskType, TaskLuaObject.TaskID)
      self:PreDestroyTargetTask(TaskType, TaskLuaObject.TaskID, self.SubModuleConfig.DestroyTaskReason.Finished)
      self.MultiCastDelegate_OnTaskSuccess:Broadcast(TaskType, TaskLuaObject.TaskID)
    end,
    [self.SubModuleConfig.TaskState.PreDestroy] = function()
      self:AppendTaskStateStack(TaskType, TaskLuaObject.TaskID, self.SubModuleConfig.TaskState.Destroyed)
    end,
    [self.SubModuleConfig.TaskState.Destroyed] = function()
      self.DLink_InDestroyTaskList:add(TaskLuaObject.TaskID, TaskType)
    end
  }
  _SP.Logger.LogWithGFrameNumber("s_Common_TS_TaskInfoSystem:OnTaskStateChange TaskID : %s CurrentState : %s NextState : %s", tostring(TaskLuaObject.TaskID), tostring(_SP.FindValueKeyInTbl(self.SubModuleConfig.TaskState, CurrentState)), tostring(_SP.FindValueKeyInTbl(self.SubModuleConfig.TaskState, ChangeTarget)))
  TaskLuaObject.CurrentState = ChangeTarget
  self.MultiCastDelegate_OnTaskStateChange:Broadcast(TaskType, TaskLuaObject.TaskID)
  local ChangeTargetFun = EnterFunTbl[ChangeTarget]
  if type(ChangeTargetFun) == "function" then
    ChangeTargetFun(self)
  end
  return true
end

function s_Common_TS_TaskInfoSystem:OnStepStateChange(TaskType, StepLuaObject, ChangeTarget)
  if StepLuaObject.CurrentState == ChangeTarget then
    _SP.Logger.LogWarn("s_Common_TS_TaskInfoSystem:OnStepStateChange StepID : %s State Is Same : %s", tostring(StepLuaObject.StepID), tostring(_SP.FindValueKeyInTbl(self.SubModuleConfig.StepState, ChangeTarget)))
    return true
  end
  local CurrentState = StepLuaObject.CurrentState
  if 1 ~= ChangeTarget - CurrentState and ChangeTarget ~= self.SubModuleConfig.StepState.PreDestroy then
    _SP.Logger.LogWarn("s_Common_TS_TaskInfoSystem:OnStepStateChange StepID : %s State : %s , Current : %s", tostring(StepLuaObject.StepID), tostring(_SP.FindValueKeyInTbl(self.SubModuleConfig.StepState, ChangeTarget)), tostring(_SP.FindValueKeyInTbl(self.SubModuleConfig.StepState, CurrentState)))
    return false
  end
  local ParentTaskLuaObject = self:GetTargetTaskLuaObject(TaskType, StepLuaObject.ParentTaskID)
  if nil == ParentTaskLuaObject then
    _SP.Logger.LogWarn("s_Common_TS_TaskInfoSystem:OnStepStateChange can not find ParentTaskLuaObject StepID : %s  ParentTaskID : %s TaskType : %s", tostring(StepLuaObject.StepID), tostring(StepLuaObject.ParentTaskID), tostring(TaskType))
    return false
  end
  _SP.Logger.LogWithGFrameNumber("s_Common_TS_TaskInfoSystem:OnStepStateChange StepID : %s State : %s , Current : %s", tostring(StepLuaObject.StepID), tostring(_SP.FindValueKeyInTbl(self.SubModuleConfig.StepState, ChangeTarget)), tostring(_SP.FindValueKeyInTbl(self.SubModuleConfig.StepState, CurrentState)))
  local EnterFunTbl = {
    [self.SubModuleConfig.StepState.None] = function()
    end,
    [self.SubModuleConfig.StepState.Loading] = function()
      local Actions = StepLuaObject.Actions
      if #Actions > 0 then
        for ActionIndex, ActionID in ipairs(Actions) do
          local actTemp = self.Pool_ActionTemp:PopObject()
          actTemp.TaskType = TaskType
          actTemp.TaskID = StepLuaObject.ParentTaskID
          actTemp.StepID = StepLuaObject.StepID
          actTemp.ActionID = ActionID
          actTemp.ActionType = SubModuleConfig.ActionType.StepAction
          self.Queue_NeedMakeAction:Enqueue(actTemp)
        end
      end
      local PostActions = StepLuaObject.PostActions
      if #PostActions > 0 then
        for PostActionIndex, PostActionID in ipairs(PostActions) do
          local postActTemp = self.Pool_ActionTemp:PopObject()
          postActTemp.TaskType = TaskType
          postActTemp.TaskID = StepLuaObject.ParentTaskID
          postActTemp.StepID = StepLuaObject.StepID
          postActTemp.ActionID = PostActionID
          postActTemp.ActionType = SubModuleConfig.ActionType.PostAction
          self.Queue_NeedMakeAction:Enqueue(postActTemp)
        end
      end
      local FailedActions = StepLuaObject.FailedActions
      if #FailedActions > 0 then
        for FailedActionIndex, FailedActionID in pairs(FailedActions) do
          local failedActTemp = self.Pool_ActionTemp:PopObject()
          failedActTemp.TaskType = TaskType
          failedActTemp.TaskID = StepLuaObject.ParentTaskID
          failedActTemp.StepID = StepLuaObject.StepID
          failedActTemp.ActionID = FailedActionID
          failedActTemp.ActionType = SubModuleConfig.ActionType.FailedAction
          self.Queue_NeedMakeAction:Enqueue(failedActTemp)
        end
      end
      local FailedPostActions = StepLuaObject.FailedPostActions
      if #FailedPostActions > 0 then
        for FailedPostActionIndex, FailedPostActionID in pairs(FailedPostActions) do
          local failedPostActTemp = self.Pool_ActionTemp:PopObject()
          failedPostActTemp.TaskType = TaskType
          failedPostActTemp.TaskID = StepLuaObject.ParentTaskID
          failedPostActTemp.StepID = StepLuaObject.StepID
          failedPostActTemp.ActionID = FailedPostActionID
          failedPostActTemp.ActionType = SubModuleConfig.ActionType.FailedPostAction
          self.Queue_NeedMakeAction:Enqueue(failedPostActTemp)
        end
      end
      if self:CheckStepAllActionLoadOver(TaskType, StepLuaObject.StepID) == true then
        self:OnStepAllActionLoadOver(TaskType, StepLuaObject.StepID)
      end
    end,
    [self.SubModuleConfig.StepState.LoadingFinish] = function()
      local TaskLuaObject = self:GetTargetTaskLuaObject(TaskType, StepLuaObject.ParentTaskID)
      if nil == TaskLuaObject then
        _SP.Logger.LogError("s_Common_TS_TaskInfoSystem:OnStepStateChange State LoadingFinish Task Obj nil")
        return
      end
      if TaskLuaObject.CurrentStepID == StepLuaObject.StepID and TaskLuaObject.CurrentState < self.SubModuleConfig.TaskState.InTask then
        self:AppendTaskStateStack(TaskType, TaskLuaObject.TaskID, self.SubModuleConfig.TaskState.LoadingFinish)
      else
        self:AppendStepStateStack(TaskType, StepLuaObject.StepID, self.SubModuleConfig.StepState.Creating)
      end
    end,
    [self.SubModuleConfig.StepState.Creating] = function()
      local StepAllActions = StepLuaObject.Actions
      for k, v in ipairs(StepAllActions) do
        self:AppendActionStateStack(TaskType, v, self.SubModuleConfig.ActionState.Creating)
      end
      local StepAllPostActions = StepLuaObject.PostActions
      for k, v in ipairs(StepAllPostActions) do
        self:AppendActionStateStack(TaskType, v, self.SubModuleConfig.ActionState.Creating)
      end
      local StepAllFailedActions = StepLuaObject.FailedActions
      for k, v in ipairs(StepAllFailedActions) do
        self:AppendActionStateStack(TaskType, v, self.SubModuleConfig.ActionState.Creating)
      end
      local StepAllFailedPostActions = StepLuaObject.FailedPostActions
      for k, v in ipairs(StepAllFailedPostActions) do
        self:AppendActionStateStack(TaskType, v, self.SubModuleConfig.ActionState.Creating)
      end
      if self:CheckStepAllActionCreatingOver(TaskType, StepLuaObject.StepID) == true then
        self:OnStepAllActionCreatingOver(TaskType, StepLuaObject.StepID)
      end
    end,
    [self.SubModuleConfig.StepState.CreatingFinish] = function()
      local TaskLuaObject = self:GetTargetTaskLuaObject(TaskType, StepLuaObject.ParentTaskID)
      if TaskLuaObject.CurrentStepID == StepLuaObject.StepID then
        self:AppendTaskStateStack(TaskType, TaskLuaObject.TaskID, self.SubModuleConfig.TaskState.CreatingFinish)
      end
    end,
    [self.SubModuleConfig.StepState.Ready] = function()
      local StepAllActions = StepLuaObject.Actions
      for k, v in ipairs(StepAllActions) do
        self:AppendActionStateStack(TaskType, v, self.SubModuleConfig.ActionState.Ready)
      end
      local StepAllPostActions = StepLuaObject.PostActions
      for k, v in ipairs(StepAllPostActions) do
        self:AppendActionStateStack(TaskType, v, self.SubModuleConfig.ActionState.Ready)
      end
      local FailedActions = StepLuaObject.FailedActions
      for k, v in pairs(FailedActions) do
        self:AppendActionStateStack(TaskType, v, self.SubModuleConfig.ActionState.Ready)
      end
      local FailedPostActions = StepLuaObject.FailedPostActions
      for k, v in pairs(FailedPostActions) do
        self:AppendActionStateStack(TaskType, v, self.SubModuleConfig.ActionState.Ready)
      end
      local TaskLuaObject = self:GetTargetTaskLuaObject(TaskType, StepLuaObject.ParentTaskID)
      if nil == TaskLuaObject then
        _SP.Logger.LogError("s_Common_TS_TaskInfoSystem:OnStepStateChange State Ready Task Obj nil")
        return
      end
      if TaskLuaObject.CurrentStepID == StepLuaObject.StepID and TaskLuaObject.CurrentState == self.SubModuleConfig.TaskState.InTask then
        self:AppendStepStateStack(TaskType, StepLuaObject.StepID, self.SubModuleConfig.StepState.InStep)
      else
        self:OnStepReady(TaskType, StepLuaObject.StepID)
      end
    end,
    [self.SubModuleConfig.StepState.InStep] = function()
      local StepAllActions = StepLuaObject.Actions
      for k, v in ipairs(StepAllActions) do
        self:AppendActionStateStack(TaskType, v, self.SubModuleConfig.ActionState.InLevelAction)
      end
      local FailedActions = StepLuaObject.FailedActions
      for k, v in pairs(FailedActions) do
        self:AppendActionStateStack(TaskType, v, self.SubModuleConfig.ActionState.InLevelAction)
      end
      local ParentTaskLuaObject = self:GetTargetTaskLuaObject(TaskType, StepLuaObject.ParentTaskID)
      ParentTaskLuaObject:SetCurrentStepID(StepLuaObject.StepID)
      self:CheckExecuteTask_OnPersistentStart(TaskType, StepLuaObject.ParentTaskID)
      if ParentTaskLuaObject.CurrentStepID == StepLuaObject.StepID then
        self.MultiCastDelegate_OnStepStart:Broadcast(TaskType, StepLuaObject.StepID, StepLuaObject.ParentTaskID)
      end
    end,
    [self.SubModuleConfig.StepState.Finished] = function()
      self.MultiCastDelegate_OnStepFinished:Broadcast(TaskType, StepLuaObject.StepID, StepLuaObject.ParentTaskID)
      local bHaveFailed = false
      local StepAllFailedActions = StepLuaObject.FailedActions
      for k, v in ipairs(StepAllFailedActions) do
        local ActionLuaObject = self:GetTargetActionLuaObject(TaskType, v)
        if nil ~= ActionLuaObject and ActionLuaObject.CurrentState > self.SubModuleConfig.ActionState.Settlement then
          bHaveFailed = true
        end
      end
      if true == bHaveFailed then
        return
      end
      local Actions = StepLuaObject.Actions
      for ActionIndex, ActionID in ipairs(Actions) do
        local actObj = self:GetTargetActionLuaObject(TaskType, ActionID)
        if nil ~= actObj and actObj.ActionTypeID == SubModuleConfig.DefaultActionType then
          self:AppendActionStateStack(TaskType, ActionID, self.SubModuleConfig.ActionState.Settlement)
          self:AppendActionStateStack(TaskType, ActionID, self.SubModuleConfig.ActionState.SettlementFinish)
        end
        self:AppendActionStateStack(TaskType, ActionID, self.SubModuleConfig.ActionState.Finished)
        self:OnStepFinished_CheckDestroyAction(TaskType, StepLuaObject.StepID)
      end
      local bWaitPostAction = false
      local StepAllPostActions = StepLuaObject.PostActions
      for k, ActionID in ipairs(StepAllPostActions) do
        self:AppendActionStateStack(TaskType, ActionID, self.SubModuleConfig.ActionState.InLevelAction)
        local PostActionObject = self:GetTargetActionLuaObject(TaskType, ActionID)
        if PostActionObject and PostActionObject.CurrentState < self.SubModuleConfig.ActionState.Finished then
          bWaitPostAction = true
        end
      end
      local TaskLuaObject = self:GetTargetTaskLuaObject(TaskType, StepLuaObject.ParentTaskID)
      if TaskLuaObject.CurrentStepID == StepLuaObject.StepID then
        self:OnTaskCurrentStepFinish(TaskType, TaskLuaObject.TaskID, StepLuaObject.StepID)
      else
      end
      self:CheckExecuteTask_OnPersistentEnd(TaskType, StepLuaObject.ParentTaskID, StepLuaObject.StepID)
      if not bWaitPostAction then
        self:PreDestroyTargetStep(TaskType, StepLuaObject.StepID, self.SubModuleConfig.DestroyTaskReason.StepFinished)
      end
    end,
    [self.SubModuleConfig.StepState.PreDestroy] = function()
      self:AppendStepStateStack(TaskType, StepLuaObject.StepID, self.SubModuleConfig.StepState.Destroyed)
    end,
    [self.SubModuleConfig.StepState.Destroyed] = function()
      self.DLink_InDestroyStepList:add(StepLuaObject.StepID, TaskType)
    end
  }
  StepLuaObject.CurrentState = ChangeTarget
  self.MultiCastDelegate_OnStepStateChange:Broadcast(TaskType, StepLuaObject.StepID)
  local ChangeTargetFun = EnterFunTbl[ChangeTarget]
  if type(ChangeTargetFun) == "function" then
    ChangeTargetFun(self)
  end
  return true
end

function s_Common_TS_TaskInfoSystem:GetTaskPriorityGroup(TaskType)
  if TaskType == EGameTaskType.QuestMain then
    return SubModuleConfig.TaskPriorityGroup.QuestMain
  end
  return SubModuleConfig.TaskPriorityGroup.Other
end

function s_Common_TS_TaskInfoSystem:GetOrCreateTaskTypeStateLists(PriorityGroup, TaskType)
  local PriorityGroupLists = self.TaskPriorityGroups[PriorityGroup]
  local TaskTypeLists = PriorityGroupLists[TaskType]
  if nil == TaskTypeLists then
    TaskTypeLists = {
      [SubModuleConfig.TaskStructEnum.Task] = _SP.DeclarationUtil.LuaDoublyLinkedList(),
      [SubModuleConfig.TaskStructEnum.Step] = _SP.DeclarationUtil.LuaDoublyLinkedList(),
      [SubModuleConfig.TaskStructEnum.Action] = _SP.DeclarationUtil.LuaDoublyLinkedList()
    }
    PriorityGroupLists[TaskType] = TaskTypeLists
  end
  return TaskTypeLists
end

function s_Common_TS_TaskInfoSystem:AddPendingAdvanceTarget(TaskStruct, TaskType, ObjectID)
  if nil == TaskStruct or nil == TaskType or nil == ObjectID then
    return false
  end
  local PriorityGroup = self:GetTaskPriorityGroup(TaskType)
  if TaskType == EGameTaskType.POIQuest and self.POITaskModule then
    local TaskID = self:GetTaskIDByObjectID(TaskStruct, TaskType, ObjectID)
    if nil ~= TaskID then
      local TaskLuaObject = self:GetTargetTaskLuaObject(TaskType, TaskID)
      local bInActive = self.POITaskModule:GetCurActivePOITaskID() == TaskID
      local bInTrack = self.POITaskModule:GetCurTrackTaskID() == TaskID
      if TaskLuaObject and TaskLuaObject.bNewTask == true and not bInActive and not bInTrack and TaskLuaObject.CurrentState < self.SubModuleConfig.TaskState.InTask then
        if self.NearPOITaskMap[TaskID] or self.FastPOITaskMap[TaskID] then
          PriorityGroup = SubModuleConfig.TaskPriorityGroup.NewTask
        else
          PriorityGroup = SubModuleConfig.TaskPriorityGroup.NewTaskSlow
        end
      end
    end
  end
  local TaskTypeLists = self:GetOrCreateTaskTypeStateLists(PriorityGroup, TaskType)
  local StateList = TaskTypeLists[TaskStruct]
  if nil ~= StateList:get(ObjectID) then
    return true
  end
  return StateList:add(ObjectID, true)
end

function s_Common_TS_TaskInfoSystem:RemovePendingAdvanceTarget(TaskStruct, TaskType, ObjectID)
  local PriorityGroup = self:GetTaskPriorityGroup(TaskType)
  self:RemovePendingAdvanceTargetByGroup(PriorityGroup, TaskStruct, TaskType, ObjectID)
  if TaskType == EGameTaskType.POIQuest then
    self:RemovePendingAdvanceTargetByGroup(SubModuleConfig.TaskPriorityGroup.NewTask, TaskStruct, TaskType, ObjectID)
    self:RemovePendingAdvanceTargetByGroup(SubModuleConfig.TaskPriorityGroup.NewTaskSlow, TaskStruct, TaskType, ObjectID)
  end
end

function s_Common_TS_TaskInfoSystem:RemovePendingAdvanceTargetByGroup(PriorityGroup, TaskStruct, TaskType, ObjectID)
  local PriorityGroupLists = self.TaskPriorityGroups[PriorityGroup]
  if nil == PriorityGroupLists then
    return false
  end
  local TaskTypeLists = PriorityGroupLists[TaskType]
  if nil == TaskTypeLists then
    return false
  end
  local StateList = TaskTypeLists[TaskStruct]
  if nil == StateList then
    return false
  end
  return StateList:remove(ObjectID)
end

function s_Common_TS_TaskInfoSystem:GetTaskIDByObjectID(TaskStruct, TaskType, ObjectID)
  local TaskID
  if TaskStruct == self.SubModuleConfig.TaskStructEnum.Task then
    TaskID = ObjectID
  elseif TaskStruct == self.SubModuleConfig.TaskStructEnum.Step then
    local StepObject = self:GetTargetStepLuaObject(TaskType, ObjectID)
    if nil ~= StepObject then
      TaskID = StepObject.ParentTaskID
    end
  elseif TaskStruct == self.SubModuleConfig.TaskStructEnum.Action then
    local ActionObject = self:GetTargetActionLuaObject(TaskType, ObjectID)
    if nil ~= ActionObject then
      TaskID = ActionObject.ParentTaskID
    end
  end
  return TaskID
end

function s_Common_TS_TaskInfoSystem:AdvanceAllActionState(PriorityGroup)
  local TaskStruct = SubModuleConfig.TaskStructEnum.Action
  local PriorityGroupLists = self.TaskPriorityGroups[PriorityGroup]
  for _, TaskType in ipairs(self.TaskTypeOrder) do
    local TaskTypeLists = PriorityGroupLists[TaskType]
    local dLink_PendingAdvanceAction = TaskTypeLists[TaskStruct]
    for actionID, _ in pairs(dLink_PendingAdvanceAction) do
      if ActionTickCount >= MaxActionTickCount then
        return
      end
      local ActionObject = self:GetTargetActionLuaObject(TaskType, actionID)
      if nil == ActionObject or 0 == #ActionObject.StateQueue then
        dLink_PendingAdvanceAction:remove(actionID)
      else
        local NextState = ActionObject.StateQueue[1]
        if NextState - ActionObject.CurrentState <= 1 or ActionObject.bMarkAsDestroy == true then
          self:AdvanceActionState(TaskType, ActionObject)
          ActionTickCount = ActionTickCount + 1
        end
      end
    end
  end
end

function s_Common_TS_TaskInfoSystem:AdvanceAllStepState(PriorityGroup)
  local TaskStruct = SubModuleConfig.TaskStructEnum.Step
  local PriorityGroupLists = self.TaskPriorityGroups[PriorityGroup]
  for _, TaskType in ipairs(self.TaskTypeOrder) do
    local TaskTypeLists = PriorityGroupLists[TaskType]
    local dLink_PendingAdvanceStep = TaskTypeLists[TaskStruct]
    for stepID, _ in pairs(dLink_PendingAdvanceStep) do
      if StepTickCount >= MaxStepTickCount then
        return
      end
      local StepObject = self:GetTargetStepLuaObject(TaskType, stepID)
      if nil == StepObject or 0 == #StepObject.StateQueue then
        dLink_PendingAdvanceStep:remove(stepID)
      else
        local NextState = StepObject.StateQueue[1]
        if NextState - StepObject.CurrentState <= 1 or StepObject.bMarkAsDestroy == true then
          local PreviousState = StepObject.StateQueue[1]
          if self:OnStepStateChange(TaskType, StepObject, NextState) and PreviousState == StepObject.StateQueue[1] then
            table.remove(StepObject.StateQueue, 1)
          end
          StepTickCount = StepTickCount + 1
        end
        if 0 == #StepObject.StateQueue then
          dLink_PendingAdvanceStep:remove(stepID)
        end
      end
    end
  end
end

function s_Common_TS_TaskInfoSystem:AdvanceAllTaskState(PriorityGroup)
  local TaskStruct = SubModuleConfig.TaskStructEnum.Task
  local PriorityGroupLists = self.TaskPriorityGroups[PriorityGroup]
  for _, TaskType in ipairs(self.TaskTypeOrder) do
    local TaskTypeLists = PriorityGroupLists[TaskType]
    local dLink_PendingAdvanceTask = TaskTypeLists[TaskStruct]
    for taskID, _ in pairs(dLink_PendingAdvanceTask) do
      if TaskTickCount >= MaxTaskTickCount then
        return
      end
      local TaskObject = self:GetTargetTaskLuaObject(TaskType, taskID)
      if nil == TaskObject or 0 == #TaskObject.StateQueue then
        dLink_PendingAdvanceTask:remove(taskID)
      else
        local NextState = TaskObject.StateQueue[1]
        if NextState - TaskObject.CurrentState <= 1 or TaskObject.bMarkAsDestroy == true then
          local PreviousState = TaskObject.StateQueue[1]
          if self:OnTaskStateChange(TaskType, TaskObject, NextState) and PreviousState == TaskObject.StateQueue[1] then
            table.remove(TaskObject.StateQueue, 1)
          end
          TaskTickCount = TaskTickCount + 1
        end
        if 0 == #TaskObject.StateQueue then
          dLink_PendingAdvanceTask:remove(taskID)
        end
      end
    end
  end
end

function s_Common_TS_TaskInfoSystem:TickAllAction()
  ActionTickCount = 0
  StepTickCount = 0
  TaskTickCount = 0
  ActionTickMakeCount = 0
  StepTickMakeCount = 0
  for _, PriorityGroup in ipairs(self.TaskPriorityGroupOrder) do
    self:AdvanceAllActionState(PriorityGroup)
    self:AdvanceAllStepState(PriorityGroup)
    self:AdvanceAllTaskState(PriorityGroup)
  end
  local makeInstanceDone = self.Queue_NeedMakeStep:Length() > 0
  while true == makeInstanceDone do
    local stepContext = self.Queue_NeedMakeStep:Dequeue()
    if nil ~= stepContext then
      local taskObj = self:GetTargetTaskLuaObject(stepContext.TaskType, stepContext.TaskID)
      local stepObj = self:GetTargetStepLuaObject(stepContext.TaskType, stepContext.StepID)
      if taskObj then
        if nil == stepObj then
          StepTickMakeCount = StepTickMakeCount + 1
          self:MakeNewStepInfo(stepContext.TaskType, taskObj, stepContext.StepID)
        end
        self:AppendStepStateStack(stepContext.TaskType, stepContext.StepID, self.SubModuleConfig.StepState.Loading)
      end
    end
    if StepTickMakeCount >= MaxStepTickMake or self.Queue_NeedMakeStep:IsEmpty() then
      makeInstanceDone = false
    end
    self.Pool_StepTemp:PushObject(stepContext)
  end
  makeInstanceDone = self.Queue_NeedMakeAction:Length() > 0
  while true == makeInstanceDone do
    local actContext = self.Queue_NeedMakeAction:Dequeue()
    if actContext then
      local taskObj = self:GetTargetTaskLuaObject(actContext.TaskType, actContext.TaskID)
      local stepObj = self:GetTargetStepLuaObject(actContext.TaskType, actContext.StepID)
      if taskObj and stepObj then
        local ret, ret_Reason = self:CheckAndMakeNewAction(actContext.TaskType, actContext.ActionID, taskObj, stepObj, actContext.ActionType)
        if true == ret then
          self:AppendActionStateStack(actContext.TaskType, actContext.ActionID, self.SubModuleConfig.ActionState.Loading)
        else
        end
      end
      ActionTickMakeCount = ActionTickMakeCount + 1
    end
    if ActionTickMakeCount >= MaxActionTickMake or self.Queue_NeedMakeAction:IsEmpty() then
      makeInstanceDone = false
    end
    self.Pool_ActionTemp:PushObject(actContext)
  end
end

function s_Common_TS_TaskInfoSystem:AdvanceActionState(TaskType, ActionObj)
  local stateChangeFunc
  if ActionObj.ActionType == SubModuleConfig.ActionType.PostAction then
    stateChangeFunc = self.OnPostActionStateChange
  elseif ActionObj.ActionType == SubModuleConfig.ActionType.FailedAction then
    stateChangeFunc = self.OnFailedActionStateChange
  elseif ActionObj.ActionType == SubModuleConfig.ActionType.FailedPostAction then
    stateChangeFunc = self.OnFailedPostActionStateChange
  else
    stateChangeFunc = self.OnActionStateChange
  end
  local preActState = ActionObj.StateQueue[1]
  if preActState and stateChangeFunc(self, TaskType, ActionObj, preActState) and preActState == ActionObj.StateQueue[1] then
    table.remove(ActionObj.StateQueue, 1)
    if 0 == #ActionObj.StateQueue then
      self:RemovePendingAdvanceTarget(SubModuleConfig.TaskStructEnum.Action, TaskType, ActionObj.ActionID)
    end
  end
end

function s_Common_TS_TaskInfoSystem:OnActionStateChange(TaskType, ActionLuaObject, ChangeTarget)
  if ActionLuaObject.CurrentState == ChangeTarget then
    _SP.Logger.LogWarn("s_Common_TS_TaskInfoSystem:OnActionStateChange ActionID : %s State Is Same : %s", tostring(ActionLuaObject.ActionID), tostring(_SP.FindValueKeyInTbl(self.SubModuleConfig.ActionState, ChangeTarget)))
    return true
  end
  local CurrentState = ActionLuaObject.CurrentState
  if 1 ~= ChangeTarget - CurrentState and ChangeTarget ~= self.SubModuleConfig.ActionState.PreDestroy then
    _SP.Logger.LogWarn("s_Common_TS_TaskInfoSystem:OnActionStateChange ActionID : %s State : %s", tostring(ActionLuaObject.ActionID), tostring(_SP.FindValueKeyInTbl(self.SubModuleConfig.ActionState, ChangeTarget)))
    return false
  end
  local enterHandler = self.ActionEnterHandler[ChangeTarget]
  if enterHandler and false == enterHandler(self, TaskType, ActionLuaObject) then
    return false
  end
  ActionLuaObject.CurrentState = ChangeTarget
  self.MultiCastDelegate_OnActionStateChange:Broadcast(TaskType, ActionLuaObject.ActionID, CurrentState)
  _SP.Logger.LogWithGFrameNumber("s_Common_TS_TaskInfoSystem:OnActionStateChange ActionID : %s Changed from Old State: %s TO New State : %s", tostring(ActionLuaObject.ActionID), tostring(_SP.FindValueKeyInTbl(self.SubModuleConfig.ActionState, CurrentState)), tostring(_SP.FindValueKeyInTbl(self.SubModuleConfig.ActionState, ChangeTarget)))
  local finishHandler = self.ActionFinishHandler[ChangeTarget]
  if finishHandler then
    finishHandler(self, TaskType, ActionLuaObject)
  end
  return true
end

function s_Common_TS_TaskInfoSystem:Req_ChangeActionState(TaskType, ActionLuaObject)
  local bNeedWaiting = self:IsActionNeedToWaitingToSettlement(TaskType, ActionLuaObject.ActionID)
  if true == bNeedWaiting then
    return self:Req_ChangeActionAndWait(TaskType, ActionLuaObject.ActionID)
  else
    self:Req_ChangeActionImmediately(TaskType, ActionLuaObject.ActionID)
    self:AppendActionStateStack(TaskType, ActionLuaObject.ActionID, self.SubModuleConfig.ActionState.SettlementFinish)
  end
  return true
end

function s_Common_TS_TaskInfoSystem:Req_ChangeActionAndWait(TaskType, ActionID)
  if self.bIsInSettlement == true then
    return false
  else
    _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_TASK_ACTION_UPDATE, {
      action_id = ActionID,
      progress = 1,
      task_type = TaskType
    }, false, nil, nil)
    self.bIsInSettlement = true
  end
end

function s_Common_TS_TaskInfoSystem:Req_ChangeActionImmediately(TaskType, ActionID)
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_TASK_ACTION_UPDATE, {
    action_id = ActionID,
    progress = 1,
    task_type = TaskType
  }, false, nil, nil)
end

function s_Common_TS_TaskInfoSystem:CheckActionHaveServer(ActionConfig)
  if ActionConfig.server_target_type ~= nil and 0 ~= ActionConfig.server_target_type then
    return true
  end
  return false
end

function s_Common_TS_TaskInfoSystem:CheckActionIsSave(ActionConfig)
  return ActionConfig.server_save == true or true == self:CheckActionHaveServer(ActionConfig)
end

function s_Common_TS_TaskInfoSystem:IsActionNeedToWaitingToSettlement(TaskType, ActionID)
  local ActionConfig = self:GetTargetActionConfig(TaskType, ActionID)
  local bHaveServer = self:CheckActionHaveServer(ActionConfig)
  local bIsSave = self:CheckActionIsSave(ActionConfig)
  if true == bHaveServer and true == bIsSave then
    return true
  end
  return false
end

function s_Common_TS_TaskInfoSystem:AddNotLoadPersistTaskToWorld(WorldID, TaskType, TaskID)
  local PersistTaskList = self.World2NotLoadPersistTasks[WorldID]
  if nil == PersistTaskList then
    PersistTaskList = _SP.DeclarationUtil.LuaDoublyLinkedList()
    self.World2NotLoadPersistTasks[WorldID] = PersistTaskList
  end
  PersistTaskList:add(TaskID, TaskType)
  local TaskTypeWorldsMap = self.TaskWorldsMap[TaskType]
  if nil == TaskTypeWorldsMap then
    TaskTypeWorldsMap = {}
    self.TaskWorldsMap[TaskType] = TaskTypeWorldsMap
  end
  local TaskWorldMap = TaskTypeWorldsMap[TaskID]
  if nil == TaskWorldMap then
    TaskWorldMap = {}
    TaskTypeWorldsMap[TaskID] = TaskWorldMap
  end
  TaskWorldMap[WorldID] = true
end

function s_Common_TS_TaskInfoSystem:RemoveNotLoadPersistTask(TaskType, TaskID)
  local TaskTypeWorldsMap = self.TaskWorldsMap[TaskType]
  if nil == TaskTypeWorldsMap then
    return
  end
  local TaskWorldMap = TaskTypeWorldsMap[TaskID]
  if nil == TaskWorldMap then
    return
  end
  local WorldIDList = {}
  for WorldID in pairs(TaskWorldMap) do
    table.insert(WorldIDList, WorldID)
  end
  for _, WorldID in ipairs(WorldIDList) do
    self:RemoveNotLoadPersistTaskFromWorld(WorldID, TaskType, TaskID)
  end
end

function s_Common_TS_TaskInfoSystem:RemoveNotLoadPersistTaskFromWorld(WorldID, TaskType, TaskID)
  if nil == WorldID or nil == TaskType or nil == TaskID then
    return
  end
  local PersistTaskList = self.World2NotLoadPersistTasks[WorldID]
  if nil ~= PersistTaskList then
    PersistTaskList:remove(TaskID)
  end
  local TaskTypeWorldsMap = self.TaskWorldsMap[TaskType]
  if nil == TaskTypeWorldsMap then
    return
  end
  local TaskWorldMap = TaskTypeWorldsMap[TaskID]
  if nil == TaskWorldMap then
    return
  end
  TaskWorldMap[WorldID] = nil
end

function s_Common_TS_TaskInfoSystem:CreatePersistentObject(TaskObject, WorldID, PersistentObjectInfo, bFromInit, bCreateByLA)
  if nil == TaskObject then
    _SP.Logger.LogError("s_Common_TS_TaskInfoSystem:CreatePersistentObject TaskObject == nil")
    return
  end
  if nil == PersistentObjectInfo then
    _SP.Logger.LogError("s_Common_TS_TaskInfoSystem:CreatePersistentObject PersistentObjectInfo == nil TaskID : %q", TaskObject.TaskID)
    return
  end
  local PersistentObjectIndex = PersistentObjectInfo.Index
  local ConfigTbl = TaskObject.TaskPersistentObjectTable
  local CurrentStepID = TaskObject.CurrentStepID
  local StepIndex = TaskObject:GetStepIDInTaskIndex(CurrentStepID)
  local bHaveCreated = PersistentObjectInfo.bHaveCreated
  local CurrentState = PersistentObjectInfo.CurrentState
  if nil == ConfigTbl[PersistentObjectIndex] then
    return
  end
  local ConfigRow = ConfigTbl[PersistentObjectIndex][StepIndex]
  if nil == ConfigRow then
    return
  end
  if ConfigRow.StepID_Start == CurrentStepID and 1 == ConfigRow.CreateByLA and not bCreateByLA then
    _SP.Logger.LogWithGFrameNumber("s_Common_TS_TaskInfoSystem:CreatePersistentObject Need CreateByLA, ID : %s TaskID : %s StepID : %s Index : %s", tostring(ConfigRow.ID), tostring(TaskObject.TaskID), tostring(CurrentStepID), tostring(PersistentObjectIndex))
    return
  end
  local TargetState = ConfigRow.StartState
  local bNeedBroadcast = false
  if not bHaveCreated then
    bNeedBroadcast = true
  end
  if TargetState ~= CurrentState and nil ~= TargetState then
    bNeedBroadcast = true
  end
  if bFromInit and ConfigRow.SystemType then
    if self.SubModuleConfig.PersistentInitBroadcast[ConfigRow.SystemType] then
      bNeedBroadcast = true
    else
      bNeedBroadcast = false
    end
  end
  if WorldID ~= ConfigRow.MapID then
    self:AddNotLoadPersistTaskToWorld(ConfigRow.MapID, TaskObject.TaskType, TaskObject.TaskID)
    bNeedBroadcast = false
  end
  if true == bNeedBroadcast then
    local ObjectInstanceID = self:MakeInstanceIDByPersistData(ConfigRow)
    _SP.Logger.LogWithGFrameNumber("s_Common_TS_TaskInfoSystem:CreatePersistentObject CreatePersist, ID: %q ObjectInstID: %d SystemType: %q TemplateID: %q TaskID: %q Index: %q StepID: %q TargetState: %q CurrentState: %q ObjectParam: %s ObjectParam2: %s", ConfigRow.ID, ObjectInstanceID, ConfigRow.SystemType, ConfigRow.TemplateID, TaskObject.TaskID, PersistentObjectIndex, CurrentStepID, TargetState, CurrentState, tostring(ConfigRow.ObjectParam), tostring(ConfigRow.ObjectParam2))
    self.MultiCastDelegate_OnTaskPersistentCreate:Broadcast(ConfigRow)
    TaskObject.TaskPersistentObjectInfo[PersistentObjectIndex].bHaveCreated = true
    TaskObject.TaskPersistentObjectInfo[PersistentObjectIndex].CurrentState = TargetState
    self:NotifyEditorPersistentObjectState(TaskObject, PersistentObjectIndex)
  end
end

function s_Common_TS_TaskInfoSystem:CheckExecuteTask_OnPersistentStart(TaskType, TaskID, bFromInit)
  local TargetTaskObject = self:GetTargetTaskLuaObject(TaskType, TaskID)
  if nil == TargetTaskObject then
    _SP.Logger.LogError("s_Common_TS_TaskInfoSystem:CheckExecuteTask_OnPersistentStart TargetTaskObject not found, TaskID : %q", TaskID)
    return
  end
  local CurrentStepID = TargetTaskObject.CurrentStepID
  local InfoTbl = TargetTaskObject.TaskPersistentObjectInfo
  local worldID = 0
  if nil == self.WorldRegionModule then
  else
    worldID = self.WorldRegionModule:GetWorldID()
  end
  for Index, PersistentObjectInfo in pairs(InfoTbl) do
    self:CreatePersistentObject(TargetTaskObject, worldID, PersistentObjectInfo, bFromInit)
  end
end

function s_Common_TS_TaskInfoSystem:CreatePersistentObjectByID(TaskType, TaskID, PersistentTableID, ActionID)
  local TaskObject = self:GetTargetTaskLuaObject(TaskType, TaskID)
  if nil == TaskObject then
    _SP.Logger.LogError("s_Common_TS_TaskInfoSystem:CreatePersistentObjectByID TaskObject == nil TaskType : %s TaskID : %s PersistentTableID : %s", tostring(TaskType), tostring(TaskID), tostring(PersistentTableID))
    return false
  end
  local ConfigRow = TaskObject:GetTaskPersistConfigByID(PersistentTableID)
  if nil == ConfigRow then
    _SP.Logger.LogError("s_Common_TS_TaskInfoSystem:CreatePersistentObjectByID ConfigRow == nil TaskID : %s PersistentTableID : %s", tostring(TaskID), tostring(PersistentTableID))
    return false
  end
  local CurrentStepID = TaskObject.CurrentStepID
  if ConfigRow.StepID_Start ~= CurrentStepID then
    self:ShowTaskErrorPanel(string.format("s_Common_TS_TaskInfoSystem:CreatePersistentObjectByID StepID_Start mismatch TaskID : %s PersistentTableID : %s StepID_Start : %s CurrentStepID : %s ActionID: %s", tostring(TaskID), tostring(PersistentTableID), tostring(ConfigRow.StepID_Start), tostring(CurrentStepID), tostring(ActionID)))
    return false
  end
  if 1 ~= ConfigRow.CreateByLA then
    self:ShowTaskErrorPanel(string.format("s_Common_TS_TaskInfoSystem:CreatePersistentObjectByID ConfigRow.CreateByLA is false, TaskID : %s PersistentTableID : %s ActionID: %s", tostring(TaskID), tostring(PersistentTableID), tostring(ActionID)))
    return false
  end
  local PersistentObjectInfo = TaskObject.TaskPersistentObjectInfo and TaskObject.TaskPersistentObjectInfo[ConfigRow.Index]
  if nil == PersistentObjectInfo then
    _SP.Logger.LogError("s_Common_TS_TaskInfoSystem:CreatePersistentObjectByID PersistentObjectInfo == nil TaskID : %s PersistentTableID : %s Index : %s", tostring(TaskID), tostring(PersistentTableID), tostring(ConfigRow.Index))
    return false
  end
  local worldID = 0
  if nil == self.WorldRegionModule then
  else
    worldID = self.WorldRegionModule:GetWorldID()
  end
  self:CreatePersistentObject(TaskObject, worldID, PersistentObjectInfo, false, true)
  return true
end

function s_Common_TS_TaskInfoSystem:RemovePersistentObject(TaskObject, CurrentStepID, PersistentObjectInfo)
  if nil == TaskObject then
    _SP.Logger.LogError("s_Common_TS_TaskInfoSystem:RemovePersistentObject TaskObject == nil")
    return
  end
  if nil == PersistentObjectInfo then
    _SP.Logger.LogError("s_Common_TS_TaskInfoSystem:RemovePersistentObject PersistentObjectInfo == nil TaskID : %q", TaskObject.TaskID)
    return
  end
  local PersistentObjectIndex = PersistentObjectInfo.Index
  local ConfigTbl = TaskObject.TaskPersistentObjectTable
  local StepIndex = TaskObject:GetStepIDInTaskIndex(CurrentStepID)
  local NextStepIndex = StepIndex + 1
  local bHaveCreated = PersistentObjectInfo.bHaveCreated
  if nil == ConfigTbl[PersistentObjectIndex] then
    return
  end
  local ConfigRow = ConfigTbl[PersistentObjectIndex][StepIndex]
  if nil == ConfigRow then
    return
  end
  if true ~= bHaveCreated then
    return
  end
  local NextStepIndexConfigRow = ConfigTbl[PersistentObjectIndex][NextStepIndex]
  local bNeedCreate = false
  if nil == NextStepIndexConfigRow then
    bNeedCreate = false
  else
    bNeedCreate = true
  end
  if false == bNeedCreate then
    local ObjectInstanceID = self:MakeInstanceIDByPersistData(ConfigRow)
    local TargetState = ConfigRow.StartState
    local CurrentState = PersistentObjectInfo.CurrentState
    _SP.Logger.LogWithGFrameNumber("s_Common_TS_TaskInfoSystem:RemovePersistentObject DestroyPersist, ID: %q ObjectInstID: %d SystemType: %q TemplateID: %q TaskID: %q Index: %q StepID: %q TargetState: %q CurrentState: %q ObjectParam: %s ObjectParam2: %s", ConfigRow.ID, ObjectInstanceID, ConfigRow.SystemType, ConfigRow.TemplateID, TaskObject.TaskID, PersistentObjectIndex, CurrentStepID, TargetState, CurrentState, tostring(ConfigRow.ObjectParam), tostring(ConfigRow.ObjectParam2))
    self.MultiCastDelegate_OnTaskPersistentDestroy:Broadcast(ConfigRow, TaskObject.DestroyReason)
    TaskObject.TaskPersistentObjectInfo[PersistentObjectIndex].bHaveCreated = false
    self:NotifyEditorPersistentObjectState(TaskObject, PersistentObjectIndex)
  end
end

function s_Common_TS_TaskInfoSystem:RemovePersistentObjectByID(TaskType, TaskID, PersistentTableID, ActioID)
  local TaskObject = self:GetTargetTaskLuaObject(TaskType, TaskID)
  if nil == TaskObject then
    _SP.Logger.LogError("s_Common_TS_TaskInfoSystem:RemovePersistentObjectByID TaskObject == nil TaskType : %s TaskID : %s PersistentTableID : %s", tostring(TaskType), tostring(TaskID), tostring(PersistentTableID))
    return false
  end
  local ConfigRow = TaskObject:GetTaskPersistConfigByID(PersistentTableID)
  if nil == ConfigRow then
    _SP.Logger.LogError("s_Common_TS_TaskInfoSystem:RemovePersistentObjectByID ConfigRow == nil TaskID : %s PersistentTableID : %s", tostring(TaskID), tostring(PersistentTableID))
    return false
  end
  local CurrentStepID = TaskObject.CurrentStepID
  if ConfigRow.StepID_End ~= CurrentStepID then
    self:ShowTaskErrorPanel(string.format("s_Common_TS_TaskInfoSystem:RemovePersistentObjectByID StepID_End mismatch TaskID : %s PersistentTableID : %s StepID_End : %s CurrentStepID : %s ActionID: %s", tostring(TaskID), tostring(PersistentTableID), tostring(ConfigRow.StepID_End), tostring(CurrentStepID), tostring(ActioID)))
    return false
  end
  if 1 ~= ConfigRow.RemoveByLA then
    self:ShowTaskErrorPanel(string.format("s_Common_TS_TaskInfoSystem:RemovePersistentObjectByID ConfigRow.RemoveByLA is false, TaskID : %s PersistentTableID : %s ActionID: %s", tostring(TaskID), tostring(PersistentTableID), tostring(ActioID)))
    return false
  end
  local PersistentObjectInfo = TaskObject.TaskPersistentObjectInfo and TaskObject.TaskPersistentObjectInfo[ConfigRow.Index]
  if nil == PersistentObjectInfo then
    _SP.Logger.LogError("s_Common_TS_TaskInfoSystem:RemovePersistentObjectByID PersistentObjectInfo == nil TaskID : %s PersistentTableID : %s Index : %s", tostring(TaskID), tostring(PersistentTableID), tostring(ConfigRow.Index))
    return false
  end
  self:RemovePersistentObject(TaskObject, CurrentStepID, PersistentObjectInfo)
  return true
end

function s_Common_TS_TaskInfoSystem:CheckExecuteTask_OnPersistentEnd(TaskType, TaskID, CurrentStepID)
  local TargetTaskObject = self:GetTargetTaskLuaObject(TaskType, TaskID)
  if nil == TargetTaskObject then
    _SP.Logger.LogError("s_Common_TS_TaskInfoSystem:CheckExecuteTask_OnPersistentEnd TargetTaskObject == nil TaskID : %s", tostring(TaskID))
    return
  end
  local InfoTbl = TargetTaskObject.TaskPersistentObjectInfo
  for Index, PersistentObjectInfo in pairs(InfoTbl) do
    self:RemovePersistentObject(TargetTaskObject, CurrentStepID, PersistentObjectInfo)
  end
end

function s_Common_TS_TaskInfoSystem:OnPostActionStateChange(TaskType, PostActionLuaObject, ChangeTarget)
  if PostActionLuaObject.CurrentState == ChangeTarget then
    _SP.Logger.LogWarn("s_Common_TS_TaskInfoSystem:OnPostActionStateChange Whitelist ActionID : %s State Is Same : %s", tostring(PostActionLuaObject.ActionID), tostring(_SP.FindValueKeyInTbl(self.SubModuleConfig.ActionState, ChangeTarget)))
    return true
  end
  local CurrentState = PostActionLuaObject.CurrentState
  if 1 ~= ChangeTarget - CurrentState and ChangeTarget ~= self.SubModuleConfig.ActionState.PreDestroy then
    _SP.Logger.LogWarn("s_Common_TS_TaskInfoSystem:OnPostActionStateChange PostActionID : %s State : %s", tostring(PostActionLuaObject.ActionID), tostring(_SP.FindValueKeyInTbl(self.SubModuleConfig.ActionState, ChangeTarget)))
    return false
  end
  _SP.Logger.LogWithGFrameNumber("s_Common_TS_TaskInfoSystem:OnPostActionStateChange PostActionID : %s CurrentState : %s NextState : %s", tostring(PostActionLuaObject.ActionID), tostring(_SP.FindValueKeyInTbl(self.SubModuleConfig.ActionState, CurrentState)), tostring(_SP.FindValueKeyInTbl(self.SubModuleConfig.ActionState, ChangeTarget)))
  PostActionLuaObject.CurrentState = ChangeTarget
  self.MultiCastDelegate_OnActionStateChange:Broadcast(TaskType, PostActionLuaObject.ActionID, CurrentState)
  local handler = self.PostActionHandler[ChangeTarget]
  if handler then
    handler(self, TaskType, PostActionLuaObject)
  end
  return true
end

function s_Common_TS_TaskInfoSystem:OnFailedActionStateChange(TaskType, FailedActionLuaObject, ChangeTarget)
  if FailedActionLuaObject.CurrentState == ChangeTarget then
    _SP.Logger.LogWarn("s_Common_TS_TaskInfoSystem:OnActionStateChange ActionID : %s State Is Same : %s", tostring(FailedActionLuaObject.ActionID), tostring(_SP.FindValueKeyInTbl(self.SubModuleConfig.ActionState, ChangeTarget)))
    return true
  end
  local CurrentState = FailedActionLuaObject.CurrentState
  if 1 ~= ChangeTarget - CurrentState and ChangeTarget ~= self.SubModuleConfig.ActionState.PreDestroy then
    _SP.Logger.LogWarn("s_Common_TS_TaskInfoSystem:OnFailedActionStateChange FailedActionID : %s State : %s", tostring(FailedActionLuaObject.ActionID), tostring(_SP.FindValueKeyInTbl(self.SubModuleConfig.ActionState, ChangeTarget)))
    return false
  end
  _SP.Logger.LogWithGFrameNumber("s_Common_TS_TaskInfoSystem:OnFailedActionStateChange FailedActionID : %s CurrentState : %s NextState : %s", tostring(FailedActionLuaObject.ActionID), tostring(_SP.FindValueKeyInTbl(self.SubModuleConfig.ActionState, CurrentState)), tostring(_SP.FindValueKeyInTbl(self.SubModuleConfig.ActionState, ChangeTarget)))
  FailedActionLuaObject.CurrentState = ChangeTarget
  self.MultiCastDelegate_OnActionStateChange:Broadcast(TaskType, FailedActionLuaObject.ActionID, CurrentState)
  local handler = self.FailedActionHandler[ChangeTarget]
  if handler then
    handler(self, TaskType, FailedActionLuaObject)
  end
  return true
end

function s_Common_TS_TaskInfoSystem:OnFailedPostActionStateChange(TaskType, FailedPostActionLuaObject, ChangeTarget)
  if FailedPostActionLuaObject.CurrentState == ChangeTarget then
    _SP.Logger.LogWarn("s_Common_TS_TaskInfoSystem:OnFailedPostActionStateChange ActionID : %s State Is Same : %s", tostring(FailedPostActionLuaObject.ActionID), tostring(_SP.FindValueKeyInTbl(self.SubModuleConfig.ActionState, ChangeTarget)))
    return true
  end
  local CurrentState = FailedPostActionLuaObject.CurrentState
  if 1 ~= ChangeTarget - CurrentState and ChangeTarget ~= self.SubModuleConfig.ActionState.PreDestroy then
    _SP.Logger.LogWarn("s_Common_TS_TaskInfoSystem:OnFailedPostActionStateChange FailedActionID : %s State : %s", tostring(FailedPostActionLuaObject.ActionID), tostring(_SP.FindValueKeyInTbl(self.SubModuleConfig.ActionState, ChangeTarget)))
    return false
  end
  _SP.Logger.LogWithGFrameNumber("s_Common_TS_TaskInfoSystem:OnFailedPostActionStateChange FailedActionID : %s CurrentState : %s NextState : %s", tostring(FailedPostActionLuaObject.ActionID), tostring(_SP.FindValueKeyInTbl(self.SubModuleConfig.ActionState, CurrentState)), tostring(_SP.FindValueKeyInTbl(self.SubModuleConfig.ActionState, ChangeTarget)))
  FailedPostActionLuaObject.CurrentState = ChangeTarget
  self.MultiCastDelegate_OnActionStateChange:Broadcast(TaskType, FailedPostActionLuaObject.ActionID, CurrentState)
  local handler = self.FailedPostActionHandler[ChangeTarget]
  if handler then
    handler(self, TaskType, FailedPostActionLuaObject)
  end
  return true
end

function s_Common_TS_TaskInfoSystem:MakeNewTaskInfo(TaskType, TaskInfo)
  local TaskID = TaskInfo.task_id
  local TaskConfig = self:GetTargetTaskConfig(TaskType, TaskID)
  if nil == TaskConfig then
    self:WarningOrErrorPanel("s_Common_TS_TaskInfoSystem:MakeNewTaskInfo can not find config TaskID : %s TaskType : %s", tostring(TaskID), tostring(TaskType))
    return nil
  end
  _SP.Logger.LogWithGFrameNumber("s_Common_TS_TaskInfoSystem:MakeNewTaskInfo TaskID : %s TaskType : %s", tostring(TaskID), tostring(TaskType))
  local TaskObj = self.TaskSysPoolMgr:GetPoolObject(SubModuleConfig.TaskClassName, TaskType, TaskID, TaskConfig, TaskInfo)
  TaskObj.ParentSystem = self
  TaskObj:InitializePersistentInfo()
  self.AllTask[TaskType][TaskID] = TaskObj
  local NotifySystem = self:GetSubModuleOtherSystem("TaskEditorNotify")
  if NotifySystem and TaskObj.LocalVars then
    for VarID, Value in pairs(TaskObj.LocalVars) do
      NotifySystem:NotifyTaskLocalVarChanged(TaskType, TaskID, VarID, Value)
    end
  end
  return self.AllTask[TaskType][TaskID]
end

function s_Common_TS_TaskInfoSystem:StartCreateTask(TaskType, TaskInfo, bNewTask)
  if nil == TaskInfo or nil == TaskInfo.task_id then
    _SP.Logger.LogError("s_Common_TS_TaskInfoSystem:StartCreateTask TaskInfo is invalid")
    return false
  end
  local TaskID = TaskInfo.task_id
  local CurrentStepInfo = TaskInfo.current_step
  local CurrentStepID = CurrentStepInfo and CurrentStepInfo.step_id
  if nil == CurrentStepID then
    _SP.Logger.LogError("s_Common_TS_TaskInfoSystem:StartCreateTask current_step is invalid, TaskID : %s TaskType : %s", tostring(TaskID), tostring(TaskType))
    return false
  end
  if self:GetTargetTaskLuaObject(TaskType, TaskID) then
    _SP.Logger.LogError("s_Common_TS_TaskInfoSystem:StartCreateTask Task Already Exist, TaskID : %s TaskType : %s", tostring(TaskID), tostring(TaskType))
    return false
  end
  local TaskUIConfig = TaskInfoUtil.GetTaskUIConfig(TaskType, TaskID)
  if TaskUIConfig and 1 == TaskUIConfig.TrackToLoad then
    if self.TaskNav then
      local CurTrackTaskID = self.TaskNav:GetCurTrackTaskID()
      local AllowLoadTask = CurTrackTaskID == TaskID or self:CheckIsTaskInCurTrackLoadTaskList(TaskType, TaskID, CurTrackTaskID)
      if not AllowLoadTask then
        self:AddUnLoadTask(TaskType, TaskID, CurrentStepID)
        _SP.Logger.LogWithGFrameNumber("s_Common_TS_TaskInfoSystem:StartCreateTask  WaitTrackToLoad, TaskID : %s TaskType : %s, CurTrackTaskID: %s", tostring(TaskID), tostring(TaskType), tostring(CurTrackTaskID))
        self.MultiCastDelegate_OnUnloadTaskStart:Broadcast(TaskType, TaskID, bNewTask or false)
        return true
      else
      end
    else
      self:AddUnLoadTask(TaskType, TaskID, CurrentStepID)
      _SP.Logger.LogWithGFrameNumber("s_Common_TS_TaskInfoSystem:StartCreateTask No TaskNavModule TaskID : %s TaskType : %s", tostring(TaskID), tostring(TaskType))
      return true
    end
  end
  local NewTask = self:MakeNewTaskInfo(TaskType, TaskInfo)
  if NewTask then
    self:RemoveUnLoadTask(TaskType, TaskID)
    NewTask.bNewTask = bNewTask
    if NewTask.TaskActiveState then
      self:AppendTaskStateStack(TaskType, TaskID, self.SubModuleConfig.TaskState.Loading)
      if self.ParentSubModule:GetBIsActive() == true then
        self:AppendTaskStateStack(TaskType, TaskID, self.SubModuleConfig.TaskState.InTask)
      end
      self.MultiCastDelegate_OnTaskStart:Broadcast(TaskType, TaskID, bNewTask or false)
    else
    end
  else
    _SP.Logger.LogError("s_Common_TS_TaskInfoSystem:StartCreateTask Task create failed, TaskID : %s TaskType : %s", tostring(TaskID), tostring(TaskType))
  end
  return nil ~= NewTask
end

function s_Common_TS_TaskInfoSystem:AddUnLoadTask(TaskType, TaskID, CurrentStepID)
  if self.UnloadTasks[TaskType] == nil then
    self.UnloadTasks[TaskType] = {}
  end
  self.UnloadTasks[TaskType][TaskID] = CurrentStepID
end

function s_Common_TS_TaskInfoSystem:RemoveUnLoadTask(TaskType, TaskID)
  if self.UnloadTasks[TaskType] == nil then
    return
  end
  if self.UnloadTasks[TaskType][TaskID] == nil then
    return
  end
  self.UnloadTasks[TaskType][TaskID] = nil
end

function s_Common_TS_TaskInfoSystem:MakeNewStepInfo(TaskType, ParentTaskInfo, StepID)
  local StepConfig = self:GetTargetStepConfig(TaskType, StepID)
  if nil == StepConfig then
    self:WarningOrErrorPanel("s_Common_TS_TaskInfoSystem:MakeNewStepInfo can not find config StepID : %s Check Excel TaskType : %s", tostring(StepID), tostring(TaskType))
    return
  end
  if nil ~= self.AllPreStartTaskInfoList and nil ~= self.AllPreStartTaskInfoList[TaskType][ParentTaskInfo.TaskID] then
    _SP.Logger.LogError("s_Common_TS_TaskInfoSystem:MakeNewStepInfo PreStartTaskInfoList[ParentTaskInfo.TaskID] is not nil StepID : %s", tostring(StepID))
    return
  end
  _SP.Logger.LogWithGFrameNumber("s_Common_TS_TaskInfoSystem:MakeNewStepInfo StepID : %s TaskType :%s", tostring(StepID), tostring(TaskType))
  local StepObj = self.TaskSysPoolMgr:GetPoolObject(SubModuleConfig.StepClassName, StepID, StepConfig)
  StepObj.ParentSystem = self
  StepObj.IndexInParentTask = ParentTaskInfo:GetStepIDInTaskIndex(StepID)
  self.AllStep[TaskType][StepID] = StepObj
  return self.AllStep[TaskType][StepID]
end

function s_Common_TS_TaskInfoSystem:MakeNewActionInfo(TaskType, ParentTaskInfo, ParentStepInfo, ActionID, ActionType)
  local ActionConfig = self:GetTargetActionConfig(TaskType, ActionID)
  if nil == ActionConfig then
    self:WarningOrErrorPanel("s_Common_TS_TaskInfoSystem:MakeNewActionInfo can not find config ActionID : %s Check Excel TaskType : %s", tostring(ActionID), tostring(TaskType))
    return nil, SubModuleConfig.ELevelActionCreateFailedReason.ConfigNotFound
  end
  if nil ~= self.AllPreStartTaskInfoList[TaskType] and nil ~= self.AllPreStartTaskInfoList[TaskType][ParentTaskInfo.TaskID] then
    _SP.Logger.LogWarn("s_Common_TS_TaskInfoSystem:MakeNewStepInfo PreStartTaskInfoList[ParentTaskInfo.TaskID] is not nil ActionID : %s", tostring(ActionID))
    return nil, SubModuleConfig.ELevelActionCreateFailedReason.CreatedSame
  end
  _SP.Logger.LogWithGFrameNumber("s_Common_TS_TaskInfoSystem:MakeNewActionInfo ActionID : %s TaskType : %s", tostring(ActionID), tostring(TaskType))
  local actionObj = self.TaskSysPoolMgr:GetPoolObject(SubModuleConfig.ActionClassName, TaskType, ActionID, ActionConfig)
  local levelActionObj = self.TaskSysPoolMgr:GetPoolObject(self:GetLevelActionName(actionObj.ActionTypeID), ActionConfig, self, self.ParentSubModule)
  actionObj.ParentSystem = self
  actionObj.ParentTaskID = ParentTaskInfo.TaskID
  actionObj.ParentStepID = ParentStepInfo.StepID
  actionObj.ActionType = ActionType
  actionObj:MakeActionInstance(levelActionObj)
  self.AllAction[TaskType][ActionID] = actionObj
  local Progress, ProgressMax = actionObj.ActionInstance:TryGetCurrentProgress()
  self:GetTargetStepLuaObject(TaskType, ParentStepInfo.StepID):UpdateActionProgress(ActionID, Progress, ProgressMax)
  return self.AllAction[TaskType][ActionID]
end

function s_Common_TS_TaskInfoSystem:InitPOITaskRangeMgr()
  local POITaskConfigMap = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_TaskTaskUITable_POI)
  for _, POITaskConfig in pairs(POITaskConfigMap) do
    local TaskID = POITaskConfig.ID
    if self.AllTask[EGameTaskType.POIQuest][TaskID] == nil then
      if POITaskConfig.POI_Point then
        local PositionList = _SP.SPUtil.split(POITaskConfig.POI_Point, ",")
        local X, Y, Z = tonumber(PositionList[1]), tonumber(PositionList[2]), tonumber(PositionList[3])
        if X and Y and Z then
          self.POIRangeMgr:AddRangeByRadius(TaskID, X, Y, Z, 3000)
        end
      else
        self.FastPOITaskMap[TaskID] = true
      end
    end
  end
end

function s_Common_TS_TaskInfoSystem:OnGetTaskList(msgInfo)
  _SP.Logger.LogWithGFrameNumber("s_Common_TS_TaskInfoSystem:OnGetTaskList")
  if nil == msgInfo or nil == msgInfo.task_data then
    self:ReleaseTaskDataHandler(true)
    _SP.Logger.LogWarn("s_Common_TS_TaskInfoSystem:OnGetTaskList task_data == nil")
    return
  end
  if nil ~= msgInfo.task_data.finished_tasks then
    for _, val in pairs(msgInfo.task_data.finished_tasks) do
      self:AddFinishedTask(val.task_type, val.task_id)
      self:RemoveUnLoadTask(val.task_type, val.task_id)
    end
  end
  if nil == msgInfo.task_data.processing_tasks then
    self:ReleaseTaskDataHandler(true)
    _SP.Logger.LogWarn("s_Common_TS_TaskInfoSystem:OnGetTaskList msgInfo.task_data.processing_tasks == nil")
    return
  end
  if self.IsRebuildTask then
    self.IsRebuildTask = false
    self:TaskProgressAlignment(msgInfo)
    return
  end
  local bCreateTask = false
  if #msgInfo.task_data.processing_tasks > 0 then
    for i, TaskInfo in ipairs(msgInfo.task_data.processing_tasks) do
      local TaskID = TaskInfo.task_id
      local TaskType = TaskInfo.task_type
      if nil == self:GetTargetTaskLuaObject(TaskType, TaskID) then
        local CreateSuccess = self:StartCreateTask(TaskType, TaskInfo)
        if CreateSuccess then
          bCreateTask = true
        else
          _SP.Logger.LogWarn("s_Common_TS_TaskInfoSystem:OnGetTaskList failed TaskID: %s", tostring(TaskID))
        end
      end
    end
  end
  for taskType, taskInfoTbl in pairs(self.AllTask) do
    for taskID, taskObj in pairs(taskInfoTbl) do
      self:CheckExecuteTask_OnPersistentStart(taskType, taskID, true)
    end
  end
  self.bHaveGetTaskList = true
  self:ReleaseTaskDataHandler()
  self.MultiCastDelegate_OnGetTaskList:Broadcast(bCreateTask)
  if false == self.bActiveFinished then
    self:InitPOITaskRangeMgr()
  end
end

function s_Common_TS_TaskInfoSystem:TaskProgressAlignment(msgInfo)
  _SP.Logger.LogWithGFrameNumber("s_Common_TS_TaskInfoSystem:TaskProgressAlignment")
  self.bIsInSettlement = false
  local needRebuildTasks = {}
  for i, finishedTaskInfo in ipairs(msgInfo.task_data.finished_tasks) do
    local taskObjList = self.AllTask[finishedTaskInfo.task_type]
    local taskObj = taskObjList and taskObjList[finishedTaskInfo.task_id]
    if taskObj then
      taskObj.bServerFinished = true
    end
    if taskObj and taskObj.CurrentState <= self.SubModuleConfig.TaskState.InTask then
      self:PreDestroyTargetTask(taskObj.TaskType, taskObj.TaskID, self.SubModuleConfig.DestroyTaskReason.NetWorkError)
    end
  end
  for _, taskInfo in ipairs(msgInfo.task_data.processing_tasks) do
    local taskObjList = self.AllTask[taskInfo.task_type]
    local taskObj = taskObjList and taskObjList[taskInfo.task_id]
    if taskObj and taskObj.DestroyReason <= self.SubModuleConfig.DestroyTaskReason.StepFinished then
      local serverStepIndex = taskObj:GetStepIDInTaskIndex(taskInfo.current_step.step_id)
      if serverStepIndex < taskObj.CurrentStepIndex then
        for stepIdx = serverStepIndex, taskObj.CurrentStepIndex do
          local bMaxStep = stepIdx == taskObj.CurrentStepIndex
          local stepID = taskObj.StepList[stepIdx]
          local StepConfig = self:GetTargetStepConfig(taskInfo.task_type, stepID)
          for _, actID in ipairs(StepConfig.actions) do
            if bMaxStep then
              local actObj = self:GetTargetActionLuaObject(taskInfo.task_type, actID)
              if actObj then
                if actObj.CurrentState >= self.SubModuleConfig.ActionState.Settlement then
                  self:Req_ChangeActionImmediately(taskInfo.task_type, actID)
                end
              else
                local actCfg = self:GetTargetActionConfig(taskInfo.task_type, actID)
                if nil ~= actCfg then
                  local ret, _ = self:IsActionInMap(actCfg.MapID)
                  if ret then
                    self:Req_ChangeActionImmediately(taskInfo.task_type, actID)
                  end
                else
                  _SP.Logger.LogCfgError("P_TaskActions_QuestMain", actID, nil, "not Found")
                end
              end
            else
              self:Req_ChangeActionImmediately(taskInfo.task_type, actID)
            end
          end
        end
      elseif serverStepIndex > taskObj.CurrentStepIndex then
        self:OnTaskRebuild(taskObj.TaskType, taskObj.TaskID, taskInfo, self.SubModuleConfig.DestroyTaskReason.NetWorkError)
      else
        for _, actionInfo in ipairs(taskInfo.current_step.actions) do
          local actObj = self:GetTargetActionLuaObject(taskInfo.task_type, actionInfo.action_id)
          if actionInfo.progress > 0 then
            self:OnSettlementAction(taskInfo.task_type, actionInfo.action_id)
          elseif nil == actObj then
            local actCfg = self:GetTargetActionConfig(taskInfo.task_type, actionInfo.action_id)
            local ret, _ = self:IsActionInMap(actCfg.MapID)
            if ret then
              self:Req_ChangeActionImmediately(taskInfo.task_type, actionInfo.action_id)
            else
            end
          elseif actObj and actObj.CurrentState >= self.SubModuleConfig.ActionState.Settlement then
            self:Req_ChangeActionImmediately(taskInfo.task_type, actionInfo.action_id)
          elseif actObj.CurrentState >= self.SubModuleConfig.ActionState.Settlement then
            self:Req_ChangeActionImmediately(taskInfo.task_type, actionInfo.action_id)
          end
        end
      end
    elseif taskObj and taskObj.bMarkAsDestroy then
    else
      if taskObj then
        _SP.Logger.LogError("s_Common_TS_TaskInfoSystem:TaskProgressAlignment taskObj Exist Exception - Task[%s] Reason[%s]", tostring(taskObj.TaskID), tostring(taskObj.DestroyReason))
      end
      table.insert(needRebuildTasks, taskInfo)
    end
  end
  if #needRebuildTasks > 0 then
    for _, newTaskInfo in ipairs(needRebuildTasks) do
      self:StartCreateTask(newTaskInfo.task_type, newTaskInfo)
    end
  end
  self:ReleaseTaskDataHandler()
end

function s_Common_TS_TaskInfoSystem:ReleaseTaskDataHandler(bBreakOut)
  _SP.Logger.LogWithGFrameNumber("s_Common_TS_TaskInfoSystem:TaskInfoSystem GetTaskInfo Handler Release.")
  if self.WaitingListHandle_TaskDataInit ~= nil then
    self.WaitingListHandle_TaskDataInit:OnWaitingOver()
    self.WaitingListHandle_TaskDataInit = nil
  end
  if nil ~= self.WaitingListHandle_Initialize then
    self.WaitingListHandle_Initialize:OnWaitingOver()
    self.bIsInPreLoadTask = false
    self.WaitingListHandle_Initialize = nil
    self.TaskInfoSystemLoadMode = self.SubModuleConfig.TaskInfoSystemLoadMode.Normal
  end
  if nil ~= self.WaitingListHandle_Resume then
    self.WaitingListHandle_Resume:OnWaitingOver()
    self.WaitingListHandle_Resume = nil
    _SP.Logger.LogWithGFrameNumber("s_Common_TS_TaskInfoSystem:TaskInfoSystem Resume OVER.")
  end
  if bBreakOut then
    self:EnableMaxTickCount()
  end
  self:ReleaseReconnectWaiting()
end

function s_Common_TS_TaskInfoSystem:ReleaseReconnectWaiting()
  if self.WaitingListHandle_Reconnect ~= nil then
    _SP.Logger.Log("s_Common_TS_TaskInfoSystem:ReleaseReconnectWaiting")
    self.WaitingListHandle_Reconnect:OnWaitingOver()
    self.WaitingListHandle_Reconnect = nil
  end
end

function s_Common_TS_TaskInfoSystem:RequestTaskListInfo(WaitingList, bRebuild)
  if true == bRebuild then
    self.IsRebuildTask = true
  end
  if WaitingList then
    self.WaitingListHandle_TaskDataInit = WaitingList:RegisterWaitingList(self.ParentSubModule.SubModulePath .. tostring("TaskInfoSystem_InitWithNetWork"))
  end
  local body = {}
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_REQ_TASK_LIST, body, false, nil)
end

function s_Common_TS_TaskInfoSystem:ResumeTaskInfoSystem(waitingList)
  self.TaskSystemEnable = true
  self.TaskShutdownFinished = false
  self.bHaveGetTaskList = false
  self.ResumeAccTime = 0
  if waitingList then
    self.WaitingListHandle_Initialize = waitingList:RegisterWaitingList(self.ParentSubModule.SubModulePath .. tostring("RestartTaskInfoSystem_Init"))
    self.WaitingListHandle_Resume = waitingList:RegisterWaitingList(self.ParentSubModule.SubModulePath .. tostring("RestartTaskInfoSystem_InTask"))
  end
  _SP.Logger.LogWithGFrameNumber("s_Common_TS_TaskInfoSystem:ResumeTaskInfoSystem TaskResumeStart, CurTime: %s", tostring(_SP.GameTimeClockSystem:GetGameServerTimeInSeconds()))
  self.TaskInfoSystemLoadMode = self.SubModuleConfig.TaskInfoSystemLoadMode.FastMode
  self:DisableMaxTickCount()
  self:RequestTaskListInfo(waitingList)
end

function s_Common_TS_TaskInfoSystem:PauseTaskInfoSystem(waitingList)
  self.TaskSystemEnable = false
  self.PauseAccTime = 0
  if waitingList then
    self.WaitingListHandle_UnInitialize = waitingList:RegisterWaitingList(self.ParentSubModule.SubModulePath .. tostring("StopTaskInfoSystem"))
  end
  for TaskType, ActionList in pairs(self.AllAction) do
    for ActionID, ActionObject in pairs(ActionList) do
      if ActionObject.CurrentState == self.SubModuleConfig.ActionState.Settlement then
        self:Req_ChangeActionImmediately(TaskType, ActionID)
      end
    end
  end
  if self.ParentSubModule.bEnableDebug then
    self.TaskDebugSys:LogAllTaskWithProtect()
  end
  _SP.Logger.LogWithGFrameNumber("s_Common_TS_TaskInfoSystem:PauseTaskInfoSystem TaskPauseStart, CurTime: %s", tostring(_SP.GameTimeClockSystem:GetGameServerTimeInSeconds()))
  self:DisableMaxTickCount()
  self:PreDestroyAllTask(self.SubModuleConfig.DestroyTaskReason.TaskInfoSystemPause)
end

function s_Common_TS_TaskInfoSystem:RequestActivateTask(TaskType, TaskID)
  local body = {task_id = TaskID, task_type = TaskType}
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_TASK_ACTIVATE_REQ, body, false, nil)
end

function s_Common_TS_TaskInfoSystem:OnReceiveTaskActivateRsp(msgInfo)
  local TaskID = msgInfo.task_id
  local TaskType = msgInfo.task_type
  local result = msgInfo.result
  self.ParentSubModule.Delegate_OnTaskActive:Broadcast(TaskType, TaskID, result)
  _SP.Logger.LogWithGFrameNumber("s_Common_TS_TaskInfoSystem:OnReceiveTaskActivateRsp TaskID : %s TaskType : %s result : %s", tostring(TaskID), tostring(TaskType), tostring(result))
end

function s_Common_TS_TaskInfoSystem:RequestResetTask(TaskInfoTbl)
  if nil == TaskInfoTbl then
    return
  end
  if 0 == #TaskInfoTbl then
    return
  end
  local taskMsg = {}
  for _, taskInfo in ipairs(TaskInfoTbl) do
    taskMsg[#taskMsg + 1] = {
      task_id = taskInfo.TaskID,
      task_type = taskInfo.TaskType
    }
  end
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_TASK_RESET_REQ, {tasks = taskMsg}, false, nil)
end

function s_Common_TS_TaskInfoSystem:OnReceiveTaskResetRsp(msgInfo)
  if 0 ~= msgInfo.result then
    _SP.Logger.LogError("s_Common_TS_TaskInfoSystem:OnReceiveTaskResetRsp: Error = %s", tostring(msgInfo.result))
    return
  end
  if msgInfo.results == nil then
    return
  end
  for _, resetRet in ipairs(msgInfo.results) do
    if 0 == resetRet.result then
      self.ParentSubModule.Delegate_OnTaskReset:Broadcast(resetRet.task.task_type, resetRet.task.task_id, resetRet.result)
      _SP.Logger.LogWithGFrameNumber("s_Common_TS_TaskInfoSystem:OnReceiveTaskResetRsp TaskID : %s TaskType : %s result : %s", tostring(resetRet.task.task_id), tostring(resetRet.task.task_type), tostring(resetRet.result))
    end
  end
end

function s_Common_TS_TaskInfoSystem:GetUpdateTypeName(id)
  return self.TaskUpdateTypeNameMap[id] or "UNKNOWN(" .. tostring(id) .. ")"
end

function s_Common_TS_TaskInfoSystem:OnGetTaskProgressNtf(ntf)
  local TaskID = ntf.updated_data.task_id
  local TaskType = ntf.updated_data.task_type
  local updateType = ntf.updateType
  _SP.Logger.LogWithGFrameNumber("s_Common_TS_TaskInfoSystem:OnGetTaskProgressNtf updateType:%s TaskID : %s  TaskType:%s", self:GetUpdateTypeName(updateType), tostring(TaskID), tostring(TaskType))
  if self.bHaveGetTaskList == false or false == self.TaskSystemEnable then
    _SP.Logger.LogWithGFrameNumber("s_Common_TS_TaskInfoSystem:OnGetTaskProgressNtf SC_TASK_LIST not ready.")
    return
  end
  if updateType == ProtoCommMacroEnum.EnmTaskActionUpdateType.ETASK_ACTION_UPDATE_TYPE_NORMAL then
    local TaskInfo = ntf.updated_data
    local TargetTaskLuaObject = self:GetTargetTaskLuaObject(TaskType, TaskID)
    if nil == TargetTaskLuaObject then
      _SP.Logger.LogWarn("s_Common_TS_TaskInfoSystem:OnGetTaskProgressNtf Whitelist TaskID : %s can not found", tostring(TaskID))
      return
    end
    if TaskInfo.current_step.step_id ~= TargetTaskLuaObject.CurrentStepID then
      local NextTaskStepID = TargetTaskLuaObject.StepList[TargetTaskLuaObject.CurrentStepIndex + 1]
      if NextTaskStepID == TaskInfo.current_step.step_id and nil ~= NextTaskStepID then
        if self:GetTargetStepState(TaskType, TargetTaskLuaObject.CurrentStepID) < SubModuleConfig.StepState.Finished then
          self:AppendStepStateStack(TaskType, TargetTaskLuaObject.CurrentStepID, SubModuleConfig.StepState.InStep)
          self:AppendStepStateStack(TaskType, TargetTaskLuaObject.CurrentStepID, SubModuleConfig.StepState.Finished)
        end
        TargetTaskLuaObject.CurrentServerStepID = TaskInfo.current_step.step_id
        self:StartTaskNextStep(TaskType, TaskID, NextTaskStepID)
        self:OnSettlementDefaultTypeAction(TaskType, TaskInfo.current_step.actions)
      end
    else
      if TaskInfo.current_step.step_id >= TargetTaskLuaObject.CurrentServerStepID then
        TargetTaskLuaObject.CurrentServerStepID = TaskInfo.current_step.step_id
      end
      if TaskInfo.current_step.step_id == TargetTaskLuaObject.CurrentStepID then
        self:OnSettlementDefaultTypeAction(TaskType, TaskInfo.current_step.actions)
      end
    end
  elseif updateType == ProtoCommMacroEnum.EnmTaskActionUpdateType.ETASK_ACTION_UPDATE_TYPE_NEW then
    self:StartCreateTask(TaskType, ntf.updated_data, true)
  elseif updateType == ProtoCommMacroEnum.EnmTaskActionUpdateType.ETASK_ACTION_UPDATE_TYPE_FINISH then
    local TargetTask = self:GetTargetTaskLuaObject(TaskType, TaskID)
    if nil ~= TargetTask then
      TargetTask.bServerFinished = true
      self:AppendTaskStateStack(TaskType, TaskID, self.SubModuleConfig.TaskState.Finished)
    else
      if self.UnloadTasks[TaskType] and self.UnloadTasks[TaskType][TaskID] then
        self:RemoveUnLoadTask(TaskType, TaskID)
        self:AddFinishedTask(TaskType, TaskID)
      else
      end
    end
  elseif updateType == ProtoCommMacroEnum.EnmTaskActionUpdateType.ETASK_ACTION_UPDATE_TYPE_FAIL then
    local TaskLuaObject = self:GetTargetTaskLuaObject(TaskType, TaskID)
    if nil ~= TaskLuaObject then
      self.MultiCastDelegate_OnStepFailed:Broadcast(TaskType, TaskLuaObject.CurrentStepID, TaskID)
    end
    self:OnTaskFailed(TaskType, TaskID, ntf.updated_data)
    self.MultiCastDelegate_OnTaskFailed:Broadcast(TaskType, TaskID)
  elseif updateType == ProtoCommMacroEnum.EnmTaskActionUpdateType.ETASK_ACTION_UPDATE_TYPE_REMOVED then
    self:OnTaskDelegated(TaskType, TaskID)
  elseif updateType == ProtoCommMacroEnum.EnmTaskActionUpdateType.ETASK_ACTION_UPDATE_TYPE_RECONNECT then
    self:OnTaskReconnected(TaskType, TaskID, ntf.updated_data)
    self.MultiCastDelegate_OnTaskFailed:Broadcast(TaskType, TaskID)
  elseif updateType == ProtoCommMacroEnum.EnmTaskActionUpdateType.ETASK_ACTION_UPDATE_TYPE_ACTIVATE then
    local TaskObj = self:GetTargetTaskLuaObject(TaskType, TaskID)
    if nil == TaskObj then
      _SP.Logger.LogWarn("s_Common_TS_TaskInfoSystem:OnGetTaskProgressNtf ACTIVATE TaskID : %s can not found", tostring(TaskID))
      return
    end
    TaskObj.TaskActiveState = ntf.updated_data.is_activated
    if TaskObj.TaskActiveState and TaskObj.CurrentState == self.SubModuleConfig.TaskState.None then
      self:AppendTaskStateStack(TaskType, TaskID, self.SubModuleConfig.TaskState.Loading)
      if true == self.ParentSubModule:GetBIsActive() then
        self:AppendTaskStateStack(TaskType, TaskID, self.SubModuleConfig.TaskState.InTask)
      end
      self.MultiCastDelegate_OnTaskStart:Broadcast(TaskType, TaskID)
    end
  elseif updateType == ProtoCommMacroEnum.EnmTaskActionUpdateType.ETASK_ACTION_UPDATE_TYPE_RESET then
    self:RemoveFinishedTask(TaskType, TaskID)
    self:OnTaskRebuild(TaskType, TaskID, ntf.updated_data, self.SubModuleConfig.DestroyTaskReason.Reset)
    self.MultiCastDelegate_OnTaskReset:Broadcast(TaskType, TaskID)
  end
end

function s_Common_TS_TaskInfoSystem:OnTaskFailed(TaskType, TaskID, TaskInfo)
  local TargetTaskLuaObject = self:GetTargetTaskLuaObject(TaskType, TaskID)
  if nil == TargetTaskLuaObject then
    self:RemoveUnLoadTask(TaskType, TaskID)
    _SP.Logger.LogWarn("s_Common_TS_TaskInfoSystem:OnTaskFailed TaskID : %s can not found", tostring(TaskID))
    return
  end
  self:OnTaskRebuild(TaskType, TaskID, TaskInfo, self.SubModuleConfig.DestroyTaskReason.Failed)
end

function s_Common_TS_TaskInfoSystem:OnTaskRebuild(TaskType, TaskID, TaskInfo, ResetReason)
  self.AllPreStartTaskInfoList[TaskType] = self.AllPreStartTaskInfoList[TaskType] or {}
  self.AllPreStartTaskInfoList[TaskType][TaskID] = TaskInfo
  self:PreDestroyTargetTask(TaskType, TaskID, ResetReason)
end

function s_Common_TS_TaskInfoSystem:OnTaskDelegated(TaskType, TaskID)
  if self:GetTargetTaskLuaObject(TaskType, TaskID) == nil then
    self:RemoveUnLoadTask(TaskType, TaskID)
    return
  end
  self:PreDestroyTargetTask(TaskType, TaskID, self.SubModuleConfig.DestroyTaskReason.Deleted)
end

function s_Common_TS_TaskInfoSystem:OnTaskReconnected(TaskType, TaskID, TaskInfo)
  local TargetTaskLuaObject = self:GetTargetTaskLuaObject(TaskType, TaskID)
  if nil == TargetTaskLuaObject then
    _SP.Logger.LogWarn("s_Common_TS_TaskInfoSystem:OnTaskReconnected TaskID : %s can not found", tostring(TaskID))
    return
  end
  self:OnTaskRebuild(TaskType, TaskID, TaskInfo, self.SubModuleConfig.DestroyTaskReason.Deleted)
end

function s_Common_TS_TaskInfoSystem:GetTargetTaskConfig(TaskType, TaskID)
  if self.AllTask[TaskType][TaskID] ~= nil then
    return self.AllTask[TaskType][TaskID].TaskConfig
  end
  return TaskInfoUtil.GetTaskConfig(TaskType, TaskID)
end

function s_Common_TS_TaskInfoSystem:GetTargetStepConfig(TaskType, StepID)
  if self.AllStep[TaskType][StepID] ~= nil then
    return self.AllStep[TaskType][StepID].StepConfig
  end
  return TaskInfoUtil.GetTaskStepConfig(TaskType, StepID)
end

function s_Common_TS_TaskInfoSystem:GetTargetActionConfig(TaskType, ActionID)
  if self.AllAction[TaskType][ActionID] ~= nil then
    return self.AllAction[TaskType][ActionID].ActionConfig
  end
  return TaskInfoUtil.GetTaskActionConfig(TaskType, ActionID)
end

function s_Common_TS_TaskInfoSystem:GetTargetTaskLuaObject(TaskType, TaskID)
  if self.AllTask[TaskType] == nil then
    self:WarningOrErrorPanel("s_Common_TS_TaskInfoSystem:GetTargetTaskLuaObject TaskType is wrong TaskType : %s TaskID : %s", tostring(TaskType), tostring(TaskID))
    return nil
  end
  return self.AllTask[TaskType][TaskID]
end

function s_Common_TS_TaskInfoSystem:GetTargetStepLuaObject(TaskType, StepID)
  if self.AllStep[TaskType] == nil then
    self:WarningOrErrorPanel("s_Common_TS_TaskInfoSystem:GetTargetStepLuaObject TaskType is wrong TaskType : %s StepID : %s", tostring(TaskType), tostring(StepID))
    return nil
  end
  return self.AllStep[TaskType][StepID]
end

function s_Common_TS_TaskInfoSystem:GetTargetActionLuaObject(TaskType, ActionID)
  if self.AllAction[TaskType] == nil then
    self:WarningOrErrorPanel("s_Common_TS_TaskInfoSystem:GetTargetActionLuaObject TaskType is wrong TaskType : %s ActionID : %s", tostring(TaskType), tostring(ActionID))
    return nil
  end
  return self.AllAction[TaskType][ActionID]
end

function s_Common_TS_TaskInfoSystem:AppendTaskStateStack(TaskType, TaskID, State)
  local TargetTask = self:GetTargetTaskLuaObject(TaskType, TaskID)
  if nil == TargetTask then
    _SP.Logger.LogWarn("s_Common_TS_TaskInfoSystem:AppendTaskStateStack TaskID : %s can not found in client", tostring(TaskID))
    if not self:IsTaskFinished(TaskType, TaskID) then
      _SP.UIManager:ShowErrorPanel(string.format("Task [%s] missing in client config. Please verify the server-side table.", tostring(TaskID)), debug.traceback())
    end
    return
  end
  local bRepeatedState = false
  for _, queueState in ipairs(TargetTask.StateQueue) do
    if queueState == State then
      bRepeatedState = true
    end
  end
  if State <= TargetTask.CurrentState or true == bRepeatedState then
    _SP.Logger.LogWarn("s_Common_TS_TaskInfoSystem:AppendTaskStateStack Whitelist TaskID : %s State : %s", tostring(TaskID), tostring(_SP.FindValueKeyInTbl(self.SubModuleConfig.TaskState, State)))
    return
  end
  _SP.Logger.LogWithGFrameNumber("s_Common_TS_TaskInfoSystem:AppendTaskStateStack TaskID : %s State : %s", tostring(TaskID), tostring(_SP.FindValueKeyInTbl(self.SubModuleConfig.TaskState, State)))
  table.insert(TargetTask.StateQueue, State)
  if #TargetTask.StateQueue > 1 then
    table.sort(TargetTask.StateQueue)
  end
  self:AddPendingAdvanceTarget(SubModuleConfig.TaskStructEnum.Task, TaskType, TaskID)
end

function s_Common_TS_TaskInfoSystem:TryCreateStepLuaObject(TaskType, StepID)
  local TargetStep = self:GetTargetStepLuaObject(TaskType, StepID)
  if TargetStep then
    return TargetStep
  end
  local StepConfig = self:GetTargetStepConfig(TaskType, StepID)
  if not StepConfig then
    _SP.Logger.LogError("s_Common_TS_TaskInfoSystem:TryCreateStepLuaObject can not find step config, StepID : %s, TaskType: %s", tostring(StepID), tostring(TaskType))
    return
  end
  local TaskID = StepConfig.origin_task_id
  if not TaskID then
    _SP.Logger.LogError("s_Common_TS_TaskInfoSystem:TryCreateStepLuaObject can not find origin_task_id in StepConfig, StepID: %s, TaskType: %s", tostring(StepID), tostring(TaskType))
    return
  end
  local TaskLuaObject = self:GetTargetTaskLuaObject(TaskType, TaskID)
  if not TaskLuaObject then
    _SP.Logger.LogError("s_Common_TS_TaskInfoSystem:TryCreateStepLuaObject TaskObject is nil, TaskID: %s, TaskType: %s", tostring(TaskID), tostring(TaskType))
    return
  end
  TargetStep = self:MakeNewStepInfo(TaskType, TaskLuaObject, StepID)
  if not TargetStep then
    _SP.Logger.LogError("s_Common_TS_TaskInfoSystem:TryCreateStepLuaObject MakeNewStepInfo failed, StepID: %s, TaskType: %s", tostring(StepID), tostring(TaskType))
    return
  end
  self:AppendStepStateStack(TaskType, StepID, self.SubModuleConfig.StepState.Loading)
  return TargetStep
end

function s_Common_TS_TaskInfoSystem:AppendStepStateStack(TaskType, StepID, State)
  local TargetStep = self:GetTargetStepLuaObject(TaskType, StepID)
  if nil == TargetStep then
    TargetStep = self:TryCreateStepLuaObject(TaskType, StepID)
  end
  if not TargetStep then
    _SP.Logger.LogError("s_Common_TS_TaskInfoSystem:AppendStepStateStack StepObject is nil, StepID: %s, TaskType: %s", tostring(StepID), tostring(TaskType))
    return
  end
  local bRepeatedState = false
  for _, queueState in ipairs(TargetStep.StateQueue) do
    if queueState == State then
      bRepeatedState = true
    end
  end
  if State <= TargetStep.CurrentState or true == bRepeatedState then
    _SP.Logger.LogWithGFrameNumber("s_Common_TS_TaskInfoSystem:AppendStepStateStack RepeatedState, StepID : %s State : %s", tostring(StepID), tostring(_SP.FindValueKeyInTbl(self.SubModuleConfig.StepState, State)))
    return
  end
  _SP.Logger.LogWithGFrameNumber("s_Common_TS_TaskInfoSystem:AppendStepStateStack StepID : %s State : %s", tostring(StepID), tostring(_SP.FindValueKeyInTbl(self.SubModuleConfig.StepState, State)))
  table.insert(TargetStep.StateQueue, State)
  if #TargetStep.StateQueue > 1 then
    table.sort(TargetStep.StateQueue)
  end
  self:AddPendingAdvanceTarget(SubModuleConfig.TaskStructEnum.Step, TaskType, StepID)
end

function s_Common_TS_TaskInfoSystem:AddNotLoadActionToWorld(WorldID, TaskType, ActionID)
  local ActionList = self.World2NotLoadActionIDs[WorldID]
  if nil == ActionList then
    ActionList = _SP.DeclarationUtil.LuaDoublyLinkedList()
    self.World2NotLoadActionIDs[WorldID] = ActionList
  end
  ActionList:add(ActionID, TaskType)
end

function s_Common_TS_TaskInfoSystem:TickHandleNotLoadPersistAndActionByWorld()
  if not self.WorldRegionModule then
    return
  end
  local WorldID = self.WorldRegionModule:GetCurrentWorldID()
  if nil == WorldID or WorldID <= 0 then
    return
  end
  local PersistTaskList = self.World2NotLoadPersistTasks[WorldID]
  if nil ~= PersistTaskList then
    local TaskID, TaskType = PersistTaskList:pop()
    if nil ~= TaskID then
      self:RemoveNotLoadPersistTaskFromWorld(WorldID, TaskType, TaskID)
      local TaskLuaObject = self:GetTargetTaskLuaObject(TaskType, TaskID)
      if nil ~= TaskLuaObject then
        self:CheckExecuteTask_OnPersistentStart(TaskType, TaskID)
      end
    end
  end
  local ActionList = self.World2NotLoadActionIDs[WorldID]
  if nil ~= ActionList then
    local ActionID, TaskType = ActionList:pop()
    if nil ~= ActionID then
      self:TryLoadNotLoadAction(TaskType, ActionID)
    end
  end
end

function s_Common_TS_TaskInfoSystem:TryLoadNotLoadAction(TaskType, ActionID)
  local ActionConfig = self:GetTargetActionConfig(TaskType, ActionID)
  local WorldID = ActionConfig.MapID
  local StepObject = self:GetTargetStepLuaObject(TaskType, ActionConfig.origin_step)
  if nil == StepObject then
    _SP.Logger.LogError("s_Common_TS_TaskInfoSystem:TryLoadNotLoadAction StepObject is nil, ActionID: %s, StepID: %s, TaskType: %s", tostring(ActionID), tostring(ActionConfig.origin_step), tostring(TaskType))
    return
  end
  local ActionObject = self:GetTargetActionLuaObject(TaskType, ActionID)
  if nil == ActionObject then
    self:RemoveNotLoadActionFromWorld(WorldID, ActionID)
    local actTemp = self.Pool_ActionTemp:PopObject()
    actTemp.TaskType = TaskType
    actTemp.StepID = ActionConfig.origin_step
    actTemp.TaskID = self:GetTargetStepConfig(TaskType, actTemp.StepID).origin_task_id
    actTemp.ActionID = ActionID
    actTemp.ActionType = StepObject.Action2Type[ActionID]
    if not actTemp.ActionType then
      _SP.Logger.LogError("s_Common_TS_TaskInfoSystem:TryLoadNotLoadAction ActionType is nil, ActionID: %s, StepID: %s, TaskType: %s", tostring(ActionID), tostring(ActionConfig.origin_step_id), tostring(TaskType))
      return
    end
    self.Queue_NeedMakeAction:Enqueue(actTemp)
    return
  end
  self:RemoveNotLoadActionFromWorld(WorldID, ActionID)
  if ActionObject.NotLoadStates then
    for _, NotLoadState in ipairs(ActionObject.NotLoadStates) do
      self:AppendActionStateStack(TaskType, ActionID, NotLoadState)
    end
    ActionObject.NotLoadStates = nil
  end
end

function s_Common_TS_TaskInfoSystem:RemoveNotLoadActionFromWorld(WorldID, ActionID)
  local ActionList = self.World2NotLoadActionIDs[WorldID]
  if nil == ActionList then
    return
  end
  ActionList:remove(ActionID)
end

function s_Common_TS_TaskInfoSystem:AppendActionStateStack(TaskType, ActionID, State)
  local TargetAction = self:GetTargetActionLuaObject(TaskType, ActionID)
  local TargetActionCfg = self:GetTargetActionConfig(TaskType, ActionID)
  local IsInMap, curMapID = self:IsActionInMap(TargetActionCfg.MapID)
  if not TargetAction then
    _SP.Logger.LogWithGFrameNumber("s_Common_TS_TaskInfoSystem:AppendActionStateStack ActionObject is nil, ActionID: %s, TaskType: %s", tostring(ActionID), tostring(TaskType))
    return
  end
  if not IsInMap and State ~= self.SubModuleConfig.ActionState.PreDestroy and State ~= self.SubModuleConfig.ActionState.Destroyed then
    TargetAction.NotLoadStates = TargetAction.NotLoadStates or {}
    table.insert(TargetAction.NotLoadStates, State)
    self:AddNotLoadActionToWorld(TargetActionCfg.MapID, TaskType, ActionID)
    _SP.Logger.LogWithGFrameNumber("s_Common_TS_TaskInfoSystem:AppendActionStateStack ActionID:%s is NOT on the expected mapID:%s, curMapID:%s", tostring(ActionID), tostring(TargetActionCfg.MapID), tostring(curMapID))
    return
  end
  local bRepeatedState = false
  for _, queueState in ipairs(TargetAction.StateQueue) do
    if queueState == State then
      bRepeatedState = true
    end
  end
  if nil == TargetAction or State <= TargetAction.CurrentState or true == bRepeatedState then
    _SP.Logger.LogWithGFrameNumber("s_Common_TS_TaskInfoSystem:AppendActionStateStack Repeated ActionID : %s State : %s", tostring(ActionID), tostring(_SP.FindValueKeyInTbl(self.SubModuleConfig.ActionState, State)))
    return
  end
  _SP.Logger.LogWithGFrameNumber("s_Common_TS_TaskInfoSystem:AppendActionStateStack ActionID : %s State : %s", tostring(ActionID), tostring(_SP.FindValueKeyInTbl(self.SubModuleConfig.ActionState, State)))
  table.insert(TargetAction.StateQueue, State)
  if #TargetAction.StateQueue > 1 then
    table.sort(TargetAction.StateQueue)
  end
  self:AddPendingAdvanceTarget(SubModuleConfig.TaskStructEnum.Action, TaskType, ActionID)
end

function s_Common_TS_TaskInfoSystem:OnStepActionLoadOver(TaskType, StepID)
  if self:CheckStepAllActionLoadOver(TaskType, StepID) == true then
    _SP.Logger.LogWithGFrameNumber("s_Common_TS_TaskInfoSystem:All Step Load Over Step[%s]", tostring(StepID))
    self:OnStepAllActionLoadOver(TaskType, StepID)
  end
end

function s_Common_TS_TaskInfoSystem:CheckStepAllActionLoadOver(TaskType, StepID)
  local StepLuaObject = self:GetTargetStepLuaObject(TaskType, StepID)
  if nil ~= StepLuaObject then
    local StepActionList = StepLuaObject.Actions
    for ActionIndex, ActionID in ipairs(StepActionList) do
      local IsActionFinished = self:CheckActionIsAlreadyFinish(TaskType, StepLuaObject.ParentTaskID, StepID, ActionID)
      Boolean_Checker = nil
      Reason_Checker = nil
      ActionConfig_Checker = nil
      ActionConfig_Checker = self:GetTargetActionConfig(TaskType, ActionID)
      Boolean_Checker, Reason_Checker = self:CheckTargetActionObjectShouldBeCreated(ActionConfig_Checker)
      if true == Boolean_Checker and false == IsActionFinished then
        if self:GetTargetActionState(TaskType, ActionID) < SubModuleConfig.ActionState.LoadingFinish then
          return false
        end
      else
        if IsActionFinished then
        else
        end
      end
      local ActionObject = self:GetTargetActionLuaObject(TaskType, ActionID)
      if nil ~= ActionObject then
        local bShouldBeLoaded, Reason = self:CheckTargetActionObjectShouldBeLoaded(ActionObject)
        if true == bShouldBeLoaded and self:GetTargetActionState(TaskType, ActionID) < SubModuleConfig.ActionState.LoadingFinish then
          return false
        else
        end
      else
        _SP.Logger.LogWithGFrameNumber("s_Common_TS_TaskInfoSystem:CheckStepAllActionLoadOver ActionID : %s , ActionObject is nil ", tostring(ActionID))
      end
    end
    local StepPostActionList = StepLuaObject.PostActions
    for PostActionIndex, PostActionID in ipairs(StepPostActionList) do
      local PostActionObject = self:GetTargetActionLuaObject(TaskType, PostActionID)
      if nil ~= PostActionObject then
        local bShouldBeLoaded, Reason = self:CheckTargetActionObjectShouldBeLoaded(PostActionObject)
        if true == bShouldBeLoaded and self:GetTargetActionState(TaskType, PostActionID) < SubModuleConfig.ActionState.LoadingFinish then
          return false
        else
        end
      else
        _SP.Logger.Log("s_Common_TS_TaskInfoSystem:CheckStepAllActionLoadOver PostActionID : %s , PostActionObject is nil", tostring(PostActionID))
      end
    end
    local FailedActionList = StepLuaObject.FailedActions
    for FailedActionIndex, FailedActionID in pairs(FailedActionList) do
      local FailedActionLuaObject = self:GetTargetActionLuaObject(TaskType, FailedActionID)
      if nil ~= FailedActionLuaObject then
        local bShouldBeLoaded, Reason = self:CheckTargetActionObjectShouldBeLoaded(FailedActionLuaObject)
        if true == bShouldBeLoaded and self:GetTargetActionState(TaskType, FailedActionID) < SubModuleConfig.ActionState.LoadingFinish then
          return false
        else
        end
      else
        _SP.Logger.Log("s_Common_TS_TaskInfoSystem:CheckStepAllActionLoadOver FailedActionID : %s , FailedActionLuaObject is nil ", tostring(FailedActionID))
      end
    end
  else
    _SP.Logger.LogWarn("s_Common_TS_TaskInfoSystem:CheckStepAllActionLoadOver StepID : %s can not found", tostring(StepID))
    return false
  end
  return true
end

function s_Common_TS_TaskInfoSystem:OnStepActionCreateOver(TaskType, StepID)
  if self:CheckStepAllActionCreatingOver(TaskType, StepID) == true then
    self:OnStepAllActionCreatingOver(TaskType, StepID)
  end
end

function s_Common_TS_TaskInfoSystem:CheckStepAllActionCreatingOver(TaskType, StepID)
  local StepLuaObject = self:GetTargetStepLuaObject(TaskType, StepID)
  if nil ~= StepLuaObject then
    local StepActionList = StepLuaObject.Actions
    if nil == StepActionList then
      _SP.Logger.LogWarn("s_Common_TS_TaskInfoSystem:CheckStepAllActionCreatingOver StepID : %s is empty", tostring(StepID))
      return false
    end
    local StepActionList = StepLuaObject.Actions
    for ActionIndex, ActionID in ipairs(StepActionList) do
      local ActionObject = self:GetTargetActionLuaObject(TaskType, ActionID)
      local bShouldBeLoaded, Reason = self:CheckTargetActionObjectShouldBeLoaded(ActionObject)
      if true == bShouldBeLoaded and self:GetTargetActionState(TaskType, ActionID) < SubModuleConfig.ActionState.CreatingFinish then
        return false
      else
      end
    end
    local StepPostActionList = StepLuaObject.PostActions
    for PostActionIndex, PostActionID in ipairs(StepPostActionList) do
      local PostActionObject = self:GetTargetActionLuaObject(TaskType, PostActionID)
      local bShouldBeLoaded, Reason = self:CheckTargetActionObjectShouldBeLoaded(PostActionObject)
      if true == bShouldBeLoaded and self:GetTargetActionState(TaskType, PostActionID) < SubModuleConfig.ActionState.CreatingFinish then
        return false
      else
      end
    end
    local FailedActionList = StepLuaObject.FailedActions
    for FailedActionIndex, FailedActionID in pairs(FailedActionList) do
      local FailedActionLuaObject = self:GetTargetActionLuaObject(TaskType, FailedActionID)
      local bShouldBeLoaded, Reason = self:CheckTargetActionObjectShouldBeLoaded(FailedActionLuaObject)
      if true == bShouldBeLoaded and self:GetTargetActionState(TaskType, FailedActionID) < SubModuleConfig.ActionState.CreatingFinish then
        return false
      else
      end
    end
  end
  return true
end

function s_Common_TS_TaskInfoSystem:OnStepActionReady(TaskType, StepID)
  if self:CheckStepAllActionReady(TaskType, StepID) == true then
    self:OnStepAllActionReady(TaskType, StepID)
  end
end

function s_Common_TS_TaskInfoSystem:CheckStepAllActionReady(TaskType, StepID)
  local StepLuaObject = self:GetTargetStepLuaObject(TaskType, StepID)
  if nil ~= StepLuaObject then
    local StepActionList = StepLuaObject.Actions
    for ActionIndex, ActionID in ipairs(StepActionList) do
      local ActionObject = self:GetTargetActionLuaObject(TaskType, ActionID)
      local bShouldBeLoaded, Reason = self:CheckTargetActionObjectShouldBeLoaded(ActionObject)
      if true == bShouldBeLoaded and self:GetTargetActionState(TaskType, ActionID) < SubModuleConfig.ActionState.Ready then
        return false
      else
      end
    end
    local StepPostActionList = StepLuaObject.PostActions
    for PostActionIndex, PostActionID in ipairs(StepPostActionList) do
      local PostActionObject = self:GetTargetActionLuaObject(TaskType, PostActionID)
      local bShouldBeLoaded, Reason = self:CheckTargetActionObjectShouldBeLoaded(PostActionObject)
      if true == bShouldBeLoaded and self:GetTargetActionState(TaskType, PostActionID) < SubModuleConfig.ActionState.Ready then
        return false
      else
      end
    end
    local FailedActionList = StepLuaObject.FailedActions
    for FailedActionIndex, FailedActionID in pairs(FailedActionList) do
      local FailedActionLuaObject = self:GetTargetActionLuaObject(TaskType, FailedActionID)
      local bShouldBeLoaded, Reason = self:CheckTargetActionObjectShouldBeLoaded(FailedActionLuaObject)
      if true == bShouldBeLoaded and self:GetTargetActionState(TaskType, FailedActionID) < SubModuleConfig.ActionState.Ready then
        return false
      else
      end
    end
  end
  return true
end

function s_Common_TS_TaskInfoSystem:CheckStepAllActionSettlementOver(TaskType, ActionID)
  local ActionLuaObject = self:GetTargetActionLuaObject(TaskType, ActionID)
  if nil ~= ActionLuaObject then
    local StepID = ActionLuaObject.ParentStepID
    local StepLuaObject = self:GetTargetStepLuaObject(TaskType, StepID)
    if nil ~= StepLuaObject then
      local StepActionList = StepLuaObject.Actions
      if #StepActionList <= 0 then
        _SP.Logger.LogWarn("s_Common_TS_TaskInfoSystem:CheckStepAllActionSettlementOver StepID : %s ActionList is empty", tostring(StepID))
        return false
      end
      local allNotNecessaryAction = {}
      for actionIndex, actionID in ipairs(StepActionList) do
        local ActionObject = self:GetTargetActionLuaObject(TaskType, actionID)
        local bShouldBeLoaded, Reason = self:CheckTargetActionObjectShouldBeLoaded(ActionObject)
        if true == bShouldBeLoaded and self:GetTargetActionState(TaskType, actionID) < SubModuleConfig.ActionState.SettlementFinish then
          if ActionObject.bIsNecessary then
            return false
          else
            table.insert(allNotNecessaryAction, ActionObject)
          end
        else
        end
      end
      for _, notNecActObj in pairs(allNotNecessaryAction) do
        self:AppendActionStateStack(notNecActObj.TaskType, notNecActObj.ActionID, SubModuleConfig.ActionState.Settlement)
      end
    end
  end
  _SP.Logger.Log("s_Common_TS_TaskInfoSystem:CheckStepAllActionSettlementOver Success")
  return true
end

function s_Common_TS_TaskInfoSystem:OnStepAllActionLoadOver(TaskType, StepID)
  self:AppendStepStateStack(TaskType, StepID, self.SubModuleConfig.StepState.LoadingFinish)
end

function s_Common_TS_TaskInfoSystem:OnStepAllActionCreatingOver(TaskType, StepID)
  self:AppendStepStateStack(TaskType, StepID, self.SubModuleConfig.StepState.CreatingFinish)
  self:AppendStepStateStack(TaskType, StepID, self.SubModuleConfig.StepState.Ready)
end

function s_Common_TS_TaskInfoSystem:CheckTaskAllStepLoadingFinish(TaskType, TaskID)
  local TaskLuaObject = self:GetTargetTaskLuaObject(TaskType, TaskID)
  if nil == TaskLuaObject then
    _SP.Logger.LogWarn("s_Common_TS_TaskInfoSystem:CheckTaskAllStepLoadingFinish TaskID : %s is nil", tostring(TaskID))
    return false
  end
  local CheckStepIdxMax = math.min(#TaskLuaObject.StepList, TaskLuaObject.CurrentStepIndex + self.SubModuleConfig.ReadyStepNum)
  for idx = TaskLuaObject.CurrentStepIndex, CheckStepIdxMax do
    local StepID = TaskLuaObject.StepList[idx]
    local State = self:GetTargetStepState(TaskType, StepID)
    if State < self.SubModuleConfig.StepState.Ready and State ~= self.SubModuleConfig.StepState.None then
      return false
    end
  end
  return true
end

function s_Common_TS_TaskInfoSystem:OnStepAllActionReady(TaskType, StepID)
end

function s_Common_TS_TaskInfoSystem:OnStepReady(TaskType, StepID)
  local StepLuaObject = self:GetTargetStepLuaObject(TaskType, StepID)
  if nil ~= StepLuaObject and self:CheckTaskAllStepLoadingFinish(TaskType, StepLuaObject.ParentTaskID) then
    self:AppendTaskStateStack(TaskType, StepLuaObject.ParentTaskID, self.SubModuleConfig.TaskState.Ready)
  end
end

function s_Common_TS_TaskInfoSystem:OnStepAllActionSettlementOver(TaskType, StepID)
  if self:CheckTargetStepIsInState(TaskType, StepID, self.SubModuleConfig.StepState.Finished) == false then
    self:AppendStepStateStack(TaskType, StepID, self.SubModuleConfig.StepState.Finished)
  end
end

function s_Common_TS_TaskInfoSystem:OnTaskReady(TaskType, TaskID)
  _SP.Logger.LogFormat("s_Common_TS_TaskInfoSystem:OnTaskReady TaskID : %s", tostring(TaskID))
  if self.bIsInPreLoadTask == true then
    if true == self:CheckIsAllTaskReady() then
      self:OnAllTaskReady()
    end
  elseif true == self.ParentSubModule:GetBIsActive() then
    self:AppendTaskStateStack(TaskType, TaskID, self.SubModuleConfig.TaskState.InTask)
  end
end

function s_Common_TS_TaskInfoSystem:OnAllTaskReady()
end

function s_Common_TS_TaskInfoSystem:CheckIsAllTaskReady()
  for TaskType, TaskList in pairs(self.AllTask) do
    for TaskID, TaskObject in pairs(TaskList) do
      if TaskObject.TaskActiveState and TaskObject.CurrentState < self.SubModuleConfig.TaskState.Ready then
        return false
      end
    end
  end
  return true
end

function s_Common_TS_TaskInfoSystem:OnActionLoadOver(TaskType, ActionID)
  self:AppendActionStateStack(TaskType, ActionID, SubModuleConfig.ActionState.LoadingFinish)
end

function s_Common_TS_TaskInfoSystem:OnActionCreatingOver(TaskType, ActionID)
  self:AppendActionStateStack(TaskType, ActionID, SubModuleConfig.ActionState.CreatingFinish)
end

function s_Common_TS_TaskInfoSystem:OnActionActionOver(TaskType, ActionID)
  self:AppendActionStateStack(TaskType, ActionID, self.SubModuleConfig.ActionState.Settlement)
  local ActionLuaObject = self:GetTargetActionLuaObject(TaskType, ActionID)
  if not ActionLuaObject then
    _SP.Logger.LogError("s_Common_TS_TaskInfoSystem:OnActionActionOver Action is nil, ActionID: %s", tostring(ActionID))
    return
  end
  for i = 1, 8 do
    if ActionLuaObject.CurrentState ~= self.SubModuleConfig.ActionState.Settlement then
      self:AdvanceActionState(TaskType, ActionLuaObject)
    else
      break
    end
  end
  if ActionLuaObject.CurrentState ~= self.SubModuleConfig.ActionState.Settlement then
    _SP.Logger.LogError("s_Common_TS_TaskInfoSystem:OnActionActionOver failed to advance to Settlement, ActionID: %s, CurrentState: %s, StateQueue: [%s]", tostring(ActionID), tostring(ActionLuaObject.CurrentState), table.concat(ActionLuaObject.StateQueue, ","))
  end
  local StepID = ActionLuaObject.ParentStepID
  if self:CheckStepAllActionSettlement(TaskType, StepID) then
    local StepLuaObject = self:GetTargetStepLuaObject(TaskType, StepID)
    if StepLuaObject then
      local StepAllPostActionIDList = StepLuaObject.PostActions
      for _, PostActionID in ipairs(StepAllPostActionIDList) do
        self:AppendActionStateStack(TaskType, PostActionID, self.SubModuleConfig.ActionState.InLevelAction)
        local PostActionLuaObject = self:GetTargetActionLuaObject(TaskType, PostActionID)
        if PostActionLuaObject then
          self:AdvanceActionState(TaskType, PostActionLuaObject)
        end
      end
    end
  end
end

function s_Common_TS_TaskInfoSystem:GetTargetActionState(TaskType, ActionID)
  local Action = self:GetTargetActionLuaObject(TaskType, ActionID)
  if nil == Action then
    return self.SubModuleConfig.ActionState.None
  end
  return Action.CurrentState
end

function s_Common_TS_TaskInfoSystem:CheckTargetStepIsInState(TaskType, StepID, TargetState)
  return self:GetTargetStepState(TaskType, StepID) == TargetState
end

function s_Common_TS_TaskInfoSystem:GetTargetStepState(TaskType, StepID)
  local Step = self:GetTargetStepLuaObject(TaskType, StepID)
  if nil == Step then
    return self.SubModuleConfig.StepState.None
  end
  return Step.CurrentState
end

function s_Common_TS_TaskInfoSystem:CheckTargetTaskIsInState(TaskType, TaskID, TargetState)
  return self:GetTargetTaskState(TaskType, TaskID) == TargetState
end

function s_Common_TS_TaskInfoSystem:GetTargetTaskState(TaskType, TaskID)
  local Task = self:GetTargetTaskLuaObject(TaskType, TaskID)
  if nil == Task then
    return self.SubModuleConfig.TaskState.None
  end
  return Task.CurrentState
end

function s_Common_TS_TaskInfoSystem:GetTargetActionDestroyType(TaskType, ActionID)
  local Action = self:GetTargetActionLuaObject(TaskType, ActionID)
  if nil == Action then
    return self.SubModuleConfig.ActionDestroyType.OnThisTaskEnd
  end
  return Action.DestroyType
end

function s_Common_TS_TaskInfoSystem:OnTaskCurrentStepFinish(TaskType, TaskID, StepID)
  local TaskLuaObject = self:GetTargetTaskLuaObject(TaskType, TaskID)
  local TaskStepList = TaskLuaObject.StepList
  local index = TaskLuaObject.CurrentStepIndex
  _SP.Logger.LogFormat("s_Common_TS_TaskInfoSystem:OnTaskCurrentStepFinish TaskID : %s StepID : %s CurrentStepIndex : %s MaxIndex : %s ID : %s", tostring(TaskID), tostring(StepID), tostring(index), tostring(#TaskStepList), tostring(TaskStepList[index + 1]))
  if index < #TaskStepList then
    local NextStepID = TaskStepList[index + 1]
    if nil ~= NextStepID then
      self:StartTaskNextStep(TaskType, TaskID, NextStepID)
    end
  else
    self:AppendTaskStateStack(TaskType, TaskID, self.SubModuleConfig.TaskState.Finished)
  end
end

function s_Common_TS_TaskInfoSystem:OnTaskFinished_CheckDestroyAction(TaskType, TaskID)
  local TaskConfig = self:GetTargetTaskConfig(TaskType, TaskID)
  if nil == TaskConfig then
    _SP.Logger.LogWarn("s_Common_TS_TaskInfoSystem:OnTaskFinished_CheckDestroyAction TaskConfig is nil TaskID : %s", tostring(TaskID))
  end
  for k, v in ipairs(TaskConfig.steps) do
    local StepConfig = self:GetTargetStepConfig(TaskType, v)
    local ActionList = StepConfig.actions or {}
    for _, ActionID in ipairs(ActionList) do
      local ActionLuaObject = self:GetTargetActionLuaObject(TaskType, ActionID)
      if nil ~= ActionLuaObject and ActionLuaObject.DestroyType == self.SubModuleConfig.ActionDestroyType.OnThisTaskEnd then
        self:PreDestroyTargetAction(TaskType, ActionID)
      end
    end
    local PostActionList = StepConfig.post_id or {}
    for _, PostActionID in ipairs(PostActionList) do
      local PostActionLuaObject = self:GetTargetActionLuaObject(TaskType, PostActionID)
      if nil ~= PostActionLuaObject and PostActionLuaObject.DestroyType == self.SubModuleConfig.ActionDestroyType.OnThisTaskEnd then
        self:PreDestroyTargetAction(TaskType, PostActionID)
      end
    end
    local FailedActionList = StepConfig.failed_id or {}
    for _, FailedActionID in ipairs(FailedActionList) do
      local FailedActionLuaObject = self:GetTargetActionLuaObject(TaskType, FailedActionID)
      if nil ~= FailedActionLuaObject then
        self:PreDestroyTargetAction(TaskType, FailedActionID)
      end
    end
  end
end

function s_Common_TS_TaskInfoSystem:OnStepFinished_CheckDestroyAction(TaskType, StepID)
  local StepLuaObject = self:GetTargetStepLuaObject(TaskType, StepID)
  for k, v in ipairs(StepLuaObject.Actions) do
    local DestroyType = self:GetTargetActionDestroyType(TaskType, v)
    if DestroyType == self.SubModuleConfig.ActionDestroyType.OnThisStepEnd then
      self:AppendActionStateStack(TaskType, v, self.SubModuleConfig.ActionState.PreDestroy)
    end
  end
end

function s_Common_TS_TaskInfoSystem:StartTaskNextStep(TaskType, TaskID, NextStepID)
  _SP.Logger.LogFormat("s_Common_TS_TaskInfoSystem:StartTaskNextStep StepID : %s", tostring(NextStepID))
  local NextStepLuaObject = self:GetTargetStepLuaObject(TaskType, NextStepID)
  if nil == NextStepLuaObject then
    NextStepLuaObject = self:TryCreateStepLuaObject(TaskType, NextStepID)
  end
  if not NextStepLuaObject then
    _SP.Logger.LogError("s_Common_TS_TaskInfoSystem:StartTaskNextStep StepObject is nil, StepID: %s", tostring(NextStepID))
    return
  end
  local TaskHardTest = self:GetSubModuleOtherSystem("TaskHardTest")
  if TaskHardTest and TaskHardTest.bTravelToTargetMap then
    _SP.Logger.LogWithGFrameNumber("s_Common_TS_TaskInfoSystem:StartTaskNextStep TaskHardTest TravelToTargetMap, Block next step")
    return
  end
  local ParentTaskLuaObject = self:GetTargetTaskLuaObject(TaskType, TaskID)
  ParentTaskLuaObject:SetCurrentStepID(NextStepID)
  local PreLoadStepIdxMax = math.min(#ParentTaskLuaObject.StepList, ParentTaskLuaObject.CurrentStepIndex + self.SubModuleConfig.StepPreLoadNum)
  for idx = ParentTaskLuaObject.CurrentStepIndex, PreLoadStepIdxMax do
    local preLoadStepObj = self:GetTargetStepLuaObject(TaskType, ParentTaskLuaObject.StepList[idx])
    if nil == preLoadStepObj then
      self:TryCreateStepLuaObject(TaskType, ParentTaskLuaObject.StepList[idx])
    end
  end
  local NextStepState = NextStepLuaObject.CurrentState
  local funtbl = {
    [self.SubModuleConfig.StepState.None] = function()
      _SP.Logger.LogWithGFrameNumber("s_Common_TS_TaskInfoSystem:StartTaskNextStep StepID : %s State StepState.None", tostring(NextStepID))
    end,
    [self.SubModuleConfig.StepState.Loading] = function()
      self:AppendTaskStateStack(TaskType, TaskID, self.SubModuleConfig.TaskState.Loading)
    end,
    [self.SubModuleConfig.StepState.LoadingFinish] = function()
      self:AppendTaskStateStack(TaskType, TaskID, self.SubModuleConfig.TaskState.LoadingFinish)
    end,
    [self.SubModuleConfig.StepState.Creating] = function()
      self:AppendTaskStateStack(TaskType, TaskID, self.SubModuleConfig.TaskState.Creating)
    end,
    [self.SubModuleConfig.StepState.CreatingFinish] = function()
      self:AppendTaskStateStack(TaskType, TaskID, self.SubModuleConfig.TaskState.CreatingFinish)
    end,
    [self.SubModuleConfig.StepState.Ready] = function()
      self:AppendStepStateStack(TaskType, NextStepID, self.SubModuleConfig.StepState.InStep)
    end,
    [self.SubModuleConfig.StepState.InStep] = function()
      _SP.Logger.LogWarn("s_Common_TS_TaskInfoSystem:StartTaskNextStep StepID : %s State StepState.InStep", tostring(NextStepID))
    end,
    [self.SubModuleConfig.StepState.Finished] = function()
      _SP.Logger.LogWarn("s_Common_TS_TaskInfoSystem:StartTaskNextStep StepID : %s State StepState.Finished", tostring(NextStepID))
    end,
    [self.SubModuleConfig.StepState.PreDestroy] = function()
      _SP.Logger.LogWarn("s_Common_TS_TaskInfoSystem:StartTaskNextStep StepID : %s State StepState.PreDestroy", tostring(NextStepID))
    end,
    [self.SubModuleConfig.StepState.Destroyed] = function()
      _SP.Logger.LogWarn("s_Common_TS_TaskInfoSystem:StartTaskNextStep StepID : %s State StepState.Destroyed", tostring(NextStepID))
    end
  }
  local func = funtbl[NextStepState]
  if type(func) == "function" then
    func(self)
  end
  return NextStepLuaObject
end

function s_Common_TS_TaskInfoSystem:StartAllTask()
  for TaskType, TaskList in pairs(self.AllTask) do
    for TaskID, TaskLuaObject in pairs(TaskList) do
      if TaskLuaObject.TaskActiveState then
        self:AppendTaskStateStack(TaskType, TaskID, SubModuleConfig.TaskState.InTask)
      end
    end
  end
end

function s_Common_TS_TaskInfoSystem:CheckActionIsFirstScenarioInTask(TaskType, ActionID, TaskID)
  local TaskLuaObject = self:GetTargetTaskLuaObject(TaskType, TaskID)
  if nil == TaskLuaObject then
    _SP.Logger.LogWarn("s_Common_TS_TaskInfoSystem:CheckActionIsFirstScenarioInTask TaskID : %s is nil", tostring(TaskID))
    return false
  end
  for i = 1, #TaskLuaObject.StepList do
    local StepID = TaskLuaObject.StepList[i]
    local StepLuaObject = self:GetTargetStepLuaObject(TaskType, StepID)
    if nil ~= StepLuaObject then
      for k, v in ipairs(StepLuaObject.Actions) do
        local Config = self:GetTargetActionConfig(TaskType, v)
        if 29 == Config.target_type or 11 == Config.target_type then
          if v == ActionID then
            return true, v
          else
            return false, v
          end
        end
      end
      for k, v in ipairs(StepLuaObject.PostActions) do
        local Config = self:GetTargetActionConfig(TaskType, v)
        if 29 == Config.target_type or 11 == Config.target_type then
          if v == ActionID then
            return true, v
          else
            return false, v
          end
        end
      end
    end
  end
  return false
end

function s_Common_TS_TaskInfoSystem:ShowTaskErrorPanel(Message)
  _SP.UIManager:ShowErrorPanel(Message, debug.traceback())
  _SP.Logger.LogError(Message)
end

function s_Common_TS_TaskInfoSystem:WarningOrErrorPanel(Message, ...)
  local str = string.format(Message, ...)
  if self:GetEnableDebug() == true then
    _SP.UIManager:ShowErrorPanel(str, debug.traceback())
  else
    _SP.Logger.LogError("s_Common_TS_TaskInfoSystem:WarningOrErrorPanel %s", tostring(str))
  end
end

function s_Common_TS_TaskInfoSystem:CheckTargetActionObjectShouldBeCreated(ActionConfig)
  if nil == ActionConfig then
    return false, "NilActionConfig"
  end
  if nil == ActionConfig.MapID or ActionConfig.MapID <= 0 then
    return true, ""
  end
  if nil ~= self.WorldRegionModule then
    local bIsInMap = self:IsActionInMap(ActionConfig.MapID)
    if false == bIsInMap then
      return false, "ActionMapID"
    else
      return true, ""
    end
  end
  return true
end

function s_Common_TS_TaskInfoSystem:CheckActionIsAlreadyFinish(TaskType, ParentTaskID, ParentStepID, ActionID)
  local taskObj = self:GetTargetTaskLuaObject(TaskType, ParentTaskID)
  local stepObj = self:GetTargetStepLuaObject(TaskType, ParentStepID)
  if nil == taskObj or nil == stepObj then
    return false
  end
  if taskObj.CurrentStepID ~= ParentStepID then
    return false
  end
  for _, actionInfo in pairs(taskObj.CurrentStepInfo.actions) do
    if actionInfo.action_id == ActionID and actionInfo.progress > 0 then
      return true
    end
  end
  return false
end

function s_Common_TS_TaskInfoSystem:CheckTargetActionObjectShouldBeLoaded(ActionLuaObject)
  if nil == ActionLuaObject then
    return false
  end
  if nil == ActionLuaObject.ActionMapID or ActionLuaObject.ActionMapID <= 0 then
    return true
  end
  if nil ~= self.WorldRegionModule then
    local bIsInMap = self:IsActionInMap(ActionLuaObject.ActionMapID)
    if false == bIsInMap then
      return false, "ActionMapID"
    end
  end
  return true
end

function s_Common_TS_TaskInfoSystem:CheckIsTaskInCurTrackLoadTaskList(TaskType, TaskID, CurTrackTaskID)
  if nil == CurTrackTaskID then
    return false
  end
  local CurTrackTaskUIConfig = TaskInfoUtil.GetTaskUIConfig(TaskType, CurTrackTaskID)
  local LoadTaskList = CurTrackTaskUIConfig and CurTrackTaskUIConfig.LoadTaskList
  if nil == LoadTaskList then
    return false
  end
  for _, LoadTaskID in ipairs(LoadTaskList) do
    if LoadTaskID == TaskID then
      return true
    end
  end
  return false
end

function s_Common_TS_TaskInfoSystem:GetTargetTaskUIConfig(TaskType, TaskID)
  local ConfigType = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TaskConfigReadTarget, TaskType)
  if nil == ConfigType then
    _SP.Logger.LogCfgError("C_TaskConfigReadTarget", TaskType, nil, "s_Common_TS_TaskInfoSystem:GetTargetTaskUIConfig ConfigType is nil TaskType : %s TaskID : %s", tostring(TaskType), tostring(TaskID))
  end
  local TaskUIConfigType = _SP.DataManager.DBConfig.TableType[ConfigType.TaskUISheet]
  if nil == TaskUIConfigType or "" == TaskUIConfigType then
    _SP.Logger.LogWarn("s_Common_TS_TaskInfoSystem:GetTargetTaskUIConfig TaskConfigType is nil TaskType : %s TaskID : %s", tostring(TaskType), tostring(TaskID))
    return nil
  end
  local TaskUIConfig = _SP.DataManager:GetTableRowByID(TaskUIConfigType, TaskID)
  return TaskUIConfig
end

function s_Common_TS_TaskInfoSystem:GetTargetStepUIConfig(TaskType, StepID)
  local ConfigType = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TaskConfigReadTarget, TaskType)
  if nil == ConfigType then
    _SP.Logger.LogCfgError("C_TaskConfigReadTarget", TaskType, nil, "s_Common_TS_TaskInfoSystem:GetTargetStepUIConfig ConfigType is nil TaskType : %s StepID : %s", tostring(TaskType), tostring(StepID))
  end
  local StepUIConfigType = _SP.DataManager.DBConfig.TableType[ConfigType.StepUISheet]
  if nil == StepUIConfigType or "" == StepUIConfigType then
    _SP.Logger.LogWarn("s_Common_TS_TaskInfoSystem:GetTargetStepUIConfig TaskConfigType is nil TaskType : %s StepID : %s", tostring(TaskType), tostring(StepID))
    return nil
  end
  local StepUIConfig = _SP.DataManager:GetTableRowByID(StepUIConfigType, StepID)
  return StepUIConfig
end

function s_Common_TS_TaskInfoSystem:GetTargetActionUIConfig(TaskType, ActionID)
  local ConfigType = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TaskConfigReadTarget, TaskType)
  if nil == ConfigType then
    _SP.Logger.LogCfgError("C_TaskConfigReadTarget", TaskType, nil, "s_Common_TS_TaskInfoSystem:GetTargetActionUIConfig ConfigType is nil TaskType : %s ActionID : %s", tostring(TaskType), tostring(ActionID))
  end
  local ActionUIConfigType = _SP.DataManager.DBConfig.TableType[ConfigType.ActionUISheet]
  if nil == ActionUIConfigType then
    _SP.Logger.LogWarn("s_Common_TS_TaskInfoSystem:GetTargetActionUIConfig TaskConfigType is nil TaskType : %s ActionID : %s", tostring(TaskType), tostring(ActionID))
    return nil
  end
  local ActionUIConfig = _SP.DataManager:GetTableRowByID(ActionUIConfigType, ActionID)
  return ActionUIConfig
end

function s_Common_TS_TaskInfoSystem:FormatTaskPersistentInfo()
  self.TaskPersistentData = {}
  self.TaskInstanceID2Data = {}
  for taskType = EGameTaskType.QuestMain, EGameTaskType.DailyTask do
    local persistentCfg = self:GetTargetTaskPersistentInfo(taskType)
    if nil ~= persistentCfg then
      if self.TaskPersistentData[taskType] == nil then
        self.TaskPersistentData[taskType] = {}
      end
      for _, cfgData in pairs(persistentCfg) do
        if nil == self.TaskPersistentData[taskType][cfgData.TaskID] then
          self.TaskPersistentData[taskType][cfgData.TaskID] = {}
        end
        table.insert(self.TaskPersistentData[taskType][cfgData.TaskID], cfgData)
        local InstanceID = self:MakeInstanceIDByPersistData(cfgData)
        if not self.TaskInstanceID2Data[InstanceID] then
          self.TaskInstanceID2Data[InstanceID] = cfgData
        end
      end
    end
  end
end

function s_Common_TS_TaskInfoSystem:GetTargetTaskPersistentInfo(TaskType, TaskID)
  local ConfigType = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TaskConfigReadTarget, TaskType)
  if nil == ConfigType then
    _SP.Logger.LogCfgError("C_TaskConfigReadTarget", TaskType, nil, "s_Common_TS_TaskInfoSystem:GetTargetTaskPersistentInfo ConfigType is nil TaskType : %s ActionID : %s", tostring(TaskType), tostring(TaskID))
    return nil
  end
  local TaskPersistentSheetID = _SP.DataManager.DBConfig.TableType[ConfigType.PersistentSheet]
  if nil == TaskPersistentSheetID then
    _SP.Logger.LogWarn("s_Common_TS_TaskInfoSystem:GetTargetTaskPersistentInfo TaskPersistentSheetID is nil TaskType : %s ActionID : %s", tostring(TaskType), tostring(TaskID))
    return nil
  end
  local TaskPersistentConfig = _SP.DataManager:GetTable(TaskPersistentSheetID)
  return TaskPersistentConfig
end

function s_Common_TS_TaskInfoSystem:GetPersistConfigByInstanceID(InstanceID)
  return self.TaskInstanceID2Data[InstanceID]
end

function s_Common_TS_TaskInfoSystem:CheckAndMakeNewAction(TaskType, ActionID, ParentTaskLuaObject, StepLuaObject, ActionType)
  CurrentAction_Checker = nil
  CurrentAction_Checker = self:GetTargetActionLuaObject(TaskType, ActionID)
  if nil ~= CurrentAction_Checker then
    if CurrentAction_Checker.ParentStepID == CurrentAction_Checker.ParentStepID then
      self:WarningOrErrorPanel("s_Common_TS_TaskInfoSystem:CheckAndMakeNewAction Maybe Some Problem Happened to Destroy,To Find Programmer, Action ActionID : %s StepID : %s and %s TaskID : %s TaskType : %s", tostring(ActionID), tostring(StepLuaObject.StepID), tostring(CurrentAction_Checker.ParentStepID), tostring(StepLuaObject.ParentTaskID), tostring(TaskType))
    else
      self:WarningOrErrorPanel("s_Common_TS_TaskInfoSystem:CheckAndMakeNewAction Two Action Have A Same Parent StepID or Two Step Have A Same Child ActionID ActionID : %s StepID : %s and %s TaskID : %s TaskType : %s", tostring(ActionID), tostring(StepLuaObject.StepID), tostring(CurrentAction_Checker.ParentStepID), tostring(StepLuaObject.ParentTaskID), tostring(TaskType))
    end
    return false, SubModuleConfig.ELevelActionCreateFailedReason.CreatedSame
  elseif self:CheckActionIsAlreadyFinish(TaskType, ParentTaskLuaObject.TaskID, StepLuaObject.StepID, ActionID) then
    return false, SubModuleConfig.ELevelActionCreateFailedReason.AlreadyFinish
  elseif self:CheckTargetActionObjectShouldBeCreated(self:GetTargetActionConfig(TaskType, ActionID)) == true then
    CurrentAction_Checker = nil
    CurrentAction_Checker, Reason_Checker = self:MakeNewActionInfo(TaskType, ParentTaskLuaObject, StepLuaObject, ActionID, ActionType)
    if nil == CurrentAction_Checker then
      _SP.Logger.LogWithGFrameNumber("s_Common_TS_TaskInfoSystem:CheckAndMakeNewAction MakeNewActionInfo Failed StepID : %s  ParentTaskID : %s ActionID : %s", tostring(StepLuaObject.StepID), tostring(StepLuaObject.ParentTaskID), tostring(ActionID))
      return false, Reason_Checker
    end
    return true, ""
  else
    local ActionConfig = self:GetTargetActionConfig(TaskType, ActionID)
    if ActionConfig then
      self:AddNotLoadActionToWorld(ActionConfig.MapID, TaskType, ActionID)
    end
    return false, SubModuleConfig.ELevelActionCreateFailedReason.NoNeedCreate
  end
end

function s_Common_TS_TaskInfoSystem:GetTaskDataByType(TaskType, TaskID)
  local TaskData = self.AllTask[TaskType]
  if nil == TaskData then
    return nil
  end
  if nil == TaskData[TaskID] then
    return nil
  end
  return TaskData[TaskID]
end

function s_Common_TS_TaskInfoSystem:IsActionInMap(MapID)
  local CurWorldID = 0
  if self.WorldRegionModule ~= nil then
    CurWorldID = self.WorldRegionModule:GetWorldID()
  end
  if nil == MapID or MapID <= 0 then
    return true, CurWorldID
  end
  local bIsInMap = false
  if self.WorldRegionModule ~= nil then
    bIsInMap = self.WorldRegionModule:IsWorldBelongSame(CurWorldID, MapID)
  end
  return bIsInMap, CurWorldID
end

function s_Common_TS_TaskInfoSystem:GetTaskCurrentActionWorldID(TaskType, TaskID)
  local TaskObj = self:GetTaskDataByType(TaskType, TaskID)
  if not TaskObj then
    _SP.Logger.LogWarn("s_Common_TS_TaskInfoSystem:GetTaskCurrentActionWorldID TaskObj is nil TaskType : %s TaskID : %s", tostring(TaskType), tostring(TaskID))
    return
  end
  local StepObj = self:GetTargetStepLuaObject(TaskType, TaskObj.CurrentStepID)
  if not StepObj then
    _SP.Logger.LogWarn("s_Common_TS_TaskInfoSystem:GetTaskCurrentActionWorldID StepObj is nil TaskType : %s StepID : %s", tostring(TaskType), tostring(TaskObj.CurrentStepID))
    return
  end
  local FirstActionID = StepObj.Actions[1]
  if not FirstActionID then
    _SP.Logger.LogWarn("s_Common_TS_TaskInfoSystem:GetTaskCurrentActionWorldID FirstActionID is nil TaskType : %s StepID : %s", tostring(TaskType), tostring(StepObj.StepID))
    return
  end
  local ActionConfig = self:GetTargetActionConfig(TaskType, FirstActionID)
  if not ActionConfig then
    _SP.Logger.LogWarn("s_Common_TS_TaskInfoSystem:GetTaskCurrentActionWorldID ActionConfig is nil TaskType : %s ActionID : %s", tostring(TaskType), tostring(FirstActionID))
    return
  end
  return ActionConfig.MapID
end

function s_Common_TS_TaskInfoSystem:ShowErrorCodeToast(errorCode)
  local Popup = self:GetOtherSubModule("Popup")
  if Popup then
    Popup:ShowErrorCodeToast(errorCode)
  end
end

function s_Common_TS_TaskInfoSystem:RegisterTaskFinishedDelegate(luaObject, callback)
  if self.MultiCastDelegate_OnTaskFinished ~= nil then
    return self.MultiCastDelegate_OnTaskFinished:Register(luaObject, callback)
  else
    return nil
  end
end

function s_Common_TS_TaskInfoSystem:UnRegisterTaskFinishedDelegate(BindId)
  if self.MultiCastDelegate_OnTaskFinished then
    self.MultiCastDelegate_OnTaskFinished:UnRegister(BindId)
  end
end

function s_Common_TS_TaskInfoSystem:RegisterTaskStartDelegate(luaObject, callback)
  if self.MultiCastDelegate_OnTaskStart ~= nil then
    return self.MultiCastDelegate_OnTaskStart:Register(luaObject, callback)
  else
    return nil
  end
end

function s_Common_TS_TaskInfoSystem:UnRegisterTaskStartDelegate(BindId)
  if self.MultiCastDelegate_OnTaskStart then
    self.MultiCastDelegate_OnTaskStart:UnRegister(BindId)
  end
end

function s_Common_TS_TaskInfoSystem:MakeInstanceIDByPersistData(Data)
  local TaskID = Data.TaskID
  local TaskType = Data.TaskType
  local Index = Data.Index
  if not TaskID then
    _SP.Logger.LogError("s_Common_TS_TaskInfoSystem:MakeInstanceIDByPersistData TaskID is nil, ID: %q", Data.ID)
    return 0
  end
  if not TaskType then
    _SP.Logger.LogError("s_Common_TS_TaskInfoSystem:MakeInstanceIDByPersistData TaskType is nil, ID: %q", Data.ID)
    return 0
  end
  if not Index then
    _SP.Logger.LogError("s_Common_TS_TaskInfoSystem:MakeInstanceIDByPersistData Index is nil, ID: %q", Data.ID)
    return 0
  end
  return self:MakeInstanceIDByTask(TaskID, TaskType, Index)
end

function s_Common_TS_TaskInfoSystem:MakeInstanceIDByTask(TaskID, TaskType, Index)
  return math.floor(TaskID) * 10000 + math.floor(TaskType) * 100 + math.floor(Index)
end

function s_Common_TS_TaskInfoSystem:ParseInstanceID(InstanceID)
  local ID = math.floor(InstanceID)
  local Index = ID % 100
  ID = math.floor(ID / 100)
  local TaskType = ID % 100
  ID = math.floor(ID / 100)
  local TaskID = ID
  return TaskID, TaskType, Index
end

function s_Common_TS_TaskInfoSystem:OnActionEnter_Settlement(TaskType, ActionLuaObject)
  local ret = self:Req_ChangeActionState(TaskType, ActionLuaObject)
  self.MultiCastDelegate_OnActionSettlement:Broadcast(TaskType, ActionLuaObject.ActionID, ActionLuaObject.ParentStepID, ActionLuaObject.ParentTaskID, SubModuleConfig.ActionType.StepAction)
  return ret
end

function s_Common_TS_TaskInfoSystem:OnActionFinish_Loading(TaskType, ActionLuaObject)
  ActionLuaObject:StartLoadAction()
  self.TimeoutWatcher:OnActionStartLoading(ActionLuaObject)
end

function s_Common_TS_TaskInfoSystem:OnActionFinish_LoadingFinish(TaskType, ActionLuaObject)
  self.TimeoutWatcher:OnActionEndLoading(ActionLuaObject)
  self:OnStepActionLoadOver(TaskType, ActionLuaObject.ParentStepID)
  local StepLuaObject = self:GetTargetStepLuaObject(TaskType, ActionLuaObject.ParentStepID)
  if StepLuaObject.CurrentState >= self.SubModuleConfig.StepState.Creating then
    self:AppendActionStateStack(TaskType, ActionLuaObject.ActionID, self.SubModuleConfig.ActionState.Creating)
  end
end

function s_Common_TS_TaskInfoSystem:OnActionFinish_Creating(TaskType, ActionLuaObject)
  self.TimeoutWatcher:OnActionStartCreating(ActionLuaObject)
  ActionLuaObject:StartCreating()
  local StepLuaObject = self:GetTargetStepLuaObject(TaskType, ActionLuaObject.ParentStepID)
  if StepLuaObject.CurrentState >= self.SubModuleConfig.StepState.CreatingFinish then
    self:AppendActionStateStack(TaskType, ActionLuaObject.ActionID, self.SubModuleConfig.ActionState.CreatingFinish)
  end
end

function s_Common_TS_TaskInfoSystem:OnActionFinish_CreatingFinish(TaskType, ActionLuaObject)
  self:OnStepActionCreateOver(TaskType, ActionLuaObject.ParentStepID)
  self.TimeoutWatcher:OnActionEndCreating(ActionLuaObject)
  local StepLuaObject = self:GetTargetStepLuaObject(TaskType, ActionLuaObject.ParentStepID)
  if StepLuaObject.CurrentState >= self.SubModuleConfig.StepState.Ready then
    self:AppendActionStateStack(TaskType, ActionLuaObject.ActionID, self.SubModuleConfig.ActionState.Ready)
  end
  if StepLuaObject.CurrentState >= self.SubModuleConfig.StepState.InStep then
    self:AppendActionStateStack(TaskType, ActionLuaObject.ActionID, self.SubModuleConfig.ActionState.InLevelAction)
  end
end

function s_Common_TS_TaskInfoSystem:OnActionFinish_InLevelAction(TaskType, ActionLuaObject)
  self.MultiCastDelegate_OnActionStart:Broadcast(TaskType, ActionLuaObject.ActionID, ActionLuaObject.ParentStepID, ActionLuaObject.ParentTaskID, SubModuleConfig.ActionType.StepAction)
  ActionLuaObject:StartAction()
end

function s_Common_TS_TaskInfoSystem:OnActionFinish_Settlement(TaskType, ActionLuaObject)
  self.TimeoutWatcher:OnActionStartSettlement(ActionLuaObject)
  self.MultiCastDelegate_OnActionFinished:Broadcast(TaskType, ActionLuaObject.ActionID, ActionLuaObject.ParentStepID, ActionLuaObject.ParentTaskID, SubModuleConfig.ActionType.StepAction)
end

function s_Common_TS_TaskInfoSystem:CheckStepAllActionSettlement(TaskType, StepID)
  local StepLuaObject = self:GetTargetStepLuaObject(TaskType, StepID)
  if not StepLuaObject then
    return false
  end
  local StepActionIDList = StepLuaObject.Actions
  for _, ActionID in ipairs(StepActionIDList) do
    local ActionObject = self:GetTargetActionLuaObject(TaskType, ActionID)
    local bShouldBeLoaded, _ = self:CheckTargetActionObjectShouldBeLoaded(ActionObject)
    if bShouldBeLoaded and ActionObject.CurrentState < ActionState.Settlement then
      local bHasSettlePending = false
      for _, State in ipairs(ActionObject.StateQueue) do
        if State >= ActionState.Settlement then
          bHasSettlePending = true
        end
      end
      if not bHasSettlePending then
        return false
      end
    end
  end
  return true
end

function s_Common_TS_TaskInfoSystem:OnActionFinish_SettlementFinish(TaskType, ActionLuaObject)
  self.TimeoutWatcher:OnActionEndSettlement(ActionLuaObject)
  ActionLuaObject:OnActionSettlementFinish()
  self:AppendActionStateStack(TaskType, ActionLuaObject.ActionID, ActionState.Finished)
  if self:CheckStepAllActionSettlementOver(TaskType, ActionLuaObject.ActionID) == true then
    self:OnStepAllActionSettlementOver(TaskType, ActionLuaObject.ParentStepID)
  end
end

function s_Common_TS_TaskInfoSystem:OnActionFinish_Finished(TaskType, ActionLuaObject)
  if ActionLuaObject.DestroyType == SubModuleConfig.ActionDestroyType.OnThisActionEnd then
    self:AppendActionStateStack(TaskType, ActionLuaObject.ActionID, ActionState.PreDestroy)
  end
end

function s_Common_TS_TaskInfoSystem:OnActionFinish_PreDestroy(TaskType, ActionLuaObject)
  self:AppendActionStateStack(TaskType, ActionLuaObject.ActionID, ActionState.Destroyed)
end

function s_Common_TS_TaskInfoSystem:OnActionFinish_Destroyed(TaskType, ActionLuaObject)
  self.DLink_InDestroyActionList:add(ActionLuaObject.ActionID, TaskType)
end

function s_Common_TS_TaskInfoSystem:OnFailedActionChange_Loading(TaskType, FailedActionLuaObject)
  self.TimeoutWatcher:OnActionStartLoading(FailedActionLuaObject)
  FailedActionLuaObject:StartLoadAction()
end

function s_Common_TS_TaskInfoSystem:OnFailedActionChange_LoadingFinish(TaskType, FailedActionLuaObject)
  self.TimeoutWatcher:OnActionEndLoading(FailedActionLuaObject)
  self:OnStepActionLoadOver(TaskType, FailedActionLuaObject.ParentStepID)
  local StepLuaObject = self:GetTargetStepLuaObject(TaskType, FailedActionLuaObject.ParentStepID)
  if StepLuaObject.CurrentState >= self.SubModuleConfig.StepState.Creating then
    self:AppendActionStateStack(TaskType, FailedActionLuaObject.ActionID, self.SubModuleConfig.ActionState.Creating)
  end
end

function s_Common_TS_TaskInfoSystem:OnFailedActionChange_Creating(TaskType, FailedActionLuaObject)
  self.TimeoutWatcher:OnActionStartCreating(FailedActionLuaObject)
  FailedActionLuaObject:StartCreating()
  local StepLuaObject = self:GetTargetStepLuaObject(TaskType, FailedActionLuaObject.ParentStepID)
  if StepLuaObject.CurrentState >= self.SubModuleConfig.StepState.CreatingFinish then
    self:AppendActionStateStack(TaskType, FailedActionLuaObject.ActionID, self.SubModuleConfig.ActionState.CreatingFinish)
  end
end

function s_Common_TS_TaskInfoSystem:OnFailedActionChange_CreatingFinish(TaskType, FailedActionLuaObject)
  self.TimeoutWatcher:OnActionEndCreating(FailedActionLuaObject)
  self:OnStepActionCreateOver(TaskType, FailedActionLuaObject.ParentStepID)
  local StepLuaObject = self:GetTargetStepLuaObject(TaskType, FailedActionLuaObject.ParentStepID)
  if StepLuaObject.CurrentState >= self.SubModuleConfig.StepState.Ready then
    self:AppendActionStateStack(TaskType, FailedActionLuaObject.ActionID, self.SubModuleConfig.ActionState.Ready)
  end
  if StepLuaObject.CurrentState >= self.SubModuleConfig.StepState.InStep then
    self:AppendActionStateStack(TaskType, FailedActionLuaObject.ActionID, self.SubModuleConfig.ActionState.InLevelAction)
  end
end

function s_Common_TS_TaskInfoSystem:OnFailedActionChange_InLevelAction(TaskType, FailedActionLuaObject)
  FailedActionLuaObject:StartAction()
end

function s_Common_TS_TaskInfoSystem:OnFailedActionChange_Settlement(TaskType, FailedActionLuaObject)
  self.TimeoutWatcher:OnActionStartSettlement(FailedActionLuaObject)
  self:Req_ChangeActionImmediately(TaskType, FailedActionLuaObject.ActionID)
end

function s_Common_TS_TaskInfoSystem:OnFailedActionChange_SettlementFinish(TaskType, FailedActionLuaObject)
  self.TimeoutWatcher:OnActionEndSettlement(FailedActionLuaObject)
  self:AppendActionStateStack(TaskType, FailedActionLuaObject.ActionID, ActionState.Finished)
end

function s_Common_TS_TaskInfoSystem:OnFailedActionChange_Finished(TaskType, FailedActionLuaObject)
  if FailedActionLuaObject.DestroyType == SubModuleConfig.ActionDestroyType.OnThisActionEnd or FailedActionLuaObject.DestroyType == SubModuleConfig.ActionDestroyType.OnThisStepEnd then
    self:PreDestroyTargetAction(TaskType, FailedActionLuaObject.ActionID)
  end
end

function s_Common_TS_TaskInfoSystem:OnFailedActionChange_PreDestroy(TaskType, FailedActionLuaObject)
  self.TimeoutWatcher:OnActionEndSettlement(FailedActionLuaObject)
  self:AppendActionStateStack(TaskType, FailedActionLuaObject.ActionID, ActionState.Destroyed)
end

function s_Common_TS_TaskInfoSystem:OnFailedActionChange_Destroyed(TaskType, FailedActionLuaObject)
  self.DLink_InDestroyActionList:add(FailedActionLuaObject.ActionID, TaskType)
end

function s_Common_TS_TaskInfoSystem:OnPostActionChange_Loading(TaskType, PostActionLuaObject)
  self.TimeoutWatcher:OnActionStartLoading(PostActionLuaObject)
  PostActionLuaObject:StartLoadAction()
end

function s_Common_TS_TaskInfoSystem:OnPostActionChange_LoadingFinish(TaskType, PostActionLuaObject)
  self.TimeoutWatcher:OnActionEndLoading(PostActionLuaObject)
  self:OnStepActionLoadOver(TaskType, PostActionLuaObject.ParentStepID)
  local StepLuaObject = self:GetTargetStepLuaObject(TaskType, PostActionLuaObject.ParentStepID)
  if StepLuaObject.CurrentState >= self.SubModuleConfig.StepState.Creating then
    self:AppendActionStateStack(TaskType, PostActionLuaObject.ActionID, self.SubModuleConfig.ActionState.Creating)
  end
end

function s_Common_TS_TaskInfoSystem:OnPostActionChange_Creating(TaskType, PostActionLuaObject)
  self.TimeoutWatcher:OnActionStartCreating(PostActionLuaObject)
  PostActionLuaObject:StartCreating()
  local StepLuaObject = self:GetTargetStepLuaObject(TaskType, PostActionLuaObject.ParentStepID)
  if StepLuaObject.CurrentState >= self.SubModuleConfig.StepState.CreatingFinish then
    self:AppendActionStateStack(TaskType, PostActionLuaObject.ActionID, self.SubModuleConfig.ActionState.CreatingFinish)
  end
end

function s_Common_TS_TaskInfoSystem:OnPostActionChange_CreatingFinish(TaskType, PostActionLuaObject)
  self.TimeoutWatcher:OnActionEndCreating(PostActionLuaObject)
  self:OnStepActionCreateOver(TaskType, PostActionLuaObject.ParentStepID)
  local StepLuaObject = self:GetTargetStepLuaObject(TaskType, PostActionLuaObject.ParentStepID)
  if StepLuaObject.CurrentState >= self.SubModuleConfig.StepState.Ready then
    self:AppendActionStateStack(TaskType, PostActionLuaObject.ActionID, self.SubModuleConfig.ActionState.Ready)
  end
end

function s_Common_TS_TaskInfoSystem:OnPostActionChange_InLevelAction(TaskType, PostActionLuaObject)
  PostActionLuaObject:StartAction()
end

function s_Common_TS_TaskInfoSystem:OnPostActionChange_Settlement(TaskType, PostActionLuaObject)
  self.TimeoutWatcher:OnActionStartSettlement(PostActionLuaObject)
  self:AppendActionStateStack(TaskType, PostActionLuaObject.ActionID, ActionState.SettlementFinish)
end

function s_Common_TS_TaskInfoSystem:OnPostActionChange_SettlementFinish(TaskType, PostActionLuaObject)
  self.TimeoutWatcher:OnActionEndSettlement(PostActionLuaObject)
  self:AppendActionStateStack(TaskType, PostActionLuaObject.ActionID, ActionState.Finished)
end

function s_Common_TS_TaskInfoSystem:OnPostActionChange_Finished(TaskType, PostActionLuaObject)
  if PostActionLuaObject.DestroyType == SubModuleConfig.ActionDestroyType.OnThisActionEnd or PostActionLuaObject.DestroyType == SubModuleConfig.ActionDestroyType.OnThisStepEnd then
    self:PreDestroyTargetTask(TaskType, PostActionLuaObject.ParentTaskID)
  else
    local parentStepObj = self:GetTargetStepLuaObject(TaskType, PostActionLuaObject.ParentStepID)
    if parentStepObj then
      local waitOtherPostAct = false
      for _, postActID in pairs(parentStepObj.PostActions) do
        local postActObj = self:GetTargetActionLuaObject(TaskType, postActID)
        if postActObj and postActObj.CurrentState < ActionState.Finished then
          waitOtherPostAct = true
        end
      end
      if not waitOtherPostAct then
        local StepLuaObject = self:GetTargetStepLuaObject(TaskType, PostActionLuaObject.ParentStepID)
        if StepLuaObject and StepLuaObject.CurrentState >= self.SubModuleConfig.StepState.Finished then
          self:PreDestroyTargetStep(TaskType, PostActionLuaObject.ParentStepID, SubModuleConfig.DestroyTaskReason.StepFinished)
        end
      end
    end
  end
end

function s_Common_TS_TaskInfoSystem:OnPostActionChange_PreDestroy(TaskType, PostActionLuaObject)
  self:AppendActionStateStack(TaskType, PostActionLuaObject.ActionID, ActionState.Destroyed)
end

function s_Common_TS_TaskInfoSystem:OnPostActionChange_Destroyed(TaskType, PostActionLuaObject)
  self.DLink_InDestroyActionList:add(PostActionLuaObject.ActionID, TaskType)
end

function s_Common_TS_TaskInfoSystem:OnFailedPostActionChange_Loading(TaskType, FailedActionLuaObject)
  self.TimeoutWatcher:OnActionStartLoading(FailedActionLuaObject)
  FailedActionLuaObject:StartLoadAction()
end

function s_Common_TS_TaskInfoSystem:OnFailedPostActionChange_LoadingFinish(TaskType, FailedActionLuaObject)
  self.TimeoutWatcher:OnActionEndLoading(FailedActionLuaObject)
  self:OnStepActionLoadOver(TaskType, FailedActionLuaObject.ParentStepID)
  local StepLuaObject = self:GetTargetStepLuaObject(TaskType, FailedActionLuaObject.ParentStepID)
  if StepLuaObject.CurrentState >= self.SubModuleConfig.StepState.Creating then
    self:AppendActionStateStack(TaskType, FailedActionLuaObject.ActionID, self.SubModuleConfig.ActionState.Creating)
  end
end

function s_Common_TS_TaskInfoSystem:OnFailedPostActionChange_Creating(TaskType, FailedActionLuaObject)
  self.TimeoutWatcher:OnActionStartCreating(FailedActionLuaObject)
  FailedActionLuaObject:StartCreating()
  local StepLuaObject = self:GetTargetStepLuaObject(TaskType, FailedActionLuaObject.ParentStepID)
  if StepLuaObject.CurrentState >= self.SubModuleConfig.StepState.CreatingFinish then
    self:AppendActionStateStack(TaskType, FailedActionLuaObject.ActionID, self.SubModuleConfig.ActionState.CreatingFinish)
  end
end

function s_Common_TS_TaskInfoSystem:OnFailedPostActionChange_CreatingFinish(TaskType, FailedActionLuaObject)
  self.TimeoutWatcher:OnActionEndCreating(FailedActionLuaObject)
  self:OnStepActionCreateOver(TaskType, FailedActionLuaObject.ParentStepID)
  local StepLuaObject = self:GetTargetStepLuaObject(TaskType, FailedActionLuaObject.ParentStepID)
  if StepLuaObject.CurrentState >= self.SubModuleConfig.StepState.Ready then
    self:AppendActionStateStack(TaskType, FailedActionLuaObject.ActionID, self.SubModuleConfig.ActionState.Ready)
  end
end

function s_Common_TS_TaskInfoSystem:OnFailedPostActionChange_InLevelAction(TaskType, FailedActionLuaObject)
  FailedActionLuaObject:StartAction()
end

function s_Common_TS_TaskInfoSystem:OnFailedPostActionChange_Settlement(TaskType, FailedActionLuaObject)
  self:AppendActionStateStack(TaskType, FailedActionLuaObject.ActionID, ActionState.SettlementFinish)
end

function s_Common_TS_TaskInfoSystem:OnFailedPostActionChange_SettlementFinish(TaskType, FailedActionLuaObject)
  self.TimeoutWatcher:OnActionEndSettlement(FailedActionLuaObject)
  self:AppendActionStateStack(TaskType, FailedActionLuaObject.ActionID, ActionState.Finished)
end

function s_Common_TS_TaskInfoSystem:OnFailedPostActionChange_Finished(TaskType, FailedActionLuaObject)
  self:PreDestroyTargetAction(TaskType, FailedActionLuaObject.ActionID, SubModuleConfig.DestroyTaskReason.StepFinished)
end

function s_Common_TS_TaskInfoSystem:OnFailedPostActionChange_PreDestroy(TaskType, FailedActionLuaObject)
  self:AppendActionStateStack(TaskType, FailedActionLuaObject.ActionID, ActionState.Destroyed)
end

function s_Common_TS_TaskInfoSystem:OnFailedPostActionChange_Destroyed(TaskType, FailedActionLuaObject)
  self.DLink_InDestroyActionList:add(FailedActionLuaObject.ActionID, TaskType)
end

function s_Common_TS_TaskInfoSystem:InitActionHandlers()
  self.ActionEnterHandler = {}
  self.ActionEnterHandler[ActionState.Settlement] = self.OnActionEnter_Settlement
  self.ActionFinishHandler = {}
  self.ActionFinishHandler[ActionState.Loading] = self.OnActionFinish_Loading
  self.ActionFinishHandler[ActionState.LoadingFinish] = self.OnActionFinish_LoadingFinish
  self.ActionFinishHandler[ActionState.Creating] = self.OnActionFinish_Creating
  self.ActionFinishHandler[ActionState.CreatingFinish] = self.OnActionFinish_CreatingFinish
  self.ActionFinishHandler[ActionState.InLevelAction] = self.OnActionFinish_InLevelAction
  self.ActionFinishHandler[ActionState.Settlement] = self.OnActionFinish_Settlement
  self.ActionFinishHandler[ActionState.SettlementFinish] = self.OnActionFinish_SettlementFinish
  self.ActionFinishHandler[ActionState.Finished] = self.OnActionFinish_Finished
  self.ActionFinishHandler[ActionState.PreDestroy] = self.OnActionFinish_PreDestroy
  self.ActionFinishHandler[ActionState.Destroyed] = self.OnActionFinish_Destroyed
  self.FailedActionHandler = {}
  self.FailedActionHandler[ActionState.Loading] = self.OnFailedActionChange_Loading
  self.FailedActionHandler[ActionState.LoadingFinish] = self.OnFailedActionChange_LoadingFinish
  self.FailedActionHandler[ActionState.Creating] = self.OnFailedActionChange_Creating
  self.FailedActionHandler[ActionState.CreatingFinish] = self.OnFailedActionChange_CreatingFinish
  self.FailedActionHandler[ActionState.InLevelAction] = self.OnFailedActionChange_InLevelAction
  self.FailedActionHandler[ActionState.Settlement] = self.OnFailedActionChange_Settlement
  self.FailedActionHandler[ActionState.SettlementFinish] = self.OnFailedActionChange_SettlementFinish
  self.FailedActionHandler[ActionState.Finished] = self.OnFailedActionChange_Finished
  self.FailedActionHandler[ActionState.PreDestroy] = self.OnFailedActionChange_PreDestroy
  self.FailedActionHandler[ActionState.Destroyed] = self.OnFailedActionChange_Destroyed
  self.PostActionHandler = {}
  self.PostActionHandler[ActionState.Loading] = self.OnPostActionChange_Loading
  self.PostActionHandler[ActionState.LoadingFinish] = self.OnPostActionChange_LoadingFinish
  self.PostActionHandler[ActionState.Creating] = self.OnPostActionChange_Creating
  self.PostActionHandler[ActionState.CreatingFinish] = self.OnPostActionChange_CreatingFinish
  self.PostActionHandler[ActionState.InLevelAction] = self.OnPostActionChange_InLevelAction
  self.PostActionHandler[ActionState.Settlement] = self.OnPostActionChange_Settlement
  self.PostActionHandler[ActionState.SettlementFinish] = self.OnPostActionChange_SettlementFinish
  self.PostActionHandler[ActionState.Finished] = self.OnPostActionChange_Finished
  self.PostActionHandler[ActionState.PreDestroy] = self.OnPostActionChange_PreDestroy
  self.PostActionHandler[ActionState.Destroyed] = self.OnPostActionChange_Destroyed
  self.FailedPostActionHandler = {}
  self.FailedPostActionHandler[ActionState.Loading] = self.OnFailedPostActionChange_Loading
  self.FailedPostActionHandler[ActionState.LoadingFinish] = self.OnFailedPostActionChange_LoadingFinish
  self.FailedPostActionHandler[ActionState.Creating] = self.OnFailedPostActionChange_Creating
  self.FailedPostActionHandler[ActionState.CreatingFinish] = self.OnFailedPostActionChange_CreatingFinish
  self.FailedPostActionHandler[ActionState.InLevelAction] = self.OnFailedPostActionChange_InLevelAction
  self.FailedPostActionHandler[ActionState.Settlement] = self.OnFailedPostActionChange_Settlement
  self.FailedPostActionHandler[ActionState.SettlementFinish] = self.OnFailedPostActionChange_SettlementFinish
  self.FailedPostActionHandler[ActionState.Finished] = self.OnFailedPostActionChange_Finished
  self.FailedPostActionHandler[ActionState.PreDestroy] = self.OnFailedPostActionChange_PreDestroy
  self.FailedPostActionHandler[ActionState.Destroyed] = self.OnFailedPostActionChange_Destroyed
end

function s_Common_TS_TaskInfoSystem:IsRoleEffective()
  if not self.SystemStateObserver then
    return true
  end
  if not self.bActiveFinished then
    return true
  end
  local bEffective = self.SystemStateObserver:GetConditionState(_SP.DataManager.DataEnumTypeConfig.SystemDisableSource.RoleEffective)
  if self.bRecordRoleEffective ~= bEffective then
    self.bRecordRoleEffective = bEffective
    if bEffective then
      _SP.Logger.LogWithGFrameNumber("s_Common_TS_TaskInfoSystem:IsRoleEffective Role Effective, bEffective: %s", tostring(bEffective))
    else
      _SP.Logger.LogWithGFrameNumber("s_Common_TS_TaskInfoSystem:IsRoleEffective Role Not Effective, bEffective: %s", tostring(bEffective))
    end
  end
  return bEffective
end

function s_Common_TS_TaskInfoSystem:CheckPlayerArrivePositionRule()
  if self.RoleManagerModule == nil then
    return false
  end
  local roleOutState = self.RoleManagerModule:GetRoleOuterState()
  if roleOutState == UE.ESPRoleState.Battle then
    return false
  end
  local WorldState = _SP.WorldStateSystem:GetCurrentWorldState()
  if nil ~= self.SubModuleConfig.CheckWorldStateRule_LAPosition[WorldState] then
    return true
  end
  return false
end

function s_Common_TS_TaskInfoSystem:ChangeTaskPuzzleToFailed(TaskType, TaskID, PuzzleID)
  local PuzzleModule = self:GetOtherSubModule("PuzzleModule")
  if not PuzzleModule then
    return
  end
  local TaskObj = self:GetTargetTaskLuaObject(TaskType, TaskID)
  if not TaskObj then
    return
  end
  if not PuzzleID then
    _SP.Logger.LogError("s_Common_TS_TaskInfoSystem:ResetTaskAndPuzzle PuzzleID is nil, TaskType : %s TaskID : %s", tostring(TaskType), tostring(TaskID))
    return
  end
  TaskObj:SetNeedFailCountdown(false)
  PuzzleModule:FinishPuzzle(PuzzleID, false)
  _SP.Logger.LogWithGFrameNumber("s_Common_TS_TaskInfoSystem:ChangeTaskPuzzleToFailed, TaskType : %s TaskID : %s PuzzleID : %s", tostring(TaskType), tostring(TaskID), tostring(PuzzleID))
end

function s_Common_TS_TaskInfoSystem:IsActiveFinished()
  return self.bActiveFinished
end

return s_Common_TS_TaskInfoSystem
