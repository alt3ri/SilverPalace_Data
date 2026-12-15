local lt_SSO_RidingTransitingMonitor = _SP.MakeClass("Module/CommonSubModule/SubModule_SystemStateObserver/lt_Monitors/lt_SSO_MonitorBase")

function lt_SSO_RidingTransitingMonitor:OnConstruct_Derived()
  self.RoleManagerModule = self.ParentSubModule:GetOtherSubModule("RoleManager")
end

function lt_SSO_RidingTransitingMonitor:TryBindEvents()
  if not self.ParentSubModule:GetOtherSubModule("RoleManager") and not self.Observer:IsSubModuleConfigured("RoleManager") then
    return false, false
  end
  return self:TryBindVehicleEvents()
end

function lt_SSO_RidingTransitingMonitor:OnCoreTick_Derived(dt, CharacterInfoFacade)
  if self.RoleManagerModule then
    self:OnStateChanged(self.RoleManagerModule:IsTransitingRidingState())
  end
end

function lt_SSO_RidingTransitingMonitor:GetName()
  return "RidingTransiting"
end

return _SP.LuaClass(lt_SSO_RidingTransitingMonitor)
