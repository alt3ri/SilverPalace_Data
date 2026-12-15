local lt_SSO_SwitchTempTeamMonitor = _SP.MakeClass("Module/CommonSubModule/SubModule_SystemStateObserver/lt_Monitors/lt_SSO_MonitorBase")

function lt_SSO_SwitchTempTeamMonitor:OnConstruct_Derived()
  self.PlayerDetailDataModule = self.ParentSubModule:GetOtherSubModule("PlayerDetailDataModule")
end

function lt_SSO_SwitchTempTeamMonitor:OnCoreTick_Derived(dt, CharacterInfoFacade)
  local Provider = self.PlayerDetailDataModule
  local State
  if Provider then
    State = Provider:IsTempTeam()
  end
  self:OnStateChanged(State or false)
end

function lt_SSO_SwitchTempTeamMonitor:GetName()
  return "SwitchTempTeam"
end

return _SP.LuaClass(lt_SSO_SwitchTempTeamMonitor)
