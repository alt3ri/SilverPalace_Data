local lt_SSO_MonitorBase = {}

function lt_SSO_MonitorBase:OnConstruct(ParentSubModule, InType)
  self.CurrentTargetState = false
  self.ParentSubModule = ParentSubModule
  self.Observer = ParentSubModule:GetSubModuleSystem("Observer")
  self.bUnInitialized = false
  self.Type = InType
  self.OnMoitorAwakeDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self:OnConstruct_Derived()
end

function lt_SSO_MonitorBase:OnConstruct_Derived()
end

function lt_SSO_MonitorBase:OnCoreTick(dt, CharacterInfoFacade)
  if not CharacterInfoFacade then
    return
  end
  self:OnCoreTick_Derived(dt, CharacterInfoFacade)
  return true
end

function lt_SSO_MonitorBase:RefreshState(CharacterInfoFacade)
  return self:OnCoreTick(0, CharacterInfoFacade)
end

function lt_SSO_MonitorBase:IsValidBinding(Handle)
  return type(Handle) == "number" and Handle >= 0
end

function lt_SSO_MonitorBase:TryBindVehicleEvents()
  self.RoleManagerModule = self.ParentSubModule:GetOtherSubModule("RoleManager")
  if not self.RoleManagerModule and self.Observer:IsSubModuleConfigured("RoleManager") then
    return false, true
  end
  if not self:IsValidBinding(self.VehicleStatusHandle) then
    self.VehicleStatusHandle = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnVehicleInteractStatusChanged, self, self.OnObservedStateChanged)
  end
  if not self:IsValidBinding(self.ControlCharacterHandle) then
    self.ControlCharacterHandle = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnRoleManagerCharacterChanged, self, self.OnObservedStateChanged)
  end
  return self:IsValidBinding(self.VehicleStatusHandle) and self:IsValidBinding(self.ControlCharacterHandle), true
end

function lt_SSO_MonitorBase:OnObservedStateChanged()
  if not self.bUnInitialized and self.bEventBindingsReady then
    self.Observer:RefreshMonitorInstance(self, "Event:" .. self:GetName())
  end
end

function lt_SSO_MonitorBase:UnbindVehicleEvents()
  if self:IsValidBinding(self.VehicleStatusHandle) then
    _SP.CppEventCenter:UnRegisterCppEvent(self.VehicleStatusHandle)
  end
  if self:IsValidBinding(self.ControlCharacterHandle) then
    _SP.CppEventCenter:UnRegisterCppEvent(self.ControlCharacterHandle)
  end
  self.VehicleStatusHandle = nil
  self.ControlCharacterHandle = nil
end

function lt_SSO_MonitorBase:OnCoreTick_Derived(dt, CharacterInfoFacade)
end

function lt_SSO_MonitorBase:OnUnInitialize()
  self.bUnInitialized = true
  self.bEventBindingsReady = false
  self:UnbindVehicleEvents()
  self.OnMoitorAwakeDelegate:RemoveAll()
  self.OnMoitorAwakeDelegate = nil
  self:OnUnInitialize_Derived()
  self.Observer = nil
end

function lt_SSO_MonitorBase:OnUnInitialize_Derived()
end

function lt_SSO_MonitorBase:GetName()
  return "MonitorBase"
end

function lt_SSO_MonitorBase:RegisterStateChangeDelegate(luaobject, callback, ...)
  return self.OnMoitorAwakeDelegate:Register(luaobject, callback, ...)
end

function lt_SSO_MonitorBase:UnRegisterStateChangeDelegate(bindID)
  return self.OnMoitorAwakeDelegate:UnRegister(bindID)
end

function lt_SSO_MonitorBase:OnStateChanged(newState)
  if self.CurrentTargetState ~= newState then
    _SP.Logger.LogWithGFrameNumber("[SystemStateObserver] %s changed to %s", self:GetName(), tostring(newState))
    self.CurrentTargetState = newState
    self.OnMoitorAwakeDelegate:Broadcast(newState, self.Type)
  end
end

function lt_SSO_MonitorBase:GM_ChangeState(newState)
  self.CurrentTargetState = newState
  self.OnMoitorAwakeDelegate:Broadcast(newState, self.Type)
end

function lt_SSO_MonitorBase:GetState()
  return self.CurrentTargetState
end

return _SP.LuaClass(lt_SSO_MonitorBase)
