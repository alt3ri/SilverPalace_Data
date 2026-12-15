local InteractiveProcessorTemplate = require("Module/CommonSubModule/SubModule_FunctionalNPC/ModuleSystem/Interactive/s_CSM_IP_InteractiveProcessor")
local PipelineTemplate = require("Module/CommonSubModule/SubModule_FunctionalNPC/ModuleSystem/Interactive/s_CSM_IS_Pipeline")
local TransitVehicleTask = require("Module/CommonSubModule/SubModule_FunctionalNPC/ModuleSystem/Interactive/Tasks/s_CSM_IST_TransitVehicleTask")
local ChangeMainRoleTask = require("Module/CommonSubModule/SubModule_FunctionalNPC/ModuleSystem/Interactive/Tasks/s_CSM_IST_ChangeMainRoleTask")
local FaceToFaceTask = require("Module/CommonSubModule/SubModule_FunctionalNPC/ModuleSystem/Interactive/Tasks/s_CSM_IST_FaceToFaceTask")
local MoveCameraTask = require("Module/CommonSubModule/SubModule_FunctionalNPC/ModuleSystem/Interactive/Tasks/s_CSM_IST_MoveCameraTask")
local PlayingScenarioTask = require("Module/CommonSubModule/SubModule_FunctionalNPC/ModuleSystem/Interactive/Tasks/s_CSM_IST_PlayingScenarioTask")
local RestoreNPCFacingTask = require("Module/CommonSubModule/SubModule_FunctionalNPC/ModuleSystem/Interactive/Tasks/s_CSM_IST_RestoreNPCFacingTask")
local FunctionTypeToNPCType = {
  [_SP.DataManager.DataEnumTypeConfig.NormalConversationFunctionType.StartDungeonBattle] = 1,
  [_SP.DataManager.DataEnumTypeConfig.NormalConversationFunctionType.StartWorldRepeatableDungeonsBattle] = 1,
  [_SP.DataManager.DataEnumTypeConfig.NormalConversationFunctionType.EnterRepeatableDungeon] = 1,
  [_SP.DataManager.DataEnumTypeConfig.NormalConversationFunctionType.StartTestDunegonBattle] = 1,
  [_SP.DataManager.DataEnumTypeConfig.NormalConversationFunctionType.OpenHorseRaceUI] = 2,
  [_SP.DataManager.DataEnumTypeConfig.NormalConversationFunctionType.WantedPoster] = 3,
  [_SP.DataManager.DataEnumTypeConfig.NormalConversationFunctionType.WantedPosterUI] = 3
}
local s_CSM_InteractiveSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
s_CSM_InteractiveSystem.GNextInteractiveHandle = 0
s_CSM_InteractiveSystem.EInteractiveState = {
  None = 0,
  InPreInteractive = 1,
  InInteractive = 2,
  InGurdState = 3,
  InTrapInteractive = 4
}

function s_CSM_InteractiveSystem:OnConstruct()
  self.ActiveBeInteractorInstanceID = nil
  self.InteractorState = nil
  self.InteractiveState = s_CSM_InteractiveSystem.EInteractiveState.None
  self.PreInteractivePipeline = PipelineTemplate.New(self)
  self.GuardTaskClasses = {}
  self.GuardList = {}
  self.bPreImmediatesExecuted = false
  self.PendingChangeMainRoleTask = nil
  self.PendingEnterParams = nil
  self.MouseFlag = "InteractiveMouse"
  self.CoreTickHandle = nil
  self.RestoreFacingTasks = {}
  self.RestoreFacingTransformUpdateHandle = nil
  self.RestoreFacingTransformTickHandle = nil
  self.LastCharacterTransform = nil
  self.bNeedPlayerRotate = false
  self.InteractiveActionItemMapping = {}
  self.bEnableEnterInteractive = true
  self.InteractiveProcessor = _SP.LuaClass(InteractiveProcessorTemplate).New(self)
  self.Delegate_OnPreInteractiveFinish = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnInteractiveStateChange = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function s_CSM_InteractiveSystem:OnInitialize()
  _SP.Logger.Log("s_CSM_InteractiveSystem:OnInitialize")
  self.InteractingObjectSubModule = self.ParentSubModule:GetOtherSubModule("InteractingObjectSubModule")
  if not self.InteractingObjectSubModule then
    _SP.Logger.LogError("s_CSM_InteractiveSystem:OnInitialize InteractingObjectSubModule is nil")
  end
  self.UIActionSystem = self.InteractingObjectSubModule and self.InteractingObjectSubModule:GetSubModuleSystem("UIActionSystem") or nil
  if not self.UIActionSystem then
    _SP.Logger.LogError("s_CSM_InteractiveSystem:OnInitialize UIActionSystem is nil")
  end
  self.GlobalTimeModule = self:GetOtherSubModule("GlobalTime")
  if not self.GlobalTimeModule then
    _SP.Logger.LogError("s_CSM_InteractiveSystem:OnInitialize GlobalTimeModule is nil")
  end
  self.PreInteractivePipeline:AppendSubPhase({})
  self:RegisterPreInteractiveTask(2, FaceToFaceTask)
  self:RegisterPreInteractiveTask(2, MoveCameraTask)
  self:RegisterPreInteractiveTask(3, PlayingScenarioTask)
  self:RegisterGuardTask(TransitVehicleTask)
  self.PreInteractivePipeline:DumpSubPhases()
  self.SystemHandle = _SP.SystemFunctionController:RequestSystemObserverHandle(_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.PreInteractive)
  if self.SystemHandle ~= nil then
    self.SystemHandle:RegisterOnSystemFunctionEnable(self, self.OnPreInteractiveEnable)
    self.SystemHandle:RegisterOnSystemFunctionDisable(self, self.OnPreInteractiveDisable)
  end
  self.SustemFunctionControllerHandle = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.InteractUIActionList)
end

function s_CSM_InteractiveSystem:OnSystemFunctionSwitchFinish(SwitcherHandle, SystemFunctionGroup_From, SystemFunctionGroup_To, SystemFunctionGroup_Belong, Result, NPCInstanceID)
  _SP.Logger.Log("s_CSM_InteractiveSystem:OnSystemFunctionSwitchFinish")
  _SP.WorldStateSystem:LeaveState(UE.EWorldState.EWS_Interactive)
  self.OnInteractiveStateChange:Broadcast(false, NPCInstanceID)
  if self.SustemFunctionControllerHandle then
    self.SustemFunctionControllerHandle:UnRegisterOnSystemFunctionSwitchFinish()
  end
end

function s_CSM_InteractiveSystem:OnPreInteractiveEnable()
  self.bEnableEnterInteractive = true
end

function s_CSM_InteractiveSystem:OnPreInteractiveDisable()
  self.bEnableEnterInteractive = false
end

function s_CSM_InteractiveSystem:OnUnInitialize()
  _SP.Logger.Log("s_CSM_InteractiveSystem:OnUnInitialize")
  if self.DelegateHandle_AssetPrepare ~= nil then
    local ScenarioModule = self:GetOtherSubModule("ScenarioModule")
    if ScenarioModule then
      local ScenarioSys = ScenarioModule:GetSubModuleSystem("ScenarioSys")
      ScenarioSys.MultiCastDelegate_OnScenarioAssetsPrepared:UnRegister(self.DelegateHandle_AssetPrepare)
      self.DelegateHandle_AssetPrepare = nil
    end
  end
  if self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
  for InstanceID, Task in pairs(self.RestoreFacingTasks) do
    Task:OnFinish()
    self.RestoreFacingTasks[InstanceID] = nil
  end
  self:RefreshRestoreFacingTransformUpdate()
  self.LastCharacterTransform = nil
  self.GlobalTimeModule = nil
  if self.PreInteractiveStateChangeHandle then
    self.SystemStateObserver:UnRegisterOnFunctionalStateChanged(self.PreInteractiveStateChangeHandle)
    self.PreInteractiveStateChangeHandle = nil
  end
  if self.PreInteractivePipeline then
    self.PreInteractivePipeline:Reset()
  end
  if self.GuardList then
    for _, task in ipairs(self.GuardList) do
      if task.OnFinish then
        task:OnFinish()
      end
    end
    self.GuardList = {}
  end
  if nil ~= self.ActiveBeInteractorInstanceID and self:InInteractive() then
    self:_TryExitInteract()
    self:DectivateInteractiveCamera()
    self:DeActiveClientCharacterTeam()
    self:RestoreInteractiveBubble()
    _SP.SPUtil.ShowMouseCursor(false, self.MouseFlag)
  end
  if self.PendingChangeMainRoleTask then
    self.PendingChangeMainRoleTask.OnFinishedCallback = nil
    self.PendingChangeMainRoleTask:OnFinish()
    self.PendingChangeMainRoleTask = nil
  end
  self.PendingEnterParams = nil
  self.ActiveBeInteractorInstanceID = nil
  self.InteractorState = nil
  self.InteractiveState = s_CSM_InteractiveSystem.EInteractiveState.None
  self.bPreImmediatesExecuted = false
  _SP.SystemFunctionController:ReleaseSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.InteractUIActionList)
  _SP.SystemFunctionController:ReleaseSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.PreInteractive)
  self.SustemFunctionControllerHandle = nil
  self.Delegate_OnPreInteractiveFinish = nil
  self.OnInteractiveStateChange = nil
end

function s_CSM_InteractiveSystem:_TickGuardList(DeltaTime)
  for i = #self.GuardList, 1, -1 do
    local task = self.GuardList[i]
    if nil == task then
      _SP.Logger.LogError("s_CSM_InteractiveSystem:_TickGuardList encountered nil guard task at index=%d", i)
      table.remove(self.GuardList, i)
    else
      task:Update(DeltaTime)
      if task:IsFinished() then
        _SP.Logger.LogFormat("s_CSM_InteractiveSystem:_TickGuardList guard finished, Name=%s", tostring(task.Name))
        task:OnFinish()
        table.remove(self.GuardList, i)
      end
    end
  end
end

function s_CSM_InteractiveSystem:_CheckAutoUnregisterTick()
  if self.CoreTickHandle == nil then
    return
  end
  for _, Task in pairs(self.RestoreFacingTasks) do
    if Task.State == RestoreNPCFacingTask.EState.Restoring and not Task:IsFinished() then
      return
    end
  end
  if self.InteractiveState == s_CSM_InteractiveSystem.EInteractiveState.None then
    if nil == next(self.InteractiveActionItemMapping) then
      _SP.Logger.Log("s_CSM_InteractiveSystem:_CheckAutoUnregisterTick None state, action map empty, unregister CoreTick")
      _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.CoreTickHandle)
      self.CoreTickHandle = nil
    end
  elseif self.InteractiveState == s_CSM_InteractiveSystem.EInteractiveState.InTrapInteractive then
  elseif self.PreInteractivePipeline:IsAllEmpty() and 0 == #self.GuardList then
    _SP.Logger.Log("s_CSM_InteractiveSystem:_CheckAutoUnregisterTick interactive state, pipeline+guard cleared, unregister CoreTick")
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
end

function s_CSM_InteractiveSystem:SetGlobalPause(bIsPause)
  if bIsPause then
    if self.CoreTickHandle ~= nil then
      _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.CoreTickHandle)
      self.CoreTickHandle = nil
    end
    if nil ~= self.RestoreFacingTransformTickHandle then
      _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.RestoreFacingTransformTickHandle)
      self.RestoreFacingTransformTickHandle = nil
    end
  else
    if self.CoreTickHandle == nil then
      self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnCoreFastTick)
    end
    self:RefreshRestoreFacingTransformUpdate()
  end
end

function s_CSM_InteractiveSystem:OnCoreFastTick(DeltaTime)
  if self.GlobalTimeModule then
    DeltaTime = DeltaTime * self.GlobalTimeModule:QueryCurrentDilationValue()
  end
  if self.PreInteractivePipeline == nil then
    _SP.Logger.LogError("s_CSM_InteractiveSystem:OnCoreFastTick PreInteractivePipeline is nil")
    return
  end
  for InstanceID, Task in pairs(self.RestoreFacingTasks) do
    Task:Update(DeltaTime)
    if Task:IsFinished() then
      Task:OnFinish()
      self.RestoreFacingTasks[InstanceID] = nil
    end
  end
  self:_TickGuardList(DeltaTime)
  if #self.GuardList > 0 then
    return
  end
  if self.InteractiveState == s_CSM_InteractiveSystem.EInteractiveState.InPreInteractive and not self.bPreImmediatesExecuted then
    _SP.Logger.Log("s_CSM_InteractiveSystem:OnCoreFastTick Guard cleared, run pre-immediates")
    self:ExecutePreInteractiveImmediates()
    self.bPreImmediatesExecuted = true
  end
  if self.InteractiveState == s_CSM_InteractiveSystem.EInteractiveState.InPreInteractive then
    self.PreInteractivePipeline:Tick(DeltaTime)
    if self.PreInteractivePipeline:IsAllEmpty() then
      _SP.Logger.Log("s_CSM_InteractiveSystem:OnCoreFastTick Pre pipeline emptied, switching to InInteractive")
      self:FinishPreInteractive()
    end
  end
  if self.InteractiveState == s_CSM_InteractiveSystem.EInteractiveState.InTrapInteractive then
    self:TickProcessTrapExtra(DeltaTime)
  end
  self:_CheckAutoUnregisterTick()
end

function s_CSM_InteractiveSystem:RegisterPreInteractiveTask(SubPhaseIndex, TaskClass)
  if self.PreInteractivePipeline == nil then
    _SP.Logger.LogError("s_CSM_InteractiveSystem:RegisterPreInteractiveTask PreInteractivePipeline is nil")
    return
  end
  if nil == TaskClass then
    _SP.Logger.LogError("s_CSM_InteractiveSystem:RegisterPreInteractiveTask TaskClass is nil for SubPhase=%s", tostring(SubPhaseIndex))
    return
  end
  self.PreInteractivePipeline:AppendTaskToSubPhase(SubPhaseIndex, TaskClass)
end

function s_CSM_InteractiveSystem:RegisterGuardTask(TaskClass)
  if nil == TaskClass then
    _SP.Logger.LogError("s_CSM_InteractiveSystem:RegisterGuardTask TaskClass is nil")
    return
  end
  table.insert(self.GuardTaskClasses, TaskClass)
  _SP.Logger.LogFormat("s_CSM_InteractiveSystem:RegisterGuardTask total=%d", #self.GuardTaskClasses)
end

function s_CSM_InteractiveSystem:EnterInteractive(InstanceID, ScenarioID, bStartTick)
  _SP.Logger.LogFormat("s_CSM_InteractiveSystem:EnterInteractive enter InstanceID=%s ScenarioID=%s bStartTick=%s", tostring(InstanceID), tostring(ScenarioID), tostring(bStartTick))
  if not (self.ParentSubModule and self.ParentSubModule.MainModule) or not self.ParentSubModule.MainModule.SubModules then
    _SP.Logger.LogError("s_CSM_InteractiveSystem:EnterInteractive ParentSubModule/MainModule/SubModules is nil")
    return
  end
  local RoleManager = self.ParentSubModule.MainModule.SubModules.RoleManager
  if not RoleManager then
    _SP.Logger.LogWarn("s_CSM_InteractiveSystem:EnterInteractive not RoleManager")
    return
  end
  if self.ActiveBeInteractorInstanceID == InstanceID then
    _SP.Logger.LogFormat("s_CSM_InteractiveSystem:EnterInteractive guard: same InstanceID=%s, skip", tostring(InstanceID))
    return
  end
  if self.InteractiveState ~= s_CSM_InteractiveSystem.EInteractiveState.None then
    _SP.Logger.LogFormat("s_CSM_InteractiveSystem:EnterInteractive guard: InteractiveState=%d (not None), skip", self.InteractiveState)
    return
  end
  _SP.WorldStateSystem:EnterState(UE.EWorldState.EWS_Interactive)
  self.InteractiveState = s_CSM_InteractiveSystem.EInteractiveState.InGurdState
  local NPCInstanceID = self.ParentSubModule:GetNPCInstanceIDByInteractingObjectID(InstanceID)
  self.OnInteractiveStateChange:Broadcast(true, NPCInstanceID)
  self.OnWorldStateChangeHandle = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnEnterWorldState)
  self.ActiveBeInteractorInstanceID = InstanceID
  local StateFlow = self.InteractingObjectSubModule and self.InteractingObjectSubModule:GetInteractingObjectStateFlow(InstanceID)
  self.InteractorState = StateFlow and StateFlow.CurrentState or nil
  self.bPreImmediatesExecuted = false
  self.PendingEnterParams = {ScenarioID = ScenarioID, bStartTick = bStartTick}
  _SP.Logger.LogFormat("s_CSM_InteractiveSystem:EnterInteractive WorldState entered + state set, InstanceID=%s", tostring(InstanceID))
end

function s_CSM_InteractiveSystem:OnEnterWorldState(FromWorldState, ToWorldState)
  _SP.Logger.LogFormat("s_CSM_InteractiveSystem:OnEnterWorldState %s", tostring(ToWorldState.EWS))
  if ToWorldState.EWS == UE.EWorldState.EWS_Interactive then
    local Task = ChangeMainRoleTask.New(self, nil)
    
    function Task.OnFinishedCallback()
      self:_OnChangeMainRoleFinished()
    end
    
    if not Task:ShouldRun() then
      _SP.Logger.Log("s_CSM_InteractiveSystem:EnterInteractive ChangeMainRole ShouldRun=false, sync continue")
      self:_ContinueEnterInteract()
    else
      _SP.Logger.Log("s_CSM_InteractiveSystem:EnterInteractive ChangeMainRole ShouldRun=true, async wait callback")
      self:_ReevaluateAllUIActions()
      self.PendingChangeMainRoleTask = Task
      Task:OnStart()
    end
    if self.OnWorldStateChangeHandle then
      _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.OnWorldStateChangeHandle)
      self.OnWorldStateChangeHandle = nil
    end
  end
end

function s_CSM_InteractiveSystem:_OnChangeMainRoleFinished()
  _SP.Logger.Log("s_CSM_InteractiveSystem:_OnChangeMainRoleFinished")
  if self.PendingChangeMainRoleTask then
    self.PendingChangeMainRoleTask:OnFinish()
    self.PendingChangeMainRoleTask = nil
  end
  self:_ContinueEnterInteract()
end

function s_CSM_InteractiveSystem:_ContinueEnterInteract()
  if not (self.ParentSubModule and self.ParentSubModule.MainModule) or not self.ParentSubModule.MainModule.SubModules then
    _SP.Logger.LogError("s_CSM_InteractiveSystem:_ContinueEnterInteract ParentSubModule/MainModule/SubModules is nil")
    return
  end
  local RoleManager = self.ParentSubModule.MainModule.SubModules.RoleManager
  if not RoleManager then
    _SP.Logger.LogError("s_CSM_InteractiveSystem:_ContinueEnterInteract RoleManager not found")
    return
  end
  if not RoleManager:EnterInteract() then
    _SP.Logger.LogWarn("s_CSM_InteractiveSystem:_ContinueEnterInteract EnterInteract refused, rollback via FinishInteractiveAtOne")
    local RollbackID = self.ActiveBeInteractorInstanceID
    self:FinishInteractiveAtOne(RollbackID, false)
    self.PendingEnterParams = nil
    self.ActiveBeInteractorInstanceID = nil
    self.Delegate_OnPreInteractiveFinish:Broadcast(false)
    return
  end
  self.InteractiveState = s_CSM_InteractiveSystem.EInteractiveState.InPreInteractive
  local Params = self.PendingEnterParams or {}
  self.PendingEnterParams = nil
  if nil == self.PreInteractivePipeline then
    _SP.Logger.LogError("s_CSM_InteractiveSystem:_ContinueEnterInteract PreInteractivePipeline is nil")
  else
    self.PreInteractivePipeline:Reset()
    if nil ~= Params.ScenarioID and Params.ScenarioID > 0 then
      self.PreInteractivePipeline:SetTaskBootParam("PlayingScenario", "ScenarioID", Params.ScenarioID)
    end
  end
  self.GuardList = {}
  for _, TaskClass in ipairs(self.GuardTaskClasses) do
    if nil == TaskClass then
      _SP.Logger.LogError("s_CSM_InteractiveSystem:_ContinueEnterInteract encountered nil GuardTaskClass")
    else
      local task = TaskClass.New(self, nil)
      if nil == task then
        _SP.Logger.LogError("s_CSM_InteractiveSystem:_ContinueEnterInteract guard task instantiation returned nil")
      elseif task:ShouldRun() then
        _SP.Logger.LogFormat("s_CSM_InteractiveSystem:_ContinueEnterInteract guard enqueue Name=%s", tostring(task.Name))
        task:OnStart()
        table.insert(self.GuardList, task)
      else
        _SP.Logger.LogFormat("s_CSM_InteractiveSystem:_ContinueEnterInteract guard skipped (ShouldRun=false) Name=%s", tostring(task.Name))
      end
    end
  end
  self:_ReevaluateAllUIActions()
  if Params.bStartTick == true and not self.CoreTickHandle then
    _SP.Logger.Log("s_CSM_InteractiveSystem:_ContinueEnterInteract register CoreFastTick")
    self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnCoreFastTick)
  end
end

function s_CSM_InteractiveSystem:FinishPreInteractive()
  if self.InteractiveState == s_CSM_InteractiveSystem.EInteractiveState.InPreInteractive then
    local StateFlow = self.InteractingObjectSubModule and self.InteractingObjectSubModule:GetInteractingObjectStateFlow(self.ActiveBeInteractorInstanceID)
    local CurrentInteractorState = StateFlow and StateFlow.CurrentState or nil
    if CurrentInteractorState ~= self.InteractorState then
      _SP.Logger.LogWarn("s_CSM_InteractiveSystem:FinishPreInteractive InteractorState changed, InstanceID=%s EnterState=%s CurrentState=%s", tostring(self.ActiveBeInteractorInstanceID), tostring(self.InteractorState), tostring(CurrentInteractorState))
      self:FinishInteractiveAtOne(self.ActiveBeInteractorInstanceID, false)
      return
    end
    self.InteractorState = nil
    self.InteractiveState = s_CSM_InteractiveSystem.EInteractiveState.InInteractive
    self:_ReevaluateAllUIActions()
    _SP.SPUtil.ShowMouseCursor(false, self.MouseFlag)
    _SP.Logger.LogFormat("s_CSM_InteractiveSystem:FinishPreInteractive InstanceID=%s, switched to InInteractive", tostring(self.ActiveBeInteractorInstanceID))
    self.Delegate_OnPreInteractiveFinish:Broadcast(true)
  else
    _SP.Logger.LogFormat("s_CSM_InteractiveSystem:FinishPreInteractive guard: InteractiveState=%d (not InPreInteractive), skip", self.InteractiveState)
  end
end

function s_CSM_InteractiveSystem:FinishInteractive(InstanceID, bOpenUI)
  _SP.Logger.LogFormat("s_CSM_InteractiveSystem:FinishInteractive enter InstanceID=%s bOpenUI=%s", tostring(InstanceID), tostring(bOpenUI))
  if self.ActiveBeInteractorInstanceID ~= InstanceID then
    _SP.Logger.LogFormat("s_CSM_InteractiveSystem:FinishInteractive guard: ActiveBeInteractorInstanceID=%s does not match InstanceID=%s, skip", tostring(self.ActiveBeInteractorInstanceID), tostring(InstanceID))
    return
  end
  if not self:InInteractive() then
    _SP.Logger.LogFormat("s_CSM_InteractiveSystem:FinishInteractive guard: not InInteractive (InteractiveState=%d), skip", self.InteractiveState)
    return
  end
  if self.bNeedPlayerRotate then
    local RoleManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
    if RoleManager then
      RoleManager:AddCurrentCharacterPostureGameplayMessage(UE.UPSM_InPerformance.MakeScenarioInteractDeactivateMessage("FaceToFaceTask"))
    else
      _SP.Logger.LogWarn("s_CSM_InteractiveSystem:FinishInteractive USPRoleManagerSystem is nil, skip ScenarioInteract deactivate")
    end
    self.bNeedPlayerRotate = false
  end
  local RestoreTask = self.RestoreFacingTasks[InstanceID]
  if RestoreTask then
    _SP.Logger.LogFormat("s_CSM_InteractiveSystem INTERACTIVE_FINISHED InstanceID=%s CurrentState=%s HasCachedTransform=%s", tostring(InstanceID), tostring(RestoreTask.State), tostring(self.LastCharacterTransform ~= nil))
    RestoreTask:OnInteractiveFinished(self.LastCharacterTransform)
    if RestoreTask:IsFinished() then
      RestoreTask:OnFinish()
      self.RestoreFacingTasks[InstanceID] = nil
    elseif RestoreTask.State == RestoreNPCFacingTask.EState.WaitingForLeave then
      self:RefreshRestoreFacingTransformUpdate()
    elseif RestoreTask.State == RestoreNPCFacingTask.EState.Restoring and not self.CoreTickHandle then
      self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnCoreFastTick)
    end
  end
  self:_TryExitInteract()
  self:DectivateInteractiveCamera()
  self:DeActiveClientCharacterTeam()
  self:RestoreInteractiveBubble()
  _SP.SPUtil.ShowMouseCursor(false, self.MouseFlag)
  local NPCInstanceID = self.ParentSubModule:GetNPCInstanceIDByInteractingObjectID(self.ActiveBeInteractorInstanceID)
  if not bOpenUI then
    _SP.WorldStateSystem:LeaveState(UE.EWorldState.EWS_Interactive)
    self.OnInteractiveStateChange:Broadcast(false, NPCInstanceID)
    _SP.Logger.Log("s_CSM_InteractiveSystem:FinishInteractive LeaveState(EWS_Interactive) immediate")
  elseif nil ~= self.SustemFunctionControllerHandle then
    self.SustemFunctionControllerHandle:RegisterOnSystemFunctionSwitchFinish(self, self.OnSystemFunctionSwitchFinish, NPCInstanceID)
    _SP.Logger.Log("s_CSM_InteractiveSystem:FinishInteractive bOpenUI=true, deferred LeaveState via OnSystemFunctionSwitchFinish")
  else
    _SP.Logger.LogWarn("s_CSM_InteractiveSystem:FinishInteractive bOpenUI=true but SustemFunctionControllerHandle is nil")
  end
  if self.PreInteractivePipeline then
    self.PreInteractivePipeline:Reset()
  else
    _SP.Logger.LogError("s_CSM_InteractiveSystem:FinishInteractive PreInteractivePipeline is nil")
  end
  for _, task in ipairs(self.GuardList) do
    if task.OnFinish then
      task:OnFinish()
    end
  end
  self.GuardList = {}
  if self.PendingChangeMainRoleTask then
    self.PendingChangeMainRoleTask.OnFinishedCallback = nil
    self.PendingChangeMainRoleTask:OnFinish()
    self.PendingChangeMainRoleTask = nil
  end
  self.PendingEnterParams = nil
  self.ActiveBeInteractorInstanceID = nil
  self.InteractorState = nil
  self.InteractiveState = s_CSM_InteractiveSystem.EInteractiveState.None
  self.bPreImmediatesExecuted = false
  self.bHideMouseAllTime = false
  self:_ReevaluateAllUIActions()
  if nil ~= next(self.InteractiveActionItemMapping) and nil == self.CoreTickHandle then
    self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnCoreFastTick)
  end
  _SP.Logger.Log("s_CSM_InteractiveSystem:FinishInteractive done, state cleared")
end

function s_CSM_InteractiveSystem:AddOrReplaceRestoreFacingTask(InteractingObjectInstanceID)
  local NPCConfig = self.ParentSubModule.SubModuleConfig.FunctionalNPCConfig
  if type(NPCConfig and NPCConfig.NPCRestoreRotateDistance) ~= "number" or NPCConfig.NPCRestoreRotateDistance <= 0 then
    _SP.Logger.LogFormat("s_CSM_InteractiveSystem CREATE_SKIPPED_CONFIG_DISABLED InstanceID=%s RestoreDistance=%s", tostring(InteractingObjectInstanceID), tostring(NPCConfig and NPCConfig.NPCRestoreRotateDistance))
    return
  end
  local FuncNpcCommonFunctionSystem = self:GetSubModuleOtherSystem("FuncNpcCommonFunctionSystem")
  local FunctionalNPCSystem = self:GetSubModuleOtherSystem("FunctionalNPC")
  local NPCID = FuncNpcCommonFunctionSystem and FuncNpcCommonFunctionSystem.InteractingObjectIDToInstanceID[InteractingObjectInstanceID]
  local NPCData = NPCID and FunctionalNPCSystem and (FunctionalNPCSystem.RawFunctionalNPCTable[NPCID] or FunctionalNPCSystem.ExtraFunctionalNPCList[NPCID])
  if not (NPCData and NPCData.Position) or not NPCData.Rotation then
    _SP.Logger.LogWarn("s_CSM_InteractiveSystem CREATE_FAILED_NPC_DATA InstanceID=%s NPCID=%s", tostring(InteractingObjectInstanceID), tostring(NPCID))
    return
  end
  local OldTask = self.RestoreFacingTasks[InteractingObjectInstanceID]
  if OldTask then
    _SP.Logger.LogFormat("s_CSM_InteractiveSystem TASK_REPLACED InstanceID=%s OldState=%s", tostring(InteractingObjectInstanceID), tostring(OldTask.State))
    OldTask:OnFinish()
    self.RestoreFacingTasks[InteractingObjectInstanceID] = nil
  end
  local Task = RestoreNPCFacingTask.New(self, nil)
  Task.InteractingObjectInstanceID = InteractingObjectInstanceID
  Task.InitialLocation = NPCData.Position
  Task.InitialYaw = NPCData.Rotation.yaw
  Task:OnStart()
  if not Task:IsFinished() then
    self.RestoreFacingTasks[InteractingObjectInstanceID] = Task
    _SP.Logger.LogFormat("s_CSM_InteractiveSystem TASK_ADDED InstanceID=%s NPCID=%s InitialYaw=%s", tostring(InteractingObjectInstanceID), tostring(NPCID), tostring(Task.InitialYaw))
    self:RefreshRestoreFacingTransformUpdate()
  end
end

function s_CSM_InteractiveSystem:RefreshRestoreFacingTransformUpdate()
  local bHasWaitingTask = false
  for _, Task in pairs(self.RestoreFacingTasks) do
    if Task.State ~= RestoreNPCFacingTask.EState.Restoring then
      bHasWaitingTask = true
      break
    end
  end
  if bHasWaitingTask then
    if _SP.NetWork:IsNetMode() then
      if not self.RestoreFacingTransformUpdateHandle then
        local WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
        if WorldRegionModule then
          self.RestoreFacingTransformUpdateHandle = WorldRegionModule:RegisterCharacterTransformUpdate(self, self.OnCharacterTransformUpdate)
        end
        if self.RestoreFacingTransformUpdateHandle then
          _SP.Logger.LogFormat("s_CSM_InteractiveSystem TRANSFORM_LISTENER_REGISTERED Handle=%s", tostring(self.RestoreFacingTransformUpdateHandle))
        else
          _SP.Logger.LogWarn("s_CSM_InteractiveSystem TRANSFORM_LISTENER_REGISTER_FAILED")
        end
      end
    elseif not self.RestoreFacingTransformTickHandle then
      self.RestoreFacingTransformTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnRestoreFacingTransformTick)
      _SP.Logger.LogFormat("s_CSM_InteractiveSystem TRANSFORM_TICK_REGISTERED Handle=%s", tostring(self.RestoreFacingTransformTickHandle))
    end
    return
  end
  if self.RestoreFacingTransformUpdateHandle then
    _SP.Logger.LogFormat("s_CSM_InteractiveSystem TRANSFORM_LISTENER_UNREGISTERED Handle=%s", tostring(self.RestoreFacingTransformUpdateHandle))
    local WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
    if WorldRegionModule then
      WorldRegionModule:UnregisterCharacterTransformUpdate(self.RestoreFacingTransformUpdateHandle)
    end
    self.RestoreFacingTransformUpdateHandle = nil
  end
  if self.RestoreFacingTransformTickHandle then
    _SP.Logger.LogFormat("s_CSM_InteractiveSystem TRANSFORM_TICK_UNREGISTERED Handle=%s", tostring(self.RestoreFacingTransformTickHandle))
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.RestoreFacingTransformTickHandle)
    self.RestoreFacingTransformTickHandle = nil
  end
end

function s_CSM_InteractiveSystem:OnRestoreFacingTransformTick(DeltaTime)
  local RoleManager = self.ParentSubModule.MainModule.SubModules.RoleManager
  local CharacterTransform = RoleManager and RoleManager:GetCharacterTransform()
  if CharacterTransform then
    self:OnCharacterTransformUpdate(CharacterTransform)
  end
end

function s_CSM_InteractiveSystem:OnCharacterTransformUpdate(InTransform)
  self.LastCharacterTransform = InTransform
  local bHasWaitingTask = false
  local bHasRestoringTask = false
  for InstanceID, Task in pairs(self.RestoreFacingTasks) do
    if Task.State == RestoreNPCFacingTask.EState.WaitingForLeave then
      Task:OnInteractiveFinished(InTransform)
    end
    if Task:IsFinished() then
      Task:OnFinish()
      self.RestoreFacingTasks[InstanceID] = nil
    elseif Task.State == RestoreNPCFacingTask.EState.Restoring then
      bHasRestoringTask = true
    else
      bHasWaitingTask = true
    end
  end
  if not bHasWaitingTask then
    self:RefreshRestoreFacingTransformUpdate()
  end
  if bHasRestoringTask and not self.CoreTickHandle then
    self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnCoreFastTick)
  end
end

function s_CSM_InteractiveSystem:DectivateInteractiveCamera()
  local FuncNpcCommonFunctionSystem = self:GetSubModuleOtherSystem("FuncNpcCommonFunctionSystem")
  if not FuncNpcCommonFunctionSystem then
    _SP.Logger.LogError("s_CSM_InteractiveSystem:DectivateInteractiveCamera FuncNpcCommonFunctionSystem is nil")
    return
  end
  local Param, InteractingObjectHandle = FuncNpcCommonFunctionSystem:GetPreInteractiveFuncInfo(self.ActiveBeInteractorInstanceID, "MoveCamera")
  if nil == Param or false == Param or Param <= 0 or not InteractingObjectHandle then
    return false
  end
  if not self.InteractingObjectSubModule then
    _SP.Logger.LogError("s_CSM_InteractiveSystem:DectivateInteractiveCamera InteractingObjectSubModule is nil")
    return false
  end
  local NPCConfig = FuncNpcCommonFunctionSystem.ParentSubModule.SubModuleConfig.FunctionalNPCConfig
  if not NPCConfig then
    _SP.Logger.LogError("s_CSM_InteractiveSystem:DectivateInteractiveCamera NPCConfig is nil, mark instant finish")
    return
  end
  self.InteractingObjectSubModule:DeactivateInteractingObjectDialogueCamera(self.ActiveBeInteractorInstanceID, NPCConfig.ScenarioDitherRadius)
  _SP.Logger.Log("s_CSM_InteractiveSystem:DectivateInteractiveCamera done")
end

function s_CSM_InteractiveSystem:DeActiveClientCharacterTeam()
  local FuncNpcCommonFunctionSystem = self:GetSubModuleOtherSystem("FuncNpcCommonFunctionSystem")
  if not FuncNpcCommonFunctionSystem then
    _SP.Logger.LogError("s_CSM_InteractiveSystem:DeActiveClientCharacterTeam FuncNpcCommonFunctionSystem is nil")
    return
  end
  local Param, InteractingObjectHandle = FuncNpcCommonFunctionSystem:GetPreInteractiveFuncInfo(self.ActiveBeInteractorInstanceID, "ChangeMainRole")
  if nil == Param or false == Param or Param <= 0 or not InteractingObjectHandle then
    return false
  end
  local RoleManagerModule = _SP.ModuleManager:GetSubModule("RoleManager")
  if not RoleManagerModule then
    _SP.Logger.LogError("s_CSM_InteractiveSystem:DeActiveClientCharacterTeam RoleManagerModule is nil")
    return false
  end
  local Result = RoleManagerModule:TrySwitchOutProtagonist()
  _SP.Logger.LogFormat("s_CSM_InteractiveSystem:DeActiveClientCharacterTeam TrySwitchOutProtagonist Result=%s", tostring(Result))
  FuncNpcCommonFunctionSystem:RefreshLookAt()
  return Result
end

function s_CSM_InteractiveSystem:RestoreInteractiveBubble()
  local NPCDialogueBubbleSystem = self:GetSubModuleOtherSystem("NPCDialogueBubbleSystem")
  if not NPCDialogueBubbleSystem then
    _SP.Logger.LogWarn("s_CSM_InteractiveSystem:RestoreInteractiveBubble NPCDialogueBubbleSystem is nil")
    return
  end
  NPCDialogueBubbleSystem:SetGloballyHidden(false)
  _SP.Logger.Log("s_CSM_InteractiveSystem:RestoreInteractiveBubble SetGloballyHidden(false)")
end

function s_CSM_InteractiveSystem:TryHideBubble()
  local FuncNpcCommonFunctionSystem = self:GetSubModuleOtherSystem("FuncNpcCommonFunctionSystem")
  if not FuncNpcCommonFunctionSystem then
    _SP.Logger.LogWarn("s_CSM_InteractiveSystem:TryHideBubble FuncNpcCommonFunctionSystem is nil, skip")
    return
  end
  local Param, _ = FuncNpcCommonFunctionSystem:GetPreInteractiveFuncInfo(self.ActiveBeInteractorInstanceID, "HideBubble")
  if nil == Param or false == Param or Param <= 0 then
    return
  end
  local NPCDialogueBubbleSystem = self:GetSubModuleOtherSystem("NPCDialogueBubbleSystem")
  if not NPCDialogueBubbleSystem then
    _SP.Logger.LogWarn("s_CSM_InteractiveSystem:TryHideBubble NPCDialogueBubbleSystem is nil, skip")
    return
  end
  NPCDialogueBubbleSystem:SetGloballyHidden(true)
  _SP.Logger.LogFormat("s_CSM_InteractiveSystem:TryHideBubble SetGloballyHidden(true), Param=%s", tostring(Param))
end

function s_CSM_InteractiveSystem:ExecutePreInteractiveImmediates()
  _SP.Logger.Log("s_CSM_InteractiveSystem:ExecutePreInteractiveImmediates")
  self:TryHideBubble()
end

function s_CSM_InteractiveSystem:InInteractive()
  return self.InteractiveState == s_CSM_InteractiveSystem.EInteractiveState.InInteractive or self.InteractiveState == s_CSM_InteractiveSystem.EInteractiveState.InPreInteractive or self.InteractiveState == s_CSM_InteractiveSystem.EInteractiveState.InGurdState or self.InteractiveState == s_CSM_InteractiveSystem.EInteractiveState.InTrapInteractive
end

function s_CSM_InteractiveSystem:InTrapInteractive()
  return self.InteractiveState == s_CSM_InteractiveSystem.EInteractiveState.InTrapInteractive
end

function s_CSM_InteractiveSystem:TryFinishInteractiveOnConditionInvalid(InstanceID)
  if self.InteractiveState ~= s_CSM_InteractiveSystem.EInteractiveState.InInteractive then
    return false
  end
  if self.ActiveBeInteractorInstanceID ~= InstanceID then
    return false
  end
  _SP.Logger.LogFormat("s_CSM_InteractiveSystem:TryFinishInteractiveOnConditionInvalid abort InstanceID=%s", tostring(InstanceID))
  self:FinishInteractiveAtOne(InstanceID)
  return true
end

function s_CSM_InteractiveSystem:RegisterInteractiveAction(RegisterData)
  if self.InteractiveState == s_CSM_InteractiveSystem.EInteractiveState.InInteractive and self.bHideMouseAllTime ~= true then
    _SP.SPUtil.ShowMouseCursor(true, self.MouseFlag)
  end
  local InteractiveHandle = self:GenerateNextHandle()
  local ActionItem = {}
  ActionItem.RegisterData = RegisterData
  if self:CheckCanInteractive(RegisterData) and RegisterData.ActionShowNameID > 0 then
    ActionItem.UIActionID = self.UIActionSystem:RegisterUIAction(RegisterData.InteractingInstanceID, RegisterData.ActionShowNameID, RegisterData.ActionIcon, RegisterData.ShowPriority, self, self.ProcessInteractive, InteractiveHandle)
  end
  assert(self.InteractiveActionItemMapping[InteractiveHandle] == nil)
  self.InteractiveActionItemMapping[InteractiveHandle] = ActionItem
  _SP.Logger.LogFormat("s_CSM_InteractiveSystem:RegisterInteractiveAction, interactive handle:%d", InteractiveHandle)
  if nil == self.CoreTickHandle and self.InteractiveState == s_CSM_InteractiveSystem.EInteractiveState.None then
    self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnCoreFastTick)
  end
  return InteractiveHandle
end

function s_CSM_InteractiveSystem:UnregisterInteractiveAction(InteractiveHandle)
  local ActionItem = self.InteractiveActionItemMapping[InteractiveHandle]
  _SP.Logger.Log(string.format("UnregisterInteractiveAction:UnRegister1, %s", tostring(InteractiveHandle)))
  if not ActionItem then
    return
  end
  _SP.Logger.Log(string.format("UnregisterInteractiveAction:UnRegister2, %s", tostring(InteractiveHandle)))
  if ActionItem.UIActionID ~= nil then
    _SP.Logger.Log(string.format("UnregisterInteractiveAction:UnRegister3, %s", tostring(InteractiveHandle)))
    self.UIActionSystem:UnRegisterUIAction(ActionItem.RegisterData.InteractingInstanceID, ActionItem.UIActionID)
    ActionItem.UIActionID = nil
  end
  self.InteractiveActionItemMapping[InteractiveHandle] = nil
  _SP.Logger.LogFormat("s_CSM_InteractiveSystem:UnregisterInteractiveAction, interactive handle:%d", InteractiveHandle)
  self:_CheckAutoUnregisterTick()
end

function s_CSM_InteractiveSystem:GenerateNextHandle()
  s_CSM_InteractiveSystem.GNextInteractiveHandle = s_CSM_InteractiveSystem.GNextInteractiveHandle + 1
  return s_CSM_InteractiveSystem.GNextInteractiveHandle
end

function s_CSM_InteractiveSystem:CheckCanInteractive(RegisterData)
  local State = self.InteractiveState
  if State == s_CSM_InteractiveSystem.EInteractiveState.None then
    return true
  end
  if State == s_CSM_InteractiveSystem.EInteractiveState.InPreInteractive or State == s_CSM_InteractiveSystem.EInteractiveState.InGurdState then
    return false
  end
  return RegisterData.InteractingInstanceID == self.ActiveBeInteractorInstanceID
end

function s_CSM_InteractiveSystem:_ReevaluateAllUIActions()
  for InteractiveHandle, ActionItem in pairs(self.InteractiveActionItemMapping) do
    local RegisterData = ActionItem.RegisterData
    local bShouldShow = self:CheckCanInteractive(RegisterData) and RegisterData.ActionShowNameID > 0
    if bShouldShow and ActionItem.UIActionID == nil then
      ActionItem.UIActionID = self.UIActionSystem:RegisterUIAction(RegisterData.InteractingInstanceID, RegisterData.ActionShowNameID, RegisterData.ActionIcon, RegisterData.ShowPriority, self, self.ProcessInteractive, InteractiveHandle)
    elseif not bShouldShow and ActionItem.UIActionID ~= nil then
      self.UIActionSystem:UnRegisterUIAction(RegisterData.InteractingInstanceID, ActionItem.UIActionID)
      ActionItem.UIActionID = nil
    end
  end
end

function s_CSM_InteractiveSystem:SetHideUIActionForce(bHide)
  for InteractiveHandle, ActionItem in pairs(self.InteractiveActionItemMapping) do
    local RegisterData = ActionItem.RegisterData
    if bHide and ActionItem.UIActionID ~= nil then
      self.UIActionSystem:UnRegisterUIAction(RegisterData.InteractingInstanceID, ActionItem.UIActionID)
      ActionItem.UIActionID = nil
    elseif ActionItem.UIActionID == nil then
      ActionItem.UIActionID = self.UIActionSystem:RegisterUIAction(RegisterData.InteractingInstanceID, RegisterData.ActionShowNameID, RegisterData.ActionIcon, RegisterData.ShowPriority, self, self.ProcessInteractive, InteractiveHandle)
    end
  end
end

function s_CSM_InteractiveSystem:ProcessInteractive(InteractiveHandle)
  local ActionItem = self.InteractiveActionItemMapping[InteractiveHandle]
  local bEnableEnterInteraction = ActionItem and ActionItem.RegisterData.bOpenHorseInteraction == true
  local RoleManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  if not RoleManager then
    _SP.Logger.LogWarn("s_CSM_InteractiveSystem:ProcessInteractive RoleManager is nil")
    return false
  end
  if not (bEnableEnterInteraction or self.bEnableEnterInteractive) or RoleManager:Vr_IsFalling() then
    if self:GetOtherSubModule("Popup") then
      self:GetOtherSubModule("Popup"):GetSubModuleSystem("PopupSystem"):ShowToastWidgetByID(1831500016)
    else
      _SP.Logger.LogWarn("SM_MidUpPop_AdventureLevel:ErrorCodeHandle self:GetOtherSubModule(Popup) is nil")
    end
    _SP.Logger.Log("s_CSM_InteractiveSystem:ProcessInteractive not self.bEnableEnterInteractive")
    return false
  end
  _SP.Logger.LogFormat("s_CSM_InteractiveSystem:ProcessInteractive")
  if ActionItem then
    pcall(ActionItem.RegisterData.InteractCallback, ActionItem.RegisterData.LuaObj)
    _SP.Logger.LogFormat("s_CSM_InteractiveSystem:ProcessInteractive return true")
    return true
  else
    _SP.Logger.LogError("s_CSM_InteractiveSystem:ProcessInteractive, empty action item, interactive handle:%d", InteractiveHandle)
  end
  return false
end

function s_CSM_InteractiveSystem:_TryExitInteract()
  if not (self.ParentSubModule and self.ParentSubModule.MainModule) or not self.ParentSubModule.MainModule.SubModules then
    _SP.Logger.LogWarn("s_CSM_InteractiveSystem:_TryExitInteract ParentSubModule/MainModule/SubModules is nil")
    return
  end
  local RoleManager = self.ParentSubModule.MainModule.SubModules.RoleManager
  if not RoleManager then
    _SP.Logger.LogWarn("s_CSM_InteractiveSystem:_TryExitInteract RoleManager not found")
    return
  end
  if RoleManager:GetRoleOuterState() ~= UE.ESPRoleState.Interact then
    _SP.Logger.Log("s_CSM_InteractiveSystem:_TryExitInteract no Interact state")
    return
  end
  local bOk = RoleManager:ExitInteract()
  if not bOk then
    _SP.Logger.LogWarn("s_CSM_InteractiveSystem:_TryExitInteract ExitInteract returned false")
  else
    _SP.Logger.Log("s_CSM_InteractiveSystem:_TryExitInteract ExitInteract ok")
  end
end

function s_CSM_InteractiveSystem:TrackDataReport_NPCInteraction(FunctionType, InteractingObjectInstanceID, NPCInstanceID)
  local FuncNpcCommonFunctionSystem = self:GetSubModuleOtherSystem("FuncNpcCommonFunctionSystem")
  local TemplateID = FuncNpcCommonFunctionSystem and FuncNpcCommonFunctionSystem:GetTemplateIDByInteractingObjectID(InteractingObjectInstanceID) or 0
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.npc_type = tostring(FunctionTypeToNPCType[FunctionType] or 5)
  event_data.npc_id = tostring(TemplateID)
  event_data.npc_entity_id = tostring(NPCInstanceID or 0)
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.User_Event, config.CategoryType.Npc, config.SubCategoryType.Npc_Interaction, event_data)
end

function s_CSM_InteractiveSystem:InvokeInteractive(Type, Param1, Param2, InteractingObjectInstanceID, NPCInstanceID)
  if self.InteractiveProcessor == nil then
    _SP.Logger.LogError("s_CSM_InteractiveSystem:InvokeInteractive InteractiveProcessor is nil")
    return true, false
  end
  return self.InteractiveProcessor:Dispatch(Type, Param1, Param2, InteractingObjectInstanceID, self:InInteractive(), NPCInstanceID)
end

function s_CSM_InteractiveSystem:InvokeAndFinishInteractive(Type, Param1, Param2, InteractingObjectInstanceID, NPCInstanceID)
  _SP.Logger.LogFormat("s_CSM_InteractiveSystem:InvokeAndFinishInteractive enter Type=%s InstanceID=%s  NPCInstanceID=%s", tostring(Type), tostring(InteractingObjectInstanceID), tostring(NPCInstanceID))
  self:TrackDataReport_NPCInteraction(Type, InteractingObjectInstanceID, NPCInstanceID)
  self:_TryExitInteract()
  local bSync, bOpenUI = self:InvokeInteractive(Type, Param1, Param2, InteractingObjectInstanceID, NPCInstanceID)
  if nil == bSync then
    _SP.Logger.LogError("s_CSM_InteractiveSystem:InvokeAndFinishInteractive bSync is nil")
    return
  end
  _SP.Logger.LogFormat("s_CSM_InteractiveSystem:InvokeAndFinishInteractive dispatched, bSync=%s bOpenUI=%s", tostring(bSync), tostring(bOpenUI))
  if bSync then
    self:FinishInteractive(InteractingObjectInstanceID, bOpenUI)
  end
end

function s_CSM_InteractiveSystem:FinishInteractiveAtOne(InstanceID, bOpenUI)
  if self.ActiveBeInteractorInstanceID ~= InstanceID and self.InteractiveState == s_CSM_InteractiveSystem.EInteractiveState.None then
    return
  end
  _SP.Logger.LogFormat("s_CSM_InteractiveSystem:FinishInteractiveAtOne enter InstanceID=%s bOpenUI=%s", tostring(InstanceID), tostring(bOpenUI))
  self:FinishInteractive(InstanceID, bOpenUI)
end

function s_CSM_InteractiveSystem:InvokePreloadInteractive(Type, Param1, Param2)
  self.InteractiveProcessor:InvokePreloadInteractive(Type, Param1, Param2)
end

function s_CSM_InteractiveSystem:InvokeUnloadInteractive(Type, Param1, Param2)
  self.InteractiveProcessor:InvokeUnloadInteractive(Type, Param1, Param2)
end

function s_CSM_InteractiveSystem:SetHideMouseAllTime(bEnable)
  _SP.Logger.LogFormat("s_CSM_InteractiveSystem:SetHideMouseAllTime %s", tostring(bEnable))
  self.bHideMouseAllTime = bEnable
end

function s_CSM_InteractiveSystem:SetMouseShowState(bShow)
  _SP.SPUtil.ShowMouseCursor(bShow, self.MouseFlag)
end

function s_CSM_InteractiveSystem:OnEnterTrapInteractive(TrapInstID, TrapLocation, WaitPlayerCaptureAnimTime, WaitPlayerExitCaptureAnimTime)
  local RoleManager = self.ParentSubModule.MainModule.SubModules.RoleManager
  if not RoleManager then
    _SP.Logger.LogWarn("s_CSM_InteractiveSystem:OnEnterTrapInteractive not RoleManager")
    return
  end
  if not RoleManager:EnterInteract() then
    _SP.Logger.LogWarn("s_CSM_InteractiveSystem:OnEnterTrapInteractive RoleManager EnterInteract refused, lock role State fail")
  end
  self.InteractiveState = s_CSM_InteractiveSystem.EInteractiveState.InTrapInteractive
  self:NotifyPlayCaptureTrapAnim(TrapInstID, TrapLocation)
  self.CaptureTrapRemainingTime = WaitPlayerCaptureAnimTime
  self.ExitCaptureAnimRemainingTime = WaitPlayerExitCaptureAnimTime
  if not self.CoreTickHandle then
    self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnCoreFastTick)
  end
end

function s_CSM_InteractiveSystem:NotifyPlayCaptureTrapAnim(InTrapInstID, InTrapLocation)
  local RoleManager = self:GetOtherSubModule("RoleManager")
  if nil ~= RoleManager then
    RoleManager:RequestCaptureFocus(InTrapInstID, 0, 0.2, InTrapLocation)
  end
end

function s_CSM_InteractiveSystem:NotifyPlayExitCaptureAnim()
  local RoleManager = self:GetOtherSubModule("RoleManager")
  if nil ~= RoleManager then
    RoleManager:ExitCaptureFocus()
  end
end

function s_CSM_InteractiveSystem:TickProcessTrapExtra(DeltaTime)
  if self.CaptureTrapRemainingTime and self.CaptureTrapRemainingTime > 0 then
    self.CaptureTrapRemainingTime = self.CaptureTrapRemainingTime - DeltaTime
    if self.CaptureTrapRemainingTime <= 0 then
      self:NotifyPlayExitCaptureAnim()
    end
  else
    if self.ExitCaptureAnimRemainingTime and self.ExitCaptureAnimRemainingTime > 0 then
      self.ExitCaptureAnimRemainingTime = self.ExitCaptureAnimRemainingTime - DeltaTime
    end
    if not self.ExitCaptureAnimRemainingTime or self.ExitCaptureAnimRemainingTime <= 0 then
      self:_TryExitInteract()
      self.InteractiveState = s_CSM_InteractiveSystem.EInteractiveState.None
    end
  end
end

return s_CSM_InteractiveSystem
