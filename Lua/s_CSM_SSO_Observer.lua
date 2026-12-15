local s_CSM_SSO_Observer = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_SSO_Observer:OnConstruct()
  self.CharacterInfoFacade = nil
  self.Monitors = {}
  self.PollingMonitors = {}
  self.PollingSourceSet = {}
  self.PendingEventBindings = {}
  self._PollingMonitorList = {}
  self.FailedMonitors = {}
  self.bUnInitialized = true
  self.DisableSourceID2Name = _SP.DataManager:CreateReverseLookupTable(_SP.DataManager.DataEnumTypeConfig.SystemDisableSource)
end

function s_CSM_SSO_Observer:OnInitialize()
  self.bUnInitialized = false
  for _, Source in ipairs(self.ParentSubModule.SubModuleConfig.PollingMonitorSources) do
    self.PollingSourceSet[Source] = true
  end
  self.CharacterInfoFacade = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  self.FastTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self._SafeFastCoreTick)
  for Source, Monitor in pairs(self.Monitors) do
    self:_RegisterPollingMonitor(Source, Monitor)
    if Monitor.TryBindEvents then
      self:_TryInitializeEventMonitor(Monitor)
    end
  end
  local EagerList = self.ParentSubModule.SubModuleConfig.EagerInitMonitors or {}
  for _, Key in ipairs(EagerList) do
    self:GetMonitor(Key)
  end
end

function s_CSM_SSO_Observer:OnUnInitialize()
  self.bUnInitialized = true
  if self.FastTickHandle ~= nil then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.FastTickHandle)
    self.FastTickHandle = nil
  end
  for _, Monitor in pairs(self.Monitors) do
    if nil ~= Monitor and nil ~= Monitor.OnUnInitialize then
      Monitor:OnUnInitialize()
    end
  end
  self.Monitors = {}
  self.PollingMonitors = {}
  self.PollingSourceSet = {}
  self.PendingEventBindings = {}
  self._PollingMonitorList = {}
  self.FailedMonitors = {}
  self.CharacterInfoFacade = nil
  self.bUnInitialized = true
end

function s_CSM_SSO_Observer:GetConditionState(eSystemDisableSource)
  return self.Monitors[eSystemDisableSource] and self.Monitors[eSystemDisableSource]:GetState() or false
end

function s_CSM_SSO_Observer:_SafeFastCoreTick(dt)
  local bSuccess, Failure = xpcall(self.OnFastCoreTick, debug.traceback, self, dt)
  if not bSuccess then
    _SP.Logger.LogError("[SystemStateObserver] Monitor batch failed: reason=%s, %s", "FastTick", Failure)
    return false
  end
end

function s_CSM_SSO_Observer:OnFastCoreTick(dt)
  if self.bUnInitialized or not self.CharacterInfoFacade then
    return
  end
  for Monitor in pairs(self.PendingEventBindings) do
    self:_TryInitializeEventMonitor(Monitor)
  end
  local Monitors = self._PollingMonitorList
  for _, Monitor in ipairs(Monitors) do
    if self.bUnInitialized then
      break
    end
    if nil ~= Monitor and nil ~= Monitor.OnCoreTick and not Monitor.bUnInitialized then
      Monitor:OnCoreTick(dt, self.CharacterInfoFacade)
    end
  end
end

function s_CSM_SSO_Observer:_RegisterPollingMonitor(Source, Monitor)
  if self.PollingSourceSet[Source] and self.PollingMonitors[Source] ~= Monitor then
    self.PollingMonitors[Source] = Monitor
    local Monitors = {}
    for _, PollingMonitor in pairs(self.PollingMonitors) do
      Monitors[#Monitors + 1] = PollingMonitor
    end
    self._PollingMonitorList = Monitors
  end
end

function s_CSM_SSO_Observer:_RefreshMonitor(Monitor)
  return Monitor:RefreshState(self.CharacterInfoFacade)
end

function s_CSM_SSO_Observer:RefreshMonitorInstance(Monitor, Reason)
  if self.bUnInitialized or Monitor.bUnInitialized then
    return false, true
  end
  local bSuccess, Result = xpcall(self._RefreshMonitor, debug.traceback, self, Monitor)
  if not bSuccess then
    _SP.Logger.LogError("[SystemStateObserver] Monitor batch failed: reason=%s, %s", Reason or "Refresh", Result)
    return false, false
  end
  return Result, true
end

function s_CSM_SSO_Observer:IsSubModuleConfigured(Name)
  return self.ParentSubModule.MainModule:FindSubModuleConfig(Name) ~= nil
end

function s_CSM_SSO_Observer:_TryInitializeEventMonitor(Monitor)
  if self.bUnInitialized or Monitor.bUnInitialized then
    return
  end
  local bSuccess, Failure = xpcall(self._InitializeEventMonitor, debug.traceback, self, Monitor)
  if not bSuccess and not self.bUnInitialized and not Monitor.bUnInitialized then
    Monitor.bEventBindingsReady = false
    self.PendingEventBindings[Monitor] = true
    if not Monitor.bBindingErrorLogged then
      Monitor.bBindingErrorLogged = true
      _SP.Logger.LogError("[SystemStateObserver] Initialize event monitor failed: %s, %s", Monitor:GetName(), Failure)
    end
  end
end

function s_CSM_SSO_Observer:_InitializeEventMonitor(Monitor)
  local bBound, bPending = Monitor:TryBindEvents()
  Monitor.bEventBindingsReady = true == bBound
  if bBound then
    if not Monitor.bInitialStateReady then
      Monitor.bInitialStateReady = true == self:RefreshMonitorInstance(Monitor, "Initialize:" .. Monitor:GetName())
      Monitor.bEventBindingsReady = Monitor.bInitialStateReady
      if Monitor.bInitialStateReady then
        _SP.Logger.LogWithGFrameNumber("[SystemStateObserver][MonitorInit] %s state=%s", Monitor:GetName(), tostring(Monitor:GetState()))
      end
    end
    bPending = not Monitor.bInitialStateReady
  end
  if bPending and not Monitor.bWaitingForBindingLogged then
    Monitor.bWaitingForBindingLogged = true
    _SP.Logger.LogWarn("[SystemStateObserver] Waiting for event source: %s", Monitor:GetName())
  end
  self.PendingEventBindings[Monitor] = bPending and true or nil
end

function s_CSM_SSO_Observer:GetDisableSourceName(eSystemDisableSource)
  return self.DisableSourceID2Name[eSystemDisableSource] or tostring(eSystemDisableSource)
end

function s_CSM_SSO_Observer:GetMonitor(eSystemDisableSource)
  local Monitor = self.Monitors[eSystemDisableSource]
  if nil ~= Monitor then
    return Monitor
  end
  if self.FailedMonitors[eSystemDisableSource] then
    return nil
  end
  local lt_monitors = self.ParentSubModule.SubModuleConfig.lt_Monitors
  local MonitorPath = lt_monitors[eSystemDisableSource]
  if type(MonitorPath) ~= "string" then
    self.FailedMonitors[eSystemDisableSource] = true
    _SP.Logger.LogError("[SystemStateObserver] GetMonitor failed, no Monitor path registered. eSystemDisableSource = %s(%s), CallStack = %s", tostring(eSystemDisableSource), self:GetDisableSourceName(eSystemDisableSource), debug.traceback())
    return nil
  end
  local bLoadSuccess, MonitorClass = pcall(require, MonitorPath)
  if not bLoadSuccess or type(MonitorClass) ~= "table" or nil == MonitorClass.New then
    local FailReason = bLoadSuccess and "invalid Monitor class: " .. type(MonitorClass) or tostring(MonitorClass)
    self.FailedMonitors[eSystemDisableSource] = true
    _SP.Logger.LogError("[SystemStateObserver] GetMonitor failed, load Monitor failed. eSystemDisableSource = %s(%s), MonitorPath = %s, Reason = %s, CallStack = %s", tostring(eSystemDisableSource), self:GetDisableSourceName(eSystemDisableSource), MonitorPath, FailReason, debug.traceback())
    return nil
  end
  local bNewSuccess, NewMonitor = pcall(MonitorClass.New, self.ParentSubModule, eSystemDisableSource)
  if not bNewSuccess or nil == NewMonitor then
    local FailReason = bNewSuccess and "MonitorClass.New returned nil" or tostring(NewMonitor)
    self.FailedMonitors[eSystemDisableSource] = true
    _SP.Logger.LogError("[SystemStateObserver] GetMonitor failed, create Monitor failed. eSystemDisableSource = %s(%s), MonitorPath = %s, Reason = %s, CallStack = %s", tostring(eSystemDisableSource), self:GetDisableSourceName(eSystemDisableSource), MonitorPath, FailReason, debug.traceback())
    return nil
  end
  _SP.Logger.LogWithGFrameNumber("[SystemStateObserver] New Monitor: eSystemDisableSource = %s", tostring(eSystemDisableSource))
  self.Monitors[eSystemDisableSource] = NewMonitor
  self:_RegisterPollingMonitor(eSystemDisableSource, NewMonitor)
  if NewMonitor.TryBindEvents then
    self:_TryInitializeEventMonitor(NewMonitor)
  end
  return NewMonitor
end

function s_CSM_SSO_Observer:RegisterStateChangeDelegate(eSystemDisableSource, luaobject, callback, ...)
  local Monitor = self:GetMonitor(eSystemDisableSource)
  if nil == Monitor then
    _SP.Logger.LogError("[SystemStateObserver] RegisterStateChangeDelegate failed, Monitor is nil. eSystemDisableSource = %s(%s), CallStack = %s", tostring(eSystemDisableSource), self:GetDisableSourceName(eSystemDisableSource), debug.traceback())
    return nil
  end
  return Monitor:RegisterStateChangeDelegate(luaobject, callback, ...)
end

function s_CSM_SSO_Observer:UnRegisterStateChangeDelegate(eSystemDisableSource, bindID)
  local Monitor = self.Monitors[eSystemDisableSource]
  if nil == Monitor then
    if not self.bUnInitialized then
      _SP.Logger.LogError("[SystemStateObserver] UnRegisterStateChangeDelegate failed, Monitor is nil. eSystemDisableSource = %s(%s), bindID = %s, CallStack = %s", tostring(eSystemDisableSource), self:GetDisableSourceName(eSystemDisableSource), tostring(bindID), debug.traceback())
    end
    return nil
  end
  return Monitor:UnRegisterStateChangeDelegate(bindID)
end

function s_CSM_SSO_Observer:ForceUpdateMonitor(eSystemDisableSource)
  local monitor = self.Monitors[eSystemDisableSource]
  if nil == monitor or nil == monitor.OnCoreTick then
    return
  end
  self:RefreshMonitorInstance(monitor, "ForceUpdateMonitor")
end

function s_CSM_SSO_Observer:ForceUpdateAllMonitor()
  for _, Monitor in pairs(self.Monitors) do
    if self.bUnInitialized then
      break
    end
    local _, bSuccess = self:RefreshMonitorInstance(Monitor, "ForceUpdateAllMonitor")
    if not bSuccess then
      break
    end
  end
end

function s_CSM_SSO_Observer:PrintAllMonitorsState()
  if self.bUnInitialized then
    return
  end
  for _, Monitor in pairs(self.Monitors) do
    if nil ~= Monitor and nil ~= Monitor.GetState then
      _SP.Logger.LogFormat("[SystemStateObserver] %s state = %s", Monitor:GetName(), tostring(Monitor:GetState()))
    end
  end
end

function s_CSM_SSO_Observer:TestResisterSystemChange()
  self.SystemHandleMap = {}
  local EnumType = _SP.SystemFunctionController.Config.SystemFunctionType.InteractiveCondition_Chair
  self.SystemHandleMap[EnumType] = _SP.SystemFunctionController:RequestSystemFunctionHandle(EnumType)
  if self.SystemHandleMap[EnumType] ~= nil then
    self.SystemHandleMap[EnumType]:RegisterOnSystemFunctionEnable(self, self.OnSystemFunctionEnable)
    self.SystemHandleMap[EnumType]:RegisterOnSystemFunctionDisable(self, self.OnSystemFunctionDisable)
  end
  return self.SystemHandleMap[EnumType]
end

function s_CSM_SSO_Observer:TestUnResisterSystemChange()
  if self.SystemHandleMap ~= nil then
    for EnumType, SystemHandle in pairs(self.SystemHandleMap) do
      if nil ~= SystemHandle then
        SystemHandle:UnRegisterOnSystemFunctionEnable(self, self.OnSystemFunctionEnable)
        SystemHandle:UnRegisterOnSystemFunctionDisable(self, self.OnSystemFunctionDisable)
      end
    end
    self.SystemHandleMap = nil
  end
end

function s_CSM_SSO_Observer:OnSystemFunctionEnable()
  _SP.Logger.LogFormat("[SystemStateObserver] OnSystemFunctionEnable")
end

function s_CSM_SSO_Observer:OnSystemFunctionDisable()
  _SP.Logger.LogFormat("[SystemStateObserver] OnSystemFunctionDisable")
end

return s_CSM_SSO_Observer
