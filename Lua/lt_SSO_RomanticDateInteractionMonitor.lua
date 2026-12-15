local lt_SSO_RomanticDateInteractionMonitor = _SP.MakeClass("Module/CommonSubModule/SubModule_SystemStateObserver/lt_Monitors/lt_SSO_MonitorBase")

function lt_SSO_RomanticDateInteractionMonitor:OnConstruct_Derived()
  self.RomanticDateModule = self.ParentSubModule:GetOtherSubModule("RomanticDate")
end

function lt_SSO_RomanticDateInteractionMonitor:TryBindEvents()
  self.RomanticDateModule = self.ParentSubModule:GetOtherSubModule("RomanticDate")
  local Module = self.RomanticDateModule
  if not Module then
    return false, self.Observer:IsSubModuleConfigured("RomanticDate")
  end
  local System = Module:GetSubModuleSystem("RomanticDateSystem")
  if not System then
    return false, true
  end
  if System.RomanticDateInteractionChangedDelegate and not self:IsValidBinding(self.InteractionHandle) then
    self.InteractionHandle = Module:RegisterRomanticDateInteractionChanged(self, self.OnObservedStateChanged)
  end
  if System.RomanticDateFlowStateChangedDelegate and not self:IsValidBinding(self.FlowStateHandle) then
    self.FlowStateHandle = Module:RegisterRomanticDateFlowStateChanged(self, self.OnObservedStateChanged)
  end
  return self:IsValidBinding(self.InteractionHandle) and self:IsValidBinding(self.FlowStateHandle), true
end

function lt_SSO_RomanticDateInteractionMonitor:RefreshState(CharacterInfoFacade)
  self:OnCoreTick_Derived(0, CharacterInfoFacade)
  return self.RomanticDateModule ~= nil
end

function lt_SSO_RomanticDateInteractionMonitor:OnUnInitialize_Derived()
  local Module = self.RomanticDateModule
  if Module then
    if self:IsValidBinding(self.InteractionHandle) then
      Module:UnRegisterRomanticDateInteractionChanged(self.InteractionHandle)
    end
    if self:IsValidBinding(self.FlowStateHandle) then
      Module:UnRegisterRomanticDateFlowStateChanged(self.FlowStateHandle)
    end
  end
  self.InteractionHandle = nil
  self.FlowStateHandle = nil
  self.RomanticDateModule = nil
end

function lt_SSO_RomanticDateInteractionMonitor:OnCoreTick_Derived(dt, CharacterInfoFacade)
  if self.RomanticDateModule then
    local InteractionType = self.RomanticDateModule:GetRomanticDateInteractionType()
    self:OnStateChanged((InteractionType or -1) > 2)
  end
end

function lt_SSO_RomanticDateInteractionMonitor:GetName()
  return "RomanticDateInteraction"
end

return _SP.LuaClass(lt_SSO_RomanticDateInteractionMonitor)
