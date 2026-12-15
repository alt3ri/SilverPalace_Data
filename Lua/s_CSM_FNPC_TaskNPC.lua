local new = require("Global.Common.LuaQueue").new
local s_CSM_FNPC_TaskNPC = _SP.MakeClass("Module/CommonSubModule/SubModule_FunctionalNPC/ModuleSystem/SubSystems/s_Common_NormalConversationNPC")
s_CSM_FNPC_TaskNPC.TaskStage = {
  None = 1,
  Locked = 2,
  Unlock = 3,
  Accepted = 4,
  Finished = 5
}

function s_CSM_FNPC_TaskNPC:OnConstruct()
  self.FunctionalNPCType = _SP.DataManager.DataEnumTypeConfig.FunctionalNPCType.TaskNPC
  self.ValidNPCData = {}
  self.CurrentNPCs = {}
  self.InstancePool = {}
  self.PendingLoadNPCs = {}
  self.PendingUnloadNPCs = {}
  self.AllInstanceID = {}
  self.TaskType = _SP.DataManager.DataEnumTypeConfig.EGameTaskType.QuestMain
  self.LogicEvent_UnInteractable = "LogicEvent_SetUnInteractable"
  self.TaskAcceptDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.bDebugShowDistance = false
  self.bDebugShowPointDistance = false
  self.DebugPosition = _SP.BaseType.FVector:new(0, 0, 0)
  self.TemplateDataTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_TaskNPCTemplateTable)
  if self.TemplateDataTable == nil then
    _SP.Logger.LogCfgError("C_TaskNPCTemplateTable", nil, nil, "s_CSM_FNPC_TaskNPC:OnConstruct, C_TaskNPCTemplateTable is nil")
  else
    for _, TemplateData in pairs(self.TemplateDataTable) do
      if nil == TemplateData.UnloadDistance then
        TemplateData.UnloadDistance = 0
      end
    end
  end
  self.InstanceDataTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_FunctionalNPCTable)
  if nil == self.InstanceDataTable then
    _SP.Logger.LogCfgError("P_FunctionalNPCTable", nil, nil, "s_CSM_FNPC_TaskNPC:OnConstruct, P_FunctionalNPCTable is nil")
  else
    for InstanceID, Data in pairs(self.InstanceDataTable) do
      if Data.Type == self.FunctionalNPCType then
        table.insert(self.AllInstanceID, InstanceID)
      end
    end
  end
  self.ParentSubModule.SubModuleConfig.FunctionalNPCTemplateTableName[self.FunctionalNPCType] = _SP.DataManager.DBConfig.TableType.C_TaskNPCTemplateTable
end

function s_CSM_FNPC_TaskNPC:OnInitialize()
  local ModuleType = _SP.ModuleManager.CurrentModuleType
  if ModuleType ~= _SP.CommonDefine.ModuleType.BigWorld then
    _SP.Logger.Log("s_CSM_FNPC_TaskNPC:OnInitialize is not BigWorld")
    return
  end
  self:CreateObjectPool()
  self.CharacterInfo = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  self.TickInterval = 0.5
  self.TickAccumulator = 0
  self.bDebugShowDistance = false
  self.OnFunctionalNPCStateChangeHandle = self.ParentSubModule:RegisterFunctionalNPCStateChange(self.FunctionalNPCType, self, self.OnTaskNPCStateChange)
  self.TaskAcceptModule = _SP.ModuleManager:GetSubModule("TaskAcceptModule")
  if self.TaskAcceptModule ~= nil then
    _SP.Logger.Log(string.format("s_CSM_FNPC_TaskNPC:OnInitialize, register task unlock/accept event"))
    self.OnTaskUnlockHandle = self.TaskAcceptModule:OnRegisterTaskUnlock(self, self.OnTaskUnlock)
    self.TaskAcceptHandle = self.TaskAcceptModule:OnRegisterTaskAccept(self, self.OnTaskAccept)
  else
    _SP.Logger.LogError(string.format("s_CSM_FNPC_TaskNPC:OnInitialize, TaskAcceptModule is nil"))
  end
  self.TaskModule = _SP.ModuleManager:GetSubModule("GameTaskSystem")
  if nil ~= self.TaskModule then
    _SP.Logger.Log(string.format("s_CSM_FNPC_TaskNPC:OnInitialize, register task finish event"))
    self.OnTaskFinishHandle = self.TaskModule:RegisterTaskFinishedDelegate(self, self.OnTaskFinish)
    local TaskInfoSystem = self.TaskModule:GetSubModuleSystem("TaskInfoSystem")
    if nil ~= TaskInfoSystem then
      self.TaskStepStartHandle = TaskInfoSystem.MultiCastDelegate_OnStepStart:Register(self, self.OnTaskStepStart)
    end
  else
    _SP.Logger.LogError(string.format("s_CSM_FNPC_TaskNPC:OnInitialize, TaskModuleis nil"))
  end
  self.FuncNpcInfoSystem = self:GetSubModuleOtherSystem("FuncNpcInfoSystem")
  if nil ~= self.FuncNpcInfoSystem then
    self.FuncNpcInfoSystem:RegisterGetNPCInfoDelegates(self.FunctionalNPCType, self, self.GetNPCInfoID)
    self.FuncNpcInfoSystem:RegisterGetTrackNPCInfoDelegates(self.FunctionalNPCType, self, self.GetTrackNPCInfoID)
  else
    _SP.Logger.LogError(string.format("s_CSM_FNPC_TaskNPC:OnInitialize, FuncNpcInfoSystem is nil"))
  end
  self.WorldRegionModule = _SP.ModuleManager:GetSubModule("WorldRegionModule")
  if nil == self.WorldRegionModule then
    _SP.Logger.LogError(string.format("s_CSM_FNPC_TaskNPC:OnInitialize, WorldRegionModule is nil"))
  else
    self.MapIDChangeHandle = self.WorldRegionModule:RegisterMapIDChange(self, self.OnMapIDChange)
  end
end

function s_CSM_FNPC_TaskNPC:OnUnInitialize()
  if self.OnFunctionalNPCStateChangeHandle ~= nil then
    self.ParentSubModule:UnregisterFunctionalNPCStateChange(self.FunctionalNPCType, self.OnFunctionalNPCStateChangeHandle)
    self.OnFunctionalNPCStateChangeHandle = nil
  end
  if nil ~= self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
  if nil ~= self.TaskAcceptModule then
    if nil ~= self.TaskAcceptHandle then
      self.TaskAcceptModule:OnUnRegisterTaskAccept(self.TaskAcceptHandle)
      self.TaskAcceptHandle = nil
    end
    if nil ~= self.OnTaskUnlockHandle then
      self.TaskAcceptModule:OnUnRegisterTaskUnlock(self.OnTaskUnlockHandle)
      self.OnTaskUnlockHandle = nil
    end
  end
  if nil ~= self.TaskModule then
    if nil ~= self.OnTaskFinishHandle then
      self.TaskModule:UnRegisterTaskFinishedDelegate(self.OnTaskFinishHandle)
      self.OnTaskFinishHandle = nil
    end
    local TaskInfoSystem = self.TaskModule:GetSubModuleSystem("TaskInfoSystem")
    if nil ~= TaskInfoSystem and nil ~= self.TaskStepStartHandle then
      TaskInfoSystem.MultiCastDelegate_OnStepStart:UnRegister(self.TaskStepStartHandle)
      self.TaskStepStartHandle = nil
    end
  end
  if nil ~= self.FuncNpcInfoSystem then
    self.FuncNpcInfoSystem:UnregisterGetNPCInfoDelegates(self.FunctionalNPCType)
    self.FuncNpcInfoSystem:UnregisterGetTrackNPCInfoDelegates(self.FunctionalNPCType)
  end
  if nil ~= self.WorldRegionModule and nil ~= self.MapIDChangeHandle then
    self.WorldRegionModule:UnregisterMapIDChange(self.MapIDChangeHandle)
    self.MapIDChangeHandle = nil
  end
  self.ValidNPCData = {}
  self.InstancePool = {}
  self.CurrentNPCs = {}
  self.PendingLoadNPCs = {}
  self.PendingUnloadNPCs = {}
  self.AllInstanceID = {}
end

function s_CSM_FNPC_TaskNPC:GetTaskInfo(TaskID)
  local isUnlock = self.TaskAcceptModule:IsTaskUnlock(self.TaskType, TaskID)
  local isAccept = self.TaskAcceptModule:IsTaskAccept(self.TaskType, TaskID)
  local isProcessing = self.TaskModule:IsTaskProcessing(self.TaskType, TaskID)
  local isFinish = self.TaskModule:IsTaskFinished(self.TaskType, TaskID)
  return isUnlock, isAccept, isProcessing, isFinish
end

function s_CSM_FNPC_TaskNPC:GetTaskStage(TaskID)
  local CurrentStage = self.TaskStage.None
  local isUnlock, isAccept, isProcessing, isFinish = self:GetTaskInfo(TaskID)
  if nil == isUnlock or nil == isAccept or nil == isProcessing or nil == isFinish then
    _SP.Logger.LogWarn(string.format("s_CSM_FNPC_TaskNPC:GetTaskStage, invalid info"))
    return CurrentStage
  end
  if false == isUnlock and false == isAccept then
    CurrentStage = self.TaskStage.Locked
  elseif true == isUnlock and false == isAccept then
    CurrentStage = self.TaskStage.Unlock
  elseif true == isProcessing and false == isFinish then
    CurrentStage = self.TaskStage.Accepted
  elseif true == isFinish then
    CurrentStage = self.TaskStage.Finished
  else
    _SP.Logger.LogWarn(string.format("s_CSM_FNPC_TaskNPC:GetTaskStage, unknown stage"))
  end
  return CurrentStage
end

function s_CSM_FNPC_TaskNPC:ShouldNPCShow(TemplateID)
  if nil == TemplateID then
    _SP.Logger.LogWarn(string.format("s_CSM_FNPC_TaskNPC:ShouldNPCShow, invalid TemplateID"))
    return false
  end
  local TemplateData = self.TemplateDataTable[TemplateID]
  if nil == TemplateData then
    _SP.Logger.LogWarn(string.format("s_CSM_FNPC_TaskNPC:ShouldNPCShow, TemplateData is nil, TemplateID:[%d]", TemplateID))
    return false
  end
  local TaskID = TemplateData.TaskID
  if nil == TaskID then
    _SP.Logger.LogWarn(string.format("s_CSM_FNPC_TaskNPC:ShouldNPCShow, TaskID is nil"))
    return false
  end
  local CurrentStage = self:GetTaskStage(TaskID)
  local ShouldShow = false
  if CurrentStage == self.TaskStage.None then
    _SP.Logger.LogWarn(string.format("s_CSM_FNPC_TaskNPC:ShouldNPCShow, invalid stage"))
  elseif CurrentStage == self.TaskStage.Locked then
  elseif CurrentStage == self.TaskStage.Unlock then
    if nil ~= TemplateData.bTaskUnlockShow then
      if TemplateData.bTaskUnlockShow == true then
        ShouldShow = true
      else
        ShouldShow = false
      end
    else
      ShouldShow = true
    end
  elseif CurrentStage == self.TaskStage.Accepted then
    if nil == TemplateData.TaskStepToShow then
      ShouldShow = false
    elseif nil == TemplateData.TaskStepToHide then
      local CurrentTaskStepIndex = self.TaskModule:GetTaskCurStepIndex(self.TaskType, TaskID)
      local StepToShowIndex = self.TaskModule:GetTaskStepIndex(self.TaskType, TaskID, TemplateData.TaskStepToShow)
      if nil ~= CurrentTaskStepIndex and nil ~= StepToShowIndex then
        if CurrentTaskStepIndex >= StepToShowIndex then
          ShouldShow = true
        else
          ShouldShow = false
        end
      else
        ShouldShow = false
        _SP.Logger.LogWarn(string.format("s_CSM_FNPC_TaskNPC:ShouldNPCShow, get task step index failed,CurrentTaskStepIndex:[%s],StepToShowIndex[%s]", CurrentTaskStepIndex, StepToShowIndex))
      end
    else
      local CurrentTaskStepIndex = self.TaskModule:GetTaskCurStepIndex(self.TaskType, TaskID)
      local StepToShowIndex = self.TaskModule:GetTaskStepIndex(self.TaskType, TaskID, TemplateData.TaskStepToShow)
      local StepToHideIndex = self.TaskModule:GetTaskStepIndex(self.TaskType, TaskID, TemplateData.TaskStepToHide)
      if nil == CurrentTaskStepIndex or nil == StepToShowIndex or nil == StepToHideIndex then
        ShouldShow = false
        _SP.Logger.LogWarn(string.format("s_CSM_FNPC_TaskNPC:ShouldNPCShow, get task step index failed,CurrentTaskStepIndex:[%s],StepToShowIndex:[%s],StepToHideIndex:[%s]", CurrentTaskStepIndex, StepToShowIndex, StepToHideIndex))
      elseif CurrentTaskStepIndex >= StepToShowIndex and CurrentTaskStepIndex <= StepToHideIndex then
        ShouldShow = true
      else
        ShouldShow = false
      end
    end
  elseif CurrentStage == self.TaskStage.Finished then
    if nil ~= TemplateData.bTaskFinishShow then
      if true == TemplateData.bTaskFinishShow then
        ShouldShow = true
      else
        ShouldShow = false
      end
    else
      ShouldShow = false
    end
  end
  return ShouldShow
end

function s_CSM_FNPC_TaskNPC:OnTaskUnlock(TaskType, TaskID)
  self:OnTaskStateChange(TaskType, TaskID)
end

function s_CSM_FNPC_TaskNPC:OnTaskAccept(TaskType, TaskID)
  self:OnTaskStateChange(TaskType, TaskID)
end

function s_CSM_FNPC_TaskNPC:OnTaskFinish(TaskType, TaskID)
  self:OnTaskStateChange(TaskType, TaskID)
end

function s_CSM_FNPC_TaskNPC:OnTaskStepStart(TaskType, StepID, TaskID)
  self:OnTaskStateChange(TaskType, TaskID)
end

function s_CSM_FNPC_TaskNPC:OnTaskStateChange(TaskType, TaskID)
  if TaskType ~= self.TaskType then
    return
  end
  local bContinue = false
  local TemplateData
  for _, NPCData in pairs(self.ValidNPCData) do
    TemplateData = self.TemplateDataTable[NPCData.TemplateID]
    if nil ~= TemplateData and TemplateData.TaskID == TaskID then
      bContinue = true
    end
  end
  if not bContinue then
    return
  end
  for InstanceID, Instance in pairs(self.CurrentNPCs) do
    if Instance.TemplateData.TaskID == TaskID then
      local ShouldShow = self:ShouldNPCShow(Instance:GetTemplateID())
      if not ShouldShow then
        self.PendingUnloadNPCs[InstanceID] = Instance.InstanceData
      end
    end
  end
  local ToRemove = {}
  for InstanceID, NPCData in pairs(self.PendingLoadNPCs) do
    TemplateData = self.TemplateDataTable[NPCData.TemplateID]
    if nil ~= TemplateData and TemplateData.TaskID == TaskID then
      local ShouldShow = self:ShouldNPCShow(NPCData.TemplateID)
      if ShouldShow then
        self:LoadNPC_Internal(NPCData)
        table.insert(ToRemove, {InstanceID = InstanceID, NPCData = NPCData})
      end
    end
  end
  for _, Item in pairs(ToRemove) do
    self.PendingLoadNPCs[Item.InstanceID] = nil
  end
  ToRemove = {}
  for InstanceID, NPCData in pairs(self.PendingUnloadNPCs) do
    TemplateData = self.TemplateDataTable[NPCData.TemplateID]
    if nil ~= TemplateData and TemplateData.TaskID == TaskID then
      local ShouldShow = self:ShouldNPCShow(NPCData.TemplateID)
      if ShouldShow then
        self:LoadNPC_Internal(NPCData)
        table.insert(ToRemove, {InstanceID = InstanceID, NPCData = NPCData})
      end
    end
  end
  for _, Item in pairs(ToRemove) do
    self.PendingUnloadNPCs[Item.InstanceID] = nil
  end
end

function s_CSM_FNPC_TaskNPC:LoadNPC_Internal(NPCData)
  _SP.Logger.Log(string.format("s_CSM_FNPC_TaskNPC:LoadNPC_Internal, InstanceID:[%d]", NPCData.ID))
  local FunctionalNPCSystem = self.ParentSubModule.SubSystems.FunctionalNPC
  FunctionalNPCSystem:UpdateInstanceStateCache(NPCData.ID, UE.ESPLEInstancesState.Load)
  FunctionalNPCSystem:HandleSingleInstanceStateChange(UE.ESPLEInstancesState.Load, NPCData, false)
  FunctionalNPCSystem:UpdateInstanceStateCache(NPCData.ID, UE.ESPLEInstancesState.Active)
  FunctionalNPCSystem:HandleSingleInstanceStateChange(UE.ESPLEInstancesState.Active, NPCData, false)
end

function s_CSM_FNPC_TaskNPC:UnloadNPC_Internal(NPCData)
  _SP.Logger.Log(string.format("s_CSM_FNPC_TaskNPC:UnloadNPC_Internal, InstanceID:[%d]", NPCData.ID))
  local FunctionalNPCSystem = self.ParentSubModule.SubSystems.FunctionalNPC
  FunctionalNPCSystem:UpdateInstanceStateCache(NPCData.ID, UE.ESPLEInstancesState.Deactive)
  FunctionalNPCSystem:HandleSingleInstanceStateChange(UE.ESPLEInstancesState.Deactive, NPCData, false)
  FunctionalNPCSystem:UpdateInstanceStateCache(NPCData.ID, UE.ESPLEInstancesState.Unload)
  FunctionalNPCSystem:HandleSingleInstanceStateChange(UE.ESPLEInstancesState.Unload, NPCData, false)
end

function s_CSM_FNPC_TaskNPC:SetGlobalPause(bIsPause)
  self.bGlobalPaused = bIsPause
end

function s_CSM_FNPC_TaskNPC:OnCoreTick(DeltaTime)
  if self.bGlobalPaused then
    return
  end
  local PlayerLocation = _SP.BaseType.FVector:new(0, 0, 0)
  if self.CharacterInfo ~= nil then
    local bSuccess, Transform = self.CharacterInfo:GetCurrentCharacterTransform()
    if bSuccess then
      PlayerLocation = Transform.Translation
    end
  end
  if self.bDebugShowPointDistance then
    local Dx = PlayerLocation.x - self.DebugPosition.x
    local Dy = PlayerLocation.y - self.DebugPosition.y
    local Dz = PlayerLocation.z - self.DebugPosition.z
    local Distance = math.sqrt(Dx * Dx + Dy * Dy + Dz * Dz)
  end
  if self.bDebugShowDistance then
    for InstanceID, Instance in pairs(self.CurrentNPCs) do
      local InstanceData = nil ~= Instance and Instance.InstanceData or nil
      local NPCPosition = nil ~= InstanceData and InstanceData.Position or nil
      if nil ~= NPCPosition then
        local Dx = PlayerLocation.x - NPCPosition.x
        local Dy = PlayerLocation.y - NPCPosition.y
        local Dz = PlayerLocation.z - NPCPosition.z
        local Distance = math.sqrt(Dx * Dx + Dy * Dy + Dz * Dz)
      end
    end
  end
  if nil == next(self.PendingUnloadNPCs) then
    return
  end
  self.TickAccumulator = self.TickAccumulator + DeltaTime
  if self.TickAccumulator < self.TickInterval then
    return
  end
  self.TickAccumulator = 0
  local ToRemove = {}
  for InstanceID, NPCData in pairs(self.PendingUnloadNPCs) do
    local TemplateData = self.TemplateDataTable[NPCData.TemplateID]
    if nil ~= TemplateData then
      local Dx = PlayerLocation.x - NPCData.Position.x
      local Dy = PlayerLocation.y - NPCData.Position.y
      local Dz = PlayerLocation.z - NPCData.Position.z
      local DistSq = Dx * Dx + Dy * Dy + Dz * Dz
      if DistSq >= TemplateData.UnloadDistance * TemplateData.UnloadDistance then
        table.insert(ToRemove, {InstanceID = InstanceID, NPCData = NPCData})
      end
    end
  end
  for _, Item in ipairs(ToRemove) do
    self.PendingUnloadNPCs[Item.InstanceID] = nil
    self:UnloadNPC_Internal(Item.NPCData)
  end
end

function s_CSM_FNPC_TaskNPC:LoadTaskNPCInstance(NPCData)
  local TemplateData = self.TemplateDataTable[NPCData.TemplateID]
  if nil == TemplateData then
    _SP.Logger.LogWarn(string.format("s_CSM_FNPC_TaskNPC:LoadTaskNPCInstance, C_TaskNPCTable[%d] is nil", NPCData.TemplateID))
    return
  end
  local FuncNpcCommonFunctionSystem = self:GetSubModuleOtherSystem("FuncNpcCommonFunctionSystem")
  if nil ~= FuncNpcCommonFunctionSystem then
    FuncNpcCommonFunctionSystem:SetExtraFunctionData(NPCData.ID, self.FunctionalNPCType, self.TemplateDataTable[NPCData.TemplateID])
  end
  local NPCInstance = self:GetObjectFromPool()
  NPCInstance:OnConstruct_Base(self, NPCData.ID, NPCData, TemplateData)
  NPCInstance:Construct(TemplateData)
  return NPCInstance
end

function s_CSM_FNPC_TaskNPC:UnLoadTaskNPCInstance(NPCData)
  local NPCInstance = self.CurrentNPCs[NPCData.ID]
  if nil ~= NPCInstance then
    NPCInstance:Destroy()
    self:ReturnObjectToPool(NPCInstance)
    self.CurrentNPCs[NPCData.ID] = nil
  end
end

function s_CSM_FNPC_TaskNPC:ExecuteUnload(NPCData)
  local InstanceID = NPCData.ID
  if self.CurrentNPCs[InstanceID] ~= nil then
    self.CurrentNPCs[InstanceID]:Deactive()
    self:UnLoadTaskNPCInstance(NPCData)
  end
end

function s_CSM_FNPC_TaskNPC:OnTaskNPCStateChange(InstanceState, NPCData, Callback)
  local InstanceID = NPCData.ID
  local TemplateID = NPCData.TemplateID
  local SwitchState = UE.ESPLEInstancesState
  if InstanceState == SwitchState.Load then
    if self:ShouldNPCShow(TemplateID) then
      if self.CurrentNPCs[InstanceID] == nil then
        local Instance = self:LoadTaskNPCInstance(NPCData)
        if nil ~= Instance then
          self.CurrentNPCs[InstanceID] = Instance
        end
      end
    else
      self.PendingLoadNPCs[InstanceID] = NPCData
    end
    self.ValidNPCData[InstanceID] = NPCData
  elseif InstanceState == SwitchState.Active then
    if self:ShouldNPCShow(TemplateID) then
      if self.CurrentNPCs[InstanceID] ~= nil then
        self.CurrentNPCs[InstanceID]:OnActive()
        local FunctionalNPCSystem = self:GetSubModuleOtherSystem("FunctionalNPC")
        if FunctionalNPCSystem then
          FunctionalNPCSystem:RegisterNewNPCInfoToMap(InstanceID)
        end
      else
        _SP.Logger.LogWarn(string.format("s_CSM_FNPC_TaskNPC:Active, Instance is unload, InstanceID:[%d]", InstanceID))
      end
    elseif nil == self.PendingLoadNPCs[InstanceID] then
      self.PendingLoadNPCs[InstanceID] = NPCData
      _SP.Logger.LogWarn(string.format("s_CSM_FNPC_TaskNPC:Active, PendingLoadInstance is not load"))
    else
      _SP.Logger.Log(string.format("s_CSM_FNPC_TaskNPC:Active, Instance should hide, InstanceID:[%d]", InstanceID))
    end
  elseif InstanceState == SwitchState.Unload then
    if self.CurrentNPCs[InstanceID] ~= nil then
      self.CurrentNPCs[InstanceID]:Deactive()
      self:UnLoadTaskNPCInstance(NPCData)
    end
    if nil ~= self.PendingLoadNPCs[InstanceID] then
      self.PendingLoadNPCs[InstanceID] = nil
    end
    if nil ~= self.PendingUnloadNPCs[InstanceID] then
      self.PendingUnloadNPCs[InstanceID] = nil
    end
    self.ValidNPCData[InstanceID] = nil
  end
end

function s_CSM_FNPC_TaskNPC:GetNPCInfoID(InstanceID, OutNPCTemplateData)
  local InstanceData = self.InstanceDataTable[InstanceID]
  if nil ~= InstanceData then
    if InstanceData.Type ~= self.FunctionalNPCType then
      _SP.Logger.LogWarn(string.format("s_CSM_FNPC_TaskNPC:GetNPCInfoID, invalid npctype, type:[%d]", InstanceData.Type))
      OutNPCTemplateData.CurState = -1
      return
    end
    local TemplateID = InstanceData.TemplateID
    if nil == TemplateID then
      _SP.Logger.LogWarn(string.format("s_CSM_FNPC_TaskNPC:GetNPCInfoID, TemplateID is nil"))
      OutNPCTemplateData.CurState = -1
      return
    end
    local TemplateData = self.TemplateDataTable[TemplateID]
    if nil ~= TemplateData and TemplateData.bAlwaysShowInMap == false and nil ~= TemplateData.ShowRegions then
      local bRegionRuleShow = false
      for _, RegionID in pairs(TemplateData.ShowRegions) do
        if self.WorldRegionModule:CheckPlayerInID(RegionID) then
          bRegionRuleShow = true
          break
        end
      end
      if false == bRegionRuleShow then
        OutNPCTemplateData.CurState = -1
        return
      end
    end
    local ShouldShow = self:ShouldNPCShow(TemplateID)
    if ShouldShow then
      if nil == self.TemplateDataTable[TemplateID] or nil == self.TemplateDataTable[TemplateID].TaskID then
        OutNPCTemplateData.CurState = -1
        _SP.Logger.LogWarn(string.format("s_CSM_FNPC_TaskNPC:GetNPCInfoID, task info is nil"))
        return
      end
      local TaskID = self.TemplateDataTable[TemplateID].TaskID
      local TaskStage = self:GetTaskStage(TaskID)
      if TaskStage == self.TaskStage.Unlock then
        OutNPCTemplateData.CurState = 1
      elseif TaskStage == self.TaskStage.Accepted then
        OutNPCTemplateData.CurState = 2
      elseif TaskStage == self.TaskStage.Finished then
        OutNPCTemplateData.CurState = 3
      else
        OutNPCTemplateData.CurState = -1
        _SP.Logger.LogWarn(string.format("s_CSM_FNPC_TaskNPC:GetNPCInfoID, unknown stage:[%d]", TaskStage))
      end
    else
      OutNPCTemplateData.CurState = -1
    end
  else
    OutNPCTemplateData.CurState = -1
  end
end

function s_CSM_FNPC_TaskNPC:GetTrackNPCInfoID(InstanceID, OutNPCTemplateData)
  OutNPCTemplateData.CurState = 1
  local InstanceData = self.InstanceDataTable[InstanceID]
  if nil == InstanceData or InstanceData.Type ~= self.FunctionalNPCType then
    return
  end
  local TemplateData = self.TemplateDataTable[InstanceData.TemplateID]
  if nil == TemplateData or nil == TemplateData.TaskID then
    return
  end
  local NPCInfoIDList = TemplateData.NPCInfoID
  if nil == NPCInfoIDList then
    _SP.Logger.LogWarn(string.format("[TNPC]:Get track npc info id, NPCInfoID is nil, TemplateID:[%d]", InstanceData.TemplateID))
    return
  end
  if not self:ShouldNPCShow(InstanceData.TemplateID) then
    local NavType = _SP.DataManager.DataEnumTypeConfig.NavType.NPC
    local NavigationModule = _SP.ModuleManager:GetSubModule("NavigationSubModule")
    if nil ~= NavigationModule and NavigationModule:IsInNavigation(NavType, InstanceID) then
      NavigationModule:RemoveNavigationPoint(NavType, InstanceID)
    end
    local FunctionalNPCSystem = self:GetSubModuleOtherSystem("FunctionalNPC")
    local NPCInfoTable = self.FuncNpcInfoSystem and self.FuncNpcInfoSystem.FunctionalNPCInfoTable
    if nil ~= FunctionalNPCSystem and nil ~= NPCInfoTable then
      local RemovedTagType = {}
      for _, NPCInfoID in pairs(NPCInfoIDList) do
        local NPCInfo = NPCInfoTable[NPCInfoID]
        if nil ~= NPCInfo and nil ~= NPCInfo.TagType and not RemovedTagType[NPCInfo.TagType] then
          RemovedTagType[NPCInfo.TagType] = true
          FunctionalNPCSystem:RemoveNPCMapTag(InstanceID, NPCInfo)
        end
      end
    end
    _SP.Logger.Log(string.format("[TNPC]:Get track npc info id, should not show, remove map icon and track, InstanceID:[%d], TemplateID:[%d]", InstanceID, InstanceData.TemplateID))
    OutNPCTemplateData.CurState = -1
    return
  end
  local TaskStage = self:GetTaskStage(TemplateData.TaskID)
  local TargetState = 1
  if TaskStage == self.TaskStage.Accepted then
    TargetState = 2
  elseif TaskStage == self.TaskStage.Finished then
    TargetState = 3
  end
  if nil == NPCInfoIDList[TargetState] then
    TargetState = 1
  end
  OutNPCTemplateData.CurState = TargetState
end

function s_CSM_FNPC_TaskNPC:OnMapIDChange(MapID)
  for _, InstanceID in pairs(self.AllInstanceID) do
    local CurData = {}
    self:GetNPCInfoID(InstanceID, CurData)
    self.FuncNpcInfoSystem:NPCInfoStateChange(InstanceID, CurData.CurState)
  end
end

function s_CSM_FNPC_TaskNPC:CreateObjectPool()
  for index = 1, self.ParentSubModule.SubModuleConfig.TaskNPCObjectPoolSize do
    local Object = _SP.MakeClass(self.ParentSubModule.SubModuleConfig.TaskNPCInstanceLuaTablePath).New()
    table.insert(self.InstancePool, Object)
  end
end

function s_CSM_FNPC_TaskNPC:GetObjectFromPool()
  local count = #self.InstancePool
  if count > 0 then
    local obj = self.InstancePool[count]
    self.InstancePool[count] = nil
    return obj
  else
    return _SP.MakeClass(self.ParentSubModule.SubModuleConfig.TaskNPCInstanceLuaTablePath).New()
  end
end

function s_CSM_FNPC_TaskNPC:ReturnObjectToPool(Object)
  self.InstancePool[#self.InstancePool + 1] = Object
end

function s_CSM_FNPC_TaskNPC:RegisterTaskNPCAccept(luaobject, callback, ...)
  return self.TaskAcceptDelegate:Register(luaobject, callback, ...)
end

function s_CSM_FNPC_TaskNPC:UnRegisterTaskNPCAccept(BindID)
  self.TaskAcceptDelegate:UnRegister(BindID)
end

function s_CSM_FNPC_TaskNPC:Debug_TaskNPC_SwitchShowDistance()
  self.bDebugShowDistance = not self.bDebugShowDistance
  _SP.Logger.Log(string.format("s_CSM_FNPC_TaskNPC:Debug_TaskNPC_SwitchShowDistance,bShow:[%s]", self.bDebugShowDistance))
end

function s_CSM_FNPC_TaskNPC:Debug_TaskNPC_ShowDistanceToPoint(X, Y, Z)
  self.DebugPosition = _SP.BaseType.FVector:new(X or 0, Y or 0, Z or 0)
  self.bDebugShowPointDistance = not self.bDebugShowPointDistance
end

function s_CSM_FNPC_TaskNPC:Debug_Print_AllTaskNPCInfo()
  local TaskStageName = {
    [self.TaskStage.None] = "None",
    [self.TaskStage.Locked] = "Locked",
    [self.TaskStage.Unlock] = "Unlock",
    [self.TaskStage.Accepted] = "Accepted",
    [self.TaskStage.Finished] = "Finished"
  }
  local InstanceStateName = {
    [UE.ESPLEInstancesState.Unload] = "Unload",
    [UE.ESPLEInstancesState.Load] = "Load",
    [UE.ESPLEInstancesState.Active] = "Active",
    [UE.ESPLEInstancesState.Deactive] = "Deactive"
  }
  local FuncNpcInfoSystem = self.FuncNpcInfoSystem
  local BubbleSystem = self:GetSubModuleOtherSystem("NPCDialogueBubbleSystem")
  local CommonFunctionSystem = self:GetSubModuleOtherSystem("FuncNpcCommonFunctionSystem")
  local FunctionalNPCSystem = self.ParentSubModule.SubSystems.FunctionalNPC
  local InstanceIDSet = {}
  for _, InstanceID in ipairs(self.AllInstanceID) do
    InstanceIDSet[InstanceID] = true
  end
  for InstanceID in pairs(self.ValidNPCData) do
    InstanceIDSet[InstanceID] = true
  end
  local SortedInstanceID = {}
  for InstanceID in pairs(InstanceIDSet) do
    SortedInstanceID[#SortedInstanceID + 1] = InstanceID
  end
  table.sort(SortedInstanceID)
  _SP.Logger.Log(string.format("[TNPC]:Debug print all task npc info, begin, count:[%d], icon global hidden:[%s], bubble global hidden:[%s]", #SortedInstanceID, tostring(nil ~= FuncNpcInfoSystem and FuncNpcInfoSystem.bGloballyHidden), tostring(nil ~= BubbleSystem and BubbleSystem.bGloballyHidden)))
  for _, InstanceID in ipairs(SortedInstanceID) do
    local InstanceData = self.InstanceDataTable[InstanceID] or self.ValidNPCData[InstanceID]
    local TemplateID = nil ~= InstanceData and InstanceData.TemplateID or nil
    local TemplateData = nil ~= TemplateID and self.TemplateDataTable[TemplateID] or nil
    local TaskID = nil ~= TemplateData and TemplateData.TaskID or nil
    local TaskStage = nil ~= TaskID and self:GetTaskStage(TaskID) or self.TaskStage.None
    local ShouldShow = nil ~= TemplateID and self:ShouldNPCShow(TemplateID) or false
    local Instance = self.CurrentNPCs[InstanceID]
    local RuntimeBox = "NotLoad"
    if nil ~= Instance then
      RuntimeBox = "Created"
    elseif nil ~= self.PendingUnloadNPCs[InstanceID] then
      RuntimeBox = "PendingUnload"
    elseif nil ~= self.PendingLoadNPCs[InstanceID] then
      RuntimeBox = "PendingLoad"
    elseif self.ValidNPCData[InstanceID] ~= nil then
      RuntimeBox = "Loaded"
    end
    local InteractingObjectHandle = nil ~= Instance and Instance.InteractingObjectHandle or nil
    local InteractingObjectInstanceID = nil ~= InteractingObjectHandle and InteractingObjectHandle.InteractingObjectInstanceID or 0
    local NPCState = -1
    if nil ~= InteractingObjectHandle and InteractingObjectHandle:IsInteractingObjectCreated() then
      NPCState = InteractingObjectHandle:GetCurrentInteractingObjectState() or -1
    end
    local IconInfoData = nil ~= FuncNpcInfoSystem and FuncNpcInfoSystem.NPCInstanceIDToInfoData[InstanceID] or nil
    local IconOverride = nil ~= FuncNpcInfoSystem and FuncNpcInfoSystem:GetNPCIconOverride(InstanceID) or nil
    local IconCompID = nil ~= IconInfoData and IconInfoData.NPCInfoCompID or 0
    local IconInfoID = nil ~= IconInfoData and IconInfoData.CurNPCInfoID or 0
    local bIconOverrideHide = nil ~= IconOverride and true == IconOverride.bHide
    local bIconVisible = IconCompID > 0 and not bIconOverrideHide and nil ~= FuncNpcInfoSystem and FuncNpcInfoSystem.bGloballyHidden == false
    local BubbleRegisterData = nil ~= BubbleSystem and BubbleSystem.RegisteredNPCList[InteractingObjectInstanceID] or nil
    local BubbleShowData = nil ~= BubbleSystem and BubbleSystem.CurShowBubbleList[InteractingObjectInstanceID] or nil
    local BubbleCompID = nil ~= BubbleShowData and BubbleShowData.WidgetCompID or 0
    local FunctionData = nil ~= CommonFunctionSystem and CommonFunctionSystem.CommonFunctionData[InstanceID] or nil
    local BubbleConfigCount = nil ~= FunctionData and nil ~= FunctionData.DialogueContentID and #FunctionData.DialogueContentID or 0
    _SP.Logger.Log(string.format("[TNPC]:Debug print all task npc info, InstanceID:[%d], MapID:[%s], TemplateID:[%s], TaskID:[%s], TaskStage:[%s], ShouldShow:[%s], StreamState:[%s], RuntimeBox:[%s], IObjID:[%d], NPCState:[%s], Icon:[visible:%s, compID:[%s], overrideHide:[%s], infoID:[%s]], Bubble:[visible:%s, configCount:[%d], registered:[%s], compID:[%s]]", InstanceID, tostring(nil ~= InstanceData and InstanceData.MapID), tostring(TemplateID), tostring(TaskID), TaskStageName[TaskStage] or "None", tostring(ShouldShow), InstanceStateName[FunctionalNPCSystem.InstanceStateByID[InstanceID]] or "None", RuntimeBox, InteractingObjectInstanceID, tostring(NPCState), tostring(bIconVisible), tostring(IconCompID), tostring(bIconOverrideHide), tostring(IconInfoID), tostring(BubbleCompID > 0), BubbleConfigCount, tostring(nil ~= BubbleRegisterData), tostring(BubbleCompID)))
  end
end

return s_CSM_FNPC_TaskNPC
