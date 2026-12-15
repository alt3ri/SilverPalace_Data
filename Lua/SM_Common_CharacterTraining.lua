local SM_Common_CharacterTraining = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_TabContainerUI)
SM_Common_CharacterTraining.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_CharacterTraining/SMC_Common_CharacterTraining"):New()
SM_Common_CharacterTraining.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_CharacterTraining/SL_Common_CharacterTraining"):New()

function SM_Common_CharacterTraining:OnConstruct(MainModuleConfig)
  self:InitializeSystemFunctionHandle({
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.CharacterShow,
    WidgetName = "UMG_CharacterShow_Main"
  })
  self._data_system = self:GetSubModuleSystem("Data")
  self._switcher_system = self:GetSubModuleSystem("Switcher")
  self._sequence_system = self:GetSubModuleSystem("Sequence")
  self.TabManager:AllowInputDuringSwitch(true)
end

function SM_Common_CharacterTraining:OnInitialize(MainModuleConfig)
  self.PlayerDetailData = self._data_system:GetModuleProxy("PlayerDetailDataModule")
  self.OutsideAttribute = self:GetOtherSubModule("OutsideAttribute")
  self.Popup = self:GetOtherSubModule("Popup")
  self.RedDotUI = self:GetOtherSubModule("RedDotUI")
  _SP.AudioUtil.LoadAudioEventAssetAsyncByTab(self.SubModuleConfig.AudioIDs, "CharacterTraining")
end

function SM_Common_CharacterTraining:OnSubModuleActive()
end

function SM_Common_CharacterTraining:NeedAutoTickSystem()
  return true
end

function SM_Common_CharacterTraining:OnUnInitialize()
  _SP.AudioUtil.ReleaseAudioEventAssetByTab(self.SubModuleConfig.AudioIDs)
end

function SM_Common_CharacterTraining:OnSystemFunctionActive(Params, SystemFunctionType)
  self._switcher_system:ActivateSwitcher()
  self:OpenWidget(self._data_system:GetMainFrameWidgetName())
  if self.HandleProxy ~= nil then
    self.HandleProxy:SetTrackActiveParams({
      character_system_mode = self._data_system:GetCurrentTrainingMode(),
      current_character_id = math.tointeger(self._data_system:GetCurrentCharacterTableID()) or 0,
      character_id_before = 0,
      current_character_uid = math.tointeger(self._data_system:GetCurrentCharacterInstID()) or 0,
      character_uid_before = 0,
      current_tab = self._data_system:GetCurrentTrainingTab(),
      old_tab = _SP.DataManager.DataEnumTypeConfig.CharacterTrainingTab.None,
      current_func = self._data_system:GetCurrentTrainingFunction(),
      old_func = _SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.None
    })
  end
end

function SM_Common_CharacterTraining:OnSystemFunctionDeActive(Params, SystemFunctionType)
  self._switcher_system:DeactivateSwitcher()
  self:CloseWidget(self._data_system:GetMainFrameWidgetName())
  self.PlayerDetailData:ResetCharacterFilterMap(_SP.DataManager.DataEnumTypeConfig.CharacterEntryType.Character)
  if self.HandleProxy ~= nil and self.HandleProxy:IsSwitcherParamsValuable() then
    self.HandleProxy:SetSwitcherParams(_SP.SystemFunctionController.Config.SystemFunctionType.CharacterShow, {
      training_mode = self._data_system:GetCurrentTrainingMode(),
      training_tab = self._data_system:GetCurrentTrainingTab(),
      training_func = self._data_system:GetCurrentTrainingFunction(),
      training_func_history = self._data_system:GetTrainingFunctionHistory(),
      training_params = self._data_system:GetCurrentTrainingParams(),
      current_character_data = self._data_system:GetRawCurrentCharacterData(),
      character_data_map = self._data_system:GetCharacterDataMap(),
      character_data_list = self._data_system:GetCharacterDataList(),
      is_preview_max_level = self._data_system:IsPreviewMaxLevel(),
      use_override_data = self._data_system:IsUseOverrideData(),
      override_id = self._data_system:GetOverrideID()
    })
  end
  if self.HandleProxy ~= nil then
    self.HandleProxy:SetTrackDeActiveParams({
      character_system_mode = self._data_system:GetCurrentTrainingMode(),
      current_character_id = 0,
      character_id_before = math.tointeger(self._data_system:GetCurrentCharacterTableID()) or 0,
      current_character_uid = 0,
      character_uid_before = math.tointeger(self._data_system:GetCurrentCharacterInstID()) or 0,
      current_tab = _SP.DataManager.DataEnumTypeConfig.CharacterTrainingTab.None,
      old_tab = self._data_system:GetCurrentTrainingTab(),
      current_func = _SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.None,
      old_func = self._data_system:GetCurrentTrainingFunction()
    })
  end
end

function SM_Common_CharacterTraining:OnControllerFadeOutAnimationEnd(widget_name, controller_id, system_function_type)
  if self.HandleProxy ~= nil and nil ~= self.HandleProxy.FunctionHandleParam and self.HandleProxy.FunctionHandleParam.SystemFunctionType == system_function_type then
    self._switcher_system:OnMainFrameClosed()
  end
end

function SM_Common_CharacterTraining:OnTabPostInitialize(tab_current, tab_before, waiting_list)
  self._switcher_system:OnTabInitialized(tab_current.CustomData.Tab)
end

function SM_Common_CharacterTraining:OnTabPostActive(tab_current, tab_before)
  self._switcher_system:OnTabActivated(tab_current.CustomData.Tab)
end

function SM_Common_CharacterTraining:OnTabPreDeActive(tab_current, tab_next)
  self._switcher_system:OnTabDeActivating(tab_current, tab_next)
end

function SM_Common_CharacterTraining:OnTabPostUnInitialize(tab_current, tab_next)
  self._switcher_system:OnTabUnInitialized(tab_current.CustomData.Tab)
end

function SM_Common_CharacterTraining:GetTrainingModeTable(try)
  return self._data_system:GetTrainingModeTable(try)
end

function SM_Common_CharacterTraining:GetTrainingModeConfig(training_mode, try)
  return self._data_system:GetTrainingModeConfig(training_mode, try)
end

function SM_Common_CharacterTraining:GetCurrentTrainingModeConfig()
  return self._data_system:GetCurrentTrainingModeConfig()
end

function SM_Common_CharacterTraining:GetTrainingTabTable(try)
  return self._data_system:GetTrainingTabTable(try)
end

function SM_Common_CharacterTraining:GetTrainingTabConfig(training_tab, try)
  return self._data_system:GetTrainingTabConfig(training_tab, try)
end

function SM_Common_CharacterTraining:GetCurrentTrainingTabConfig()
  return self._data_system:GetCurrentTrainingTabConfig()
end

function SM_Common_CharacterTraining:GetTrainingTabConfigList(out_tab_cfg_list)
  return self._data_system:GetTrainingTabConfigList(out_tab_cfg_list)
end

function SM_Common_CharacterTraining:GetCurrentTrainingTabConfigList(out_tab_cfg_list)
  return self._data_system:GetCurrentTrainingTabConfigList(out_tab_cfg_list)
end

function SM_Common_CharacterTraining:GetTrainingTabBySubModuleName(sub_module_name, try)
  return self._data_system:GetTrainingTabBySubModuleName(sub_module_name, try)
end

function SM_Common_CharacterTraining:GetTrainingTabByIndex(index, try)
  return self._data_system:GetTrainingTabByIndex(index, try)
end

function SM_Common_CharacterTraining:GetTrainingTabByFunction(training_func, try)
  return self._data_system:GetTrainingTabByFunction(training_func, try)
end

function SM_Common_CharacterTraining:GetTrainingFuncTable(try)
  return self._data_system:GetTrainingFuncTable(try)
end

function SM_Common_CharacterTraining:GetTrainingFuncConfig(training_func, try)
  return self._data_system:GetTrainingFuncConfig(training_func, try)
end

function SM_Common_CharacterTraining:GetCurrentTrainingFuncConfig()
  return self._data_system:GetCurrentTrainingFuncConfig()
end

function SM_Common_CharacterTraining:GetTrainingFuncConfigMapByTab(training_tab, try)
  return self._data_system:GetTrainingFuncConfigMapByTab(training_tab, try)
end

function SM_Common_CharacterTraining:GetSwitchCharacterSequenceTable(try)
  return self._data_system:GetSwitchCharacterSequenceTable(try)
end

function SM_Common_CharacterTraining:GetSwitchFunctionSequenceTable(try)
  return self._data_system:GetSwitchFunctionSequenceTable(try)
end

function SM_Common_CharacterTraining:GetConstConfig(key, try)
  return self._data_system:GetConstConfig(key, try)
end

function SM_Common_CharacterTraining:GetMainFrameWidgetName()
  return self._data_system:GetMainFrameWidgetName()
end

function SM_Common_CharacterTraining:GetSwitchFunctionCooldown()
  return self._data_system:GetSwitchFunctionCooldown()
end

function SM_Common_CharacterTraining:GetHeadIconPathBase()
  return self._data_system:GetHeadIconPathBase()
end

function SM_Common_CharacterTraining:GetHeadTeamIconPathBase()
  return self._data_system:GetHeadTeamIconPathBase()
end

function SM_Common_CharacterTraining:GetCurrentTrainingMode()
  return self._data_system:GetCurrentTrainingMode()
end

function SM_Common_CharacterTraining:GetTrainingModeName(training_mode)
  return self._data_system:GetTrainingModeName(training_mode)
end

function SM_Common_CharacterTraining:GetCurrentTrainingTab()
  return self._data_system:GetCurrentTrainingTab()
end

function SM_Common_CharacterTraining:GetTrainingTabName(training_tab)
  return self._data_system:GetTrainingTabName(training_tab)
end

function SM_Common_CharacterTraining:IsValidTrainingTab(training_tab)
  return self._data_system:IsValidTrainingTab(training_tab)
end

function SM_Common_CharacterTraining:GetTrainingTabIndex(training_tab)
  return self._data_system:GetTrainingTabIndex(training_tab)
end

function SM_Common_CharacterTraining:GetTrainingTabContent(training_tab, try)
  return self._data_system:GetTrainingTabContent(training_tab, try)
end

function SM_Common_CharacterTraining:GetTrainingTabContentBySubModule(sub_module, try)
  return self._data_system:GetTrainingTabContentBySubModule(sub_module, try)
end

function SM_Common_CharacterTraining:IsTrainingTabCanSwitch(training_tab, log)
  return self._data_system:IsTrainingTabCanSwitch(training_tab, log)
end

function SM_Common_CharacterTraining:IsTrainingTabLoaded(training_tab)
  return self._data_system:IsTrainingTabLoaded(training_tab)
end

function SM_Common_CharacterTraining:GetTrainingTabModule(training_tab)
  return self._data_system:GetTrainingTabModule(training_tab)
end

function SM_Common_CharacterTraining:GetTrainingTabEntryFunction(training_tab, try)
  return self._data_system:GetTrainingTabEntryFunction(training_tab, try)
end

function SM_Common_CharacterTraining:GetTrainingTabSlot(training_tab, try)
  return self._data_system:GetTrainingTabSlot(training_tab, try)
end

function SM_Common_CharacterTraining:GetCurrentTrainingFunction()
  return self._data_system:GetCurrentTrainingFunction()
end

function SM_Common_CharacterTraining:IsCurrentRootTrainingFunction()
  return self._data_system:IsCurrentRootTrainingFunction()
end

function SM_Common_CharacterTraining:GetLastTrainingFunction()
  return self._data_system:GetLastTrainingFunction()
end

function SM_Common_CharacterTraining:GetTrainingFunctionName(training_func)
  return self._data_system:GetTrainingFunctionName(training_func)
end

function SM_Common_CharacterTraining:IsValidTrainingFunction(training_func)
  return self._data_system:IsValidTrainingFunction(training_func)
end

function SM_Common_CharacterTraining:GetCurrentTrainingParams()
  return self._data_system:GetCurrentTrainingParams()
end

function SM_Common_CharacterTraining:SetCurrentTrainingParams(training_params)
  self._data_system:SetCurrentTrainingParams(training_params)
end

function SM_Common_CharacterTraining:GetCharacterDataMap()
  return self._data_system:GetCharacterDataMap()
end

function SM_Common_CharacterTraining:GetCharacterData(inst_id)
  return self._data_system:GetCharacterData(inst_id)
end

function SM_Common_CharacterTraining:GetCharacterTableID(inst_id)
  return self._data_system:GetCharacterTableID(inst_id)
end

function SM_Common_CharacterTraining:GetCharacterDataList(out_character_data_list)
  return self._data_system:GetCharacterDataList(out_character_data_list)
end

function SM_Common_CharacterTraining:SortCharacterDataList(sort_type, sort_order, character_data_list)
  self._data_system:SortCharacterDataList(sort_type, sort_order, character_data_list)
end

function SM_Common_CharacterTraining:GetCharacterIndex(inst_id)
  return self._data_system:GetCharacterIndex(inst_id)
end

function SM_Common_CharacterTraining:GetTeamType()
  return self._data_system:GetTeamType()
end

function SM_Common_CharacterTraining:GetTeamIDList(out_team_id_list)
  return self._data_system:GetTeamIDList(out_team_id_list)
end

function SM_Common_CharacterTraining:IsCharacterInTeam(inst_id, team_id)
  return self._data_system:IsCharacterInTeam(inst_id, team_id)
end

function SM_Common_CharacterTraining:GetCharacterTeamType(inst_id, team_id)
  return self._data_system:GetCharacterTeamType(inst_id, team_id)
end

function SM_Common_CharacterTraining:GetCurrentCharacterData()
  return self._data_system:GetCurrentCharacterData()
end

function SM_Common_CharacterTraining:IsPreviewMaxLevel()
  return self._data_system:IsPreviewMaxLevel()
end

function SM_Common_CharacterTraining:SwitchPreviewMaxLevel(preview_max_level)
  return self._data_system:SwitchPreviewMaxLevel(preview_max_level)
end

function SM_Common_CharacterTraining:IsUseOverrideData()
  return self._data_system:IsUseOverrideData()
end

function SM_Common_CharacterTraining:CanUseOverrideData()
  return self._data_system:CanUseOverrideData()
end

function SM_Common_CharacterTraining:SwitchUseOverrideData(use_override_data)
  return self._data_system:SwitchUseOverrideData(use_override_data)
end

function SM_Common_CharacterTraining:GetOverrideID()
  return self._data_system:GetOverrideID()
end

function SM_Common_CharacterTraining:GetCurrentCharacterInstID()
  return self._data_system:GetCurrentCharacterInstID()
end

function SM_Common_CharacterTraining:GetCurrentCharacterTableID()
  return self._data_system:GetCurrentCharacterTableID()
end

function SM_Common_CharacterTraining:GetCurrentCharacterIndex()
  return self._data_system:GetCurrentCharacterIndex()
end

function SM_Common_CharacterTraining:GetCharacterName(character_tid)
  return self._data_system:GetCharacterName(character_tid)
end

function SM_Common_CharacterTraining:GetCharacterNameWithJob(character_tid)
  return self._data_system:GetCharacterNameWithJob(character_tid)
end

function SM_Common_CharacterTraining:GetCurrentCharacterName()
  return self._data_system:GetCurrentCharacterName()
end

function SM_Common_CharacterTraining:GetCurrentCharacterNameTransID()
  return self._data_system:GetCurrentCharacterNameTransID()
end

function SM_Common_CharacterTraining:GetCurrentCharacterNameWithJobTransID()
  return self._data_system:GetCurrentCharacterNameWithJobTransID()
end

function SM_Common_CharacterTraining:GetCurrentCharacterNameWithJob()
  return self._data_system:GetCurrentCharacterNameWithJob()
end

function SM_Common_CharacterTraining:GetPreviousSystemGroup()
  return self._data_system:GetPreviousSystemGroup()
end

function SM_Common_CharacterTraining:GetBriefDescSetting()
  return self._data_system:GetBriefDescSetting()
end

function SM_Common_CharacterTraining:SetBriefDescSetting(value)
  self._data_system:SetBriefDescSetting(value)
end

function SM_Common_CharacterTraining:RegisterBriefDescSettingChangedDelegate(lua_object, callback, ...)
  return self._data_system:RegisterBriefDescSettingChangedDelegate(lua_object, callback, ...)
end

function SM_Common_CharacterTraining:UnRegisterBriefDescSettingChangedDelegate(bind_id)
  self._data_system:UnRegisterBriefDescSettingChangedDelegate(bind_id)
end

function SM_Common_CharacterTraining:IsSwitching()
  return self._switcher_system:IsSwitching()
end

function SM_Common_CharacterTraining:GetTargetTrainingTab()
  return self._switcher_system:GetTargetTrainingTab()
end

function SM_Common_CharacterTraining:GetTargetTrainingFunction()
  return self._switcher_system:GetTargetTrainingFunction()
end

function SM_Common_CharacterTraining:GetTargetCharacterInstID()
  return self._switcher_system:GetTargetCharacterInstID()
end

function SM_Common_CharacterTraining:IsDuringSwitchCooldown()
  return self._switcher_system:IsDuringSwitchCooldown()
end

function SM_Common_CharacterTraining:IsCharacterCanSwitch(inst_id, log)
  return self._switcher_system:IsCharacterCanSwitch(inst_id, log)
end

function SM_Common_CharacterTraining:SwitchCharacter(inst_id, params)
  return self._switcher_system:SwitchCharacter(inst_id, params)
end

function SM_Common_CharacterTraining:IsFunctionCanSwitch(training_func, log)
  return self._switcher_system:IsFunctionCanSwitch(training_func, log)
end

function SM_Common_CharacterTraining:SwitchFunction(training_func, params)
  return self._switcher_system:SwitchFunction(training_func, params)
end

function SM_Common_CharacterTraining:SwitchLastFunction(default_training_func, params)
  local training_func = self:GetLastTrainingFunction()
  if training_func == _SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.None and nil ~= default_training_func then
    training_func = default_training_func
  end
  return self._switcher_system:SwitchFunction(training_func, params)
end

function SM_Common_CharacterTraining:SwitchCharacterAndFunction(inst_id, training_func, params)
  return self._switcher_system:SwitchCharacterAndFunction(inst_id, training_func, params)
end

function SM_Common_CharacterTraining:SwitchTab(training_tab, params)
  return self._switcher_system:SwitchTab(training_tab, params)
end

function SM_Common_CharacterTraining:RegisterSwitchBeginDelegate(lua_object, callback, ...)
  return self._switcher_system:RegisterSwitchBeginDelegate(lua_object, callback, ...)
end

function SM_Common_CharacterTraining:UnRegisterSwitchBeginDelegate(bind_id)
  self._switcher_system:UnRegisterSwitchBeginDelegate(bind_id)
end

function SM_Common_CharacterTraining:RegisterSwitchEndDelegate(lua_object, callback, ...)
  return self._switcher_system:RegisterSwitchEndDelegate(lua_object, callback, ...)
end

function SM_Common_CharacterTraining:UnRegisterSwitchEndDelegate(bind_id)
  self._switcher_system:UnRegisterSwitchEndDelegate(bind_id)
end

function SM_Common_CharacterTraining:RegisterRootSwitchPendingDelegate(lua_object, callback, ...)
  return self._switcher_system:RegisterRootSwitchPendingDelegate(lua_object, callback, ...)
end

function SM_Common_CharacterTraining:UnRegisterRootSwitchPendingDelegate(bind_id)
  self._switcher_system:UnRegisterRootSwitchPendingDelegate(bind_id)
end

function SM_Common_CharacterTraining:RegisterRootSwitchPendingFinishDelegate(lua_object, callback, ...)
  return self._switcher_system:RegisterRootSwitchPendingFinishDelegate(lua_object, callback, ...)
end

function SM_Common_CharacterTraining:UnRegisterRootSwitchPendingFinishDelegate(bind_id)
  self._switcher_system:UnRegisterRootSwitchPendingFinishDelegate(bind_id)
end

function SM_Common_CharacterTraining:RegisterCooldownBeginDelegate(lua_object, callback, ...)
  return self._switcher_system:RegisterCooldownBeginDelegate(lua_object, callback, ...)
end

function SM_Common_CharacterTraining:UnRegisterCooldownBeginDelegate(bind_id)
  self._switcher_system:UnRegisterCooldownBeginDelegate(bind_id)
end

function SM_Common_CharacterTraining:RegisterCooldownEndDelegate(lua_object, callback, ...)
  return self._switcher_system:RegisterCooldownEndDelegate(lua_object, callback, ...)
end

function SM_Common_CharacterTraining:UnRegisterCooldownEndDelegate(bind_id)
  self._switcher_system:UnRegisterCooldownEndDelegate(bind_id)
end

function SM_Common_CharacterTraining:RegisterContent(controller)
  if nil == controller then
    _SP.Logger.LogError("SM_Common_CharacterTraining:RegisterContent: Parameter controller is nil !")
    return false
  end
  if nil == controller.WidgetBP then
    _SP.Logger.LogError("SM_Common_CharacterTraining:RegisterContent: controller.WidgetBP is nil !")
    return false
  end
  local slot_content_widget, training_tab, main_frame_controller = self._data_system:GetTrainingContentSlot(controller)
  if nil == slot_content_widget then
    return false
  end
  local has_child = slot_content_widget:HasChild(controller.WidgetBP)
  if self._switcher_system:IsRootSwitching() then
    self._data_system:SetTrainingContentSlotZOrder(training_tab)
  end
  if has_child then
    return true
  end
  local canvas_slot = _SP.UIUtil.AddChildToPanel(slot_content_widget, main_frame_controller.WidgetBP, main_frame_controller.ControllerID, controller.WidgetBP, controller.ControllerID)
  return nil ~= canvas_slot
end

function SM_Common_CharacterTraining:UnRegisterContent(controller, force)
  if nil == controller then
    _SP.Logger.LogError("SM_Common_CharacterTraining:UnRegisterContent: Parameter controller is nil !")
    return false
  end
  local slot_content_widget, training_tab = self._data_system:GetTrainingContentSlot(controller)
  if nil == slot_content_widget then
    return false
  end
  local current_tab = self:GetCurrentTrainingTab()
  local has_child = nil ~= controller.WidgetBP and slot_content_widget:HasChild(controller.WidgetBP) or false
  if not force and training_tab == current_tab then
    return false
  end
  if not has_child then
    return false
  end
  local removed = _SP.UIUtil.RemoveChildFromPanel(slot_content_widget, controller.WidgetBP, controller.ControllerID)
  return removed
end

function SM_Common_CharacterTraining:ShowToastWidgetByID(trans_index, localize_mark, ...)
  if self.Popup == nil then
    _SP.Logger.LogError("SM_Common_CharacterTraining:ShowToastWidgetByID: Popup module not found")
    return
  end
  self.Popup:ShowToastWidgetByID(trans_index, localize_mark, ...)
end

function SM_Common_CharacterTraining:OnShowPropsTips(params, custom_dependent_group)
  if self.Popup == nil then
    _SP.Logger.LogError("SM_Common_CharacterTraining:OnShowPropsTips: Popup module not found")
    return
  end
  self.Popup:OnShowPropsTips(params, custom_dependent_group)
end

function SM_Common_CharacterTraining:OnOpenDialog(args)
  if self.Popup == nil then
    _SP.Logger.LogError("SM_Common_CharacterTraining:OnOpenDialog: Popup module not found")
    return
  end
  self.Popup:OnOpenDialog(args)
end

function SM_Common_CharacterTraining:HasItemExchangeRecipe(Requirements)
  if type(Requirements) ~= "table" or 0 == #Requirements then
    return false
  end
  local item_exchange_module = self:GetOtherSubModule("ItemExchange")
  if nil == item_exchange_module then
    return false
  end
  return item_exchange_module:HasRecipe(Requirements)
end

function SM_Common_CharacterTraining:TryShowMultiItemExchangePopup(Requirements, LuaObject, Callback)
  local item_exchange_module = self:GetOtherSubModule("ItemExchange")
  if nil == item_exchange_module then
    return false
  end
  return item_exchange_module:ShowMultiItemExchangePopupByRequirements(Requirements, LuaObject, Callback)
end

function SM_Common_CharacterTraining:GetTempTablePool()
  if self.TempTablePool == nil then
    self.TempTablePool = require("Util/BusinessUtil/TempTablePool").New("PlayerDetailData")
  end
  return self.TempTablePool
end

function SM_Common_CharacterTraining:BorrowTempTable(no_log)
  return self:GetTempTablePool():BorrowTempTable(not self:GetEnableDebug() or no_log)
end

function SM_Common_CharacterTraining:ReturnTempTable(temp_table, no_log)
  if self.TempTablePool == nil then
    return
  end
  self.TempTablePool:ReturnTempTable(temp_table, not self:GetEnableDebug() or no_log)
end

function SM_Common_CharacterTraining:BuildBusinessFlow(name)
  local flow = require("Util/BusinessUtil/BusinessFlow").New(name, self:GetTempTablePool())
  flow:EnableVerboseLog(self:GetEnableDebug())
  return flow
end

function SM_Common_CharacterTraining:EnableCharacterTrainingUIInput(tag)
  _SP.UIManager:EnableInput(string.format("CharacterTraining.%s", tag))
end

function SM_Common_CharacterTraining:DisableCharacterTrainingUIInput(tag)
  _SP.UIManager:DisableInput(string.format("CharacterTraining.%s", tag))
end

function SM_Common_CharacterTraining:CommonFlowStep_EnableInput(flow, step_name, action_name)
  self:EnableCharacterTrainingUIInput(flow.Name)
  flow:OnStepActionFinish(step_name, action_name)
end

function SM_Common_CharacterTraining:CommonFlowStep_DisableInput(flow, step_name, action_name)
  self:DisableCharacterTrainingUIInput(flow.Name)
  flow:OnStepActionFinish(step_name, action_name)
end

function SM_Common_CharacterTraining:JumpToConstellationPoint(from_point_index, to_point_index)
  if self._sequence_system then
    self._sequence_system:JumpToConstellationPoint(from_point_index, to_point_index)
  end
end

function SM_Common_CharacterTraining:BorrowReportTable()
  if self._track_system == nil then
    self._track_system = _SP.TrackSystem
    if self._track_system == nil then
      return {}
    end
  end
  return self._track_system:GetEventDataFromPool()
end

function SM_Common_CharacterTraining:ReportCharacterTraining(event_key, category_key, sub_category_key, event_data)
  if self._track_system == nil then
    self._track_system = _SP.TrackSystem
  end
  if nil == self._track_config then
    self._track_config = _SP.TrackSystem.Config
  end
  if self._track_system == nil or nil == self._track_config then
    return
  end
  local event_value = self._track_config.Event_ID[event_key]
  if nil == event_value then
    _SP.Logger.LogError("SM_Common_CharacterTraining:ReportCharacterTraining: %s not found in TrackConfig.Event_ID", tostring(event_key))
    return
  end
  local category_value = self._track_config.CategoryType[category_key]
  if nil == category_value then
    _SP.Logger.LogError("SM_Common_CharacterTraining:ReportCharacterTraining: %s not found in TrackConfig.CategoryType", tostring(category_key))
    return
  end
  local sub_category_value = self._track_config.SubCategoryType[sub_category_key]
  if nil == sub_category_value then
    _SP.Logger.LogError("SM_Common_CharacterTraining:ReportCharacterTraining: %s not found in TrackConfig.SubCategoryType", tostring(sub_category_key))
    return
  end
  if type(event_data) ~= "table" then
    event_data = self._track_system:GetEventDataFromPool()
  end
  if nil == self._report_action_id then
    self._report_action_id = nil ~= self.HandleProxy and self.HandleProxy:GetTrackActionID() or self._track_system:UpdateActionID("CharacterTraining")
  end
  local character_id = self._data_system:GetCurrentCharacterTableID()
  local inst_id = self._data_system:GetCurrentCharacterInstID()
  event_data.character_system_mode = self._data_system:GetCurrentTrainingMode()
  event_data.action_id = self._report_action_id
  event_data.current_character_id = tostring(nil ~= character_id and math.tointeger(character_id) or 0)
  event_data.current_character_uid = tostring(nil ~= inst_id and math.tointeger(inst_id) or 0)
  _SP.Logger.LogWithGFrameNumber("SM_Common_CharacterTraining:ReportCharacterTraining: event: %s, category: %s, sub_category: %s, event_data: %s", tostring(event_value), tostring(category_value), tostring(sub_category_value), _SP.TableToString(event_data, 1))
  self._track_system:ActiveFunctionalTrack(event_value, category_value, sub_category_value, event_data)
end

return SM_Common_CharacterTraining
