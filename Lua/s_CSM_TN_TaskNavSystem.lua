local s_CSM_TN_TaskNavSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_TN_TaskNavSystem:OnConstruct(waitingList)
  self.TaskType = _SP.DataManager.DataEnumTypeConfig.EGameTaskType.QuestMain
  self.CurTrackTaskID = nil
  self.CurTrackActionMap = {}
  self.TaskState = self.SubModuleConfig.TaskState
  self.StepState = self.SubModuleConfig.StepState
  self.ActionState = self.SubModuleConfig.ActionState
  self.OnTrackTaskChange = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnTaskReceived = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnTaskStateChange = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnStepStateChange = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnActionStateChange = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.TaskModule = self:GetOtherSubModule("GameTaskSystem")
  if self.TaskModule then
    self.TaskInfoSystem = self.TaskModule:GetSubModuleSystem("TaskInfoSystem")
  end
  self.RegisterHandleMap_TaskInfoSystem = {}
  self.Timer_CheckInitData = _SP.DeclarationUtil:LuaTimerEvent()
  self.Timer_CheckInitData:Bind(self, self.OnTimerEnd_CheckInitData)
  self.MaxTime_CheckInitData = 5
  self.bCanUpdateNavPoint = false
  self.bInitDungeonTask = false
  self.DebugTask = true
  self.bWaitingForNetwork = false
  self.ClientTrackTaskID = nil
  self.PendingTrackSourceMap = {}
  self.bMainUIActive = false
  self.DesireNextTrackTaskID = nil
  self.InitUnFinishedTaskIDList = {}
  self.MapSaveTaskIDMap = {}
  self.WaitingTaskInfoLoadedFinishedMap = {}
  self.BaseTaskBatchID = 1
  self.TaskIDToTaskBatchIDMap = {}
  self.MultiCastDelegate_OnEnterValidAreaStateChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Timer_DisableActionFinishedChangeNav = _SP.DeclarationUtil.LuaTimerEvent()
  self.TimeOfDisableActionFinishedChangeNav = 2
  self.Timer_DisableActionFinishedChangeNav:Bind(self, self.DoNothing)
  self.WaitingReceivedTaskList = {}
  self.TimeOfDelayReceivedTask = 0.2
  self.Timer_DelayReceivedTask = _SP.DeclarationUtil.LuaTimerEvent()
  self.Timer_DelayReceivedTask:Bind(self, self.OnDelayReceivedTask)
  self.ValidAreaInstanceIDMap = {}
  self:InitValidAreaInstanceIDMap()
  if self.TaskModule then
    self.TaskLoadSystem = self.TaskModule:GetSubModuleSystem("TaskLoad")
    self.TaskLoadSystem_Direct = self.TaskModule:GetSubModuleSystem("TaskLoadDirect")
    if not self.TaskLoadSystem then
      _SP.Logger.LogWarn("s_CSM_TN_TaskNavSystem:OnConstruct TaskLoad system is missing")
    end
    if not self.TaskLoadSystem_Direct then
      _SP.Logger.LogWarn("s_CSM_TN_TaskNavSystem:OnConstruct TaskLoadDirect system is missing")
    end
  end
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  self.FrameCount = 0
  self.PlayTaskAudioTaskID = nil
end

local TaskInfoSystemRegisterInfoMap = {
  MultiCastDelegate_OnTaskStart = "OnTaskStart_Base",
  MultiCastDelegate_OnTaskSuccess = "OnTaskSuccess_Base",
  MultiCastDelegate_OnTaskFailed = "OnTaskFailed_Base",
  MultiCastDelegate_OnTaskPreDestroy = "OnTaskPreDestroy_Base",
  MultiCastDelegate_OnTaskDestroy = "OnTaskDestroy_Base",
  MultiCastDelegate_OnStepStart = "OnStepStart_Base",
  MultiCastDelegate_OnStepFinished = "OnStepFinished_Base",
  MultiCastDelegate_OnStepFailed = "OnStepFailed_Base",
  MultiCastDelegate_OnActionStart = "OnActionStart_Base",
  MultiCastDelegate_OnActionFinished = "OnActionFinished_Base"
}

function s_CSM_TN_TaskNavSystem:OnInitialize(waitingList)
  self.NavigationModule = self:GetOtherSubModule("NavigationSubModule")
  if self.NavigationModule then
    self.NavigationSystem = self.NavigationModule:GetSubModuleSystem("Navigation")
  end
  local NavigationTrackModule = self:GetOtherSubModule("NavigationTrackModule")
  if NavigationTrackModule then
    self.NavigationUISystem = NavigationTrackModule:GetSubModuleSystem("NavigationUISystem")
  end
  local MapSubModule = self:GetOtherSubModule("MapSubModule")
  if MapSubModule then
    self.MapSystem = MapSubModule:GetSubModuleSystem("Map")
  end
  self.WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
  if self.TaskInfoSystem then
    for RegisterName, FunctionName in pairs(TaskInfoSystemRegisterInfoMap) do
      if self.TaskInfoSystem[RegisterName] and type(self[FunctionName]) == "function" then
        self.RegisterHandleMap_TaskInfoSystem[RegisterName] = self.TaskInfoSystem[RegisterName]:Register(self, self[FunctionName])
      elseif not self.TaskInfoSystem[RegisterName] then
        _SP.Logger.LogWarn("TaskInfoSystem has no Register %s ", RegisterName)
      elseif type(self[FunctionName]) ~= "function" then
        _SP.Logger.LogWarn("s_CSM_TN_TaskNavSystem has no Function %s ", FunctionName)
      end
    end
  end
  self.Timer_DisableActionFinishedChangeNav:Start(false, self.TimeOfDisableActionFinishedChangeNav)
  self.CurCheckTaskDataTime = 0
  self.WaitingReceivedTaskList = {}
  self.TaskNavUISystem = self:GetSubModuleOtherSystem("TaskNavUI")
  self.NetworkSystem = self:GetSubModuleOtherSystem("TaskNavSystem_Network")
  if self.TaskInfoSystem then
    self.OnUnloadTaskStartHandle = self.TaskInfoSystem.MultiCastDelegate_OnUnloadTaskStart:Register(self, self.OnUnloadTaskStart)
    self.OnTaskObjectStateChangeHandle = self.TaskInfoSystem.MultiCastDelegate_OnTaskStateChange:Register(self, self.OnTaskObjectStateChange)
  end
  self.ProxyHandle_TrackAreaValid = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.TrackAreaValid
  })
  self.InitUnFinishedTaskIDList = self:GetCurMapUnFinishedTaskIDList()
  local TaskBatchID = self.BaseTaskBatchID
  self.BaseTaskBatchID = self.BaseTaskBatchID + 1
  for _, TaskID in pairs(self.InitUnFinishedTaskIDList) do
    self.TaskIDToTaskBatchIDMap[TaskID] = TaskBatchID
  end
  self.GameBigWorldTimeModule = self:GetOtherSubModule("GameBigWorldTime")
  self:InitMainUIActiveState()
  if self.TaskModule then
    self:InitTrackTask(waitingList)
  end
end

function s_CSM_TN_TaskNavSystem:InitMainUIActiveState()
  local bActive = false
  if _SP.SystemFunctionController then
    bActive = _SP.SystemFunctionController:IsSystemFunctionActive(_SP.SystemFunctionController.Config.SystemFunctionType.UIController) == true
  end
  self.bMainUIActive = bActive
  self.UIControllerSubModule = self:GetOtherSubModule("CommonUISubModule")
  if not self.UIControllerSubModule then
    _SP.Logger.LogWarn("s_CSM_TN_TaskNavSystem:InitMainUIActiveState CommonUISubModule is nil, MainUI state will not be updated")
    return
  end
  if self.UIControllerSubModule.Delegate_OnMainUIActive then
    self.Bind_OnMainUIActive = self.UIControllerSubModule.Delegate_OnMainUIActive:Register(self, self.OnMainUIActive)
  end
  if self.UIControllerSubModule.Delegate_OnMainUIDeActive then
    self.Bind_OnMainUIDeActive = self.UIControllerSubModule.Delegate_OnMainUIDeActive:Register(self, self.OnMainUIDeActive)
  end
end

function s_CSM_TN_TaskNavSystem:OnMainUIActive()
  self.bMainUIActive = true
end

function s_CSM_TN_TaskNavSystem:OnMainUIDeActive()
  self.bMainUIActive = false
end

function s_CSM_TN_TaskNavSystem:OnUnInitialize()
  if self.TaskInfoSystem then
    for RegisterName, Handle in pairs(self.RegisterHandleMap_TaskInfoSystem) do
      self.TaskInfoSystem[RegisterName]:UnRegister(Handle)
    end
    self.RegisterHandleMap_TaskInfoSystem = {}
  end
  if self.TaskInfoSystem then
    self.TaskInfoSystem.MultiCastDelegate_OnUnloadTaskStart:UnRegister(self.OnUnloadTaskStartHandle)
    self.TaskInfoSystem.MultiCastDelegate_OnTaskStateChange:UnRegister(self.OnTaskObjectStateChangeHandle)
  end
  if self.UIControllerSubModule then
    if self.Bind_OnMainUIActive then
      self.UIControllerSubModule.Delegate_OnMainUIActive:UnRegister(self.Bind_OnMainUIActive)
      self.Bind_OnMainUIActive = nil
    end
    if self.Bind_OnMainUIDeActive then
      self.UIControllerSubModule.Delegate_OnMainUIDeActive:UnRegister(self.Bind_OnMainUIDeActive)
      self.Bind_OnMainUIDeActive = nil
    end
    self.UIControllerSubModule = nil
  end
  self.PendingTrackSourceMap = {}
end

function s_CSM_TN_TaskNavSystem:OnActive()
  self.bCanUpdateNavPoint = true
  if not self.TaskInfoSystem then
    return
  end
  if self.RedDotUIModule then
    local allUnFinishedTask = self.TaskInfoSystem:GetUnFinishedTaskIDList(self.TaskType)
    for _, taskID in pairs(allUnFinishedTask) do
      local bTaskShow = self:IsTaskShow(taskID)
      if not bTaskShow or self:IsTaskHasUnLockFeature(taskID) then
        self.RedDotUIModule:DisableRedDot(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.TaskPanel_Item, taskID)
      else
        self.RedDotUIModule:RestoreDisabledRedDot(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.TaskPanel_Item, taskID)
      end
    end
  end
  if self.CurTrackTaskID then
    self:UpdateNavPoint()
    self.OnTrackTaskChange:Broadcast(self.CurTrackTaskID)
    if self.CurTrackTaskID then
      self.OnTaskStateChange:Broadcast(self.CurTrackTaskID, self.TaskState.Start)
      self:DebugTask_TaskLog(self.CurTrackTaskID, "\229\189\147\229\137\141\230\173\163\229\156\168\232\191\189\232\184\170\228\187\187\229\138\161")
      self.FrameCount = 0
      self.PlayTaskAudioTaskID = self.CurTrackTaskID
    end
    if self.RedDotUIModule ~= nil then
      local MarkReadTaskIDList = {
        self.CurTrackTaskID
      }
      local TaskUIConfig = self:GetTaskUIConfig(self.CurTrackTaskID)
      if TaskUIConfig and TaskUIConfig.LoadTaskList and #TaskUIConfig.LoadTaskList > 0 then
        for _, LoadTaskID in ipairs(TaskUIConfig.LoadTaskList) do
          table.insert(MarkReadTaskIDList, LoadTaskID)
          self.RedDotUIModule:DisableRedDot(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.TaskPanel_Item, LoadTaskID)
        end
      end
      self.RedDotUIModule:DisableRedDot(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.TaskPanel_Item, self.CurTrackTaskID)
      self.RedDotUIModule:MarkDynamicRedDotRead(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.TaskPanel_Item, MarkReadTaskIDList)
    end
  end
  self:InitTaskShowOnMap()
  self.InitUnFinishedTaskIDList = {}
end

function s_CSM_TN_TaskNavSystem:OnClear(waitingList)
end

function s_CSM_TN_TaskNavSystem:OnCoreTick(DeltaTime)
  self.Timer_CheckInitData:TickEvent(DeltaTime)
  self.Timer_DelayReceivedTask:TickEvent(DeltaTime)
  self.Timer_DisableActionFinishedChangeNav:TickEvent(DeltaTime)
  if self.PlayTaskAudioTaskID then
    if self.FrameCount < 2 then
      self.FrameCount = self.FrameCount + 1
    else
      if self.PlayTaskAudioTaskID == self.CurTrackTaskID then
        self:PlayAudioOnTaskStartNav(self.CurTrackTaskID)
      end
      self.PlayTaskAudioTaskID = nil
      self.FrameCount = 0
    end
  end
end

function s_CSM_TN_TaskNavSystem:TryTrackTaskFromReceiveTask()
  self.DesireNextTrackTaskID = nil
  local NextTraceTaskIDMap = {}
  if self.CurTrackTaskID and self:IsTaskFinished(self.CurTrackTaskID) then
    local TaskUIConfig = self:GetTaskUIConfig(self.CurTrackTaskID)
    if TaskUIConfig then
      for _, TaskID in ipairs(TaskUIConfig.NextTraceTaskIDList or {}) do
        NextTraceTaskIDMap[TaskID] = true
      end
    end
  end
  local ReadyTaskIDList = {}
  local CanTrackTaskList = {}
  for _, TaskID in ipairs(self.WaitingReceivedTaskList) do
    if self:IsTaskObjectStateReady(TaskID) then
      if nil ~= next(NextTraceTaskIDMap) and NextTraceTaskIDMap[TaskID] then
        CanTrackTaskList[#CanTrackTaskList + 1] = TaskID
      elseif self:CanAutoTrack(TaskID) then
        CanTrackTaskList[#CanTrackTaskList + 1] = TaskID
      end
      ReadyTaskIDList[#ReadyTaskIDList + 1] = TaskID
    else
      local Info = {bIsNew = true}
      self.WaitingTaskInfoLoadedFinishedMap[TaskID] = Info
    end
  end
  if 0 ~= _SP.SPUtil.CountTableNum(CanTrackTaskList) then
    self:SortTaskListByTrackPriority(CanTrackTaskList)
  end
  for _, TaskID in ipairs(ReadyTaskIDList) do
    self.OnTaskReceived:Broadcast(TaskID)
  end
  if #CanTrackTaskList > 0 then
    self:SetCurTrackTask(CanTrackTaskList[1])
  elseif not (self.CurTrackTaskID and self:IsTaskFinished(self.CurTrackTaskID)) or nil ~= next(NextTraceTaskIDMap) then
  else
    self:SetCurTrackTask(nil)
  end
  self.WaitingReceivedTaskList = {}
end

function s_CSM_TN_TaskNavSystem:TryTrackNextTask(BanTaskID)
  if not self.TaskModule then
    self:ClearWaitingListHandle_InitTrackTask()
    return
  end
  self.DesireNextTrackTaskID = nil
  local CurUnFinishedTaskIDList = self:GetCurMapUnFinishedTaskIDList()
  if nil ~= next(CurUnFinishedTaskIDList) then
    self:SortTaskListByTrackPriority(CurUnFinishedTaskIDList)
    for _, TaskID in ipairs(CurUnFinishedTaskIDList) do
      if self:IsTaskObjectStateReady(TaskID) and TaskID ~= BanTaskID then
        _SP.Logger.Log("s_CSM_TN_TaskNavSystem:TryTrackNextTask - FindCanTrackTaskID", TaskID)
        self:SetCurTrackTask(TaskID)
        return
      end
    end
  end
  self:ClearWaitingListHandle_InitTrackTask()
  self:SetCurTrackTask(nil)
end

function s_CSM_TN_TaskNavSystem:SortTaskListByTrackPriority(InTaskList)
  table.sort(InTaskList, function(ID_A, ID_B)
    if self.DesireNextTrackTaskID then
      if ID_A == self.DesireNextTrackTaskID then
        return true
      elseif ID_B == self.DesireNextTrackTaskID then
        return false
      end
    end
    local TaskUIConfig_A = self:GetTaskUIConfig(ID_A)
    local TaskUIConfig_B = self:GetTaskUIConfig(ID_B)
    local TaskType_A = TaskUIConfig_A.task_type
    local TaskType_B = TaskUIConfig_B.task_type
    if TaskType_A == TaskType_B then
      if TaskType_A ~= _SP.DataManager.DataEnumTypeConfig.GameTaskType.MainTask then
        local a_CanAutoTrack = self:CanAutoTrack(ID_A)
        local b_CanAutoTrack = self:CanAutoTrack(ID_B)
        if a_CanAutoTrack ~= b_CanAutoTrack then
          if a_CanAutoTrack then
            return true
          else
            return false
          end
        end
      end
      return ID_A < ID_B
    else
      local TrackPriority_A = self.SubModuleConfig.TaskTypeTrackPriority[TaskType_A]
      local TrackPriority_B = self.SubModuleConfig.TaskTypeTrackPriority[TaskType_B]
      if not TrackPriority_A or not TrackPriority_B then
        return nil ~= TrackPriority_A
      end
      return TrackPriority_A < TrackPriority_B
    end
  end)
end

function s_CSM_TN_TaskNavSystem:SetCurTrackTask(TaskID, bLockSend, bActiveTrack)
  if TaskID and self:IsTaskFinished(TaskID) then
    _SP.Logger.Log("s_CSM_TN_TaskNavSystem:SetCurTrackTask - TaskIsFinished Can not Track", TaskID)
    return
  end
  if not self:CanSwitchTrackTask() and not self:IsTaskFinished(self.CurTrackTaskID) then
    _SP.Logger.Log("s_CSM_TN_TaskNavSystem:SetCurTrackTask - Can not SwitchTrackTask CurTrackTaskID is", self.CurTrackTaskID)
    if bActiveTrack then
      local PopupModule = self:GetOtherSubModule("Popup")
      if PopupModule then
        PopupModule:ShowToastWidgetByID(1500101056)
      end
    end
    return
  end
  if self.CurTrackTaskID ~= TaskID or self.bWaitingForNetwork then
    self.ClientTrackTaskID = TaskID
    if TaskID then
      self.PendingTrackSourceMap[TaskID] = true == bActiveTrack
    elseif self.CurTrackTaskID and not TaskID then
      self.PendingTrackSourceMap[self.CurTrackTaskID] = true == bActiveTrack
    end
    if self.NetworkSystem then
      self.bWaitingForNetwork = true
      bLockSend = bLockSend or false
      if TaskID then
        self.NetworkSystem:Req_SetCurTrackTask(_SP.DataManager.DataEnumTypeConfig.EGameTaskType.QuestMain, TaskID, nil, bLockSend)
      elseif self.CurTrackTaskID then
        self.NetworkSystem:Req_CancelTrackTask(_SP.DataManager.DataEnumTypeConfig.EGameTaskType.QuestMain, self.CurTrackTaskID, nil, bLockSend)
      end
    else
      self:RealSetCurTrackTask(TaskID)
    end
  elseif self.CurTrackTaskID == TaskID and self.CurTrackTaskID then
    self:PlayPointsAnimation()
  end
  return true
end

function s_CSM_TN_TaskNavSystem:TrySetCurTrackTask(TaskID)
  if not self:TryPopupTrackTask(TaskID) then
    self:SetCurTrackTask(TaskID, nil, true)
  end
end

function s_CSM_TN_TaskNavSystem:TryPopupTrackTask(TaskID)
  if TaskID == self.CurTrackTaskID then
    return false
  end
  local bDynamicTask = self:IsTaskTrackToLoad(TaskID)
  local ContentText
  if TaskID and bDynamicTask then
    local TODInfo = self:GetTaskTODInfo(TaskID)
    if self.GameBigWorldTimeModule and TODInfo and not self.GameBigWorldTimeModule:IsCurrentTodMatched(TODInfo.StartTime_TotalMinute, TODInfo.EndTime_TotalMinute) then
      ContentText = _SP.MultiLanguageManager:TryGetLocalizedText(1511002115, nil, TODInfo.StartTime, TODInfo.EndTime)
    end
  end
  if ContentText then
    local PopupModule = self:GetOtherSubModule("Popup")
    if PopupModule then
      local args = {
        title = _SP.MultiLanguageManager:GetLanguageTransData(1970000018),
        content = ContentText,
        luaObject = self,
        confirmCallBack = self.OnConfirmSetCurTrackTask,
        cancelCallBack = self.OnCancelSetCurTrackTask,
        dates = {TaskID = TaskID}
      }
      PopupModule:OnOpenDialog(args)
      return true
    end
  end
  return false
end

function s_CSM_TN_TaskNavSystem:OnConfirmSetCurTrackTask(TaskInfo)
  self:SetCurTrackTask(TaskInfo.TaskID, true, true)
end

function s_CSM_TN_TaskNavSystem:OnCancelSetCurTrackTask()
end

function s_CSM_TN_TaskNavSystem:ClearWaitingListHandle_InitTrackTask()
  if self.WaitingListHandle_InitTrackTask then
    self.WaitingListHandle_InitTrackTask:OnWaitingOver()
    self.WaitingListHandle_InitTrackTask = nil
    self.Timer_CheckInitData:Reset()
    _SP.Logger.Log("s_CSM_TN_TaskNavSystem:ClearWaitingListHandle_InitTrackTask")
  end
end

function s_CSM_TN_TaskNavSystem:BuildDynamicLoadTaskPairList(TaskID)
  return {
    {
      TaskType = _SP.DataManager.DataEnumTypeConfig.EGameTaskType.QuestMain,
      TaskID = TaskID
    }
  }
end

function s_CSM_TN_TaskNavSystem:IsTODTask(TaskID)
  return self:GetTaskTODInfo(TaskID) ~= nil
end

function s_CSM_TN_TaskNavSystem:RequestLoadTaskBySource(TaskPairList, bActiveTrack)
  local TaskID = TaskPairList and TaskPairList[1] and TaskPairList[1].TaskID
  local bTODTask = self:IsTODTask(TaskID)
  local bUseDirect = not bActiveTrack or self.bMainUIActive and not bTODTask
  if bUseDirect then
    if not self.TaskLoadSystem_Direct then
      _SP.Logger.LogError("s_CSM_TN_TaskNavSystem:RequestLoadTaskBySource TaskLoadDirect system is nil, skip load, TaskID: %s, ActiveTrack: %s", tostring(TaskID), tostring(bActiveTrack))
      return false
    end
    _SP.Logger.LogWithGFrameNumber("s_CSM_TN_TaskNavSystem:RequestLoadTaskBySource - load dynamic task directly, API: TaskLoadDirect:RequestLoadTaskDirect, activeTrack: %s, hudOpened: %s, todTask: %s, TaskID: %s", tostring(bActiveTrack), tostring(self.bMainUIActive), tostring(bTODTask), tostring(TaskID))
    self.TaskLoadSystem_Direct:RequestLoadTaskDirect(TaskPairList)
    return true
  end
  if not self.TaskLoadSystem then
    _SP.Logger.LogError("s_CSM_TN_TaskNavSystem:RequestLoadTaskBySource TaskLoad system is nil, skip active load, TaskID: %s", tostring(TaskID))
    return false
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_TN_TaskNavSystem:RequestLoadTaskBySource - queue dynamic task load, API: TaskLoad:RequestLoadTask, Exclusivity: Default(Strong), todTask: true, TaskID: %s", tostring(TaskID))
  self.TaskLoadSystem:RequestLoadTask(TaskPairList)
  return true
end

function s_CSM_TN_TaskNavSystem:RequestUnLoadTaskBySource(TaskPairList, bActiveTrack)
  local TaskID = TaskPairList and TaskPairList[1] and TaskPairList[1].TaskID
  local bUseDirect = not bActiveTrack or self.bMainUIActive
  if bUseDirect then
    if not self.TaskLoadSystem_Direct then
      _SP.Logger.LogError("s_CSM_TN_TaskNavSystem:RequestUnLoadTaskBySource TaskLoadDirect system is nil, skip unload, TaskID: %s, ActiveTrack: %s", tostring(TaskID), tostring(bActiveTrack))
      return
    end
    _SP.Logger.LogWithGFrameNumber("s_CSM_TN_TaskNavSystem:RequestUnLoadTaskBySource - unload dynamic task directly, API: TaskLoadDirect:RequestUnLoadTaskDirect, activeTrack: %s, hudOpened: %s, TaskID: %s", tostring(bActiveTrack), tostring(self.bMainUIActive), tostring(TaskID))
    self.TaskLoadSystem_Direct:RequestUnLoadTaskDirect(TaskPairList)
    return
  end
  if not self.TaskLoadSystem then
    _SP.Logger.LogError("s_CSM_TN_TaskNavSystem:RequestUnLoadTaskBySource TaskLoad system is nil, skip active unload, TaskID: %s", tostring(TaskID))
    return
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_TN_TaskNavSystem:RequestUnLoadTaskBySource - queue dynamic task unload, API: TaskLoad:RequestUnLoadTask, Exclusivity: None, activeTrack: true, hudOpened: false, TaskID: %s", tostring(TaskID))
  self.TaskLoadSystem:RequestUnLoadTask(TaskPairList, _SP.SystemFunctionController.Config.GameplayExclusivity.None)
end

function s_CSM_TN_TaskNavSystem:RealSetCurTrackTask(TaskID)
  local bActiveTrack = false
  if TaskID then
    bActiveTrack = self.PendingTrackSourceMap[TaskID] == true
    self.PendingTrackSourceMap[TaskID] = nil
  elseif self.CurTrackTaskID then
    bActiveTrack = true == self.PendingTrackSourceMap[self.CurTrackTaskID]
    self.PendingTrackSourceMap[self.CurTrackTaskID] = nil
  end
  local PrevTrackTaskID = self.CurTrackTaskID
  if self.CurTrackTaskID and self.CurTrackTaskID ~= TaskID then
    self:PlayAudioOnTaskEndNav(self.CurTrackTaskID, self.SubModuleConfig.AudioEndReason.SwitchTrackTask)
    if self:IsTaskTrackToLoad(self.CurTrackTaskID) and not self:IsTaskFinished(self.CurTrackTaskID) then
      self:RequestUnLoadTaskBySource(self:BuildDynamicLoadTaskPairList(self.CurTrackTaskID), bActiveTrack)
    end
  end
  self.CurTrackTaskID = TaskID
  if self:IsTaskTrackToLoad(self.CurTrackTaskID) then
    local TaskPairInfoList = self:BuildDynamicLoadTaskPairList(TaskID)
    self:RequestLoadTaskBySource(TaskPairInfoList, bActiveTrack)
  end
  if self.bCanUpdateNavPoint then
    self:UpdateNavPoint()
    self.OnTrackTaskChange:Broadcast(TaskID, PrevTrackTaskID)
    if TaskID then
      self.OnTaskStateChange:Broadcast(TaskID, self.TaskState.Start)
      self:DebugTask_TaskLog(TaskID, "\229\189\147\229\137\141\230\173\163\229\156\168\232\191\189\232\184\170\228\187\187\229\138\161")
      self:PlayAudioOnTaskStartNav(TaskID)
    end
    if nil ~= self.RedDotUIModule and self.CurTrackTaskID then
      local MarkReadTaskIDList = {
        self.CurTrackTaskID
      }
      local TaskUIConfig = self:GetTaskUIConfig(self.CurTrackTaskID)
      if TaskUIConfig and TaskUIConfig.LoadTaskList and #TaskUIConfig.LoadTaskList > 0 then
        for _, LoadTaskID in ipairs(TaskUIConfig.LoadTaskList) do
          table.insert(MarkReadTaskIDList, LoadTaskID)
        end
      end
      self.RedDotUIModule:DisableRedDot(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.TaskPanel_Item, self.CurTrackTaskID)
      self.RedDotUIModule:MarkDynamicRedDotRead(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.TaskPanel_Item, MarkReadTaskIDList)
    end
  else
    _SP.Logger.Log("s_CSM_TN_TaskNavSystem:RealSetCurTrackTask bCanUpdateNavPoint is false,Cur Stage Don't Support NavPoint")
  end
  if TaskID then
    self:DebugTask_TaskLog(TaskID, "\229\189\147\229\137\141\230\173\163\229\156\168\232\191\189\232\184\170\228\187\187\229\138\161")
  end
  _SP.Logger.Log("s_CSM_TN_TaskNavSystem:SetCurTrackTask TaskID %s", tostring(TaskID))
end

function s_CSM_TN_TaskNavSystem:OnRsp_SetCurTrackTask(TaskID, MapID)
  self.bWaitingForNetwork = false
  self:RealSetCurTrackTask(TaskID)
end

function s_CSM_TN_TaskNavSystem:OnRsp_CancelTrackTask(TaskID, MapID)
  self.bWaitingForNetwork = false
  if self.ClientTrackTaskID == nil and TaskID == self.CurTrackTaskID then
    self:RealSetCurTrackTask(nil)
  end
end

function s_CSM_TN_TaskNavSystem:InitMapSaveTaskIDMap(MapSaveTaskIDMap)
  self.MapSaveTaskIDMap = MapSaveTaskIDMap
end

function s_CSM_TN_TaskNavSystem:InitTrackTask(waitingList)
  self.PendingTrackSourceMap = {}
  local bTrackFromTaskList = true
  if _SP.NetWork:IsNetMode() and next(self.InitUnFinishedTaskIDList) ~= nil then
    self.WaitingListHandle_InitTrackTask = waitingList:RegisterWaitingList("s_CSM_TN_TaskNavSystem:InitTrackTask")
    self.Timer_CheckInitData:Start(false, self.MaxTime_CheckInitData)
  end
  local TaskID
  if self.WorldRegionModule then
    local WorldID = self.WorldRegionModule:GetCurrentWorldID() or 0
    TaskID = self.MapSaveTaskIDMap[WorldID]
    _SP.Logger.Log("s_CSM_TN_TaskNavSystem:InitTrackTask SaveTaskID is,WorldID is", tostring(TaskID), WorldID)
  end
  if TaskID then
    local DesireTrackTaskID = TaskID
    if self:IsTaskFinished(TaskID) then
      local NextTrackTaskID = self:GetNextTrackTaskID(TaskID)
      DesireTrackTaskID = NextTrackTaskID
      _SP.Logger.Log("s_CSM_TN_TaskNavSystem:InitTrackTask NextTrackTaskID is", tostring(NextTrackTaskID))
    end
    if DesireTrackTaskID then
      self:SetCurTrackTask(DesireTrackTaskID)
      bTrackFromTaskList = false
      _SP.Logger.Log("s_CSM_TN_TaskNavSystem:InitTrackTask DesireTrackTaskID is", tostring(DesireTrackTaskID))
    end
    self.DesireNextTrackTaskID = DesireTrackTaskID
  end
  if bTrackFromTaskList then
    self:TryTrackNextTask()
    for _, TaskID in pairs(self.InitUnFinishedTaskIDList) do
      if not self:IsTaskObjectStateReady(TaskID) and self:IsTaskShow(TaskID) then
        self.WaitingTaskInfoLoadedFinishedMap[TaskID] = {bIsNew = false}
      end
    end
  end
end

function s_CSM_TN_TaskNavSystem:GetNextTrackTaskID(InTaskID)
  if not InTaskID then
    return nil
  end
  local TaskUIConfig = self:GetTaskUIConfig(InTaskID)
  if not (TaskUIConfig and TaskUIConfig.NextTraceTaskIDList) or 0 == #TaskUIConfig.NextTraceTaskIDList then
    return nil
  end
  for _, TaskID in pairs(TaskUIConfig.NextTraceTaskIDList) do
    if self:IsTaskShow(TaskID) and not self:IsTaskFinished(TaskID) then
      return TaskID
    end
  end
  return nil
end

function s_CSM_TN_TaskNavSystem:OnUnloadTaskStart(TaskType, TaskID, bNewTask)
  _SP.Logger.Log("s_CSM_TN_TaskNavSystem:OnUnloadTaskStart TaskID", tostring(TaskID))
  self:OnTaskStart_Base(TaskType, TaskID, bNewTask)
end

function s_CSM_TN_TaskNavSystem:OnTaskStart(TaskID, bNewTask)
  _SP.Logger.Log("s_CSM_TN_TaskNavSystem:OnTaskStart TaskID", tostring(TaskID))
  if bNewTask then
    self.WaitingReceivedTaskList[#self.WaitingReceivedTaskList + 1] = TaskID
    if not self.Timer_DelayReceivedTask:IsStart() then
      self.Timer_DelayReceivedTask:Start(false, self.TimeOfDelayReceivedTask)
    end
  elseif TaskID == self.CurTrackTaskID then
    _SP.Logger.Log("s_CSM_TN_TaskNavSystem:OnTaskStart RollbackTaskID is", tostring(TaskID))
    self:UpdateNavPoint()
  end
end

function s_CSM_TN_TaskNavSystem:OnTaskObjectStateChange(TaskType, TaskID)
  if TaskType ~= _SP.DataManager.DataEnumTypeConfig.EGameTaskType.QuestMain then
    return
  end
  local WaitingTaskInfo = self.WaitingTaskInfoLoadedFinishedMap[TaskID]
  if not WaitingTaskInfo then
    return
  end
  if not self:IsTaskShow(TaskID) then
    return
  end
  local TaskState = self:GetTaskState(TaskID)
  if TaskState ~= self.TaskModule.SubModuleConfig.TaskState.Ready then
    return
  end
  if WaitingTaskInfo.bIsNew then
    if not self:IsTaskShouldDisplay(TaskID) then
      return
    else
      self.OnTaskReceived:Broadcast(TaskID)
    end
  end
  if self:CheckShouldReplaceCurTrackTask(TaskID, WaitingTaskInfo.bPrevTrackTaskID) then
    _SP.Logger.Log("s_CSM_TN_TaskNavSystem:OnTaskObjectStateChange CheckShouldReplaceCurTrackTask is true ReplaceTask is,CurTrackTaskID is", tostring(TaskID), tostring(self.CurTrackTaskID))
    self:SetCurTrackTask(TaskID)
  end
  self.WaitingTaskInfoLoadedFinishedMap[TaskID] = nil
end

function s_CSM_TN_TaskNavSystem:CheckShouldReplaceCurTrackTask(TaskID, bPrevTrackTaskID)
  if not TaskID then
    return false
  end
  if not self.CurTrackTaskID then
    if self.DesireNextTrackTaskID == TaskID or bPrevTrackTaskID then
      return true
    else
      return self:CanAutoTrack(TaskID)
    end
  end
  if not self.TaskIDToTaskBatchIDMap[self.CurTrackTaskID] or not self.TaskIDToTaskBatchIDMap[TaskID] then
    return self:CanAutoTrack(TaskID)
  end
  if self.TaskIDToTaskBatchIDMap[self.CurTrackTaskID] < self.TaskIDToTaskBatchIDMap[TaskID] then
    return self:CanAutoTrack(TaskID) or self.DesireNextTrackTaskID == TaskID
  elseif self.TaskIDToTaskBatchIDMap[self.CurTrackTaskID] == self.TaskIDToTaskBatchIDMap[TaskID] then
    if bPrevTrackTaskID then
      return true
    end
    if self.DesireNextTrackTaskID then
      if self.DesireNextTrackTaskID == TaskID then
        return true
      elseif self.DesireNextTrackTaskID == self.CurTrackTaskID then
        return false
      end
    end
    if not self:CanAutoTrack(TaskID) then
      return false
    end
    local TaskList = {
      self.CurTrackTaskID,
      TaskID
    }
    self:SortTaskListByTrackPriority(TaskList)
    return TaskList[1] == TaskID
  elseif self.TaskIDToTaskBatchIDMap[self.CurTrackTaskID] > self.TaskIDToTaskBatchIDMap[TaskID] then
    return false
  end
  return false
end

function s_CSM_TN_TaskNavSystem:OnDelayReceivedTask()
  local TaskBatchID = self.BaseTaskBatchID
  self.BaseTaskBatchID = self.BaseTaskBatchID + 1
  for _, TaskID in pairs(self.WaitingReceivedTaskList) do
    self.TaskIDToTaskBatchIDMap[TaskID] = TaskBatchID
  end
  if #self.WaitingReceivedTaskList > 0 then
    self:TryTrackTaskFromReceiveTask()
  end
end

function s_CSM_TN_TaskNavSystem:OnTaskSuccess(TaskID)
  _SP.Logger.Log("s_CSM_TN_TaskNavSystem:OnTaskSuccess TaskID", tostring(TaskID))
  if not self:IsTaskShow(TaskID) then
    return
  end
  self.OnTaskStateChange:Broadcast(TaskID, self.TaskState.Success)
  if TaskID == self.CurTrackTaskID then
    local TaskUIConfig = self:GetTaskUIConfig(TaskID)
    if 0 ~= #self.WaitingReceivedTaskList or TaskUIConfig and TaskUIConfig.NextTraceTaskIDList and #TaskUIConfig.NextTraceTaskIDList > 0 then
    else
      self:SetCurTrackTask(nil)
    end
  end
  self:DebugTask_TaskLog(TaskID, "\228\187\187\229\138\161\230\136\144\229\138\159")
end

function s_CSM_TN_TaskNavSystem:OnTaskFailed(TaskID)
  _SP.Logger.Log("s_CSM_TN_TaskNavSystem:OnTaskFailed TaskID", tostring(TaskID))
  if not self:IsTaskShow(TaskID) then
    return
  end
  local TaskUIConfig = self:GetTaskUIConfig(TaskID)
  if TaskUIConfig and TaskUIConfig.bRollbackAsFailed then
    self:DebugTask_TaskLog(TaskID, "\228\187\187\229\138\161\229\164\177\232\180\165")
  else
    self:DebugTask_TaskLog(TaskID, "\228\187\187\229\138\161\229\155\158\230\187\154")
  end
  self.OnTaskStateChange:Broadcast(TaskID, self.TaskState.Failed)
end

function s_CSM_TN_TaskNavSystem:OnTaskPreDestroy(TaskID)
  if not self:IsTaskShow(TaskID) then
    return
  end
  if TaskID == self.CurTrackTaskID then
    self:RemoveCurNavPoint(true)
  else
    local StepID = self:GetTaskCurStepID(TaskID)
    self:RemoveStepFromMap(StepID, true)
  end
  self.TaskIDToTaskBatchIDMap[TaskID] = nil
  self.WaitingTaskInfoLoadedFinishedMap[TaskID] = nil
end

function s_CSM_TN_TaskNavSystem:OnTaskDestroy(TaskID, DestroyReason)
  if self.TaskModule and self.TaskModule.SubModuleConfig.DestroyTaskReason and DestroyReason == self.TaskModule.SubModuleConfig.DestroyTaskReason.Finished then
    self.TaskNavUISystem:ClearTaskIDFromTaskStartAnimSave(TaskID)
    if TaskID == self.CurTrackTaskID and 0 == #self.WaitingReceivedTaskList then
      self:SetCurTrackTask(nil)
    end
  end
  _SP.Logger.LogFormat("s_CSM_TN_TaskNavSystem:OnTaskDestroy TaskID is %s,DestroyReason is %s", tostring(TaskID), tostring(DestroyReason))
end

function s_CSM_TN_TaskNavSystem:OnStepStart(StepID, ParentTaskID)
  if not self:IsTaskShow(ParentTaskID) then
    return
  end
  if ParentTaskID == self.CurTrackTaskID then
    self:UpdateNavPoint()
    self:PlayAudioOnStepStartNav(StepID)
  elseif self:IsStepCanShowOnMap(StepID) then
    self:AddStepToMap(StepID)
  end
  self:DebugTask_StepLog(ParentTaskID, StepID, "\229\188\128\229\167\139")
  for _, TaskID in pairs(self.WaitingReceivedTaskList) do
    if TaskID == ParentTaskID then
      _SP.Logger.Log("s_CSM_TN_TaskNavSystem:OnStepStart not broadcast StepID", StepID)
      return
    end
  end
  local WaitingTaskInfo = self.WaitingTaskInfoLoadedFinishedMap[ParentTaskID]
  if WaitingTaskInfo and WaitingTaskInfo.bIsNew then
    if self:IsStepShouldDisplay(StepID) then
      self.OnTaskReceived:Broadcast(ParentTaskID)
      if self:CheckShouldReplaceCurTrackTask(ParentTaskID, WaitingTaskInfo.bPrevTrackTaskID) then
        _SP.Logger.Log("s_CSM_TN_TaskNavSystem:OnStepStart CheckShouldReplaceCurTrackTask is true ReplaceTaskID is,CurTrackTaskID is", ParentTaskID, self.CurTrackTaskID)
        self:SetCurTrackTask(ParentTaskID)
      end
      self.WaitingTaskInfoLoadedFinishedMap[ParentTaskID] = nil
    else
      return
    end
  end
  self.OnStepStateChange:Broadcast(ParentTaskID, StepID, self.StepState.Start)
end

function s_CSM_TN_TaskNavSystem:OnStepFinished(StepID, ParentTaskID)
  if not self:IsTaskShow(ParentTaskID) then
    return
  end
  if ParentTaskID ~= self.CurTrackTaskID and self:IsStepCanShowOnMap(StepID) then
    self:RemoveStepFromMap(StepID)
  end
  if ParentTaskID == self.CurTrackTaskID then
    self:PlayAudioOnStepEndNav(StepID, self.SubModuleConfig.AudioEndReason.StepFinished)
  end
  self.OnStepStateChange:Broadcast(ParentTaskID, StepID, self.StepState.Finished)
  self:CheckShouldAutoTrackTaskInDungeon(ParentTaskID, StepID)
  self:DebugTask_StepLog(ParentTaskID, StepID, "\231\187\147\230\157\159")
end

function s_CSM_TN_TaskNavSystem:IsTaskNeedShowOnMapByTaskMapRule(TaskID)
  local TaskUICfg = self:GetTaskUIConfig(TaskID)
  if not TaskUICfg or not TaskUICfg.TaskMapRule then
    return false
  end
  local TaskMapRule = TaskUICfg.TaskMapRule
  if TaskMapRule == _SP.DataManager.DataEnumTypeConfig.TaskMapRule.AlwaysShow then
    return true
  end
  return false
end

function s_CSM_TN_TaskNavSystem:OnStepFailed(StepID, ParentTaskID)
  if self:IsStepCanShowOnMap(StepID) then
    self:RemoveStepFromMap(StepID, true)
  end
  if ParentTaskID == self.CurTrackTaskID then
    self:PlayAudioOnStepEndNav(StepID, self.SubModuleConfig.AudioEndReason.StepFailed)
  end
  self.OnStepStateChange:Broadcast(ParentTaskID, StepID, self.StepState.Failed)
  self:DebugTask_StepLog(ParentTaskID, StepID, "\229\164\177\232\180\165")
end

function s_CSM_TN_TaskNavSystem:OnActionStart(ActionID, StepID, TaskID)
  self.OnActionStateChange:Broadcast(TaskID, ActionID, self.ActionState.Start)
  self:DebugTask_ActionLog(TaskID, ActionID, "\229\188\128\229\167\139")
end

function s_CSM_TN_TaskNavSystem:OnActionFinished(ActionID, StepID, TaskID)
  if TaskID == self.CurTrackTaskID then
    self:RemoveNavPointByActionID(ActionID)
  else
    self:RemoveActionFromMap(ActionID)
  end
  self.OnActionStateChange:Broadcast(TaskID, ActionID, self.ActionState.Finished)
  self:DebugTask_ActionLog(TaskID, ActionID, "\229\174\140\230\136\144")
end

function s_CSM_TN_TaskNavSystem:CanAutoTrack(TaskID)
  local TaskUIConfig = self:GetTaskUIConfig(TaskID)
  if TaskUIConfig and (1 == TaskUIConfig.auto_trace or TaskUIConfig.task_type == _SP.DataManager.DataEnumTypeConfig.GameTaskType.MainTask) then
    return true
  end
  return false
end

function s_CSM_TN_TaskNavSystem:InitTaskShowOnMap()
  for _, TaskID in ipairs(self.InitUnFinishedTaskIDList) do
    if self:IsTaskShouldShowOnMap(TaskID) then
      self:AddTaskToMap(TaskID)
    end
  end
end

function s_CSM_TN_TaskNavSystem:IsStepCanShowOnMap(StepID)
  local TaskID = self:GetTaskIDByStepID(StepID)
  if TaskID then
    local TaskUIConfig = self:GetTaskUIConfig(TaskID)
    if TaskUIConfig and TaskUIConfig.task_type == _SP.DataManager.DataEnumTypeConfig.GameTaskType.MainTask then
      return true
    end
    if self:IsTaskNeedShowOnMapByTaskMapRule(TaskID) then
      return true
    end
  end
  return false
end

function s_CSM_TN_TaskNavSystem:IsTaskIsMainTask(TaskID)
  if not TaskID then
    return false
  end
  local TaskUIConfig = self:GetTaskUIConfig(TaskID)
  if TaskUIConfig and TaskUIConfig.task_type == _SP.DataManager.DataEnumTypeConfig.GameTaskType.MainTask then
    return true
  end
  return false
end

function s_CSM_TN_TaskNavSystem:GM_FinishCurrentTask()
end

function s_CSM_TN_TaskNavSystem:GM_FinishCurrentStep()
end

function s_CSM_TN_TaskNavSystem:OpenTaskDebug(InValue)
  self.DebugTask = InValue
end

function s_CSM_TN_TaskNavSystem:DebugTask_TaskLog(taskID, resultStr)
  if not self.DebugTask then
    return
  end
  local taskUICfg = self:GetTaskUIConfig(taskID)
  local showAct = self:GetDisplayActionIDListByTaskID(taskID)
  local actUICfg = self:GetActionDesireUIConfig(showAct[1])
  if taskUICfg and actUICfg then
    local taskName = _SP.LocalizeUtil.GetLocalizeText(taskUICfg.task_name)
    local actDesc = _SP.MultiLanguageManager:GetLanguageTransData(tonumber(actUICfg.action_description))
    local taskTypeName = "\228\184\187\231\186\191"
    if actUICfg.task_type == _SP.DataManager.DataEnumTypeConfig.GameTaskType.SideTask then
      taskTypeName = "\230\148\175\231\186\191"
    end
    _SP.Logger.Log("TaskNavSystem-QA: [Task = " .. taskID .. "] " .. taskTypeName .. ":" .. taskName .. " - " .. actDesc .. " " .. resultStr)
  end
end

function s_CSM_TN_TaskNavSystem:DebugTask_StepLog(taskID, stepID, resultStr)
  if taskID == self.CurTrackTaskID and self.DebugTask then
    _SP.Logger.Log("TaskNavSystem-QA:  [StepID = " .. stepID .. "] " .. resultStr)
  end
end

function s_CSM_TN_TaskNavSystem:DebugTask_ActionLog(taskID, actionID, resultStr)
  if not self.DebugTask then
    return
  end
  local actUICfg = self:GetActionDesireUIConfig(actionID)
  if taskID == self.CurTrackTaskID and actUICfg then
    local actionDesc = _SP.LocalizeUtil.GetLocalizeText(actUICfg.action_description) or actionID
    local actionObj = self:GetActionLuaObject(actionID)
    _SP.Logger.Log("TaskNavSystem-QA:   [ActionID = " .. actionID .. "] " .. actionDesc .. " -" .. resultStr)
    if actionObj then
      local isScenario = 29 == actionObj.ActionTypeID or 11 == actionObj.ActionTypeID or actionObj.ActionTypeID == 1009 or actionObj.ActionTypeID == 1008
      if isScenario then
        _SP.Logger.Log("TaskNavSystem-QA:   [ActionID = " .. actionID .. "] Scenario=" .. actionObj.ActionConfig.client_param1)
      end
    end
  end
end

function s_CSM_TN_TaskNavSystem:InitValidAreaInstanceIDMap()
  self.ValidAreaInstanceIDMap = {}
  local C_TaskActionsUITable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_TaskActionsUITable)
  if not C_TaskActionsUITable then
    return
  end
  for ActionID, Config in pairs(C_TaskActionsUITable) do
    if Config.ValidAreaInstanceID and Config.OutAreaUseID then
      local ValidAreaInstanceID = Config.ValidAreaInstanceID
      if not self.ValidAreaInstanceIDMap[ValidAreaInstanceID] then
        self.ValidAreaInstanceIDMap[ValidAreaInstanceID] = {}
      end
      local Info = {
        SourceActionID = ActionID,
        ReplaceActionID = Config.OutAreaUseID
      }
      self.ValidAreaInstanceIDMap[ValidAreaInstanceID][#self.ValidAreaInstanceIDMap[ValidAreaInstanceID] + 1] = Info
    end
  end
end

function s_CSM_TN_TaskNavSystem:CheckIsValidAreaActive(ValidAreaInstanceID)
  local AreaControlModule = self:GetOtherSubModule("AreaControl")
  if AreaControlModule then
    return AreaControlModule:CheckIsCharacterInRegion(ValidAreaInstanceID)
  end
  return false
end

function s_CSM_TN_TaskNavSystem:GetActionValidAreaInstanceID(ActionID)
  if not ActionID then
    return nil
  end
  local ActionUIConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TaskActionsUITable, ActionID)
  if ActionUIConfig and ActionUIConfig.ValidAreaInstanceID and ActionUIConfig.OutAreaUseID then
    return ActionUIConfig.ValidAreaInstanceID
  end
  return nil
end

function s_CSM_TN_TaskNavSystem:GetActionDesireUIConfig(ActionID)
  if not ActionID then
    return
  end
  local ValidAreaInstanceID = self:GetActionValidAreaInstanceID(ActionID)
  if ValidAreaInstanceID and self.ValidAreaInstanceIDMap[ValidAreaInstanceID] then
    if self:CheckIsValidAreaActive(ValidAreaInstanceID) then
      return self:GetActionUIConfig(ActionID)
    else
      local InfoList = self.ValidAreaInstanceIDMap[ValidAreaInstanceID]
      if InfoList then
        for _, Info in pairs(InfoList) do
          if Info.SourceActionID == ActionID then
            return self:GetActionUIConfig(Info.ReplaceActionID)
          end
        end
      end
    end
  end
  return self:GetActionUIConfig(ActionID)
end

function s_CSM_TN_TaskNavSystem:OnEnterValidAreaStateChanged(ValidAreaInstanceID, bInArea)
  local InfoList = self.ValidAreaInstanceIDMap[ValidAreaInstanceID]
  if not InfoList then
    return
  end
  local StepTargetSystem = self:GetSubModuleOtherSystem("TaskNavSystem_StepTarget")
  if StepTargetSystem then
    StepTargetSystem:OnValidAreaInstanceStateChanged(ValidAreaInstanceID, InfoList)
  end
  if not self.CurTrackTaskID then
    return
  end
  if self:IsTaskFinished(self.CurTrackTaskID) then
    return
  end
  local CurStepID = self:GetTaskCurStepID(self.CurTrackTaskID)
  local SourceActionID
  local ReplaceActionIDMap = {}
  for _, Info in pairs(InfoList) do
    local ActionID = Info.SourceActionID
    local ReplaceActionID = Info.ReplaceActionID
    local ActionConfig = self:GetActionConfig(ActionID)
    if ActionConfig and not self:IsActionFinished(ActionID) and ActionConfig.origin_step == CurStepID then
      SourceActionID = ActionID
      self:RemoveNavPointByActionID(SourceActionID)
      if not bInArea then
        if not ReplaceActionIDMap[ReplaceActionID] then
          ReplaceActionIDMap[ReplaceActionID] = true
          self:AddNavPointByActionID(SourceActionID)
        end
      else
        self:AddNavPointByActionID(SourceActionID)
      end
    end
  end
  if SourceActionID then
    self.MultiCastDelegate_OnEnterValidAreaStateChanged:Broadcast(self.CurTrackTaskID)
  end
end

function s_CSM_TN_TaskNavSystem:Register_MultiCastDelegate_OnEnterValidAreaStateChanged(LuaObject, Callback, ...)
  return self.MultiCastDelegate_OnEnterValidAreaStateChanged:Register(LuaObject, Callback, ...)
end

function s_CSM_TN_TaskNavSystem:UnRegister_MultiCastDelegate_OnEnterValidAreaStateChanged(Handle)
  self.MultiCastDelegate_OnEnterValidAreaStateChanged:UnRegister(Handle)
end

function s_CSM_TN_TaskNavSystem:OnSystemFunctionEnable(Params, SystemFunctionType)
  if SystemFunctionType ~= _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.TrackAreaValid then
    return
  end
  local EnableParams = Params.EnableParams
  if not EnableParams then
    return
  end
  local AreaCheckerParams = EnableParams[_SP.DataManager.DataEnumTypeConfig.SystemDisableSource.AreaChecker]
  if AreaCheckerParams and AreaCheckerParams.InstanceID then
    self:OnEnterValidAreaStateChanged(AreaCheckerParams.InstanceID, true)
  end
end

function s_CSM_TN_TaskNavSystem:OnSystemFunctionDisable(Params, SystemFunctionType)
  if SystemFunctionType ~= _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.TrackAreaValid then
    return
  end
  local DisableParams = Params and Params.DisableParams
  local AreaCheckerParams = DisableParams and DisableParams[_SP.DataManager.DataEnumTypeConfig.SystemDisableSource.AreaChecker]
  if AreaCheckerParams and AreaCheckerParams.InstanceID then
    self:OnEnterValidAreaStateChanged(AreaCheckerParams.InstanceID, false)
    return
  end
  if not self.CurTrackTaskID then
    return
  end
  local CurStepID = self:GetTaskCurStepID(self.CurTrackTaskID)
  local StepConfig = self:GetStepConfig(CurStepID)
  if StepConfig and StepConfig.actions then
    for _, ActionID in pairs(StepConfig.actions) do
      local ValidAreaInstanceID = self:GetActionValidAreaInstanceID(ActionID)
      if ValidAreaInstanceID and not self:CheckIsValidAreaActive(ValidAreaInstanceID) then
        self:OnEnterValidAreaStateChanged(ValidAreaInstanceID, false)
        break
      end
    end
  end
end

function s_CSM_TN_TaskNavSystem:ShouldDisplayTaskFailed(TaskID)
  if not TaskID then
    return false
  end
  local CurStepID = self:GetTaskCurStepID(TaskID)
  local StepUIConfig = self:GetStepUIConfig(CurStepID)
  if not StepUIConfig then
    return false
  end
  local TaskObject = self:GetTaskLuaObject(TaskID)
  if TaskObject and StepUIConfig.ResetTaskPuzzleID and TaskObject:IsNeedFailCountdown() then
    return true
  end
  return false
end

function s_CSM_TN_TaskNavSystem:GetTaskTODInfo(TaskID)
  if not TaskID or not self.TaskInfoSystem then
    return nil
  end
  local ConfigRow = self.TaskInfoSystem:GetCurStepPersistConfigBySystemType(_SP.DataManager.DataEnumTypeConfig.EGameTaskType.QuestMain, TaskID, _SP.DataManager.DataEnumTypeConfig.ETaskObjectSystemType.LockTOD)
  if not ConfigRow then
    return nil
  end
  local ObjectParam = ConfigRow.ObjectParam
  if not ObjectParam or type(ObjectParam) ~= "string" then
    return nil
  end
  local ObjectParamList = _SP.SPUtil.split(ObjectParam, "#")
  local StartTime = ObjectParamList[1] or ""
  local EndTime = ObjectParamList[2] or ""
  local StartTimeSplitList = _SP.SPUtil.split(StartTime, ":")
  local EndTimeSplitList = _SP.SPUtil.split(EndTime, ":")
  local StartTime_Hour = tonumber(StartTimeSplitList[1]) or 0
  local StarTime_Min = tonumber(StartTimeSplitList[2]) or 0
  local EndTime_Hour = tonumber(EndTimeSplitList[1]) or 0
  local EndTime_Min = tonumber(EndTimeSplitList[2]) or 0
  local StartTime_TotalMinute = StartTime_Hour * 60 + StarTime_Min
  local EndTime_TotalMinute = EndTime_Hour * 60 + EndTime_Min
  local TODInfo = {
    StartTime = StartTime,
    EndTime = EndTime,
    StartTime_TotalMinute = StartTime_TotalMinute,
    EndTime_TotalMinute = EndTime_TotalMinute,
    WeatherID = tonumber(ObjectParamList[3]) or 0
  }
  return TODInfo
end

function s_CSM_TN_TaskNavSystem:DoNothing()
end

function s_CSM_TN_TaskNavSystem:OnTimerEnd_CheckInitData()
  self:ClearWaitingListHandle_InitTrackTask()
  _SP.Logger.LogWarn("s_CSM_TN_TaskNavSystem:OnTimerEnd_CheckInitData")
end

function s_CSM_TN_TaskNavSystem:OnTaskStart_Base(TaskType, TaskID, bNewTask)
  if TaskType ~= self.TaskType then
    return
  end
  local bTaskShow = self:IsTaskShow(TaskID)
  if (not bTaskShow or self:IsTaskHasUnLockFeature(TaskID)) and self.RedDotUIModule ~= nil then
    self.RedDotUIModule:DisableRedDot(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.TaskPanel_Item, TaskID)
  end
  if not bTaskShow then
    return
  end
  self:OnTaskStart(TaskID, bNewTask)
end

function s_CSM_TN_TaskNavSystem:OnTaskSuccess_Base(TaskType, TaskID)
  if TaskType ~= self.TaskType or not self:IsTaskShow(TaskID) then
    return
  end
  self:OnTaskSuccess(TaskID)
end

function s_CSM_TN_TaskNavSystem:OnTaskFailed_Base(TaskType, TaskID)
  if TaskType ~= self.TaskType or not self:IsTaskShow(TaskID) then
    return
  end
  self:OnTaskFailed(TaskID)
end

function s_CSM_TN_TaskNavSystem:OnTaskPreDestroy_Base(TaskType, TaskID)
  if TaskType ~= self.TaskType or not self:IsTaskShow(TaskID) then
    return
  end
  self:OnTaskPreDestroy(TaskID)
end

function s_CSM_TN_TaskNavSystem:OnTaskDestroy_Base(TaskType, TaskID, DestroyReason)
  if TaskType ~= self.TaskType or not self:IsTaskShow(TaskID) then
    return
  end
  self:OnTaskDestroy(TaskID, DestroyReason)
end

function s_CSM_TN_TaskNavSystem:OnStepStart_Base(TaskType, StepID, TaskID)
  if TaskType ~= self.TaskType or not self:IsTaskShow(TaskID) then
    return
  end
  self:OnStepStart(StepID, TaskID)
end

function s_CSM_TN_TaskNavSystem:OnStepFinished_Base(TaskType, StepID, TaskID)
  if TaskType ~= self.TaskType or not self:IsTaskShow(TaskID) then
    return
  end
  self:OnStepFinished(StepID, TaskID)
end

function s_CSM_TN_TaskNavSystem:OnStepFailed_Base(TaskType, StepID, TaskID)
  if TaskType ~= self.TaskType or not self:IsTaskShow(TaskID) then
    return
  end
  self:OnStepFailed(StepID, TaskID)
end

function s_CSM_TN_TaskNavSystem:OnActionStart_Base(TaskType, ActionID, StepID, TaskID)
  if TaskType ~= self.TaskType or not self:IsTaskShow(TaskID) then
    return
  end
  self:OnActionStart(ActionID, StepID, TaskID)
end

function s_CSM_TN_TaskNavSystem:OnActionFinished_Base(TaskType, ActionID, StepID, TaskID)
  if TaskType ~= self.TaskType or not self:IsTaskShow(TaskID) then
    return
  end
  self:OnActionFinished(ActionID, StepID, TaskID)
end

function s_CSM_TN_TaskNavSystem:GetCurTrackTaskID()
  return self.CurTrackTaskID
end

function s_CSM_TN_TaskNavSystem:IsTrackingTask()
  return self.CurTrackTaskID ~= nil
end

function s_CSM_TN_TaskNavSystem:SetCurTrackTaskByActionID(ActionID)
  if not ActionID then
    return
  end
  local TaskID = self:GetTaskIDByActionID(ActionID)
  if TaskID then
    self:TrySetCurTrackTask(TaskID)
  end
end

function s_CSM_TN_TaskNavSystem:UpdateNavPoint()
  self:RemoveCurNavPoint()
  local bTrackAreaValid = _SP.SystemFunctionController:IsSystemFunctionEnable(_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.TrackAreaValid)
  local NewActionIDList = self:GetNavActionIDListByTaskID(self.CurTrackTaskID)
  local ReplaceActionIDMap = {}
  for _, ActionID in ipairs(NewActionIDList) do
    if not bTrackAreaValid then
      local ActionUIConfig = self:GetActionUIConfig(ActionID)
      if ActionUIConfig and not ActionUIConfig.OutAreaUseID then
        self:AddNavPointByActionID(ActionID)
      elseif ActionUIConfig and ActionUIConfig.OutAreaUseID then
        local ReplaceActionID = ActionUIConfig.OutAreaUseID
        if not ReplaceActionIDMap[ReplaceActionID] then
          ReplaceActionIDMap[ReplaceActionID] = true
          self:AddNavPointByActionID(ActionID)
        end
      end
    else
      self:AddNavPointByActionID(ActionID)
    end
  end
  if next(NewActionIDList) ~= nil then
    self:PlayPointsAnimation()
  end
end

function s_CSM_TN_TaskNavSystem:PlayPointsAnimation()
  if self.NavigationUISystem then
    local NavType = self:GetNavType()
    self.NavigationUISystem:PlayPointsAnim(NavType)
  end
end

function s_CSM_TN_TaskNavSystem:GetNavType()
  return _SP.DataManager.DataEnumTypeConfig.NavType.Task
end

function s_CSM_TN_TaskNavSystem:RemoveCurNavPoint(bForce)
  for ActionID, _ in pairs(self.CurTrackActionMap) do
    self:RemoveNavPointByActionID(ActionID, bForce)
  end
  self.CurTrackActionMap = {}
end

function s_CSM_TN_TaskNavSystem:AddNavPointByActionID(ActionID)
  if not ActionID then
    return
  end
  self:AddActionToMap(ActionID)
  local ActionConfig = self:GetActionConfig(ActionID)
  local ActionUIConfig = self:GetActionDesireUIConfig(ActionID)
  if not (ActionConfig and ActionUIConfig) or not self.NavigationSystem then
    return
  end
  local TaskType = _SP.DataManager.DataEnumTypeConfig.GameTaskType.POITask
  local TaskUIConfig = self:GetTaskUIConfigByActionID(ActionID)
  if TaskUIConfig and TaskUIConfig.task_type then
    TaskType = TaskUIConfig.task_type
  end
  local NavIconPath = self.ParentSubModule.SubModuleConfig.DefaultNavigationIconPath
  local TaskTypeConfig = self:GetTaskTypeConfig(TaskType)
  if TaskTypeConfig then
    NavIconPath = TaskTypeConfig.task_type_icon or NavIconPath
    if ActionUIConfig.bShowAsOptional and TaskTypeConfig.optional_task_type_icon then
      NavIconPath = TaskTypeConfig.optional_task_type_icon
    end
  end
  if not ActionUIConfig.nav_point or not ActionConfig.MapID then
    return
  end
  local ParamArr = _SP.SPUtil.split(ActionUIConfig.nav_point, ",")
  if nil ~= ParamArr and 3 == #ParamArr then
    local x, y, z = tonumber(ParamArr[1]), tonumber(ParamArr[2]), tonumber(ParamArr[3])
    if not (x and y) or not z then
      _SP.Logger.LogWarn("s_CSM_TN_TaskNavSystem:AddNavPointByActionID  Invalid nav_point in C_TaskActionsUITable,ActionID is %s", tostring(ActionID))
      return
    end
    _SP.Logger.LogFormat("s_CSM_TN_TaskNavSystem:AddNavPointByActionID - TaskType: %s, ActionID: %s", tostring(TaskType), tostring(ActionID))
    local WorldID = ActionConfig.MapID
    local _, IconPath = self:GetMapIconIDByActionID(ActionID)
    if IconPath then
      NavIconPath = IconPath
    end
    local ObjectSystemType
    if ActionUIConfig.NavNPCID then
      ObjectSystemType = ActionUIConfig.ObjectSystemType or _SP.DataManager.DataEnumTypeConfig.NavObjectType.FunctionalNPC
    end
    if 0 == WorldID and self.WorldRegionModule then
      WorldID = self.WorldRegionModule:GetCurrentWorldID()
    end
    self.CurTrackActionMap[ActionID] = 1
    local NavRange
    if ActionUIConfig.NavRange then
      NavRange = ActionUIConfig.NavRange * 2
    end
    local NavParam = self.NavigationSystem:GetNavParam()
    NavParam.WorldID = WorldID
    NavParam.LocationX = x
    NavParam.LocationY = y
    NavParam.LocationZ = z
    NavParam.BeamType = ActionUIConfig.BeamType
    NavParam.IconPath = NavIconPath
    NavParam.ObjectSystemType = ObjectSystemType
    NavParam.IsNPCMove = ActionUIConfig.IsNPCMove
    NavParam.NavNPCID = ActionUIConfig.NavNPCID
    NavParam.bRetainNPCIcon = ActionUIConfig.IsRetainHead
    NavParam.NavNPCDistance = ActionUIConfig.NavNPCDistance
    NavParam.NavRange = NavRange
    NavParam.NavRangeShowDistance = ActionUIConfig.NavRangeShowDistance
    NavParam.bAutoExitNav = false
    local TrackTagPair
    if self.TaskType == _SP.DataManager.DataEnumTypeConfig.EGameTaskType.QuestMain then
      TrackTagPair = self.NavigationSystem:GetTrackTagPair()
      TrackTagPair.TrackType = _SP.DataManager.DataEnumTypeConfig.MapTrackType.Task
      TrackTagPair.MapID = WorldID
      TrackTagPair.TagType = _SP.DataManager.DataEnumTypeConfig.MapTagType.Task
      TrackTagPair.TagID = ActionID
    end
    local NavType = self:GetNavType()
    self.NavigationSystem:SetNavigationPoint(NavType, ActionID, NavParam, TrackTagPair)
    self.ParentSubModule.Delegate_TaskNav_StateChange:Broadcast(true, ActionID)
  end
end

function s_CSM_TN_TaskNavSystem:RemoveNavPointByActionID(ActionID, bForce)
  if not ActionID then
    return
  end
  local ActionConfig = self:GetActionConfig(ActionID)
  if ActionConfig and ActionConfig.MapID then
    _SP.Logger.LogFormat("s_CSM_TN_TaskNavSystem:RemoveNavPointByActionID - TaskType: %s, ActionID: %s", tostring(self.TaskType), tostring(ActionID))
    self.CurTrackActionMap[ActionID] = nil
    local NavType = self:GetNavType()
    self.NavigationSystem:RemoveNavigationPoint(NavType, ActionID)
    self:RemoveActionFromMap(ActionID, bForce)
    self.ParentSubModule.Delegate_TaskNav_StateChange:Broadcast(false, ActionID)
  end
end

function s_CSM_TN_TaskNavSystem:GetCurTrackActionIDList()
  if not self.NavigationSystem then
    return {}
  end
  return self.NavigationSystem:GetNavPointInfoIDListByNavType(self:GetNavType())
end

function s_CSM_TN_TaskNavSystem:AddTaskToMap(TaskID)
  local CurStepID = self:GetTaskCurStepID(TaskID)
  if CurStepID then
    self:AddStepToMap(CurStepID)
  end
end

function s_CSM_TN_TaskNavSystem:RemoveTaskFromMap(TaskID, bForce)
  local CurStepID = self:GetTaskCurStepID(TaskID)
  if CurStepID then
    self:RemoveStepFromMap(CurStepID, bForce)
  end
end

function s_CSM_TN_TaskNavSystem:AddStepToMap(StepID)
  local StepConfig = self:GetStepConfig(StepID)
  if not StepConfig or not StepConfig.actions then
    return
  end
  for _, ActionID in pairs(StepConfig.actions) do
    if not self:IsActionFinished(ActionID) then
      self:AddActionToMap(ActionID)
    end
  end
end

function s_CSM_TN_TaskNavSystem:RemoveStepFromMap(StepID, bForce)
  local StepConfig = self:GetStepConfig(StepID)
  if not StepConfig or not StepConfig.actions then
    return
  end
  for _, ActionID in pairs(StepConfig.actions) do
    self:RemoveActionFromMap(ActionID, bForce)
  end
end

function s_CSM_TN_TaskNavSystem:AddActionToMap(ActionID)
  if not ActionID or not self.MapSystem then
    return
  end
  local ActionConfig = self:GetActionConfig(ActionID)
  local ActionUIConfig = self:GetActionDesireUIConfig(ActionID)
  local TaskUIConfig = self:GetTaskUIConfigByActionID(ActionID)
  if not (ActionConfig and ActionUIConfig) or not TaskUIConfig then
    return
  end
  if not ActionUIConfig.nav_point or not ActionConfig.MapID then
    return
  end
  local ParamArr = _SP.SPUtil.split(ActionUIConfig.nav_point, ",")
  if nil ~= ParamArr and 3 == #ParamArr then
    local x, y, z = tonumber(ParamArr[1]), tonumber(ParamArr[2]), tonumber(ParamArr[3])
    if not (x and y) or not z then
      _SP.Logger.LogWarn("s_CSM_TN_TaskNavSystem:AddActionToMap  Invalid nav_point in C_TaskActionsUITable,ActionID is %s", tostring(ActionID))
      return
    end
    local WorldID = ActionConfig.MapID
    if 0 == WorldID and self.WorldRegionModule then
      WorldID = self.WorldRegionModule:GetCurrentWorldID()
    end
    local MapIconID, IconPath = self:GetMapIconIDByActionID(ActionID)
    if not MapIconID and not IconPath then
      _SP.Logger.LogWarn("s_CSM_TN_TaskNavSystem:AddActionToMap - Could not find MapIconID or IconPath for ActionID: %s", tostring(ActionID))
      return
    end
    _SP.Logger.LogFormat("s_CSM_TN_TaskNavSystem:AddActionToMap - TaskType: %s, ActionID: %s", tostring(self.TaskType), tostring(ActionID))
    local Param = self.MapSystem:GetTagParam()
    Param.LocationX = x
    Param.LocationY = y
    Param.LocationZ = z
    Param.IconID = MapIconID
    Param.IconPath = IconPath
    Param.FloorID = ActionUIConfig.FloorID
    Param.ExtraTipsType = TaskUIConfig.ExtraMapTipsType
    self.MapSystem:SetTagData(WorldID, _SP.DataManager.DataEnumTypeConfig.MapTagType.Task, ActionID, Param)
  end
end

function s_CSM_TN_TaskNavSystem:RemoveActionFromMap(ActionID, bForce)
  if not ActionID or not self.MapSystem then
    return
  end
  local ActionConfig = self:GetActionConfig(ActionID)
  if ActionConfig and ActionConfig.MapID and (bForce or self:CheckActionShouldRemoveFromMap(ActionID)) then
    local WorldID = ActionConfig.MapID
    if 0 == WorldID and self.WorldRegionModule then
      WorldID = self.WorldRegionModule:GetCurrentWorldID()
    end
    self.MapSystem:RemoveTagData(WorldID, _SP.DataManager.DataEnumTypeConfig.MapTagType.Task, ActionID, true)
    _SP.Logger.LogFormat("s_CSM_TN_TaskNavSystem:RemoveActionFromMap - TaskType: %s, ActionID: %s", tostring(self.TaskType), tostring(ActionID))
  end
end

function s_CSM_TN_TaskNavSystem:GetMapIconIDByActionID(ActionID)
  local TaskUIConfig = self:GetTaskUIConfigByActionID(ActionID)
  if not TaskUIConfig then
    return nil, nil
  end
  local ActionConfig = self:GetActionConfig(ActionID)
  if not ActionConfig then
    return nil, nil
  end
  local ActionUIConfig = self:GetActionDesireUIConfig(ActionID)
  if ActionUIConfig and ActionUIConfig.IconID then
    local NavIconCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_NavIcon, ActionUIConfig.IconID)
    if NavIconCfg and NavIconCfg.IconPath then
      return nil, NavIconCfg.IconPath
    end
  end
  if TaskUIConfig and TaskUIConfig.TaskMapIconID then
    local IconPath = self:GetMapIconPath(TaskUIConfig.TaskMapIconID)
    return TaskUIConfig.TaskMapIconID, IconPath
  end
  local TaskTypeConfig = self:GetTaskTypeConfig(TaskUIConfig.task_type)
  local MapIconID = 16
  if TaskTypeConfig then
    if ActionUIConfig.bShowAsOptional then
      MapIconID = TaskTypeConfig.OptionalMapIconID or MapIconID
    else
      MapIconID = TaskTypeConfig.MapIconID or MapIconID
    end
  end
  local IconPath
  if TaskUIConfig.TaskMapIconID then
    IconPath = self:GetMapIconPath(TaskUIConfig.TaskMapIconID)
  end
  return MapIconID, IconPath
end

function s_CSM_TN_TaskNavSystem:GetMapIconPath(MapIconID)
  local Cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_MapIconTable, MapIconID)
  if not Cfg then
    return nil
  end
  return Cfg.TopIconPath
end

function s_CSM_TN_TaskNavSystem:CheckActionShouldRemoveFromMap(ActionID)
  if self:IsActionFinished(ActionID) then
    return true
  end
  local TaskID = self:GetTaskIDByActionID(ActionID)
  local StepID = self:GetStepIDByActionID(ActionID)
  if TaskID and StepID then
    local CurrentStepID = self:GetTaskCurStepID(TaskID)
    if CurrentStepID and CurrentStepID ~= StepID then
      return true
    end
  end
  if TaskID and not self:IsStepFinished(TaskID, StepID) and not self:IsTaskFinished(TaskID) then
    return not self:IsTaskShouldShowOnMap(TaskID)
  end
  return true
end

function s_CSM_TN_TaskNavSystem:IsTaskShouldShowOnMap(TaskID)
  if not self:IsTaskShow(TaskID) then
    return false
  end
  local TaskUICfg = self:GetTaskUIConfig(TaskID)
  if TaskUICfg and (TaskUICfg.task_type == _SP.DataManager.DataEnumTypeConfig.GameTaskType.MainTask or TaskUICfg.TaskMapRule == _SP.DataManager.DataEnumTypeConfig.TaskMapRule.AlwaysShow) then
    return true
  end
  return false
end

function s_CSM_TN_TaskNavSystem:IsTaskShow(TaskID)
  if self.ParentSubModule:IsHuntTask(self.TaskType, TaskID) then
    return false
  end
  local TaskUIConfig = self:GetTaskUIConfig(TaskID)
  if TaskUIConfig then
    if TaskUIConfig.hide_inpanel or not self:IsTaskInThisMap(TaskID) then
      return false
    else
      return true
    end
  end
  return false
end

function s_CSM_TN_TaskNavSystem:GetCurMapUnFinishedTaskIDList()
  if not self.TaskInfoSystem then
    return {}
  end
  local CurMapTaskIDList = {}
  local TaskIDList = self.TaskInfoSystem:GetUnFinishedTaskIDList(self.TaskType)
  for _, TaskID in ipairs(TaskIDList) do
    if self:IsTaskShow(TaskID) then
      table.insert(CurMapTaskIDList, TaskID)
    end
  end
  return CurMapTaskIDList
end

function s_CSM_TN_TaskNavSystem:GetTaskCurStepID(TaskID)
  if not self.TaskModule or not TaskID then
    return nil
  end
  return self.TaskModule:GetTaskCurStepID(self.TaskType, TaskID)
end

function s_CSM_TN_TaskNavSystem:IsTaskFinished(TaskID)
  if not self.TaskModule or not TaskID then
    return false
  end
  return self.TaskModule:IsTaskFinished(self.TaskType, TaskID)
end

function s_CSM_TN_TaskNavSystem:GetTaskState(TaskID)
  if not self.TaskModule or not TaskID then
    return nil
  end
  return self.TaskModule:GetTaskState(self.TaskType, TaskID)
end

function s_CSM_TN_TaskNavSystem:IsTaskObjectStateReady(TaskID)
  if not self.TaskModule or not TaskID then
    return false
  end
  if self:IsTaskTrackToLoad(TaskID) then
    return true
  end
  local TaskState = self:GetTaskState(TaskID)
  if not TaskState then
    return false
  end
  return TaskState >= self.TaskModule.SubModuleConfig.TaskState.Ready
end

function s_CSM_TN_TaskNavSystem:IsTaskShouldDisplay(TaskID)
  local StepID = self:GetTaskCurStepID(TaskID)
  if not StepID then
    return false
  end
  return self:IsStepShouldDisplay(StepID)
end

function s_CSM_TN_TaskNavSystem:GetTaskLuaObject(TaskID)
  if not self.TaskInfoSystem or not TaskID then
    return nil
  end
  return self.TaskInfoSystem:GetTargetTaskLuaObject(self.TaskType, TaskID)
end

function s_CSM_TN_TaskNavSystem:IsTaskInThisMap(TaskID)
  local CurrentStepID = self:GetTaskCurStepID(TaskID)
  local StepConfig = self:GetStepConfig(CurrentStepID)
  if not StepConfig or not StepConfig.actions then
    return false
  end
  for _, ActionID in pairs(StepConfig.actions) do
    if self:IsActionInThisMap(ActionID) then
      return true
    end
  end
  return false
end

function s_CSM_TN_TaskNavSystem:IsStepFinished(TaskID, StepID)
  if not (self.TaskModule and StepID) or not TaskID then
    return nil
  end
  return self.TaskModule:IsStepFinished(self.TaskType, TaskID, StepID)
end

function s_CSM_TN_TaskNavSystem:IsStepShouldDisplay(StepID)
  local StepConfig = self:GetStepConfig(StepID)
  if not StepConfig or not StepConfig.actions then
    return false
  end
  for _, ActionID in pairs(StepConfig.actions) do
    if self:IsActionShouldDisplay(ActionID) then
      return true
    end
  end
  return false
end

function s_CSM_TN_TaskNavSystem:IsTaskTrackToLoad(TaskID)
  if not TaskID then
    return false
  end
  local TaskUIConfig = self:GetTaskUIConfig(TaskID)
  return TaskUIConfig and 1 == TaskUIConfig.TrackToLoad
end

function s_CSM_TN_TaskNavSystem:GetNavActionIDListByTaskID(TaskID)
  local ActionList = {}
  local CurStepID = self:GetTaskCurStepID(TaskID)
  local StepConfig = self:GetStepConfig(CurStepID)
  if StepConfig and StepConfig.actions then
    for _, ActionID in pairs(StepConfig.actions) do
      if not self:IsActionFinished(ActionID) then
        ActionList[#ActionList + 1] = ActionID
      end
    end
  end
  return ActionList
end

function s_CSM_TN_TaskNavSystem:GetDisplayActionIDListByTaskID(TaskID)
  local ActionList = {}
  local CurStepID = self:GetTaskCurStepID(TaskID)
  local StepConfig = self:GetStepConfig(CurStepID)
  if StepConfig and StepConfig.actions then
    for key, ActionID in pairs(StepConfig.actions) do
      if self:IsActionShouldDisplay(ActionID) then
        ActionList[#ActionList + 1] = ActionID
      end
    end
  end
  return ActionList
end

function s_CSM_TN_TaskNavSystem:GetActionState(ActionID)
  if not self.TaskInfoSystem or not ActionID then
    return nil
  end
  return self.TaskInfoSystem:GetTargetActionState(self.TaskType, ActionID)
end

function s_CSM_TN_TaskNavSystem:IsActionFinished(ActionID)
  if self.TaskModule ~= nil then
    return self.TaskModule:IsTaskActionFinished(self.TaskType, ActionID)
  end
  return false
end

function s_CSM_TN_TaskNavSystem:IsActionShouldDisplay(ActionID)
  local ActionUIConfig = self:GetActionDesireUIConfig(ActionID)
  if not ActionUIConfig or not self:IsActionInThisMap(ActionID) then
    return false
  end
  return ActionUIConfig.action_description ~= nil
end

function s_CSM_TN_TaskNavSystem:GetActionLuaObject(ActionID)
  if not self.TaskInfoSystem then
    return nil
  end
  return self.TaskInfoSystem:GetTargetActionLuaObject(self.TaskType, ActionID)
end

function s_CSM_TN_TaskNavSystem:IsActionInThisMap(ActionID)
  local ActionConfig = self:GetActionConfig(ActionID)
  if not ActionConfig or not ActionConfig.MapID then
    return false
  end
  local WorldID = ActionConfig.MapID
  if 0 == WorldID then
    return true
  end
  if not self.WorldRegionModule then
    return false
  end
  local CurWorldID = self.WorldRegionModule:GetCurrentWorldID()
  if CurWorldID == WorldID then
    return true
  end
  return self.WorldRegionModule:IsWorldBelongSame(CurWorldID, WorldID)
end

function s_CSM_TN_TaskNavSystem:GetTaskIDByActionID(ActionID)
  local ActionConfig = self:GetActionConfig(ActionID)
  if not ActionConfig then
    _SP.Logger.LogFormat("s_CSM_TN_TaskNavSystem:GetTaskIDByActionID could not find ActionObject ActionID is %s", tostring(ActionID))
    return nil
  end
  return self:GetTaskIDByStepID(ActionConfig.origin_step)
end

function s_CSM_TN_TaskNavSystem:GetTaskIDByStepID(StepID)
  local StepConfig = self:GetStepConfig(StepID)
  if not StepConfig then
    _SP.Logger.LogFormat("s_CSM_TN_TaskNavSystem:GetTaskIDByStepID could not find StepConfig StepID is %s", tostring(StepID))
    return nil
  end
  return StepConfig.origin_task_id
end

function s_CSM_TN_TaskNavSystem:GetStepIDByActionID(ActionID)
  local ActionConfig = self:GetActionConfig(ActionID)
  if not ActionConfig then
    _SP.Logger.LogFormat("s_CSM_TN_TaskNavSystem:GetStepIDByActionID could not find ActionConfig ActionID is %s", tostring(ActionID))
    return nil
  end
  return ActionConfig.origin_step
end

function s_CSM_TN_TaskNavSystem:GetTaskConfig(TaskID)
  if not self.TaskInfoSystem or not TaskID then
    return nil
  end
  return self.TaskInfoSystem:GetTargetTaskConfig(self.TaskType, TaskID)
end

function s_CSM_TN_TaskNavSystem:GetStepConfig(StepID)
  if not self.TaskInfoSystem or not StepID then
    return nil
  end
  return self.TaskInfoSystem:GetTargetStepConfig(self.TaskType, StepID)
end

function s_CSM_TN_TaskNavSystem:GetActionConfig(ActionID)
  if not self.TaskInfoSystem or not ActionID then
    return nil
  end
  return self.TaskInfoSystem:GetTargetActionConfig(self.TaskType, ActionID)
end

function s_CSM_TN_TaskNavSystem:GetTaskUIConfig(TaskID)
  if not self.TaskInfoSystem or not TaskID then
    return nil
  end
  return self.TaskInfoSystem:GetTargetTaskUIConfig(self.TaskType, TaskID)
end

function s_CSM_TN_TaskNavSystem:GetStepUIConfig(StepID)
  if not self.TaskInfoSystem or not StepID then
    return nil
  end
  return self.TaskInfoSystem:GetTargetStepUIConfig(self.TaskType, StepID)
end

function s_CSM_TN_TaskNavSystem:GetActionUIConfig(ActionID)
  if not self.TaskInfoSystem or not ActionID then
    return nil
  end
  return self.TaskInfoSystem:GetTargetActionUIConfig(self.TaskType, ActionID)
end

function s_CSM_TN_TaskNavSystem:GetTaskTypeConfig(TaskType)
  local TaskTypeUIType = _SP.DataManager.DBConfig.TableType.C_TaskTypeUITable
  local TaskTypeConfig = _SP.DataManager:GetTableRowByID(TaskTypeUIType, TaskType)
  return TaskTypeConfig
end

function s_CSM_TN_TaskNavSystem:GetTaskUIConfigByActionID(ActionID)
  return self:GetTaskUIConfig(self:GetTaskIDByActionID(ActionID))
end

function s_CSM_TN_TaskNavSystem:GetTaskInfoByTagID(TagID)
  local ActionID = TagID
  local TaskID = self:GetTaskIDByActionID(ActionID)
  return self:GetTaskInfoByTaskID(TaskID)
end

function s_CSM_TN_TaskNavSystem:GetTaskInfoByTaskID(TaskID)
  local TaskInfo = {}
  TaskInfo.TaskName = -1
  TaskInfo.TaskDesc = -1
  TaskInfo.TaskType = 1
  TaskInfo.TaskReward = nil
  if not TaskID then
    return TaskInfo
  end
  local TaskUIConfig = self:GetTaskUIConfig(TaskID)
  if TaskUIConfig then
    TaskInfo.TaskName = TaskUIConfig.task_name
    TaskInfo.TaskDesc = TaskUIConfig.task_desc
    TaskInfo.TaskType = TaskUIConfig.task_type
    TaskInfo.TaskReward = _SP.UIManager.UIFunctionLibrary:GetDropRewardShow(TaskUIConfig.ui_reward_id)
  end
  return TaskInfo
end

function s_CSM_TN_TaskNavSystem:PlayAudioOnTaskStartNav(CurTrackTaskID)
  local CurStepID = self:GetTaskCurStepID(CurTrackTaskID)
  if CurStepID then
    self:PlayAudioOnStepStartNav(CurStepID)
  end
end

function s_CSM_TN_TaskNavSystem:PlayAudioOnStepStartNav(InNavStepID)
  local StepUIConfig = self:GetStepUIConfig(InNavStepID)
  if StepUIConfig and StepUIConfig.AudioEvent and #StepUIConfig.AudioEvent > 0 then
    local AudioIDs = {}
    for _, Audio in ipairs(StepUIConfig.AudioEvent) do
      table.insert(AudioIDs, Audio)
    end
    _SP.MusicManager:Acquire("Task:Main", {State = AudioIDs})
  end
end

function s_CSM_TN_TaskNavSystem:PlayAudioOnStepEndNav(InNavStepID, AudioEndReason)
  local bStopAudio = true
  if AudioEndReason == self.SubModuleConfig.AudioEndReason.StepFinished then
    local TaskID = self:GetTaskIDByStepID(InNavStepID)
    if self.TaskModule then
      local TaskStepIndex = self.TaskModule:GetTaskStepIndex(self.TaskType, TaskID, InNavStepID)
      local NextStepIndex = TaskStepIndex + 1
      local TaskConfig = self:GetTaskConfig(TaskID)
      if TaskConfig and TaskConfig.steps and TaskConfig.steps[NextStepIndex] then
        local StepUIConfig = self:GetStepUIConfig(TaskConfig.steps[NextStepIndex])
        if StepUIConfig and StepUIConfig.AudioEvent and #StepUIConfig.AudioEvent > 0 then
          bStopAudio = false
        end
      end
    end
  elseif AudioEndReason == self.SubModuleConfig.AudioEndReason.StepFailed then
    bStopAudio = true
  elseif AudioEndReason == self.SubModuleConfig.AudioEndReason.SwitchTrackTask then
    bStopAudio = true
  end
  if bStopAudio then
    _SP.MusicManager:Release("Task:Main")
  end
end

function s_CSM_TN_TaskNavSystem:PlayAudioOnTaskEndNav(CurTrackTaskID, AudioEndReason)
  local CurStepID = self:GetTaskCurStepID(CurTrackTaskID)
  if CurStepID and not self:IsStepFinished(CurTrackTaskID, CurStepID) then
    self:PlayAudioOnStepEndNav(CurStepID, AudioEndReason)
  end
end

function s_CSM_TN_TaskNavSystem:CanSwitchTrackTask()
  if self.CurTrackTaskID then
    local ConfigRow = self.TaskInfoSystem:GetCurStepPersistConfigBySystemType(_SP.DataManager.DataEnumTypeConfig.EGameTaskType.QuestMain, self.CurTrackTaskID, _SP.DataManager.DataEnumTypeConfig.ETaskObjectSystemType.LockTrack)
    if ConfigRow and not self:IsTaskFinished(self.CurTrackTaskID) then
      return false
    end
  end
  return true
end

function s_CSM_TN_TaskNavSystem:CheckShouldAutoTrackTaskInDungeon(TaskID, StepID)
  if self.CurTrackTaskID ~= TaskID or self.bInitDungeonTask or not self.TaskModule then
    return
  end
  local CurrentModule = _SP.ModuleManager and _SP.ModuleManager.CurrentModule
  local ModuleType = CurrentModule and CurrentModule.ModuleType
  if ModuleType == _SP.CommonDefine.ModuleType.BigWorld then
    return
  end
  local TaskConfig = self:GetTaskConfig(TaskID)
  if not TaskConfig or not TaskConfig.steps then
    return
  end
  local StepIndex = self.TaskModule:GetTaskStepIndex(self.TaskType, TaskID, StepID) or 1
  local NextStepIndex = StepIndex + 1
  local NextStepID = TaskConfig.steps[NextStepIndex]
  if not NextStepID then
    self.bInitDungeonTask = true
    self:TryTrackNextTask(self.CurTrackTaskID)
    _SP.Logger.Log("s_CSM_TN_TaskNavSystem:CheckShouldAutoTrackTaskInDungeon TaskID is StepID is", TaskID, StepID)
    return
  end
  local StepConfig = self:GetStepConfig(NextStepID)
  if not StepConfig or not StepConfig.actions then
    return false
  end
  for _, ActionID in pairs(StepConfig.actions) do
    if self:IsActionInThisMap(ActionID) then
      return
    end
  end
  self.bInitDungeonTask = true
  self:TryTrackNextTask(self.CurTrackTaskID)
  _SP.Logger.Log("s_CSM_TN_TaskNavSystem:CheckShouldAutoTrackTaskInDungeon TaskID is StepID is", TaskID, StepID)
end

function s_CSM_TN_TaskNavSystem:IsTaskHasUnLockFeature(TaskID)
  if not TaskID then
    return false
  end
  local TaskUICfg = self:GetTaskUIConfig(TaskID)
  if TaskUICfg and TaskUICfg.UnlockFeatureIDList and #TaskUICfg.UnlockFeatureIDList > 0 then
    return true
  end
  return false
end

return s_CSM_TN_TaskNavSystem
