local gs_Trigger_SystemActive = _SP.MakeClass("Module/CommonSubModule/SubModule_Guide/GuideStepTriggers/gs_TriggerBase")

function gs_Trigger_SystemActive:Initialize(_system_function_type)
  self._system_function_type = _system_function_type
  self._system_active_bind_id = -1
  self._system_active_handle = nil
  self._system_active_state = false
  self:_RegisterSystemActive()
end

function gs_Trigger_SystemActive:UnInitialize()
  self:_UnRegisterSystemActive()
end

function gs_Trigger_SystemActive:_RegisterSystemActive()
  if not _SP.DataManager:IsValidEnumValue(_SP.DataManager.DataEnumTypeConfig.SystemFunctionType, self._system_function_type) then
    self:OnTriggered()
    return
  end
  local SystemFunctionController = _SP.ModuleManager:GetSubModule("SystemFunctionController")
  if nil == SystemFunctionController then
    _SP.Logger.LogWarn("[Guide] gs_Trigger_SystemActive:_RegisterSystemActive: Module \"SystemFunctionController\" not found !")
    return
  end
  local handle = SystemFunctionController:RequestSystemObserverHandle(self._system_function_type)
  if nil == handle then
    _SP.Logger.LogError("[Guide] gs_Trigger_SystemActive:_RegisterSystemActive: Observer handle not found by system_function_type = %d !", self._system_function_type)
    return
  end
  _SP.Logger.LogFormat("[Guide] gs_Trigger_SystemActive:_RegisterSystemActive: %d", self._system_function_type)
  self._system_active_handle = handle
  self._system_active_bind_id = handle:RegisterOnSystemFunctionActive(self, self._OnSystemFunctionActive)
end

function gs_Trigger_SystemActive:_UnRegisterSystemActive()
  local handle = self._system_active_handle
  local bind_id = self._system_active_bind_id
  local system_function_type = self._system_function_type
  self._system_active_handle = nil
  self._system_active_bind_id = -1
  self._system_function_type = nil
  self._system_active_state = false
  if nil ~= handle and nil ~= bind_id and -1 ~= bind_id then
    _SP.Logger.LogFormat("[Guide] gs_Trigger_SystemActive:_UnRegisterSystemActive: %d", system_function_type)
    handle:UnRegisterOnSystemFunctionActive(bind_id)
  end
end

function gs_Trigger_SystemActive:_OnSystemFunctionActive(system_function_type, params)
  if not self._bOccupation or self._step_trigger == nil or nil == self._system_active_handle or self._system_function_type ~= system_function_type or self._system_active_state then
    return
  end
  _SP.Logger.LogFormat("[Guide] gs_Trigger_SystemActive:_OnSystemFunctionActive: %d", system_function_type)
  self._system_active_state = true
  self:OnTriggered()
end

return gs_Trigger_SystemActive
