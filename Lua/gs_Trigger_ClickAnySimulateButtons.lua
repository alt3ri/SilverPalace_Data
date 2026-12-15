local gs_Trigger_ClickAnySimulateButtons = _SP.MakeClass("Module/CommonSubModule/SubModule_Guide/GuideStepTriggers/gs_TriggerBase")

function gs_Trigger_ClickAnySimulateButtons:Initialize(step_cfg, widget_finder, ui_system, bIsForced, input_lock_mgr)
  self._step_cfg = step_cfg
  self._widget_finder = widget_finder
  self._ui_system = ui_system
  self.IsForced = bIsForced or false
  self._input_lock_mgr = input_lock_mgr
  self._area_click_bind_id = nil
  self._simulating = false
  self:_BindAreaClickEvent()
end

function gs_Trigger_ClickAnySimulateButtons:OnMinDurationSatisfied()
  self:_HoldGamepadConfirmKeyUnlock()
end

function gs_Trigger_ClickAnySimulateButtons:UnInitialize()
  self:_ReleaseGamepadConfirmKeyUnlock()
  self:_UnBindAreaClickEvent()
  self._step_cfg = nil
  self._widget_finder = nil
  self._ui_system = nil
  self._simulating = false
end

function gs_Trigger_ClickAnySimulateButtons:_HoldGamepadConfirmKeyUnlock()
  if not self.IsForced or self._input_lock_mgr == nil then
    return
  end
  self._input_lock_mgr:UnlockGuideRunningKey(_SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_A, "ClickTrigger")
end

function gs_Trigger_ClickAnySimulateButtons:_ReleaseGamepadConfirmKeyUnlock()
  if not self.IsForced or self._input_lock_mgr == nil then
    return
  end
  self._input_lock_mgr:RelockGuideRunningKey(_SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_A)
end

function gs_Trigger_ClickAnySimulateButtons:_BindAreaClickEvent()
  if self._area_click_bind_id or not self._ui_system then
    return
  end
  self._area_click_bind_id = self._ui_system:RegisterGuideHighlightAreaClickedDelegate(self, self._OnAreaClicked)
end

function gs_Trigger_ClickAnySimulateButtons:_UnBindAreaClickEvent()
  if self._area_click_bind_id and self._ui_system then
    self._ui_system:UnRegisterGuideHighlightAreaClickedDelegate(self._area_click_bind_id)
  end
  self._area_click_bind_id = nil
end

function gs_Trigger_ClickAnySimulateButtons:_OnAreaClicked(widget_name)
  if self._simulating or self._triggered then
    return
  end
  _SP.Logger.LogWithGFrameNumber("[Guide] gs_Trigger_ClickAnySimulateButtons:_OnAreaClicked name=%q", tostring(widget_name))
  self._simulating = true
  self:_BroadcastConfiguredButtons()
  self._simulating = false
  self:OnTriggered()
end

function gs_Trigger_ClickAnySimulateButtons:_BroadcastConfiguredButtons()
  local step_cfg = self._step_cfg
  if not step_cfg or not self._widget_finder then
    return
  end
  local names = step_cfg.HighLightWidget
  if not names then
    return
  end
  local find_types = step_cfg.HighlightWidgetFindType
  local default_find_type = _SP.DataManager.DataEnumTypeConfig.EWidgetFindType.Default
  for index, widget_name in ipairs(names) do
    local find_type = find_types and find_types[index] or default_find_type
    local widget = self._widget_finder:FindWidgetByAreaType(step_cfg.UMG_Widget, widget_name, find_type)
    if widget and widget.OnClicked then
      widget.OnClicked:Broadcast()
    end
  end
end

return gs_Trigger_ClickAnySimulateButtons
