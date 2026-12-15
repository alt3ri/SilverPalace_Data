local lt_SSO_RidingFlyStateMonitor = _SP.MakeClass("Module/CommonSubModule/SubModule_SystemStateObserver/lt_Monitors/lt_SSO_MonitorBase")

function lt_SSO_RidingFlyStateMonitor:OnConstruct_Derived()
  self.RoleManagerModule = self.ParentSubModule:GetOtherSubModule("RoleManager")
end

function lt_SSO_RidingFlyStateMonitor:TryBindEvents()
  if not self.ParentSubModule:GetOtherSubModule("RoleManager") and not self.Observer:IsSubModuleConfigured("RoleManager") then
    return false, false
  end
  return self:TryBindVehicleEvents()
end

function lt_SSO_RidingFlyStateMonitor:OnCoreTick_Derived(dt, CharacterInfoFacade)
  if self.RoleManagerModule then
    local bVehicleRiding, bWithWings, bGrounded = self.RoleManagerModule:GetRidingStateDetail()
    self:OnStateChanged(bVehicleRiding and bWithWings and not bGrounded)
  end
end

function lt_SSO_RidingFlyStateMonitor:GetName()
  return "RidingFlyState"
end

return _SP.LuaClass(lt_SSO_RidingFlyStateMonitor)
