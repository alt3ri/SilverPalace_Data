local s_CSM_CT_Data = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_CT_Data:OnConstruct()
  self._training_mode = _SP.DataManager.DataEnumTypeConfig.CharacterTrainingMode.Full
  self._training_tab = _SP.DataManager.DataEnumTypeConfig.CharacterTrainingTab.None
  self._training_func = _SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.None
  self._training_func_history = {}
  self._module_tab_map = {}
  self._tab_func_map = {}
  self._func_tab_map = {}
  self._character_data_map = {}
  self._const_character_data_map = _SP.SPUtil.MakeConst(self._character_data_map)
  self._character_data_list = {}
  self._const_character_data_list = _SP.SPUtil.MakeConst(self._character_data_list)
  self._team_data_list = {}
  self._previous_system_group = nil
  self._is_preview_max_level = false
  self._use_override_data = false
  self._override_id = nil
  self._presentation_override_aggregate_data_map = {}
  self._presentation_max_level_character_data_map = {}
  self._brief_desc_setting_changed_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._player_detail_data_module = self:GetOtherSubModule("PlayerDetailDataModule")
end

function s_CSM_CT_Data:OnSystemFunctionConstruct(Params, WaitingList)
  self:_ParseParamsFromSystemFunctionController(Params)
  self:_InitializeData()
  self:_InitializeTab()
end

function s_CSM_CT_Data:OnInitialize()
end

function s_CSM_CT_Data:OnUnInitialize()
  _SP.SPUtil.ResetTable(self._presentation_override_aggregate_data_map)
  _SP.SPUtil.ResetTable(self._presentation_max_level_character_data_map)
end

function s_CSM_CT_Data:_InitializeData()
  local mode_cfg = self:GetCurrentTrainingModeConfig()
  if nil == mode_cfg then
    return
  end
  if nil == mode_cfg.Tabs then
    _SP.Logger.LogWarn("s_CSM_CT_Data:_InitializeData: C_CharacterTrainingModeTable column Tabs is empty at row with ID = %s", mode_cfg.ID)
    return
  end
  local disabled_func_map = self.ParentSubModule:BorrowTempTable()
  if nil ~= mode_cfg.DisabledFunctions then
    for _, disabled_training_func in ipairs(mode_cfg.DisabledFunctions) do
      disabled_func_map[disabled_training_func] = true
    end
  end
  local global_tab = _SP.DataManager.DataEnumTypeConfig.CharacterTrainingTab.None
  local global_tab_cfg = self:GetTrainingTabConfig(global_tab, true)
  if nil ~= global_tab_cfg and nil ~= global_tab_cfg.Functions then
    for _, training_func in ipairs(global_tab_cfg.Functions) do
      if not disabled_func_map[training_func] then
        self._func_tab_map[training_func] = global_tab
      end
    end
  end
  local tab_cfg_list = self.ParentSubModule:BorrowTempTable()
  for _, training_tab in ipairs(mode_cfg.Tabs) do
    local tab_cfg = training_tab ~= global_tab and self:GetTrainingTabConfig(training_tab) or nil
    if nil ~= tab_cfg and nil ~= tab_cfg.SubModuleName and nil ~= tab_cfg.Functions and (nil == tab_cfg.SystemFunctionType or _SP.SystemFunctionController:IsSystemFunctionUnlock(tab_cfg.SystemFunctionType) and _SP.SystemFunctionController:IsSystemFunctionEnable(tab_cfg.SystemFunctionType)) then
      self._module_tab_map[tab_cfg.SubModuleName] = training_tab
      local func_cfg_map = self.ParentSubModule:BorrowTempTable()
      for _, training_func in ipairs(tab_cfg.Functions) do
        if not disabled_func_map[training_func] then
          func_cfg_map[training_func] = self:GetTrainingFuncConfig(training_func)
          if nil == self._func_tab_map[training_func] then
            self._func_tab_map[training_func] = training_tab
          else
            _SP.Logger.LogWarn("s_CSM_CT_Data:_InitializeData: Training function %s already belongs to tab %s and can't also belong to tab %s at the same time", self:GetTrainingFunctionName(training_func), self:GetTrainingTabName(self._func_tab_map[training_func]), self:GetTrainingTabName(training_tab))
          end
        end
      end
      if nil ~= next(func_cfg_map) then
        tab_cfg_list[#tab_cfg_list + 1] = tab_cfg
        self._tab_func_map[training_tab] = {tab_cfg = tab_cfg, func_cfg_map = func_cfg_map}
      else
        self.ParentSubModule:ReturnTempTable(func_cfg_map)
      end
    end
  end
  self.ParentSubModule:ReturnTempTable(disabled_func_map)
  _SP.SPUtil.SortByField(tab_cfg_list, "Order", true)
  for index, tab_cfg in ipairs(tab_cfg_list) do
    self._tab_func_map[tab_cfg.Tab].tab_index = index
  end
  if not self:IsValidTrainingTab(self._training_tab) then
    if self:IsValidTrainingFunction(mode_cfg.InitialFunction) then
      self._training_tab = self:GetTrainingTabByFunction(mode_cfg.InitialFunction)
      self._training_func = mode_cfg.InitialFunction
    else
      local found = false
      for _, tab_cfg in ipairs(tab_cfg_list) do
        local entry_training_func = self:GetTrainingTabEntryFunction(tab_cfg.Tab)
        if nil ~= entry_training_func then
          self._training_tab = tab_cfg.Tab
          self._training_func = entry_training_func
          found = true
          break
        end
      end
      if not found then
        _SP.Logger.LogWarn("s_CSM_CT_Data:_InitializeData: Can't find valid tab in mode %s", self:GetTrainingModeName(self._training_mode))
      end
    end
  elseif not self:IsValidTrainingFunction(self._training_func) then
    self._training_func = self:GetTrainingTabEntryFunction(self._training_tab)
    if nil == self._training_func then
      self._training_func = _SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.None
      _SP.Logger.LogWarn("s_CSM_CT_Data:_InitializeData: Can't find valid entry function in tab %s", self:GetTrainingTabName(self._training_tab))
    end
  end
  self.ParentSubModule:ReturnTempTable(tab_cfg_list)
  if nil == self._player_detail_data_module then
    _SP.Logger.LogError("s_CSM_CT_Data:_InitializeData: PlayerDetailData module not found")
    return
  end
  if #self._character_data_list < 1 then
    if nil ~= mode_cfg.DataSources then
      for _, data_source in ipairs(mode_cfg.DataSources) do
        local character_data_map = self._player_detail_data_module:GetCharacterDataMap(data_source)
        if nil ~= character_data_map then
          for _, character_data in pairs(character_data_map) do
            self._character_data_map[character_data.inst_id] = character_data
            self._character_data_list[#self._character_data_list + 1] = character_data
          end
        end
      end
    else
      local character_data_map = self._player_detail_data_module:GetCharacterDataMap()
      if nil ~= character_data_map then
        for _, character_data in pairs(character_data_map) do
          self._character_data_map[character_data.inst_id] = character_data
          self._character_data_list[#self._character_data_list + 1] = character_data
        end
      end
    end
    self:SortCharacterDataList(_SP.DataManager.DataEnumTypeConfig.CharacterSortType.Level, _SP.DataManager.DataEnumTypeConfig.CharacterSortOrder.Descending)
  end
  if nil == self._current_character_data then
    local RoleManagerModule = _SP.ModuleManager:GetSubModule("RoleManager")
    local current_character_inst_id = nil ~= RoleManagerModule and RoleManagerModule:GetCurrentCharacterInstID() or nil
    if nil ~= current_character_inst_id then
      self._current_character_data = self._character_data_map[current_character_inst_id]
    end
    if nil == self._current_character_data then
      self._current_character_data = self._character_data_list[1]
    end
  end
end

function s_CSM_CT_Data:_InitializeTab()
  local tab_cfg_list = self.ParentSubModule:BorrowTempTable()
  for _, tab_info in pairs(self._tab_func_map) do
    tab_cfg_list[#tab_cfg_list + 1] = tab_info.tab_cfg
  end
  if #tab_cfg_list > 0 then
    _SP.SPUtil.SortByField(tab_cfg_list, "Order", true)
    for _, tab_cfg in ipairs(tab_cfg_list) do
      self.ParentSubModule.TabManager:RegisterTabContent(self:GetTrainingTabName(tab_cfg.Tab), tab_cfg.SubModuleName, tab_cfg)
    end
    self.ParentSubModule.TabManager._context._keep_count = #tab_cfg_list
  else
    _SP.Logger.LogError("s_CSM_CT_Data:_InitializeTab: No tab found in mode %s")
  end
  self.ParentSubModule:ReturnTempTable(tab_cfg_list)
end

function s_CSM_CT_Data:_ParseParamsFromSystemFunctionController(params)
  self._previous_system_group = _SP.SystemFunctionController:GetAnotherSwitchingGroup("MainHUD_CharacterShow")
  if params.SwitcherParams ~= nil then
    self._training_mode = params.SwitcherParams.training_mode
    self._training_tab = params.SwitcherParams.training_tab
    self._training_func = params.SwitcherParams.training_func
    self._training_params = params.SwitcherParams.training_params
    self._current_character_data = params.SwitcherParams.current_character_data
    self._is_preview_max_level = not not params.SwitcherParams.is_preview_max_level
    self._use_override_data = not not params.SwitcherParams.use_override_data
    self._override_id = params.SwitcherParams.override_id
    _SP.SPUtil.ResetTable(self._training_func_history)
    _SP.SPUtil.ResetTable(self._character_data_map)
    _SP.SPUtil.ResetTable(self._character_data_list)
    _SP.CopyTable(params.SwitcherParams.training_func_history, self._training_func_history)
    _SP.CopyTable(params.SwitcherParams.character_data_map, self._character_data_map)
    _SP.CopyTable(params.SwitcherParams.character_data_list, self._character_data_list)
    for training_mode_name, _ in pairs(_SP.DataManager.DataEnumTypeConfig.CharacterTrainingMode) do
      local inner_params = params.ActiveParams[training_mode_name]
      if nil ~= inner_params then
        self:_CommonParseTeam(inner_params)
        break
      end
    end
    return
  end
  for training_mode_name, training_mode in pairs(_SP.DataManager.DataEnumTypeConfig.CharacterTrainingMode) do
    local inner_params = params.ActiveParams[training_mode_name]
    if nil ~= inner_params then
      self._training_mode = training_mode
      local parse_func_name = string.format("_ParseParams_%sMode", training_mode_name)
      local parse_func = self[parse_func_name]
      if nil ~= parse_func then
        parse_func(self, inner_params)
        break
      end
      _SP.Logger.LogError("s_CSM_CT_Data:_ParseParamsFromSystemFunctionController: s_CSM_CT_Data.%s not found", parse_func_name)
      break
    end
  end
end

function s_CSM_CT_Data:_CommonParseOverrideID(params)
  self._override_id = params.OverrideID
end

function s_CSM_CT_Data:_CommonParseTrainingFunction(params, index, default_training_func)
  local training_func = params.TrainingFunction
  if nil == training_func then
    if type(params.IntArgs) == "table" then
      training_func = params.IntArgs[index]
    end
    if nil == training_func then
      training_func = default_training_func
    end
  end
  if nil == training_func then
    return false
  end
  local C_CharacterTrainingTabTable = self:GetTrainingTabTable()
  if nil == C_CharacterTrainingTabTable then
    return false
  end
  for _, row in pairs(C_CharacterTrainingTabTable) do
    if nil ~= row.Functions then
      for _, tab_func in ipairs(row.Functions) do
        if tab_func == training_func then
          self._training_tab = row.Tab
          self._training_func = training_func
          return true
        end
      end
    end
  end
  return false
end

function s_CSM_CT_Data:_CommonParseCharacter(params, index, data_sources)
  if self._player_detail_data_module == nil then
    _SP.Logger.LogError("s_CSM_CT_Data:_CommonParseCharacter: PlayerDetailData module not found")
    return false
  end
  local inst_id = params.InstID
  local character_id = params.CharacterID
  if nil == character_id and type(params.IntArgs) == "table" then
    character_id = params.IntArgs[index]
  end
  local RoleManagerModule = _SP.ModuleManager:GetSubModule("RoleManager")
  local current_character_inst_id = nil ~= RoleManagerModule and RoleManagerModule:GetCurrentCharacterInstID() or nil
  local current_character_data
  if nil ~= data_sources then
    for _, data_source in ipairs(data_sources) do
      local character_data_map = self._player_detail_data_module:GetCharacterDataMap(data_source)
      if nil ~= character_data_map then
        for _, character_data in pairs(character_data_map) do
          if character_data.inst_id == inst_id or character_data.character_id == character_id then
            self._current_character_data = character_data
            return true
          elseif character_data.inst_id == current_character_inst_id then
            current_character_data = character_data
          end
        end
      end
    end
  else
    local character_data_map = self._player_detail_data_module:GetCharacterDataMap()
    if nil ~= character_data_map then
      for _, character_data in pairs(character_data_map) do
        if character_data.inst_id == inst_id or character_data.character_id == character_id then
          self._current_character_data = character_data
          return true
        elseif character_data.inst_id == current_character_inst_id then
          current_character_data = character_data
        end
      end
    end
  end
  self._current_character_data = current_character_data
  return nil ~= current_character_data
end

function s_CSM_CT_Data:_CommonParseTeam(params, index_team_type, index_team_id)
  if self._player_detail_data_module == nil then
    _SP.Logger.LogError("s_CSM_CT_Data:_CommonParseTeam: PlayerDetailData module not found")
    return false
  end
  local team_type = params.TeamType
  if nil == team_type and nil ~= index_team_type and type(params.IntArgs) == "table" then
    team_type = params.IntArgs[index_team_type]
  end
  if nil == team_type then
    team_type = _SP.MsgEnum.EnmTmpTeamType.ENM_TMP_TEAM_TYPE_NONE
  end
  local team_id_list = params.TeamIDList
  if nil ~= team_id_list then
    local team_data_map = self._player_detail_data_module:GetTeamByTypeAndID(team_type, team_id_list)
    if nil ~= team_data_map then
      for _, team_data in pairs(team_data_map) do
        self._team_data_list[#self._team_data_list + 1] = team_data
      end
    end
  else
    local team_id = params.TeamID
    if nil == team_id and nil ~= index_team_id and type(params.IntArgs) == "table" then
      team_id = params.IntArgs[index_team_id]
    end
    if nil ~= team_id then
      team_id_list = self.ParentSubModule:BorrowTempTable()
      team_id_list[1] = team_id
      local team_data_map = self._player_detail_data_module:GetTeamByTypeAndID(team_type, team_id_list)
      if nil ~= team_data_map then
        for _, team_data in pairs(team_data_map) do
          self._team_data_list[#self._team_data_list + 1] = team_data
        end
      end
      self.ParentSubModule:ReturnTempTable(team_id_list)
      team_id_list = nil
    end
  end
  if #self._team_data_list < 1 then
    team_id_list = self.ParentSubModule:BorrowTempTable()
    local team_data_map = self._player_detail_data_module:GetCurrentTeamData()
    if nil ~= team_data_map then
      for _, team_data in pairs(team_data_map) do
        self._team_data_list[#self._team_data_list + 1] = team_data
      end
    end
    self.ParentSubModule:ReturnTempTable(team_id_list)
    team_id_list = nil
  end
  return #self._team_data_list > 0
end

function s_CSM_CT_Data:_ParseParams_FullMode(params)
  self:_CommonParseOverrideID(params)
  local mode_cfg = self:GetCurrentTrainingModeConfig()
  if nil == mode_cfg then
    return
  end
  if self:_CommonParseTrainingFunction(params, 2, mode_cfg.InitialFunction) then
    self:_CommonParseCharacter(params, 1, mode_cfg.DataSources)
    self:_CommonParseTeam(params)
    self:SetCurrentTrainingParams(params.TrainingParams)
  else
    _SP.Logger.LogError("s_CSM_CT_Data:_ParseParams_FullMode: Parse training function failed")
  end
end

function s_CSM_CT_Data:_ParseParams_TeamMode(params)
  self:_CommonParseOverrideID(params)
  if self._player_detail_data_module == nil then
    _SP.Logger.LogError("s_CSM_CT_Data:_ParseParams_TeamMode: PlayerDetailData module not found")
    self._training_mode = _SP.DataManager.DataEnumTypeConfig.CharacterTrainingMode.Full
    return
  end
  if not self:_CommonParseTeam(params, 1, 2) then
    _SP.Logger.LogError("s_CSM_CT_Data:_ParseParams_TeamMode: Parse team failed")
    self._training_mode = _SP.DataManager.DataEnumTypeConfig.CharacterTrainingMode.Full
    return
  end
  local mode_cfg = self:GetCurrentTrainingModeConfig()
  if nil == mode_cfg then
    self._training_mode = _SP.DataManager.DataEnumTypeConfig.CharacterTrainingMode.Full
    return
  end
  if not self:_CommonParseTrainingFunction(params, 4, mode_cfg.InitialFunction) then
    _SP.Logger.LogError("s_CSM_CT_Data:_ParseParams_TeamMode: Parse training function failed")
    self._training_mode = _SP.DataManager.DataEnumTypeConfig.CharacterTrainingMode.Full
    return
  end
  for _, team_data in ipairs(self._team_data_list) do
    for _, inst_id in ipairs(team_data.characters) do
      local character_data = self._player_detail_data_module:GetCharacterData(inst_id)
      if nil ~= character_data then
        self._character_data_map[inst_id] = character_data
        self._character_data_list[#self._character_data_list + 1] = character_data
      end
    end
  end
  if #self._character_data_list < 1 then
    _SP.Logger.LogError("s_CSM_CT_Data:_ParseParams_TeamMode: No character data found !")
    self._training_mode = _SP.DataManager.DataEnumTypeConfig.CharacterTrainingMode.Full
    self._training_tab = _SP.DataManager.DataEnumTypeConfig.CharacterTrainingTab.None
    self._training_func = _SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.None
    return
  end
  local inst_id = params.InstID
  local character_id = params.CharacterID
  if nil == character_id and type(params.IntArgs) == "table" then
    character_id = params.IntArgs[3]
  end
  if nil ~= inst_id or nil ~= character_id then
    for _, character_data in pairs(self._character_data_map) do
      if character_data.inst_id == inst_id or character_data.character_id == character_id then
        self._current_character_data = character_data
        break
      end
    end
  else
    self._current_character_data = self._character_data_list[params.CharacterIndex or 1]
  end
  self:SetCurrentTrainingParams(params.TrainingParams)
end

function s_CSM_CT_Data:_ParseParams_ServerMode(params)
  self:_CommonParseOverrideID(params)
  local mode_cfg = self:GetCurrentTrainingModeConfig()
  if nil == mode_cfg then
    self._training_mode = _SP.DataManager.DataEnumTypeConfig.CharacterTrainingMode.Full
    return
  end
  if self:_CommonParseTrainingFunction(params, 2, mode_cfg.InitialFunction) then
    self:_CommonParseCharacter(params, 1, mode_cfg.DataSources)
    self:_CommonParseTeam(params)
    self:SetCurrentTrainingParams(params.TrainingParams)
  else
    _SP.Logger.LogError("s_CSM_CT_Data:_ParseParams_ServerMode: Parse training function failed")
    self._training_mode = _SP.DataManager.DataEnumTypeConfig.CharacterTrainingMode.Full
  end
end

function s_CSM_CT_Data:_ParseParams_PreviewMode(params)
  if self._player_detail_data_module == nil then
    _SP.Logger.LogError("s_CSM_CT_Data:_ParseParams_PreviewMode: PlayerDetailData module not found")
    self._training_mode = _SP.DataManager.DataEnumTypeConfig.CharacterTrainingMode.Full
    return
  end
  local mode_cfg = self:GetCurrentTrainingModeConfig()
  if nil == mode_cfg then
    self._training_mode = _SP.DataManager.DataEnumTypeConfig.CharacterTrainingMode.Full
    return
  end
  local character_id = params.CharacterID
  if nil == character_id and type(params.IntArgs) == "table" then
    character_id = params.IntArgs[1]
  end
  if type(character_id) ~= "number" then
    _SP.Logger.LogError("s_CSM_CT_Data:_ParseParams_PreviewMode: CharacterID required !")
    self._training_mode = _SP.DataManager.DataEnumTypeConfig.CharacterTrainingMode.Full
    return
  end
  if "table" == type(params.CharacterIDList) then
    local found = false
    for _, _character_id in ipairs(params.CharacterIDList) do
      if character_id == _character_id then
        found = true
        break
      end
    end
    if not found then
      _SP.Logger.LogError("s_CSM_CT_Data:_ParseParams_PreviewMode: CharacterID %s not found in CharacterIDList !", tostring(character_id))
      self._training_mode = _SP.DataManager.DataEnumTypeConfig.CharacterTrainingMode.Full
      return
    end
  end
  self._current_character_data = self._player_detail_data_module:GetCharacterData(character_id, _SP.DataManager.DataEnumTypeConfig.CharacterDataSource.Preview)
  if nil == self._current_character_data then
    self._training_mode = _SP.DataManager.DataEnumTypeConfig.CharacterTrainingMode.Full
    return
  end
  if "table" == type(params.CharacterIDList) then
    for _, _character_id in ipairs(params.CharacterIDList) do
      local character_data = self._player_detail_data_module:GetCharacterData(_character_id, _SP.DataManager.DataEnumTypeConfig.CharacterDataSource.Preview)
      if nil ~= character_data then
        self._character_data_map[character_data.inst_id] = character_data
        self._character_data_list[#self._character_data_list + 1] = character_data
      end
    end
  else
    self._character_data_map[self._current_character_data.inst_id] = self._current_character_data
    self._character_data_list[#self._character_data_list + 1] = self._current_character_data
  end
  self:SetCurrentTrainingParams(params.TrainingParams)
end

function s_CSM_CT_Data:_ParseParams_TrialMode(params)
  local mode_cfg = self:GetCurrentTrainingModeConfig()
  if nil == mode_cfg then
    self._training_mode = _SP.DataManager.DataEnumTypeConfig.CharacterTrainingMode.Full
    return
  end
  if self:_CommonParseTrainingFunction(params, 2, mode_cfg.InitialFunction) then
    self:_CommonParseCharacter(params, 1, mode_cfg.DataSources)
    self:_CommonParseTeam(params)
    self:SetCurrentTrainingParams(params.TrainingParams)
  else
    _SP.Logger.LogError("s_CSM_CT_Data:_ParseParams_TrialMode: Parse training function failed")
    self._training_mode = _SP.DataManager.DataEnumTypeConfig.CharacterTrainingMode.Full
  end
end

function s_CSM_CT_Data:_ParseParams_CustomMode(params)
  self:_CommonParseOverrideID(params)
  if self._player_detail_data_module == nil then
    _SP.Logger.LogError("s_CSM_CT_Data:_ParseParams_CustomMode: PlayerDetailData module not found")
    self._training_mode = _SP.DataManager.DataEnumTypeConfig.CharacterTrainingMode.Full
    return
  end
  local mode_cfg = self:GetCurrentTrainingModeConfig()
  if nil == mode_cfg then
    self._training_mode = _SP.DataManager.DataEnumTypeConfig.CharacterTrainingMode.Full
    return
  end
  local inst_id_list = params.InstIDList
  if type(inst_id_list) ~= "table" then
    _SP.Logger.LogError("s_CSM_CT_Data:_ParseParams_CustomMode: InstIDList required !")
    self._training_mode = _SP.DataManager.DataEnumTypeConfig.CharacterTrainingMode.Full
    return
  end
  if #inst_id_list < 1 then
    _SP.Logger.LogError("s_CSM_CT_Data:_ParseParams_CustomMode: InstIDList can't be empty !")
    self._training_mode = _SP.DataManager.DataEnumTypeConfig.CharacterTrainingMode.Full
    return
  end
  local cur_inst_id = params.InstID
  if nil ~= cur_inst_id then
    local found = false
    for _, inst_id in ipairs(inst_id_list) do
      if cur_inst_id == inst_id then
        found = true
        break
      end
    end
    if not found then
      _SP.Logger.LogError("s_CSM_CT_Data:_ParseParams_CustomMode: InstID %s not found in InstIDList !", tostring(cur_inst_id))
      self._training_mode = _SP.DataManager.DataEnumTypeConfig.CharacterTrainingMode.Full
      return
    end
  else
    cur_inst_id = inst_id_list[params.Index or 1]
  end
  if not self:_CommonParseTrainingFunction(params, -1, mode_cfg.InitialFunction) then
    _SP.Logger.LogError("s_CSM_CT_Data:_ParseParams_CustomMode: Parse training function failed")
    self._training_mode = _SP.DataManager.DataEnumTypeConfig.CharacterTrainingMode.Full
    return
  end
  for _, inst_id in ipairs(inst_id_list) do
    local character_data = self._player_detail_data_module:GetCharacterData(inst_id)
    if nil ~= character_data then
      self._character_data_map[inst_id] = character_data
      self._character_data_list[#self._character_data_list + 1] = character_data
    end
  end
  if #self._character_data_list < 1 then
    _SP.Logger.LogError("s_CSM_CT_Data:_ParseParams_CustomMode: No character data found !")
    self._training_mode = _SP.DataManager.DataEnumTypeConfig.CharacterTrainingMode.Full
    self._training_tab = _SP.DataManager.DataEnumTypeConfig.CharacterTrainingTab.None
    self._training_func = _SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.None
    return
  end
  self._current_character_data = self._character_data_map[cur_inst_id]
  self:_CommonParseTeam(params)
  self:SetCurrentTrainingParams(params.TrainingParams)
end

function s_CSM_CT_Data:_ParseParams_MotiveMode(params)
  local mode_cfg = self:GetCurrentTrainingModeConfig()
  if nil == mode_cfg then
    self._training_mode = _SP.DataManager.DataEnumTypeConfig.CharacterTrainingMode.Full
    return
  end
  if type(params.MotiveUID) ~= "number" then
    self._training_mode = _SP.DataManager.DataEnumTypeConfig.CharacterTrainingMode.Full
    return
  end
  self:SetCurrentTrainingParams(params.MotiveUID)
end

function s_CSM_CT_Data:_ParseParams_EquipmentMode(params)
  local mode_cfg = self:GetCurrentTrainingModeConfig()
  if nil == mode_cfg then
    self._training_mode = _SP.DataManager.DataEnumTypeConfig.CharacterTrainingMode.Full
    return
  end
  if type(params.EquipmentUID) ~= "number" then
    self._training_mode = _SP.DataManager.DataEnumTypeConfig.CharacterTrainingMode.Full
    return
  end
  self:SetCurrentTrainingParams(params.EquipmentUID)
end

function s_CSM_CT_Data:GetModuleProxy(sub_module_name)
  if "PlayerDetailDataModule" ~= sub_module_name then
    return nil
  end
  if self._player_detail_data_proxy == nil then
    local proxy_class = require("Module/CommonSubModule/SubModule_CharacterTraining/ModuleProxy/SM_Common_PlayerDetailData_Proxy")
    self._player_detail_data_proxy = proxy_class.New(self)
  end
  return self._player_detail_data_proxy
end

function s_CSM_CT_Data:GetTrainingModeTable(try)
  if self._training_mode_table == nil then
    self._training_mode_table = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CharacterTrainingModeTable)
    if self._training_mode_table == nil and not try then
      _SP.Logger.LogCfgError("C_CharacterTrainingModeTable", nil, nil, "s_CSM_CT_Data:GetTrainingModeTable: C_CharacterTrainingModeTable not found !")
    end
  end
  return self._training_mode_table
end

function s_CSM_CT_Data:GetTrainingModeConfig(training_mode, try)
  local training_mode_table = self:GetTrainingModeTable(try)
  if nil == training_mode_table then
    return nil
  end
  for _, row in pairs(training_mode_table) do
    if row.Mode == training_mode then
      return row
    end
  end
  if not try then
    _SP.Logger.LogWarn("s_CSM_CT_Data:GetTrainingModeConfig: C_CharacterTrainingModeTable row not found by Mode = %s", tostring(training_mode))
  end
  return nil
end

function s_CSM_CT_Data:GetCurrentTrainingModeConfig()
  return self:GetTrainingModeConfig(self._training_mode)
end

function s_CSM_CT_Data:GetTrainingTabTable(try)
  if self._training_tab_table == nil then
    self._training_tab_table = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CharacterTrainingTabTable)
    if self._training_tab_table == nil and not try then
      _SP.Logger.LogCfgError("C_CharacterTrainingTabTable", nil, nil, "s_CSM_CT_Data:GetTrainingTabTable: C_CharacterTrainingTabTable not found !")
    end
  end
  return self._training_tab_table
end

function s_CSM_CT_Data:GetTrainingTabConfig(training_tab, try)
  if self._tab_func_map[training_tab] ~= nil then
    return self._tab_func_map[training_tab].tab_cfg
  end
  local training_tab_table = self:GetTrainingTabTable(try)
  if nil == training_tab_table then
    return nil
  end
  for _, row in pairs(training_tab_table) do
    if row.Tab == training_tab then
      return row
    end
  end
  if not try then
    _SP.Logger.LogWarn("s_CSM_CT_Data:GetTrainingTabConfig: C_CharacterTrainingTabTable row not found by Tab = %s", tostring(training_tab))
  end
  return nil
end

function s_CSM_CT_Data:GetCurrentTrainingTabConfig()
  return self:GetTrainingTabConfig(self._training_tab)
end

function s_CSM_CT_Data:GetTrainingTabConfigList(out_tab_cfg_list)
  if type(out_tab_cfg_list) ~= "table" then
    out_tab_cfg_list = {}
  end
  local training_tab_table = self:GetTrainingTabTable()
  if nil == training_tab_table then
    return out_tab_cfg_list
  end
  for _, row in pairs(training_tab_table) do
    out_tab_cfg_list[#out_tab_cfg_list + 1] = row
  end
  _SP.SPUtil.SortByField(out_tab_cfg_list, "Order", true)
  return out_tab_cfg_list
end

function s_CSM_CT_Data:GetCurrentTrainingTabConfigList(out_tab_cfg_list)
  if type(out_tab_cfg_list) ~= "table" then
    out_tab_cfg_list = {}
  end
  for _, tab_info in pairs(self._tab_func_map) do
    out_tab_cfg_list[#out_tab_cfg_list + 1] = tab_info.tab_cfg
  end
  _SP.SPUtil.SortByField(out_tab_cfg_list, "Order", true)
  return out_tab_cfg_list
end

function s_CSM_CT_Data:GetTrainingTabBySubModuleName(sub_module_name, try)
  local training_tab = self._module_tab_map[sub_module_name]
  if nil == training_tab and not try then
    _SP.Logger.LogWarn("s_CSM_CT_Data:GetTrainingTabBySubModuleName: Can't find tab by sub module name %s", tostring(sub_module_name))
  end
  return training_tab
end

function s_CSM_CT_Data:GetTrainingTabByIndex(index, try)
  for training_tab, tab_info in pairs(self._tab_func_map) do
    if tab_info.tab_index == index then
      return training_tab
    end
  end
  if not try then
    _SP.Logger.LogWarn("s_CSM_CT_Data:GetTrainingTabByIndex: Can't find tab by index %s", tostring(index))
  end
  return nil
end

function s_CSM_CT_Data:GetTrainingTabByFunction(training_func, try)
  local training_tab = self._func_tab_map[training_func]
  if training_tab == _SP.DataManager.DataEnumTypeConfig.CharacterTrainingTab.None then
    training_tab = self._training_tab
  end
  if nil == training_tab and not try then
    _SP.Logger.LogWarn("s_CSM_CT_Data:GetTrainingTabByFunction: Can't find tab by training function %s", self:GetTrainingFunctionName(training_func))
  end
  return training_tab
end

function s_CSM_CT_Data:GetTrainingFuncTable(try)
  if self._training_func_table == nil then
    self._training_func_table = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CharacterTrainingFuncTable)
    if self._training_func_table == nil and not try then
      _SP.Logger.LogCfgError("C_CharacterTrainingFuncTable", nil, nil, "s_CSM_CT_Data:GetTrainingFuncTable: C_CharacterTrainingFuncTable not found !")
    end
  end
  return self._training_func_table
end

function s_CSM_CT_Data:GetTrainingFuncConfig(training_func, try)
  local training_func_table = self:GetTrainingFuncTable(try)
  if nil == training_func_table then
    return nil
  end
  for _, row in pairs(training_func_table) do
    if row.Function == training_func then
      return row
    end
  end
  if not try then
    _SP.Logger.LogWarn("s_CSM_CT_Data:GetTrainingFuncConfig: C_CharacterTrainingFuncTable row not found by Function = %s", tostring(training_func))
  end
  return nil
end

function s_CSM_CT_Data:GetCurrentTrainingFuncConfig()
  return self:GetTrainingFuncConfig(self._training_func)
end

function s_CSM_CT_Data:GetTrainingFuncConfigMapByTab(training_tab, try)
  local tab_info = self._tab_func_map[training_tab]
  if nil == tab_info and not try then
    _SP.Logger.LogWarn("s_CSM_CT_Data:GetTrainingFuncConfigMapByTab: Tab %s not found in current mode %s", self:GetTrainingTabName(training_tab), self:GetTrainingModeName(self._training_mode))
  end
  return nil ~= tab_info and tab_info.func_cfg_map or nil
end

function s_CSM_CT_Data:GetSwitchCharacterSequenceTable(try)
  if self._switch_character_sequence_table == nil then
    self._switch_character_sequence_table = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SwitchCharacterSequenceTable)
    if self._switch_character_sequence_table == nil and not try then
      _SP.Logger.LogCfgError("C_SwitchCharacterSequenceTable", nil, nil, "s_CSM_CT_Data:GetSwitchCharacterSequenceTable: C_SwitchCharacterSequenceTable not found !")
    end
  end
  return self._switch_character_sequence_table
end

function s_CSM_CT_Data:GetSwitchFunctionSequenceTable(try)
  if self._switch_function_sequence_table == nil then
    self._switch_function_sequence_table = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SwitchFunctionSequenceTable)
    if self._switch_function_sequence_table == nil and not try then
      _SP.Logger.LogCfgError("C_SwitchFunctionSequenceTable", nil, nil, "s_CSM_CT_Data:GetSwitchFunctionSequenceTable: C_SwitchFunctionSequenceTable not found !")
    end
  end
  return self._switch_function_sequence_table
end

function s_CSM_CT_Data:GetConstConfig(key, try)
  local value = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_CharacterTrainingConstConfig, key)
  if nil == value and not try then
    _SP.Logger.LogCfgError("C_CharacterTrainingConstConfig", key, nil, "s_CSM_CT_Data:GetConstConfig: C_CharacterTrainingConstConfig row not found by Key = %s", tostring(key))
  end
  return value
end

function s_CSM_CT_Data:GetMainFrameWidgetName()
  if self._main_frame_widget_name == nil then
    self._main_frame_widget_name = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_CharacterTrainingConstConfig, "MainFrameWidgetName")
    if self._main_frame_widget_name == nil then
      _SP.Logger.LogCfgError("C_CharacterTrainingConstConfig", "MainFrameWidgetName", nil, "s_CSM_CT_Data:GetMainFrameWidgetName: Invalid const MainFrameWidgetName in C_CharacterTrainingConstConfig")
    end
  end
  return self._main_frame_widget_name
end

function s_CSM_CT_Data:GetSwitchFunctionCooldown()
  if self._switch_function_cooldown == nil then
    self._switch_function_cooldown = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_CharacterTrainingConstConfig, "SwitchFunctionCooldown"))
    if self._switch_function_cooldown == nil then
      self._switch_function_cooldown = 0
      _SP.Logger.LogCfgError("C_CharacterTrainingConstConfig", "SwitchFunctionCooldown", nil, "s_CSM_CT_Data:GetSwitchFunctionCooldown: Invalid const SwitchFunctionCooldown in C_CharacterTrainingConstConfig")
    end
  end
  return self._switch_function_cooldown
end

function s_CSM_CT_Data:GetHeadIconPathBase()
  if self._head_icon_path_base == nil then
    self._head_icon_path_base = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_CharacterTrainingConstConfig, "HeadIconPathBase")
    if self._head_icon_path_base == nil then
      _SP.Logger.LogCfgError("C_CharacterTrainingConstConfig", "HeadIconPathBase", nil, "s_CSM_CT_Data:GetHeadIconPathBase: Invalid const HeadIconPathBase in C_CharacterTrainingConstConfig")
    end
  end
  return self._head_icon_path_base
end

function s_CSM_CT_Data:GetHeadTeamIconPathBase()
  if self._head_team_icon_path_base == nil then
    self._head_team_icon_path_base = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_CharacterTrainingConstConfig, "HeadTeamIconPathBase")
    if self._head_team_icon_path_base == nil then
      _SP.Logger.LogCfgError("C_CharacterTrainingConstConfig", "HeadTeamIconPathBase", nil, "s_CSM_CT_Data:GetHeadTeamIconPathBase: Invalid const HeadTeamIconPathBase in C_CharacterTrainingConstConfig")
    end
  end
  return self._head_team_icon_path_base
end

function s_CSM_CT_Data:GetCurrentTrainingMode()
  return self._training_mode
end

function s_CSM_CT_Data:GetTrainingModeName(training_mode)
  return _SP.FindValueKeyInTbl(_SP.DataManager.DataEnumTypeConfig.CharacterTrainingMode, training_mode) or string.format("UnknownTrainingMode(%s)", tostring(training_mode))
end

function s_CSM_CT_Data:GetCurrentTrainingTab()
  return self._training_tab
end

function s_CSM_CT_Data:GetTrainingTabName(training_tab)
  return _SP.FindValueKeyInTbl(_SP.DataManager.DataEnumTypeConfig.CharacterTrainingTab, training_tab) or string.format("UnknownTrainingTab(%s)", tostring(training_tab))
end

function s_CSM_CT_Data:IsValidTrainingTab(training_tab)
  if training_tab == _SP.DataManager.DataEnumTypeConfig.CharacterTrainingTab.None or self._tab_func_map[training_tab] == nil then
    return false
  end
  local tab_cfg = self:GetTrainingTabConfig(training_tab, true)
  if nil == tab_cfg then
    return false
  end
  return nil == tab_cfg.SystemFunctionType or _SP.SystemFunctionController:IsSystemFunctionUnlock(tab_cfg.SystemFunctionType) and _SP.SystemFunctionController:IsSystemFunctionEnable(tab_cfg.SystemFunctionType)
end

function s_CSM_CT_Data:GetTrainingTabIndex(training_tab)
  local tab_info = self._tab_func_map[training_tab]
  return nil ~= tab_info and tab_info.tab_index or nil
end

function s_CSM_CT_Data:GetTrainingTabContent(training_tab, try)
  return self.ParentSubModule.TabManager:GetTabContent(self:GetTrainingTabName(training_tab), try)
end

function s_CSM_CT_Data:GetTrainingTabContentBySubModule(sub_module, try)
  local tab_content_list = self.ParentSubModule.TabManager:GetTabContentList()
  for _, tab_content in ipairs(tab_content_list) do
    if tab_content.ContentModule == sub_module then
      return tab_content
    end
  end
  if not try then
    _SP.Logger.LogWarn("s_CSM_CT_Data:GetTrainingTabContentBySubModule: Tab not found by sub module %s", nil ~= sub_module and sub_module.SubModulePath or "nil")
  end
  return nil
end

function s_CSM_CT_Data:IsTrainingTabCanSwitch(training_tab, log)
  if not self:IsValidTrainingTab(training_tab) then
    if log then
      _SP.Logger.LogWarn("s_CSM_CT_Data:IsTrainingTabCanSwitch: Invalid training tab: %s", self:GetTrainingTabName(training_tab))
    end
    return false
  end
  return self.ParentSubModule.TabManager:IsTabCanSwitch(self:GetTrainingTabName(training_tab), log)
end

function s_CSM_CT_Data:IsTrainingTabLoaded(training_tab)
  return self.ParentSubModule.TabManager:IsTabLoaded(self:GetTrainingTabName(training_tab))
end

function s_CSM_CT_Data:GetTrainingTabModule(training_tab)
  return self.ParentSubModule.TabManager:GetTabModule(self:GetTrainingTabName(training_tab))
end

function s_CSM_CT_Data:GetTrainingTabEntryFunction(training_tab, try)
  local tab_cfg = self:GetTrainingTabConfig(training_tab, try)
  if nil == tab_cfg then
    return nil
  end
  if nil == tab_cfg.EntryFunction and not try then
    _SP.Logger.LogWarn("s_CSM_CT_Data:GetTrainingTabEntryFunction: C_CharacterTrainingTabTable column EntryFunction is empty at row with ID = %s", tab_cfg.ID)
  end
  return tab_cfg.EntryFunction
end

function s_CSM_CT_Data:GetTrainingTabSlot(training_tab, try)
  local tab_cfg = self:GetTrainingTabConfig(training_tab, try)
  if nil == tab_cfg then
    return nil
  end
  if nil == tab_cfg.Slot and not try then
    _SP.Logger.LogCfgError("C_CharacterTrainingTabTable", "Slot", nil, "s_CSM_CT_Data:GetTrainingTabSlot: Slot is empty")
  end
  return tab_cfg.Slot
end

function s_CSM_CT_Data:GetTrainingContentSlot(controller)
  if nil == controller or nil == controller.ParentSubModule then
    return nil
  end
  local training_tab = self:GetTrainingTabBySubModuleName(controller.ParentSubModule.SubModuleName, true)
  local slot_name = nil ~= training_tab and self:GetTrainingTabSlot(training_tab, true) or nil
  if nil == slot_name then
    _SP.Logger.LogCfgError("C_CharacterTrainingTabTable", "Slot", nil, "s_CSM_CT_Data:GetTrainingContentSlot: Slot not found for sub module = %s", tostring(controller.ParentSubModule.SubModuleName))
    return nil
  end
  local main_frame_widget_name = self:GetMainFrameWidgetName()
  local main_frame_controller = nil ~= self.ParentSubModule.ViewModel and nil ~= main_frame_widget_name and self.ParentSubModule.ViewModel:GetWidgetLuaObject(main_frame_widget_name) or nil
  local main_frame_widget = nil ~= main_frame_controller and main_frame_controller.WidgetBP or nil
  local slot_widget = nil ~= main_frame_widget and main_frame_widget[slot_name] or nil
  if nil == slot_widget then
    _SP.Logger.LogCfgError("C_CharacterTrainingTabTable", "Slot", slot_name, "s_CSM_CT_Data:GetTrainingContentSlot: Slot widget not found on MainFrameWidget")
  end
  return slot_widget, training_tab, main_frame_controller
end

function s_CSM_CT_Data:SetTrainingContentSlotZOrder(target_training_tab)
  local main_frame_widget_name = self:GetMainFrameWidgetName()
  local main_frame_controller = self.ParentSubModule.ViewModel ~= nil and nil ~= main_frame_widget_name and self.ParentSubModule.ViewModel:GetWidgetLuaObject(main_frame_widget_name) or nil
  local main_frame_widget = nil ~= main_frame_controller and main_frame_controller.WidgetBP or nil
  if nil == main_frame_widget then
    return
  end
  local tab_cfg_list = self.ParentSubModule:BorrowTempTable()
  self:GetCurrentTrainingTabConfigList(tab_cfg_list)
  for _, tab_cfg in ipairs(tab_cfg_list) do
    local slot_widget = nil ~= tab_cfg.Slot and main_frame_widget[tab_cfg.Slot] or nil
    local canvas_slot = nil ~= slot_widget and slot_widget.Slot or nil
    if nil ~= canvas_slot and type(canvas_slot.SetZOrder) == "function" then
      canvas_slot:SetZOrder(tab_cfg.Tab == target_training_tab and 1 or 0)
    end
  end
  self.ParentSubModule:ReturnTempTable(tab_cfg_list)
end

function s_CSM_CT_Data:GetCurrentTrainingFunction()
  return self._training_func
end

function s_CSM_CT_Data:IsCurrentRootTrainingFunction()
  if #self._training_func_history < 1 then
    return true
  end
  local training_tab_cfg = self:GetCurrentTrainingTabConfig()
  return nil ~= training_tab_cfg and training_tab_cfg.EntryFunction == self._training_func
end

function s_CSM_CT_Data:GetLastTrainingFunction()
  return self._training_func_history[#self._training_func_history] or _SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.None
end

function s_CSM_CT_Data:GetTrainingFunctionHistory()
  return _SP.SPUtil.MakeConst(self._training_func_history)
end

function s_CSM_CT_Data:SetCurrentTrainingFunction(training_func)
  if not self:IsValidTrainingFunction(training_func) then
    _SP.Logger.LogWarn("s_CSM_CT_Data:SetCurrentTrainingFunction: Training function = %s is invalid", self:GetTrainingFunctionName(training_func))
    return false
  end
  if self._training_func == training_func then
    return false
  end
  local training_tab = self:GetTrainingTabByFunction(training_func)
  if nil == training_tab then
    return false
  end
  local existing_index
  for i = #self._training_func_history, 1, -1 do
    if self._training_func_history[i] == training_func then
      existing_index = i
      break
    end
  end
  if nil ~= existing_index then
    for i = #self._training_func_history, existing_index, -1 do
      self._training_func_history[i] = nil
    end
  else
    self._training_func_history[#self._training_func_history + 1] = self._training_func
  end
  self._training_tab = training_tab
  self._training_func = training_func
  return true
end

function s_CSM_CT_Data:GetTrainingFunctionName(training_func)
  return _SP.FindValueKeyInTbl(_SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction, training_func) or string.format("UnknownTrainingFunction(%s)", tostring(training_func))
end

function s_CSM_CT_Data:IsValidTrainingFunction(training_func)
  if self._func_tab_map[training_func] == nil then
    return false
  end
  local func_cfg = self:GetTrainingFuncConfig(training_func, true)
  if nil == func_cfg then
    return false
  end
  return nil == func_cfg.SystemFunctionType or _SP.SystemFunctionController:IsSystemFunctionUnlock(func_cfg.SystemFunctionType) and _SP.SystemFunctionController:IsSystemFunctionEnable(func_cfg.SystemFunctionType)
end

function s_CSM_CT_Data:GetCurrentTrainingParams()
  return self._training_params
end

function s_CSM_CT_Data:SetCurrentTrainingParams(training_params)
  self._training_params = training_params
end

function s_CSM_CT_Data:GetCharacterDataMap()
  return self._const_character_data_map
end

function s_CSM_CT_Data:GetCharacterData(inst_id)
  return self._character_data_map[inst_id]
end

function s_CSM_CT_Data:GetCharacterTableID(inst_id)
  local character_data = self._character_data_map[inst_id]
  return nil ~= character_data and character_data.character_id or nil
end

function s_CSM_CT_Data:GetCharacterDataList(out_character_data_list)
  if nil ~= out_character_data_list then
    _SP.SPUtil.MergeTable(out_character_data_list, self._character_data_list)
    return out_character_data_list
  end
  return self._const_character_data_list
end

function s_CSM_CT_Data:SortCharacterDataList(sort_type, sort_order, character_data_list)
  if self._player_detail_data_module == nil then
    _SP.Logger.LogError("s_CSM_CT_Data:SortCharacterDataList: PlayerDetailData module not found")
    return
  end
  if nil == character_data_list then
    character_data_list = self._character_data_list
  end
  self._player_detail_data_module:SetCharacterSortData(_SP.DataManager.DataEnumTypeConfig.CharacterEntryType.Character, sort_type, sort_order)
  local team_id_list = self.ParentSubModule:GetTeamIDList()
  local team_type = self:GetTeamType()
  local sorter
  if nil ~= team_id_list and nil ~= team_type then
    sorter = self._player_detail_data_module:MakeCharacterSorter_TmpTeam(_SP.DataManager.DataEnumTypeConfig.CharacterEntryType.Character, team_id_list, team_type)
  else
    sorter = self._player_detail_data_module:MakeCharacterSorter(_SP.DataManager.DataEnumTypeConfig.CharacterEntryType.Character, math.huge)
  end
  table.sort(character_data_list, sorter)
end

function s_CSM_CT_Data:GetCharacterIndex(inst_id)
  for index, character_data in ipairs(self._character_data_list) do
    if character_data.inst_id == inst_id then
      return index
    end
  end
  return nil
end

function s_CSM_CT_Data:GetTeamType()
  return #self._team_data_list > 0 and self._team_data_list[1].team_type or nil
end

function s_CSM_CT_Data:GetTeamIDList(out_team_id_list)
  for _, team_data in ipairs(self._team_data_list) do
    if nil == out_team_id_list then
      out_team_id_list = {}
    end
    out_team_id_list[#out_team_id_list + 1] = team_data.team_src
  end
  return out_team_id_list
end

function s_CSM_CT_Data:IsCharacterInTeam(inst_id, team_id)
  for _, team_data in ipairs(self._team_data_list) do
    if nil == team_id or team_id == team_data.team_src then
      for _, team_character_inst_id in ipairs(team_data.characters) do
        if inst_id == team_character_inst_id then
          return true
        end
      end
    end
  end
  return false
end

function s_CSM_CT_Data:GetCharacterTeamType(inst_id, team_id)
  for _, team_data in ipairs(self._team_data_list) do
    if nil == team_id or team_id == team_data.team_src then
      for _, team_character_inst_id in ipairs(team_data.characters) do
        if inst_id == team_character_inst_id then
          return team_data.team_type
        end
      end
    end
  end
  return nil
end

function s_CSM_CT_Data:GetCurrentCharacterData()
  if self._current_character_data == nil then
    return nil
  end
  return self:GetPresentationCharacterData(self._current_character_data.inst_id) or self._current_character_data
end

function s_CSM_CT_Data:GetRawCurrentCharacterData()
  return self._current_character_data
end

function s_CSM_CT_Data:GetPresentationOverrideAggregateData(inst_id)
  if not self._use_override_data or self._override_id == nil or nil == self._current_character_data or self._current_character_data.inst_id ~= inst_id then
    return nil
  end
  if not self:CanUseOverrideData() then
    return nil
  end
  local aggregate_data_map = self._presentation_override_aggregate_data_map[inst_id]
  if nil == aggregate_data_map then
    aggregate_data_map = {}
    self._presentation_override_aggregate_data_map[inst_id] = aggregate_data_map
  end
  local aggregate_data = aggregate_data_map[self._override_id]
  if nil == aggregate_data then
    aggregate_data = self._player_detail_data_module:GetCharacterOverridePreviewDataByInstID(inst_id, self._override_id)
    aggregate_data_map[self._override_id] = aggregate_data
  end
  return aggregate_data
end

function s_CSM_CT_Data:GetPresentationCharacterData(inst_id)
  if self._current_character_data == nil or self._current_character_data.inst_id ~= inst_id then
    return nil
  end
  local aggregate_data = self:GetPresentationOverrideAggregateData(inst_id)
  if nil ~= aggregate_data then
    return aggregate_data.character_data
  end
  if self._is_preview_max_level and self._current_character_data:IsPreviewData() then
    local max_level = self._player_detail_data_module:GetCharacterMaxLevel(inst_id)
    local character_id = self._current_character_data.character_id
    local character_data_map = self._presentation_max_level_character_data_map[character_id]
    if nil == character_data_map then
      character_data_map = {}
      self._presentation_max_level_character_data_map[character_id] = character_data_map
    end
    local character_data = character_data_map[max_level]
    if nil == character_data then
      character_data = self._player_detail_data_module:GetCharacterPreviewData(character_id, max_level)
      character_data_map[max_level] = character_data
    end
    return character_data
  end
  return nil
end

function s_CSM_CT_Data:GetCurrentCharacterInstID()
  return self._current_character_data ~= nil and self._current_character_data.inst_id or nil
end

function s_CSM_CT_Data:IsPreviewMaxLevel()
  return self._is_preview_max_level
end

function s_CSM_CT_Data:SwitchPreviewMaxLevel(preview_max_level)
  preview_max_level = not not preview_max_level
  if self._is_preview_max_level == preview_max_level then
    return true
  end
  local character_data_before = self:GetCurrentCharacterData()
  self._is_preview_max_level = preview_max_level
  local character_data_current = self:GetCurrentCharacterData()
  self:BroadcastPresentationCharacterChanged(character_data_current, character_data_before)
  return true
end

function s_CSM_CT_Data:IsUseOverrideData()
  return self._use_override_data
end

function s_CSM_CT_Data:CanUseOverrideData()
  return type(self._override_id) == "number" and self._current_character_data ~= nil and self._player_detail_data_module:IsCharacterCanBeOverride(self._current_character_data.inst_id, self._override_id)
end

function s_CSM_CT_Data:SwitchUseOverrideData(use_override_data)
  use_override_data = not not use_override_data
  if use_override_data and not self:CanUseOverrideData() then
    return false
  end
  if self._use_override_data == use_override_data then
    return true
  end
  local character_data_before = self:GetCurrentCharacterData()
  self._use_override_data = use_override_data
  local character_data_current = self:GetCurrentCharacterData()
  self:BroadcastPresentationCharacterChanged(character_data_current, character_data_before)
  return true
end

function s_CSM_CT_Data:GetOverrideID()
  return self._override_id
end

function s_CSM_CT_Data:BroadcastPresentationCharacterChanged(character_data_current, character_data_before)
  if nil == character_data_current or character_data_current == character_data_before then
    return
  end
  local system_cfg_list = self.ParentSubModule.SystemListConfig.value
  if nil ~= system_cfg_list then
    for _, system_cfg in ipairs(system_cfg_list) do
      local system = self:GetSubModuleOtherSystem(system_cfg.SystemName)
      if nil ~= system and type(system.OnCurrentCharacterChanged) == "function" then
        system:OnCurrentCharacterChanged(character_data_current, character_data_before)
      end
    end
  end
  local controller_cfg_list = self.ParentSubModule.SubModuleConfig.WidgetPanelList
  if nil ~= controller_cfg_list then
    for _, controller_cfg in ipairs(controller_cfg_list) do
      local controller = self.ParentSubModule.ViewModel:GetWidgetLuaObject(controller_cfg.WidgetName)
      if nil ~= controller and controller.bIsShow and type(controller.OnCurrentCharacterChanged) == "function" then
        controller:OnCurrentCharacterChanged(character_data_current, character_data_before)
      end
    end
  end
  local tab_data_list = self.ParentSubModule.TabManager:GetTabContentList()
  for _, tab_data in ipairs(tab_data_list) do
    local content_module = tab_data.ContentModule
    if nil ~= content_module and tab_data:IsValid() and "function" == type(content_module.OnCurrentCharacterChanged_Base) then
      content_module:OnCurrentCharacterChanged_Base(character_data_current, character_data_before)
    end
  end
end

function s_CSM_CT_Data:GetCurrentCharacterTableID()
  return self._current_character_data ~= nil and self._current_character_data.character_id or nil
end

function s_CSM_CT_Data:GetCurrentCharacterIndex()
  return self._current_character_data ~= nil and self:GetCharacterIndex(self._current_character_data.inst_id) or nil
end

function s_CSM_CT_Data:SetCurrentCharacterData(inst_id)
  local character_data = self._character_data_map[inst_id]
  if nil == character_data then
    _SP.Logger.LogWarn("s_CSM_CT_Data:SetCurrentCharacterData: Character data not found by instance id = %s", tostring(inst_id))
    return false
  end
  self._current_character_data = character_data
  return true
end

function s_CSM_CT_Data:GetCharacterName(character_tid)
  if type(character_tid) ~= "number" then
    _SP.Logger.LogError("s_CSM_CT_Data:GetCharacterName: Invalid parameter character_tid = %s", tostring(character_tid))
    return nil
  end
  if character_tid == self._player_detail_data_module:GetCurrentMainCharacterID() then
    local player_info = _SP.NetWork:GetPlayerInfo()
    return nil ~= player_info and player_info.role_name or nil
  end
  return self._player_detail_data_module:GetCharacterNameFromTable(character_tid)
end

function s_CSM_CT_Data:GetCharacterNameTransID(character_tid)
  if type(character_tid) ~= "number" then
    _SP.Logger.LogError("s_CSM_CT_Data:GetCharacterNameTransID: Invalid parameter character_tid = %s", tostring(character_tid))
    return nil
  end
  return self._player_detail_data_module:GetCharacterNameTransIDFromTable(character_tid)
end

function s_CSM_CT_Data:GetCharacterNameWithJob(character_tid)
  if type(character_tid) ~= "number" then
    _SP.Logger.LogError("s_CSM_CT_Data:GetCharacterName: Invalid parameter character_tid = %s", tostring(character_tid))
    return nil
  end
  local name_with_job = self._player_detail_data_module:GetCharacterNameWithJobFromTable(character_tid)
  if nil ~= name_with_job and character_tid == self._player_detail_data_module:GetCurrentMainCharacterID() then
    local player_info = _SP.NetWork:GetPlayerInfo()
    if nil ~= player_info and nil ~= player_info.role_name then
      name_with_job = _SP.LocalizeUtil.FormatText(name_with_job, player_info.role_name)
    end
  end
  return name_with_job
end

function s_CSM_CT_Data:GetCharacterNameWithJobTransID(character_tid)
  if type(character_tid) ~= "number" then
    _SP.Logger.LogError("s_CSM_CT_Data:GetCharacterNameWithJobTransID: Invalid parameter character_tid = %s", tostring(character_tid))
    return nil
  end
  local name_with_job_transID = self._player_detail_data_module:GetCharacterNameWithJobTransID(character_tid)
  return name_with_job_transID
end

function s_CSM_CT_Data:GetCurrentCharacterName()
  return self._current_character_data ~= nil and self:GetCharacterName(self._current_character_data.character_id) or nil
end

function s_CSM_CT_Data:GetCurrentCharacterNameTransID()
  return self._current_character_data ~= nil and self:GetCharacterNameTransID(self._current_character_data.character_id) or nil
end

function s_CSM_CT_Data:GetCurrentCharacterNameWithJobTransID()
  return self._current_character_data ~= nil and self:GetCharacterNameWithJobTransID(self._current_character_data.character_id) or nil
end

function s_CSM_CT_Data:GetCurrentCharacterNameWithJob()
  return self._current_character_data ~= nil and self:GetCharacterNameWithJob(self._current_character_data.character_id) or nil
end

function s_CSM_CT_Data:GetPreviousSystemGroup()
  return self._previous_system_group
end

function s_CSM_CT_Data:GetBriefDescSetting()
  local value = _SP.GameSettingSystem:GetCustomSetting(_SP.DataManager.DataEnumTypeConfig.ECustomSettingID.CharacterTraining_BriefDesc)
  if type(value) == "boolean" then
    return value
  end
  return false
end

function s_CSM_CT_Data:SetBriefDescSetting(value)
  local data = {
    version = 1,
    value = not not value
  }
  _SP.GameSettingSystem:SetCustomSetting(_SP.DataManager.DataEnumTypeConfig.ECustomSettingType.User, _SP.DataManager.DataEnumTypeConfig.ECustomSettingID.CharacterTraining_BriefDesc, data)
  _SP.GameSettingSystem:SaveCustomCommonSetting()
  self._brief_desc_setting_changed_delegate:Broadcast(value)
end

function s_CSM_CT_Data:RegisterBriefDescSettingChangedDelegate(lua_object, callback, ...)
  return self._brief_desc_setting_changed_delegate:Register(lua_object, callback, ...)
end

function s_CSM_CT_Data:UnRegisterBriefDescSettingChangedDelegate(bind_id)
  self._brief_desc_setting_changed_delegate:UnRegister(bind_id)
end

return s_CSM_CT_Data
