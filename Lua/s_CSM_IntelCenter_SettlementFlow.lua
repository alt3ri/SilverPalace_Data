local s_CSM_IntelCenter_SettlementFlow = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local INPUT_LOCK_WATCHDOG_TIMEOUT = 3.0

function s_CSM_IntelCenter_SettlementFlow:OnConstruct()
  self._declared_sub_module_names = {}
  self._current_step_index = 0
  self._current_step = nil
  self._current_root_controller = nil
  self._current_root_owner = nil
  self._pending_step = nil
  self._pending_step_index = nil
  self._proxy = nil
  self._proxy_name = nil
  self._switcher_handle = nil
  self._is_transitioning = false
  self._is_flow_active = false
  self._is_exiting = false
  self._is_finalized = false
  self._is_stopped_by_error = false
  self._has_notified_active_finish = false
  self._has_notified_deactive_finish = false
  self._owns_input_lock = false
  self._input_lock_watchdog_handle = nil
  self._input_lock_watchdog_elapsed = 0
  self._sub_module_load_finish_bind_id = nil
  self._load_waiting_handle = nil
  self._root_animation_handle = nil
  self._root_animation_controller = nil
  self._root_animation_kind = nil
  self._root_animation_step = nil
  self._root_animation_committed = false
  self._root_animation_completed = false
  self.Delegate_StepActive = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_StepActiveFinish = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_StepDeActive = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_StepDeActiveFinish = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function s_CSM_IntelCenter_SettlementFlow:OnInitialize()
end

function s_CSM_IntelCenter_SettlementFlow:OnUnInitialize()
  self:_FinalizeProxy()
  self:_UnregisterSubModuleLoadDelegate()
  self:_ReleaseLoadWaitingHandle()
  self:_UnregisterRootAnimationDelegate()
  self:_ReleaseInputLock()
  self:_ReleaseDeclaredSubModules()
  self:_ResetRuntimeState()
  self.Delegate_StepActive = nil
  self.Delegate_StepActiveFinish = nil
  self.Delegate_StepDeActive = nil
  self.Delegate_StepDeActiveFinish = nil
end

function s_CSM_IntelCenter_SettlementFlow:_FindRegisteredClassPath(class_list, class_name, registry_name)
  if type(class_name) ~= "string" or "" == class_name then
    return nil
  end
  local class_path
  for _, item in ipairs(class_list or {}) do
    if item.Name == class_name then
      if "string" ~= type(item.ClassPath) or "" == item.ClassPath then
        _SP.Logger.LogError("[IntelSettlementFlow] Invalid %s class path: %s", registry_name, class_name)
        return nil
      end
      if nil ~= class_path then
        _SP.Logger.LogError("[IntelSettlementFlow] Duplicate %s name: %s", registry_name, class_name)
        return nil
      end
      class_path = item.ClassPath
    end
  end
  return class_path
end

function s_CSM_IntelCenter_SettlementFlow:GetCommonStepConfig(step_id)
  local table_type = _SP.DataManager.DBConfig.TableType.C_IntelCenterSettlementCommStep
  return nil ~= table_type and _SP.DataManager:GetTableRowByID(table_type, step_id) or nil
end

function s_CSM_IntelCenter_SettlementFlow:GetLocID(key)
  local config = self.ParentSubModule ~= nil and self.ParentSubModule.SubModuleConfig or nil
  local loc_id_table = nil ~= config and config.LocIDTable or nil
  local loc_id = nil ~= loc_id_table and loc_id_table[key] or nil
  if nil == loc_id then
    _SP.Logger.LogWarn("[IntelSettlementFlow:GetLocID] LocID not found, key=%s", tostring(key))
  end
  return loc_id
end

function s_CSM_IntelCenter_SettlementFlow:CreateCommonStep(step_id)
  local row = self:GetCommonStepConfig(step_id)
  if nil == row then
    self:ReportConfigurationError(string.format("C_IntelCenterSettlementCommStep missing ID: %s", tostring(step_id)), false)
    return nil
  end
  local config = self.ParentSubModule.SubModuleConfig
  local class_path = self:_FindRegisteredClassPath(config.SettlementStepClassList, row.Step_Interface, "SettlementStep")
  if nil == class_path then
    self:ReportConfigurationError(string.format("Settlement Step class not registered: %s", tostring(row.Step_Interface)), false)
    return nil
  end
  local step_class = _SP.MakeClass(class_path)
  return step_class.New(row, config.SettlementCommonFrameWidgetName, config.SettlementCommonSlotBindings)
end

function s_CSM_IntelCenter_SettlementFlow:OnSystemFunctionConstruct(params, waiting_list)
  self:_ReleaseDeclaredSubModules()
  self._declared_sub_module_names = {}
  local active_params = params.ActiveParams
  local proxy_name, proxy_class_path
  for _, item in ipairs(self.ParentSubModule.SubModuleConfig.GameplayProxyClassList) do
    if active_params[item.Name] ~= nil then
      proxy_name = item.Name
      proxy_class_path = item.ClassPath
    end
  end
  if nil == proxy_class_path then
    return
  end
  self._proxy_name = proxy_name
  self._switcher_handle = params.SwitcherHandle
  local proxy_class = _SP.MakeClass(proxy_class_path)
  self._proxy = proxy_class.New(self, params.ActiveParams or {})
  local sub_module_names = self._proxy:GetSubModules()
  if type(sub_module_names) == "table" then
    for _, sub_module_name in ipairs(sub_module_names) do
      if type(sub_module_name) == "string" and "" ~= sub_module_name then
        self._declared_sub_module_names[#self._declared_sub_module_names + 1] = sub_module_name
      end
    end
  end
  self:_LoadDeclaredSubModules()
end

function s_CSM_IntelCenter_SettlementFlow:OnSystemFunctionLoad(params, waiting_list)
  if self._proxy == nil then
    return
  end
  self:_LoadDeclaredSubModules()
  if self:_AreDeclaredSubModulesStable() then
    return
  end
  if nil ~= waiting_list and nil == self._load_waiting_handle then
    self._load_waiting_handle = waiting_list:RegisterWaitingList("IntelCenterSettlementFlow_SubModules")
  end
  if nil == self._sub_module_load_finish_bind_id then
    self._sub_module_load_finish_bind_id = self.ParentSubModule.MainModule:RegisterSubModuleLoadFinishDelegate(self, self._OnDeclaredSubModuleLoadFinish)
  end
  self:_TryFinishDeclaredSubModuleLoad()
end

function s_CSM_IntelCenter_SettlementFlow:OnSystemFunctionActive(params)
  if self._proxy == nil then
    self._is_flow_active = true
    self:ReportConfigurationError(string.format("Settlement Proxy is not registered or was not constructed: %s", tostring(self._proxy_name)), true)
    return
  end
  self._switcher_handle = params.SwitcherHandle
  self._is_flow_active = true
  self._is_exiting = false
  self._is_finalized = false
  if self._is_stopped_by_error then
    self._is_transitioning = false
    self:_ReleaseInputLock()
    self:_NotifySystemFunctionActiveFinish()
    return
  end
  self:_AcquireInputLock()
  local first_step = self._proxy:GetStep(1, nil)
  if nil == first_step then
    self:ExitSettlementFlow()
    return
  end
  self._current_step_index = 1
  self._current_step = first_step
  first_step:OnStepInitialize(self, self._proxy, 1)
  self._is_transitioning = true
  first_step:OnStepActive_Base()
  if not first_step:OpenWidget() and not self._is_stopped_by_error then
    self:ReportConfigurationError("Settlement first step widget open failed", true)
  end
end

function s_CSM_IntelCenter_SettlementFlow:OnSystemFunctionDeActive(params)
  if not self._is_flow_active then
    self:_NotifySystemFunctionDeActiveFinish()
    return
  end
  self._is_exiting = true
  self._is_transitioning = true
  self:_AcquireInputLock()
  if self._current_step ~= nil then
    self._current_step:CloseWidget(nil)
    self._current_step:OnStepDeActive_Base()
  else
    self:_FinishFlowDeActive()
  end
end

function s_CSM_IntelCenter_SettlementFlow:_LoadDeclaredSubModules()
  for _, sub_module_name in ipairs(self._declared_sub_module_names) do
    self:_LoadDeclaredSubModule(sub_module_name)
  end
end

function s_CSM_IntelCenter_SettlementFlow:_LoadDeclaredSubModule(sub_module_name)
  local main_module = self.ParentSubModule.MainModule
  local source = self.ParentSubModule.SubModuleConfig.SettlementFlowSubModuleLoadSource
  if not main_module:IsSubModuleReferenced(sub_module_name, source) then
    main_module:LoadSubModule(sub_module_name, source, true)
  end
  if main_module:IsSubModuleStable(sub_module_name) then
    self:_OnDeclaredSubModuleLoadFinish(sub_module_name, main_module:GetSubModule(sub_module_name))
  end
end

function s_CSM_IntelCenter_SettlementFlow:_ReleaseDeclaredSubModules()
  local parent_sub_module = self.ParentSubModule
  if nil == parent_sub_module then
    return
  end
  local main_module = parent_sub_module.MainModule
  local sub_module_config = parent_sub_module.SubModuleConfig
  local source = nil ~= sub_module_config and sub_module_config.SettlementFlowSubModuleLoadSource or nil
  if nil == main_module or type(source) ~= "string" then
    return
  end
  local sub_module_names = {}
  for _, sub_module_name in ipairs(self._declared_sub_module_names or {}) do
    if main_module:IsSubModuleReferenced(sub_module_name, source) then
      sub_module_names[#sub_module_names + 1] = sub_module_name
    end
  end
  if #sub_module_names < 1 then
    return
  end
  _SP.Logger.LogWithGFrameNumber("[IntelSettlementFlow] Release declared sub modules: { %s }, source: %s", table.concat(sub_module_names, ", "), source)
  main_module:UnLoadSubModules(sub_module_names, source)
end

function s_CSM_IntelCenter_SettlementFlow:_AreDeclaredSubModulesStable()
  for _, sub_module_name in ipairs(self._declared_sub_module_names) do
    if not self.ParentSubModule.MainModule:IsSubModuleStable(sub_module_name) then
      return false
    end
  end
  return true
end

function s_CSM_IntelCenter_SettlementFlow:_OnDeclaredSubModuleLoadFinish(sub_module_name, sub_module)
  self:_TryFinishDeclaredSubModuleLoad()
end

function s_CSM_IntelCenter_SettlementFlow:_TryFinishDeclaredSubModuleLoad()
  if not self:_AreDeclaredSubModulesStable() then
    return
  end
  self:_UnregisterSubModuleLoadDelegate()
  self:_ReleaseLoadWaitingHandle()
end

function s_CSM_IntelCenter_SettlementFlow:_UnregisterSubModuleLoadDelegate()
  if self._sub_module_load_finish_bind_id ~= nil then
    self.ParentSubModule.MainModule:UnRegisterSubModuleLoadFinishDelegate(self._sub_module_load_finish_bind_id)
    self._sub_module_load_finish_bind_id = nil
  end
end

function s_CSM_IntelCenter_SettlementFlow:_ReleaseLoadWaitingHandle()
  if self._load_waiting_handle ~= nil then
    self._load_waiting_handle:OnWaitingOver()
    self._load_waiting_handle = nil
  end
end

function s_CSM_IntelCenter_SettlementFlow:GotoNextStep()
  if self._proxy == nil or nil == self._current_step or self._is_transitioning or self._is_exiting or self._is_stopped_by_error then
    return false
  end
  local next_index = self._current_step_index + 1
  local next_step = self._proxy:GetStep(next_index, self._current_step)
  if nil == next_step then
    return self:ExitSettlementFlow()
  end
  self._pending_step = next_step
  self._pending_step_index = next_index
  self._is_transitioning = true
  self:_AcquireInputLock()
  self._current_step:CloseWidget(next_step)
  self._current_step:OnStepDeActive_Base()
  return true
end

function s_CSM_IntelCenter_SettlementFlow:HasNextStep()
  if self._proxy == nil or nil == self._current_step then
    return false
  end
  return nil ~= self._proxy:GetStep(self._current_step_index + 1, self._current_step)
end

function s_CSM_IntelCenter_SettlementFlow:ExitSettlementFlow()
  if self._is_exiting then
    return false
  end
  self._is_exiting = true
  self:_NotifySystemFunctionActiveFinish()
  if self._switcher_handle ~= nil then
    self._switcher_handle:OnSystemExit()
    return true
  end
  self:_FinishFlowDeActive()
  return false
end

function s_CSM_IntelCenter_SettlementFlow:IsTransitioning()
  return self._is_transitioning
end

function s_CSM_IntelCenter_SettlementFlow:IsFlowActive()
  return self._is_flow_active
end

function s_CSM_IntelCenter_SettlementFlow:OnStepActive(step)
  self.Delegate_StepActive:Broadcast(step)
end

function s_CSM_IntelCenter_SettlementFlow:OnStepActiveFinish(step)
  self.Delegate_StepActiveFinish:Broadcast(step)
  if step ~= self._current_step then
    return
  end
  self._is_transitioning = false
  self:_ReleaseInputLock()
  if 1 == self._current_step_index then
    self:_NotifySystemFunctionActiveFinish()
  end
end

function s_CSM_IntelCenter_SettlementFlow:OnStepDeActive(step)
  self.Delegate_StepDeActive:Broadcast(step)
end

function s_CSM_IntelCenter_SettlementFlow:OnStepDeActiveFinish(step)
  self.Delegate_StepDeActiveFinish:Broadcast(step)
  if step ~= self._current_step then
    return
  end
  if self._is_exiting then
    self:_FinishFlowDeActive()
    return
  end
  local next_step = self._pending_step
  local next_index = self._pending_step_index
  self._pending_step = nil
  self._pending_step_index = nil
  if nil == next_step then
    self:ExitSettlementFlow()
    return
  end
  local is_same_root = step:GetRootWidgetName() == next_step:GetRootWidgetName()
  self._current_step = next_step
  self._current_step_index = next_index
  next_step:OnStepInitialize(self, self._proxy, next_index)
  if is_same_root then
    self:_UpdateRetainedControllers(next_step)
  else
    self._current_root_controller = nil
    self._current_root_owner = nil
  end
  next_step:OnStepActive_Base()
  if not next_step:OpenWidget() and not self._is_stopped_by_error then
    self:ReportConfigurationError("Settlement next step widget open failed", true)
  end
end

function s_CSM_IntelCenter_SettlementFlow:FindWidgetController(widget_name)
  local candidate_list = {}
  local owner_list = {
    self.ParentSubModule
  }
  for _, sub_module_name in ipairs(self._declared_sub_module_names) do
    local sub_module = self.ParentSubModule.MainModule:GetSubModule(sub_module_name)
    if nil ~= sub_module and sub_module ~= self.ParentSubModule then
      owner_list[#owner_list + 1] = sub_module
    end
  end
  for _, owner in ipairs(owner_list) do
    for _, widget_config in ipairs(owner.SubModuleConfig.WidgetPanelList or {}) do
      if widget_config.WidgetName == widget_name then
        local view_model = nil ~= owner.GetViewModel and owner:GetViewModel() or nil
        local controller = nil ~= view_model and view_model:GetWidgetLuaObject(widget_name) or nil
        candidate_list[#candidate_list + 1] = {Controller = controller, Owner = owner}
      end
    end
  end
  if 1 ~= #candidate_list or nil == candidate_list[1].Controller then
    self:ReportConfigurationError(string.format("Settlement widget must resolve exactly once: %s, candidates=%d", tostring(widget_name), #candidate_list), false)
    return nil, nil
  end
  return candidate_list[1].Controller, candidate_list[1].Owner
end

function s_CSM_IntelCenter_SettlementFlow:ResolveStepWidget(step)
  local widget_name = step:GetRootWidgetName()
  if self._current_root_controller ~= nil and self._current_root_controller.WidgetName == widget_name and nil ~= self._current_root_owner then
    step:SetController(self._current_root_controller)
    if nil ~= self._current_root_controller.SetSettlementStep then
      self._current_root_controller:SetSettlementStep(step)
    end
    return self._current_root_controller, self._current_root_owner
  end
  local controller, owner = self:FindWidgetController(widget_name)
  if nil == controller or nil == owner then
    return nil, nil
  end
  self._current_root_controller = controller
  self._current_root_owner = owner
  step:SetController(controller)
  if nil ~= controller.SetSettlementStep then
    controller:SetSettlementStep(step)
  end
  return controller, owner
end

function s_CSM_IntelCenter_SettlementFlow:OpenResolvedStepWidget(step)
  if self._current_root_owner == nil then
    return false
  end
  self._current_root_owner:OpenWidget(step:GetRootWidgetName())
  return true
end

function s_CSM_IntelCenter_SettlementFlow:CloseResolvedStepWidget(step)
  if self._current_root_owner == nil then
    return false
  end
  self._current_root_owner:CloseWidget(step:GetRootWidgetName())
  return true
end

function s_CSM_IntelCenter_SettlementFlow:OpenStepWidget(step)
  local controller = self:ResolveStepWidget(step)
  if nil == controller then
    return false
  end
  self:_RegisterRootAnimationDelegate(controller, true, step)
  if not self:OpenResolvedStepWidget(step) then
    self:_UnregisterRootAnimationDelegate()
    return false
  end
  self:_CommitRootAnimationDelegate()
  return true
end

function s_CSM_IntelCenter_SettlementFlow:CloseStepWidget(step, next_step)
  local controller = step:GetController()
  if nil == controller then
    step:OnStepDeActiveFinish_Base()
    return false
  end
  self:_RegisterRootAnimationDelegate(controller, false, step)
  if not self:CloseResolvedStepWidget(step) then
    self:_UnregisterRootAnimationDelegate()
    step:OnStepDeActiveFinish_Base()
    return false
  end
  return true
end

function s_CSM_IntelCenter_SettlementFlow:CommitStepWidgetDeActive(step)
  self:_CommitRootAnimationDelegate()
end

function s_CSM_IntelCenter_SettlementFlow:_RegisterRootAnimationDelegate(controller, is_active, step)
  self:_UnregisterRootAnimationDelegate()
  self._root_animation_controller = controller
  self._root_animation_kind = is_active and "In" or "Out"
  self._root_animation_step = step
  self._root_animation_committed = false
  self._root_animation_completed = false
  if is_active then
    self._root_animation_handle = controller:RegisterCommonInAnimationEndDelegate(self, self._OnRootCommonInFinished, step)
  else
    self._root_animation_handle = controller:RegisterCommonOutAnimationEndDelegate(self, self._OnRootCommonOutFinished, step)
  end
end

function s_CSM_IntelCenter_SettlementFlow:_OnRootCommonInFinished(controller, step)
  self._root_animation_completed = true
  self:_TryFinishRootAnimationDelegate()
end

function s_CSM_IntelCenter_SettlementFlow:_OnRootCommonOutFinished(controller, step)
  self._root_animation_completed = true
  self:_TryFinishRootAnimationDelegate()
end

function s_CSM_IntelCenter_SettlementFlow:_CommitRootAnimationDelegate()
  self._root_animation_committed = true
  self:_TryFinishRootAnimationDelegate()
end

function s_CSM_IntelCenter_SettlementFlow:_TryFinishRootAnimationDelegate()
  if not self._root_animation_committed or not self._root_animation_completed then
    return
  end
  local animation_kind = self._root_animation_kind
  local step = self._root_animation_step
  self:_UnregisterRootAnimationDelegate()
  if "In" == animation_kind then
    step:OnStepActiveFinish_Base()
  elseif "Out" == animation_kind then
    step:OnStepDeActiveFinish_Base()
  end
end

function s_CSM_IntelCenter_SettlementFlow:_UnregisterRootAnimationDelegate()
  if self._root_animation_controller ~= nil and nil ~= self._root_animation_handle then
    if self._root_animation_kind == "In" then
      self._root_animation_controller:UnRegisterCommonInAnimationEndDelegate(self._root_animation_handle)
    elseif self._root_animation_kind == "Out" then
      self._root_animation_controller:UnRegisterCommonOutAnimationEndDelegate(self._root_animation_handle)
    end
  end
  self._root_animation_controller = nil
  self._root_animation_handle = nil
  self._root_animation_kind = nil
  self._root_animation_step = nil
  self._root_animation_committed = false
  self._root_animation_completed = false
end

function s_CSM_IntelCenter_SettlementFlow:_UpdateRetainedControllers(step)
  local controller = self._current_root_controller
  if nil == controller then
    return
  end
  step:SetController(controller)
  if nil ~= controller.SetSettlementStep then
    controller:SetSettlementStep(step)
  end
end

function s_CSM_IntelCenter_SettlementFlow:GetCurrentProxy()
  return self._proxy
end

function s_CSM_IntelCenter_SettlementFlow:GetCurrentProxyName()
  return self._proxy_name
end

function s_CSM_IntelCenter_SettlementFlow:GetCurrentStep()
  return self._current_step
end

function s_CSM_IntelCenter_SettlementFlow:GetCurrentStepController()
  return self._current_root_controller
end

function s_CSM_IntelCenter_SettlementFlow:RegisterStepActiveDelegate(lua_object, callback, ...)
  return self.Delegate_StepActive:Register(lua_object, callback, ...)
end

function s_CSM_IntelCenter_SettlementFlow:UnRegisterStepActiveDelegate(bind_id)
  self.Delegate_StepActive:UnRegister(bind_id)
end

function s_CSM_IntelCenter_SettlementFlow:RegisterStepActiveFinishDelegate(lua_object, callback, ...)
  return self.Delegate_StepActiveFinish:Register(lua_object, callback, ...)
end

function s_CSM_IntelCenter_SettlementFlow:UnRegisterStepActiveFinishDelegate(bind_id)
  self.Delegate_StepActiveFinish:UnRegister(bind_id)
end

function s_CSM_IntelCenter_SettlementFlow:RegisterStepDeActiveDelegate(lua_object, callback, ...)
  return self.Delegate_StepDeActive:Register(lua_object, callback, ...)
end

function s_CSM_IntelCenter_SettlementFlow:UnRegisterStepDeActiveDelegate(bind_id)
  self.Delegate_StepDeActive:UnRegister(bind_id)
end

function s_CSM_IntelCenter_SettlementFlow:RegisterStepDeActiveFinishDelegate(lua_object, callback, ...)
  return self.Delegate_StepDeActiveFinish:Register(lua_object, callback, ...)
end

function s_CSM_IntelCenter_SettlementFlow:UnRegisterStepDeActiveFinishDelegate(bind_id)
  self.Delegate_StepDeActiveFinish:UnRegister(bind_id)
end

function s_CSM_IntelCenter_SettlementFlow:_AcquireInputLock()
  if not self._owns_input_lock then
    _SP.UIManager:DisableInput(self.ParentSubModule.SubModuleConfig.SettlementFlowInputSource)
    self._owns_input_lock = true
    self:_StartInputLockWatchdog()
  end
end

function s_CSM_IntelCenter_SettlementFlow:_ReleaseInputLock()
  self:_StopInputLockWatchdog()
  if self._owns_input_lock then
    _SP.UIManager:EnableInput(self.ParentSubModule.SubModuleConfig.SettlementFlowInputSource)
    self._owns_input_lock = false
  end
end

function s_CSM_IntelCenter_SettlementFlow:_StartInputLockWatchdog()
  self:_StopInputLockWatchdog()
  if _SP.LuaCoreTicker == nil or type(_SP.LuaCoreTicker.RegisterLuaCoreTick_FastTick) ~= "function" then
    _SP.Logger.LogWarn("[IntelSettlementFlow] LuaCoreTicker is unavailable, input lock watchdog will not run")
    return
  end
  self._input_lock_watchdog_handle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self._OnInputLockWatchdogTick)
  if nil == self._input_lock_watchdog_handle then
    _SP.Logger.LogWarn("[IntelSettlementFlow] Failed to register input lock watchdog tick")
  end
end

function s_CSM_IntelCenter_SettlementFlow:_StopInputLockWatchdog()
  if self._input_lock_watchdog_handle ~= nil then
    if nil ~= _SP.LuaCoreTicker and type(_SP.LuaCoreTicker.UnRegisterLuaCoreTick_FastTick) == "function" then
      _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self._input_lock_watchdog_handle)
    end
    self._input_lock_watchdog_handle = nil
  end
  self._input_lock_watchdog_elapsed = 0
end

function s_CSM_IntelCenter_SettlementFlow:_OnInputLockWatchdogTick(delta_time)
  if not self._owns_input_lock then
    self:_StopInputLockWatchdog()
    return
  end
  self._input_lock_watchdog_elapsed = self._input_lock_watchdog_elapsed + (tonumber(delta_time) or 0)
  if self._input_lock_watchdog_elapsed < INPUT_LOCK_WATCHDOG_TIMEOUT then
    return
  end
  local step_name = "nil"
  local current_step = self._current_step
  if nil ~= current_step and type(current_step.GetRootWidgetName) == "function" then
    step_name = tostring(current_step:GetRootWidgetName())
  end
  _SP.Logger.LogWarn("[IntelSettlementFlow] Input lock watchdog timed out(%ss), force release. StepIndex=%s RootWidget=%s Transitioning=%s Exiting=%s", tostring(INPUT_LOCK_WATCHDOG_TIMEOUT), tostring(self._current_step_index), step_name, tostring(self._is_transitioning), tostring(self._is_exiting))
  self:_ReleaseInputLock()
  self._is_transitioning = false
end

function s_CSM_IntelCenter_SettlementFlow:_FinalizeProxy()
  if self._proxy == nil or self._is_finalized then
    return
  end
  self._is_finalized = true
  self._proxy:OnSettlementFinished()
end

function s_CSM_IntelCenter_SettlementFlow:_FinishFlowDeActive()
  self:_FinalizeProxy()
  self:_UnregisterSubModuleLoadDelegate()
  self:_ReleaseLoadWaitingHandle()
  self:_UnregisterRootAnimationDelegate()
  self:_ReleaseInputLock()
  self:_ReleaseDeclaredSubModules()
  self._is_transitioning = false
  self._is_flow_active = false
  self:_NotifySystemFunctionDeActiveFinish()
end

function s_CSM_IntelCenter_SettlementFlow:_NotifySystemFunctionActiveFinish()
  if self._has_notified_active_finish or not self._is_flow_active then
    return
  end
  self._has_notified_active_finish = true
  local system_function_type = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.IntelSettlementUI
  local handle = _SP.SystemFunctionController:RequestSystemFunctionHandle(system_function_type)
  if nil ~= handle then
    handle:OnSystemFunctionActiveFinish()
  else
    _SP.Logger.LogWarn("[IntelSettlementFlow] IntelSettlementUI SystemFunction handle not found when notifying ActiveFinish")
  end
end

function s_CSM_IntelCenter_SettlementFlow:_NotifySystemFunctionDeActiveFinish()
  if self._has_notified_deactive_finish then
    return
  end
  self._has_notified_deactive_finish = true
  local system_function_type = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.IntelSettlementUI
  local handle = _SP.SystemFunctionController:RequestSystemFunctionHandle(system_function_type)
  if nil ~= handle then
    handle:OnSystemFunctionDeActiveFinish()
  else
    _SP.Logger.LogWarn("[IntelSettlementFlow] IntelSettlementUI SystemFunction handle not found when notifying DeActiveFinish")
  end
end

function s_CSM_IntelCenter_SettlementFlow:_ResetRuntimeState()
  self:_UnregisterSubModuleLoadDelegate()
  self:_ReleaseLoadWaitingHandle()
  self:_UnregisterRootAnimationDelegate()
  self:_ReleaseInputLock()
  self._declared_sub_module_names = {}
  self._current_step_index = 0
  self._current_step = nil
  self._current_root_controller = nil
  self._current_root_owner = nil
  self._pending_step = nil
  self._pending_step_index = nil
  self._proxy = nil
  self._proxy_name = nil
  self._switcher_handle = nil
  self._is_transitioning = false
  self._is_flow_active = false
  self._is_exiting = false
  self._is_finalized = false
  self._is_stopped_by_error = false
  self._has_notified_active_finish = false
  self._has_notified_deactive_finish = false
end

function s_CSM_IntelCenter_SettlementFlow:ReportConfigurationError(message, exit_flow)
  _SP.Logger.LogError("[IntelSettlementFlow] %s", message)
  _SP.UIManager:ShowErrorPanel(message, debug.traceback())
  self._is_stopped_by_error = true
  self:_NotifySystemFunctionActiveFinish()
  if exit_flow then
    self:_ReleaseInputLock()
    self:ExitSettlementFlow()
  else
    self._is_transitioning = false
    self:_ReleaseInputLock()
  end
end

return s_CSM_IntelCenter_SettlementFlow
