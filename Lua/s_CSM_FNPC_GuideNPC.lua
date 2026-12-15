local s_CSM_FNPC_GuideNPC = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
s_CSM_FNPC_GuideNPC.InteractingObjectState = {
  Default = -1,
  Interactable = 1,
  UnInteractable = 2
}
s_CSM_FNPC_GuideNPC.Event = {
  SetInteractable = "LogicEvent_Interactable",
  SetUnInteractable = "LogicEvent_UnInteractable"
}

function s_CSM_FNPC_GuideNPC:OnConstruct()
  _SP.Logger.Log(string.format("s_CSM_FNPC_GuideNPC:OnConstruct"))
  self.FunctionalNPCType = _SP.DataManager.DataEnumTypeConfig.FunctionalNPCType.GuideNPC
  self.SaveID = _SP.DataManager.DataEnumTypeConfig.ECustomSettingID.GuideNPC
  self.TaskType = _SP.DataManager.DataEnumTypeConfig.EGameTaskType.QuestMain
  self.MapTagType = 1
  self.CurrentNPCs = {}
  self.InstancePool = {}
  self.TrackingTaskID = -1
  self.PendingTasks = {}
  self.AllTasks = {}
  self.TickAccumulator = 0
  self.TickInterval = 0.2
  self.WaitingRealTaskID = -1
  self.OnFunctionalNPCStateChangeHandle = self.ParentSubModule:RegisterFunctionalNPCStateChange(self.FunctionalNPCType, self, self.OnGuideNPCStateChange)
  self.OnWorldStateChangeHandle = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnWorldStateChange)
  self.OnCustomSettingChangedHandle = _SP.GameSettingSystem:RegisterGameCustomSettingChangedDelegate(self, self.OnCustomSettingChanged)
  self.OnTaskActivateHandle = nil
  self.TemplateDataTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_GuideNPCTable)
  self.FunctionalNPCTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_FunctionalNPCTable)
  self.GuideNPCTaskTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_GuideNPCTaskTable)
end

function s_CSM_FNPC_GuideNPC:OnInitialize()
  _SP.Logger.Log(string.format("s_CSM_FNPC_GuideNPC:OnInitialize"))
  self.CharacterInfo = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  self:CreateObjectPool()
  self:LoadTasks()
  self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  local FuncNpcInfoSystem = self:GetSubModuleOtherSystem("FuncNpcInfoSystem")
  if nil ~= FuncNpcInfoSystem then
    FuncNpcInfoSystem:RegisterGetNPCInfoDelegates(self.FunctionalNPCType, self, self.GetNPCInfoID)
  end
end

function s_CSM_FNPC_GuideNPC:OnActive()
  _SP.Logger.Log(string.format("s_CSM_FNPC_GuideNPC:OnActive"))
  if _SP.GameSettingSystem:IsInitCustomUserSetting() then
    self:LoadSavedTrackingTask()
  end
  if -1 ~= self.TrackingTaskID then
    self:StartTrackingTask(self.TrackingTaskID)
  else
  end
end

function s_CSM_FNPC_GuideNPC:OnUnInitialize()
  _SP.Logger.Log(string.format("s_CSM_FNPC_GuideNPC:OnUnInitialize"))
  if self.OnFunctionalNPCStateChangeHandle ~= nil then
    self.ParentSubModule:UnregisterFunctionalNPCStateChange(self.FunctionalNPCType, self.OnFunctionalNPCStateChangeHandle)
    self.OnFunctionalNPCStateChangeHandle = nil
  end
  if nil ~= self.OnWorldStateChangeHandle then
    _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.OnWorldStateChangeHandle)
    self.OnWorldStateChangeHandle = nil
  end
  if nil ~= self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
  if nil ~= self.OnCustomSettingChangedHandle then
    _SP.GameSettingSystem:UnRegisterGameCustomSettingChangedDelegate(self.OnCustomSettingChangedHandle)
    self.OnCustomSettingChangedHandle = nil
  end
  if nil ~= self.OnTaskActivateHandle then
    self:GetTaskSubModule():UnregisterTaskActivateDelegate(self.OnTaskActivateHandle)
    self.OnTaskActivateHandle = nil
  end
  self.InstancePool = {}
  self.TrackingTaskID = -1
  self.WaitingRealTaskID = -1
end

function s_CSM_FNPC_GuideNPC:SetGlobalPause(bIsPause)
  self.bGlobalPaused = bIsPause
end

function s_CSM_FNPC_GuideNPC:OnCoreTick(DeltaTime)
  if self.bGlobalPaused then
    return
  end
  self.TickAccumulator = self.TickAccumulator + DeltaTime
  if self.TickAccumulator < self.TickInterval then
    return
  end
  self.TickAccumulator = 0
  local PlayerLocation = _SP.BaseType.FVector:new(0, 0, 0)
  if self.CharacterInfo ~= nil then
    local bSuccess, Transform = self.CharacterInfo:GetCurrentCharacterTransform()
    if bSuccess then
      PlayerLocation = Transform.Translation
    end
  end
  for TaskID in pairs(self.PendingTasks) do
    self:CheckPlayerInTaskScope(PlayerLocation, TaskID)
  end
end

function s_CSM_FNPC_GuideNPC:LoadGuideNPCInstance(NPCData)
  local TemplateData = self.TemplateDataTable[NPCData.TemplateID]
  if nil == TemplateData then
    _SP.Logger.LogWarn(string.format("s_CSM_FNPC_GuideNPC:LoadGuideNPCInstance, C_GuideNPCTemplate[%d] is nil", NPCData.TemplateID))
    return
  end
  local NPCInstance = self:GetObjectFromPool()
  NPCInstance:OnConstruct_Base(self, NPCData.ID, NPCData, TemplateData)
  NPCInstance:Construct(TemplateData)
  return NPCInstance
end

function s_CSM_FNPC_GuideNPC:UnLoadGuideNPCInstance(NPCData)
  local NPCInstance = self.CurrentNPCs[NPCData.ID]
  if nil ~= NPCInstance then
    NPCInstance:Destroy()
    self:ReturnObjectToPool(NPCInstance)
    self.CurrentNPCs[NPCData.ID] = nil
    _SP.Logger.Log(string.format("s_CSM_FNPC_GuideNPC:UnLoadGuideNPCInstance, ID:%d", NPCData.ID))
  else
    _SP.Logger.LogWarn(string.format("s_CSM_FNPC_GuideNPC:UnLoadGuideNPCInstance, invalid ID, ID:%d", NPCData.ID))
  end
end

function s_CSM_FNPC_GuideNPC:GetNavigationModule()
  if self.NavigationModule ~= nil then
    return self.NavigationModule
  end
  self.NavigationModule = _SP.ModuleManager:GetSubModule("NavigationSubModule")
  if self.NavigationModule == nil then
    _SP.Logger.LogWarn(string.format("s_CSM_FNPC_GuideNPC:GetNavigationModule, NavigationSubModule is nil"))
  end
  return self.NavigationModule
end

function s_CSM_FNPC_GuideNPC:GetTaskSubModule()
  if self.TaskModule ~= nil then
    return self.TaskModule
  end
  self.TaskModule = _SP.ModuleManager:GetSubModule("GameTaskSystem")
  if self.TaskModule == nil then
    _SP.Logger.LogWarn(string.format("s_CSM_FNPC_GuideNPC:GetTaskSubModule, GameTaskSystem is nil"))
  else
    return self.TaskModule
  end
end

function s_CSM_FNPC_GuideNPC:StartTrackingTask(TaskID)
  _SP.Logger.Log(string.format("s_CSM_FNPC_GuideNPC:StartTrackingTask, TaskID:%d", TaskID))
  self.TrackingTaskID = TaskID
  self:SaveTrackingTask()
  self:SetTrackingNavigation()
  self:UpdateNPCInstanceState()
end

function s_CSM_FNPC_GuideNPC:StopTrackingTask()
  _SP.Logger.Log(string.format("s_CSM_FNPC_GuideNPC:StopTrackingTask"))
  self:ClearTrackingNavigation()
  self.TrackingTaskID = -1
  self:SaveTrackingTask()
  self:UpdateNPCInstanceState()
end

function s_CSM_FNPC_GuideNPC:ActivateTask(TaskID)
  local RealTaskID = self.AllTasks[TaskID].RealTaskID
  if nil ~= RealTaskID then
    self.WaitingRealTaskID = RealTaskID
    if nil == self.OnTaskActivateHandle then
      self.OnTaskActivateHandle = self:GetTaskSubModule():RegisterTaskActivateDelegate(self, self.OnTaskActivated)
    end
    self:GetTaskSubModule():RequestActivateTask(self.TaskType, RealTaskID)
    _SP.Logger.Log(string.format("s_CSM_FNPC_GuideNPC:ActivateTask, TaskID:%d, RealTaskID:%d", TaskID, RealTaskID))
  else
    _SP.Logger.Log(string.format("s_CSM_FNPC_GuideNPC:ActivateTask, RealTaskID is nil, TaskID:%d", TaskID))
  end
end

function s_CSM_FNPC_GuideNPC:LoadTasks()
  _SP.Logger.Log(string.format("s_CSM_FNPC_GuideNPC:LoadTasks"))
  if self.FunctionalNPCTable == nil or nil == self.TemplateDataTable or nil == self.GuideNPCTaskTable then
    _SP.Logger.LogWarn(string.format("s_CSM_FNPC_GuideNPC:LoadTasks, invalid DataTable"))
    return
  end
  local WorldRegionModule = _SP.ModuleManager:GetSubModule("WorldRegionModule")
  local CurrentMapID = 0
  if WorldRegionModule then
    CurrentMapID = WorldRegionModule:GetCurrentMapID()
  else
    _SP.Logger.LogWarn(string.format("s_CSM_FNPC_GuideNPC:LoadTasks, WorldRegionModule is nil"))
    return
  end
  for _, FunctionalNPCData in pairs(self.FunctionalNPCTable) do
    if FunctionalNPCData.Type == _SP.DataManager.DataEnumTypeConfig.FunctionalNPCType.GuideNPC and nil ~= self.TemplateDataTable[FunctionalNPCData.TemplateID] and FunctionalNPCData.MapID == CurrentMapID then
      local TemplateData = self.TemplateDataTable[FunctionalNPCData.TemplateID]
      for _, TaskID in pairs(TemplateData.Tasks) do
        if nil ~= self.GuideNPCTaskTable[TaskID] and nil ~= self.GuideNPCTaskTable[TaskID].Position and nil ~= self.GuideNPCTaskTable[TaskID].Radius then
          self.AllTasks[TaskID] = self.GuideNPCTaskTable[TaskID]
          local bActivated = self:GetTaskSubModule():IsTaskActivate(self.TaskType, self.GuideNPCTaskTable[TaskID].RealTaskID)
          if not bActivated then
            self.PendingTasks[TaskID] = self.GuideNPCTaskTable[TaskID]
            _SP.Logger.Log(string.format("s_CSM_FNPC_GuideNPC:LoadTasks, add pending task,TaskID:%d", TaskID))
          end
        else
          _SP.Logger.LogWarn(string.format("s_CSM_FNPC_GuideNPC:LoadTasks, please check task:[%d] datatable", TaskID))
        end
      end
    end
  end
end

function s_CSM_FNPC_GuideNPC:CheckPlayerInTaskScope(PlayerLocation, TaskID)
  local PlayerLocX = PlayerLocation.x
  local PlayerLocY = PlayerLocation.y
  local PlayerLocZ = PlayerLocation.z
  local Dx = PlayerLocX - self.AllTasks[TaskID].Position.x
  local Dy = PlayerLocY - self.AllTasks[TaskID].Position.y
  local Dz = PlayerLocZ - self.AllTasks[TaskID].Position.z
  local DistSq = Dx * Dx + Dy * Dy + Dz * Dz
  if DistSq <= self.AllTasks[TaskID].Radius * self.AllTasks[TaskID].Radius then
    self.PendingTasks[TaskID] = nil
    self:ActivateTask(TaskID)
  end
end

function s_CSM_FNPC_GuideNPC:SetTrackingNavigation()
  local NavModule = self:GetNavigationModule()
  if nil == NavModule then
    return
  end
  local TaskData = self.AllTasks[self.TrackingTaskID]
  if nil == TaskData then
    return
  end
  local WorldRegionModule = _SP.ModuleManager:GetSubModule("WorldRegionModule")
  local CurrentWorldID = 0
  if WorldRegionModule then
    CurrentWorldID = WorldRegionModule:GetCurrentWorldID()
  else
    _SP.Logger.LogWarn(string.format("s_CSM_FNPC_GuideNPC:SetTrackingNavigation, WorldRegionModule is nil"))
    return
  end
  local NavParam = NavModule:GetNavParam()
  NavParam.WorldID = CurrentWorldID
  NavParam.LocationX = TaskData.Position.x
  NavParam.LocationY = TaskData.Position.y
  NavParam.LocationZ = TaskData.Position.z
  NavParam.IconID = 26
  NavModule:SetNavigationPoint(_SP.DataManager.DataEnumTypeConfig.NavType.Default, self.TrackingTaskID, NavParam, nil)
  _SP.Logger.Log(string.format("s_CSM_FNPC_GuideNPC:SetTrackingNavigation, TaskID:%d", self.TrackingTaskID))
end

function s_CSM_FNPC_GuideNPC:ClearTrackingNavigation()
  if -1 == self.TrackingTaskID then
    return
  end
  local NavModule = self:GetNavigationModule()
  if nil == NavModule then
    return
  end
  NavModule:RemoveNavigationPoint(_SP.DataManager.DataEnumTypeConfig.NavType.Default, self.TrackingTaskID)
  _SP.Logger.Log(string.format("s_CSM_FNPC_GuideNPC:ClearTrackingNavigation, TaskID:%d", self.TrackingTaskID))
end

function s_CSM_FNPC_GuideNPC:SaveTrackingTask()
  if self.TrackingTaskID ~= nil then
    local SettingInfo = {
      version = 1,
      value = {
        TrackingTaskID = self.TrackingTaskID
      }
    }
    _SP.GameSettingSystem:SetCustomSetting(_SP.DataManager.DataEnumTypeConfig.ECustomSettingType.User, self.SaveID, SettingInfo)
    _SP.GameSettingSystem:SaveCustomCommonSetting()
    _SP.Logger.Log(string.format("s_CSM_FNPC_GuideNPC:SaveTrackingTask, TrackingTaskID:%d", self.TrackingTaskID))
  end
end

function s_CSM_FNPC_GuideNPC:OnCustomSettingChanged(ChangedIDs)
  for _, ID in ipairs(ChangedIDs) do
    if ID == self.SaveID then
      self:LoadSavedTrackingTask()
      return
    end
  end
end

function s_CSM_FNPC_GuideNPC:LoadSavedTrackingTask()
  local SavedData = _SP.GameSettingSystem:GetCustomSetting(self.SaveID)
  if SavedData and SavedData.TrackingTaskID then
    self.TrackingTaskID = SavedData.TrackingTaskID
  else
    self.TrackingTaskID = -1
  end
  _SP.Logger.Log(string.format("s_CSM_FNPC_GuideNPC:LoadSavedTrackingTask, TrackingTaskID:%d", self.TrackingTaskID))
end

function s_CSM_FNPC_GuideNPC:OnTaskActivated(TaskType, TaskID, result)
  _SP.Logger.Log(string.format("s_CSM_FNPC_GuideNPC:OnTaskActivated, TaskType:%d, TaskID:%d, result:%d", TaskType, TaskID, result))
  if TaskID == self.WaitingRealTaskID then
    self.WaitingRealTaskID = -1
    if 0 == result then
      if TaskID == self.TrackingTaskID then
        self:StopTrackingTask()
      end
    else
      _SP.Logger.LogWarn(string.format("s_CSM_FNPC_GuideNPC:OnTaskActivated, active task failed, TaskID:%d", TaskID))
    end
  end
end

function s_CSM_FNPC_GuideNPC:OnGuideNPCStateChange(InstanceState, NPCData, Callback)
  local TemplateData = self.TemplateDataTable[NPCData.TemplateID]
  if nil == TemplateData then
    _SP.Logger.LogWarn(string.format("s_CSM_FNPC_GuideNPC:OnGuideNPCStateChange, ID:%d, TemplateID:%d is nil", NPCData.ID, NPCData.TemplateID))
    return
  end
  local InstanceID = NPCData.ID
  local SwitchState = UE.ESPLEInstancesState
  if InstanceState == SwitchState.Load then
    if nil == self.CurrentNPCs[InstanceID] then
      self.CurrentNPCs[InstanceID] = self:LoadGuideNPCInstance(NPCData)
    end
  elseif InstanceState == SwitchState.Active then
    if nil ~= self.CurrentNPCs[InstanceID] then
      self.CurrentNPCs[InstanceID]:OnActive()
    end
  elseif InstanceState == SwitchState.Deactive then
    if nil ~= self.CurrentNPCs[InstanceID] then
      self.CurrentNPCs[InstanceID]:Deactive()
    end
  elseif InstanceState == SwitchState.Unload then
    if nil ~= self.CurrentNPCs[InstanceID] then
      self.CurrentNPCs[InstanceID]:Deactive()
      self:UnLoadGuideNPCInstance(NPCData)
    end
  else
    _SP.Logger.LogWarn(string.format("s_CSM_FNPC_GuideNPC:OnGuideNPCStateChange, unknown state:%d", InstanceState))
  end
end

function s_CSM_FNPC_GuideNPC:OnWorldStateChange(FromState, ToState)
end

function s_CSM_FNPC_GuideNPC:GetNPCInfoID(InstanceID, OutNPCTemplateData)
  local NPCInstance = self.CurrentNPCs[InstanceID]
  if nil ~= NPCInstance then
    if -1 ~= self.TrackingTaskID then
      OutNPCTemplateData.CurState = -1
      return
    end
    if NPCInstance:IsNPCInteractable() then
      OutNPCTemplateData.CurState = 1
    end
  else
    _SP.Logger.LogWarn(string.format("s_CSM_FNPC_GuideNPC:GetNPCInfoID, InstanceID:%d is nil", InstanceID))
  end
end

function s_CSM_FNPC_GuideNPC:UpdateNPCInstanceState()
  for _, NPCInstance in pairs(self.CurrentNPCs) do
    NPCInstance:UpdateNPCState()
  end
end

function s_CSM_FNPC_GuideNPC:CreateObjectPool()
  for index = 1, self.ParentSubModule.SubModuleConfig.GuideNPCObjectPoolSize do
    local Object = _SP.MakeClass(self.ParentSubModule.SubModuleConfig.GuideNPCInstanceLuaTablePath).New()
    table.insert(self.InstancePool, Object)
  end
end

function s_CSM_FNPC_GuideNPC:GetObjectFromPool()
  local count = #self.InstancePool
  if count > 0 then
    local obj = self.InstancePool[count]
    self.InstancePool[count] = nil
    return obj
  else
    return _SP.MakeClass(self.ParentSubModule.SubModuleConfig.GuideNPCInstanceLuaTablePath).New()
  end
end

function s_CSM_FNPC_GuideNPC:ReturnObjectToPool(Object)
  self.InstancePool[#self.InstancePool + 1] = Object
end

function s_CSM_FNPC_GuideNPC:DebugDrawTaskActiveScope()
  for TaskID, TaskData in pairs(self.PendingTasks) do
    local CenterPosition = self.PendingTasks[TaskID].Position
    local Radius = self.PendingTasks[TaskID].Radius
    local Color = _SP.BaseType.FVector4:new(0, 1, 0, 1)
  end
end

function s_CSM_FNPC_GuideNPC:DebugResetAllGuideNPC()
  _SP.Logger.Log(string.format("s_CSM_FNPC_GuideNPC:ResetAllGuideNPC"))
  self:StopTrackingTask()
  local TaskModule = self:GetTaskSubModule()
  if nil == TaskModule then
    return
  end
  local resetTask = {}
  for TaskID, TaskData in pairs(self.AllTasks) do
    if nil ~= TaskData.RealTaskID then
      resetTask[#resetTask + 1] = {
        TaskType = self.TaskType,
        TaskID = TaskData.RealTaskID
      }
      self.PendingTasks[TaskID] = TaskData
      _SP.Logger.Log(string.format("s_CSM_FNPC_GuideNPC:ResetAllGuideNPC, reset task, TaskID:%d, RealTaskID:%d", TaskID, TaskData.RealTaskID))
    end
  end
  if #resetTask > 0 then
    TaskModule:RequestResetTask(resetTask)
  end
end

function s_CSM_FNPC_GuideNPC:DebugStartTrackingTask(TaskID)
  _SP.Logger.Log(string.format("s_CSM_FNPC_GuideNPC:DebugStartTrackingTask, TaskID:%d", TaskID))
  self:StartTrackingTask(TaskID)
end

function s_CSM_FNPC_GuideNPC:DebugStopTrackingTask()
  _SP.Logger.Log(string.format("s_CSM_FNPC_GuideNPC:DebugStopTrackingTask"))
  self:StopTrackingTask()
end

return s_CSM_FNPC_GuideNPC
