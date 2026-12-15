local s_CSM_CT_Switcher = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_CT_Switcher:OnConstruct()
  self._data_system = self:GetSubModuleOtherSystem("Data")
  self._sequence_system = self:GetSubModuleOtherSystem("Sequence")
  self._sequence_system:RegisterSwitchReadyDelegate(self, self._OnSequenceSwitchReady)
  self._sequence_system:RegisterExitReadyDelegate(self, self._OnSequenceExitReady)
  self._is_active = false
  self._cooldown_timer = _SP.DeclarationUtil.LuaTimerEvent()
  self._cooldown_timer:Bind(self, self._OnSwitchCooldownEnd)
  self._root_switch_pending_timer = _SP.DeclarationUtil.LuaTimerEvent()
  self._root_switch_pending_timer:Bind(self, self._OnRootSwitchPendingTimeEnd)
  self._deactive_timer = _SP.DeclarationUtil.LuaTimerEvent()
  self._deactive_timer:Bind(self, self._OnSequenceCanPrepareExit)
  self._exit_timeout_timer = _SP.DeclarationUtil.LuaTimerEvent()
  self._exit_timeout_timer:Bind(self, self._OnExitTimeout)
  self._switch_begin_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._switch_end_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._root_switch_pending_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._root_switch_pending_finish_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._cooldown_begin_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._cooldown_end_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function s_CSM_CT_Switcher:OnSystemFunctionConstruct(params, waiting_list)
  local current_character_data = self._data_system:GetCurrentCharacterData()
  local current_training_func = self._data_system:GetCurrentTrainingFunction()
  if nil ~= current_character_data and current_training_func ~= _SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.None and self:_SwitchBegin(current_character_data.inst_id, current_training_func, self._data_system:GetCurrentTrainingParams()) then
    self._init_switch_waiting_handle = waiting_list:RegisterWaitingList("s_CSM_CT_Switcher")
  end
  local CharacterIDTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CharacterClientTable)
  if not CharacterIDTable then
    _SP.Logger.Log("s_CSM_T_TeamUISystem : CharacterIDTable is nil")
  else
    self.CharacterID2AudioEventIDMap = {}
    for _, v in pairs(CharacterIDTable) do
      if v.CharacterShowAudioID and v.CharacterShowAudioID > 0 then
        self.CharacterID2AudioEventIDMap[v.ID] = v.CharacterShowAudioID
        _SP.AudioUtil.LoadAudioEventAssetAsync(v.CharacterShowAudioID)
      end
    end
  end
end

function s_CSM_CT_Switcher:OnCoreTick(delta_time)
  self._cooldown_timer:TickEvent(delta_time)
  self._root_switch_pending_timer:TickEvent(delta_time)
  self._deactive_timer:TickEvent(delta_time)
  self._exit_timeout_timer:TickEvent(delta_time)
  if self._is_active then
    self:_SwitchCheck()
  end
end

function s_CSM_CT_Switcher:OnUnInitialize()
  self:_OnSwitchFinish(false)
  self._unopened_training_tab = nil
  self._cooldown_timer:Reset()
  self._root_switch_pending_timer:Reset()
  self._pending_inst_id = nil
  self._pending_func = nil
  self._pending_params = nil
  self._root_switch_pending_ready = nil
  self._deactive_timer:Reset()
  self._exit_timeout_timer:Reset()
  if nil ~= self._init_switch_waiting_handle then
    self._init_switch_waiting_handle:OnWaitingOver()
    self._init_switch_waiting_handle = nil
  end
end

function s_CSM_CT_Switcher:_GetRootTrainingFunction(training_func)
  if nil == training_func then
    return nil
  end
  local training_tab = self._data_system:GetTrainingTabByFunction(training_func, true)
  local entry_func = nil ~= training_tab and self._data_system:GetTrainingTabEntryFunction(training_tab, true) or nil
  return entry_func or training_func
end

function s_CSM_CT_Switcher:_CompleteSwitchTarget(inst_id, training_func)
  local fallback_inst_id = self._pending_inst_id or self._switching_inst_id or self._data_system:GetCurrentCharacterInstID()
  local fallback_func = self._pending_func or self._switching_func or self._data_system:GetCurrentTrainingFunction()
  return inst_id or fallback_inst_id, training_func or fallback_func
end

function s_CSM_CT_Switcher:_IsRootSwitchTarget(inst_id, training_func)
  local current_inst_id = self._switching_inst_id or self._data_system:GetCurrentCharacterInstID()
  local current_func = self._switching_func or self._data_system:GetCurrentTrainingFunction()
  return inst_id ~= current_inst_id or self:_GetRootTrainingFunction(training_func) ~= self:_GetRootTrainingFunction(current_func)
end

function s_CSM_CT_Switcher:_IsSwitchTargetEqual(left_inst_id, left_func, right_inst_id, right_func)
  return left_inst_id == right_inst_id and left_func == right_func
end

function s_CSM_CT_Switcher:_ClearRootSwitchPending()
  self._root_switch_pending_timer:Reset()
  self._pending_inst_id = nil
  self._pending_func = nil
  self._pending_params = nil
  self._root_switch_pending_ready = nil
end

function s_CSM_CT_Switcher:_SetRootSwitchPending(inst_id, training_func, params)
  self._pending_params = params
  local is_same_target = self:_IsSwitchTargetEqual(self._pending_inst_id, self._pending_func, inst_id, training_func)
  if not is_same_target then
    local is_first_pending = self._pending_inst_id == nil
    self._pending_inst_id = inst_id
    self._pending_func = training_func
    if is_first_pending then
      self:_CallRootSwitchPending(inst_id, training_func, params)
      self._root_switch_pending_delegate:Broadcast(inst_id, training_func, params)
    end
  end
  self._root_switch_pending_ready = false
  local pending_time = tonumber(self._data_system:GetConstConfig("RootSwitchPendingTime", true)) or 0
  self._root_switch_pending_timer:Reset()
  self._root_switch_pending_timer:Start(false, math.max(pending_time, 0))
  return true
end

function s_CSM_CT_Switcher:_OnRootSwitchPendingTimeEnd()
  if self._pending_inst_id == nil then
    return
  end
  self._root_switch_pending_ready = true
  if not self._is_active then
    self:_SwitchCheck()
  end
end

function s_CSM_CT_Switcher:_CancelRootSwitchPending(reason)
  if self._pending_inst_id == nil then
    return false
  end
  local pending_inst_id = self._pending_inst_id
  local pending_func = self._pending_func
  local pending_params = self._pending_params
  self:_CallRootSwitchPendingFinish(true, pending_inst_id, pending_func, pending_params)
  self._root_switch_pending_finish_delegate:Broadcast(true, pending_inst_id, pending_func, pending_params)
  self:_ClearRootSwitchPending()
  return true
end

function s_CSM_CT_Switcher:_SwitchBegin(inst_id, training_func, params)
  if self.ParentSubModule.TabManager:IsSwitchingTab() then
    return false
  end
  local training_tab = self._data_system:GetTrainingTabByFunction(training_func)
  if nil == training_tab then
    return false
  end
  local tab_name = self._data_system:GetTrainingTabName(training_tab)
  local is_current_tab = self.ParentSubModule.TabManager:IsCurrentTab(tab_name) or self.ParentSubModule.TabManager:IsNextTab(tab_name)
  local is_can_switch = self.ParentSubModule.TabManager:IsTabCanSwitch(tab_name)
  if not is_current_tab and not is_can_switch then
    return false
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_CT_Switcher:_SwitchBegin: %s, %s => %s, %s", tostring(inst_id), self._data_system:GetTrainingFunctionName(self._data_system:GetCurrentTrainingFunction()), self._data_system:GetTrainingFunctionName(training_func), type(params) ~= "table" and tostring(params) or _SP.TableToString(params, 1))
  local is_root_switch = self:_IsRootSwitchTarget(inst_id, training_func)
  self._switching_inst_id = inst_id
  self._switching_func = training_func
  self._switching_params = params
  self._switching_tab_was_loaded = self._data_system:IsTrainingTabLoaded(training_tab)
  self._switching_is_root = is_root_switch
  if is_root_switch then
    self._data_system:SetTrainingContentSlotZOrder(training_tab)
  end
  self._switch_begin_delegate:Broadcast(is_root_switch)
  if is_current_tab then
    self._tab_ready = true
  elseif not self.ParentSubModule.TabManager:SwitchTab(tab_name) then
    self:_OnSwitchFinish(false)
    return false
  end
  if not self._sequence_system:PrepareSwitch(inst_id, training_func) then
    self._sequence_ready = true
  end
  if not self._is_active then
    self:_SwitchCheck()
  end
  return true
end

function s_CSM_CT_Switcher:_SwitchCheck()
  if not self:IsSwitching() then
    return
  end
  if self._sequence_ready and self._tab_ready and (self._pending_inst_id == nil or self._root_switch_pending_ready) then
    self:_OnSwitchFinish(true)
  end
end

function s_CSM_CT_Switcher:_IsValidTabModule(module)
  if nil == module then
    _SP.Logger.LogWarn("s_CSM_CT_Switcher:_IsValidTabModule: Tab module is nil !")
    return false
  end
  if type(module.OnTrainingTabOpen_Base) ~= "function" or "function" ~= type(module.OnTrainingTabClose_Base) or "function" ~= type(module.OnCurrentFunctionChanged_Base) or "function" ~= type(module.OnCurrentCharacterChanged_Base) then
    _SP.Logger.LogWarn("s_CSM_CT_Switcher:_IsValidTabModule: %s should inherit from CharacterTrainingModuleBase !", module.SubModuleName)
    return false
  end
  return true
end

function s_CSM_CT_Switcher:_OnSwitchFinish(result, is_init)
  if not self:IsSwitching() then
    return
  end
  if result and self._pending_inst_id ~= nil and not self._root_switch_pending_ready then
    return
  end
  if nil ~= self._init_switch_waiting_handle then
    self._init_switch_waiting_handle:OnWaitingOver()
    self._init_switch_waiting_handle = nil
    if result and not self._is_active then
      return
    end
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_CT_Switcher:_OnSwitchFinish: %s", result and "Success" or "Failed")
  local inst_id_current = self._switching_inst_id
  local character_data_current = nil ~= inst_id_current and self._data_system:GetCharacterData(inst_id_current) or nil
  local training_func_current = self._switching_func
  local training_tab_current = nil ~= training_func_current and self._data_system:GetTrainingTabByFunction(training_func_current, true) or nil
  local module_current = nil ~= training_tab_current and self._data_system:GetTrainingTabModule(training_tab_current) or nil
  local params = self._switching_params
  local pending_inst_id = self._pending_inst_id
  local pending_func = self._pending_func
  local pending_params = self._pending_params
  local has_pending = nil ~= pending_inst_id and nil ~= pending_func
  local pending_matches = has_pending and self:_IsSwitchTargetEqual(inst_id_current, training_func_current, pending_inst_id, pending_func)
  local restart_target = not pending_matches and has_pending
  local switching_tab_was_loaded = self._switching_tab_was_loaded
  if pending_matches then
    params = pending_params
  end
  self._switching_inst_id = nil
  self._switching_func = nil
  self._switching_params = nil
  self._switching_tab_was_loaded = nil
  self._sequence_ready = nil
  self._tab_ready = nil
  if not result then
    self._sequence_system:DiscardSwitch()
    self._switching_is_root = nil
    self._unopened_training_tab = nil
    self:_ClearRootSwitchPending()
    self._switch_end_delegate:Broadcast(false)
    return
  end
  if nil == inst_id_current or nil == character_data_current or nil == training_func_current or nil == training_tab_current or nil == module_current then
    if nil == inst_id_current then
      _SP.Logger.LogWarn("s_CSM_CT_Switcher:_OnSwitchFinish: Character instance id is nil !")
    elseif nil == character_data_current then
      _SP.Logger.LogWarn("s_CSM_CT_Switcher:_OnSwitchFinish: Character data not found by instance id = %s", tostring(inst_id_current))
    end
    if nil == training_func_current then
      _SP.Logger.LogWarn("s_CSM_CT_Switcher:_OnSwitchFinish: Training function is nil !")
    elseif nil == training_tab_current then
      _SP.Logger.LogWarn("s_CSM_CT_Switcher:_OnSwitchFinish: Training tab not found by function = %s !", tostring(training_func_current))
    elseif nil == module_current then
      _SP.Logger.LogWarn("s_CSM_CT_Switcher:_OnSwitchFinish: Tab module not loaded by tab = %s !", tostring(training_tab_current))
    end
    self._sequence_system:DiscardSwitch()
    self:_ClearRootSwitchPending()
    self._switching_is_root = nil
    self._unopened_training_tab = nil
    self._switch_end_delegate:Broadcast(false)
    return
  end
  local character_data_before = self._data_system:GetCurrentCharacterData()
  local training_func_before = self._data_system:GetCurrentTrainingFunction()
  local training_tab_before = self._data_system:GetCurrentTrainingTab()
  local module_before = nil ~= training_tab_before and self._data_system:GetTrainingTabModule(training_tab_before) or nil
  local training_tab_changed = training_tab_before ~= training_tab_current
  local training_func_changed = training_func_before ~= training_func_current
  local character_data_changed = nil ~= character_data_before and character_data_before.inst_id ~= inst_id_current
  self._data_system:SetCurrentCharacterData(inst_id_current)
  character_data_current = self._data_system:GetCurrentCharacterData() or character_data_current
  self._data_system:SetCurrentTrainingFunction(training_func_current)
  self._data_system:SetCurrentTrainingParams(params)
  if is_init then
    self._sequence_system:ApplySwitch()
    if self:_IsValidTabModule(module_current) then
      module_current:OnTrainingTabOpen_Base(character_data_current, training_func_current, training_func_before, params)
    end
    self:_PlayCharacterEntranceAudio(character_data_current.character_id)
    self:_ClearRootSwitchPending()
    self._unopened_training_tab = nil
    self._switch_end_delegate:Broadcast(true)
    self._switching_is_root = nil
    local cooldown_secs = self._data_system:GetSwitchFunctionCooldown()
    if cooldown_secs > 0 then
      self._cooldown = true
      self._cooldown_timer:Start(false, cooldown_secs)
      self._cooldown_begin_delegate:Broadcast()
    end
    return
  end
  if restart_target then
    self._sequence_system:DiscardSwitch()
    if training_tab_changed then
      self._unopened_training_tab = training_tab_current
    end
    if training_tab_changed and not switching_tab_was_loaded then
      self:_CallTrainingTabPending(character_data_current, training_func_current, training_func_before, params)
      local tab_data = self._data_system:GetTrainingTabContent(training_tab_current, true)
      if nil ~= tab_data and nil ~= tab_data.ContentModule and self:_IsValidTabModule(tab_data.ContentModule) then
        tab_data.ContentModule:OnTrainingTabPending_Base(character_data_current, training_func_current, training_func_before, params)
      end
    end
    self:_CallRootSwitchPendingFinish(false, pending_inst_id, pending_func, pending_params)
    self._root_switch_pending_finish_delegate:Broadcast(false, pending_inst_id, pending_func, pending_params)
    if self:_SwitchBegin(pending_inst_id, pending_func, pending_params) then
      return
    end
    self._switching_is_root = nil
    self._unopened_training_tab = nil
    self:_ClearRootSwitchPending()
    self._switch_end_delegate:Broadcast(false)
    return
  end
  local should_open_training_tab = training_tab_changed or self._unopened_training_tab == training_tab_current
  self._unopened_training_tab = nil
  if pending_matches then
    self:_CallRootSwitchPendingFinish(true, pending_inst_id, pending_func, pending_params)
    self._root_switch_pending_finish_delegate:Broadcast(true, pending_inst_id, pending_func, pending_params)
  end
  self._sequence_system:ApplySwitch()
  self:ReportCharacterSwitch(character_data_before, training_func_before)
  if character_data_changed and not training_func_changed and training_func_current == _SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.Identity then
    self:_PlayCharacterEntranceAudio(character_data_current.character_id)
  end
  if should_open_training_tab then
    self:_CallTrainingTabOpen(character_data_current, training_func_current, training_func_before, params)
  else
    self:_CallCharacterOrFunctionChanged(character_data_current, character_data_before, training_func_current, training_func_before, params)
  end
  local tab_data_list = self.ParentSubModule.TabManager:GetTabContentList()
  for _, tab_data in ipairs(tab_data_list) do
    if nil ~= tab_data.ContentModule and tab_data:IsValid() and self:_IsValidTabModule(tab_data.ContentModule) then
      if tab_data.ContentModule == module_current and should_open_training_tab then
        tab_data.ContentModule:OnTrainingTabOpen_Base(character_data_current, training_func_current, training_func_before, params)
      elseif tab_data.ContentModule ~= module_before or not training_tab_changed then
        if training_func_changed then
          tab_data.ContentModule:OnCurrentFunctionChanged_Base(training_func_current, training_func_before, params)
        end
        if character_data_changed then
          tab_data.ContentModule:OnCurrentCharacterChanged_Base(character_data_current, character_data_before, params)
        end
      end
    end
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_CT_Switcher:_OnSwitchFinish: Notify: inst %s => %s, func %s => %s, tab %s => %s, open_tab = %s", tostring(nil ~= character_data_before and character_data_before.inst_id or nil), tostring(inst_id_current), tostring(training_func_before), tostring(training_func_current), tostring(training_tab_before), tostring(training_tab_current), tostring(should_open_training_tab))
  self:_ClearRootSwitchPending()
  self._switching_is_root = nil
  self._switch_end_delegate:Broadcast(true)
  local cooldown_secs = self._data_system:GetSwitchFunctionCooldown()
  if cooldown_secs > 0 then
    self._cooldown = true
    self._cooldown_timer:Start(false, cooldown_secs)
    self._cooldown_begin_delegate:Broadcast()
  end
  if nil ~= self.ParentSubModule.RedDotUI and self.ParentSubModule.RedDotUI:IsRedDotActive(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Character_Head_New, inst_id_current) then
    self.ParentSubModule.RedDotUI:MarkDynamicRedDotRead(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Character_Head_New, {inst_id_current})
  end
end

function s_CSM_CT_Switcher:_CallTrainingTabOpen(character_data_current, training_func_current, training_func_before, params)
  local system_cfg_list = self.ParentSubModule.SystemListConfig.value
  if nil ~= system_cfg_list then
    for _, system_cfg in ipairs(system_cfg_list) do
      local system = self:GetSubModuleOtherSystem(system_cfg.SystemName)
      if nil ~= system and type(system.OnTrainingTabOpen) == "function" then
        system:OnTrainingTabOpen(character_data_current, training_func_current, training_func_before, params)
      end
    end
  end
  local controller_cfg_list = self.ParentSubModule.SubModuleConfig.WidgetPanelList
  if nil ~= controller_cfg_list then
    local main_frame_widget_name = self.ParentSubModule:GetMainFrameWidgetName()
    local func_cfg_current = self.ParentSubModule:GetTrainingFuncConfig(training_func_current, true)
    for _, controller_cfg in ipairs(controller_cfg_list) do
      local controller = self.ParentSubModule.ViewModel:GetWidgetLuaObject(controller_cfg.WidgetName)
      if nil ~= controller then
        local can_open = nil ~= func_cfg_current and nil ~= _SP.FindValueKeyInTbl(func_cfg_current.OpenWidgets, controller_cfg.WidgetName)
        if (can_open or controller.bIsShow) and type(controller.OnTrainingTabOpen) == "function" then
          controller:OnTrainingTabOpen(character_data_current, training_func_current, training_func_before, params)
        end
        if can_open then
          self.ParentSubModule:OpenWidget(controller_cfg.WidgetName)
        elseif controller.bIsShow and controller_cfg.WidgetName ~= main_frame_widget_name and (nil == func_cfg_current or nil == _SP.FindValueKeyInTbl(func_cfg_current.KeepWidgets, controller_cfg.WidgetName)) then
          self.ParentSubModule:CloseWidget(controller_cfg.WidgetName)
        end
      end
    end
  end
end

function s_CSM_CT_Switcher:_CallRootSwitchPending(inst_id, training_func, params)
  local system_cfg_list = self.ParentSubModule.SystemListConfig.value
  if nil ~= system_cfg_list then
    for _, system_cfg in ipairs(system_cfg_list) do
      local system = self:GetSubModuleOtherSystem(system_cfg.SystemName)
      if nil ~= system and type(system.OnRootSwitchPending_Base) == "function" then
        system:OnRootSwitchPending_Base(inst_id, training_func, params)
      end
    end
  end
  local controller_cfg_list = self.ParentSubModule.SubModuleConfig.WidgetPanelList
  if nil ~= controller_cfg_list and nil ~= self.ParentSubModule.ViewModel then
    for _, controller_cfg in ipairs(controller_cfg_list) do
      local controller = self.ParentSubModule.ViewModel:GetWidgetLuaObject(controller_cfg.WidgetName)
      if nil ~= controller and type(controller.OnRootSwitchPending_Base) == "function" then
        controller:OnRootSwitchPending_Base(inst_id, training_func, params)
      end
    end
  end
  local tab_data_list = self.ParentSubModule.TabManager:GetTabContentList()
  for _, tab_data in ipairs(tab_data_list) do
    if nil ~= tab_data.ContentModule and self:_IsValidTabModule(tab_data.ContentModule) then
      tab_data.ContentModule:OnRootSwitchPending_Base(inst_id, training_func, params)
    end
  end
end

function s_CSM_CT_Switcher:_CallRootSwitchPendingFinish(is_match, inst_id, training_func, params)
  local system_cfg_list = self.ParentSubModule.SystemListConfig.value
  if nil ~= system_cfg_list then
    for _, system_cfg in ipairs(system_cfg_list) do
      local system = self:GetSubModuleOtherSystem(system_cfg.SystemName)
      if nil ~= system and type(system.OnRootSwitchPendingFinish_Base) == "function" then
        system:OnRootSwitchPendingFinish_Base(is_match, inst_id, training_func, params)
      end
    end
  end
  local controller_cfg_list = self.ParentSubModule.SubModuleConfig.WidgetPanelList
  if nil ~= controller_cfg_list and nil ~= self.ParentSubModule.ViewModel then
    for _, controller_cfg in ipairs(controller_cfg_list) do
      local controller = self.ParentSubModule.ViewModel:GetWidgetLuaObject(controller_cfg.WidgetName)
      if nil ~= controller and type(controller.OnRootSwitchPendingFinish_Base) == "function" then
        controller:OnRootSwitchPendingFinish_Base(is_match, inst_id, training_func, params)
      end
    end
  end
  local tab_data_list = self.ParentSubModule.TabManager:GetTabContentList()
  for _, tab_data in ipairs(tab_data_list) do
    if nil ~= tab_data.ContentModule and self:_IsValidTabModule(tab_data.ContentModule) then
      tab_data.ContentModule:OnRootSwitchPendingFinish_Base(is_match, inst_id, training_func, params)
    end
  end
end

function s_CSM_CT_Switcher:_CallTrainingTabPending(character_data_current, training_func_current, training_func_before, params)
  local system_cfg_list = self.ParentSubModule.SystemListConfig.value
  if nil ~= system_cfg_list then
    for _, system_cfg in ipairs(system_cfg_list) do
      local system = self:GetSubModuleOtherSystem(system_cfg.SystemName)
      if nil ~= system and type(system.OnTrainingTabPending_Base) == "function" then
        system:OnTrainingTabPending_Base(character_data_current, training_func_current, training_func_before, params)
      end
    end
  end
  local controller_cfg_list = self.ParentSubModule.SubModuleConfig.WidgetPanelList
  if nil ~= controller_cfg_list and nil ~= self.ParentSubModule.ViewModel then
    for _, controller_cfg in ipairs(controller_cfg_list) do
      local controller = self.ParentSubModule.ViewModel:GetWidgetLuaObject(controller_cfg.WidgetName)
      if nil ~= controller and type(controller.OnTrainingTabPending_Base) == "function" then
        controller:OnTrainingTabPending_Base(character_data_current, training_func_current, training_func_before, params)
      end
    end
  end
end

function s_CSM_CT_Switcher:_CallCharacterOrFunctionChanged(character_data_current, character_data_before, training_func_current, training_func_before, params)
  local character_data_changed = character_data_current ~= character_data_before
  local training_func_changed = training_func_current ~= training_func_before
  local system_cfg_list = self.ParentSubModule.SystemListConfig.value
  if nil ~= system_cfg_list then
    for _, system_cfg in ipairs(system_cfg_list) do
      local system = self:GetSubModuleOtherSystem(system_cfg.SystemName)
      if nil ~= system then
        if training_func_changed and type(system.OnCurrentFunctionChanged) == "function" then
          system:OnCurrentFunctionChanged(training_func_current, training_func_before, params)
        end
        if character_data_changed and "function" == type(system.OnCurrentCharacterChanged) then
          system:OnCurrentCharacterChanged(character_data_current, character_data_before, params)
        end
      end
    end
  end
  local controller_cfg_list = self.ParentSubModule.SubModuleConfig.WidgetPanelList
  if nil ~= controller_cfg_list then
    local main_frame_widget_name = self.ParentSubModule:GetMainFrameWidgetName()
    local func_cfg_current = self.ParentSubModule:GetTrainingFuncConfig(training_func_current)
    for _, controller_cfg in ipairs(controller_cfg_list) do
      local controller = self.ParentSubModule.ViewModel:GetWidgetLuaObject(controller_cfg.WidgetName)
      if nil ~= controller then
        if training_func_changed then
          local can_open = nil ~= func_cfg_current and nil ~= _SP.FindValueKeyInTbl(func_cfg_current.OpenWidgets, controller_cfg.WidgetName)
          if (can_open or controller.bIsShow) and type(controller.OnCurrentFunctionChanged) == "function" then
            controller:OnCurrentFunctionChanged(training_func_current, training_func_before, params)
          end
          if can_open then
            self.ParentSubModule:OpenWidget(controller_cfg.WidgetName)
          elseif controller.bIsShow and controller_cfg.WidgetName ~= main_frame_widget_name and (nil == func_cfg_current or nil == _SP.FindValueKeyInTbl(func_cfg_current.KeepWidgets, controller_cfg.WidgetName)) then
            self.ParentSubModule:CloseWidget(controller_cfg.WidgetName)
          end
        end
        if character_data_changed and controller.bIsShow and "function" == type(controller.OnCurrentCharacterChanged) then
          controller:OnCurrentCharacterChanged(character_data_current, character_data_before, params)
        end
      end
    end
  end
end

function s_CSM_CT_Switcher:_CallTrainingTabClose(character_data_current, training_func_current, training_func_before, params)
  local system_cfg_list = self.ParentSubModule.SystemListConfig.value
  if nil ~= system_cfg_list then
    for _, system_cfg in ipairs(system_cfg_list) do
      local system = self:GetSubModuleOtherSystem(system_cfg.SystemName)
      if nil ~= system and type(system.OnTrainingTabClose) == "function" then
        system:OnTrainingTabClose(character_data_current, training_func_current, training_func_before, params)
      end
    end
  end
  local controller_cfg_list = self.ParentSubModule.SubModuleConfig.WidgetPanelList
  if nil ~= controller_cfg_list and nil ~= self.ParentSubModule.ViewModel then
    local main_frame_widget_name = self.ParentSubModule:GetMainFrameWidgetName()
    local func_cfg_current = self.ParentSubModule:GetTrainingFuncConfig(training_func_current, true)
    for _, controller_cfg in ipairs(controller_cfg_list) do
      local controller = self.ParentSubModule.ViewModel:GetWidgetLuaObject(controller_cfg.WidgetName)
      if nil ~= controller and controller.bIsShow then
        if type(controller.OnTrainingTabClose) == "function" then
          controller:OnTrainingTabClose(character_data_current, training_func_current, training_func_before, params)
        end
        if controller_cfg.WidgetName ~= main_frame_widget_name and (nil == func_cfg_current or nil == _SP.FindValueKeyInTbl(func_cfg_current.KeepWidgets, controller_cfg.WidgetName)) then
          self.ParentSubModule:CloseWidget(controller_cfg.WidgetName)
        end
      end
    end
  end
end

function s_CSM_CT_Switcher:_OnSequenceSwitchReady(inst_id, training_func)
  if not self:IsSwitching() then
    return
  end
  if self._switching_inst_id == inst_id and self._switching_func == training_func then
    self._sequence_ready = true
    if not self._is_active then
      self:_SwitchCheck()
    end
  end
end

function s_CSM_CT_Switcher:_OnSequenceExitReady()
  _SP.Logger.LogWithGFrameNumber("s_CSM_CT_Switcher:_OnSequenceExitReady")
  self._sequence_exit_ready = true
  self:_ExitCheck()
  if self._sequence_exit_ready ~= nil then
    self._exit_timeout_timer:Start(false, 1.5)
  end
end

function s_CSM_CT_Switcher:_OnExitTimeout()
  _SP.Logger.LogWarn("s_CSM_CT_Switcher:_OnExitTimeout: Exit timeout! main_frame_exit_ready=%s, tab_exit_ready=%s, force exit", tostring(self._main_frame_exit_ready), tostring(self._tab_exit_ready))
  if self.ParentSubModule.HandleProxy ~= nil then
    self.ParentSubModule.HandleProxy:OnSystemFunctionDeActiveFinish()
  else
    _SP.Logger.LogError("s_CSM_CT_Switcher:_OnExitTimeout: HandleProxy not found, cannot force exit")
  end
end

function s_CSM_CT_Switcher:_OnSwitchCooldownEnd()
  self._cooldown = nil
  self._cooldown_end_delegate:Broadcast()
end

function s_CSM_CT_Switcher:_OnSequenceCanPrepareExit()
  self._sequence_system:PrepareExit()
end

function s_CSM_CT_Switcher:_PlayCharacterEntranceAudio(character_id)
  if self._character_entrance_audio_playing_id ~= nil then
    _SP.AudioUtil.StopPlayAudio(self._character_entrance_audio_playing_id)
    self._character_entrance_audio_playing_id = nil
  end
  local training_mode = self._data_system:GetCurrentTrainingMode()
  if training_mode == _SP.DataManager.DataEnumTypeConfig.CharacterTrainingMode.Motive or training_mode == _SP.DataManager.DataEnumTypeConfig.CharacterTrainingMode.Equipment then
    return
  end
  local character_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterClientTable, character_id)
  if nil == character_cfg then
    return
  end
  if nil == character_cfg.CharacterShowAudioID or 0 == character_cfg.CharacterShowAudioID then
    return
  end
  self._character_entrance_audio_playing_id = _SP.AudioUtil.PlayAudioAt2DSync(character_cfg.CharacterShowAudioID)
end

function s_CSM_CT_Switcher:_ExitCheck()
  if self._is_active then
    return
  end
  if self._main_frame_exit_ready and self._tab_exit_ready and self._sequence_exit_ready then
    self._main_frame_exit_ready = nil
    self._tab_exit_ready = nil
    self._sequence_exit_ready = nil
    self._exit_timeout_timer:Reset()
    if nil ~= self.ParentSubModule.HandleProxy then
      _SP.Logger.LogWithGFrameNumber("s_CSM_CT_Switcher:_ExitCheck: Really exit character training")
      self.ParentSubModule.HandleProxy:OnSystemFunctionDeActiveFinish()
    else
      _SP.Logger.LogError("s_CSM_CT_Switcher:_ExitCheck: HandleProxy not found !")
    end
  end
end

function s_CSM_CT_Switcher:_CanRequestSwitch(inst_id, training_func, log)
  if not self._is_active then
    return false
  end
  if self._cooldown then
    return false
  end
  local character_data = nil ~= inst_id and self._data_system:GetCharacterData(inst_id) or nil
  if nil == character_data then
    if log then
      _SP.Logger.LogWarn("s_CSM_CT_Switcher:_CanRequestSwitch: Character data not found by instance id = %s", tostring(inst_id))
    end
    return false
  end
  if nil == training_func or training_func == _SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.None then
    return false
  end
  if not self._data_system:IsValidTrainingFunction(training_func) then
    if log then
      _SP.Logger.LogWarn("s_CSM_CT_Switcher:_CanRequestSwitch: Training function %s is invalid", self._data_system:GetTrainingFunctionName(training_func))
    end
    return false
  end
  local training_tab = self._data_system:GetTrainingTabByFunction(training_func, true)
  if nil == training_tab then
    if log then
      _SP.Logger.LogWarn("s_CSM_CT_Switcher:_CanRequestSwitch: Training function %s's owner tab not found", self._data_system:GetTrainingFunctionName(training_func))
    end
    return false
  end
  local tab_name = self._data_system:GetTrainingTabName(training_tab)
  local is_switching_to_open_tab = not self:IsSwitching() or self.ParentSubModule.TabManager:IsCurrentTab(tab_name) or self.ParentSubModule.TabManager:IsNextTab(tab_name)
  if training_tab ~= self._data_system:GetCurrentTrainingTab() and not is_switching_to_open_tab and not self._data_system:IsTrainingTabCanSwitch(training_tab, log) then
    return false
  end
  if self:IsSwitching() then
    if not self:_IsRootSwitchTarget(inst_id, training_func) then
      if log then
        _SP.Logger.LogWarn("s_CSM_CT_Switcher:_CanRequestSwitch: Ordinary switch is blocked during another switch")
      end
      return false
    end
  elseif self._data_system:GetCurrentCharacterInstID() == inst_id and self._data_system:GetCurrentTrainingFunction() == training_func then
    if log then
      _SP.Logger.LogWarn("s_CSM_CT_Switcher:_CanRequestSwitch: Target is already current")
    end
    return false
  end
  return true
end

function s_CSM_CT_Switcher:_RequestSwitch(inst_id, training_func, params)
  local target_inst_id, target_func = self:_CompleteSwitchTarget(inst_id, training_func)
  if nil ~= training_func and self:IsSwitching() and nil ~= self._pending_inst_id and target_inst_id == self._switching_inst_id and self:_GetRootTrainingFunction(target_func) == self:_GetRootTrainingFunction(self._switching_func) then
    self:_CancelRootSwitchPending("target_is_switching")
    return true
  end
  if not self:_CanRequestSwitch(target_inst_id, target_func, true) then
    return false
  end
  local target_params = params
  if nil == training_func and nil == params then
    if nil ~= self._pending_inst_id then
      target_params = self._pending_params
    elseif self:IsSwitching() then
      target_params = self._switching_params
    else
      target_params = self._data_system:GetCurrentTrainingParams()
    end
  end
  if self:IsSwitching() then
    return self:_SetRootSwitchPending(target_inst_id, target_func, target_params)
  end
  return self:_SwitchBegin(target_inst_id, target_func, target_params)
end

function s_CSM_CT_Switcher:IsSwitching()
  return self._switching_inst_id ~= nil or nil ~= self._switching_func
end

function s_CSM_CT_Switcher:IsRootSwitching()
  return self._switching_is_root or self._pending_inst_id ~= nil
end

function s_CSM_CT_Switcher:GetTargetTrainingTab()
  local target_func = self._pending_func or self._switching_func
  if nil ~= target_func then
    return self._data_system:GetTrainingTabByFunction(target_func, true)
  end
  return self._data_system:GetCurrentTrainingTab()
end

function s_CSM_CT_Switcher:GetTargetTrainingFunction()
  return self._pending_func or self._switching_func or self._data_system:GetCurrentTrainingFunction()
end

function s_CSM_CT_Switcher:GetTargetCharacterInstID()
  return self._pending_inst_id or self._switching_inst_id or self._data_system:GetCurrentCharacterInstID()
end

function s_CSM_CT_Switcher:IsDuringSwitchCooldown()
  return not not self._cooldown
end

function s_CSM_CT_Switcher:IsCharacterCanSwitch(inst_id, log)
  local _, target_func = self:_CompleteSwitchTarget(inst_id, nil)
  return self:_CanRequestSwitch(inst_id, target_func, log)
end

function s_CSM_CT_Switcher:SwitchCharacter(inst_id, params)
  _SP.Logger.LogWithGFrameNumber("s_CSM_CT_Switcher:SwitchCharacter: inst_id: %s, params: %s", tostring(inst_id), type(params) ~= "table" and tostring(params) or _SP.TableToString(params, 1))
  return self:_RequestSwitch(inst_id, nil, params)
end

function s_CSM_CT_Switcher:IsFunctionCanSwitch(training_func, log)
  local target_inst_id, _ = self:_CompleteSwitchTarget(nil, training_func)
  return self:_CanRequestSwitch(target_inst_id, training_func, log)
end

function s_CSM_CT_Switcher:SwitchFunction(training_func, params)
  local inst_id = self:_CompleteSwitchTarget(nil, training_func)
  if nil == inst_id then
    _SP.Logger.LogWarn("s_CSM_CT_Switcher:SwitchFunction: Current character not found !")
    return false
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_CT_Switcher:SwitchFunction: training_func: %s, params: %s", self._data_system:GetTrainingFunctionName(training_func), type(params) ~= "table" and tostring(params) or _SP.TableToString(params, 1))
  return self:_RequestSwitch(nil, training_func, params)
end

function s_CSM_CT_Switcher:SwitchCharacterAndFunction(inst_id, training_func, params)
  _SP.Logger.LogWithGFrameNumber("s_CSM_CT_Switcher:SwitchCharacterAndFunction: inst_id: %s, training_func: %s, params: %s", tostring(inst_id), self._data_system:GetTrainingFunctionName(training_func), type(params) ~= "table" and tostring(params) or _SP.TableToString(params, 1))
  return self:_RequestSwitch(inst_id, training_func, params)
end

function s_CSM_CT_Switcher:SwitchTab(training_tab, params)
  _SP.Logger.LogWithGFrameNumber("s_CSM_CT_Switcher:SwitchTab: training_tab: %s, params: %s", self._data_system:GetTrainingTabName(training_tab), type(params) ~= "table" and tostring(params) or _SP.TableToString(params, 1))
  local training_func = self._data_system:GetTrainingTabEntryFunction(training_tab)
  return nil ~= training_func and self:SwitchFunction(training_func, params)
end

function s_CSM_CT_Switcher:RegisterSwitchBeginDelegate(lua_object, callback, ...)
  return self._switch_begin_delegate:Register(lua_object, callback, ...)
end

function s_CSM_CT_Switcher:UnRegisterSwitchBeginDelegate(bind_id)
  self._switch_begin_delegate:UnRegister(bind_id)
end

function s_CSM_CT_Switcher:RegisterSwitchEndDelegate(lua_object, callback, ...)
  return self._switch_end_delegate:Register(lua_object, callback, ...)
end

function s_CSM_CT_Switcher:UnRegisterSwitchEndDelegate(bind_id)
  self._switch_end_delegate:UnRegister(bind_id)
end

function s_CSM_CT_Switcher:RegisterRootSwitchPendingDelegate(lua_object, callback, ...)
  return self._root_switch_pending_delegate:Register(lua_object, callback, ...)
end

function s_CSM_CT_Switcher:UnRegisterRootSwitchPendingDelegate(bind_id)
  self._root_switch_pending_delegate:UnRegister(bind_id)
end

function s_CSM_CT_Switcher:RegisterRootSwitchPendingFinishDelegate(lua_object, callback, ...)
  return self._root_switch_pending_finish_delegate:Register(lua_object, callback, ...)
end

function s_CSM_CT_Switcher:UnRegisterRootSwitchPendingFinishDelegate(bind_id)
  self._root_switch_pending_finish_delegate:UnRegister(bind_id)
end

function s_CSM_CT_Switcher:RegisterCooldownBeginDelegate(lua_object, callback, ...)
  return self._cooldown_begin_delegate:Register(lua_object, callback, ...)
end

function s_CSM_CT_Switcher:UnRegisterCooldownBeginDelegate(bind_id)
  self._cooldown_begin_delegate:UnRegister(bind_id)
end

function s_CSM_CT_Switcher:RegisterCooldownEndDelegate(lua_object, callback, ...)
  return self._cooldown_end_delegate:Register(lua_object, callback, ...)
end

function s_CSM_CT_Switcher:UnRegisterCooldownEndDelegate(bind_id)
  self._cooldown_end_delegate:UnRegister(bind_id)
end

function s_CSM_CT_Switcher:ActivateSwitcher()
  _SP.Logger.LogWithGFrameNumber("s_CSM_CT_Switcher:ActivateSwitcher")
  self:ReportCharacterSystem(true)
  self._is_active = true
  if self._sequence_ready and self._tab_ready then
    self:_OnSwitchFinish(true, true)
  end
end

function s_CSM_CT_Switcher:DeactivateSwitcher()
  _SP.Logger.LogWithGFrameNumber("s_CSM_CT_Switcher:DeactivateSwitcher")
  self._is_active = false
  if self:IsSwitching() then
    self:_OnSwitchFinish(false)
  end
  if self._character_entrance_audio_playing_id ~= nil then
    _SP.AudioUtil.StopPlayAudio(self._character_entrance_audio_playing_id)
    self._character_entrance_audio_playing_id = nil
  end
  local module_current = self._data_system:GetTrainingTabModule(self._data_system:GetCurrentTrainingTab()) or nil
  if nil ~= module_current and self:_IsValidTabModule(module_current) then
    module_current:OnTrainingTabClose_Base(self._data_system:GetCurrentCharacterData(), _SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.None, self._data_system:GetCurrentTrainingFunction())
  end
  self:ReportCharacterSystem(false)
  self._deactive_timer:Start(false, _SP.ModuleManager.ModuleManagerConfig.BlackBoardFadeInTime * 1.5)
end

function s_CSM_CT_Switcher:OnMainFrameClosed()
  _SP.Logger.LogWithGFrameNumber("s_CSM_CT_Switcher:OnMainFrameClosed")
  self._main_frame_exit_ready = true
  self:_ExitCheck()
end

function s_CSM_CT_Switcher:OnTabInitialized(training_tab)
  if not self:IsSwitching() then
    return
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_CT_Switcher:OnTabInitialized: %s", self._data_system:GetTrainingTabName(training_tab))
  if not self._is_active and nil ~= training_tab and nil ~= self._switching_func and self._data_system:GetTrainingTabByFunction(self._switching_func) == training_tab then
    self._tab_ready = true
    self:_SwitchCheck()
  end
end

function s_CSM_CT_Switcher:OnTabActivated(training_tab)
  _SP.Logger.LogWithGFrameNumber("s_CSM_CT_Switcher:OnTabActivated: %s", self._data_system:GetTrainingTabName(training_tab))
  if not self._is_active or not self:IsSwitching() then
    return
  end
  if nil ~= training_tab and nil ~= self._switching_func and self._data_system:GetTrainingTabByFunction(self._switching_func) == training_tab then
    self._tab_ready = true
    self:_SwitchCheck()
  end
end

function s_CSM_CT_Switcher:OnTabDeActivating(tab_current, tab_next)
  _SP.Logger.LogWithGFrameNumber("s_CSM_CT_Switcher:OnTabDeActivating: %s => %s", tab_current:GetNameForLog(), nil ~= tab_next and tab_next:GetNameForLog() or "None")
  if not self:IsSwitching() or nil == tab_next or nil == self._switching_func then
    return
  end
  local training_tab = self._data_system:GetTrainingTabByFunction(self._switching_func, true)
  if tab_next.CustomData.Tab ~= training_tab or tab_current.CustomData.Tab ~= self._data_system:GetCurrentTrainingTab() then
    return
  end
  local character_data = self._data_system:GetCurrentCharacterData()
  local training_func_before = self._data_system:GetCurrentTrainingFunction()
  self:_CallTrainingTabClose(character_data, self._switching_func, training_func_before, self._switching_params)
  local module_current = tab_current.ContentModule
  if nil ~= module_current and self:_IsValidTabModule(module_current) then
    module_current:OnTrainingTabClose_Base(character_data, self._switching_func, training_func_before, self._switching_params)
  end
end

function s_CSM_CT_Switcher:OnTabUnInitialized(training_tab)
  _SP.Logger.LogWithGFrameNumber("s_CSM_CT_Switcher:OnTabUnInitialized: %s", self._data_system:GetTrainingTabName(training_tab))
  if self._data_system:GetCurrentTrainingTab() == training_tab then
    self._tab_exit_ready = true
    self:_ExitCheck()
  end
end

function s_CSM_CT_Switcher:ReportCharacterSystem(is_enter)
  local character_data = self._data_system:GetCurrentCharacterData()
  if is_enter then
    local event_data = self.ParentSubModule:BorrowReportTable()
    event_data.original = self.ParentSubModule:GetPreviousSystemGroup() or "None"
    self.ParentSubModule:ReportCharacterTraining("Click", "Character_System", "Character_Enter", event_data)
    event_data = self.ParentSubModule:BorrowReportTable()
    event_data.character_id_before = nil ~= character_data and character_data.character_id or 0
    event_data.character_uid_before = nil ~= character_data and character_data.inst_id or 0
    event_data.current_tab = self._data_system:GetCurrentTrainingTab()
    event_data.old_tab = _SP.DataManager.DataEnumTypeConfig.CharacterTrainingTab.None
    event_data.current_func = self._data_system:GetCurrentTrainingFunction()
    event_data.old_func = _SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.None
    self.ParentSubModule:ReportCharacterTraining("User_Event", "Character_System", "Character_Switch", event_data)
  else
    local event_data = self.ParentSubModule:BorrowReportTable()
    event_data.character_id_before = nil ~= character_data and character_data.character_id or 0
    event_data.character_uid_before = nil ~= character_data and character_data.inst_id or 0
    event_data.current_tab = _SP.DataManager.DataEnumTypeConfig.CharacterTrainingTab.None
    event_data.old_tab = self._data_system:GetCurrentTrainingTab()
    event_data.current_func = _SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.None
    event_data.old_func = self._data_system:GetCurrentTrainingFunction()
    self.ParentSubModule:ReportCharacterTraining("User_Event", "Character_System", "Character_Switch", event_data)
    self.ParentSubModule:ReportCharacterTraining("Click", "Character_System", "Character_Leave")
  end
end

function s_CSM_CT_Switcher:ReportCharacterSwitch(old_character_data, old_training_func)
  local event_data = self.ParentSubModule:BorrowReportTable()
  event_data.character_id_before = nil ~= old_character_data and old_character_data.character_id or 0
  event_data.character_uid_before = nil ~= old_character_data and old_character_data.inst_id or 0
  event_data.current_tab = self._data_system:GetCurrentTrainingTab()
  event_data.old_tab = self._data_system:GetTrainingTabByFunction(old_training_func) or _SP.DataManager.DataEnumTypeConfig.CharacterTrainingTab.None
  event_data.current_func = self._data_system:GetCurrentTrainingFunction()
  event_data.old_func = old_training_func
  self.ParentSubModule:ReportCharacterTraining("User_Event", "Character_System", "Character_Switch", event_data)
end

return s_CSM_CT_Switcher
