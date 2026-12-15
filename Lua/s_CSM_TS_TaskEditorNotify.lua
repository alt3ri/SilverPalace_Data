local s_CSM_TS_TaskEditorNotify = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

local function GetNotifyLibrary()
  if not _SP.IsEditor or not UE then
    return nil
  end
  return UE.UTaskEditorNotifyLibrary
end

function s_CSM_TS_TaskEditorNotify:OnConstruct()
  self.NotifyLibrary = nil
  self.NPCStateBindIDs = {}
end

function s_CSM_TS_TaskEditorNotify:OnInitialize()
  self.NotifyLibrary = GetNotifyLibrary()
  if not self.NotifyLibrary then
    return
  end
  self.TaskInfoSystem = self:GetSubModuleOtherSystem("TaskInfoSystem")
  if self.TaskInfoSystem then
    self.TaskBindID = self.TaskInfoSystem.MultiCastDelegate_OnTaskStateChange:Register(self, self._OnTaskStateChanged)
    self.StepBindID = self.TaskInfoSystem.MultiCastDelegate_OnStepStateChange:Register(self, self._OnStepStateChanged)
    self.ActionBindID = self.TaskInfoSystem.MultiCastDelegate_OnActionStateChange:Register(self, self._OnActionStateChanged)
  end
  self.FunctionalNPCModule = self:GetOtherSubModule("FunctionalNPCModule")
  self.InteractingObjectModule = self:GetOtherSubModule("InteractingObjectSubModule")
  self.NotifyLibrary.NotifyBridgeReady()
end

function s_CSM_TS_TaskEditorNotify:OnUnInitialize()
  local NotifyLibrary = self.NotifyLibrary
  if NotifyLibrary and NotifyLibrary.NotifyBridgeStopped then
    NotifyLibrary.NotifyBridgeStopped()
  end
  if self.TaskInfoSystem then
    if self.TaskBindID then
      self.TaskInfoSystem.MultiCastDelegate_OnTaskStateChange:UnRegister(self.TaskBindID)
    end
    if self.StepBindID then
      self.TaskInfoSystem.MultiCastDelegate_OnStepStateChange:UnRegister(self.StepBindID)
    end
    if self.ActionBindID then
      self.TaskInfoSystem.MultiCastDelegate_OnActionStateChange:UnRegister(self.ActionBindID)
    end
  end
  if self.FunctionalNPCModule then
    for NPCID, BindID in pairs(self.NPCStateBindIDs) do
      self.FunctionalNPCModule:UnregisterFunctionalNPCInnerStateChange(NPCID, BindID)
    end
  end
  self.NPCStateBindIDs = {}
  self.TaskBindID = nil
  self.StepBindID = nil
  self.ActionBindID = nil
  self.TaskInfoSystem = nil
  self.FunctionalNPCModule = nil
  self.InteractingObjectModule = nil
  self.NotifyLibrary = nil
end

function s_CSM_TS_TaskEditorNotify:_NotifyTask(TaskType, TaskID, Task)
  if not Task or not self.NotifyLibrary then
    return
  end
  self.NotifyLibrary.NotifyTaskStateChanged(TaskType, TaskID, Task.CurrentState or 1, Task.CurrentStepID or 0)
end

function s_CSM_TS_TaskEditorNotify:_NotifyStep(TaskType, StepID, Step)
  if not Step or not self.NotifyLibrary then
    return
  end
  local Task = self.TaskInfoSystem:GetTargetTaskLuaObject(TaskType, Step.ParentTaskID)
  if not Task then
    return
  end
  self.NotifyLibrary.NotifyStepStateChanged(TaskType, Task.TaskID, StepID, Step.CurrentState or 1, Task.CurrentState or 1, Task.CurrentStepID or 0)
end

function s_CSM_TS_TaskEditorNotify:_NotifyAction(TaskType, ActionID, Action)
  if not Action or not self.NotifyLibrary then
    return
  end
  self.NotifyLibrary.NotifyActionStateChanged(TaskType, Action.ParentTaskID, Action.ParentStepID, ActionID, Action.CurrentState or 1, Action.ActionTypeID or 0)
end

function s_CSM_TS_TaskEditorNotify:_OnTaskStateChanged(TaskType, TaskID)
  self:_NotifyTask(TaskType, TaskID, self.TaskInfoSystem:GetTargetTaskLuaObject(TaskType, TaskID))
end

function s_CSM_TS_TaskEditorNotify:_OnStepStateChanged(TaskType, StepID)
  self:_NotifyStep(TaskType, StepID, self.TaskInfoSystem:GetTargetStepLuaObject(TaskType, StepID))
end

function s_CSM_TS_TaskEditorNotify:_OnActionStateChanged(TaskType, ActionID)
  self:_NotifyAction(TaskType, ActionID, self.TaskInfoSystem:GetTargetActionLuaObject(TaskType, ActionID))
end

function s_CSM_TS_TaskEditorNotify:_OnNPCStateChanged(LastState, CurrentState, NPCID)
  if self.NotifyLibrary then
    self.NotifyLibrary.NotifyNPCStateChanged(NPCID, nil ~= CurrentState, LastState or 0, CurrentState or 0)
  end
end

function s_CSM_TS_TaskEditorNotify:_NotifyNPCSnapshot(NPCID)
  local InteractingObjectInstanceID = self.FunctionalNPCModule and self.FunctionalNPCModule:GetInteractingObjectInstanceID(NPCID)
  local StateFlow = InteractingObjectInstanceID and self.InteractingObjectModule and self.InteractingObjectModule:GetInteractingObjectStateFlow(InteractingObjectInstanceID)
  local CurrentState = StateFlow and StateFlow.CurrentState
  self.NotifyLibrary.NotifyNPCStateChanged(NPCID, nil ~= CurrentState, CurrentState or 0, CurrentState or 0)
end

function s_CSM_TS_TaskEditorNotify:SetObservedNPCs(NPCIDs)
  if not self.FunctionalNPCModule then
    return
  end
  local ObservedNPCIDs = {}
  for _, NPCID in ipairs(NPCIDs or {}) do
    if NPCID and 0 ~= NPCID then
      ObservedNPCIDs[NPCID] = true
    end
  end
  for NPCID, BindID in pairs(self.NPCStateBindIDs) do
    if not ObservedNPCIDs[NPCID] then
      self.FunctionalNPCModule:UnregisterFunctionalNPCInnerStateChange(NPCID, BindID)
      self.NPCStateBindIDs[NPCID] = nil
    end
  end
  for NPCID in pairs(ObservedNPCIDs) do
    if not self.NPCStateBindIDs[NPCID] then
      self.NPCStateBindIDs[NPCID] = self.FunctionalNPCModule:RegisterFunctionalNPCInnerStateChange(NPCID, self, self._OnNPCStateChanged, NPCID)
      self:_NotifyNPCSnapshot(NPCID)
    end
  end
end

function s_CSM_TS_TaskEditorNotify:RequestOverviewSnapshot()
  if not self.NotifyLibrary or not self.TaskInfoSystem then
    return
  end
  for TaskType, Tasks in pairs(self.TaskInfoSystem.AllTask or {}) do
    for TaskID, Task in pairs(Tasks) do
      self:_NotifyTask(TaskType, TaskID, Task)
    end
  end
end

function s_CSM_TS_TaskEditorNotify:RequestTaskSnapshot(TaskType, TaskID)
  if not self.NotifyLibrary or not self.TaskInfoSystem then
    return
  end
  self:_NotifyTask(TaskType, TaskID, self.TaskInfoSystem:GetTargetTaskLuaObject(TaskType, TaskID))
  for StepID, Step in pairs(self.TaskInfoSystem.AllStep[TaskType] or {}) do
    if Step.ParentTaskID == TaskID then
      self:_NotifyStep(TaskType, StepID, Step)
    end
  end
  for ActionID, Action in pairs(self.TaskInfoSystem.AllAction[TaskType] or {}) do
    if Action.ParentTaskID == TaskID then
      self:_NotifyAction(TaskType, ActionID, Action)
    end
  end
end

function s_CSM_TS_TaskEditorNotify:NotifyPersistentObjectChanged()
end

function s_CSM_TS_TaskEditorNotify:NotifyTaskLocalVarChanged()
end

return s_CSM_TS_TaskEditorNotify
