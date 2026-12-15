local lt_SSO_OnHomeDecorationMonitor = _SP.MakeClass("Module/CommonSubModule/SubModule_SystemStateObserver/Monitors/lt_SSO_MonitorBase")

function lt_SSO_OnHomeDecorationMonitor:OnConstruct_Derived()
  local MainModule = self.ParentSubModule.MainModule
  if MainModule.ModuleType ~= _SP.CommonDefine.ModuleType.HomeDecorate then
    return
  end
  self._HomeDecorationMainModule = MainModule
  self._StateChangedBindID = MainModule:RegisterHomeDecorationStateChanged(self, self._OnStateChanged)
  self:OnStateChanged(MainModule:IsOnHomeDecoration())
end

function lt_SSO_OnHomeDecorationMonitor:_OnStateChanged(bOnHomeDecoration)
  self:OnStateChanged(bOnHomeDecoration)
end

function lt_SSO_OnHomeDecorationMonitor:OnUnInitialize_Derived()
  if self._HomeDecorationMainModule and self._StateChangedBindID then
    self._HomeDecorationMainModule:UnRegisterHomeDecorationStateChanged(self._StateChangedBindID)
  end
  self._StateChangedBindID = nil
  self._HomeDecorationMainModule = nil
end

function lt_SSO_OnHomeDecorationMonitor:GetName()
  return "OnHomeDecoration"
end

return _SP.LuaClass(lt_SSO_OnHomeDecorationMonitor)
