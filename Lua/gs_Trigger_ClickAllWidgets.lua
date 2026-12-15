local gs_Trigger_ClickAllWidgets = _SP.MakeClass("Module/CommonSubModule/SubModule_Guide/GuideStepTriggers/gs_TriggerBase")

function gs_Trigger_ClickAllWidgets:OnInitialize(step_cfg, widget_finder, ui_system, bIsForced, input_lock_mgr)
  self._required_name_set = {}
  self._clicked_name_set = {}
  local highlight_names = step_cfg and step_cfg.HighLightWidget or nil
  if highlight_names then
    for _, widget_name in ipairs(highlight_names) do
      self._required_name_set[widget_name] = true
    end
  end
  local required_count = 0
  for _ in pairs(self._required_name_set) do
    required_count = required_count + 1
  end
  self._required_count = required_count
  self._step_cfg = step_cfg
  self._widget_finder = widget_finder
  self._ui_system = ui_system
  self.IsForced = bIsForced or false
  self._input_lock_mgr = input_lock_mgr
  self._bound_targets = {}
  self._area_click_bind_id = nil
  self:_BindAreaClickEvent()
end

function gs_Trigger_ClickAllWidgets:OnMinDurationSatisfied()
  self:_HoldGamepadConfirmKeyUnlock()
end

function gs_Trigger_ClickAllWidgets:UnInitialize()
  self:_ReleaseGamepadConfirmKeyUnlock()
  self:_UnBindWidgetClicks()
  self:_UnBindAreaClickEvent()
  self._step_cfg = nil
  self._widget_finder = nil
  self._ui_system = nil
  self._required_name_set = nil
  self._required_count = nil
  self._clicked_name_set = nil
end

function gs_Trigger_ClickAllWidgets:_HoldGamepadConfirmKeyUnlock()
  if not self.IsForced or self._input_lock_mgr == nil then
    return
  end
  self._input_lock_mgr:UnlockGuideRunningKey(_SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_A, "ClickTrigger")
end

function gs_Trigger_ClickAllWidgets:_ReleaseGamepadConfirmKeyUnlock()
  if not self.IsForced or self._input_lock_mgr == nil then
    return
  end
  self._input_lock_mgr:RelockGuideRunningKey(_SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_A)
end

function gs_Trigger_ClickAllWidgets:_ResolveTargetWidget(widget_name, find_type)
  if not (self._step_cfg and self._widget_finder) or not widget_name then
    return nil
  end
  return self._widget_finder:FindWidgetByAreaType(self._step_cfg.UMG_Widget, widget_name, find_type)
end

function gs_Trigger_ClickAllWidgets:_BindWidgetClicks()
  if not self._step_cfg then
    return
  end
  local highlight_names = self._step_cfg.HighLightWidget
  if not highlight_names or 0 == #highlight_names then
    return
  end
  local EWidgetFindTypeEnum = _SP.DataManager.DataEnumTypeConfig.EWidgetFindType
  local find_types = self._step_cfg.HighlightWidgetFindType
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

function gs_Trigger_ClickAllWidgets:_BindOneTargetClick(widget_name, widget)
  if widget.OnClicked == nil then
    _SP.Logger.LogWarn("[Guide] gs_Trigger_ClickAllWidgets:_BindOneTargetClick: target widget has no OnClicked delegate, name=%q", tostring(widget_name))
    self._bound_targets[widget_name] = {widget = widget, handle = nil}
    return
  end
  local handle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(widget.OnClicked, self, function()
    self:_OnWidgetClicked(widget_name)
  end)
  if handle then
    self._bound_targets[widget_name] = {widget = widget, handle = handle}
  else
    _SP.Logger.LogWarn("[Guide] gs_Trigger_ClickAllWidgets:_BindOneTargetClick: bind failed, name=%q", tostring(widget_name))
  end
end

function gs_Trigger_ClickAllWidgets:_UnBindWidgetClicks()
  for _, bound in pairs(self._bound_targets) do
    if bound.handle then
      _SP.DelegateEntry:UnRegisterCppDelegate(bound.handle)
    end
  end
  self._bound_targets = {}
end

function gs_Trigger_ClickAllWidgets:_DropInvalidBindings()
  for widget_name, bound in pairs(self._bound_targets) do
    if bound.widget == nil or UE.UKismetSystemLibrary.IsValid(bound.widget) ~= true then
      if bound.handle then
        _SP.DelegateEntry:UnRegisterCppDelegate(bound.handle)
      end
      self._bound_targets[widget_name] = nil
    end
  end
end

function gs_Trigger_ClickAllWidgets:_BindAreaClickEvent()
  if self._area_click_bind_id or not self._ui_system then
    return
  end
  self._area_click_bind_id = self._ui_system:RegisterGuideHighlightAreaClickedDelegate(self, self._OnAreaClicked)
end

function gs_Trigger_ClickAllWidgets:_UnBindAreaClickEvent()
  if self._area_click_bind_id and self._ui_system then
    self._ui_system:UnRegisterGuideHighlightAreaClickedDelegate(self._area_click_bind_id)
  end
  self._area_click_bind_id = nil
end

function gs_Trigger_ClickAllWidgets:OnCoreTick_Derived(_)
  if self._triggered then
    return
  end
  self:_DropInvalidBindings()
  self:_BindWidgetClicks()
end

function gs_Trigger_ClickAllWidgets:_OnWidgetClicked(widget_name)
  _SP.Logger.LogWithGFrameNumber("[Guide] gs_Trigger_ClickAllWidgets:_OnWidgetClicked, name=%q", tostring(widget_name))
  self:_MarkTargetClicked(widget_name)
end

function gs_Trigger_ClickAllWidgets:_OnAreaClicked(widget_name)
  _SP.Logger.LogWithGFrameNumber("[Guide] gs_Trigger_ClickAllWidgets:_OnAreaClicked, name=%q", tostring(widget_name))
  self:_MarkTargetClicked(widget_name)
end

function gs_Trigger_ClickAllWidgets:_MarkTargetClicked(widget_name)
  if self._triggered then
    return
  end
  if not widget_name then
    _SP.Logger.LogWarn("[Guide] gs_Trigger_ClickAllWidgets:_MarkTargetClicked: click without target name, ignore")
    return
  end
  if not self._required_name_set or not self._required_name_set[widget_name] then
    _SP.Logger.LogWarn("[Guide] gs_Trigger_ClickAllWidgets:_MarkTargetClicked: unknown target name=%q, ignore", tostring(widget_name))
    return
  end
  if self._clicked_name_set[widget_name] then
    return
  end
  self._clicked_name_set[widget_name] = true
  local clicked_count = 0
  for _ in pairs(self._clicked_name_set) do
    clicked_count = clicked_count + 1
  end
  if clicked_count >= self._required_count then
    _SP.Logger.LogWithGFrameNumber("[Guide] gs_Trigger_ClickAllWidgets:_MarkTargetClicked: all targets clicked, count=%q", tostring(clicked_count))
    self:OnTriggered()
  end
end

return gs_Trigger_ClickAllWidgets
