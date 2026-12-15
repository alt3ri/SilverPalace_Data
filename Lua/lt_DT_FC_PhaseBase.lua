local lt_DT_FC_PhaseBase = {}

function lt_DT_FC_PhaseBase:OnInitialize_Base(system)
  self._system = system
  self:OnInitialize(system)
end

function lt_DT_FC_PhaseBase:OnActive_Base(...)
  self:OnActive(...)
end

function lt_DT_FC_PhaseBase:OnCoreTick_Base(delta_secs)
  self:OnCoreTick(delta_secs)
end

function lt_DT_FC_PhaseBase:OnDeActive_Base()
  self:OnDeActive()
end

function lt_DT_FC_PhaseBase:OnUnInitialize_Base()
  self:OnUnInitialize()
end

function lt_DT_FC_PhaseBase:GetOtherSubModule(sub_module_name)
  return self._system:GetOtherSubModule(sub_module_name)
end

function lt_DT_FC_PhaseBase:OnFinish(next_phase_name, ...)
  if nil ~= next_phase_name then
    return self._system:SetCurrentPhase(next_phase_name, ...)
  else
    return self._system:ProceedNextPhase()
  end
end

function lt_DT_FC_PhaseBase:OnInitialize(system)
end

function lt_DT_FC_PhaseBase:OnActive(...)
end

function lt_DT_FC_PhaseBase:OnCoreTick(delta_secs)
end

function lt_DT_FC_PhaseBase:OnDeActive()
end

function lt_DT_FC_PhaseBase:OnUnInitialize()
end

return lt_DT_FC_PhaseBase
