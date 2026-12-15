local gs_Trigger_ClickAnywhere = _SP.MakeClass("Module/CommonSubModule/SubModule_Guide/GuideStepTriggers/gs_TriggerBase")

function gs_Trigger_ClickAnywhere:Initialize(ui_system, bIsForced, input_lock_mgr)
  self._ui_system = ui_system
  self.IsForced = bIsForced or false
  self._input_lock_mgr = input_lock_mgr
  self._mask_click_bind_id = nil
  self:_BindMaskClickEvent()
  self:_BindAreaClickEvent()
end

function gs_Trigger_ClickAnywhere:OnMinDurationSatisfied()
  self:_HoldGamepadConfirmKeyUnlock()
end

function gs_Trigger_ClickAnywhere:UnInitialize()
  self:_ReleaseGamepadConfirmKeyUnlock()
  self:_UnBindMaskClickEvent()
  self:_UnBindAreaClickEvent()
  self._ui_system = nil
end

function gs_Trigger_ClickAnywhere:_HoldGamepadConfirmKeyUnlock()
  if not self.IsForced or self._input_lock_mgr == nil then
    return
  end
  self._input_lock_mgr:UnlockGuideRunningKey(_SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_A, "ClickTrigger")
end

function gs_Trigger_ClickAnywhere:_ReleaseGamepadConfirmKeyUnlock()
  if not self.IsForced or self._input_lock_mgr == nil then
    return
  end
  self._input_lock_mgr:RelockGuideRunningKey(_SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_A)
end

function gs_Trigger_ClickAnywhere:_BindMaskClickEvent()
  if self._mask_click_bind_id or not self._ui_system then
    return
  end
  self._mask_click_bind_id = self._ui_system:RegisterGuideMaskClickedDelegate(self, self._OnMaskClicked)
end

function gs_Trigger_ClickAnywhere:_UnBindMaskClickEvent()
  if self._mask_click_bind_id and self._ui_system then
    self._ui_system:UnRegisterGuideMaskClickedDelegate(self._mask_click_bind_id)
  end
  self._mask_click_bind_id = nil
end

function gs_Trigger_ClickAnywhere:_BindAreaClickEvent()
  if self._area_click_bind_id or not self._ui_system then
    return
  end
  self._area_click_bind_id = self._ui_system:RegisterGuideHighlightAreaClickedDelegate(self, self._OnAreaClicked)
end

function gs_Trigger_ClickAnywhere:_UnBindAreaClickEvent()
  if self._area_click_bind_id and self._ui_system then
    self._ui_system:UnRegisterGuideHighlightAreaClickedDelegate(self._area_click_bind_id)
  end
  self._area_click_bind_id = nil
end

function gs_Trigger_ClickAnywhere:_OnAreaClicked()
  _SP.Logger.LogWithGFrameNumber("[Guide] gs_Trigger_ClickAnywhere:_OnAreaClicked")
  self:OnTriggered()
end

function gs_Trigger_ClickAnywhere:_OnMaskClicked()
  _SP.Logger.LogWithGFrameNumber("[Guide] gs_Trigger_ClickAnywhere:_OnMaskClicked")
  self:OnTriggered()
end

return gs_Trigger_ClickAnywhere
