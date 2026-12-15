local c_UMG_IntelCenter_Settlement_CommonFrame = _SP.MakeClass("Module/CommonSubModule/SubModule_IntelCenter_SettlementUI/SettlementStep/IntelSettlementStepControllerBase")

function c_UMG_IntelCenter_Settlement_CommonFrame:OnInitialize()
  self._slot_item_map = {}
  self._pending_animation_count = 0
  self._pending_finish_callback = nil
  self._root_in_handle = self:RegisterCommonInAnimationEndDelegate(self, self._OnRootCommonInFinished)
  self._root_out_handle = self:RegisterCommonOutAnimationEndDelegate(self, self._OnRootCommonOutFinished)
end

function c_UMG_IntelCenter_Settlement_CommonFrame:OnShow()
  local step = self:GetSettlementStep()
  if nil ~= step then
    self:_RefreshCurrencyInfoList(step)
    self:_RefreshNavigationContext(step:GetSlotWidgetMap())
  end
end

function c_UMG_IntelCenter_Settlement_CommonFrame:OnHidden()
end

function c_UMG_IntelCenter_Settlement_CommonFrame:OnUnInitialize()
  if self._root_in_handle ~= nil then
    self:UnRegisterCommonInAnimationEndDelegate(self._root_in_handle)
    self._root_in_handle = nil
  end
  if nil ~= self._root_out_handle then
    self:UnRegisterCommonOutAnimationEndDelegate(self._root_out_handle)
    self._root_out_handle = nil
  end
  for _, item in pairs(self._slot_item_map or {}) do
    self:_DetachSlotWidget(item)
    self:_UnregisterSlotAnimationHandles(item)
  end
  self._slot_item_map = {}
end

function c_UMG_IntelCenter_Settlement_CommonFrame:_BeginStepActive(step, include_root)
  self:SetSettlementStep(step)
  if not include_root then
    self:_RefreshCurrencyInfoList(step)
  end
  self:_BeginAnimationBarrier(function()
    step:OnStepActiveFinish_Base()
  end, true)
  if include_root then
    self:_AddAnimationWait()
    self._waiting_root_in = true
    local flow = step:GetSettlementFlowSystem()
    if nil == flow or not flow:OpenResolvedStepWidget(step) then
      self:_CancelAnimationBarrier()
      return false
    end
  end
  local widget_map = step:GetSlotWidgetMap()
  for _, binding in ipairs(self.ParentSubModule.SubModuleConfig.SettlementCommonSlotBindings) do
    local slot_name = binding.Slot
    local widget_name = widget_map[slot_name]
    local current_item = self._slot_item_map[slot_name]
    if nil ~= widget_name and "" ~= widget_name then
      if nil ~= current_item and current_item.WidgetName == widget_name then
        self:_SetControllerStep(current_item.Controller, step)
      elseif nil == current_item and not self:_OpenSlotWidget(slot_name, widget_name, step) then
        self:_CancelAnimationBarrier()
        return false
      end
    elseif nil ~= current_item then
      self:_CloseSlotWidget(slot_name, current_item)
    end
  end
  self:_RefreshNavigationContext(widget_map)
  self._barrier_committed = true
  self:_TryFinishAnimationBarrier()
  return true
end

function c_UMG_IntelCenter_Settlement_CommonFrame:_BeginStepDeActive(step, next_step)
  self:_BeginAnimationBarrier(function()
    step:OnStepDeActiveFinish_Base()
  end, true)
  local next_widget_map = next_step:GetSlotWidgetMap()
  for _, binding in ipairs(self.ParentSubModule.SubModuleConfig.SettlementCommonSlotBindings) do
    local slot_name = binding.Slot
    local current_item = self._slot_item_map[slot_name]
    local next_widget_name = next_widget_map[slot_name]
    if nil ~= current_item and current_item.WidgetName ~= next_widget_name then
      self:_CloseSlotWidget(slot_name, current_item)
    end
  end
end

function c_UMG_IntelCenter_Settlement_CommonFrame:_CommitStepDeActive()
  self._barrier_committed = true
  self:_TryFinishAnimationBarrier()
end

function c_UMG_IntelCenter_Settlement_CommonFrame:_BeginFinalStepDeActive(step)
  self:_BeginAnimationBarrier(function()
    step:OnStepDeActiveFinish_Base()
  end, true)
  self:_AddAnimationWait()
  self._waiting_root_out = true
  for _, binding in ipairs(self.ParentSubModule.SubModuleConfig.SettlementCommonSlotBindings) do
    local slot_name = binding.Slot
    local current_item = self._slot_item_map[slot_name]
    if nil ~= current_item then
      self:_CloseSlotWidget(slot_name, current_item)
    end
  end
  self:_TryFinishAnimationBarrier()
end

function c_UMG_IntelCenter_Settlement_CommonFrame:_RefreshCurrencyInfoList(step)
  local root = self.WidgetBP ~= nil and self.WidgetBP.Root or nil
  local top_info_widget = nil ~= root and root.UMG_Common_TopInfo_Group or nil
  local top_info_controller = nil ~= top_info_widget and nil ~= self.ViewModel and self.ViewModel:GetWidgetLuaObjectByUserWidget(top_info_widget) or nil
  if nil == top_info_controller or type(top_info_controller.SetCurrencyInfoList) ~= "function" then
    _SP.Logger.LogWarn("[SettlementCommonFrame] Root.UMG_Common_TopInfo_Group controller is unavailable")
    return
  end
  local currency_info_list = step:GetCurrencyInfoList()
  if type(currency_info_list) ~= "table" then
    _SP.Logger.LogWarn("[SettlementCommonFrame] Step GetCurrencyInfoList must return a table")
    currency_info_list = {}
  end
  top_info_controller:SetCurrencyInfoList(currency_info_list)
end

function c_UMG_IntelCenter_Settlement_CommonFrame:_RefreshNavigationContext(widget_map)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, 2, true)
end

function c_UMG_IntelCenter_Settlement_CommonFrame:_OpenSlotWidget(slot_name, widget_name, step)
  local flow = step:GetSettlementFlowSystem()
  local controller, owner = flow:FindWidgetController(widget_name)
  local slot_widget = self.WidgetBP ~= nil and self.WidgetBP[slot_name] or nil
  if nil == controller or nil == owner or nil == slot_widget then
    if nil == slot_widget then
      flow:ReportConfigurationError(string.format("CommonFrame slot not found: %s", slot_name), false)
    end
    return false
  end
  self:_SetControllerStep(controller, step)
  local item = {
    SlotName = slot_name,
    WidgetName = widget_name,
    Controller = controller,
    Owner = owner
  }
  self._slot_item_map[slot_name] = item
  if controller.bIsShow ~= true then
    self:_AddAnimationWait()
    item.InHandle = controller:RegisterCommonInAnimationEndDelegate(self, self._OnSlotCommonInFinished, slot_name, item)
  end
  _SP.UIUtil.AddChildToPanel(slot_widget, self.WidgetBP, self.ControllerID, controller.WidgetBP, controller.ControllerID)
  owner:OpenWidget(widget_name)
  return true
end

function c_UMG_IntelCenter_Settlement_CommonFrame:_CloseSlotWidget(slot_name, item)
  self:_AddAnimationWait()
  item.OutHandle = item.Controller:RegisterCommonOutAnimationEndDelegate(self, self._OnSlotCommonOutFinished, slot_name, item)
  item.Owner:CloseWidget(item.WidgetName)
end

function c_UMG_IntelCenter_Settlement_CommonFrame:_OnSlotCommonInFinished(controller, slot_name, item)
  if item.InHandle ~= nil then
    item.Controller:UnRegisterCommonInAnimationEndDelegate(item.InHandle)
    item.InHandle = nil
  end
  self:_CompleteAnimationWait()
end

function c_UMG_IntelCenter_Settlement_CommonFrame:_OnSlotCommonOutFinished(controller, slot_name, item)
  if item.OutHandle ~= nil then
    item.Controller:UnRegisterCommonOutAnimationEndDelegate(item.OutHandle)
    item.OutHandle = nil
  end
  self:_DetachSlotWidget(item)
  if self._slot_item_map[slot_name] == item then
    self._slot_item_map[slot_name] = nil
  end
  self:_CompleteAnimationWait()
end

function c_UMG_IntelCenter_Settlement_CommonFrame:_OnRootCommonInFinished()
  if self._waiting_root_in then
    self._waiting_root_in = false
    self:_CompleteAnimationWait()
  end
end

function c_UMG_IntelCenter_Settlement_CommonFrame:_OnRootCommonOutFinished()
  if self._waiting_root_out then
    self._waiting_root_out = false
    self:_CompleteAnimationWait()
  end
end

function c_UMG_IntelCenter_Settlement_CommonFrame:_BeginAnimationBarrier(callback, wait_for_commit)
  self._pending_animation_count = 0
  self._pending_finish_callback = callback
  self._barrier_committed = not wait_for_commit
end

function c_UMG_IntelCenter_Settlement_CommonFrame:_AddAnimationWait()
  self._pending_animation_count = self._pending_animation_count + 1
end

function c_UMG_IntelCenter_Settlement_CommonFrame:_CompleteAnimationWait()
  self._pending_animation_count = math.max(0, self._pending_animation_count - 1)
  self:_TryFinishAnimationBarrier()
end

function c_UMG_IntelCenter_Settlement_CommonFrame:_TryFinishAnimationBarrier()
  if not self._barrier_committed or 0 ~= self._pending_animation_count or self._pending_finish_callback == nil then
    return
  end
  local callback = self._pending_finish_callback
  self._pending_finish_callback = nil
  callback()
end

function c_UMG_IntelCenter_Settlement_CommonFrame:_CancelAnimationBarrier()
  self._pending_finish_callback = nil
  self._barrier_committed = false
  self._waiting_root_in = false
  self._waiting_root_out = false
end

function c_UMG_IntelCenter_Settlement_CommonFrame:_SetControllerStep(controller, step)
  if nil ~= controller and nil ~= controller.SetSettlementStep then
    controller:SetSettlementStep(step)
  end
end

function c_UMG_IntelCenter_Settlement_CommonFrame:_UnregisterSlotAnimationHandles(item)
  if item.InHandle ~= nil then
    item.Controller:UnRegisterCommonInAnimationEndDelegate(item.InHandle)
    item.InHandle = nil
  end
  if nil ~= item.OutHandle then
    item.Controller:UnRegisterCommonOutAnimationEndDelegate(item.OutHandle)
    item.OutHandle = nil
  end
end

function c_UMG_IntelCenter_Settlement_CommonFrame:_DetachSlotWidget(item)
  local slot_widget = self.WidgetBP ~= nil and self.WidgetBP[item.SlotName] or nil
  if nil ~= slot_widget and nil ~= item.Controller and nil ~= item.Controller.WidgetBP then
    _SP.UIUtil.RemoveChildFromPanel(slot_widget, item.Controller.WidgetBP, item.Controller.ControllerID)
  end
end

return c_UMG_IntelCenter_Settlement_CommonFrame
