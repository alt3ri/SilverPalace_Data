local lt_SSO_GuidingMonitor = _SP.MakeClass("Module/CommonSubModule/SubModule_SystemStateObserver/lt_Monitors/lt_SSO_MonitorBase")

function lt_SSO_GuidingMonitor:OnConstruct_Derived()
  self.NewPlayerGuideModule = self.ParentSubModule:GetOtherSubModule("Guide")
end

function lt_SSO_GuidingMonitor:OnCoreTick_Derived(dt, CharacterInfoFacade)
  if self.NewPlayerGuideModule then
    self:OnStateChanged(self.NewPlayerGuideModule:IsForcedHighlight())
  end
end

function lt_SSO_GuidingMonitor:GetName()
  return "Guiding"
end

return _SP.LuaClass(lt_SSO_GuidingMonitor)
