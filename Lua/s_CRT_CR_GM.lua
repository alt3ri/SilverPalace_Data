local s_CRT_CR_GM = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CRT_CR_GM:OnConstruct()
end

function s_CRT_CR_GM:OnInitialize()
  self._flow_control_module = self:GetOtherSubModule("FlowControl")
  if self._flow_control_module == nil then
    _SP.Logger.LogError("s_CRT_CR_GM:OnInitialize: FlowControl module not found")
    return
  end
  local phase_data_list = self._flow_control_module:GetPhaseDataList()
  local initial_phase_data = self._flow_control_module:GetInitialPhaseData()
  for _, phase_data in ipairs(phase_data_list) do
    local func_name = string.format("OnGMButtonClicked_%s", phase_data.Name)
    local func
    if phase_data == initial_phase_data then
      function func(self)
        self._flow_control_module:StopFlow()
      end
    else
      local phase = phase_data.Phase
      
      function func(self)
        self._flow_control_module:ChangePhase(phase, true)
      end
    end
    self[func_name] = func
  end
end

function s_CRT_CR_GM:OnUnInitialize()
end

return s_CRT_CR_GM
