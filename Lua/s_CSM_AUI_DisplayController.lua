local s_CSM_AUI_DisplayController = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_AUI_DisplayController:OnConstruct()
  self._sequence_stopped_bind_id = nil
  self._display_load_capacity = 5
  self._display_keep_capacity = 7
  self._unload_countdown = 3
  self._load_cooldown_map = {
    [0] = 1,
    [1] = 2,
    [2] = 3
  }
  self._window_tier_map = {}
  self._loading_tier = -1
  self._loaded_tier_elapsed = 0
  self._unload_elapsed_map = {}
  self._current_display_map = {}
  self._current_character_id = 0
  self._loading_sequence_map = {}
  self._loaded_sequence_map = {}
  self._playing_sequence_map = {}
  self._playing_audio_map = {}
  self._current_sequence = nil
  self._allow_play = false
  self._waiting_load_all = nil
  self._is_preparing_exit = false
  self._unload_callback_map = {}
  self._loaded_audio_map = {}
  self._prepare_character_id = nil
  self._pending_character_id = nil
  self._switch_pending_ready = false
  self._switch_pending_timer = _SP.DeclarationUtil.LuaTimerEvent()
  self._switch_pending_timer:Bind(self, self._OnSwitchPendingTimeEnd)
  self._is_updating_display = false
  self:_BuildDisplayData()
end

function s_CSM_AUI_DisplayController:OnInitialize()
end

function s_CSM_AUI_DisplayController:OnUnInitialize()
  self:Reset()
  self._switch_pending_timer:UnBind()
end

function s_CSM_AUI_DisplayController:OnCoreTick(delta_time)
  if not self._is_preparing_exit then
    self._switch_pending_timer:TickEvent(delta_time)
    if self._allow_play then
      self:_CheckSwitchReady()
    end
    self:_TickDisplayWindow(delta_time)
  end
end

function s_CSM_AUI_DisplayController:_GetAffinityMainUI()
  if self._affinity_main_ui ~= nil then
    return self._affinity_main_ui
  end
  self._affinity_main_ui = self:GetSubModuleOtherSystem("AffinityMainUI")
  if self._affinity_main_ui == nil then
    _SP.Logger.LogWarn("s_CSM_AUI_DisplayController:_GetAffinityMainUI: System \"AffinityMainUI\" not found !")
    return nil
  end
  return self._affinity_main_ui
end

function s_CSM_AUI_DisplayController:_GetSequenceManager()
  if self._sequence_manager ~= nil then
    return self._sequence_manager
  end
  local SPSequenceManagerModule = self:GetOtherSubModule("SPSequenceManager")
  if nil == SPSequenceManagerModule then
    _SP.Logger.LogWarn("s_CSM_AUI_DisplayController:_GetSequenceManager: Module \"SPSequenceManager\" not found !")
    return nil
  end
  self._sequence_manager = SPSequenceManagerModule:GetSubModuleSystem("SPSequenceManager")
  if self._sequence_manager == nil then
    _SP.Logger.LogWarn("s_CSM_AUI_DisplayController:_GetSequenceManager: System \"SPSequenceManager\" not found !")
    return nil
  end
  self._sequence_stopped_bind_id = self._sequence_manager:RegisterSPSequenceStopedCallback(self, self._OnSequenceStopped)
  return self._sequence_manager
end

function s_CSM_AUI_DisplayController:_GetEnterSequenceID(character_id)
  local player_detail_data_module = self:GetOtherSubModule("PlayerDetailDataModule")
  if nil == player_detail_data_module then
    _SP.Logger.LogWarn("s_CSM_AUI_DisplayController:_GetEnterSequenceID: PlayerDetailDataModule not found !")
    return 0, 0
  end
  local training_function = _SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction
  local sequence_id, audio_id = player_detail_data_module:GetSwitchFunctionSequenceIDByCharacterID(character_id, training_function.None, training_function.Identity)
  return sequence_id or 0, audio_id or 0
end

function s_CSM_AUI_DisplayController:_BuildDisplayData()
  self._display_data = {}
  local C_CharacterDisplayTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_AffinityCharacterBaseInfo)
  if nil ~= C_CharacterDisplayTable then
    for id, row in pairs(C_CharacterDisplayTable) do
      local CharacterID = row.ID
      local EnterSequenceID, EnterVoiceID = self:_GetEnterSequenceID(CharacterID)
      local display_data = {CharacterID = CharacterID}
      if EnterSequenceID > 0 then
        display_data.EnterSequence = {SequenceID = EnterSequenceID, AudioID = EnterVoiceID}
      end
      self._display_data[CharacterID] = display_data
    end
  else
    _SP.Logger.LogWarn("s_CSM_AUI_DisplayController:_BuildDisplayData: C_AffinityCharacterBaseInfo not found !")
  end
end

function s_CSM_AUI_DisplayController:_LoadSequence(sequence_id, character_id)
  if nil == sequence_id then
    return false
  end
  if nil ~= self._loading_sequence_map[sequence_id] or nil ~= self._unload_callback_map[sequence_id] then
    return true
  end
  local sequence_manager = self:_GetSequenceManager()
  if nil == sequence_manager then
    return false
  end
  _SP.Logger.LogFormat("s_CSM_AUI_DisplayController:_LoadSequence: character_id = %s, sequence_id = %s", tostring(character_id), tostring(sequence_id))
  if nil ~= self._loaded_sequence_map[sequence_id] or sequence_manager:HasSPSequenceLoaded(sequence_id) then
    sequence_manager:PrestreamTextures(sequence_id)
    _SP.Logger.LogWithGFrameNumber("[AffinityTextureStream] PrestreamTextures requested Path=Reuse SequenceID=%s CharacterID=%s", tostring(sequence_id), tostring(character_id))
    self._loaded_sequence_map[sequence_id] = true
    self:_OnSequenceLoaded(sequence_id)
    return true
  end
  if sequence_manager:LoadSPCharacterShowSequence(sequence_id, character_id) then
    sequence_manager:PrestreamTextures(sequence_id)
    _SP.Logger.LogWithGFrameNumber("[AffinityTextureStream] PrestreamTextures requested Path=Load SequenceID=%s CharacterID=%s", tostring(sequence_id), tostring(character_id))
    self._loading_sequence_map[sequence_id] = sequence_manager:RegisterSPSequenceLoadedCallback(sequence_id, self, self._OnSequenceLoaded)
    return true
  end
  return false
end

function s_CSM_AUI_DisplayController:_PlaySequence(sequence_id)
  local sequence_manager = self:_GetSequenceManager()
  if nil == sequence_manager then
    return
  end
  _SP.Logger.LogFormat("s_CSM_AUI_DisplayController:_PlaySequence: sequence_id = %s", tostring(sequence_id))
  self._playing_sequence_map[sequence_id] = true
  sequence_manager:PlaySPSequence(sequence_id)
end

function s_CSM_AUI_DisplayController:_StopSequence(sequence_id)
  local sequence_manager = self:_GetSequenceManager()
  if nil == sequence_manager then
    return
  end
  _SP.Logger.LogFormat("s_CSM_AUI_DisplayController:_StopSequence: sequence_id = %s", tostring(sequence_id))
  self._playing_sequence_map[sequence_id] = nil
  sequence_manager:StopSPSequence(sequence_id)
end

function s_CSM_AUI_DisplayController:_UnloadSequence(sequence_id)
  if nil == sequence_id or nil ~= self:_GetSequenceOwnerCharacterID(sequence_id) or nil ~= self._unload_callback_map[sequence_id] then
    return
  end
  local sequence_manager = self:_GetSequenceManager()
  if nil ~= sequence_manager then
    if self._playing_sequence_map[sequence_id] then
      sequence_manager:StopSPSequence(sequence_id)
    end
    if self._loaded_sequence_map[sequence_id] or nil ~= self._loading_sequence_map[sequence_id] then
      sequence_manager:UnPrestreamTextures(sequence_id)
      _SP.Logger.LogWithGFrameNumber("[AffinityTextureStream] UnPrestreamTextures requested Path=Unload SequenceID=%s", tostring(sequence_id))
    end
    if self._loaded_sequence_map[sequence_id] or nil ~= self._loading_sequence_map[sequence_id] then
      self._loaded_sequence_map[sequence_id] = nil
      sequence_manager:UnLoadSPSequence(sequence_id)
      if not self._unload_callback_map[sequence_id] then
        self._unload_callback_map[sequence_id] = sequence_manager:RegisterSPSequenceUnloadedCallback(sequence_id, self, self._OnSequenceUnloaded)
      end
    end
    local bind_id = self._loading_sequence_map[sequence_id]
    if nil ~= bind_id then
      sequence_manager:UnRegisterSPSequenceLoadedCallback(sequence_id, bind_id)
    end
  end
  self._loading_sequence_map[sequence_id] = nil
  self._playing_sequence_map[sequence_id] = nil
end

function s_CSM_AUI_DisplayController:_OnSequenceLoaded(sequence_id)
  if self._unload_callback_map[sequence_id] ~= nil then
    return
  end
  if nil == self._loading_sequence_map[sequence_id] and not self._loaded_sequence_map[sequence_id] then
    return
  end
  local sequence_manager = self:_GetSequenceManager()
  local bind_id = self._loading_sequence_map[sequence_id]
  if nil ~= sequence_manager and nil ~= bind_id then
    sequence_manager:UnRegisterSPSequenceLoadedCallback(sequence_id, bind_id)
  end
  self._loading_sequence_map[sequence_id] = nil
  self._loaded_sequence_map[sequence_id] = true
  if nil == self:_GetSequenceOwnerCharacterID(sequence_id) then
    self:_UnloadSequence(sequence_id)
  else
    self:_PlayCurrentCharacterSequence()
  end
  _SP.Logger.LogFormat("s_CSM_AUI_DisplayController:_OnSequenceLoaded: sequence_id = %s", tostring(sequence_id))
  if nil ~= self._waiting_load_all and not self:_HasPendingWindowLoad() then
    _SP.Logger.LogWithGFrameNumber("s_CSM_AUI_DisplayController:_OnSequenceLoaded: Sequence all loaded !")
    self._waiting_load_all:OnWaitingOver()
    self._waiting_load_all = nil
  end
end

function s_CSM_AUI_DisplayController:_OnSequenceUnloaded(sequence_id)
  _SP.Logger.LogFormat("s_CSM_AUI_DisplayController:_OnSequenceUnloaded: sequence_id = %s", tostring(sequence_id))
  local bind_id = self._unload_callback_map[sequence_id]
  if nil == bind_id then
    return
  end
  local sequence_manager = self:_GetSequenceManager()
  if nil ~= sequence_manager then
    sequence_manager:UnRegisterSPSequenceUnloadedCallback(sequence_id, bind_id)
  end
  self._unload_callback_map[sequence_id] = nil
  local character_id = self:_GetSequenceLoadCharacterID(sequence_id)
  if not self._is_preparing_exit and nil ~= character_id and not self:_LoadSequence(sequence_id, character_id) and character_id == self._prepare_character_id then
    self:_CancelPreparedSwitch()
  end
  if nil ~= self._waiting_load_all and not self:_HasPendingWindowLoad() then
    self._waiting_load_all:OnWaitingOver()
    self._waiting_load_all = nil
  end
end

function s_CSM_AUI_DisplayController:_OnSequenceStopped(sequence_id)
  _SP.Logger.LogFormat("s_CSM_AUI_DisplayController:_OnSequenceStopped: %s", tostring(sequence_id))
end

function s_CSM_AUI_DisplayController:_LoadAudio(audio_id)
  if nil == audio_id or audio_id <= 0 then
    _SP.Logger.LogFormat("s_CSM_AUI_DisplayController:_LoadAudio: invalid audio_id = %s", tostring(audio_id))
    return
  end
  if self._loaded_audio_map[audio_id] then
    return
  end
  self._loaded_audio_map[audio_id] = true
  _SP.AudioUtil.LoadAudioEventAssetAsync(audio_id)
end

function s_CSM_AUI_DisplayController:_PlayAudio(audio_id)
  if nil == audio_id or audio_id <= 0 then
    _SP.Logger.LogFormat("s_CSM_AUI_DisplayController:_PlayAudio: invalid audio_id = %s", tostring(audio_id))
    return
  end
  if nil ~= self._playing_audio_map[audio_id] then
    _SP.Logger.LogFormat("s_CSM_AUI_DisplayController:_PlayAudio: audio_id = %s is already playing", tostring(audio_id))
    return
  end
  self._playing_audio_map[audio_id] = _SP.AudioUtil.PlayAudioAt2DSync(audio_id)
end

function s_CSM_AUI_DisplayController:_StopAudio(audio_id)
  if nil == audio_id or audio_id <= 0 then
    _SP.Logger.LogFormat("s_CSM_AUI_DisplayController:_StopAudio: invalid audio_id = %s", tostring(audio_id))
    return
  end
  local playing_id = self._playing_audio_map[audio_id]
  if nil == playing_id then
    _SP.Logger.LogFormat("s_CSM_AUI_DisplayController:_StopAudio: audio_id = %s is not playing", tostring(audio_id))
    return
  end
  self._playing_audio_map[audio_id] = nil
  _SP.AudioUtil.ExecuteActionByPlayingID(playing_id)
end

function s_CSM_AUI_DisplayController:_UnloadAudio(audio_id)
  if nil == audio_id or audio_id <= 0 then
    _SP.Logger.LogFormat("s_CSM_AUI_DisplayController:_UnloadAudio: invalid audio_id = %s", tostring(audio_id))
    return
  end
  if self:_IsAudioReferenced(audio_id) or not self._loaded_audio_map[audio_id] then
    return
  end
  self._loaded_audio_map[audio_id] = nil
  self:_StopAudio(audio_id)
  _SP.AudioUtil.ReleaseAudioEventAsset(audio_id)
end

function s_CSM_AUI_DisplayController:_LoadDisplayData(display_data)
  _SP.Logger.LogFormat("s_CSM_AUI_DisplayController:_LoadDisplayData: character_id = %s", tostring(display_data.CharacterID))
  if display_data.EnterSequence ~= nil then
    if not self:_LoadSequence(display_data.EnterSequence.SequenceID, display_data.CharacterID) then
      return false
    end
    self:_LoadAudio(display_data.EnterSequence.AudioID)
  end
  if nil ~= display_data.IdleSequence then
    if not self:_LoadSequence(display_data.IdleSequence.SequenceID, display_data.CharacterID) then
      return false
    end
    self:_LoadAudio(display_data.IdleSequence.AudioID)
  end
  return true
end

function s_CSM_AUI_DisplayController:_UnloadDisplayData(display_data)
  _SP.Logger.LogFormat("s_CSM_AUI_DisplayController:_UnloadDisplayData: character_id = %s", tostring(display_data.CharacterID))
  if display_data.EnterSequence ~= nil then
    self:_UnloadSequence(display_data.EnterSequence.SequenceID)
    self:_UnloadAudio(display_data.EnterSequence.AudioID)
  end
  if nil ~= display_data.IdleSequence then
    self:_UnloadSequence(display_data.IdleSequence.SequenceID)
    self:_UnloadAudio(display_data.IdleSequence.AudioID)
  end
end

function s_CSM_AUI_DisplayController:_GetSequenceOwnerCharacterID(sequence_id)
  for character_id, display_data in pairs(self._current_display_map) do
    if display_data.EnterSequence ~= nil and display_data.EnterSequence.SequenceID == sequence_id or nil ~= display_data.IdleSequence and display_data.IdleSequence.SequenceID == sequence_id then
      return character_id
    end
  end
  return nil
end

function s_CSM_AUI_DisplayController:_IsAudioReferenced(audio_id)
  for _, display_data in pairs(self._current_display_map) do
    if display_data.EnterSequence ~= nil and display_data.EnterSequence.AudioID == audio_id or nil ~= display_data.IdleSequence and display_data.IdleSequence.AudioID == audio_id then
      return true
    end
  end
  return false
end

function s_CSM_AUI_DisplayController:_HasPendingWindowLoad()
  local display_data = self._display_data[self._current_character_id]
  if nil == display_data then
    return false
  end
  if nil ~= display_data.EnterSequence then
    local sequence_id = display_data.EnterSequence.SequenceID
    if nil ~= self._loading_sequence_map[sequence_id] or nil ~= self._unload_callback_map[sequence_id] then
      return true
    end
  end
  if nil ~= display_data.IdleSequence then
    local sequence_id = display_data.IdleSequence.SequenceID
    if nil ~= self._loading_sequence_map[sequence_id] or nil ~= self._unload_callback_map[sequence_id] then
      return true
    end
  end
  return false
end

function s_CSM_AUI_DisplayController:_IsDisplayDataLoaded(display_data)
  if display_data.EnterSequence ~= nil then
    local sequence_id = display_data.EnterSequence.SequenceID
    if not self._loaded_sequence_map[sequence_id] or nil ~= self._unload_callback_map[sequence_id] then
      return false
    end
  end
  if nil ~= display_data.IdleSequence then
    local sequence_id = display_data.IdleSequence.SequenceID
    if not self._loaded_sequence_map[sequence_id] or nil ~= self._unload_callback_map[sequence_id] then
      return false
    end
  end
  return true
end

function s_CSM_AUI_DisplayController:_IsCharacterLoadRequired(character_id)
  if self._is_preparing_exit then
    return false
  end
  if character_id == self._current_character_id or character_id == self._prepare_character_id then
    return true
  end
  local tier = self._window_tier_map[character_id]
  local load_tier_max = math.floor((self._display_load_capacity - 1) * 0.5)
  return nil ~= tier and tier <= load_tier_max and (self._loading_tier < 0 or tier <= self._loading_tier)
end

function s_CSM_AUI_DisplayController:_GetSequenceLoadCharacterID(sequence_id)
  local owner_character_id
  for character_id, display_data in pairs(self._current_display_map) do
    if self:_IsCharacterLoadRequired(character_id) and (display_data.EnterSequence ~= nil and display_data.EnterSequence.SequenceID == sequence_id or nil ~= display_data.IdleSequence and display_data.IdleSequence.SequenceID == sequence_id) then
      if character_id == self._prepare_character_id then
        return character_id
      end
      owner_character_id = owner_character_id or character_id
    end
  end
  return owner_character_id
end

function s_CSM_AUI_DisplayController:_TickDisplayWindow(delta_time)
  if self._loading_tier >= 0 then
    local tier_loaded = true
    for character_id, tier in pairs(self._window_tier_map) do
      local display_data = self._display_data[character_id]
      if tier == self._loading_tier and nil ~= display_data and not self:_IsDisplayDataLoaded(display_data) then
        tier_loaded = false
        break
      end
    end
    if tier_loaded then
      self._loaded_tier_elapsed = self._loaded_tier_elapsed + delta_time
      if self._loaded_tier_elapsed >= (self._load_cooldown_map[self._loading_tier] or 0) then
        local next_tier = self._loading_tier + 1
        local load_tier_max = math.floor((self._display_load_capacity - 1) * 0.5)
        self._loading_tier = next_tier <= load_tier_max and next_tier or -1
        self._loaded_tier_elapsed = 0
        if self._loading_tier >= 0 then
          self:RefreshWindow()
        end
      end
    end
  end
  local need_refresh = false
  for character_id, elapsed in pairs(self._unload_elapsed_map) do
    self._unload_elapsed_map[character_id] = elapsed + delta_time
    if self._unload_elapsed_map[character_id] >= self._unload_countdown then
      need_refresh = true
    end
  end
  if need_refresh then
    self:RefreshWindow()
  end
end

function s_CSM_AUI_DisplayController:_UpdateCurrentDisplayData(character_id)
  local affinity_main_ui = self:_GetAffinityMainUI()
  if nil == affinity_main_ui then
    return
  end
  local character_data_list = affinity_main_ui:GetCharacterDataList()
  if nil == character_data_list then
    _SP.Logger.LogWarn("s_CSM_AUI_DisplayController:_UpdateCurrentDisplayData: GetCharacterDataList() returns nil !")
    return
  end
  local character_index
  for index, character_data in ipairs(character_data_list) do
    if character_data.CharacterID == character_id then
      character_index = index
      break
    end
  end
  if nil == character_index then
    _SP.Logger.LogWarn("s_CSM_AUI_DisplayController:_UpdateCurrentDisplayData: CharacterID = %s not found in character data list !", tostring(character_id))
    if nil == self._prepare_character_id then
      return
    end
  end
  local previous_display_map = self._current_display_map
  local load_tier_max = math.floor((self._display_load_capacity - 1) * 0.5)
  local keep_tier_max = math.floor((self._display_keep_capacity - 1) * 0.5)
  local window_tier_map = {}
  if nil ~= character_index then
    for i = math.max(character_index - keep_tier_max, 1), math.min(character_index + keep_tier_max, #character_data_list) do
      window_tier_map[character_data_list[i].CharacterID] = math.abs(i - character_index)
    end
  end
  local window_changed = false
  for cid, tier in pairs(window_tier_map) do
    if self._window_tier_map[cid] ~= tier then
      window_changed = true
      break
    end
  end
  if not window_changed then
    for cid in pairs(self._window_tier_map) do
      if nil == window_tier_map[cid] then
        window_changed = true
        break
      end
    end
  end
  self._window_tier_map = window_tier_map
  if window_changed then
    self._loading_tier = 0
    self._loaded_tier_elapsed = 0
  end
  local character_id_map = {}
  for cid, tier in pairs(window_tier_map) do
    if load_tier_max >= tier or nil ~= previous_display_map[cid] then
      character_id_map[cid] = true
      self._unload_elapsed_map[cid] = nil
    end
  end
  character_id_map[character_id] = true
  if nil ~= self._prepare_character_id then
    character_id_map[self._prepare_character_id] = true
  end
  for cid in pairs(previous_display_map) do
    if character_id_map[cid] then
      self._unload_elapsed_map[cid] = nil
    elseif self._unload_countdown > 0 then
      local elapsed = self._unload_elapsed_map[cid] or 0
      if elapsed < self._unload_countdown then
        self._unload_elapsed_map[cid] = elapsed
        character_id_map[cid] = true
      end
    end
  end
  local next_display_map = {}
  for cid in pairs(character_id_map) do
    next_display_map[cid] = self._display_data[cid]
  end
  self._current_display_map = next_display_map
  self._is_updating_display = true
  for cid, character_display_data in pairs(previous_display_map) do
    if not character_id_map[cid] then
      self._unload_elapsed_map[cid] = nil
      self:_UnloadDisplayData(character_display_data)
    end
  end
  local prepare_load_failed = false
  for cid, _ in pairs(character_id_map) do
    local display_data = self._display_data[cid]
    if self:_IsCharacterLoadRequired(cid) and (cid == self._prepare_character_id or nil ~= display_data and not self:_IsDisplayDataLoaded(display_data)) then
      if nil ~= display_data then
        if not self:_LoadDisplayData(display_data) and cid == self._prepare_character_id then
          prepare_load_failed = true
        end
      else
        _SP.Logger.LogWarn("s_CSM_AUI_DisplayController:_UpdateCurrentDisplayData: Display data not found by character id = %s", tostring(cid))
      end
    end
  end
  self._is_updating_display = false
  if prepare_load_failed then
    self:_CancelPreparedSwitch()
  end
end

function s_CSM_AUI_DisplayController:_PlayCurrentCharacterSequence()
  if not self._allow_play then
    return false
  end
  if self._current_sequence == nil then
    return false
  end
  if not self._loaded_sequence_map[self._current_sequence.SequenceID] then
    return false
  end
  local display_data = self._display_data[self._current_character_id]
  if nil == display_data then
    _SP.Logger.LogWarn("s_CSM_AUI_DisplayController:_PlayCurrentCharacterSequence: Display data not found by current character id = %s", tostring(self._current_character_id))
    return false
  end
  if self._playing_sequence_map[self._current_sequence.SequenceID] then
    return true
  end
  self:_PlaySequence(self._current_sequence.SequenceID)
  self:_PlayAudio(self._current_sequence.AudioID)
  return true
end

function s_CSM_AUI_DisplayController:_StopCurrentCharacterSequence()
  if self._current_sequence == nil then
    return
  end
  if self._playing_sequence_map[self._current_sequence.SequenceID] then
    self:_StopSequence(self._current_sequence.SequenceID)
    self:_StopAudio(self._current_sequence.AudioID)
  end
  self._current_sequence = nil
end

function s_CSM_AUI_DisplayController:_OnSwitchPendingTimeEnd()
  if self._prepare_character_id == nil or self._is_preparing_exit then
    return
  end
  self._switch_pending_ready = true
end

function s_CSM_AUI_DisplayController:_CheckSwitchReady()
  if not (self._prepare_character_id ~= nil and self._switch_pending_ready and self._allow_play) or self._is_preparing_exit or self._is_updating_display then
    return
  end
  local display_data = self._display_data[self._prepare_character_id]
  local sequence_id = nil ~= display_data and nil ~= display_data.EnterSequence and display_data.EnterSequence.SequenceID or nil
  if not (nil ~= sequence_id and self._loaded_sequence_map[sequence_id]) or nil ~= self._unload_callback_map[sequence_id] then
    return
  end
  if nil ~= self._pending_character_id and self._pending_character_id ~= self._prepare_character_id then
    self._prepare_character_id = self._pending_character_id
    self._pending_character_id = nil
    self:RefreshWindow()
    return
  end
  local affinity_main_ui = self:_GetAffinityMainUI()
  if nil ~= affinity_main_ui then
    affinity_main_ui:OnCharacterSequenceSwitchReady(self._prepare_character_id)
  end
end

function s_CSM_AUI_DisplayController:_CancelPreparedSwitch()
  local affinity_main_ui = self:_GetAffinityMainUI()
  if nil ~= affinity_main_ui then
    affinity_main_ui:CancelCharacterSwitch()
  else
    self:DiscardSwitch()
  end
end

function s_CSM_AUI_DisplayController:BeginSession()
  self._is_preparing_exit = false
  self._allow_play = false
  self._window_tier_map = {}
  self._loading_tier = -1
  self._loaded_tier_elapsed = 0
  self._unload_elapsed_map = {}
  self:DiscardSwitch()
end

function s_CSM_AUI_DisplayController:InitCharacter(character_id)
  local display_data = self._display_data[character_id]
  if nil == display_data then
    _SP.Logger.LogWarn("s_CSM_AUI_DisplayController:InitCharacter: Display data not found by character id = %s", tostring(character_id))
    return
  end
  _SP.Logger.LogFormat("s_CSM_AUI_DisplayController:InitCharacter: character_id = %s", tostring(character_id))
  if self._current_character_id == character_id and nil ~= self._current_sequence then
    self:RefreshWindow()
    self:_PlayCurrentCharacterSequence()
    return
  end
  self:_StopCurrentCharacterSequence()
  self._current_character_id = character_id
  self._current_sequence = display_data.EnterSequence
  self:_UpdateCurrentDisplayData(character_id)
  self:_PlayCurrentCharacterSequence()
end

function s_CSM_AUI_DisplayController:OnCurrentCharacterChanged(character_id)
  self:PrepareSwitch(character_id)
end

function s_CSM_AUI_DisplayController:PrepareSwitch(character_id)
  local display_data = self._display_data[character_id]
  if self._is_preparing_exit or not self._allow_play then
    return false
  end
  if nil == display_data or nil == display_data.EnterSequence then
    _SP.Logger.LogWarn("s_CSM_AUI_DisplayController:PrepareSwitch: Display sequence not found by character id = %s", tostring(character_id))
    return false
  end
  _SP.Logger.LogFormat("s_CSM_AUI_DisplayController:PrepareSwitch: %s => %s", tostring(self._current_character_id), tostring(character_id))
  if nil ~= self._prepare_character_id then
    self._pending_character_id = character_id
    self._switch_pending_ready = false
    local pending_time = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_CharacterTrainingConstConfig, "RootSwitchPendingTime")) or 0
    self._switch_pending_timer:Reset()
    self._switch_pending_timer:Start(false, math.max(pending_time, 0))
  else
    self._prepare_character_id = character_id
    self._pending_character_id = nil
    self._switch_pending_ready = true
    self._switch_pending_timer:Reset()
    self:RefreshWindow()
  end
  return true
end

function s_CSM_AUI_DisplayController:ApplySwitch(character_id)
  if not (self._prepare_character_id == character_id and self._switch_pending_ready and (self._pending_character_id == nil or self._pending_character_id == character_id) and self._allow_play) or self._is_preparing_exit then
    return false
  end
  local display_data = self._display_data[character_id]
  local sequence = nil ~= display_data and display_data.EnterSequence or nil
  local sequence_manager = self:_GetSequenceManager()
  if not (nil ~= sequence and self._loaded_sequence_map[sequence.SequenceID]) or nil ~= self._unload_callback_map[sequence.SequenceID] or nil == sequence_manager or not sequence_manager:HasSPSequenceLoaded(sequence.SequenceID) then
    return false
  end
  _SP.Logger.LogFormat("s_CSM_AUI_DisplayController:ApplySwitch: %s => %s", tostring(self._current_character_id), tostring(character_id))
  self._prepare_character_id = nil
  self._pending_character_id = nil
  self._switch_pending_ready = false
  self._switch_pending_timer:Reset()
  if nil == self._current_sequence or self._current_sequence.SequenceID ~= sequence.SequenceID then
    self:_StopCurrentCharacterSequence()
  elseif self._current_sequence.AudioID ~= sequence.AudioID then
    self:_StopAudio(self._current_sequence.AudioID)
    self:_PlayAudio(sequence.AudioID)
  end
  self._current_character_id = character_id
  self._current_sequence = sequence
  self:_PlayCurrentCharacterSequence()
  return true
end

function s_CSM_AUI_DisplayController:DiscardSwitch()
  self._prepare_character_id = nil
  self._pending_character_id = nil
  self._switch_pending_ready = false
  self._switch_pending_timer:Reset()
  self:RefreshWindow()
end

function s_CSM_AUI_DisplayController:RefreshWindow()
  if self._current_character_id > 0 and not self._is_preparing_exit then
    self:_UpdateCurrentDisplayData(self._current_character_id)
  end
end

function s_CSM_AUI_DisplayController:ReplayCurrentCharacterSequence()
  local current_sequence = self._current_sequence
  if nil == current_sequence then
    return
  end
  self:_StopCurrentCharacterSequence()
  self._current_sequence = current_sequence
  self:_PlayCurrentCharacterSequence()
end

function s_CSM_AUI_DisplayController:AllowPlay(allow_play)
  self._allow_play = allow_play
  if allow_play then
    self:_PlayCurrentCharacterSequence()
  end
end

function s_CSM_AUI_DisplayController:Reset()
  self:PrepareExit()
  local sequence_manager = self:_GetSequenceManager()
  if nil == sequence_manager then
    return
  end
  if nil ~= self._sequence_stopped_bind_id then
    sequence_manager:UnRegisterSPSequenceStopedCallback(self._sequence_stopped_bind_id)
    self._sequence_stopped_bind_id = nil
  end
  for sequence_id, bind_id in pairs(self._unload_callback_map) do
    if nil ~= bind_id then
      sequence_manager:UnRegisterSPSequenceUnloadedCallback(sequence_id, bind_id)
    end
  end
  self._unload_callback_map = {}
  self._current_display_map = {}
  self._current_character_id = 0
  self._current_sequence = nil
  self._allow_play = false
  self._is_preparing_exit = false
  self._loaded_sequence_map = {}
  self._playing_sequence_map = {}
  self._loaded_audio_map = {}
  self._playing_audio_map = {}
end

function s_CSM_AUI_DisplayController:LoadAll(waiting_list)
  if not waiting_list then
    _SP.Logger.LogWarn("s_CSM_AUI_DisplayController:LoadAll: waiting_list is nil")
    return
  end
  if self:_HasPendingWindowLoad() then
    self._waiting_load_all = waiting_list:RegisterWaitingList("AffinityDisplayController_LoadAll")
  else
    self._waiting_load_all = nil
    _SP.Logger.LogWithGFrameNumber("s_CSM_AUI_DisplayController:LoadAll: Sequence all loaded !")
  end
end

function s_CSM_AUI_DisplayController:PrepareExit()
  if self._is_preparing_exit then
    return
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_AUI_DisplayController:PrepareExit")
  self._is_preparing_exit = true
  self._allow_play = false
  self._prepare_character_id = nil
  self._pending_character_id = nil
  self._window_tier_map = {}
  self._loading_tier = -1
  self._loaded_tier_elapsed = 0
  self._unload_elapsed_map = {}
  self._switch_pending_ready = false
  self._switch_pending_timer:Reset()
  self:_StopCurrentCharacterSequence()
  local previous_display_map = self._current_display_map
  self._current_display_map = {}
  for _, character_display_data in pairs(previous_display_map) do
    self:_UnloadDisplayData(character_display_data)
  end
  self._current_display_map = {}
  self._current_character_id = 0
  self._current_sequence = nil
  local sequence_manager = self:_GetSequenceManager()
  if nil ~= sequence_manager then
    for sequence_id in pairs(self._loaded_sequence_map) do
      self:_UnloadSequence(sequence_id)
    end
    for sequence_id in pairs(self._loading_sequence_map) do
      self:_UnloadSequence(sequence_id)
    end
  end
  self._loading_sequence_map = {}
  if nil ~= self._waiting_load_all then
    _SP.Logger.LogWithGFrameNumber("s_CSM_AUI_DisplayController:PrepareExit: Release waiting_load_all")
    self._waiting_load_all:OnWaitingOver()
    self._waiting_load_all = nil
  end
end

return s_CSM_AUI_DisplayController
