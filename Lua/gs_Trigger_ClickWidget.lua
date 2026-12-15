local gs_Trigger_ClickWidget = _SP.MakeClass("Module/CommonSubModule/SubModule_Guide/GuideStepTriggers/gs_TriggerBase")

function gs_Trigger_ClickWidget:Initialize(step_cfg, widget_finder, ui_system, bIsForced, input_lock_mgr)
  self._step_cfg = step_cfg
  self._widget_finder = widget_finder
  self._ui_system = ui_system
  self.IsForced = bIsForced or false
  self._input_lock_mgr = input_lock_mgr
  self._bound_targets = {}
  self._area_click_bind_id = nil
  self:_BindAreaClickEvent()
end

function gs_Trigger_ClickWidget:OnMinDurationSatisfied()
  self:_HoldGamepadConfirmKeyUnlock()
end

function gs_Trigger_ClickWidget:UnInitialize()
  self:_ReleaseGamepadConfirmKeyUnlock()
  self:_UnBindWidgetClicks()
  self:_UnBindAreaClickEvent()
  self._step_cfg = nil
  self._widget_finder = nil
  self._ui_system = nil
end

function gs_Trigger_ClickWidget:_HoldGamepadConfirmKeyUnlock()
  if not self.IsForced or self._input_lock_mgr == nil then
    return
  end
  self._input_lock_mgr:UnlockGuideRunningKey(_SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_A, "ClickTrigger")
end

function gs_Trigger_ClickWidget:_ReleaseGamepadConfirmKeyUnlock()
  if not self.IsForced or self._input_lock_mgr == nil then
    return
  end
  self._input_lock_mgr:RelockGuideRunningKey(_SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_A)
end

function gs_Trigger_ClickWidget:_ResolveTargetWidget(widget_name, find_type)
  if not (self._step_cfg and self._widget_finder) or not widget_name then
    return nil
  end
  return self._widget_finder:FindWidgetByAreaType(self._step_cfg.UMG_Widget, widget_name, find_type)
end

function gs_Trigger_ClickWidget:_BindWidgetClicks()
  if not self._step_cfg then
    return
  end
  local highlight_names = self._step_cfg.HighLightWidget
  local EWidgetFindTypeEnum = _SP.DataManager.DataEnumTypeConfig.EWidgetFindType
  local find_types = self._step_cfg.HighlightWidgetFindType
  if highlight_names and #highlight_names > 0 then
    for index, widget_name in ipairs(highlight_names) do
      if not self._bound_targets[widget_name] then
        local find_type = find_types and find_types[index] or EWidgetFindTypeEnum.Default
        local widget = self:_ResolveTargetWidget(widget_name, find_type)
        if widget then
          self:_BindOneTargetClick(widget_name, widget)
        end
      end
    end
  end
  self:_BindClickParamTarget()
end

function gs_Trigger_ClickWidget:_BindClickParamTarget()
  if not (self._ui_system and self._widget_finder) or not self._step_cfg then
    return
  end
  local param = self._ui_system:GetStepClickWidgetParam()
  if not param then
    return
  end
  local find_types = self._step_cfg.HighlightWidgetFindType
  local default_find_type = find_types and find_types[1] or _SP.DataManager.DataEnumTypeConfig.EWidgetFindType.Default
  local target_name = self._widget_finder:GetClickWidgetParamName(param, default_find_type)
  if not target_name or self._bound_targets[target_name] then
    return
  end
  local widget = self._widget_finder:ResolveClickWidgetParam(param, self._step_cfg.UMG_Widget, default_find_type)
  if widget then
    self:_BindOneTargetClick(target_name, widget)
  end
end

function gs_Trigger_ClickWidget:_BindOneTargetClick(widget_name, widget)
  if widget.OnClicked == nil then
    _SP.Logger.LogWarn("[Guide] gs_Trigger_ClickWidget:_BindOneTargetClick: target widget has no OnClicked delegate, name=%q", tostring(widget_name))
    self._bound_targets[widget_name] = {widget = widget, handle = nil}
    return
  end
  local handle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(widget.OnClicked, self, self._OnWidgetClicked)
  if handle then
    self._bound_targets[widget_name] = {widget = widget, handle = handle}
  else
    _SP.Logger.LogWarn("[Guide] gs_Trigger_ClickWidget:_BindOneTargetClick: bind failed, name=%q", tostring(widget_name))
  end
end

function gs_Trigger_ClickWidget:_UnBindWidgetClicks()
  for _, bound in pairs(self._bound_targets) do
    if bound.handle then
      _SP.DelegateEntry:UnRegisterCppDelegate(bound.handle)
    end
  end
  self._bound_targets = {}
end

function gs_Trigger_ClickWidget:_DropInvalidBindings()
  for widget_name, bound in pairs(self._bound_targets) do
    if bound.widget == nil or UE.UKismetSystemLibrary.IsValid(bound.widget) ~= true then
      if bound.handle then
        _SP.DelegateEntry:UnRegisterCppDelegate(bound.handle)
      end
      self._bound_targets[widget_name] = nil
    end
  end
end

function gs_Trigger_ClickWidget:_BindAreaClickEvent()
  if self._area_click_bind_id or not self._ui_system then
    return
  end
  self._area_click_bind_id = self._ui_system:RegisterGuideHighlightAreaClickedDelegate(self, self._OnAreaClicked)
end

function gs_Trigger_ClickWidget:_UnBindAreaClickEvent()
  if self._area_click_bind_id and self._ui_system then
    self._ui_system:UnRegisterGuideHighlightAreaClickedDelegate(self._area_click_bind_id)
  end
  self._area_click_bind_id = nil
end

function gs_Trigger_ClickWidget:OnCoreTick_Derived(_)
  if self._triggered then
    return
  end
  self:_DropInvalidBindings()
  self:_BindWidgetClicks()
end

function gs_Trigger_ClickWidget:_OnWidgetClicked()
  _SP.Logger.LogWithGFrameNumber("[Guide] gs_Trigger_ClickWidget:_OnWidgetClicked")
  self:OnTriggered()
end

function gs_Trigger_ClickWidget:_OnAreaClicked()
  _SP.Logger.LogWithGFrameNumber("[Guide] gs_Trigger_ClickWidget:_OnAreaClicked")
  self:OnTriggered()
end

return gs_Trigger_ClickWidget
