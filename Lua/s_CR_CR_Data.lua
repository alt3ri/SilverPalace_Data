local s_CR_CR_Data = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CR_CR_Data:OnConstruct()
  local CreateRoleNameDataClass = require("Module/MainModule_CreateRole/SM_CR_CreateRole/ModuleSystem/CreateRoleNameData")
  self.CreateRolePhase = _SP.SPUtil.MakeConst(_SP.DataManager.DataEnumTypeConfig.CreateRolePhase)
  self._gender = _SP.MsgEnum.EnmGender.ENM_GENDER_FEMALE
  self._first_role_name = CreateRoleNameDataClass.New()
  self._second_role_name = CreateRoleNameDataClass.New()
  self._name_length_limit = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_CreateRoleConfig, "NameLengthLimit")) or math.huge
  self._name_number_length_limit = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_CreateRoleConfig, "NameNumberLengthLimit")) or math.huge
  self._scenario_asset_ready_map = {}
  self._sensitive_word_check_index = 0
  self._sensitive_word_check_callback = nil
  self._sensitive_word_check_timer = _SP.DeclarationUtil.LuaTimerEvent()
  self._sensitive_word_check_timer:Bind(self, self._OnSensitiveWordCheckTimeout)
  self._sensitive_word_check_timeout_secs = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_CreateRoleConfig, "SensitiveWordTimeoutSeconds")) or math.huge
  self._skip_sensitive_word_check = false
  self._init_role_callback = nil
  self._is_init_role_pending = false
  self._init_role_completed = false
  self._first_role_name_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._second_role_name_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._create_role_result_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._init_role_waiting_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._protocol_event_id = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_INIT_ROLE_GENDER_AND_NAME.cmd, self, self._Response_InitRoleGenderAndName)
  self._enter_game_event_id = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_MAP_READY_NTF.cmd, self, self._Notify_MapReady)
  local ConnectEventType = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig").ConnectEvent
  self._net_disconnected_event_id = _SP.NetWork:RegisterNetHandler(ConnectEventType.DisConnected, self, self._OnNetDisconnected)
  self._net_establish_event_id = _SP.NetWork:RegisterNetHandler(ConnectEventType.OnEstablish, self, self._OnNetEstablish)
end

function s_CR_CR_Data:OnInitialize(waiting_list)
  self._flow_control_module = self:GetOtherSubModule("FlowControl")
  if self._flow_control_module ~= nil then
    self._flow_stopped_bind_id = self._flow_control_module:RegisterFlowStopDelegate(self, self._OnCreateRoleFlowStopped)
  else
    _SP.Logger.LogError("s_CR_CR_Data:OnInitialize: FlowControl module not found")
  end
  self._sensitive_word_module = self:GetOtherSubModule("SensitiveWord")
  if nil == self._sensitive_word_module then
    _SP.Logger.LogError("s_CR_CR_Data:OnInitialize: SensitiveWord module not found")
  end
  self._popup_module = self:GetOtherSubModule("Popup")
  self._gameplay_system_dispatcher = self:GetOtherSubModule("GameplaySystemDispatcher")
  if nil ~= self._gameplay_system_dispatcher then
    self._create_role_system_handle = self._gameplay_system_dispatcher:RequestSystemPipeline(_SP.SystemFunctionController.Config.SystemFunctionType.CreateRole)
    self._create_role_system_handle:RegistSystemActiveStart(self, self._OnCreateRoleSystemActiveStart)
    self._create_role_system_handle:RegistSystemDeActiveStart(self, self._OnCreateRoleSystemDeActiveStart)
    self._create_role_finish_system_handle = self._gameplay_system_dispatcher:RequestSystemPipeline(_SP.SystemFunctionController.Config.SystemFunctionType.CreateRoleFinish)
    self._create_role_finish_system_handle:RegistSystemActivePrepare(self, self._OnCreateRoleFinishSystemActivePrepare)
    self._create_role_finish_system_handle:RegistSystemActiveStart(self, self._OnCreateRoleFinishSystemActiveStart)
    self._create_role_finish_system_handle:RegistSystemDeActiveStart(self, self._OnCreateRoleFinishSystemDeActiveStart)
  else
    _SP.Logger.LogError("s_CR_CR_Data:OnInitialize: GameplaySystemDispatcher module not found")
  end
  local ScenarioModule = self:GetOtherSubModule("ScenarioModule")
  if nil ~= ScenarioModule then
    local ScenarioSys = ScenarioModule:GetSubModuleSystem("ScenarioSys")
    if nil ~= ScenarioSys then
      self._scenario_assets_prepare_bind_id = ScenarioSys.MultiCastDelegate_OnScenarioAssetsPrepared:Register(self, self._OnScenarioAssetPrepared)
      if self:NeedCreateRole() then
        self._scenario_asset_ready_map[self:_GetPreScenarioID()] = false
        local post_scenario_id_male = self:_GetPostScenarioID_Male()
        if nil ~= post_scenario_id_male then
          self._scenario_asset_ready_map[post_scenario_id_male] = false
        end
        local post_scenario_id_female = self:_GetPostScenarioID_Female()
        if nil ~= post_scenario_id_female then
          self._scenario_asset_ready_map[post_scenario_id_female] = false
        end
      else
        local post_scenario_id = self:_GetPostScenarioIDToPlay()
        if nil ~= post_scenario_id then
          self._scenario_asset_ready_map[post_scenario_id] = false
        end
      end
      for scenario_id, _ in pairs(self._scenario_asset_ready_map) do
        if nil == self._scenario_assets_waiting_handle then
          self._scenario_assets_waiting_handle = waiting_list:RegisterWaitingList("PrepareCreateRoleScenarioAssets")
        end
        local PlayerParams = ScenarioSys.GetPlayerParams()
        PlayerParams.ScenarioInstanceID = scenario_id
        ScenarioSys:PrepareAssets(PlayerParams)
      end
    else
      _SP.Logger.LogError("s_CR_CR_Data:OnInitialize: Scenario system not found")
    end
  else
    _SP.Logger.LogError("s_CR_CR_Data:OnInitialize: Scenario module not found")
  end
end

function s_CR_CR_Data:OnCoreTick(delta_time)
  self._sensitive_word_check_timer:TickEvent(delta_time)
end

function s_CR_CR_Data:OnUnInitialize()
  self._sensitive_word_check_timer:Reset()
  _SP.NetWork:UnRegisterNetHandler(self._net_establish_event_id)
  _SP.NetWork:UnRegisterNetHandler(self._net_disconnected_event_id)
  _SP.NetWork:UnRegisterNetHandler(self._enter_game_event_id)
  _SP.NetWork:UnRegisterNetHandler(self._protocol_event_id)
  self._init_role_completed = false
  self._is_init_role_pending = false
  if self._flow_control_module ~= nil and nil ~= self._flow_stopped_bind_id then
    self._flow_control_module:UnRegisterFlowStopDelegate(self._flow_stopped_bind_id)
    self._flow_stopped_bind_id = nil
  end
  if nil ~= self._gameplay_system_dispatcher then
    self._gameplay_system_dispatcher:ReleaseSystemPipeline(_SP.SystemFunctionController.Config.SystemFunctionType.CreateRole)
    self._gameplay_system_dispatcher:ReleaseSystemPipeline(_SP.SystemFunctionController.Config.SystemFunctionType.CreateRoleFinish)
  end
  local ScenarioModule = self:GetOtherSubModule("ScenarioModule")
  if nil ~= ScenarioModule then
    local ScenarioSys = ScenarioModule:GetSubModuleSystem("ScenarioSys")
    if nil ~= ScenarioSys then
      ScenarioSys.MultiCastDelegate_OnScenarioAssetsPrepared:UnRegister(self._scenario_assets_prepare_bind_id)
      for scenario_id, _ in pairs(self._scenario_asset_ready_map) do
        ScenarioSys:TryUnloadAssets(scenario_id)
      end
    end
  end
  if nil ~= self._scenario_assets_waiting_handle then
    self._scenario_assets_waiting_handle:OnWaitingOver()
    self._scenario_assets_waiting_handle = nil
  end
end

function s_CR_CR_Data:_GetPreScenarioID()
  local pre_scenario_id = math.tointeger(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_CreateRoleConfig, "PreScenarioID"))
  if nil == pre_scenario_id then
    _SP.Logger.LogCfgError("C_CreateRoleConfig", "PreScenarioID", nil, "s_CR_CR_Data:_GetPreScenarioID: Invalid const PreScenarioID in C_CreateRoleConfig")
  end
  return pre_scenario_id
end

function s_CR_CR_Data:_GetPostScenarioID_Male()
  local post_scenario_id_male = math.tointeger(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_CreateRoleConfig, "PostScenarioID_Male"))
  if nil == post_scenario_id_male then
    _SP.Logger.LogCfgError("C_CreateRoleConfig", "PostScenarioID_Male", nil, "s_CR_CR_Data:_GetPostScenarioID_Male: Invalid const PostScenarioID_Male in C_CreateRoleConfig")
  end
  return post_scenario_id_male
end

function s_CR_CR_Data:_GetPostScenarioID_Female()
  local post_scenario_id_female = math.tointeger(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_CreateRoleConfig, "PostScenarioID_Female"))
  if nil == post_scenario_id_female then
    _SP.Logger.LogCfgError("C_CreateRoleConfig", "PostScenarioID_Female", nil, "s_CR_CR_Data:_GetPostScenarioID_Female: Invalid const PostScenarioID_Female in C_CreateRoleConfig")
  end
  return post_scenario_id_female
end

function s_CR_CR_Data:_GetPostScenarioIDToPlay()
  local PlayerInfo = _SP.NetWork:GetPlayerInfo()
  if nil == PlayerInfo then
    _SP.Logger.LogError("s_CR_CR_Data:_GetPostScenarioIDToPlay: PlayerInfo not found")
    return nil
  end
  if PlayerInfo.gender == _SP.MsgEnum.EnmGender.ENM_GENDER_MALE then
    return self:_GetPostScenarioID_Male()
  elseif PlayerInfo.gender == _SP.MsgEnum.EnmGender.ENM_GENDER_FEMALE then
    return self:_GetPostScenarioID_Female()
  else
    _SP.Logger.LogError("s_CR_CR_Data:_GetPostScenarioIDToPlay: Invalid role gender = %s", tostring(PlayerInfo.gender))
    return nil
  end
end

function s_CR_CR_Data:_OnScenarioAssetPrepared(scenario_id)
  _SP.Logger.LogWithGFrameNumber("s_CR_CR_Data:_OnScenarioAssetPrepared: %s", tostring(scenario_id))
  if self._scenario_asset_ready_map[scenario_id] == nil then
    return
  end
  self._scenario_asset_ready_map[scenario_id] = true
  for _, ready in pairs(self._scenario_asset_ready_map) do
    if not ready then
      return
    end
  end
  if nil ~= self._scenario_assets_waiting_handle then
    _SP.Logger.LogWithGFrameNumber("s_CR_CR_Data:_OnScenarioAssetPrepared: All scenario assets ready")
    self._scenario_assets_waiting_handle:OnWaitingOver()
    self._scenario_assets_waiting_handle = nil
  end
end

function s_CR_CR_Data:_GetTips(key)
  local trans_index = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_CreateRoleConfig, key))
  if nil == trans_index then
    _SP.Logger.LogCfgError("C_CreateRoleConfig", key, nil, "s_CR_CR_Data:_GetTips: Can't find tips trans index in C_CreateRoleConfig by key = %s", tostring(key))
    return ""
  end
  return _SP.MultiLanguageManager:GetLanguageTransData(trans_index)
end

function s_CR_CR_Data:_ParseErrorCode(error_code)
  local EnmTextCode = _SP.MsgEnum.EnmTextCode
  if error_code == EnmTextCode.ENM_TEXT_ILLEGAL_ROLE_NAME then
    return self:_GetTips("Tips_SensitiveWord")
  elseif error_code == EnmTextCode.ENM_TEXT_ROLE_NAME_TOO_LONG then
    return self:_GetTips("Tips_NameToLong")
  elseif error_code == EnmTextCode.ENM_TEXT_ROLE_NAME_SAME then
    return self:_GetTips("Tips_DuplicatedName")
  else
    _SP.Logger.LogWarn("s_CR_CR_Data:_ParseErrorCode: No tips match error code %s", tostring(error_code))
  end
  return ""
end

function s_CR_CR_Data:_CheckSensitiveWord(text, index, callback)
  if self._sensitive_word_module == nil then
    return false
  end
  if self._skip_sensitive_word_check then
    return false
  end
  if 0 ~= self._sensitive_word_check_index then
    return false
  end
  self._sensitive_word_check_index = index
  self._sensitive_word_check_callback = callback
  self._sensitive_word_check_timer:Start(false, self._sensitive_word_check_timeout_secs)
  self._sensitive_word_module:CheckSensitiveWord(_SP.MsgEnum.FenceEventType.ENM_FENCE_EVENT_NAME, text, self, self._OnSensitiveWordCheckResult)
  return true
end

function s_CR_CR_Data:_OnSensitiveWordCheckResult(type, text, is_sensitive_word, result_code)
  self._sensitive_word_check_timer:Reset()
  local index = self._sensitive_word_check_index
  if 0 == index then
    return
  end
  if self:_IsNameCheckUnavailableResult(result_code) then
    self._skip_sensitive_word_check = true
    _SP.Logger.LogWarn("s_CR_CR_Data:_OnSensitiveWordCheckResult: skip sensitive word check after result code %s", tostring(result_code))
    is_sensitive_word = false
  end
  local callback = self._sensitive_word_check_callback
  self._sensitive_word_check_index = 0
  self._sensitive_word_check_callback = nil
  if 1 == index and self._first_role_name.Text == text then
    self._first_role_name.IsValid = not is_sensitive_word
    self._first_role_name.Tips = is_sensitive_word and self:_GetTips("Tips_SensitiveWord") or ""
    self._first_role_name_delegate:Broadcast(self._first_role_name.IsValid, self._first_role_name.Tips)
  elseif 2 == index and self._second_role_name.Text == text then
    self._second_role_name.IsValid = not is_sensitive_word
    self._second_role_name.Tips = is_sensitive_word and self:_GetTips("Tips_SensitiveWord") or ""
    self._second_role_name_delegate:Broadcast(self._second_role_name.IsValid, self._second_role_name.Tips)
  else
    callback = nil
  end
  if not is_sensitive_word and nil ~= callback then
    callback(self)
  end
end

function s_CR_CR_Data:_OnSensitiveWordCheckTimeout()
  local index = self._sensitive_word_check_index
  if 0 == index then
    return
  end
  self._sensitive_word_check_timer:Reset()
  local callback = self._sensitive_word_check_callback
  self._sensitive_word_check_index = 0
  self._sensitive_word_check_callback = nil
  self._skip_sensitive_word_check = true
  _SP.Logger.LogWarn("s_CR_CR_Data:_OnSensitiveWordCheckTimeout: skip sensitive word check for the rest of create role flow")
  if 1 == index then
    self._first_role_name.IsValid = true
    self._first_role_name.Tips = ""
    self._first_role_name_delegate:Broadcast(self._first_role_name.IsValid, self._first_role_name.Tips)
  elseif 2 == index then
    self._second_role_name.IsValid = true
    self._second_role_name.Tips = ""
    self._second_role_name_delegate:Broadcast(self._second_role_name.IsValid, self._second_role_name.Tips)
  end
  if nil ~= callback then
    callback(self)
  end
end

function s_CR_CR_Data:_LocalCheckFirstRoleName()
  local is_valid, tips, log = self:LocalCheckName(self._first_role_name.Text)
  if is_valid and self._first_role_name.Text == self._second_role_name.Text then
    is_valid = false
    tips = self:_GetTips("Tips_DuplicatedName")
    log = string.format("Duplicated name = %s", self._second_role_name.Text)
  end
  if not is_valid then
    self._first_role_name.Tips = tips
    self._first_role_name_delegate:Broadcast(is_valid, tips)
    self:_UploadInitRoleTrack(false, "LocalCheckFirstRoleName: " .. log)
    return false
  end
  return true
end

function s_CR_CR_Data:_CheckFirstRoleName(callback)
  if self._first_role_name.IsValid then
    self._first_role_name_delegate:Broadcast(self._first_role_name.IsValid, self._first_role_name.Tips)
    if nil ~= callback then
      callback(self)
    end
    return
  end
  if not self:_LocalCheckFirstRoleName() then
    return
  end
  if self._skip_sensitive_word_check or nil == self._sensitive_word_module then
    self._first_role_name.IsValid = true
    self._first_role_name.Tips = ""
    self._first_role_name_delegate:Broadcast(self._first_role_name.IsValid, self._first_role_name.Tips)
    if nil ~= callback then
      callback(self)
    end
    return
  end
  self:_CheckSensitiveWord(self._first_role_name.Text, 1, callback)
end

function s_CR_CR_Data:_LocalCheckSecondRoleName()
  local is_valid, tips, log = self:LocalCheckName(self._second_role_name.Text)
  if is_valid and self._first_role_name.Text == self._second_role_name.Text then
    is_valid = false
    tips = self:_GetTips("Tips_DuplicatedName")
    log = string.format("Duplicated name = %s", self._second_role_name.Text)
  end
  if not is_valid then
    self._second_role_name.Tips = tips
    self._second_role_name_delegate:Broadcast(is_valid, tips)
    self:_UploadInitRoleTrack(false, "LocalCheckSecondRoleName: " .. log)
    return false
  end
  return true
end

function s_CR_CR_Data:_CheckSecondRoleName(callback)
  if self._second_role_name.IsValid then
    self._second_role_name_delegate:Broadcast(self._second_role_name.IsValid, self._second_role_name.Tips)
    if nil ~= callback then
      callback(self)
    end
    return
  end
  if not self:_LocalCheckSecondRoleName() then
    return
  end
  if self._skip_sensitive_word_check or nil == self._sensitive_word_module then
    self._second_role_name.IsValid = true
    self._second_role_name.Tips = ""
    self._second_role_name_delegate:Broadcast(self._second_role_name.IsValid, self._second_role_name.Tips)
    if nil ~= callback then
      callback(self)
    end
    return
  end
  self:_CheckSensitiveWord(self._second_role_name.Text, 2, callback)
end

function s_CR_CR_Data:_FindCodePointRange(code_point, code_point_ranges)
  if nil == code_point_ranges then
    return nil
  end
  local left = 1
  local right = #code_point_ranges
  while left <= right do
    local middle = math.floor((left + right) / 2)
    local code_point_range = code_point_ranges[middle]
    if code_point < code_point_range[1] then
      right = middle - 1
    elseif code_point > code_point_range[2] then
      left = middle + 1
    else
      return code_point_range
    end
  end
  return nil
end

function s_CR_CR_Data:_OnCreateRoleSystemActiveStart(execute_params)
  if self._create_role_system_handle == nil then
    return
  end
  self._init_role_completed = false
  self._is_init_role_pending = false
  self._init_role_callback = nil
  self._create_role_system_handle:OnSystemActiveFinished()
  if nil ~= self._flow_control_module then
    self._flow_control_module:StartFlow()
  else
    self._create_role_system_handle:TryExit()
    _SP.Logger.LogError("s_CR_CR_Data:_OnCreateRoleSystemActiveStart: FlowControl module not found")
  end
end

function s_CR_CR_Data:_OnCreateRoleSystemDeActiveStart(execute_params)
  if self._create_role_system_handle == nil then
    return
  end
  if nil ~= self._flow_control_module then
    self._flow_control_module.SubSystems.Controller:_UnInitializePuzzle()
  end
  self._sensitive_word_check_timer:Reset()
  self._create_role_system_handle:OnSystemDeActiveFinished()
end

function s_CR_CR_Data:_TryEnterCreateRoleSystem()
  if self._gameplay_system_dispatcher == nil then
    _SP.Logger.LogError("s_CR_CR_Data:_TryEnterCreateRoleSystem: GameplaySystemDispatcher module not found")
    return false
  end
  self._gameplay_system_dispatcher:PushRequest(_SP.SystemFunctionController.Config.SystemFunctionType.CreateRole)
  self._gameplay_system_dispatcher:Start(true)
  return true
end

function s_CR_CR_Data:_TryExitCreateRoleSystem()
  if self._create_role_system_handle == nil then
    _SP.Logger.LogError("s_CR_CR_Data:_TryExitCreateRoleSystem: System handle is nil !")
    return false
  end
  self._create_role_system_handle:TryExit()
  return true
end

function s_CR_CR_Data:_OnCreateRoleFinishSystemActivePrepare(execute_params, out_prepare_params)
  out_prepare_params.PlayFadeIn = true
  out_prepare_params.ExecuteAll = true
end

function s_CR_CR_Data:_OnCreateRoleFinishSystemActiveStart(execute_params)
  local WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
  if nil == WorldRegionModule then
    _SP.Logger.LogError("s_CR_CR_Data:_OnCreateRoleFinishSystemActiveStart: WorldRegionModule not found")
    return
  end
  local map_id = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_CreateRoleConfig, "NextMapID"))
  if nil == map_id then
    _SP.Logger.LogCfgError("C_CreateRoleConfig", "NextMapID", nil, "s_CR_CR_Data:_OnCreateRoleFinishSystemActiveStart: Invalid const NextMapID in C_CreateRoleConfig")
    return
  end
  _SP.Logger.LogWithGFrameNumber("s_CR_CR_Data:_OnCreateRoleFinishSystemActiveStart: Travel to map %s", tostring(map_id))
  WorldRegionModule:TravelToMap(map_id)
end

function s_CR_CR_Data:_OnCreateRoleFinishSystemDeActiveStart(execute_params)
  if self._create_role_finish_system_handle == nil then
    return
  end
  self._create_role_finish_system_handle:OnSystemDeActiveFinished()
end

function s_CR_CR_Data:_TryEnterCreateRoleFinishSystem()
  if self._gameplay_system_dispatcher == nil then
    _SP.Logger.LogError("s_CR_CR_Data:_TryEnterCreateRoleFinishSystem: GameplaySystemDispatcher module not found")
    return false
  end
  self._gameplay_system_dispatcher:PushRequest(_SP.SystemFunctionController.Config.SystemFunctionType.CreateRoleFinish)
  self._gameplay_system_dispatcher:Start(true)
  return true
end

function s_CR_CR_Data:_TryExitCreateRoleFinishSystem()
  if self._create_role_finish_system_handle == nil then
    _SP.Logger.LogError("s_CR_CR_Data:_TryExitCreateRoleFinishSystem: System handle is nil !")
    return false
  end
  self._create_role_finish_system_handle:TryExit()
  return true
end

function s_CR_CR_Data:_UploadInitRoleTrack(result, message)
  _SP.TrackSystem:ActiveAppLifecycleTrack({
    result = result and 0 or 1,
    message = message
  }, 185)
end

function s_CR_CR_Data:_UploadServerInitRoleTrack(result, message, gender, role_name, second_role_name)
  local function _EncodeBase64(s)
    if nil == s or "" == s then
      return s
    end
    return UE.USPFunctionLibrary.Base64EncodeBinary_CPP(s)
  end
  
  _SP.TrackSystem:ActiveAppLifecycleTrack({
    result = result and 0 or 1,
    message = message,
    gender = gender,
    character_name = _EncodeBase64(role_name),
    second_character_name = _EncodeBase64(second_role_name)
  }, 186)
  if result then
    _SP.TrackSystem:UpdateUserInfo(UE.ESubmitType.createRole, _SP.GameTimeClockSystem:GetGameServerTimeInSeconds())
  end
end

function s_CR_CR_Data:_UploadFirstEnterGameTrack()
  _SP.TrackSystem:ActiveAppLifecycleTrack({login_type = 0}, 200)
  _SP.TrackSystem:ActiveLoginInputDeviceTrack()
end

function s_CR_CR_Data:_OnNetDisconnected()
  _SP.Logger.LogWithGFrameNumber("s_CR_CR_Data:_OnNetDisconnected: sensitive_word_check_index: %s, is_init_role_pending: %s", tostring(self._sensitive_word_check_index), tostring(self._is_init_role_pending))
  if 0 ~= self._sensitive_word_check_index then
    self._sensitive_word_check_timer:Reset()
  end
end

function s_CR_CR_Data:_OnNetEstablish()
  _SP.Logger.LogWithGFrameNumber("s_CR_CR_Data:_OnNetEstablish: sensitive_word_check_index: %s, is_init_role_pending: %s", tostring(self._sensitive_word_check_index), tostring(self._is_init_role_pending))
  if 0 ~= self._sensitive_word_check_index then
    self._sensitive_word_check_timer:Start(false, self._sensitive_word_check_timeout_secs)
  end
  if not self._is_init_role_pending then
    return
  end
  self._is_init_role_pending = false
  self._init_role_waiting_delegate:Broadcast(false)
  if self._popup_module ~= nil then
    self._popup_module:ShowErrorCodeToast(_SP.MsgEnum.EnmTextCode.ENM_TEXT_TEXT_CHECK_TIMEOUT)
  else
    _SP.Logger.LogError("s_CR_CR_Data:_OnNetEstablish: Popup module not found")
  end
end

function s_CR_CR_Data:_GetLanguageID()
  local LanguageTypeEnum = _SP.DataManager.DataEnumTypeConfig.LanguageTypeEnum
  local language_table = _SP.MultiLanguageManager.LanguageTable
  local language_id = LanguageTypeEnum[language_table]
  if nil == language_id then
    _SP.Logger.LogError("s_CR_CR_Data:_GetLanguageID: invalid language table %s, fallback to c_en", tostring(language_table))
    return LanguageTypeEnum.c_en
  end
  return language_id
end

function s_CR_CR_Data:_Request_InitRoleGenderAndName()
  if self._init_role_completed then
    _SP.Logger.LogWarn("s_CR_CR_Data:_Request_InitRoleGenderAndName: create role already completed")
    return
  end
  if self:IsWaitingInitRoleResponse() then
    _SP.Logger.LogWarn("s_CR_CR_Data:_Request_InitRoleGenderAndName: init role request already pending")
    return
  end
  local language_id = self:_GetLanguageID()
  _SP.Logger.LogWithGFrameNumber("s_CR_CR_Data:_Request_InitRoleGenderAndName: gender: %s, first_role_name: %s, second_role_name: %s, language_id: %s", tostring(self._gender), tostring(self._first_role_name.Text), tostring(self._second_role_name.Text), tostring(language_id))
  self._is_init_role_pending = true
  self._init_role_waiting_delegate:Broadcast(true)
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_INIT_ROLE_GENDER_AND_NAME, {
    gender = self._gender,
    role_name = self._first_role_name.Text,
    second_role_name = self._second_role_name.Text,
    language_id = language_id
  }, true)
end

function s_CR_CR_Data:_ShowNameCheckUnavailableToast()
  if self._popup_module == nil then
    _SP.Logger.LogError("s_CR_CR_Data:_ShowNameCheckUnavailableToast: Popup module not found")
    return
  end
  self._popup_module:ShowToastWidgetByID(self.ParentSubModule.SubModuleConfig.NameCheckTimeoutUseDefaultToastID)
end

function s_CR_CR_Data:_IsNameCheckUnavailableResult(result)
  if self._sensitive_word_module == nil then
    return false
  end
  return self._sensitive_word_module:IsNameCheckUnavailableResult(result)
end

function s_CR_CR_Data:_IsInitRoleGenderResultAllowed(result)
  return 0 == result or result == _SP.MsgEnum.EnmTextCode.ENM_TEXT_GENDER_SETTED
end

function s_CR_CR_Data:_IsInitRoleNameResultAllowed(result)
  local EnmTextCode = _SP.MsgEnum.EnmTextCode
  return 0 == result or result == EnmTextCode.ENM_TEXT_ROLE_NAME_SETTED or result == EnmTextCode.ENM_TEXT_TEXT_CHECK_TIMEOUT_USE_DEFAULT or result == EnmTextCode.ENM_TEXT_TEXT_CHECK_TIMEOUT
end

function s_CR_CR_Data:_Response_InitRoleGenderAndName(msg)
  _SP.Logger.LogWithGFrameNumber("s_CR_CR_Data:_Response_InitRoleGenderAndName: gender_result: %s, gender: %s, role_name_result: %s, role_name: %s, second_role_name_result: %s, second_role_name: %s, name_code: %s, next_rename_time: %s, is_init_role_pending: %s, init_role_completed: %s", tostring(msg.gender_result), tostring(msg.gender), tostring(msg.role_name_result), tostring(msg.role_name), tostring(msg.second_role_name_result), tostring(msg.second_role_name), tostring(msg.name_code), tostring(msg.next_rename_time), tostring(self._is_init_role_pending), tostring(self._init_role_completed))
  if self._init_role_completed then
    _SP.Logger.LogWarn("s_CR_CR_Data:_Response_InitRoleGenderAndName: ignore duplicate or late response after create role completed")
    return
  end
  local is_gender_result_allowed = self:_IsInitRoleGenderResultAllowed(msg.gender_result)
  local is_role_name_result_allowed = self:_IsInitRoleNameResultAllowed(msg.role_name_result)
  local is_second_role_name_result_allowed = self:_IsInitRoleNameResultAllowed(msg.second_role_name_result)
  local error_code = 0
  local track_error_type = "FirstRoleNameError"
  if not is_gender_result_allowed then
    error_code = msg.gender_result
    track_error_type = "GenderError"
  elseif not is_second_role_name_result_allowed then
    error_code = msg.second_role_name_result
    track_error_type = "SecondRoleNameError"
  elseif not is_role_name_result_allowed then
    error_code = msg.role_name_result
  end
  if 0 == error_code then
    local is_role_name_check_unavailable = self:_IsNameCheckUnavailableResult(msg.role_name_result)
    local is_second_role_name_check_unavailable = self:_IsNameCheckUnavailableResult(msg.second_role_name_result)
    if is_role_name_check_unavailable or is_second_role_name_check_unavailable then
      self._skip_sensitive_word_check = true
      self:_ShowNameCheckUnavailableToast()
    end
    self._init_role_completed = true
    local callback = self._init_role_callback
    self._init_role_callback = nil
    self._is_init_role_pending = false
    self._create_role_result_delegate:Broadcast(true, nil)
    _SP.NetWork:UpdateRoleGenderAndName(msg.gender, msg.role_name, msg.second_role_name, msg.name_code, msg.next_rename_time)
    self:_UploadServerInitRoleTrack(true, "", msg.gender, msg.role_name, msg.second_role_name)
    if nil ~= callback then
      callback(self)
    end
    return
  end
  if self._is_init_role_pending then
    self._is_init_role_pending = false
    self._init_role_waiting_delegate:Broadcast(false)
  end
  local tips = self:_ParseErrorCode(error_code)
  if "" == tips then
    if nil ~= self._popup_module then
      self._popup_module:ShowErrorCodeToast(error_code)
    else
      _SP.Logger.LogError("s_CR_CR_Data:_Response_InitRoleGenderAndName: Popup module not found for error code %s", tostring(error_code))
    end
  end
  local error_name = _SP.FindValueKeyInTbl(_SP.MsgEnum.EnmTextCode, error_code) or string.format("UnknownErrorCode: %s", tostring(error_code))
  self:_UploadServerInitRoleTrack(false, track_error_type .. ": " .. error_name)
  self._create_role_result_delegate:Broadcast(false, tips)
end

function s_CR_CR_Data:_Notify_MapReady(msg)
  _SP.Logger.LogWithGFrameNumber("s_CR_CR_Data:_Notify_MapReady: map_id: %s", tostring(msg.map_id))
  self:_UploadFirstEnterGameTrack()
end

function s_CR_CR_Data:NeedCreateRole()
  return _SP.NetWork:NeedInitRoleGenderAndName()
end

function s_CR_CR_Data:GetGender()
  return self._gender
end

function s_CR_CR_Data:GetNameLengthLimit()
  return self._name_length_limit
end

function s_CR_CR_Data:GetNameNumberLengthLimit()
  return self._name_number_length_limit
end

function s_CR_CR_Data:GetFirstRoleName()
  return self._first_role_name.Text
end

function s_CR_CR_Data:SetFirstRoleName(name)
  return self._first_role_name:SetText(name)
end

function s_CR_CR_Data:IsFirstRoleNameCheckingSensitiveWord()
  return 1 == self._sensitive_word_check_index
end

function s_CR_CR_Data:IsFirstRoleNameValid()
  return self._first_role_name.IsValid
end

function s_CR_CR_Data:GetFirstRoleNameTips()
  return self._first_role_name.Tips
end

function s_CR_CR_Data:GetSecondRoleName()
  return self._second_role_name.Text
end

function s_CR_CR_Data:SetSecondRoleName(name)
  return self._second_role_name:SetText(name)
end

function s_CR_CR_Data:IsSecondRoleNameCheckingSensitiveWord()
  return 2 == self._sensitive_word_check_index
end

function s_CR_CR_Data:IsWaitingInitRoleResponse()
  return self._is_init_role_pending == true
end

function s_CR_CR_Data:IsSecondRoleNameValid()
  return self._second_role_name.IsValid
end

function s_CR_CR_Data:GetSecondRoleNameTips()
  return self._second_role_name.Tips
end

function s_CR_CR_Data:GetNameLength(name)
  if type(name) ~= "string" then
    return 0
  end
  if self._sensitive_word_module == nil then
    return 0
  end
  return self._sensitive_word_module:GetTextLength(name)
end

function s_CR_CR_Data:LocalCheckName(name)
  if self._sensitive_word_module == nil then
    return false, "", "SensitiveWord module not found"
  end
  if type(name) ~= "string" then
    return false, "", string.format("Invalid name = %s", tostring(name))
  end
  if #name < 1 then
    return false, "", "Name is empty"
  end
  local GetUtf8CharLength = _SP.SPUtil.GetUtf8CharLength
  local GetUtf8CodePoint = _SP.SPUtil.GetUtf8CodePoint
  local code_point_ranges = self._sensitive_word_module:GetValidCodePointRanges()
  local number_code_point_ranges = self._sensitive_word_module:GetNumberCodePointRanges()
  local length = 0
  local number_length = 0
  local index = 1
  while index <= #name do
    local char_length = GetUtf8CharLength(string.byte(name, index))
    local utf8_char = string.sub(name, index, index + char_length - 1)
    local code_point = GetUtf8CodePoint(utf8_char)
    local code_point_range = self:_FindCodePointRange(code_point, code_point_ranges)
    if nil == code_point_range then
      return false, self:_GetTips("Tips_InvalidWord"), string.format("Invalid char %s(%s)", utf8_char, tostring(code_point))
    end
    length = length + code_point_range[3]
    if nil ~= self:_FindCodePointRange(code_point, number_code_point_ranges) then
      number_length = number_length + 1
    end
    index = index + char_length
  end
  if length > self._name_length_limit then
    return false, self:_GetTips("Tips_NameTooLong"), string.format("The length of name = %s is %s, longer than limit of %s", name, tostring(length), tostring(self._name_length_limit))
  end
  if number_length > self._name_number_length_limit then
    return false, self:_GetTips("Tips_NameNumberTooLong"), string.format("The number length of name = %s is %s, longer than limit of %s", name, tostring(number_length), tostring(self._name_number_length_limit))
  end
  return true, "", ""
end

function s_CR_CR_Data:ClipInputString(InText)
  local text = tostring(InText)
  local count = 0
  local result = {}
  for _, code in utf8.codes(text) do
    local char = utf8.char(code)
    local charCount = self:GetNameLength(char)
    if count + charCount > self._name_length_limit then
      break
    end
    count = count + charCount
    table.insert(result, char)
  end
  return table.concat(result)
end

function s_CR_CR_Data:PlayPreScenario()
  local ScenarioModule = self:GetOtherSubModule("ScenarioModule")
  if nil == ScenarioModule then
    _SP.Logger.LogError("s_CR_CR_Data:PlayPreScenario: Scenario module not found")
    return
  end
  local ScenarioSys = ScenarioModule:GetSubModuleSystem("ScenarioSys")
  if nil == ScenarioSys then
    _SP.Logger.LogError("s_CR_CR_Data:PlayPreScenario: Scenario system not found")
    return
  end
  local pre_scenario_id = self:_GetPreScenarioID()
  if nil == pre_scenario_id then
    return
  end
  _SP.Logger.LogWithGFrameNumber("s_CR_CR_Data:PlayPreScenario: %s", tostring(pre_scenario_id))
  local PlayerParams = ScenarioSys.GetPlayerParams()
  PlayerParams.ScenarioInstanceIDs = {pre_scenario_id}
  PlayerParams.PlayReason = "s_CR_CR_Data:PlayPreScenario"
  PlayerParams.LuaObj = self
  PlayerParams.LuaCallBack = self._OnPreScenarioEnd
  ScenarioSys:ControllerPlay(PlayerParams)
end

function s_CR_CR_Data:_OnPreScenarioEnd()
  _SP.Logger.LogWithGFrameNumber("s_CR_CR_Data:_OnPreScenarioEnd")
end

function s_CR_CR_Data:StartCreateRole()
  _SP.Logger.LogWithGFrameNumber("s_CR_CR_Data:StartCreateRole")
  if self._flow_control_module == nil then
    _SP.Logger.LogError("s_CR_CR_Data:StartCreateRole: FlowControl module not found")
    return
  end
  self:PlayPreScenario()
  self:_TryEnterCreateRoleSystem()
end

function s_CR_CR_Data:IsDuringCreateRoleFlow()
  return self._flow_control_module ~= nil and self._flow_control_module:IsFlowActive()
end

function s_CR_CR_Data:ChooseBrother()
  self._gender = _SP.MsgEnum.EnmGender.ENM_GENDER_MALE
  if self._flow_control_module ~= nil then
    self._flow_control_module:ChangePhase(self.CreateRolePhase.ChooseBrother)
  else
    _SP.Logger.LogError("s_CR_CR_Data:ChooseBrother: FlowControl module not found")
  end
end

function s_CR_CR_Data:ChangeToBrother()
  self._gender = _SP.MsgEnum.EnmGender.ENM_GENDER_MALE
  if self._flow_control_module ~= nil then
    self._flow_control_module:ChangePhase(self.CreateRolePhase.ChangeToBrother)
  else
    _SP.Logger.LogError("s_CR_CR_Data:ChangeToBrother: FlowControl module not found")
  end
end

function s_CR_CR_Data:ConfirmBrotherAsFirstRole(name)
  if self:IsFirstRoleNameCheckingSensitiveWord() then
    _SP.Logger.LogWarn("s_CR_CR_Data:ConfirmBrotherAsFirstRole: Brother's name %s is checking sensitive word", self._first_role_name.Text)
    return
  end
  if not self:SetFirstRoleName(name) then
    return
  end
  self:_CheckFirstRoleName(self._OnConfirmBrotherAsFirstRole)
end

function s_CR_CR_Data:_OnConfirmBrotherAsFirstRole()
  if self._flow_control_module == nil then
    _SP.Logger.LogError("s_CR_CR_Data:_OnConfirmBrotherAsFirstRole: FlowControl module not found")
    return
  end
  self._flow_control_module:ChangePhase(self.CreateRolePhase.ConfirmBrotherAsFirstRole)
end

function s_CR_CR_Data:RegretBrotherAsFirstRole()
  if self._flow_control_module == nil then
    _SP.Logger.LogError("s_CR_CR_Data:RegretBrotherAsFirstRole: FlowControl module not found")
    return
  end
  self._flow_control_module:ChangePhase(self.CreateRolePhase.RegretBrotherAsFirstRole)
end

function s_CR_CR_Data:ConfirmSisterAsSecondRole(name)
  if self:IsWaitingInitRoleResponse() then
    _SP.Logger.LogWarn("s_CR_CR_Data:ConfirmSisterAsSecondRole: init role request already pending")
    return
  end
  if self:IsSecondRoleNameCheckingSensitiveWord() then
    _SP.Logger.LogWarn("s_CR_CR_Data:ConfirmSisterAsSecondRole: Sister's name %s is checking sensitive word", self._second_role_name.Text)
    return
  end
  if not self:SetSecondRoleName(name) then
    return
  end
  if not self:_LocalCheckSecondRoleName() then
    return
  end
  self:_UploadInitRoleTrack(true, "")
  self._init_role_callback = self._OnConfirmSisterAsSecondRole
  self:_Request_InitRoleGenderAndName()
end

function s_CR_CR_Data:_OnConfirmSisterAsSecondRole()
  if self._flow_control_module == nil then
    _SP.Logger.LogError("s_CR_CR_Data:_OnConfirmSisterAsSecondRole: FlowControl module not found")
    return
  end
  self._flow_control_module:ChangePhase(self.CreateRolePhase.ConfirmSisterAsSecondRole)
end

function s_CR_CR_Data:ChooseSister()
  self._gender = _SP.MsgEnum.EnmGender.ENM_GENDER_FEMALE
  if self._flow_control_module ~= nil then
    self._flow_control_module:ChangePhase(self.CreateRolePhase.ChooseSister)
  else
    _SP.Logger.LogError("s_CR_CR_Data:ChooseSister: FlowControl module not found")
  end
end

function s_CR_CR_Data:ChangeToSister()
  self._gender = _SP.MsgEnum.EnmGender.ENM_GENDER_FEMALE
  if self._flow_control_module ~= nil then
    self._flow_control_module:ChangePhase(self.CreateRolePhase.ChangeToSister)
  else
    _SP.Logger.LogError("s_CR_CR_Data:ChangeToSister: FlowControl module not found")
  end
end

function s_CR_CR_Data:ConfirmSisterAsFirstRole(name)
  if self:IsFirstRoleNameCheckingSensitiveWord() then
    _SP.Logger.LogWarn("s_CR_CR_Data:ConfirmSisterAsFirstRole: Sister's name %s is checking sensitive word", self._first_role_name.Text)
    return
  end
  if not self:SetFirstRoleName(name) then
    return
  end
  self:_CheckFirstRoleName(self._OnConfirmSisterAsFirstRole)
end

function s_CR_CR_Data:_OnConfirmSisterAsFirstRole()
  if self._flow_control_module == nil then
    _SP.Logger.LogError("s_CR_CR_Data:_OnConfirmSisterAsFirstRole: FlowControl module not found")
    return
  end
  self._flow_control_module:ChangePhase(self.CreateRolePhase.ConfirmSisterAsFirstRole)
end

function s_CR_CR_Data:RegretSisterAsFirstRole()
  if self._flow_control_module == nil then
    _SP.Logger.LogError("s_CR_CR_Data:RegretSisterAsFirstRole: FlowControl module not found")
    return
  end
  self._flow_control_module:ChangePhase(self.CreateRolePhase.RegretSisterAsFirstRole)
end

function s_CR_CR_Data:ConfirmBrotherAsSecondRole(name)
  if self:IsWaitingInitRoleResponse() then
    _SP.Logger.LogWarn("s_CR_CR_Data:ConfirmBrotherAsSecondRole: init role request already pending")
    return
  end
  if self:IsSecondRoleNameCheckingSensitiveWord() then
    _SP.Logger.LogWarn("s_CR_CR_Data:ConfirmBrotherAsSecondRole: Brother's name %s is checking sensitive word", self._second_role_name.Text)
    return
  end
  if not self:SetSecondRoleName(name) then
    return
  end
  if not self:_LocalCheckSecondRoleName() then
    return
  end
  self:_UploadInitRoleTrack(true, "")
  self._init_role_callback = self._OnConfirmBrotherAsSecondRole
  self:_Request_InitRoleGenderAndName()
end

function s_CR_CR_Data:_OnConfirmBrotherAsSecondRole()
  if self._flow_control_module == nil then
    _SP.Logger.LogError("s_CR_CR_Data:_OnConfirmBrotherAsSecondRole: FlowControl module not found")
    return
  end
  self._flow_control_module:ChangePhase(self.CreateRolePhase.ConfirmBrotherAsSecondRole)
end

function s_CR_CR_Data:_OnCreateRoleFlowStopped(last_phase)
  self:PlayPostScenario()
  self:TravelToNextMap()
  self:_TryExitCreateRoleSystem()
end

function s_CR_CR_Data:PlayPostScenario()
  local ScenarioModule = self:GetOtherSubModule("ScenarioModule")
  if nil == ScenarioModule then
    _SP.Logger.LogError("s_CR_CR_Data:PlayPostScenario: Scenario module not found")
    return
  end
  local ScenarioSys = ScenarioModule:GetSubModuleSystem("ScenarioSys")
  if nil == ScenarioSys then
    _SP.Logger.LogError("s_CR_CR_Data:PlayPostScenario: Scenario system not found")
    return
  end
  local post_scenario_id = self:_GetPostScenarioIDToPlay()
  if nil == post_scenario_id then
    return
  end
  _SP.Logger.LogWithGFrameNumber("s_CR_CR_Data:PlayPostScenario: %s", tostring(post_scenario_id))
  local PlayerParams = ScenarioSys.GetPlayerParams()
  PlayerParams.ScenarioInstanceIDs = {post_scenario_id}
  PlayerParams.PlayReason = "s_CR_CR_Data:PlayPostScenario"
  PlayerParams.LuaObj = self
  PlayerParams.LuaCallBack = self._OnPostScenarioEnd
  ScenarioSys:ControllerPlay(PlayerParams)
end

function s_CR_CR_Data:_OnPostScenarioEnd()
  _SP.Logger.LogWithGFrameNumber("s_CR_CR_Data:_OnPostScenarioEnd")
end

function s_CR_CR_Data:TravelToNextMap()
  self:_TryEnterCreateRoleFinishSystem()
end

function s_CR_CR_Data:RegisterFirstRoleNameDelegate(lua_object, callback, ...)
  return self._first_role_name_delegate:Register(lua_object, callback, ...)
end

function s_CR_CR_Data:UnRegisterFirstRoleNameDelegate(bind_id)
  self._first_role_name_delegate:UnRegister(bind_id)
end

function s_CR_CR_Data:RegisterSecondRoleNameDelegate(lua_object, callback, ...)
  return self._second_role_name_delegate:Register(lua_object, callback, ...)
end

function s_CR_CR_Data:UnRegisterSecondRoleNameDelegate(bind_id)
  self._second_role_name_delegate:UnRegister(bind_id)
end

function s_CR_CR_Data:RegisterCreateRoleResultDelegate(lua_object, callback, ...)
  return self._create_role_result_delegate:Register(lua_object, callback, ...)
end

function s_CR_CR_Data:UnRegisterCreateRoleResultDelegate(bind_id)
  self._create_role_result_delegate:UnRegister(bind_id)
end

function s_CR_CR_Data:RegisterInitRoleWaitingDelegate(lua_object, callback, ...)
  return self._init_role_waiting_delegate:Register(lua_object, callback, ...)
end

function s_CR_CR_Data:UnRegisterInitRoleWaitingDelegate(bind_id)
  self._init_role_waiting_delegate:UnRegister(bind_id)
end

function s_CR_CR_Data:SkipCreateRoleFlow(gender, female_name, male_name)
  _SP.Logger.LogWithGFrameNumber("s_CR_CR_Data:SkipCreateRoleFlow: %s, %s, %s", tostring(gender), tostring(female_name), tostring(male_name))
  if self:NeedCreateRole() then
    if gender == _SP.MsgEnum.EnmGender.ENM_GENDER_MALE then
      self._gender = _SP.MsgEnum.EnmGender.ENM_GENDER_MALE
      self._first_role_name:SetText(male_name or "Hugin")
      self._second_role_name:SetText(female_name or "Munin")
    else
      self._gender = _SP.MsgEnum.EnmGender.ENM_GENDER_FEMALE
      self._first_role_name:SetText(female_name or "Munin")
      self._second_role_name:SetText(male_name or "Hugin")
    end
    self:_Request_InitRoleGenderAndName()
  end
  if self._flow_control_module ~= nil then
    if self:IsDuringCreateRoleFlow() then
      if nil ~= self._flow_stopped_bind_id then
        self._flow_control_module:UnRegisterFlowStopDelegate(self._flow_stopped_bind_id)
        self._flow_stopped_bind_id = nil
      end
      self._flow_control_module:StopFlow()
    end
  else
    _SP.Logger.LogError("s_CR_CR_Data:SkipCreateRoleFlow: FlowControl module not found")
  end
  local WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
  if nil ~= WorldRegionModule then
    local map_id = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_CreateRoleConfig, "NextMapID"))
    if nil ~= map_id then
      WorldRegionModule:TravelToMap(map_id)
    else
      _SP.Logger.LogCfgError("C_CreateRoleConfig", "NextMapID", nil, "s_CR_CR_Data:SkipCreateRoleFlow: Invalid const NextMapID in C_CreateRoleConfig")
    end
  else
    _SP.Logger.LogError("s_CR_CR_Data:SkipCreateRoleFlow: WorldRegionModule not found")
  end
end

return s_CR_CR_Data
