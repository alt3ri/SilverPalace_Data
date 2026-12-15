local gs_Trigger_UIClose = _SP.MakeClass("Module/CommonSubModule/SubModule_Guide/GuideStepTriggers/gs_TriggerBase")

function gs_Trigger_UIClose:Initialize(ui_name)
  self._ui_close_handle = nil
  self._target_controller_id = nil
  self._target_ui_name = ui_name
  self:_BindUICloseEvent()
end

function gs_Trigger_UIClose:UnInitialize()
  self:_UnBindUICloseEvent()
  self._target_ui_name = nil
end

function gs_Trigger_UIClose:_BindUICloseEvent()
  if not self._target_ui_name then
    _SP.Logger.LogWarn("[Guide] gs_Trigger_UIClose:_BindUICloseEvent: ui_name is nil")
    return
  end
  local _SubModules = _SP.ModuleManager.CurrentModule.SubModules
  local WidgetControllerId
  for _, SubModule in pairs(_SubModules) do
    local ViewModel = SubModule:GetViewModel()
    if ViewModel then
      WidgetControllerId = ViewModel:GetWidgetIDByWidgetName(self._target_ui_name)
      if WidgetControllerId then
        break
      end
    end
  end
  if not WidgetControllerId then
    _SP.Logger.LogWarn("[Guide] gs_Trigger_UIClose:_BindUICloseEvent: Cannot find WidgetControllerId for ui_name = %q", self._target_ui_name)
    return
  end
  self._target_controller_id = WidgetControllerId
  _SP.Logger.LogFormat("[Guide] gs_Trigger_UIClose:_BindUICloseEvent: ui_name = %s, controllerid = %d", self._target_ui_name, self._target_controller_id)
  if _SP.UIManager then
    self._ui_close_handle = _SP.UIManager:RegisterListenOnWidgetClosed(self, self._OnUIClosed)
  end
  if self._ui_close_handle then
    _SP.Logger.Log("[Guide] gs_Trigger_UIClose:_BindUICloseEvent: Bind success")
  else
    _SP.Logger.LogWarn("[Guide] gs_Trigger_UIClose:_BindUICloseEvent: Failed to bind UI close event")
  end
end

function gs_Trigger_UIClose:_UnBindUICloseEvent()
  _SP.Logger.Log("[Guide] gs_Trigger_UIClose:_UnBindUICloseEvent")
  if _SP.UIManager and self._ui_close_handle then
    _SP.UIManager:UnRegisterListenOnWidgetClosed(self._ui_close_handle)
    self._ui_close_handle = nil
  end
  self._target_controller_id = nil
  self._target_ui_name = nil
end

function gs_Trigger_UIClose:_OnUIClosed(controllerID)
  if not self._target_controller_id then
    return
  end
  if self._target_controller_id == controllerID then
    _SP.Logger.LogFormat("[Guide] gs_Trigger_UIClose:_OnUIClosed: Target UI closed, ui_name = %q", self._target_ui_name)
    self:OnTriggered()
  end
end

return gs_Trigger_UIClose
