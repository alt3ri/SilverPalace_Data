local s_CSM_PUI_Tab = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local TabPoolInitCount = 1

function s_CSM_PUI_Tab:RequestTabUIController(TabUIConfigName, LuaObject, Callback, ...)
  local TabUIConfig = self.TabUIConfig[TabUIConfigName]
  if not TabUIConfig then
    return
  end
  local DelegateID = self:BuildDelegateInfo(TabUIConfigName, LuaObject, Callback, ...)
  self:EnsureTabPool(TabUIConfigName)
  self:TryCreateControllerFromPool(DelegateID)
end

function s_CSM_PUI_Tab:OnConstruct(waitingList)
end

function s_CSM_PUI_Tab:OnInitialize(waitingList)
  self.TabUIConfig = self.ParentSubModule.SubModuleConfig.TabUIConfig
  self.DelegateID = 1
  self.DelegateInfoMap = {}
  self.TabUIControllerMap = {}
  self.TabPoolHandleMap = {}
  self.OnDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
end

function s_CSM_PUI_Tab:OnUnInitialize()
  if self.OnDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.OnDeviceChangedHandle)
    self.OnDeviceChangedHandle = nil
  end
  for _, Controller in pairs(self.TabUIControllerMap) do
    Controller:OnDestruct()
  end
  self.TabUIControllerMap = {}
  if self.TabPoolHandleMap then
    for TabUIConfigName, PoolHandle in pairs(self.TabPoolHandleMap) do
      if PoolHandle then
        _SP.UIManager:DestroyUIPool(PoolHandle)
      end
      self.TabPoolHandleMap[TabUIConfigName] = nil
    end
    self.TabPoolHandleMap = {}
  end
end

function s_CSM_PUI_Tab:OnActive()
end

function s_CSM_PUI_Tab:OnClear(waitingList)
end

function s_CSM_PUI_Tab:OnInputDeviceChanged(InInputDeviceType)
  for _, Controller in pairs(self.TabUIControllerMap) do
    Controller:OnInputDeviceChanged(InInputDeviceType)
  end
end

function s_CSM_PUI_Tab:BuildDelegateInfo(TabUIConfigName, LuaObject, Callback, ...)
  local DelegateID = self.DelegateID
  self.DelegateID = self.DelegateID + 1
  local DelegateInfo = {
    TabUIConfigName = TabUIConfigName,
    LuaObject = LuaObject,
    Callback = Callback,
    CallbackArgs = {
      ...
    }
  }
  self.DelegateInfoMap[DelegateID] = DelegateInfo
  return DelegateID
end

function s_CSM_PUI_Tab:GetTabWidgetPath(TabUIConfigName)
  local TabUIConfig = self.TabUIConfig[TabUIConfigName]
  if not TabUIConfig then
    return ""
  end
  local WidgetPath = ""
  WidgetPath = TabUIConfig.WidgetPath_PC or ""
  return WidgetPath
end

function s_CSM_PUI_Tab:EnsureTabPool(TabUIConfigName)
  if self.TabPoolHandleMap[TabUIConfigName] then
    return
  end
  local WidgetPath = self:GetTabWidgetPath(TabUIConfigName)
  if "" == WidgetPath then
    return
  end
  local PoolHandle = _SP.UIManager:CreateUIPool(WidgetPath, TabPoolInitCount, self.ParentSubModule, nil, self, self.OnTabPoolCreated, TabUIConfigName)
  if not PoolHandle then
    _SP.Logger.LogError(string.format("s_CSM_PUI_Tab:EnsureTabPool CreateUIPool failed TabUIConfigName=%s", tostring(TabUIConfigName)))
    return
  end
  self.TabPoolHandleMap[TabUIConfigName] = PoolHandle
end

function s_CSM_PUI_Tab:OnTabPoolCreated(UIPoolHandle, TabUIConfigName)
  if not UIPoolHandle then
    _SP.Logger.LogError(string.format("s_CSM_PUI_Tab:OnTabPoolCreated UIPoolHandle is nil TabUIConfigName=%s", tostring(TabUIConfigName)))
    return
  end
  self.TabPoolHandleMap[TabUIConfigName] = UIPoolHandle
  self:TryFulfillPendingForTab(TabUIConfigName)
end

function s_CSM_PUI_Tab:OnTabPoolExpansion(handleID)
  for TabUIConfigName, PoolHandle in pairs(self.TabPoolHandleMap) do
    if PoolHandle and PoolHandle.HandleID == handleID then
      self:TryFulfillPendingForTab(TabUIConfigName)
      return
    end
  end
end

function s_CSM_PUI_Tab:TryFulfillPendingForTab(TabUIConfigName)
  local PendingIDs = {}
  for DelegateID, DelegateInfo in pairs(self.DelegateInfoMap) do
    if DelegateInfo.TabUIConfigName == TabUIConfigName then
      PendingIDs[#PendingIDs + 1] = DelegateID
    end
  end
  table.sort(PendingIDs)
  for i = 1, #PendingIDs do
    if not self:TryCreateControllerFromPool(PendingIDs[i]) then
      return
    end
  end
end

function s_CSM_PUI_Tab:TryCreateControllerFromPool(DelegateID)
  local DelegateInfo = self.DelegateInfoMap[DelegateID]
  if not (DelegateInfo and DelegateInfo.LuaObject) or type(DelegateInfo.Callback) ~= "function" then
    self.DelegateInfoMap[DelegateID] = nil
    return true
  end
  local PoolHandle = self.TabPoolHandleMap[DelegateInfo.TabUIConfigName]
  if not PoolHandle or not PoolHandle:IsCreateFinishedAndIdle() then
    return false
  end
  local Widget = PoolHandle:Pick(self.ParentSubModule, self)
  if not Widget then
    _SP.UIManager:ExpandUIPoolAsync(PoolHandle, 1, self, self.OnTabPoolExpansion)
    return false
  end
  local TabUIConfig = self.TabUIConfig[DelegateInfo.TabUIConfigName]
  local LuaFilePath = TabUIConfig and TabUIConfig.LuaFilePath
  if not LuaFilePath then
    PoolHandle:Push(Widget)
    self.DelegateInfoMap[DelegateID] = nil
    return true
  end
  local Controller = _SP.MakeClass(LuaFilePath).New(Widget, DelegateID, self, PoolHandle)
  self.TabUIControllerMap[DelegateID] = Controller
  Controller:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  DelegateInfo.Callback(DelegateInfo.LuaObject, Controller, table.unpack(DelegateInfo.CallbackArgs))
  self.DelegateInfoMap[DelegateID] = nil
  return true
end

function s_CSM_PUI_Tab:ClearControllerByID(ID)
  local Controller = self.TabUIControllerMap[ID]
  if Controller then
    Controller:OnDestruct()
    self.TabUIControllerMap[ID] = nil
  end
end

return s_CSM_PUI_Tab
