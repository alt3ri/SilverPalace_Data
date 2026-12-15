local lt_SSO_ScenarioStateMonitor = _SP.MakeClass("Module/CommonSubModule/SubModule_SystemStateObserver/lt_Monitors/lt_SSO_MonitorBase")

function lt_SSO_ScenarioStateMonitor:OnConstruct_Derived()
  local ScenarioModule = self.ParentSubModule:GetOtherSubModule("ScenarioModule")
  if nil ~= ScenarioModule then
    local ScenarioSys = ScenarioModule:GetSubModuleSystem("ScenarioSys")
    ScenarioSys.ScenarioGameplaySystemDelegate:Bind(self, self.OnScenarioWorldStateChanged)
    self.bScenarioGameplaySystemDelegateBinded = true
  end
end

function lt_SSO_ScenarioStateMonitor:OnUnInitialize_Derived()
  if self.bScenarioGameplaySystemDelegateBinded then
    local ScenarioModule = self.ParentSubModule:GetOtherSubModule("ScenarioModule")
    if nil ~= ScenarioModule then
      local ScenarioSys = ScenarioModule:GetSubModuleSystem("ScenarioSys")
      ScenarioSys.ScenarioGameplaySystemDelegate:UnBind()
      self.bScenarioGameplaySystemDelegateBinded = false
    else
      _SP.Logger.LogWarn("lt_SSO_ScenarioStateMonitor:OnUnInitialize_Derived ScenarioModule is nil")
    end
  end
end

function lt_SSO_ScenarioStateMonitor:OnScenarioWorldStateChanged(isEnter)
  self:OnStateChanged(isEnter)
end

function lt_SSO_ScenarioStateMonitor:OnCoreTick_Derived(dt, CharacterInfoFacade)
end

function lt_SSO_ScenarioStateMonitor:GetName()
  return "ScenarioState"
end

return _SP.LuaClass(lt_SSO_ScenarioStateMonitor)
