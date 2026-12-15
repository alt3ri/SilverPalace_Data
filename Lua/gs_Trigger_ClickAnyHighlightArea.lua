local gs_Trigger_ClickAnyHighlightArea = _SP.MakeClass("Module/CommonSubModule/SubModule_Guide/GuideStepTriggers/gs_TriggerBase")

function gs_Trigger_ClickAnyHighlightArea:Initialize(ui_system, bIsForced, input_lock_mgr)
  self._ui_system = ui_system
  self.IsForced = bIsForced or false
  self._input_lock_mgr = input_lock_mgr
  self._area_click_bind_id = nil
  self:_BindAreaClickEvent()
end

function gs_Trigger_ClickAnyHighlightArea:OnMinDurationSatisfied()
  self:_HoldGamepadConfirmKeyUnlock()
end

function gs_Trigger_ClickAnyHighlightArea:UnInitialize()
  self:_ReleaseGamepadConfirmKeyUnlock()
  self:_UnBindAreaClickEvent()
  self._ui_system = nil
end

function gs_Trigger_ClickAnyHighlightArea:_HoldGamepadConfirmKeyUnlock()
  if not self.IsForced or self._input_lock_mgr == nil then
    return
  end
  self._input_lock_mgr:UnlockGuideRunningKey(_SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_A, "ClickTrigger")
end

function gs_Trigger_ClickAnyHighlightArea:_ReleaseGamepadConfirmKeyUnlock()
  if not self.IsForced or self._input_lock_mgr == nil then
    return
  end
  self._input_lock_mgr:RelockGuideRunningKey(_SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_A)
end

function gs_Trigger_ClickAnyHighlightArea:_BindAreaClickEvent()
  if self._area_click_bind_id or not self._ui_system then
    return
  end
  self._area_click_bind_id = self._ui_system:RegisterGuideHighlightAreaClickedDelegate(self, self._OnAreaClicked)
end

function gs_Trigger_ClickAnyHighlightArea:_UnBindAreaClickEvent()
  if self._area_click_bind_id and self._ui_system then
    self._ui_system:UnRegisterGuideHighlightAreaClickedDelegate(self._area_click_bind_id)
  end
  self._area_click_bind_id = nil
end

function gs_Trigger_ClickAnyHighlightArea:_OnAreaClicked()
  _SP.Logger.LogWithGFrameNumber("[Guide] gs_Trigger_ClickAnyHighlightArea:_OnAreaClicked")
  self:OnTriggered()
end

return gs_Trigger_ClickAnyHighlightArea
