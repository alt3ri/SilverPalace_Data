local CharacterTrainingModuleBase = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_TabContentUI)
local GameSubModuleBase = CharacterTrainingModuleBase.Super.Super.Super

function CharacterTrainingModuleBase:GetOtherSubModule(sub_module_name)
  local training_module = GameSubModuleBase.GetOtherSubModule(self, "CharacterTraining")
  local data_system = nil ~= training_module and training_module:GetSubModuleSystem("Data") or nil
  local module_proxy = nil ~= data_system and data_system:GetModuleProxy(sub_module_name) or nil
  return module_proxy or GameSubModuleBase.GetOtherSubModule(self, sub_module_name)
end

function CharacterTrainingModuleBase:GetTrainingModule()
  local training_module = GameSubModuleBase.GetOtherSubModule(self, "CharacterTraining")
  if nil == training_module then
    _SP.Logger.LogError("CharacterTrainingModuleBase:GetTrainingModule: CharacterTraining module not found !")
  end
  return training_module
end

function CharacterTrainingModuleBase:GetCurrentCharacterData()
  local training_module = self:GetTrainingModule()
  if nil == training_module then
    return nil
  end
  local character_data = training_module:GetCurrentCharacterData()
  if nil == character_data then
    _SP.Logger.LogError("CharacterTrainingModuleBase:GetCurrentCharacterData: Current character data not found !")
  end
  return character_data
end

function CharacterTrainingModuleBase:GetCurrentCharacterInstID()
  local character_data = self:GetCurrentCharacterData()
  return nil ~= character_data and character_data.inst_id or nil
end

function CharacterTrainingModuleBase:GetCurrentCharacterTableID()
  local character_data = self:GetCurrentCharacterData()
  return nil ~= character_data and character_data.character_id or nil
end

function CharacterTrainingModuleBase:GetCurrentCharacterIndex()
  return self:GetTrainingModule():GetCurrentCharacterIndex()
end

function CharacterTrainingModuleBase:SwitchCharacter(inst_id, params)
  return self:GetTrainingModule():SwitchCharacter(inst_id, params)
end

function CharacterTrainingModuleBase:SwitchFunction(training_func, params)
  return self:GetTrainingModule():SwitchFunction(training_func, params)
end

function CharacterTrainingModuleBase:SwitchLastFunction(default_training_func, params)
  return self:GetTrainingModule():SwitchLastFunction(default_training_func, params)
end

function CharacterTrainingModuleBase:SwitchCharacterAndFunction(inst_id, training_func, params)
  return self:GetTrainingModule():SwitchCharacterAndFunction(inst_id, training_func, params)
end

function CharacterTrainingModuleBase:SwitchTab(training_tab, params)
  return self:GetTrainingModule():SwitchTab(training_tab, params)
end

function CharacterTrainingModuleBase:OnTrainingTabOpen(character_data, training_func_current, training_func_before, params)
end

function CharacterTrainingModuleBase:OnCurrentCharacterChanged(character_data_current, character_data_before, params)
end

function CharacterTrainingModuleBase:OnCurrentFunctionChanged(training_func_current, training_func_before, params)
end

function CharacterTrainingModuleBase:OnTrainingTabClose(character_data, training_func_current, training_func_before, params)
end

function CharacterTrainingModuleBase:OnRootSwitchPending(inst_id, training_func, params)
end

function CharacterTrainingModuleBase:OnRootSwitchPendingFinish(is_match, inst_id, training_func, params)
end

function CharacterTrainingModuleBase:OnTrainingTabPending(character_data, training_func_current, training_func_before, params)
end

function CharacterTrainingModuleBase:OnTabActive(tab_current, tab_before)
  local open_widget_list = self._open_widget_list
  self._open_widget_list = nil
  if type(open_widget_list) == "table" then
    for i = 1, #open_widget_list do
      self:OpenWidget(open_widget_list[i])
    end
    local training_module = self:GetTrainingModule()
    if nil ~= training_module then
      training_module:ReturnTempTable(open_widget_list)
    end
  end
  self:OnTabActiveFinish()
end

function CharacterTrainingModuleBase:OnControllerFadeInAnimationEnd(widget_name, controller_id, system_function_type)
  CharacterTrainingModuleBase.Super.Super.OnControllerFadeInAnimationEnd(self, widget_name, controller_id, system_function_type)
end

function CharacterTrainingModuleBase:OnTabDeActive(tab_current, tab_next)
  self:OnTabDeActiveFinish()
end

function CharacterTrainingModuleBase:OnControllerFadeOutAnimationEnd(widget_name, controller_id, system_function_type)
  CharacterTrainingModuleBase.Super.Super.OnControllerFadeOutAnimationEnd(self, widget_name, controller_id, system_function_type)
end

function CharacterTrainingModuleBase:OnTrainingTabOpen_Base(character_data, training_func_current, training_func_before, params)
  _SP.Logger.LogWithGFrameNumber("CharacterTrainingModuleBase:OnTrainingTabOpen_Base: %s => %s", tostring(training_func_before), tostring(training_func_current))
  self:OnTrainingTabOpen(character_data, training_func_current, training_func_before, params)
  local system_cfg_list = self.SystemListConfig.value
  if nil ~= system_cfg_list then
    for i = 1, #system_cfg_list do
      local system = self:GetSubModuleSystem(system_cfg_list[i].SystemName)
      if nil ~= system and type(system.OnTrainingTabOpen_Base) == "function" then
        system:OnTrainingTabOpen_Base(character_data, training_func_current, training_func_before, params)
      end
    end
  end
  local training_module = self:GetTrainingModule()
  if nil == training_module then
    self:OnTabActiveFinish()
    return
  end
  local controller_cfg_list = self.SubModuleConfig.WidgetPanelList
  if nil == controller_cfg_list then
    self:OnTabActiveFinish()
    return
  end
  if type(self._open_widget_list) == "table" then
    training_module:ReturnTempTable(self._open_widget_list)
    self._open_widget_list = nil
  end
  local open_entries = training_module:BorrowTempTable()
  local func_cfg_current = training_module:GetTrainingFuncConfig(training_func_current)
  if nil ~= func_cfg_current then
    for i = 1, #controller_cfg_list do
      local cfg = controller_cfg_list[i]
      local widget_name = cfg.WidgetName
      local controller = nil ~= self.ViewModel and self.ViewModel:GetWidgetLuaObject(widget_name) or nil
      if nil ~= controller and nil ~= _SP.FindValueKeyInTbl(func_cfg_current.OpenWidgets, widget_name) then
        if not controller.bIsShow then
          open_entries[#open_entries + 1] = cfg
        end
        if type(controller.OnTrainingTabOpen_Base) == "function" then
          controller:OnTrainingTabOpen_Base(character_data, training_func_current, training_func_before, params)
        end
      end
    end
  end
  local tab_state = nil ~= self.TabContentData and self.TabContentData.State or nil
  if nil == tab_state then
    _SP.Logger.LogWarn("CharacterTrainingModuleBase:OnTrainingTabOpen_Base: Failed to get tab state !")
  end
  local is_activating = tab_state == training_module.TabManager.ContentState.Activating
  if #open_entries > 0 then
    table.sort(open_entries, function(left, right)
      if left.WindowLayer ~= right.WindowLayer then
        return left.WindowLayer < right.WindowLayer
      end
      return left.ZOrder < right.ZOrder
    end)
    local open_widget_list = training_module:BorrowTempTable()
    for i = 1, #open_entries do
      open_widget_list[i] = open_entries[i].WidgetName
    end
    if is_activating or tab_state == training_module.TabManager.ContentState.Active then
      for i = 1, #open_widget_list do
        self:OpenWidget(open_widget_list[i])
      end
      training_module:ReturnTempTable(open_widget_list)
      if is_activating then
        self:OnTabActiveFinish()
      end
    else
      self._open_widget_list = open_widget_list
    end
  elseif is_activating then
    self:OnTabActiveFinish()
  end
  training_module:ReturnTempTable(open_entries)
end

function CharacterTrainingModuleBase:OnCurrentCharacterChanged_Base(character_data_current, character_data_before, params)
  self:OnCurrentCharacterChanged(character_data_current, character_data_before, params)
  local system_cfg_list = self.SystemListConfig.value
  if nil ~= system_cfg_list then
    for i = 1, #system_cfg_list do
      local system = self:GetSubModuleSystem(system_cfg_list[i].SystemName)
      if nil ~= system and type(system.OnCurrentCharacterChanged_Base) == "function" then
        system:OnCurrentCharacterChanged_Base(character_data_current, character_data_before, params)
      end
    end
  end
  local controller_cfg_list = self.SubModuleConfig.WidgetPanelList
  if nil ~= controller_cfg_list then
    for i = 1, #controller_cfg_list do
      local controller = nil ~= self.ViewModel and self.ViewModel:GetWidgetLuaObject(controller_cfg_list[i].WidgetName) or nil
      if nil ~= controller and controller.bIsShow and type(controller.OnCurrentCharacterChanged_Base) == "function" then
        controller:OnCurrentCharacterChanged_Base(character_data_current, character_data_before, params)
      end
    end
  end
end

function CharacterTrainingModuleBase:OnCurrentFunctionChanged_Base(training_func_current, training_func_before, params)
  _SP.Logger.LogWithGFrameNumber("CharacterTrainingModuleBase:OnCurrentFunctionChanged_Base: %s => %s", tostring(training_func_before), tostring(training_func_current))
  self:OnCurrentFunctionChanged(training_func_current, training_func_before, params)
  local system_cfg_list = self.SystemListConfig.value
  if nil ~= system_cfg_list then
    for i = 1, #system_cfg_list do
      local system = self:GetSubModuleSystem(system_cfg_list[i].SystemName)
      if nil ~= system and type(system.OnCurrentFunctionChanged_Base) == "function" then
        system:OnCurrentFunctionChanged_Base(training_func_current, training_func_before, params)
      end
    end
  end
  local training_module = self:GetTrainingModule()
  if nil == training_module then
    self:OnTabDeActiveFinish()
    return
  end
  local controller_cfg_list = self.SubModuleConfig.WidgetPanelList
  if nil == controller_cfg_list then
    self:OnTabDeActiveFinish()
    return
  end
  local should_keep_module = false
  local open_entries = training_module:BorrowTempTable()
  local close_entries = training_module:BorrowTempTable()
  local func_cfg_current = training_module:GetTrainingFuncConfig(training_func_current)
  if nil ~= func_cfg_current then
    for i = 1, #controller_cfg_list do
      local cfg = controller_cfg_list[i]
      local widget_name = cfg.WidgetName
      local controller = nil ~= self.ViewModel and self.ViewModel:GetWidgetLuaObject(widget_name) or nil
      if nil ~= controller then
        local can_open = nil ~= _SP.FindValueKeyInTbl(func_cfg_current.OpenWidgets, widget_name)
        local can_keep = nil ~= _SP.FindValueKeyInTbl(func_cfg_current.KeepWidgets, widget_name)
        if (can_open or controller.bIsShow) and type(controller.OnCurrentFunctionChanged_Base) == "function" then
          controller:OnCurrentFunctionChanged_Base(training_func_current, training_func_before, params)
        end
        if can_open then
          open_entries[#open_entries + 1] = cfg
        elseif controller.bIsShow then
          if can_keep then
            should_keep_module = true
          else
            close_entries[#close_entries + 1] = cfg
          end
        end
      else
        _SP.Logger.LogWarn("CharacterTrainingModuleBase:OnCurrentFunctionChanged_Base: Controller not found by widget name = %s", tostring(widget_name))
      end
    end
  end
  if #close_entries > 0 then
    table.sort(close_entries, function(left, right)
      if left.WindowLayer ~= right.WindowLayer then
        return left.WindowLayer > right.WindowLayer
      end
      return left.ZOrder > right.ZOrder
    end)
    for i = 1, #close_entries do
      self:CloseWidget(close_entries[i].WidgetName)
    end
  end
  if #open_entries > 0 then
    table.sort(open_entries, function(left, right)
      if left.WindowLayer ~= right.WindowLayer then
        return left.WindowLayer < right.WindowLayer
      end
      return left.ZOrder < right.ZOrder
    end)
    for i = 1, #open_entries do
      self:OpenWidget(open_entries[i].WidgetName)
    end
  end
  local tab_data = training_module:GetTrainingTabContentBySubModule(self)
  if nil ~= tab_data then
    training_module.TabManager:SetTabForceKeep(tab_data.Name, should_keep_module)
  end
  training_module:ReturnTempTable(close_entries)
  training_module:ReturnTempTable(open_entries)
end

function CharacterTrainingModuleBase:OnTrainingTabClose_Base(character_data, training_func_current, training_func_before, params)
  _SP.Logger.LogWithGFrameNumber("CharacterTrainingModuleBase:OnTrainingTabClose_Base: %s => %s", tostring(training_func_before), tostring(training_func_current))
  self:OnTrainingTabClose(character_data, training_func_current, training_func_before, params)
  local system_cfg_list = self.SystemListConfig.value
  if nil ~= system_cfg_list then
    for i = 1, #system_cfg_list do
      local system = self:GetSubModuleSystem(system_cfg_list[i].SystemName)
      if nil ~= system and type(system.OnTrainingTabClose_Base) == "function" then
        system:OnTrainingTabClose_Base(training_func_current, training_func_before, params)
      end
    end
  end
  local training_module = self:GetTrainingModule()
  if nil == training_module then
    self:OnTabDeActiveFinish()
    return
  end
  local controller_cfg_list = self.SubModuleConfig.WidgetPanelList
  if nil == controller_cfg_list then
    self:OnTabDeActiveFinish()
    return
  end
  local should_keep_module = false
  local close_entries = training_module:BorrowTempTable()
  local close_name_set = training_module:BorrowTempTable()
  local func_cfg_current = training_module:GetTrainingFuncConfig(training_func_current, true)
  for i = 1, #controller_cfg_list do
    local cfg = controller_cfg_list[i]
    local widget_name = cfg.WidgetName
    local controller = nil ~= self.ViewModel and self.ViewModel:GetWidgetLuaObject(widget_name) or nil
    if nil ~= controller and controller.bIsShow then
      if nil ~= func_cfg_current and nil ~= _SP.FindValueKeyInTbl(func_cfg_current.KeepWidgets, widget_name) then
        should_keep_module = true
      else
        local close_cfg = cfg
        if nil ~= cfg.ParentWidgetName then
          for j = 1, #controller_cfg_list do
            if controller_cfg_list[j].WidgetName == cfg.ParentWidgetName then
              close_cfg = controller_cfg_list[j]
              break
            end
          end
        end
        if not close_name_set[close_cfg.WidgetName] then
          close_name_set[close_cfg.WidgetName] = true
          close_entries[#close_entries + 1] = close_cfg
        end
      end
      if type(controller.OnTrainingTabClose_Base) == "function" then
        controller:OnTrainingTabClose_Base(training_func_current, training_func_before, params)
      end
    end
  end
  local tab_data = training_module:GetTrainingTabContentBySubModule(self)
  if nil ~= tab_data then
    training_module.TabManager:SetTabForceKeep(tab_data.Name, should_keep_module)
  end
  if #close_entries > 0 then
    table.sort(close_entries, function(left, right)
      if left.WindowLayer ~= right.WindowLayer then
        return left.WindowLayer > right.WindowLayer
      end
      return left.ZOrder > right.ZOrder
    end)
    for i = 1, #close_entries do
      self:CloseWidget(close_entries[i].WidgetName)
    end
  end
  training_module:ReturnTempTable(close_name_set)
  training_module:ReturnTempTable(close_entries)
end

function CharacterTrainingModuleBase:OnRootSwitchPending_Base(inst_id, training_func, params)
  self:OnRootSwitchPending(inst_id, training_func, params)
  local system_cfg_list = self.SystemListConfig.value
  if nil ~= system_cfg_list then
    for i = 1, #system_cfg_list do
      local system = self:GetSubModuleSystem(system_cfg_list[i].SystemName)
      if nil ~= system and type(system.OnRootSwitchPending_Base) == "function" then
        system:OnRootSwitchPending_Base(inst_id, training_func, params)
      end
    end
  end
  local controller_cfg_list = self.SubModuleConfig.WidgetPanelList
  if nil ~= controller_cfg_list then
    for i = 1, #controller_cfg_list do
      local controller = nil ~= self.ViewModel and self.ViewModel:GetWidgetLuaObject(controller_cfg_list[i].WidgetName) or nil
      if nil ~= controller and type(controller.OnRootSwitchPending_Base) == "function" then
        controller:OnRootSwitchPending_Base(inst_id, training_func, params)
      end
    end
  end
end

function CharacterTrainingModuleBase:OnRootSwitchPendingFinish_Base(is_match, inst_id, training_func, params)
  self:OnRootSwitchPendingFinish(is_match, inst_id, training_func, params)
  local system_cfg_list = self.SystemListConfig.value
  if nil ~= system_cfg_list then
    for i = 1, #system_cfg_list do
      local system = self:GetSubModuleSystem(system_cfg_list[i].SystemName)
      if nil ~= system and type(system.OnRootSwitchPendingFinish_Base) == "function" then
        system:OnRootSwitchPendingFinish_Base(is_match, inst_id, training_func, params)
      end
    end
  end
  local controller_cfg_list = self.SubModuleConfig.WidgetPanelList
  if nil ~= controller_cfg_list then
    for i = 1, #controller_cfg_list do
      local controller = nil ~= self.ViewModel and self.ViewModel:GetWidgetLuaObject(controller_cfg_list[i].WidgetName) or nil
      if nil ~= controller and type(controller.OnRootSwitchPendingFinish_Base) == "function" then
        controller:OnRootSwitchPendingFinish_Base(is_match, inst_id, training_func, params)
      end
    end
  end
end

function CharacterTrainingModuleBase:OnTrainingTabPending_Base(character_data, training_func_current, training_func_before, params)
  self:OnTrainingTabPending(character_data, training_func_current, training_func_before, params)
  local system_cfg_list = self.SystemListConfig.value
  if nil ~= system_cfg_list then
    for i = 1, #system_cfg_list do
      local system = self:GetSubModuleSystem(system_cfg_list[i].SystemName)
      if nil ~= system and type(system.OnTrainingTabPending_Base) == "function" then
        system:OnTrainingTabPending_Base(character_data, training_func_current, training_func_before, params)
      end
    end
  end
  local controller_cfg_list = self.SubModuleConfig.WidgetPanelList
  if nil ~= controller_cfg_list then
    for i = 1, #controller_cfg_list do
      local controller = nil ~= self.ViewModel and self.ViewModel:GetWidgetLuaObject(controller_cfg_list[i].WidgetName) or nil
      if nil ~= controller and type(controller.OnTrainingTabPending_Base) == "function" then
        controller:OnTrainingTabPending_Base(character_data, training_func_current, training_func_before, params)
      end
    end
  end
end

return CharacterTrainingModuleBase
