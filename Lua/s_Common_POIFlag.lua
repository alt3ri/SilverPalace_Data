local s_Common_POIFlag = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local EnumSourceTable = _SP.DataManager.DataEnumTypeConfig.SystemDisableSource

function s_Common_POIFlag:OnConstruct()
  self.RawPOIFlagTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_POIFlag)
  self.InteractingEntityID = self.ParentSubModule.SubModuleConfig.InteractingEntityID
  self.ShowDistance = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_POIFlagConfig, "ShowDistance")) or 5000
  self.HideDistance = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_POIFlagConfig, "HideDistance")) or 7000
  self.SystemNameIndex = nil
  self.InstanceStateChangeBindID = nil
  self.DynamicInstanceStateChangeBindID = nil
  self.ActiveInstances = {}
  self.InstancePool = {}
  self.POITaskType = _SP.DataManager.DataEnumTypeConfig.EGameTaskType.POIQuest
  self.InteractingObjectModule = nil
  self.bHideAllPOIFlag = false
  self.bPOIFlagSettingVisible = false
  self.bRidingFlyState = false
  self.bIgnoreRidingFlyCondition = false
  self.CloseShowDistance = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_POIFlagConfig, "CloseShowDistance")) or 600
  self.CloseHideDistance = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_POIFlagConfig, "CloseHideDistance")) or 500
  self.ShowHeight = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_POIFlagConfig, "ShowHeight")) or 0
  self.HideHeight = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_POIFlagConfig, "HideHeight")) or 0
  self.POIFlagVisibleSettingID = self.ParentSubModule.SubModuleConfig.POIFlagVisibleSettingID
  self.DefaultVisibleSettingValue = self.ParentSubModule.SubModuleConfig.DefaultVisibleSettingValue or 1
  self.SettingChangeHandle = nil
  self.RidingFlyStateHandle = nil
  self.SystemStateObserver = nil
end

function s_Common_POIFlag:OnInitialize()
  local InstanceEventSource = self.ParentSubModule.MainModule:GetSubModule("InstanceConflict")
  if nil == InstanceEventSource then
    InstanceEventSource = self.ParentSubModule.MainModule:GetSubModule("InstanceSystemModule")
  end
  if nil ~= InstanceEventSource then
    self.SystemNameIndex = UE.ESPLESystemType.POIFlagEditMode or 31
    local InstanceSystemModule = self.ParentSubModule.MainModule:GetSubModule("InstanceSystemModule")
    if InstanceSystemModule then
      InstanceSystemModule:RegisterSystemNameIndex(self.SystemNameIndex)
    end
    self.InstanceStateChangeBindID = InstanceEventSource:RegisterOnInstanceStateChangeEvent(self.SystemNameIndex, self, self.OnInstanceStateChange)
    InstanceEventSource:RegisterDynamicSystemNameIndex(self.SystemNameIndex)
    self.DynamicInstanceStateChangeBindID = InstanceEventSource:RegisterOnDynamicInstanceStateChangeEvent(self, self.OnDynamicInstanceStateChange)
  end
  self.InteractingObjectModule = _SP.ModuleManager.CurrentModule:GetSubModule("InteractingObjectSubModule")
  self.SystemStateObserver = self.ParentSubModule.MainModule:GetSubModule("SystemStateObserver")
  if self.SystemStateObserver then
    self.RidingFlyStateHandle = self.SystemStateObserver:RegisterStateChanged(EnumSourceTable.RidingFly, self, self.OnFlyingStateChanged)
  end
  self.SettingChangeHandle = _SP.GameSettingSystem:RegisterGameSettingChangedDelegate(self, self.OnSettingChanged)
  local TaskSystem = _SP.ModuleManager:GetSubModule("GameTaskSystem")
  if TaskSystem and TaskSystem:GetSubModuleSystem("TaskInfoSystem") then
    self.TaskInfoSystem = TaskSystem:GetSubModuleSystem("TaskInfoSystem")
    if self.TaskInfoSystem then
      self.OnTaskSuccessHandle = self.TaskInfoSystem.MultiCastDelegate_OnTaskSuccess:Register(self, self.OnTaskSuccess)
    end
  end
  self:CreateObjectPool()
  self:ApplyPOIFlagVisibleSetting()
end

function s_Common_POIFlag:CreateObjectPool()
  for i = 1, self.ParentSubModule.SubModuleConfig.InstancePoolSize do
    local Object = _SP.MakeClass(self.ParentSubModule.SubModuleConfig.InstanceLuaPath).New()
    table.insert(self.InstancePool, Object)
  end
end

function s_Common_POIFlag:OnUnInitialize()
  if self.SettingChangeHandle then
    _SP.GameSettingSystem:UnRegisterGameSettingChangedDelegate(self.SettingChangeHandle)
    self.SettingChangeHandle = nil
  end
  if self.SystemStateObserver and self.RidingFlyStateHandle then
    self.SystemStateObserver:UnRegisterStateChanged(EnumSourceTable.RidingFly, self.RidingFlyStateHandle)
    self.RidingFlyStateHandle = nil
  end
  if self.OnTaskSuccessHandle then
    self.TaskInfoSystem.MultiCastDelegate_OnTaskSuccess:UnRegister(self.OnTaskSuccessHandle)
    self.OnTaskSuccessHandle = nil
  end
  self.TaskInfoSystem = nil
  local InstanceEventSource = self.ParentSubModule.MainModule:GetSubModule("InstanceConflict")
  if nil == InstanceEventSource then
    InstanceEventSource = self.ParentSubModule.MainModule:GetSubModule("InstanceSystemModule")
  end
  if nil ~= InstanceEventSource then
    if nil ~= self.InstanceStateChangeBindID then
      InstanceEventSource:UnRegisterOnInstanceStateChangeEvent(self.SystemNameIndex, self.InstanceStateChangeBindID)
      self.InstanceStateChangeBindID = nil
    end
    InstanceEventSource:UnregisterDynamicSystemNameIndex(self.SystemNameIndex)
    if nil ~= self.DynamicInstanceStateChangeBindID then
      InstanceEventSource:UnRegisterOnDynamicInstanceStateChangeEvent(self.DynamicInstanceStateChangeBindID)
      self.DynamicInstanceStateChangeBindID = nil
    end
  end
  local InstanceSystemModule = self.ParentSubModule.MainModule:GetSubModule("InstanceSystemModule")
  if InstanceSystemModule and self.SystemNameIndex then
    InstanceSystemModule:UnregisterSystemNameIndex(self.SystemNameIndex)
  end
  for id, instance in pairs(self.ActiveInstances) do
    instance:Destroy()
  end
  self.ActiveInstances = {}
  self.InstancePool = {}
  self.SystemNameIndex = nil
  self.SystemStateObserver = nil
  self.POITaskType = nil
end

function s_Common_POIFlag:OnTaskSuccess(TaskType, TaskID)
  if TaskType ~= self.POITaskType then
    return
  end
  if self.ActiveInstances[TaskID] ~= nil then
    self:UnloadPOIFlagInstance(TaskID)
  end
end

function s_Common_POIFlag:OnInstanceStateChange(InstanceState, SystemNameIndex, InstanceIDs)
  if SystemNameIndex ~= self.SystemNameIndex then
    return
  end
  for _, id in pairs(InstanceIDs) do
    self:HandleInstanceStateChange(InstanceState, id)
  end
end

function s_Common_POIFlag:OnDynamicInstanceStateChange(InstanceState, SystemNameIndex, InstanceIDs)
  if SystemNameIndex ~= self.SystemNameIndex then
    return
  end
  for _, id in pairs(InstanceIDs) do
    self:HandleInstanceStateChange(InstanceState, id)
  end
end

function s_Common_POIFlag:HandleInstanceStateChange(InstanceState, InstanceID)
  local SwitchState = UE.ESPLEInstancesState
  if InstanceState == SwitchState.Load or InstanceState == SwitchState.Active then
    if self.ActiveInstances[InstanceID] == nil then
      self:LoadPOIFlagInstance(InstanceID)
    end
  elseif InstanceState == SwitchState.Unload or InstanceState >= SwitchState.Deactive then
    self:UnloadPOIFlagInstance(InstanceID)
  end
end

function s_Common_POIFlag:LoadPOIFlagInstance(InstanceID)
  local bTaskFinish = true
  if self.TaskInfoSystem then
    bTaskFinish = self.TaskInfoSystem:IsTaskFinished(self.POITaskType, InstanceID)
  end
  if bTaskFinish then
    return
  end
  local POIFlagData = self.RawPOIFlagTable[InstanceID]
  if nil == POIFlagData then
    return
  end
  local instance = table.remove(self.InstancePool)
  if nil == instance then
    instance = _SP.MakeClass(self.ParentSubModule.SubModuleConfig.InstanceLuaPath).New()
  end
  instance:Init(self, InstanceID, POIFlagData)
  self.ActiveInstances[InstanceID] = instance
end

function s_Common_POIFlag:UnloadPOIFlagInstance(InstanceID)
  local instance = self.ActiveInstances[InstanceID]
  if nil == instance then
    return
  end
  instance:Destroy()
  table.insert(self.InstancePool, instance)
  self.ActiveInstances[InstanceID] = nil
end

function s_Common_POIFlag:OnCoreTick(DeltaTime)
end

function s_Common_POIFlag:SetAllPOIFlagVisible(bVisible)
  self.bHideAllPOIFlag = not bVisible
  for _, instance in pairs(self.ActiveInstances) do
    if self.bHideAllPOIFlag then
      instance:SetSceneWidgetVisibility(false)
    else
      instance:UpdateSceneWidgetVisibilityByDistanceAndHeight()
    end
  end
end

function s_Common_POIFlag:HideAllPOIFlag()
  self:SetAllPOIFlagVisible(false)
end

function s_Common_POIFlag:ShowAllPOIFlag()
  self:SetAllPOIFlagVisible(true)
end

function s_Common_POIFlag:RefreshPOIFlagVisibleState()
  local bVisible = self.bPOIFlagSettingVisible == true
  if true ~= self.bIgnoreRidingFlyCondition and true ~= self.bRidingFlyState then
    bVisible = false
  end
  self:SetAllPOIFlagVisible(bVisible)
end

function s_Common_POIFlag:ApplyPOIFlagVisibleSetting()
  if not self.POIFlagVisibleSettingID or 0 == self.POIFlagVisibleSettingID then
    self.bPOIFlagSettingVisible = 1 == self.DefaultVisibleSettingValue
    self:RefreshPOIFlagVisibleState()
    return
  end
  local SettingValue = _SP.GameSettingSystem:GetSettingValue(self.POIFlagVisibleSettingID)
  if nil == SettingValue then
    SettingValue = self.DefaultVisibleSettingValue
  end
  self.bPOIFlagSettingVisible = 1 == SettingValue
  self:RefreshPOIFlagVisibleState()
end

function s_Common_POIFlag:OnFlyingStateChanged(new_state, state_type)
  if state_type == EnumSourceTable.RidingFly then
    self.bRidingFlyState = true == new_state
  else
    return
  end
  self:RefreshPOIFlagVisibleState()
end

function s_Common_POIFlag:SetIgnoreRidingFlyCondition(bIgnore)
  self.bIgnoreRidingFlyCondition = true == bIgnore
  self:RefreshPOIFlagVisibleState()
end

function s_Common_POIFlag:OnSettingChanged(changed_setting_id)
  if not changed_setting_id or not self.POIFlagVisibleSettingID then
    return
  end
  if changed_setting_id[self.POIFlagVisibleSettingID] == true then
    self:ApplyPOIFlagVisibleSetting()
  end
end

function s_Common_POIFlag:IsHideAllPOIFlag()
  return self.bHideAllPOIFlag == true
end

function s_Common_POIFlag:GetInteractingObjectSystem()
  if self.InteractingObjectModule then
    return self.InteractingObjectModule:GetSubModuleSystem("ObjectLoaderSystem")
  end
  return nil
end

return s_Common_POIFlag
