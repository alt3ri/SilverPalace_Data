local s_CSM_DO_s_common_DestructableObjectManager = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_DO_s_common_DestructableObjectManager:OnConstruct(WaitingList)
  _SP.Logger.Log(string.format("s_CSM_DO_s_common_DestructableObjectManager:OnConstruct"))
  self.DataTableLoadedID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnDOTemplateDataTableLoaded, self, self.CPPCallBack_OnDOTemplateDataTableLoaded)
  self.DOInstanceDatasList = {}
  self.DOInstancesList = {}
  self:InitDataTable()
  self.Timer_CreateInstance = _SP.DeclarationUtil.LuaTimerEvent()
  self.Timer_CreateInstance:Bind(self, self.OnCreateDOInstance)
  self.PendingCreateList = {}
  self.PendingDestroyList = {}
  self.PerfGroupCount = 0
  self.PerfSubCount = 0
  self.PerfSkipSubCount = 0
  local DOSystem = self:GetDOManager()
  if nil == DOSystem then
    _SP.Logger.LogWarn(string.format("s_CSM_DO_s_common_DestructableObjectManager:OnConstruct DOSystem not found"))
    return
  end
  DOSystem:InitDOSystemConfig(self.ParentSubModule.SubModuleConfig.DestructableObjectSystemConfig)
  self.WaitingListHandle = WaitingList:RegisterWaitingList("DO_System")
end

function s_CSM_DO_s_common_DestructableObjectManager:OnInitialize()
  _SP.Logger.Log(string.format("s_CSM_DO_s_common_DestructableObjectManager:OnInitialize"))
  self:ConfigureSignificanceLevels()
  self.DynamicScaleChangeEventID = _SP.DynamicScaleSystem:RegisterCurrentScaleLevelChangedDelegate(self, self.OnDynamicScaleChange)
  self:OnDynamicScaleChange()
  local InstanceSystem = self.ParentSubModule.MainModule:GetSubModule("InstanceSystemModule")
  if nil ~= InstanceSystem then
    self.SystemNameIndex = UE.ESPLESystemType.DestructableObjectEditMode
    self.InstanceStateChangeBindID = InstanceSystem:RegisterOnInstanceStateChangeEvent(self.SystemNameIndex, self, self.OnInstanceStateChange)
  end
  self:Initialize_SubLevelDO()
end

function s_CSM_DO_s_common_DestructableObjectManager:OnUnInitialize()
  _SP.Logger.Log(string.format("s_CSM_DO_s_common_DestructableObjectManager:OnUnInitialize"))
  self:UnInitialize_SubLevelDO()
  local InstanceSystem = self.ParentSubModule.MainModule:GetSubModule("InstanceSystemModule")
  if nil ~= InstanceSystem and nil ~= self.InstanceStateChangeBindID then
    InstanceSystem:UnRegisterOnInstanceStateChangeEvent(self.SystemNameIndex, self.InstanceStateChangeBindID)
    self.InstanceStateChangeBindID = nil
  end
  if nil ~= self.DynamicScaleChangeEventID then
    _SP.DynamicScaleSystem:UnRegisterCurrentScaleLevelChangedDelegate(self.DynamicScaleChangeEventID)
    self.DynamicScaleChangeEventID = nil
  end
  self.DOInstanceDatasList = nil
  self.DOInstancesList = nil
  self.DOInstanceTable = nil
  self.DOGroupTable = nil
  self.DOSystem = nil
  self.PendingCreateList = {}
  self.PendingDestroyList = {}
  if nil ~= self.Timer_CreateInstance then
    self.Timer_CreateInstance:UnBind()
    self.Timer_CreateInstance:Reset()
    self.Timer_CreateInstance = nil
  end
end

function s_CSM_DO_s_common_DestructableObjectManager:ConfigureSignificanceLevels()
  local ScalePlatform = _SP.DynamicScaleSystem:GetScalePlatform()
  local ScaleLevel = _SP.DynamicScaleSystem:GetCurrentScaleLevel()
  local PlatformConfig = self.ParentSubModule.SubModuleConfig.DynamicSignificanceLevelConfig[ScalePlatform]
  local SignificanceConfig = PlatformConfig and PlatformConfig[ScaleLevel]
  if nil == SignificanceConfig then
    return
  end
  local DOSystem = self:GetDOManager()
  if nil == DOSystem then
    return
  end
  local SignificanceLevelArray = UE.TArray(UE.FSPInteractingObjectSignificanceLevelDetail)
  for _, SignificanceLevelData in ipairs(SignificanceConfig) do
    local SignificanceLevelDetail = UE.FSPInteractingObjectSignificanceLevelDetail()
    SignificanceLevelDetail.SignificanceScale = SignificanceLevelData.SignificanceScale
    SignificanceLevelDetail.TickInterval = SignificanceLevelData.TickInterval
    SignificanceLevelArray:Add(SignificanceLevelDetail)
  end
  DOSystem:SetSignificanceLevelData(SignificanceLevelArray)
end

function s_CSM_DO_s_common_DestructableObjectManager:OnActive(WaitingList)
  local DOSystem = self:GetDOManager()
  if nil == DOSystem then
    _SP.Logger.Log(string.format("s_CSM_DO_s_common_DestructableObjectManager UDestructableObjectManager is nil"))
    return
  end
  DOSystem:EnableSystem()
end

function s_CSM_DO_s_common_DestructableObjectManager:SetCreateInstanceUpdateTime(InValue)
  self.CreateInstanceUpdateTime = InValue
  if self.Timer_CreateInstance ~= nil then
    self.Timer_CreateInstance:Reset()
    self.Timer_CreateInstance:Start(true, self.CreateInstanceUpdateTime)
  end
end

function s_CSM_DO_s_common_DestructableObjectManager:OnCoreTick(DeltaTime)
  if self.ParentSubModule:IsGlobalSystemPauseActive(UE.ESPGameSystemPauseType.UIOpen) then
    return
  end
  if self.Timer_CreateInstance ~= nil and self.Timer_CreateInstance:IsStart() then
    self.Timer_CreateInstance:TickEvent(DeltaTime)
  end
  local OperationCount = 0
  if nil ~= self.PendingDestroyList then
    for InstanceID, _ in pairs(self.PendingDestroyList) do
      local value = self.PendingDestroyList[InstanceID]
      if nil ~= value and OperationCount < self.FrameDestroyNum then
        OperationCount = OperationCount + 1
        self.PendingDestroyList[InstanceID] = nil
        self:DestroyDOInstance(InstanceID)
      else
        break
      end
    end
  end
end

function s_CSM_DO_s_common_DestructableObjectManager:OnClear(WaitingList)
  _SP.CppEventCenter:UnRegisterCppEvent(self.DataTableLoadedID)
  self.DataTableLoadedID = nil
  local DOSystem = self:GetDOManager()
  if nil == DOSystem then
    _SP.Logger.Log(string.format("s_CSM_DO_s_common_DestructableObjectManager UDestructableObjectManager is nil"))
    return
  end
  DOSystem:DisableSystem()
end

function s_CSM_DO_s_common_DestructableObjectManager:GetDOManager()
  if self.DOSystem ~= nil then
    return self.DOSystem
  end
  local DOSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UDestructableObjectManager.StaticClass())
  if nil == DOSystem then
    _SP.Logger.LogWarn(string.format("s_CSM_DO_s_common_DestructableObjectManager:GetDOManager DOSystem not found"))
    return
  end
  self.DOSystem = DOSystem
  return DOSystem
end

function s_CSM_DO_s_common_DestructableObjectManager:InitDataTable()
  self.DOInstanceTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_DOInstanceSheetName)
  self.DOGroupTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_DOGroupSheet)
end

function s_CSM_DO_s_common_DestructableObjectManager:OnInstanceStateChange(InstanceState, SystemNameIndex, InstanceIDs)
  local SwitchState = UE.ESPLEInstancesState
  if SystemNameIndex ~= self.SystemNameIndex then
    return
  end
  local CreateCount, ActiveCount, DeactiveCount, DestroyCount, InvalidCount = 0, 0, 0, 0, 0
  self.PerfGroupCount = 0
  self.PerfSubCount = 0
  self.PerfSkipSubCount = 0
  for _, id in pairs(InstanceIDs) do
    if self.DOInstanceTable[id] == nil and nil == self.DOGroupTable[id] then
      InvalidCount = InvalidCount + 1
      _SP.Logger.LogWarn(string.format("s_CSM_DO_s_common_DestructableObjectManager:OnInstanceStateChange, id don't exsit = %d", id))
    elseif InstanceState == SwitchState.Load then
      self:TryCreateDOInstance(id)
    elseif InstanceState == SwitchState.Active then
      if nil == self.DOInstancesList[id] then
        CreateCount = CreateCount + 1
        self:CreateDOInstance(id)
      end
      ActiveCount = ActiveCount + 1
      self:ActiveDestructableObject(id, true)
    elseif InstanceState == SwitchState.Deactive then
      if nil ~= self.DOInstancesList[id] then
        DeactiveCount = DeactiveCount + 1
        self:DeactiveDestructableObject(id)
      end
    elseif InstanceState == SwitchState.Unload then
      DestroyCount = DestroyCount + 1
      self:TryDestroyDOInstance(id)
    end
  end
end

function s_CSM_DO_s_common_DestructableObjectManager:OnCreateDOInstance()
  local OperationCount = 0
  local VisibilityModule = self.ParentSubModule.MainModule:GetSubModule("VisibilityModule")
  if nil == VisibilityModule then
    return
  end
  local IsVisibility, CameraDistance
  local x, y, z = 0, 0, 0
  local Radius = 0
  if nil ~= self.DOInstancesList then
    for InstanceID, value in pairs(self.DOInstancesList) do
      if nil ~= value then
        Radius = value and self.DeactiveRadius or self.LoadRadius
        x, y, z = self:GetLocationByInstanceID(InstanceID)
        IsVisibility, CameraDistance = VisibilityModule:CheckStaticObjectVisibility(InstanceID, self.SystemNameIndex, x, y, z, Radius)
        if IsVisibility ~= value then
          if IsVisibility then
            self:ActiveDestructableObject(InstanceID, false)
          else
            self:DeactiveDestructableObject(InstanceID)
          end
        end
      end
    end
  end
  x, y, z = 0, 0, 0
  if nil ~= self.PendingCreateList then
    for InstanceID, value in pairs(self.PendingCreateList) do
      if nil ~= value then
        x, y, z = self:GetLocationByInstanceID(InstanceID)
        IsVisibility, CameraDistance = VisibilityModule:CheckStaticObjectVisibility(InstanceID, self.SystemNameIndex, x, y, z, self.LoadRadius)
        if IsVisibility then
          if OperationCount < self.FrameCreateNum then
            OperationCount = OperationCount + 1
            self.PendingCreateList[InstanceID] = nil
            if nil == self.DOInstancesList[InstanceID] then
              self:CreateDOInstance(InstanceID)
            end
          else
            break
          end
        end
      end
    end
  end
end

function s_CSM_DO_s_common_DestructableObjectManager:ClearPendingFlag(DOInstanceID, bClearCreateList, bClearDestroyList)
  if bClearDestroyList and self.PendingDestroyList[DOInstanceID] ~= nil then
    self.PendingDestroyList[DOInstanceID] = nil
  end
  if bClearCreateList and nil ~= self.PendingCreateList[DOInstanceID] then
    self.PendingCreateList[DOInstanceID] = nil
  end
end

function s_CSM_DO_s_common_DestructableObjectManager:TryCreateDOInstance(DOInstanceID)
  if self.PendingDestroyList[DOInstanceID] ~= nil then
    self.PendingDestroyList[DOInstanceID] = nil
  end
  self.PendingCreateList[DOInstanceID] = true
  if self:IsDestructableGroup(DOInstanceID) then
    if nil == self.DOInstanceDatasList[DOInstanceID] and nil ~= self.DOGroupTable[DOInstanceID] then
      self.DOInstanceDatasList[DOInstanceID] = self.DOGroupTable[DOInstanceID]
    end
  elseif nil == self.DOInstanceDatasList[DOInstanceID] and nil ~= self.DOInstanceTable[DOInstanceID] then
    self.DOInstanceDatasList[DOInstanceID] = self.DOInstanceTable[DOInstanceID]
  end
end

function s_CSM_DO_s_common_DestructableObjectManager:TryDestroyDOInstance(DOInstanceID)
  if self.PendingCreateList[DOInstanceID] ~= nil then
    self.PendingCreateList[DOInstanceID] = nil
  end
  self.PendingDestroyList[DOInstanceID] = true
end

function s_CSM_DO_s_common_DestructableObjectManager:CreateDOInstance(DOInstanceID)
  if self:IsDestructableGroup(DOInstanceID) then
    self:CreateGroupDestructableObject(DOInstanceID)
    return
  end
  if self.DOInstanceTable[DOInstanceID] == nil then
    _SP.Logger.LogWarn(string.format("s_CSM_DO_s_common_DestructableObjectManager:CreateDOInstance, not found DOInstanceData, DOInstanceID=%d", DOInstanceID))
    return
  end
  if nil == self.DOInstanceDatasList[DOInstanceID] then
    self.DOInstanceDatasList[DOInstanceID] = self.DOInstanceTable[DOInstanceID]
  end
  local DOSystem = self:GetDOManager()
  if nil == DOSystem then
    _SP.Logger.LogWarn(string.format("s_CSM_DO_s_common_DestructableObjectManager:CreateDOInstance DOSystem not found"))
    return
  end
  self:ClearPendingFlag(DOInstanceID, true, false)
  self.DOInstancesList[DOInstanceID] = false
  local DOData = self.DOInstanceTable[DOInstanceID]
  DOSystem:CreateDestructableObject(DOInstanceID, DOData.High, DOData.Medium, DOData.Low, DOData.Location.x, DOData.Location.y, DOData.Location.z, DOData.Rotation.pitch, DOData.Rotation.yaw, DOData.Rotation.roll)
end

function s_CSM_DO_s_common_DestructableObjectManager:CreateGroupDestructableObject(GroupInstanceID)
  local DOSystem = self:GetDOManager()
  if nil == DOSystem then
    _SP.Logger.LogWarn(string.format("s_CSM_DO_s_common_DestructableObjectManager:CreateGroupDestructableObject DOSystem not found"))
    return
  end
  if nil == self.DOInstanceDatasList[GroupInstanceID] then
    self.DOInstanceDatasList[GroupInstanceID] = self.DOGroupTable[GroupInstanceID]
  end
  self:ClearPendingFlag(GroupInstanceID, true, false)
  self.DOInstancesList[GroupInstanceID] = false
  self.PerfGroupCount = self.PerfGroupCount + 1
  local GroupData = self.DOGroupTable[GroupInstanceID]
  DOSystem:CreateGroupDestructableObject(GroupInstanceID, GroupData.Location.x, GroupData.Location.y, GroupData.Location.z, GroupData.Rotation.pitch, GroupData.Rotation.yaw, GroupData.Rotation.roll)
  for _, DOInstanceID in ipairs(GroupData.GroupIDs) do
    local DOData = self.DOInstanceTable[DOInstanceID]
    if nil ~= DOData then
      self.PerfSubCount = self.PerfSubCount + 1
      DOSystem:CreateSubDestructableObject(GroupInstanceID, DOInstanceID, DOData.High, DOData.Medium, DOData.Low, DOData.Location.x, DOData.Location.y, DOData.Location.z, DOData.Rotation.pitch, DOData.Rotation.yaw, DOData.Rotation.roll)
    else
      self.PerfSkipSubCount = self.PerfSkipSubCount + 1
    end
  end
end

function s_CSM_DO_s_common_DestructableObjectManager:ActiveDestructableObject(DOInstanceID, NeedToReset)
  if self.DOInstancesList[DOInstanceID] == true then
    return
  end
  local DOSystem = self:GetDOManager()
  if nil == DOSystem then
    _SP.Logger.LogWarn(string.format("s_CSM_DO_s_common_DestructableObjectManager:ActiveDestructableObject DOSystem not found"))
    return
  end
  self.DOInstancesList[DOInstanceID] = true
  DOSystem:ActiveDestructableObject(DOInstanceID, NeedToReset)
end

function s_CSM_DO_s_common_DestructableObjectManager:DeactiveDestructableObject(DOInstanceID)
  if self.DOInstancesList[DOInstanceID] == false then
    return
  end
  local DOSystem = self:GetDOManager()
  if nil == DOSystem then
    _SP.Logger.LogWarn(string.format("s_CSM_DO_s_common_DestructableObjectManager:DeactiveDestructableObject DOSystem not found"))
    return
  end
  self.DOInstancesList[DOInstanceID] = false
  DOSystem:DeactiveDestructableObject(DOInstanceID)
end

function s_CSM_DO_s_common_DestructableObjectManager:DestroyDOInstance(DOInstanceID)
  local DOSystem = self:GetDOManager()
  if nil == DOSystem then
    _SP.Logger.LogWarn(string.format("s_CSM_DO_s_common_DestructableObjectManager:DestroyDOInstance DOSystem not found"))
    return
  end
  local DOInstance = self.DOInstancesList[DOInstanceID]
  if nil == DOInstance then
    return
  end
  self:ClearPendingFlag(DOInstanceID, false, true)
  self.DOInstancesList[DOInstanceID] = nil
  DOSystem:DestroyDestructableObject(DOInstanceID)
end

function s_CSM_DO_s_common_DestructableObjectManager:GetInteractingSystem()
  if self.InteractingSystem ~= nil then
    return self.InteractingSystem
  end
  local InteractingSubModule = self.ParentSubModule.MainModule:GetSubModule("InteractingObjectSubModule")
  if InteractingSubModule then
    self.InteractingSystem = InteractingSubModule:GetSubModuleSystem("ObjectLoaderSystem")
  end
  return self.InteractingSystem
end

function s_CSM_DO_s_common_DestructableObjectManager:CPPCallBack_OnDOTemplateDataTableLoaded()
  if self.WaitingListHandle then
    self.WaitingListHandle:OnWaitingOver()
    self.WaitingListHandle = nil
  end
end

function s_CSM_DO_s_common_DestructableObjectManager:SetLoadRadius(LoadRadius)
  self.LoadRadius = LoadRadius
end

function s_CSM_DO_s_common_DestructableObjectManager:SetDeactiveRadius(DeactiveRadius)
  self.DeactiveRadius = DeactiveRadius
end

function s_CSM_DO_s_common_DestructableObjectManager:SetChaosEnable(bEnable)
  if nil == bEnable then
    return
  end
  self.bChaosEnable = bEnable
  local DOSystem = self:GetDOManager()
  if nil == DOSystem then
    _SP.Logger.LogWarn(string.format("s_CSM_DO_s_common_DestructableObjectManager:DestroyDOInstance DOSystem not found"))
    return
  end
  DOSystem:SetChaosEnable(bEnable)
end

function s_CSM_DO_s_common_DestructableObjectManager:SetCurrentTemplateType(InTemplateType)
  if nil == InTemplateType then
    return
  end
  self.DestructableTemplateType = InTemplateType
  local DOSystem = self:GetDOManager()
  if nil == DOSystem then
    _SP.Logger.LogWarn(string.format("s_CSM_DO_s_common_DestructableObjectManager:DestroyDOInstance DOSystem not found"))
    return
  end
  DOSystem:SetCurrentTemplateType(InTemplateType)
end

function s_CSM_DO_s_common_DestructableObjectManager:GetDestructableObjectManager()
  local DOSystem = self:GetDOManager()
  if nil == DOSystem then
    _SP.Logger.LogWarn(string.format("s_CSM_DO_s_common_DestructableObjectManager:OnConstruct DOSystem not found"))
    return nil
  end
  return DOSystem
end

function s_CSM_DO_s_common_DestructableObjectManager:SetCurrentFrameCreateNum(InFrameCreateNum)
  if nil == InFrameCreateNum then
    return
  end
  self.FrameCreateNum = InFrameCreateNum
end

function s_CSM_DO_s_common_DestructableObjectManager:SetCurrentFrameDestroyNum(InFrameDestroyNum)
  if nil == InFrameDestroyNum then
    return
  end
  self.FrameDestroyNum = InFrameDestroyNum
end

function s_CSM_DO_s_common_DestructableObjectManager:OnDynamicScaleChange()
  local ScalePlatform = _SP.DynamicScaleSystem:GetScalePlatform()
  local ScaleLevel = _SP.DynamicScaleSystem:GetCurrentScaleLevel()
  local LevelConfig
  local PlatformConfig = self.ParentSubModule.SubModuleConfig.DynamicScaleConfig[ScalePlatform]
  if nil ~= PlatformConfig then
    LevelConfig = PlatformConfig[ScaleLevel]
    if nil == LevelConfig then
      _SP.Logger.LogWarn(string.format("[DestructableObject] Not found %d scale platform config, Use default config", ScaleLevel))
    end
  else
    _SP.Logger.LogWarn(string.format("[DestructableObject] Not found %d scale platform config, Use default config ", ScalePlatform))
  end
  if nil == LevelConfig then
    LevelConfig = self.ParentSubModule.SubModuleConfig.DynamicScaleConfig[-1]
  end
  self.FrameCreateNum = LevelConfig.FrameCreateNum
  self.FrameDestroyNum = LevelConfig.FrameDestroyNum
  self.LoadRadius = LevelConfig.LoadRadius
  self.DeactiveRadius = LevelConfig.DeactiveRadius
  self:SetCreateInstanceUpdateTime(LevelConfig.CreateInstanceUpdateTime)
  self:SetChaosEnable(LevelConfig.ChaosEnable)
  self:SetCurrentTemplateType(LevelConfig.DestructableTemplateType)
end

function s_CSM_DO_s_common_DestructableObjectManager:RecoverAllDestructableObject()
  local DOSystem = self:GetDOManager()
  if nil == DOSystem then
    _SP.Logger.LogWarn(string.format("s_CSM_DO_s_common_DestructableObjectManager:RecoverAllDestructableObject DOSystem not found"))
    return
  end
  for key, value in pairs(self.DOInstancesList) do
    if nil ~= value then
      self.DOInstancesList[key] = true
      DOSystem:ActiveDestructableObject(key, true)
    end
  end
end

function s_CSM_DO_s_common_DestructableObjectManager:HideAllDestructableObject()
  local DOSystem = self:GetDOManager()
  if nil == DOSystem then
    _SP.Logger.LogWarn(string.format("s_CSM_DO_s_common_DestructableObjectManager:HideAllDestructableObject DOSystem not found"))
    return
  end
  for key, value in pairs(self.DOInstancesList) do
    if nil ~= value then
      self.DOInstancesList[key] = false
      DOSystem:DeactiveDestructableObject(key)
    end
  end
end

function s_CSM_DO_s_common_DestructableObjectManager:IsDestructableGroup(GroupInstanceID)
  return self.DOGroupTable ~= nil and self.DOGroupTable[GroupInstanceID] ~= nil
end

function s_CSM_DO_s_common_DestructableObjectManager:Initialize_SubLevelDO()
  self.SubLevelDOMap = {}
  if self.DOInstanceTable == nil then
    return
  end
  local GroupedInstances = {}
  if nil ~= self.DOGroupTable then
    for GroupID, GroupData in pairs(self.DOGroupTable) do
      local SubLevelID
      for _, InstanceID in ipairs(GroupData.GroupIDs) do
        local InstanceData = self.DOInstanceTable[InstanceID]
        if InstanceData and InstanceData.LocatedSubLevelID > 0 then
          SubLevelID = InstanceData.LocatedSubLevelID
        end
      end
      if SubLevelID then
        for _, InstanceID in ipairs(GroupData.GroupIDs) do
          GroupedInstances[InstanceID] = true
        end
        if not self.SubLevelDOMap[SubLevelID] then
          self.SubLevelDOMap[SubLevelID] = {
            GroupIDs = {},
            InstanceIDs = {}
          }
        end
        table.insert(self.SubLevelDOMap[SubLevelID].GroupIDs, GroupID)
      end
    end
  end
  for InstanceID, InstanceData in pairs(self.DOInstanceTable) do
    if InstanceData.LocatedSubLevelID > 0 and not GroupedInstances[InstanceID] then
      local SubLevelID = InstanceData.LocatedSubLevelID
      if not self.SubLevelDOMap[SubLevelID] then
        self.SubLevelDOMap[SubLevelID] = {
          GroupIDs = {},
          InstanceIDs = {}
        }
      end
      table.insert(self.SubLevelDOMap[SubLevelID].InstanceIDs, InstanceID)
    end
  end
  local SubLevelStreamingModule = _SP.ModuleManager:GetSubModule("SubLevelStreaming")
  if SubLevelStreamingModule then
    self.SubLevelTransitionBindID = SubLevelStreamingModule:RegisterSubLevelTransition(self, self.OnSubLevelDOTransition)
  end
  local SubLevelCount = 0
  for _ in pairs(self.SubLevelDOMap) do
    SubLevelCount = SubLevelCount + 1
  end
end

function s_CSM_DO_s_common_DestructableObjectManager:UnInitialize_SubLevelDO()
  if self.SubLevelTransitionBindID ~= nil then
    local SubLevelStreamingModule = _SP.ModuleManager:GetSubModule("SubLevelStreaming")
    if SubLevelStreamingModule then
      SubLevelStreamingModule:UnregisterSubLevelTransition(self.SubLevelTransitionBindID)
    end
    self.SubLevelTransitionBindID = nil
  end
  self.SubLevelDOMap = nil
end

function s_CSM_DO_s_common_DestructableObjectManager:OnSubLevelDOTransition(TransitionType, SubLevelID)
  if self.SubLevelDOMap == nil then
    return
  end
  local SubLevelDOData = self.SubLevelDOMap[SubLevelID]
  if nil == SubLevelDOData then
    return
  end
  if TransitionType == UE.ESPStreamingTransitionType.MakingVisible then
    for _, GroupID in ipairs(SubLevelDOData.GroupIDs) do
      self:TryCreateDOInstance(GroupID)
    end
    for _, InstanceID in ipairs(SubLevelDOData.InstanceIDs) do
      self:TryCreateDOInstance(InstanceID)
    end
  elseif TransitionType == UE.ESPStreamingTransitionType.Hiding then
    for _, GroupID in ipairs(SubLevelDOData.GroupIDs) do
      self:TryDestroyDOInstance(GroupID)
    end
    for _, InstanceID in ipairs(SubLevelDOData.InstanceIDs) do
      self:TryDestroyDOInstance(InstanceID)
    end
  end
end

function s_CSM_DO_s_common_DestructableObjectManager:GetLocationByInstanceID(InInstanceID)
  if self.DOInstanceDatasList[InInstanceID] ~= nil then
    return self.DOInstanceDatasList[InInstanceID].Location.x, self.DOInstanceDatasList[InInstanceID].Location.y, self.DOInstanceDatasList[InInstanceID].Location.z
  end
  _SP.Logger.LogWarn(string.format("[s_common_DestructableObjectManager:GetLocationByInstanceID] Not found %d Instance Data ", InInstanceID))
  return 0, 0, 0
end

return s_CSM_DO_s_common_DestructableObjectManager
