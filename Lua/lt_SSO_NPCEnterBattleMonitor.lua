local lt_SSO_NPCEnterBattleMonitor = _SP.MakeClass("Module/CommonSubModule/SubModule_SystemStateObserver/Monitors/lt_SSO_MonitorBase")

function lt_SSO_NPCEnterBattleMonitor:OnCoreTick_Derived(dt, CharacterInfoFacade)
  local Provider = self.ParentSubModule:GetOtherSubModule("NPCEnterBattle")
  local bDisabled = false
  if Provider then
    bDisabled = Provider:IsAnyEventsRunning() or Provider:IsRoleTransitioning() or false
  end
  self:OnStateChanged(bDisabled)
end

function lt_SSO_NPCEnterBattleMonitor:GetName()
  return "NPCEnterBattle"
end

return _SP.LuaClass(lt_SSO_NPCEnterBattleMonitor)
