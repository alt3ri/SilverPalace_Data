local v_CharacterTraining_Tab = {}

function v_CharacterTraining_Tab:OnConstruct(owner_controller)
  self._owner = owner_controller
  self._tab_index = -1
end

function v_CharacterTraining_Tab:Attach(widget, no_update)
  if nil == widget then
    _SP.Logger.LogError("v_CharacterTraining_Tab:Attach: Parameter widget is nil !")
    return false
  end
  if nil ~= self._widget then
    _SP.Logger.LogWarn("v_CharacterTraining_Tab:Attach: Already attached !")
    return false
  end
  self._widget = widget
  self._marked_selected = nil
  if nil ~= widget.Button_Click then
    if nil ~= self._click_delegate_id then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._click_delegate_id)
      self._click_delegate_id = nil
    end
    self._click_delegate_id = _SP.DelegateEntry:RegisterMulticastCPPDelegate(widget.Button_Click.OnClicked, self, self._OnBtnClicked)
  else
    _SP.Logger.LogError("v_CharacterTraining_Tab:Attach: Button_Click not found in UMG_CharacterShow_TabItem")
  end
  if not no_update then
    self:Update()
  end
  if nil ~= self._tab_cfg and nil ~= self._tab_cfg.RedDotType and nil ~= self._owner.ParentSubModule.RedDotUI then
    self._red_dot_register_id = self._owner.ParentSubModule.RedDotUI:RegisterRedDotWidget(self._tab_cfg.RedDotType, self._widget.UMG_Common_RedDot, self._owner.ParentSubModule:GetCurrentCharacterInstID())
  end
  return true
end

function v_CharacterTraining_Tab:Detach()
  if self._widget == nil then
    return false
  end
  self._widget = nil
  if nil ~= self._click_delegate_id then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._click_delegate_id)
    self._click_delegate_id = nil
  end
  if nil ~= self._icon_handle then
    self._owner.IconLoader:ReleaseHandle(self._icon_handle)
    self._icon_handle = nil
  end
  if nil ~= self._focus_icon_handle then
    self._owner.IconLoader:ReleaseHandle(self._focus_icon_handle)
    self._focus_icon_handle = nil
  end
  if nil ~= self._red_dot_register_id and nil ~= self._owner.ParentSubModule.RedDotUI then
    self._owner.ParentSubModule.RedDotUI:UnRegisterRedDotWidgetByRegisterID(self._red_dot_register_id)
    self._red_dot_register_id = nil
  end
  self._navigation_context_id = nil
  self._marked_selected = nil
  return true
end

function v_CharacterTraining_Tab:Update()
  if self._widget == nil then
    return
  end
  if nil == self._entry_func_cfg then
    self._widget:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  if nil ~= self._entry_func_cfg.FocusIconPath then
    if nil ~= self._focus_icon_handle then
      self._owner.IconLoader:ReleaseHandle(self._focus_icon_handle)
    end
    self._focus_icon_handle = self._owner.IconLoader:LoadIcon(self._entry_func_cfg.FocusIconPath, self, self._OnFocusIconLoaded)
  end
  self._widget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self:UpdateSelected(true)
end

function v_CharacterTraining_Tab:GetTabConfig()
  return self._tab_cfg
end

function v_CharacterTraining_Tab:SetTabIndex(tab_index)
  self._tab_index = tab_index
end

function v_CharacterTraining_Tab:GetEntryFuncConfig()
  return self._entry_func_cfg
end

function v_CharacterTraining_Tab:SetTabConfig(tab_cfg, no_update)
  if type(tab_cfg) ~= "table" or self._tab_cfg == tab_cfg then
    return false
  end
  self._tab_cfg = tab_cfg
  if type(tab_cfg.EntryFunction) == "number" then
    self._entry_func_cfg = self._owner.ParentSubModule:GetTrainingFuncConfig(tab_cfg.EntryFunction)
  else
    _SP.Logger.LogError("v_CharacterTraining_Tab:SetTabConfig: EntryFunction not found in C_CharacterTrainingTabTable at row with ID = %s", tab_cfg.ID)
  end
  if not no_update then
    self:Update()
  end
  if self._red_dot_register_id ~= nil and nil ~= self._owner.ParentSubModule.RedDotUI then
    self._owner.ParentSubModule.RedDotUI:UnRegisterRedDotWidgetByRegisterID(self._red_dot_register_id)
    self._red_dot_register_id = nil
  end
  if nil ~= tab_cfg.RedDotType and nil ~= self._widget and nil ~= self._owner.ParentSubModule.RedDotUI then
    self._red_dot_register_id = self._owner.ParentSubModule.RedDotUI:RegisterRedDotWidget(tab_cfg.RedDotType, self._widget.UMG_Common_RedDot, self._owner.ParentSubModule:GetCurrentCharacterInstID())
  end
  return true
end

function v_CharacterTraining_Tab:SetCurrentCharacterInstID(inst_id)
  if self._red_dot_register_id ~= nil and nil ~= self._owner.ParentSubModule.RedDotUI then
    self._owner.ParentSubModule.RedDotUI:UnRegisterRedDotWidgetByRegisterID(self._red_dot_register_id)
    self._red_dot_register_id = nil
  end
  if nil ~= inst_id and inst_id > 0 and nil ~= self._tab_cfg and nil ~= self._tab_cfg.RedDotType and nil ~= self._widget and nil ~= self._owner.ParentSubModule.RedDotUI then
    self._red_dot_register_id = self._owner.ParentSubModule.RedDotUI:RegisterRedDotWidget(self._tab_cfg.RedDotType, self._widget.UMG_Common_RedDot, inst_id)
  end
end

function v_CharacterTraining_Tab:UpdateSelected(force)
  if self._widget == nil then
    return
  end
  local is_selected = nil ~= self._tab_cfg and self._owner:GetFocusedTrainingTab() == self._tab_cfg.Tab
  local selected_changed = self._marked_selected ~= is_selected
  local reapplied = true == force
  if reapplied then
    self._widget:MarkSelected(not is_selected)
    self._widget:MarkSelected(is_selected)
  elseif selected_changed then
    self._widget:MarkSelected(is_selected)
  end
  if selected_changed or reapplied then
    self._marked_selected = is_selected
  end
  if is_selected then
    self:UpdateNavigationContext()
  else
    self._navigation_context_id = nil
  end
end

function v_CharacterTraining_Tab:UpdateNavigationContext()
  if self._widget == nil or nil == self._tab_cfg then
    return
  end
  local context_id = 0
  if self._tab_cfg.EntryFunction == _SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.TalentSkill then
    context_id = 1
  elseif self._tab_cfg.EntryFunction == _SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.Cognito then
    context_id = 2
  end
  if self._navigation_context_id == context_id then
    return
  end
  self._navigation_context_id = context_id
  _SP.UIManager:SetNavigationContextId(self._widget, context_id, false)
end

function v_CharacterTraining_Tab:_OnFocusIconLoaded(icon_texture)
  self._focus_icon_handle = nil
  if nil == self._widget then
    return
  end
  self._widget.Img_icon_S:SetBrushFromTexture(icon_texture)
  self._widget.Img_icon_N:SetBrushFromTexture(icon_texture)
end

function v_CharacterTraining_Tab:_OnBtnClicked(delegate_id)
  if self._tab_cfg == nil or nil == self._tab_cfg.EntryFunction then
    return
  end
  if self._tab_index >= 0 then
    self._owner:SetFocusedTabByIndex(self._tab_index)
  end
  local parent_sub_module = self._owner.ParentSubModule
  local current_func = parent_sub_module:GetCurrentTrainingFunction()
  if self._tab_cfg.EntryFunction == current_func and not parent_sub_module:IsSwitching() then
    self._owner:RefreshTabSelection(true)
    return
  end
  if not parent_sub_module:IsValidTrainingTab(self._tab_cfg.Tab) then
    parent_sub_module:ShowToastWidgetByID(1000012137)
    self._owner:RefreshTabSelection(true, true)
    return
  end
  if not parent_sub_module:SwitchFunction(self._tab_cfg.EntryFunction) then
    self._owner:RefreshTabSelection(true, true)
    return
  end
  self._owner:RefreshTabSelection(true)
end

return v_CharacterTraining_Tab
