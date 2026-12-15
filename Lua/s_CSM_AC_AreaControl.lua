local s_CSM_AC_AreaControl = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local HandleType_Enable = 1
local HandleType_Disable = 2
local WaitType_Handle = 1
local WaitType_Reverse = 2
local InstanceActiveFlagType = {StreamActive = 1, TaskActive = 2}
local ResetTable = _SP.SPUtil.ResetTable
local MergeTable = _SP.SPUtil.MergeTable

function s_CSM_AC_AreaControl:OnConstruct(waitingList)
  self.CurrentInCheckerID = 0
  self.CurrentEnableFunctionList = {}
  self.CurrentDisableFunctionList = {}
  self.CheckAccTime = 0
  self.bConfigLoaded = false
  self.bNeedUpdate = false
  self.BindID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnSystemFunctionControllerConfigLoaded, self, self.OnSystemFunctionControllerConfigLoaded)
  self.AreaCheckConfigLoadedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.SystemParamPool = _SP.BaseType.SimpleObjectPool:new()
  self.SystemParamPool:Prepare(10)
  self.StackMapPool = _SP.BaseType.SimpleObjectPool:new()
  self.StackMapPool:Prepare(10)
  self.FuncElemPool = _SP.BaseType.SimpleObjectPool:new()
  self.FuncElemPool:Prepare(10)
  self.WaitItemPool = _SP.BaseType.SimpleObjectPool:new()
  self.WaitItemPool:Prepare(10)
  self.FuncStackMap = {}
  self.CurrentInRegionIDMap = {}
  self.TempCurrentInRegionIDMap = {}
  self.DebugBlockInstanceMap = {}
  self.TempNewRegionIDList = {}
  self.TempRemoveRegionIDList = {}
  self.TempNeedHandleFuncList = {}
  self.TempRecoverFuncElemList = {}
  self.EnumSystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType
  self.LastX, self.LastY, self.LastZ = 0, 0, 0
  self.SPSystemFunctionController = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPSystemFunctionController.StaticClass())
  if not self.SPSystemFunctionController then
    _SP.Logger.LogWarn("[AreaControl] s_CSM_AC_AreaControl:OnConstruct SPSystemFunctionController is nil")
  else
    self.SPSystemFunctionController:InitializeFromLua(self.SubModuleConfig.DAPath)
    self.WaitingListHandle = waitingList:RegisterWaitingList("AreaControl")
  end
end

function s_CSM_AC_AreaControl:OnInitialize(waitingList)
  self.SystemStateObserver = self:GetOtherSubModule("SystemStateObserver")
  self.RoleManagerSubModule = self:GetOtherSubModule("RoleManager")
  self.RecordBlockState = nil
  self.InstanceActiveFlagMap = {}
  self.TaskPersistID2PersistData = {}
  self.InstanceID2TaskPersistID = {}
  local ActiveFlagCnt = _SP.CountOfTableValue(InstanceActiveFlagType)
  self.AllActiveFlag = 2 ^ ActiveFlagCnt - 1
  self.SystemNameIndex = UE.ESPLESystemType.SystemFunctionControllerEditMode
  self.InstanceSystem = self.ParentSubModule.MainModule:GetSubModule("InstanceSystemModule")
  if nil ~= self.InstanceSystem then
    self.InstanceSystem:RegisterDynamicSystemNameIndex(self.SystemNameIndex)
    self.DynamicInstanceStateChangeBindID = self.InstanceSystem:RegisterOnDynamicInstanceStateChangeEvent(self, self.OnDynamicInstanceStateChange)
  end
  self.TaskModule = self.ParentSubModule.MainModule:GetSubModule("GameTaskSystem")
  if nil ~= self.TaskModule then
    self.TaskInfoSystem = self.TaskModule:GetSubModuleSystem("TaskInfoSystem")
    self.OnTaskPersistentCreateBindID = self.TaskInfoSystem.MultiCastDelegate_OnTaskPersistentCreate:Register(self, self.OnTaskPersistentCreate)
    self.OnTaskPersistentDestroyBindID = self.TaskInfoSystem.MultiCastDelegate_OnTaskPersistentDestroy:Register(self, self.OnTaskPersistentDestroy)
  end
  self.SysController = self:GetOtherSubModule("SystemFunctionController")
  if not self.SysController then
    _SP.Logger.LogWarn("[AreaControl] s_CSM_AC_AreaControl:OnInitialize SysController is nil")
  end
  local CurX, CurY, CurZ = self.RoleManagerSubModule:GetCharacterLocation()
  self.LastX, self.LastY, self.LastZ = CurX, CurY, CurZ
  self.SystemFunctionID2Name = {}
  for Name, ID in pairs(_SP.DataManager.DataEnumTypeConfig.SystemFunctionType) do
    self.SystemFunctionID2Name[ID] = Name
  end
end

function s_CSM_AC_AreaControl:OnUnInitialize()
  if self.InstanceSystem then
    if self.DynamicInstanceStateChangeBindID then
      self.InstanceSystem:UnRegisterOnDynamicInstanceStateChangeEvent(self.DynamicInstanceStateChangeBindID)
      self.DynamicInstanceStateChangeBindID = nil
    end
    self.InstanceSystem:UnregisterDynamicSystemNameIndex(self.SystemNameIndex)
    self.InstanceSystem = nil
  end
  if self.TaskInfoSystem then
    if self.OnTaskPersistentCreateBindID then
      self.TaskInfoSystem.MultiCastDelegate_OnTaskPersistentCreate:UnRegister(self.OnTaskPersistentCreateBindID)
      self.OnTaskPersistentCreateBindID = nil
    end
    if self.OnTaskPersistentDestroyBindID then
      self.TaskInfoSystem.MultiCastDelegate_OnTaskPersistentDestroy:UnRegister(self.OnTaskPersistentDestroyBindID)
      self.OnTaskPersistentDestroyBindID = nil
    end
  end
  if self.BindID then
    _SP.CppEventCenter:UnRegisterCppEvent(self.BindID)
    self.BindID = nil
  end
end

function s_CSM_AC_AreaControl:OnDynamicInstanceStateChange(InstanceState, SystemNameIndex, TaskPersistIDs)
  if SystemNameIndex ~= self.SystemNameIndex then
    return
  end
  if InstanceState == UE.ESPLEInstancesState.Active or InstanceState == UE.ESPLEInstancesState.Load then
    for _, TaskPersistID in ipairs(TaskPersistIDs) do
      self.InstanceActiveFlagMap[TaskPersistID] = (self.InstanceActiveFlagMap[TaskPersistID] or 0) | InstanceActiveFlagType.StreamActive
      local InstanceID = self:GetRegionInstanceIDByPersistInstanceID(TaskPersistID)
      local TableID = self:GetTableIDByPersistInstanceID(TaskPersistID)
      _SP.Logger.LogWithGFrameNumber("s_CSM_AC_AreaControl:OnDynamicInstanceStateChange Active by InstanceSystem, PersistTableID: %d, PersistInstanceID: %d, RegionInstanceID: %d, Flag: %d", TableID, TaskPersistID, InstanceID, self.InstanceActiveFlagMap[TaskPersistID])
    end
  else
    for _, TaskPersistID in ipairs(TaskPersistIDs) do
      self.InstanceActiveFlagMap[TaskPersistID] = (self.InstanceActiveFlagMap[TaskPersistID] or 0) & ~InstanceActiveFlagType.StreamActive
      local InstanceID = self:GetRegionInstanceIDByPersistInstanceID(TaskPersistID)
      local TableID = self:GetTableIDByPersistInstanceID(TaskPersistID)
      _SP.Logger.LogWithGFrameNumber("s_CSM_AC_AreaControl:OnDynamicInstanceStateChange DeActive by InstanceSystem, PersistTableID: %d, PersistInstanceID: %d, RegionInstanceID: %d, Flag: %d", TableID, TaskPersistID, InstanceID, self.InstanceActiveFlagMap[TaskPersistID])
    end
  end
  self:RefreshDynamicInstances()
end

function s_CSM_AC_AreaControl:OnTaskPersistentCreate(Data)
  if not Data then
    _SP.Logger.LogWarn("s_CSM_AC_AreaControl:OnTaskPersistentCreate Data is nil")
    return
  end
  local SystemType = Data.SystemType
  if SystemType ~= _SP.DataManager.DataEnumTypeConfig.ETaskObjectSystemType.AreaControl then
    return
  end
  local TaskPersistID = self.TaskModule:MakeInstanceIDByPersistData(Data)
  if not self:CheckTaskData(Data) then
    return
  end
  self.TaskPersistID2PersistData[TaskPersistID] = Data
  self.InstanceActiveFlagMap[TaskPersistID] = (self.InstanceActiveFlagMap[TaskPersistID] or 0) | InstanceActiveFlagType.TaskActive
  local InstanceID = self:GetRegionInstanceIDByPersistInstanceID(TaskPersistID)
  local bInRegion = self:CheckIsCharacterInRegion(InstanceID)
  local CurX, CurY, CurZ = self.RoleManagerSubModule:GetCharacterLocation()
  _SP.Logger.LogWithGFrameNumber("s_CSM_AC_AreaControl:OnTaskPersistentCreate, PersistTableID: %d, PersistInstanceID: %d, InstanceID: %q, Flag: %d, bInRegion: %s, Location: (%f,%f,%f)", Data.ID, TaskPersistID, Data.TemplateID, self.InstanceActiveFlagMap[TaskPersistID], tostring(bInRegion), CurX, CurY, CurZ)
  if self.InstanceActiveFlagMap[TaskPersistID] ~= self.AllActiveFlag and bInRegion then
    self.InstanceActiveFlagMap[TaskPersistID] = self.AllActiveFlag
    local TableID = self:GetTableIDByPersistInstanceID(TaskPersistID)
    _SP.Logger.LogWithGFrameNumber("s_CSM_AC_AreaControl:OnTaskPersistentCreate Force Active by InRegion, PersistTableID: %d, PersistInstanceID: %d, InstanceID: %d, Flag: %d", TableID, TaskPersistID, InstanceID, self.InstanceActiveFlagMap[TaskPersistID])
  end
  self:RefreshDynamicInstances()
end

function s_CSM_AC_AreaControl:OnTaskPersistentDestroy(Data)
  if not Data then
    return
  end
  local SystemType = Data.SystemType
  if SystemType ~= _SP.DataManager.DataEnumTypeConfig.ETaskObjectSystemType.AreaControl then
    return
  end
  local TaskPersistID = self.TaskModule:MakeInstanceIDByPersistData(Data)
  if not self:CheckTaskData(Data) then
    return
  end
  self.InstanceActiveFlagMap[TaskPersistID] = (self.InstanceActiveFlagMap[TaskPersistID] or 0) & ~InstanceActiveFlagType.TaskActive
  _SP.Logger.LogWithGFrameNumber("s_CSM_AC_AreaControl:OnTaskPersistentDestroy, PersistTableID: %d, PersistInstanceID: %d, InstanceID: %q, Flag: %d", Data.ID, TaskPersistID, Data.TemplateID, self.InstanceActiveFlagMap[TaskPersistID])
  self:RefreshDynamicInstances()
end

function s_CSM_AC_AreaControl:RefreshDynamicInstances()
  for TaskPersistID, ActiveFlag in pairs(self.InstanceActiveFlagMap) do
    local Data = self.TaskPersistID2PersistData[TaskPersistID]
    if Data then
      local InstanceID = Data.TemplateID
      if InstanceID then
        if not self.InstanceID2TaskPersistID[InstanceID] then
          self.InstanceID2TaskPersistID[InstanceID] = TaskPersistID
        else
          local LastPersistID = self.InstanceID2TaskPersistID[InstanceID]
          if LastPersistID ~= TaskPersistID then
            _SP.Logger.LogWarn("s_CSM_AC_AreaControl:RefreshDynamicInstances  InstanceID duplicate, InstanceID: %q, LastPersistID: %q, CurPersistID: %q", InstanceID, LastPersistID, TaskPersistID)
          end
        end
        if ActiveFlag == self.AllActiveFlag then
          self.bNeedUpdate = true
          self.SPSystemFunctionController:AddDynamicInstanceID(InstanceID)
        else
          self.bNeedUpdate = true
          self.SPSystemFunctionController:RemoveDynamicInstanceID(InstanceID)
        end
      else
        _SP.Logger.LogWarn("s_CSM_AC_AreaControl:RefreshDynamicInstances, Config TemplateID is nil, Data: %s", _SP.SPUtil.print_r_dump(Data))
      end
    end
  end
  for TaskPersistID, ActiveFlag in pairs(self.InstanceActiveFlagMap) do
    if 0 == ActiveFlag then
      local Data = self.TaskPersistID2PersistData[TaskPersistID]
      if Data then
        local InstanceID = Data.TemplateID
        if InstanceID then
          self.InstanceID2TaskPersistID[InstanceID] = nil
        end
      end
      self.TaskPersistID2PersistData[TaskPersistID] = nil
      self.InstanceActiveFlagMap[TaskPersistID] = nil
    end
  end
  if self.bNeedUpdate then
    self:OnCoreTick(0.01)
    self.SysController:ApplyAllFunctionStateChange()
  end
end

function s_CSM_AC_AreaControl:CheckTaskData(Data)
  local InstanceID = Data.TemplateID
  if not InstanceID then
    _SP.Logger.LogWarn("s_CSM_AC_AreaControl:CheckTaskData TemplateID is nil, PersistTableID: %d, TaskID: %d", Data.ID, Data.TaskID)
    return false
  end
  if 0 == InstanceID or -1 == InstanceID then
    _SP.Logger.LogWarn("s_CSM_AC_AreaControl:CheckTaskData TemplateID is invalid, PersistTableID: %d, TaskID: %d", Data.ID, Data.TaskID)
    return false
  end
  return true
end

function s_CSM_AC_AreaControl:OnInitializeNetworkData(waitingList)
end

function s_CSM_AC_AreaControl:OnSystemFunctionControllerConfigLoaded()
  self.bConfigLoaded = true
  self.AreaCheckConfigLoadedDelegate:Broadcast()
  if self.WaitingListHandle then
    self.WaitingListHandle:OnWaitingOver()
    self.WaitingListHandle = nil
  end
end

function s_CSM_AC_AreaControl:OnCoreTick(DeltaTime)
  if not self.bStartCheck then
    return
  end
  if not self.SPSystemFunctionController then
    return
  end
  self.CheckAccTime = self.CheckAccTime + DeltaTime
  if not self.bNeedUpdate and self.CheckAccTime < self.SubModuleConfig.AreaCheckInterval then
    return
  end
  self.CheckAccTime = 0
  self.bNeedUpdate = false
  self:HandleInRegionLogic()
end

function s_CSM_AC_AreaControl:HandleInRegionLogic()
  if self:CheckIsInCommonBlockStates() then
    return
  end
  local X, Y, Z = self.RoleManagerSubModule:GetCurrentCharacterLocation()
  self.SPSystemFunctionController:CheckIsInRegionList(X, Y, Z)
  local CurInRegionInstanceIDList = self.SPSystemFunctionController.CurInRegionInstanceIDList
  local Num = CurInRegionInstanceIDList:Num()
  ResetTable(self.TempCurrentInRegionIDMap)
  for i = 1, Num do
    local InstanceID = CurInRegionInstanceIDList:Get(i)
    self.TempCurrentInRegionIDMap[InstanceID] = true
  end
  self:DiffCurInRegionList()
  ResetTable(self.CurrentInRegionIDMap)
  MergeTable(self.CurrentInRegionIDMap, self.TempCurrentInRegionIDMap)
  self:RecoverFuncElementList()
  self:RecoverWaitItemList()
  self:RemoveFuncByRegionList()
  self:AddFuncByRegionList()
  self:HandleFuncItemList()
end

function s_CSM_AC_AreaControl:CheckIsInCommonBlockStates()
  if not self.SystemStateObserver then
    return false
  end
  if not self.SubModuleConfig.CommonBlockStates then
    return false
  end
  local GSDMod = self:GetOtherSubModule("GameplaySystemDispatcher")
  if GSDMod and GSDMod:CheckHasSystemStartedOrQueued(_SP.SystemFunctionController.Config.SystemFunctionType.ScenarioMutex) then
    if self.ParentSubModule.bEnableDebug then
      _SP.Logger.LogWithGFrameNumber("s_CSM_AC_AreaControl:CheckIsInCommonBlockStates, pass by ScenarioMutex")
    end
    return false
  end
  local bBlock = false
  local WorldState = _SP.WorldStateSystem:GetCurrentWorldState()
  if self.SubModuleConfig.CommonBlockStates[WorldState] then
    bBlock = true
  end
  local RoleOutState = self.RoleManagerSubModule:GetRoleOuterState()
  if RoleOutState == UE.ESPRoleState.Battle then
    bBlock = true
  end
  if true == bBlock then
    if WorldState ~= self.RecordBlockState then
      self.RecordBlockState = WorldState
      _SP.Logger.LogFormat("s_CSM_AC_AreaControl:CheckIsInCommonBlockStates, InBlock, WorldState Change, CurState: %s, RoleState: %s", tostring(WorldState), tostring(RoleOutState))
    end
    if RoleOutState ~= self.RecordBlockRoleState then
      self.RecordBlockRoleState = RoleOutState
      _SP.Logger.LogFormat("s_CSM_AC_AreaControl:CheckIsInCommonBlockStates, InBlock, RoleState Change, CurState: %s, RoleState: %s", tostring(WorldState), tostring(RoleOutState))
    end
  else
    if self.RecordBlockState then
      _SP.Logger.LogFormat("s_CSM_AC_AreaControl:CheckIsInCommonBlockStates, UnBlocked, WorldState Change, CurState: %s, RoleState: %s", tostring(WorldState), tostring(RoleOutState))
      self.RecordBlockState = nil
    end
    if self.RecordBlockRoleState then
      _SP.Logger.LogFormat("s_CSM_AC_AreaControl:CheckIsInCommonBlockStates, UnBlocked, RoleState Change, CurState: %s, RoleState: %s", tostring(WorldState), tostring(RoleOutState))
      self.RecordBlockRoleState = nil
    end
  end
  return bBlock
end

function s_CSM_AC_AreaControl:DiffCurInRegionList()
  ResetTable(self.TempNewRegionIDList)
  ResetTable(self.TempRemoveRegionIDList)
  for InstanceID, _ in pairs(self.TempCurrentInRegionIDMap) do
    if not self.CurrentInRegionIDMap[InstanceID] then
      table.insert(self.TempNewRegionIDList, InstanceID)
    end
  end
  for InstanceID, _ in pairs(self.CurrentInRegionIDMap) do
    if not self.TempCurrentInRegionIDMap[InstanceID] then
      table.insert(self.TempRemoveRegionIDList, InstanceID)
    end
  end
  if #self.TempRemoveRegionIDList > 0 then
    table.sort(self.TempRemoveRegionIDList)
  end
end

function s_CSM_AC_AreaControl:AddFuncByRegionList()
  for _, InstanceID in ipairs(self.TempNewRegionIDList) do
    local EnableFuncList, DisableFuncList = self.SPSystemFunctionController:GetFunctionListByID(InstanceID)
    for i = 1, EnableFuncList:Num() do
      local FuncData = EnableFuncList:GetRef(i)
      self:AddFuncToStack(InstanceID, HandleType_Enable, FuncData)
    end
    for i = 1, DisableFuncList:Num() do
      local FuncData = DisableFuncList:GetRef(i)
      self:AddFuncToStack(InstanceID, HandleType_Disable, FuncData)
    end
  end
end

local function IsTableSame(T1, T2)
  for Key, Value in pairs(T1) do
    if T2[Key] ~= Value then
      return false
    end
  end
  for Key, Value in pairs(T2) do
    if T1[Key] ~= Value then
      return false
    end
  end
  return true
end

function s_CSM_AC_AreaControl:IsSysFuncElemSame(Elem1, Elem2)
  if Elem1.HandleType ~= Elem2.HandleType then
    return false
  end
  if not IsTableSame(Elem1.SystemParam, Elem2.SystemParam) then
    return false
  end
  return true
end

function s_CSM_AC_AreaControl:GetFuncTypeCategoryName(FuncType)
  local SystemName = self:GetSystemName(FuncType)
  local CategoryName = self.SubModuleConfig.FuncCategoryNameMap[SystemName]
  if CategoryName then
    return CategoryName
  end
  return SystemName
end

function s_CSM_AC_AreaControl:AddFuncToStack(InstanceID, HandleType, FuncData)
  if not FuncData.SystemName then
    _SP.Logger.LogError("s_CSM_AC_AreaControl:AddFuncToStackByFuncType FuncData.SystemName is nil, InstanceID: %q", InstanceID)
    return
  end
  local FuncType = self.EnumSystemFunctionType[FuncData.SystemName]
  if not FuncType then
    _SP.Logger.LogError("s_CSM_AC_AreaControl:AddFuncToStackByFuncType FuncType is nil, InstanceID: %q, SystemName: %s", InstanceID, FuncData.SystemName)
    return
  end
  local CategoryName = self:GetFuncTypeCategoryName(FuncType)
  local FuncElem = self.FuncElemPool:PopObject()
  FuncElem.InstanceID = InstanceID
  FuncElem.HandleType = HandleType
  FuncElem.SysFuncType = FuncType
  FuncElem.SystemParam = self:MakeSystemFunctionParam(FuncData)
  local Stack = self.FuncStackMap[CategoryName]
  if not Stack then
    Stack = self.StackMapPool:PopObject()
    self.FuncStackMap[CategoryName] = Stack
  end
  local TopElem = Stack[1]
  if not TopElem then
    table.insert(self.TempNeedHandleFuncList, self:MakeWaitItem(FuncElem, WaitType_Handle))
    table.insert(Stack, 1, FuncElem)
  else
    local ThisPriority = self.SPSystemFunctionController:GetInstanceOverlapPriority(InstanceID)
    local ThisIndex, ElemPriority
    for i = 1, #Stack do
      local Elem = Stack[i]
      ElemPriority = self.SPSystemFunctionController:GetInstanceOverlapPriority(Elem.InstanceID)
      if ThisPriority >= ElemPriority then
        table.insert(Stack, i, FuncElem)
        ThisIndex = i
        break
      end
    end
    if not ThisIndex then
      table.insert(Stack, FuncElem)
      _SP.Logger.LogWithGFrameNumber("s_CSM_AC_AreaControl:AddFuncToStack, AddToStackTail, No Effect, InstanceID: %q, SysFuncType: %s", InstanceID, _SP.SystemFunctionController:GetSystemFunctionName(FuncType))
    end
    if 1 == ThisIndex then
      if not self:IsSysFuncElemSame(TopElem, FuncElem) then
        table.insert(self.TempNeedHandleFuncList, self:MakeWaitItem(TopElem, WaitType_Reverse))
        table.insert(self.TempNeedHandleFuncList, self:MakeWaitItem(FuncElem, WaitType_Handle))
        _SP.Logger.LogWithGFrameNumber("s_CSM_AC_AreaControl:AddFuncToStack, UpdateStackTopFunction, InstanceID: %q, SysFuncType: %s, NewTopPriority: %d, OldTopPriority: %d", InstanceID, _SP.SystemFunctionController:GetSystemFunctionName(FuncType), ThisPriority, ElemPriority)
      else
        _SP.Logger.LogWithGFrameNumber("s_CSM_AC_AreaControl:AddFuncToStack, StackTopFunctionSame, InstanceID: %q, SysFuncType: %s, TopPriority: %d", InstanceID, _SP.SystemFunctionController:GetSystemFunctionName(FuncType), ThisPriority)
      end
    end
  end
end

function s_CSM_AC_AreaControl:RemoveFuncByRegionList()
  local Num
  for _, InstanceID in ipairs(self.TempRemoveRegionIDList) do
    local EnableFuncList, DisableFuncList = self.SPSystemFunctionController:GetFunctionListByID(InstanceID)
    Num = EnableFuncList:Num()
    for i = 1, Num do
      local FuncData = EnableFuncList:GetRef(i)
      local SysFuncType = self.EnumSystemFunctionType[FuncData.SystemName]
      self:RemoveFuncFromStack(SysFuncType, InstanceID)
    end
    Num = DisableFuncList:Num()
    for i = 1, Num do
      local FuncData = DisableFuncList:GetRef(i)
      local SysFuncType = self.EnumSystemFunctionType[FuncData.SystemName]
      self:RemoveFuncFromStack(SysFuncType, InstanceID)
    end
  end
end

function s_CSM_AC_AreaControl:RemoveFuncFromStack(FuncType, InstanceID)
  local CategoryName = self:GetFuncTypeCategoryName(FuncType)
  local Stack = self.FuncStackMap[CategoryName]
  if not Stack then
    _SP.Logger.LogWarn("s_CSM_AC_AreaControl:RemoveFuncFromStackByFuncType Stack is nil, FuncType: %q", FuncType)
    return
  end
  local TopElem = Stack[1]
  if not TopElem then
    _SP.Logger.LogWarn("s_CSM_AC_AreaControl:RemoveFuncFromStackByFuncType Stack is empty, FuncType: %q", FuncType)
    return
  end
  local bRemoveStackTop = false
  local Elem
  for Index = #Stack, 1, -1 do
    Elem = Stack[Index]
    if Elem and Elem.InstanceID == InstanceID then
      Elem = table.remove(Stack, Index)
      table.insert(self.TempRecoverFuncElemList, Elem)
      if 1 == Index then
        bRemoveStackTop = true
      end
      break
    end
  end
  if bRemoveStackTop then
    local NewTopElem = Stack[1]
    if NewTopElem then
      if not self:IsSysFuncElemSame(NewTopElem, Elem) then
        table.insert(self.TempNeedHandleFuncList, self:MakeWaitItem(Elem, WaitType_Reverse))
        table.insert(self.TempNeedHandleFuncList, self:MakeWaitItem(NewTopElem, WaitType_Handle))
        _SP.Logger.LogWithGFrameNumber("s_CSM_AC_AreaControl:RemoveFuncFromStack, UpdateStackTopFunction, InstanceID: %q, SysFuncType: %s", InstanceID, _SP.SystemFunctionController:GetSystemFunctionName(FuncType))
      end
    else
      table.insert(self.TempNeedHandleFuncList, self:MakeWaitItem(Elem, WaitType_Reverse))
    end
  end
end

function s_CSM_AC_AreaControl:HandleFuncItemList()
  local CurX, CurY, CurZ = self.RoleManagerSubModule:GetCharacterLocation()
  if #self.TempNeedHandleFuncList > 0 then
    _SP.Logger.LogWithGFrameNumber("s_CSM_AC_AreaControl:HandleFuncItemList, CurLocation: (%f, %f, %f), LastLocation: (%f, %f, %f)", CurX, CurY, CurZ, self.LastX, self.LastY, self.LastZ)
    self.LastX, self.LastY, self.LastZ = CurX, CurY, CurZ
  end
  for _, WaitItem in ipairs(self.TempNeedHandleFuncList) do
    local FuncElem = WaitItem.FuncElem
    if WaitItem.WaitType == WaitType_Handle then
      if FuncElem.HandleType == HandleType_Enable then
        self:EnableFunction(FuncElem.SysFuncType, FuncElem.InstanceID, FuncElem.SystemParam)
      else
        self:DisableFunction(FuncElem.SysFuncType, FuncElem.InstanceID, FuncElem.SystemParam)
      end
    elseif FuncElem.HandleType == HandleType_Enable then
      self:StopEnableFunction(FuncElem.SysFuncType, FuncElem.InstanceID)
    else
      self:StopDisableFunction(FuncElem.SysFuncType, FuncElem.InstanceID)
    end
    self.SysController:ApplyAllFunctionStateChange()
  end
end

function s_CSM_AC_AreaControl:RecoverFuncElementList()
  for _, Elem in ipairs(self.TempRecoverFuncElemList) do
    self.SystemParamPool:PushObject(Elem.SystemParam)
    self.FuncElemPool:PushObject(Elem)
  end
  ResetTable(self.TempRecoverFuncElemList)
end

function s_CSM_AC_AreaControl:RecoverWaitItemList()
  for _, WaitItem in ipairs(self.TempNeedHandleFuncList) do
    self.WaitItemPool:PushObject(WaitItem)
  end
  ResetTable(self.TempNeedHandleFuncList)
  for FuncCateName, Stack in pairs(self.FuncStackMap) do
    if Stack and 0 == #Stack then
      self.StackMapPool:PushObject(Stack)
      self.FuncStackMap[FuncCateName] = nil
    end
  end
end

function s_CSM_AC_AreaControl:MakeWaitItem(FuncElem, WaitType)
  local WaitItem = self.WaitItemPool:PopObject()
  WaitItem.FuncElem = FuncElem
  WaitItem.WaitType = WaitType
  return WaitItem
end

function s_CSM_AC_AreaControl:MakeSystemFunctionParam(FuncData)
  local SysFuncType = self.EnumSystemFunctionType[FuncData.SystemName]
  local SystemParam = self.SystemParamPool:PopObject()
  SystemParam.SysFuncType = SysFuncType
  for Key, Value in pairs(FuncData.SystemParam) do
    SystemParam[Key] = Value
  end
  return SystemParam
end

function s_CSM_AC_AreaControl:GetSystemName(SystemID)
  return _SP.SystemFunctionController:GetSystemNameByID(SystemID)
end

function s_CSM_AC_AreaControl:EnableFunction(SysFuncType, InstanceID, SystemParam)
  local PersistData
  local PersistID = self.InstanceID2TaskPersistID[InstanceID]
  if PersistID then
    PersistData = self.TaskPersistID2PersistData[PersistID]
  end
  if _SP.SystemFunctionController:IsSystemFunctionEnable(SysFuncType) then
    _SP.Logger.LogWithGFrameNumber("s_CSM_AC_AreaControl:EnableFunction, Already Enabled, InstanceID: %q, SysFuncType: %s(%d), PersistID: %q", InstanceID, self:GetSystemName(SysFuncType), SysFuncType, PersistID)
  end
  _SP.SystemFunctionController:SetSystemFunctionEnable(SysFuncType, _SP.DataManager.DataEnumTypeConfig.SystemDisableSource.AreaChecker, {
    InstanceID = InstanceID,
    PersistData = PersistData,
    SystemParam = SystemParam
  })
  _SP.Logger.LogWithGFrameNumber("s_CSM_AC_AreaControl:EnableFunction, InstanceID: %q, SysFuncType: %s(%d), PersistID: %q", InstanceID, self:GetSystemName(SysFuncType), SysFuncType, PersistID)
end

function s_CSM_AC_AreaControl:DisableFunction(SysFuncType, InstanceID, SystemParam)
  local PersistData
  local PersistID = self.InstanceID2TaskPersistID[InstanceID]
  if PersistID then
    PersistData = self.TaskPersistID2PersistData[PersistID]
  end
  _SP.SystemFunctionController:SetSystemFunctionDisable(SysFuncType, _SP.DataManager.DataEnumTypeConfig.SystemDisableSource.AreaChecker, {
    InstanceID = InstanceID,
    PersistData = PersistData,
    SystemParam = SystemParam
  })
  _SP.Logger.LogWithGFrameNumber("s_CSM_AC_AreaControl:DisableFunction, InstanceID: %q, SysFuncType: %s(%d), PersistID: %q", InstanceID, self:GetSystemName(SysFuncType), SysFuncType, PersistID)
end

function s_CSM_AC_AreaControl:StopDisableFunction(SysFuncType, InstanceID)
  _SP.SystemFunctionController:StopSystemFunctionDisable(SysFuncType, _SP.DataManager.DataEnumTypeConfig.SystemDisableSource.AreaChecker)
  _SP.Logger.LogWithGFrameNumber("s_CSM_AC_AreaControl:StopDisableFunction, InstanceID: %q, SysFuncType: %s(%d)", InstanceID, self:GetSystemName(SysFuncType), SysFuncType)
end

function s_CSM_AC_AreaControl:StopEnableFunction(SysFuncType, InstanceID)
  _SP.SystemFunctionController:StopSystemFunctionEnable(SysFuncType, _SP.DataManager.DataEnumTypeConfig.SystemDisableSource.AreaChecker)
  _SP.Logger.LogWithGFrameNumber("s_CSM_AC_AreaControl:StopEnableFunction, InstanceID: %q, SysFuncType: %s(%d)", InstanceID, self:GetSystemName(SysFuncType), SysFuncType)
end

function s_CSM_AC_AreaControl:OnActive()
  self.bStartCheck = true
  self.bNeedUpdate = true
end

function s_CSM_AC_AreaControl:OnClear(waitingList)
end

function s_CSM_AC_AreaControl:GetRoughBoxSize(InstanceID)
  if not self.SPSystemFunctionController then
    return 0, 0, 0
  end
  return self.SPSystemFunctionController:GetRoughBoxSize(InstanceID, nil, nil, nil)
end

function s_CSM_AC_AreaControl:CheckIsInRegionByID(X, Y, Z, InstanceID)
  if not self.SPSystemFunctionController then
    return false
  end
  return self.SPSystemFunctionController:CheckIsInRegionByID(X, Y, Z, InstanceID)
end

function s_CSM_AC_AreaControl:CheckIsCharacterInRegion(InstanceID)
  if not self.RoleManagerSubModule then
    return false
  end
  local X, Y, Z = self.RoleManagerSubModule:GetCurrentCharacterLocation()
  return self:CheckIsInRegionByID(X, Y, Z, InstanceID)
end

function s_CSM_AC_AreaControl:GetRegionInstanceIDByPersistInstanceID(PersistInstanceID)
  local PersistConfig = self.TaskInfoSystem:GetPersistConfigByInstanceID(PersistInstanceID)
  if not PersistConfig then
    _SP.Logger.LogWarn("s_CSM_AC_AreaControl:GetRegionInstanceIDByPersistInstanceID PersistConfig is nil, PersistInstanceID: %d", PersistInstanceID)
  end
  return PersistConfig and PersistConfig.TemplateID or -1
end

function s_CSM_AC_AreaControl:GetTableIDByPersistInstanceID(PersistInstanceID)
  local PersistConfig = self.TaskInfoSystem:GetPersistConfigByInstanceID(PersistInstanceID)
  if not PersistConfig then
    _SP.Logger.LogWarn("s_CSM_AC_AreaControl:GetRegionInstanceIDByPersistInstanceID PersistConfig is nil, PersistInstanceID: %d", PersistInstanceID)
  end
  return PersistConfig and PersistConfig.ID or -1
end

return s_CSM_AC_AreaControl
