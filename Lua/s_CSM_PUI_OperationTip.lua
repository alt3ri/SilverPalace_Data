local s_CSM_PUI_OperationTip = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local OperationPoolInitCount = 2

function s_CSM_PUI_OperationTip:RequestOperationUIController(OperationUIName, LuaObject, Callback, ...)
  local OperationInfo = self.OperationUIInfo[OperationUIName]
  if not OperationInfo then
    return
  end
  local DelegateID = self:BuildDelegateInfo(OperationUIName, LuaObject, Callback, ...)
  self:EnsureOperationPool(OperationUIName)
  self:TryCreateControllerFromPool(DelegateID)
end

function s_CSM_PUI_OperationTip:OnConstruct(waitingList)
end

function s_CSM_PUI_OperationTip:OnInitialize(waitingList)
  self.OperationUIInfo = self.ParentSubModule.SubModuleConfig.OperationUIInfo
  self.DelegateID = 1
  self.DelegateInfoMap = {}
  self.OperationUIControllerMap = {}
  self.OperationPoolHandleMap = {}
  self.OnDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self.OnLanguageChangedHandle = _SP.MultiLanguageManager:RegisterLanguageChangedDelegate(self, self.OnLanguageChanged)
end

function s_CSM_PUI_OperationTip:OnUnInitialize()
  if self.OnDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.OnDeviceChangedHandle)
  end
  if self.OnLanguageChangedHandle then
    _SP.MultiLanguageManager:UnRegisterLanguageChangedDelegate(self.OnLanguageChangedHandle)
  end
  for _, Controller in pairs(self.OperationUIControllerMap) do
    Controller:OnDestruct()
  end
  self.OperationUIControllerMap = {}
  if self.OperationPoolHandleMap then
    for OperationUIName, PoolHandle in pairs(self.OperationPoolHandleMap) do
      if PoolHandle then
        _SP.UIManager:DestroyUIPool(PoolHandle)
      end
      self.OperationPoolHandleMap[OperationUIName] = nil
    end
    self.OperationPoolHandleMap = {}
  end
end

function s_CSM_PUI_OperationTip:OnActive()
end

function s_CSM_PUI_OperationTip:OnClear(waitingList)
end

function s_CSM_PUI_OperationTip:OnInputDeviceChanged(InInputDeviceType)
  for _, Controller in pairs(self.OperationUIControllerMap) do
    Controller:OnInputDeviceChanged(InInputDeviceType)
  end
end

function s_CSM_PUI_OperationTip:BuildDelegateInfo(OperationUIName, LuaObject, Callback, ...)
  local DelegateID = self.DelegateID
  self.DelegateID = self.DelegateID + 1
  local DelegateInfo = {
    OperationUIName = OperationUIName,
    LuaObject = LuaObject,
    Callback = Callback,
    CallbackArgs = {
      ...
    }
  }
  self.DelegateInfoMap[DelegateID] = DelegateInfo
  return DelegateID
end

function s_CSM_PUI_OperationTip:EnsureOperationPool(OperationUIName)
  if self.OperationPoolHandleMap[OperationUIName] then
    return
  end
  local OperationInfo = self.OperationUIInfo[OperationUIName]
  if not OperationInfo or not OperationInfo.WidgetPath then
    return
  end
  local PoolHandle = _SP.UIManager:CreateUIPool(OperationInfo.WidgetPath, OperationPoolInitCount, self.ParentSubModule, nil, self, self.OnOperationPoolCreated, OperationUIName)
  if not PoolHandle then
    _SP.Logger.LogError(string.format("s_CSM_PUI_OperationTip:EnsureOperationPool CreateUIPool failed OperationUIName=%s", tostring(OperationUIName)))
    return
  end
  self.OperationPoolHandleMap[OperationUIName] = PoolHandle
end

function s_CSM_PUI_OperationTip:OnOperationPoolCreated(UIPoolHandle, OperationUIName)
  if not UIPoolHandle then
    _SP.Logger.LogError(string.format("s_CSM_PUI_OperationTip:OnOperationPoolCreated UIPoolHandle is nil OperationUIName=%s", tostring(OperationUIName)))
    return
  end
  self.OperationPoolHandleMap[OperationUIName] = UIPoolHandle
  self:TryFulfillPendingForOperation(OperationUIName)
end

function s_CSM_PUI_OperationTip:OnOperationPoolExpansion(handleID)
  for OperationUIName, PoolHandle in pairs(self.OperationPoolHandleMap) do
    if PoolHandle and PoolHandle.HandleID == handleID then
      self:TryFulfillPendingForOperation(OperationUIName)
      return
    end
  end
end

function s_CSM_PUI_OperationTip:TryFulfillPendingForOperation(OperationUIName)
  local PendingIDs = {}
  for DelegateID, DelegateInfo in pairs(self.DelegateInfoMap) do
    if DelegateInfo.OperationUIName == OperationUIName then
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

function s_CSM_PUI_OperationTip:IsLuaObjectAlive(LuaObject)
  if not LuaObject then
    return false
  end
  local ControllerID = LuaObject.ControllerID
  if not ControllerID then
    return true
  end
  return _SP.UIManager:FindControllerByID(ControllerID) ~= nil
end

function s_CSM_PUI_OperationTip:TryCreateControllerFromPool(DelegateID)
  local DelegateInfo = self.DelegateInfoMap[DelegateID]
  if not (DelegateInfo and DelegateInfo.LuaObject) or type(DelegateInfo.Callback) ~= "function" then
    self.DelegateInfoMap[DelegateID] = nil
    return true
  end
  local PoolHandle = self.OperationPoolHandleMap[DelegateInfo.OperationUIName]
  if not PoolHandle or not PoolHandle:IsCreateFinishedAndIdle() then
    return false
  end
  if not self:IsLuaObjectAlive(DelegateInfo.LuaObject) then
    _SP.Logger.LogWithGFrameNumber("[s_CSM_PUI_OperationTip] TryCreateControllerFromPool skipped (unloaded before pick). OperationUIName=%s, DelegateID=%s", tostring(DelegateInfo.OperationUIName), tostring(DelegateID))
    self.DelegateInfoMap[DelegateID] = nil
    return true
  end
  local Widget = PoolHandle:Pick(self.ParentSubModule, self)
  if not Widget then
    _SP.UIManager:ExpandUIPoolAsync(PoolHandle, 1, self, self.OnOperationPoolExpansion)
    return false
  end
  if not self:IsLuaObjectAlive(DelegateInfo.LuaObject) then
    _SP.Logger.LogWithGFrameNumber("[s_CSM_PUI_OperationTip] TryCreateControllerFromPool skipped (unloaded after pick). OperationUIName=%s, DelegateID=%s", tostring(DelegateInfo.OperationUIName), tostring(DelegateID))
    PoolHandle:Push(Widget)
    self.DelegateInfoMap[DelegateID] = nil
    return true
  end
  local OperationInfo = self.OperationUIInfo[DelegateInfo.OperationUIName]
  local LuaFilePath = OperationInfo and OperationInfo.LuaFilePath
  if not LuaFilePath then
    PoolHandle:Push(Widget)
    self.DelegateInfoMap[DelegateID] = nil
    return true
  end
  local Controller = _SP.MakeClass(LuaFilePath).New(Widget, DelegateID, self, PoolHandle)
  self.OperationUIControllerMap[DelegateID] = Controller
  Controller:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  DelegateInfo.Callback(DelegateInfo.LuaObject, Controller, table.unpack(DelegateInfo.CallbackArgs))
  self.DelegateInfoMap[DelegateID] = nil
  return true
end

function s_CSM_PUI_OperationTip:ClearOperationUIControllerByID(ID)
  local Controller = self.OperationUIControllerMap[ID]
  if Controller then
    Controller:OnDestruct()
    self.OperationUIControllerMap[ID] = nil
  end
end

function s_CSM_PUI_OperationTip:OnLanguageChanged()
  for _, Controller in pairs(self.OperationUIControllerMap) do
    Controller:UpdateOperationOnKeyboard()
    Controller:UpdateOperationOnGamepad()
  end
end

return s_CSM_PUI_OperationTip
