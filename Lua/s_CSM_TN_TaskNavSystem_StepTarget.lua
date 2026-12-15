local s_CSM_TN_TaskNavSystem_StepTarget = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local TaskInfoSystemRegisterInfoMap = {
  MultiCastDelegate_OnStepStart = "OnStepStart",
  MultiCastDelegate_OnStepFinished = "OnStepFinished",
  MultiCastDelegate_OnStepFailed = "OnStepFailed",
  MultiCastDelegate_OnActionFinished = "OnActionFinished",
  MultiCastDelegate_OnTaskStart = "OnTaskStart",
  MultiCastDelegate_OnTaskDestroy = "OnTaskDestroy",
  MultiCastDelegate_OnUnloadTaskStart = "OnTaskStart"
}

function s_CSM_TN_TaskNavSystem_StepTarget:OnConstruct(waitingList)
  self.StepObjectMap = {}
  self.TaskObjectMap = {}
  self.PendingDestroyList = {}
  self.RegisterHandleMap_TaskInfoSystem = {}
  self.C_TaskTaskUITable_POI = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_TaskTaskUITable_POI)
  self.C_TaskTaskUITable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_TaskTaskUITable)
  self.TaskModule = self:GetOtherSubModule("GameTaskSystem")
  if self.TaskModule then
    self.TaskInfoSystem = self.TaskModule:GetSubModuleSystem("TaskInfoSystem")
  end
  self.WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
  self.AreaControlModule = self:GetOtherSubModule("AreaControl")
  self.OnStepTargetObjectCreate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnStepTargetObjectDestroy = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnStepTargetProgressChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnStepTargetFinished = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnStepTargetInfoChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnStepTargetReBuild = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function s_CSM_TN_TaskNavSystem_StepTarget:OnInitialize(waitingList)
  if not self.WorldRegionModule then
    self.WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
  end
  if self.TaskInfoSystem then
    for RegisterName, FunctionName in pairs(TaskInfoSystemRegisterInfoMap) do
      if self.TaskInfoSystem[RegisterName] and type(self[FunctionName]) == "function" then
        self.RegisterHandleMap_TaskInfoSystem[RegisterName] = self.TaskInfoSystem[RegisterName]:Register(self, self[FunctionName])
      elseif not self.TaskInfoSystem[RegisterName] then
        _SP.Logger.LogWarn("TaskInfoSystem has no Register %s ", RegisterName)
      elseif type(self[FunctionName]) ~= "function" then
        _SP.Logger.LogWarn("s_CSM_TN_TaskNavSystem_StepTarget has no Function %s ", FunctionName)
      end
    end
  end
end

function s_CSM_TN_TaskNavSystem_StepTarget:OnInitializeNetworkData(waitingList)
end

function s_CSM_TN_TaskNavSystem_StepTarget:OnActive()
  self:CreateStepTargetForUnFinishedTasks()
end

function s_CSM_TN_TaskNavSystem_StepTarget:OnClear(waitingList)
end

function s_CSM_TN_TaskNavSystem_StepTarget:OnUnInitialize()
  if self.TaskInfoSystem then
    for RegisterName, Handle in pairs(self.RegisterHandleMap_TaskInfoSystem) do
      self.TaskInfoSystem[RegisterName]:UnRegister(Handle)
    end
    self.RegisterHandleMap_TaskInfoSystem = {}
  end
  if self.PendingDestroyTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.PendingDestroyTickHandle)
    self.PendingDestroyTickHandle = nil
  end
  self.PendingDestroyList = {}
  local WaitDestroyList = {}
  for TaskType, StepMap in pairs(self.StepObjectMap) do
    for StepID in pairs(StepMap) do
      WaitDestroyList[#WaitDestroyList + 1] = {TaskType = TaskType, StepID = StepID}
    end
  end
  for _, Item in ipairs(WaitDestroyList) do
    self:DestroyStepTarget(Item.TaskType, Item.StepID)
  end
  self.StepObjectMap = {}
  local WaitDestroyTaskList = {}
  for TaskType, TaskMap in pairs(self.TaskObjectMap) do
    for TaskID in pairs(TaskMap) do
      WaitDestroyTaskList[#WaitDestroyTaskList + 1] = {TaskType = TaskType, TaskID = TaskID}
    end
  end
  for _, Item in ipairs(WaitDestroyTaskList) do
    self:DestroyTaskTarget(Item.TaskType, Item.TaskID)
  end
  self.TaskObjectMap = {}
end

function s_CSM_TN_TaskNavSystem_StepTarget:OnStepStart(TaskType, StepID, TaskID)
  if self:IsStepTargetExist(TaskType, StepID) then
    self:ResetStepTarget(TaskType, StepID)
    return
  end
  if not self:ShouldCreateStepTarget(TaskType, StepID, TaskID) then
    return
  end
  self:CreateStepTarget(TaskType, StepID)
end

function s_CSM_TN_TaskNavSystem_StepTarget:OnStepFinished(TaskType, StepID, TaskID)
  if not self:IsStepTargetExist(TaskType, StepID) then
    return
  end
  self:RequestDestroyStepTarget(TaskType, StepID)
end

function s_CSM_TN_TaskNavSystem_StepTarget:OnStepFailed(TaskType, StepID, TaskID)
  if not self:IsStepTargetExist(TaskType, StepID) then
    return
  end
  self:RequestDestroyStepTarget(TaskType, StepID)
end

function s_CSM_TN_TaskNavSystem_StepTarget:OnTaskStart(TaskType, TaskID, bNewTask)
  if not self.TaskModule then
    return
  end
  local CurStepID = self.TaskModule:GetTaskCurStepID(TaskType, TaskID)
  if self:ShouldCreateStepTarget(TaskType, CurStepID, TaskID) then
    self:CreateStepTarget(TaskType, CurStepID)
  end
end

function s_CSM_TN_TaskNavSystem_StepTarget:OnActionFinished(TaskType, ActionID, StepID, TaskID)
  local StepTarget = self:GetStepTarget(TaskType, StepID)
  if not StepTarget then
    return
  end
  StepTarget:OnActionFinished(ActionID)
end

function s_CSM_TN_TaskNavSystem_StepTarget:OnTaskDestroy(TaskType, TaskID, DestroyReason)
  if not TaskID then
    return
  end
  if self:GetTaskTarget(TaskType, TaskID) then
    self:RequestDestroyTaskTarget(TaskType, TaskID)
  end
  if not self.TaskModule then
    return
  end
  local StepID = self.TaskModule:GetTaskCurStepID(TaskType, TaskID)
  if not StepID or 0 == StepID then
    return
  end
  if not self:IsStepTargetExist(TaskType, StepID) then
    return
  end
  if not self.TaskModule:IsTaskFinished(TaskType, TaskID) and self:IsTaskTrackToLoad(TaskType, TaskID) then
    self:ResetStepTarget(TaskType, StepID)
  else
    self:RequestDestroyStepTarget(TaskType, StepID)
  end
end

function s_CSM_TN_TaskNavSystem_StepTarget:ShouldCreateStepTarget(TaskType, StepID, TaskID)
  local TaskUIConfig = self:GetTaskUIConfig(TaskType, TaskID)
  if not TaskUIConfig or TaskUIConfig.hide_inpanel or self.ParentSubModule:IsHuntTask(TaskType, TaskID) then
    return false
  end
  if not self:IsStepTargetTaskType(TaskType) then
    return false
  end
  if self:IsStepTargetExist(TaskType, StepID) then
    return false
  end
  return self:IsStepShouldDisplay(TaskType, StepID) or self:HasStepStyleID(TaskType, StepID)
end

function s_CSM_TN_TaskNavSystem_StepTarget:ShouldCreateTaskTarget(TaskType, TaskID)
  if TaskType ~= _SP.DataManager.DataEnumTypeConfig.EGameTaskType.POIQuest then
    return false
  end
  if not TaskID then
    return false
  end
  if self:GetTaskTarget(TaskType, TaskID) then
    return false
  end
  local TaskUIConfig = self:GetTaskUIConfig(TaskType, TaskID)
  if not (TaskUIConfig and TaskUIConfig.StyleID) or TaskUIConfig.StyleID <= 0 then
    return false
  end
  return true
end

function s_CSM_TN_TaskNavSystem_StepTarget:HasStepStyleID(TaskType, StepID)
  local StepUIConfig = self:GetStepUIConfig(TaskType, StepID)
  return nil ~= StepUIConfig and nil ~= StepUIConfig.StyleID and StepUIConfig.StyleID > 0
end

function s_CSM_TN_TaskNavSystem_StepTarget:IsStepShouldDisplay(TaskType, StepID)
  local StepConfig = self:GetStepConfig(TaskType, StepID)
  if not StepConfig or not StepConfig.actions then
    return false
  end
  for _, ActionID in pairs(StepConfig.actions) do
    if self:IsActionShouldDisplay(TaskType, ActionID) then
      return true
    end
  end
  return false
end

function s_CSM_TN_TaskNavSystem_StepTarget:IsActionShouldDisplay(TaskType, ActionID)
  local ActionUIConfig = self:GetActionUIConfig(TaskType, ActionID)
  if not ActionUIConfig or not self:IsActionInThisMap(TaskType, ActionID) then
    return false
  end
  return ActionUIConfig.action_description ~= nil
end

function s_CSM_TN_TaskNavSystem_StepTarget:IsActionInThisMap(TaskType, ActionID)
  local ActionConfig = self:GetActionConfig(TaskType, ActionID)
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
  return self.WorldRegionModule:IsWorldBelongSame(WorldID, CurWorldID)
end

function s_CSM_TN_TaskNavSystem_StepTarget:IsStepTargetTaskType(TaskType)
  local TaskTypeMap = self.SubModuleConfig and self.SubModuleConfig.StepTargetTaskTypeMap
  return nil ~= TaskTypeMap and true == TaskTypeMap[TaskType]
end

function s_CSM_TN_TaskNavSystem_StepTarget:ResolveStepTargetType(TaskType, StepID)
  local DefaultType = _SP.DataManager.DataEnumTypeConfig.EStepTargetType.Default
  local StepUIConfig = self:GetStepUIConfig(TaskType, StepID)
  local StyleID = StepUIConfig and StepUIConfig.StyleID
  if not StyleID or StyleID <= 0 then
    return DefaultType
  end
  local StepTargetUIConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TaskStepTargetUI, StyleID)
  if not StepTargetUIConfig then
    _SP.Logger.LogCfgError("C_TaskStepTargetUI", StyleID, nil, "s_CSM_TN_TaskNavSystem_StepTarget:ResolveStepTargetType StyleID not found. TaskType: %s StepID: %s StyleID: %s", tostring(TaskType), tostring(StepID), tostring(StyleID))
    return DefaultType
  end
  return StepTargetUIConfig.StepTargetType or DefaultType, StepTargetUIConfig
end

function s_CSM_TN_TaskNavSystem_StepTarget:CreateStepTarget(TaskType, StepID)
  local StepTargetType, StepTargetUIConfig = self:ResolveStepTargetType(TaskType, StepID)
  local LuaPath = self.SubModuleConfig.StepTargetType_LuaPath[StepTargetType]
  if not LuaPath then
    _SP.Logger.LogError("s_CSM_TN_TaskNavSystem_StepTarget:CreateStepTarget no LuaPath. TaskType: %s StepID: %s StepTargetType: %s", tostring(TaskType), tostring(StepID), tostring(StepTargetType))
    return
  end
  local StepTarget = _SP.MakeClass(LuaPath).New(self, TaskType, StepID, StepTargetUIConfig)
  self.StepObjectMap[TaskType] = self.StepObjectMap[TaskType] or {}
  self.StepObjectMap[TaskType][StepID] = StepTarget
  self.OnStepTargetObjectCreate:Broadcast(TaskType, StepID)
  _SP.Logger.LogFormat("s_CSM_TN_TaskNavSystem_StepTarget:CreateStepTarget TaskType: %s StepID: %s", tostring(TaskType), tostring(StepID))
end

function s_CSM_TN_TaskNavSystem_StepTarget:DestroyStepTarget(TaskType, StepID)
  local StepTarget = self:GetStepTarget(TaskType, StepID)
  if not StepTarget then
    return
  end
  self.StepObjectMap[TaskType][StepID] = nil
  StepTarget:OnDestruct()
  self.OnStepTargetObjectDestroy:Broadcast(TaskType, StepID)
  _SP.Logger.LogFormat("s_CSM_TN_TaskNavSystem_StepTarget:DestroyStepTarget TaskType: %s StepID: %s", tostring(TaskType), tostring(StepID))
end

function s_CSM_TN_TaskNavSystem_StepTarget:GetStepTarget(TaskType, StepID)
  local StepMap = self.StepObjectMap[TaskType]
  if not StepMap then
    return nil
  end
  return StepMap[StepID]
end

function s_CSM_TN_TaskNavSystem_StepTarget:ResolveStepTargetTypeByTask(TaskType, TaskID)
  local DefaultType = _SP.DataManager.DataEnumTypeConfig.EStepTargetType.Default
  local TaskUIConfig = self:GetTaskUIConfig(TaskType, TaskID)
  local StyleID = TaskUIConfig and TaskUIConfig.StyleID
  if not StyleID or StyleID <= 0 then
    return DefaultType
  end
  local StepTargetUIConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TaskStepTargetUI, StyleID)
  if not StepTargetUIConfig then
    _SP.Logger.LogCfgError("C_TaskStepTargetUI", StyleID, nil, "s_CSM_TN_TaskNavSystem_StepTarget:ResolveStepTargetTypeByTask StyleID not found. TaskType: %s TaskID: %s StyleID: %s", tostring(TaskType), tostring(TaskID), tostring(StyleID))
    return DefaultType
  end
  return StepTargetUIConfig.StepTargetType or DefaultType, StepTargetUIConfig
end

function s_CSM_TN_TaskNavSystem_StepTarget:CreateTaskTarget(TaskType, TaskID, WaitingList)
  if self:GetTaskTarget(TaskType, TaskID) then
    return
  end
  local StepTargetType, StepTargetUIConfig = self:ResolveStepTargetTypeByTask(TaskType, TaskID)
  local LuaPath = self.SubModuleConfig.StepTargetType_LuaPath[StepTargetType]
  if not LuaPath then
    _SP.Logger.LogError("s_CSM_TN_TaskNavSystem_StepTarget:CreateTaskTarget no LuaPath. TaskType: %s TaskID: %s StepTargetType: %s", tostring(TaskType), tostring(TaskID), tostring(StepTargetType))
    return
  end
  local StepTarget = _SP.MakeClass(LuaPath).New(self, TaskType, nil, StepTargetUIConfig, TaskID, WaitingList)
  self.TaskObjectMap[TaskType] = self.TaskObjectMap[TaskType] or {}
  self.TaskObjectMap[TaskType][TaskID] = StepTarget
end

function s_CSM_TN_TaskNavSystem_StepTarget:DestroyTaskTarget(TaskType, TaskID)
  local StepTarget = self:GetTaskTarget(TaskType, TaskID)
  if not StepTarget then
    return
  end
  self.TaskObjectMap[TaskType][TaskID] = nil
  StepTarget:OnDestruct()
end

function s_CSM_TN_TaskNavSystem_StepTarget:GetTaskTarget(TaskType, TaskID)
  local TaskMap = self.TaskObjectMap[TaskType]
  if not TaskMap then
    return nil
  end
  return TaskMap[TaskID]
end

function s_CSM_TN_TaskNavSystem_StepTarget:GetTaskUIConfig(TaskType, TaskID)
  if not self.TaskInfoSystem or not TaskID then
    return nil
  end
  return self.TaskInfoSystem:GetTargetTaskUIConfig(TaskType, TaskID)
end

function s_CSM_TN_TaskNavSystem_StepTarget:GetStepConfig(TaskType, StepID)
  if not self.TaskInfoSystem or not StepID then
    return nil
  end
  return self.TaskInfoSystem:GetTargetStepConfig(TaskType, StepID)
end

function s_CSM_TN_TaskNavSystem_StepTarget:GetTaskIDByStepID(TaskType, StepID)
  local StepConfig = self:GetStepConfig(TaskType, StepID)
  if not StepConfig then
    _SP.Logger.LogWarn("s_CSM_TN_TaskNavSystem_StepTarget:GetTaskIDByStepID could not find StepConfig StepID is %s", tostring(StepID))
    return nil
  end
  return StepConfig.origin_task_id
end

function s_CSM_TN_TaskNavSystem_StepTarget:GetStepUIConfig(TaskType, StepID)
  if not self.TaskInfoSystem or not StepID then
    return nil
  end
  return self.TaskInfoSystem:GetTargetStepUIConfig(TaskType, StepID)
end

function s_CSM_TN_TaskNavSystem_StepTarget:GetActionConfig(TaskType, ActionID)
  if not self.TaskInfoSystem or not ActionID then
    return nil
  end
  return self.TaskInfoSystem:GetTargetActionConfig(TaskType, ActionID)
end

function s_CSM_TN_TaskNavSystem_StepTarget:GetActionUIConfig(TaskType, ActionID)
  if not self.TaskInfoSystem or not ActionID then
    return nil
  end
  return self.TaskInfoSystem:GetTargetActionUIConfig(TaskType, ActionID)
end

function s_CSM_TN_TaskNavSystem_StepTarget:GetActionState(TaskType, ActionID)
  if not self.TaskInfoSystem or not ActionID then
    return nil
  end
  return self.TaskInfoSystem:GetTargetActionState(TaskType, ActionID)
end

function s_CSM_TN_TaskNavSystem_StepTarget:IsActionFinished(TaskType, ActionID)
  if not self.TaskModule then
    return false
  end
  return self.TaskModule:IsTaskActionFinished(TaskType, ActionID)
end

function s_CSM_TN_TaskNavSystem_StepTarget:IsTaskTrackToLoad(TaskType, TaskID)
  if not TaskType or not TaskID then
    return false
  end
  local TaskUIConfig = self:GetTaskUIConfig(TaskType, TaskID)
  return TaskUIConfig and 1 == TaskUIConfig.TrackToLoad
end

function s_CSM_TN_TaskNavSystem_StepTarget:RequestDestroyStepTarget(TaskType, StepID)
  local StepTarget = self:GetStepTarget(TaskType, StepID)
  if not StepTarget then
    return
  end
  self.PendingDestroyList[#self.PendingDestroyList + 1] = {
    TaskType = TaskType,
    StepID = StepID,
    StepTarget = StepTarget
  }
  self:RequestPendingDestroyTick()
end

function s_CSM_TN_TaskNavSystem_StepTarget:ResetStepTarget(TaskType, StepID)
  local StepTarget = self:GetStepTarget(TaskType, StepID)
  if not StepTarget then
    return
  end
  StepTarget:Reset()
end

function s_CSM_TN_TaskNavSystem_StepTarget:RequestDestroyTaskTarget(TaskType, TaskID)
  local StepTarget = self:GetTaskTarget(TaskType, TaskID)
  if not StepTarget then
    return
  end
  self.PendingDestroyList[#self.PendingDestroyList + 1] = {
    TaskType = TaskType,
    TaskID = TaskID,
    StepTarget = StepTarget
  }
  self:RequestPendingDestroyTick()
end

function s_CSM_TN_TaskNavSystem_StepTarget:RequestPendingDestroyTick()
  if not self.PendingDestroyTickHandle then
    self.PendingDestroyTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnPendingDestroyTick)
  end
end

function s_CSM_TN_TaskNavSystem_StepTarget:OnPendingDestroyTick(DeltaTime)
  if self.PendingDestroyTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.PendingDestroyTickHandle)
    self.PendingDestroyTickHandle = nil
  end
  local PendingList = self.PendingDestroyList
  self.PendingDestroyList = {}
  for _, Item in ipairs(PendingList) do
    if Item.StepID then
      if self:GetStepTarget(Item.TaskType, Item.StepID) == Item.StepTarget then
        self:DestroyStepTarget(Item.TaskType, Item.StepID)
      end
    elseif Item.TaskID and self:GetTaskTarget(Item.TaskType, Item.TaskID) == Item.StepTarget then
      self:DestroyTaskTarget(Item.TaskType, Item.TaskID)
    end
  end
end

function s_CSM_TN_TaskNavSystem_StepTarget:CreateStepTargetForUnFinishedTasks()
  if not self.TaskInfoSystem or not self.TaskModule then
    return
  end
  for TaskType, _ in pairs(self.SubModuleConfig.StepTargetTaskTypeMap or {}) do
    local TaskIDList = self.TaskInfoSystem:GetUnFinishedTaskIDList(TaskType) or {}
    for _, TaskID in ipairs(TaskIDList) do
      local StepID = self.TaskModule:GetTaskCurStepID(TaskType, TaskID)
      if StepID and 0 ~= StepID and self:ShouldCreateStepTarget(TaskType, StepID, TaskID) then
        self:CreateStepTarget(TaskType, StepID)
      end
    end
  end
end

function s_CSM_TN_TaskNavSystem_StepTarget:CreateTaskTargetForUnFinishedTasks()
  if not self.TaskInfoSystem or not self.TaskModule then
    return
  end
  for _, TaskType in pairs(_SP.DataManager.DataEnumTypeConfig.EGameTaskType or {}) do
    local TaskIDList = self.TaskInfoSystem:GetUnFinishedTaskIDList(TaskType) or {}
    for _, TaskID in ipairs(TaskIDList) do
      if self:ShouldCreateTaskTarget(TaskType, TaskID) then
        self:CreateTaskTarget(TaskType, TaskID)
      end
    end
  end
end

function s_CSM_TN_TaskNavSystem_StepTarget:OnValidAreaInstanceStateChanged(InstanceID, InfoList)
  if not InstanceID or not InfoList then
    return
  end
  local TaskType = _SP.DataManager.DataEnumTypeConfig.EGameTaskType.QuestMain
  local RefreshedStepMap = {}
  for _, Info in pairs(InfoList) do
    local SourceActionID = Info.SourceActionID
    local StepID = self:GetStepIDByActionID(TaskType, SourceActionID)
    if StepID and 0 ~= StepID and not RefreshedStepMap[StepID] then
      local StepTarget = self:GetStepTarget(TaskType, StepID)
      if StepTarget then
        RefreshedStepMap[StepID] = true
        StepTarget:OnValidAreaStateChanged(InstanceID)
      end
    end
  end
end

function s_CSM_TN_TaskNavSystem_StepTarget:GetStepIDByActionID(TaskType, ActionID)
  local ActionConfig = self:GetActionConfig(TaskType, ActionID)
  if not ActionConfig then
    return nil
  end
  return ActionConfig.origin_step
end

function s_CSM_TN_TaskNavSystem_StepTarget:IsCharacterInValidArea(ValidAreaInstanceID)
  if not self.AreaControlModule then
    return nil
  end
  return self.AreaControlModule:CheckIsCharacterInRegion(ValidAreaInstanceID)
end

function s_CSM_TN_TaskNavSystem_StepTarget:GetDesiredActionUIConfig(TaskType, ActionID)
  local ActionUIConfig = self:GetActionUIConfig(TaskType, ActionID)
  if not ActionUIConfig then
    return nil, nil
  end
  local ValidAreaInstanceID = ActionUIConfig.ValidAreaInstanceID
  local OutAreaUseID = ActionUIConfig.OutAreaUseID
  if not ValidAreaInstanceID or not OutAreaUseID then
    return ActionUIConfig, ActionID
  end
  if self:IsCharacterInValidArea(ValidAreaInstanceID) ~= false then
    return ActionUIConfig, ActionID
  end
  local OutAreaActionUIConfig = self:GetActionUIConfig(TaskType, OutAreaUseID)
  if not OutAreaActionUIConfig then
    return ActionUIConfig, ActionID
  end
  return OutAreaActionUIConfig, OutAreaUseID
end

function s_CSM_TN_TaskNavSystem_StepTarget:OnProgressChanged(TaskType, StepID, TargetIndex, CurProgress, MaxProgress)
  self.OnStepTargetProgressChanged:Broadcast(TaskType, StepID, TargetIndex, CurProgress, MaxProgress)
end

function s_CSM_TN_TaskNavSystem_StepTarget:OnTargetFinished(TaskType, StepID, TargetIndex, CurProgress, MaxProgress)
  self.OnStepTargetFinished:Broadcast(TaskType, StepID, TargetIndex, CurProgress, MaxProgress)
end

function s_CSM_TN_TaskNavSystem_StepTarget:OnTargetInfoChanged(TaskType, StepID, TargetIndex, TargetInfo)
  _SP.Logger.Log("s_CSM_TN_TaskNavSystem_StepTarget:Broadcast OnStepTargetInfoChanged TaskType", TaskType, "StepID", StepID, "TargetIndex", TargetIndex, "TransID", TargetInfo and TargetInfo.TransID, "bHideProgress", TargetInfo and TargetInfo.bHideProgress)
  self.OnStepTargetInfoChanged:Broadcast(TaskType, StepID, TargetIndex, TargetInfo)
end

function s_CSM_TN_TaskNavSystem_StepTarget:OnTargetInfoReBuild(TaskType, StepID)
  _SP.Logger.Log("s_CSM_TN_TaskNavSystem_StepTarget:Broadcast OnStepTargetReBuild TaskType", TaskType, "StepID", StepID)
  self.OnStepTargetReBuild:Broadcast(TaskType, StepID)
end

function s_CSM_TN_TaskNavSystem_StepTarget:GetStepTargetInfoList(TaskType, StepID)
  local StepTarget = self:GetStepTarget(TaskType, StepID)
  if not StepTarget then
    return {}
  end
  return StepTarget:GetTargetInfoList()
end

function s_CSM_TN_TaskNavSystem_StepTarget:GetStepTargetProgress(TaskType, StepID, TargetIndex)
  local StepTarget = self:GetStepTarget(TaskType, StepID)
  if not StepTarget then
    return 0, 0
  end
  return StepTarget:GetTargetProgress(TargetIndex)
end

function s_CSM_TN_TaskNavSystem_StepTarget:GetStepTargetInfoByIndex(TaskType, StepID, TargetIndex)
  local StepTarget = self:GetStepTarget(TaskType, StepID)
  if not StepTarget then
    return nil
  end
  return StepTarget:GetTargetInfo(TargetIndex)
end

function s_CSM_TN_TaskNavSystem_StepTarget:IsStepTargetFinished(TaskType, StepID, TargetIndex)
  local StepTarget = self:GetStepTarget(TaskType, StepID)
  if StepTarget then
    return StepTarget:IsTargetFinished(TargetIndex)
  end
  if not self.TaskModule then
    return false
  end
  local TaskID = self:GetTaskIDByStepID(TaskType, StepID)
  if not TaskID then
    return false
  end
  return self.TaskModule:IsStepFinished(TaskType, TaskID, StepID)
end

function s_CSM_TN_TaskNavSystem_StepTarget:IsStepTargetExist(TaskType, StepID)
  return self:GetStepTarget(TaskType, StepID) ~= nil
end

function s_CSM_TN_TaskNavSystem_StepTarget:IsStepTargetExistByTaskID(TaskType, TaskID)
  if not self.TaskModule or not TaskID then
    return false
  end
  local StepID = self.TaskModule:GetTaskCurStepID(TaskType, TaskID)
  if not StepID or 0 == StepID then
    return false
  end
  return self:IsStepTargetExist(TaskType, StepID)
end

function s_CSM_TN_TaskNavSystem_StepTarget:GetStepTargetInfoListByTaskID(TaskType, TaskID)
  if not self.TaskModule or not TaskID then
    return {}
  end
  local StepID = self.TaskModule:GetTaskCurStepID(TaskType, TaskID)
  if not StepID or 0 == StepID then
    return {}
  end
  return self:GetStepTargetInfoList(TaskType, StepID)
end

function s_CSM_TN_TaskNavSystem_StepTarget:GetTaskTargetInfoList(TaskType, TaskID)
  local StepTarget = self:GetTaskTarget(TaskType, TaskID)
  if not StepTarget then
    return {}, nil
  end
  return StepTarget:GetTargetInfoList()
end

function s_CSM_TN_TaskNavSystem_StepTarget:RegisterOnStepTargetObjectCreate(LuaObject, Callback, ...)
  return self.OnStepTargetObjectCreate:Register(LuaObject, Callback, ...)
end

function s_CSM_TN_TaskNavSystem_StepTarget:UnRegisterOnStepTargetObjectCreate(Handle)
  self.OnStepTargetObjectCreate:UnRegister(Handle)
end

function s_CSM_TN_TaskNavSystem_StepTarget:RegisterOnStepTargetObjectDestroy(LuaObject, Callback, ...)
  return self.OnStepTargetObjectDestroy:Register(LuaObject, Callback, ...)
end

function s_CSM_TN_TaskNavSystem_StepTarget:UnRegisterOnStepTargetObjectDestroy(Handle)
  self.OnStepTargetObjectDestroy:UnRegister(Handle)
end

function s_CSM_TN_TaskNavSystem_StepTarget:RegisterOnStepTargetProgressChanged(LuaObject, Callback, ...)
  return self.OnStepTargetProgressChanged:Register(LuaObject, Callback, ...)
end

function s_CSM_TN_TaskNavSystem_StepTarget:UnRegisterOnStepTargetProgressChanged(Handle)
  self.OnStepTargetProgressChanged:UnRegister(Handle)
end

function s_CSM_TN_TaskNavSystem_StepTarget:RegisterOnStepTargetFinished(LuaObject, Callback, ...)
  return self.OnStepTargetFinished:Register(LuaObject, Callback, ...)
end

function s_CSM_TN_TaskNavSystem_StepTarget:UnRegisterOnStepTargetFinished(Handle)
  self.OnStepTargetFinished:UnRegister(Handle)
end

function s_CSM_TN_TaskNavSystem_StepTarget:RegisterOnStepTargetInfoChanged(LuaObject, Callback, ...)
  return self.OnStepTargetInfoChanged:Register(LuaObject, Callback, ...)
end

function s_CSM_TN_TaskNavSystem_StepTarget:UnRegisterOnStepTargetInfoChanged(Handle)
  self.OnStepTargetInfoChanged:UnRegister(Handle)
end

function s_CSM_TN_TaskNavSystem_StepTarget:RegisterOnStepTargetReBuild(LuaObject, Callback, ...)
  return self.OnStepTargetReBuild:Register(LuaObject, Callback, ...)
end

function s_CSM_TN_TaskNavSystem_StepTarget:UnRegisterOnStepTargetReBuild(Handle)
  self.OnStepTargetReBuild:UnRegister(Handle)
end

function s_CSM_TN_TaskNavSystem_StepTarget:RequestCreateTaskTarget(TaskType, TaskID, WaitingList)
  if self:ShouldCreateTaskTarget(TaskType, TaskID) then
    self:CreateTaskTarget(TaskType, TaskID, WaitingList)
  end
end

function s_CSM_TN_TaskNavSystem_StepTarget:IsTaskInThisMap(TaskType, TaskID)
  if not (self.TaskModule and TaskID) or not self.WorldRegionModule then
    return false
  end
  local StepID = self.TaskModule:GetTaskCurStepID(TaskType, TaskID)
  if not StepID then
    return false
  end
  local StepConfig = self:GetStepConfig(TaskType, StepID)
  if not StepConfig or not StepConfig.actions then
    return false
  end
  for _, ActionID in pairs(StepConfig.actions) do
    if self:IsActionInThisMap(TaskType, ActionID) then
      return true
    end
  end
  return false
end

return s_CSM_TN_TaskNavSystem_StepTarget
