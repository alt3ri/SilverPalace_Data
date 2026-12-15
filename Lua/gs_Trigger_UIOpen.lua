local gs_Trigger_UIOpen = _SP.MakeClass("Module/CommonSubModule/SubModule_Guide/GuideStepTriggers/gs_TriggerBase")

function gs_Trigger_UIOpen:Initialize(ui_name, check_immediately)
  self._ui_open_handle = nil
  self._target_ui_name_pattern = ui_name .. "."
  self._check_immediately = check_immediately or false
  if self._check_immediately then
    self:_CheckUIAlreadyOpen()
  end
  self:_BindUIOpenEvent()
end

function gs_Trigger_UIOpen:UnInitialize()
  self:_UnBindUIOpenEvent()
  self._target_ui_name_pattern = nil
  self._check_immediately = nil
end

function gs_Trigger_UIOpen:_CheckUIAlreadyOpen()
  if not self._target_ui_name_pattern then
    return
  end
  _SP.Logger.LogFormat("[Guide] gs_Trigger_UIOpen:_CheckUIAlreadyOpen: ui_name = %q", self._target_ui_name_pattern)
end

function gs_Trigger_UIOpen:_BindUIOpenEvent()
  if not self._target_ui_name_pattern then
    _SP.Logger.LogWarn("[Guide] gs_Trigger_UIOpen:_BindUIOpenEvent: ui_name is nil")
    return
  end
  if _SP.UIManager then
    self._ui_open_handle = _SP.UIManager:RegisterListenOnWidgetOpened(self, self._OnUIOpened)
  end
  if self._ui_open_handle then
    _SP.Logger.Log("[Guide] gs_Trigger_UIOpen:_BindUIOpenEvent: Bind success")
  else
    _SP.Logger.LogWarn("[Guide] gs_Trigger_UIOpen:_BindUIOpenEvent: Failed to bind UI open event")
  end
end

function gs_Trigger_UIOpen:_UnBindUIOpenEvent()
  _SP.Logger.Log("[Guide] gs_Trigger_UIOpen:_UnBindUIOpenEvent")
  if _SP.UIManager and self._ui_open_handle then
    _SP.UIManager:UnRegisterListenOnWidgetOpened(self._ui_open_handle)
    self._ui_open_handle = nil
  end
end

function gs_Trigger_UIOpen:_OnUIOpened(controllerID, WidgetPath)
  if not self._target_ui_name_pattern then
    return
  end
  local found = string.find(WidgetPath, self._target_ui_name_pattern, 1, true)
  _SP.Logger.LogFormat("[Guide] gs_Trigger_UIOpen:_OnUIOpened: Opened UI = %q, Target UI = %q, WidgetPath = %q, Found = %s", controllerID, self._target_ui_name_pattern, WidgetPath, tostring(nil ~= found))
  if found then
    self:OnTriggered()
  end
end

return gs_Trigger_UIOpen
