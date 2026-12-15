local SM_CR_FlowControl = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_CR_FlowControl.SubModuleConfig = _SP.MakeClass("Module/MainModule_CreateRole/SM_CR_FlowControl/SMC_CR_FlowControl"):New()
SM_CR_FlowControl.SystemListConfig = _SP.MakeClass("Module/MainModule_CreateRole/SM_CR_FlowControl/SL_CR_FlowControl"):New()

function SM_CR_FlowControl:OnConstruct(MainModuleConfig)
  self.ControllerSystem = self:GetSubModuleSystem("Controller")
end

function SM_CR_FlowControl:OnInitialize(MainModuleConfig)
end

function SM_CR_FlowControl:OnUnInitialize()
end

function SM_CR_FlowControl:NeedAutoTickSystem()
  return true
end

function SM_CR_FlowControl:IsFlowActive()
  return self.ControllerSystem:IsFlowActive()
end

function SM_CR_FlowControl:GetPhaseName(phase, try)
  return self.ControllerSystem:GetPhaseName(phase, try)
end

function SM_CR_FlowControl:GetPhaseData(phase, try)
  return self.ControllerSystem:GetPhaseData(phase, try)
end

function SM_CR_FlowControl:GetInitialPhaseData()
  return self.ControllerSystem:GetInitialPhaseData()
end

function SM_CR_FlowControl:GetPhaseDataList(out_phase_data_list)
  return self.ControllerSystem:GetPhaseDataList(out_phase_data_list)
end

function SM_CR_FlowControl:GetCurrentPhaseData()
  return self.ControllerSystem:GetCurrentPhaseData()
end

function SM_CR_FlowControl:IsCurrentEndPhase()
  return self.ControllerSystem:IsCurrentEndPhase()
end

function SM_CR_FlowControl:IsDuringPhase(phase)
  return self.ControllerSystem:IsDuringPhase(phase)
end

function SM_CR_FlowControl:IsNextPhase(phase)
  return self.ControllerSystem:IsNextPhase(phase)
end

function SM_CR_FlowControl:StartFlow()
  return self.ControllerSystem:StartFlow()
end

function SM_CR_FlowControl:ChangePhase(phase, force)
  return self.ControllerSystem:ChangePhase(phase, force)
end

function SM_CR_FlowControl:StopFlow()
  return self.ControllerSystem:StopFlow()
end

function SM_CR_FlowControl:RegisterFlowStartDelegate(lua_object, callback, ...)
  return self.ControllerSystem:RegisterFlowStartDelegate(lua_object, callback, ...)
end

function SM_CR_FlowControl:UnRegisterFlowStartDelegate(bind_id)
  self.ControllerSystem:UnRegisterFlowStartDelegate(bind_id)
end

function SM_CR_FlowControl:RegisterPhaseChangedDelegate(lua_object, callback, ...)
  return self.ControllerSystem:RegisterPhaseChangedDelegate(lua_object, callback, ...)
end

function SM_CR_FlowControl:UnRegisterPhaseChangedDelegate(bind_id)
  self.ControllerSystem:UnRegisterPhaseChangedDelegate(bind_id)
end

function SM_CR_FlowControl:RegisterFlowStopDelegate(lua_object, callback, ...)
  return self.ControllerSystem:RegisterFlowStopDelegate(lua_object, callback, ...)
end

function SM_CR_FlowControl:UnRegisterFlowStopDelegate(bind_id)
  self.ControllerSystem:UnRegisterFlowStopDelegate(bind_id)
end

return SM_CR_FlowControl
