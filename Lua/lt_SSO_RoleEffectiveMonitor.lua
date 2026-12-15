local lt_SSO_RoleEffectiveMonitor = _SP.MakeClass("Module/CommonSubModule/SubModule_SystemStateObserver/Monitors/lt_SSO_MonitorBase")

function lt_SSO_RoleEffectiveMonitor:OnConstruct_Derived()
  self.EffectiveChangedHandle = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnRoleManagerEffectiveChanged, self, self.OnRoleManagerEffectiveChanged)
  if not self.EffectiveChangedHandle then
    _SP.Logger.LogError("lt_SSO_RoleEffectiveMonitor:OnConstruct_Derived RegisterCppEvent OnRoleManagerEffectiveChanged Failed")
  end
end

function lt_SSO_RoleEffectiveMonitor:OnRoleManagerEffectiveChanged(EffectiveValue)
  local bEffective
  if 0 == EffectiveValue then
    bEffective = false
  else
    bEffective = true
  end
  _SP.Logger.LogWithGFrameNumber("[SystemStateObserver] RoleEffective event received, EffectiveValue = %s, bEffective = %s", tostring(EffectiveValue), tostring(bEffective))
  self:OnStateChanged(bEffective)
end

function lt_SSO_RoleEffectiveMonitor:OnUnInitialize_Derived()
  if self.EffectiveChangedHandle then
    _SP.CppEventCenter:UnRegisterCppEvent(self.EffectiveChangedHandle)
    self.EffectiveChangedHandle = nil
  end
end

function lt_SSO_RoleEffectiveMonitor:GetName()
  return "RoleEffective"
end

return _SP.LuaClass(lt_SSO_RoleEffectiveMonitor)
