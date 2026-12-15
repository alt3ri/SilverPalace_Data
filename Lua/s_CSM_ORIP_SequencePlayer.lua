local s_CSM_ORIP_SequencePlayer = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_ORIP_SequencePlayer:OnConstruct()
  self._sequence_stopped_bind_id = nil
  self._display_load_capacity = 1
  self._current_display_map = {}
  self._current_character_id = 0
  self._loading_sequence_map = {}
  self._loaded_sequence_map = {}
  self._playing_sequence_map = {}
  self._playing_audio_map = {}
  self._current_sequence = nil
  self._allow_play = false
  self._waiting_load_all = nil
  self.OnSequenceEnded = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self:_BuildDisplayData()
end

function s_CSM_ORIP_SequencePlayer:OnInitialize()
end

function s_CSM_ORIP_SequencePlayer:OnUnInitialize()
  self:_Reset()
  if self.OnSequenceEnded then
    self.OnSequenceEnded:RemoveAll()
    self.OnSequenceEnded = nil
  end
end

function s_CSM_ORIP_SequencePlayer:_GetSequenceManager()
  if self._sequence_manager ~= nil then
    return self._sequence_manager
  end
  local SPSequenceManagerModule = self:GetOtherSubModule("SPSequenceManager")
  if nil == SPSequenceManagerModule then
    _SP.Logger.LogWarn("[ObtainRareItems] s_CSM_ORIP_SequencePlayer:_GetSequenceManager: Module \"SPSequenceManager\" not found !")
    return nil
  end
  self._sequence_manager = SPSequenceManagerModule:GetSubModuleSystem("SPSequenceManager")
  if self._sequence_manager == nil then
    _SP.Logger.LogWarn("[ObtainRareItems] s_CSM_ORIP_SequencePlayer:_GetSequenceManager: System \"SPSequenceManager\" not found !")
    return nil
  end
  self._sequence_stopped_bind_id = self._sequence_manager:RegisterSPSequenceStopedCallback(self, self._OnSequenceStopped)
  return self._sequence_manager
end

function s_CSM_ORIP_SequencePlayer:_BuildDisplayData()
  self._display_data = {}
  local C_CharacterClientTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CharacterClientTable)
  if nil ~= C_CharacterClientTable then
    for _, row in pairs(C_CharacterClientTable) do
      local CharacterID = row.ID
      local AcquireSequenceID = row.AcquireSequenceID or 0
      local AcquireAudioIDs = _SP.CopyTable(row.AcquireAudioIDs, {})
      local display_data = {CharacterID = CharacterID}
      if AcquireSequenceID > 0 then
        display_data.AcquireSequence = {SequenceID = AcquireSequenceID, AudioIDs = AcquireAudioIDs}
      end
      self._display_data[CharacterID] = display_data
    end
  else
    _SP.Logger.LogWarn("[ObtainRareItems] s_CSM_ORIP_SequencePlayer:_BuildDisplayData: C_CharacterClientTable not found !")
  end
end

function s_CSM_ORIP_SequencePlayer:_LoadSequence(sequence_id, character_id)
  if nil == sequence_id then
    return
  end
  if nil ~= self._loading_sequence_map[sequence_id] then
    return
  end
  local sequence_manager = self:_GetSequenceManager()
  if nil == sequence_manager then
    return
  end
  _SP.Logger.LogFormat("[ObtainRareItems] s_CSM_ORIP_SequencePlayer:_LoadSequence: character_id = %s, sequence_id = %s", tostring(character_id), tostring(sequence_id))
  if nil ~= self._loaded_sequence_map[sequence_id] or sequence_manager:HasSPSequenceLoaded(sequence_id) then
    if sequence_manager.PrestreamTextures then
      sequence_manager:PrestreamTextures(sequence_id)
      _SP.Logger.LogFormat("[ObtainRareItems][SequenceSteamTextures] PrestreamTextures sequence=%s cached=true", tostring(sequence_id))
    else
      _SP.Logger.LogWarn("[ObtainRareItems][SequenceSteamTextures] Missing PrestreamTextures sequence=%s", tostring(sequence_id))
    end
    self:_OnSequenceLoaded(sequence_id)
    return
  end
  if sequence_manager:LoadSPCharacterShowSequence(sequence_id, character_id) then
    self._loading_sequence_map[sequence_id] = sequence_manager:RegisterSPSequenceLoadedCallback(sequence_id, self, self._OnSequenceLoaded)
    if sequence_manager.PrestreamTextures then
      sequence_manager:PrestreamTextures(sequence_id)
      _SP.Logger.LogFormat("[ObtainRareItems][SequenceSteamTextures] PrestreamTextures sequence=%s cached=false", tostring(sequence_id))
    else
      _SP.Logger.LogWarn("[ObtainRareItems][SequenceSteamTextures] Missing PrestreamTextures sequence=%s", tostring(sequence_id))
    end
  end
end

function s_CSM_ORIP_SequencePlayer:_PlaySequence(sequence_id)
  local sequence_manager = self:_GetSequenceManager()
  if nil == sequence_manager then
    return
  end
  _SP.Logger.LogFormat("[ObtainRareItems] s_CSM_ORIP_SequencePlayer:_PlaySequence: sequence_id = %s", tostring(sequence_id))
  self._playing_sequence_map[sequence_id] = true
  sequence_manager:PlaySPSequence(sequence_id)
end

function s_CSM_ORIP_SequencePlayer:_StopSequence(sequence_id)
  local sequence_manager = self:_GetSequenceManager()
  if nil == sequence_manager then
    return
  end
  _SP.Logger.LogFormat("[ObtainRareItems] s_CSM_ORIP_SequencePlayer:_StopSequence: sequence_id = %s", tostring(sequence_id))
  self._playing_sequence_map[sequence_id] = nil
  sequence_manager:StopSPSequence(sequence_id)
end

function s_CSM_ORIP_SequencePlayer:_UnloadSequence(sequence_id)
  if nil == sequence_id then
    return
  end
  local sequence_manager = self:_GetSequenceManager()
  if nil ~= sequence_manager then
    if self._playing_sequence_map[sequence_id] then
      sequence_manager:StopSPSequence(sequence_id)
    end
    if self._loaded_sequence_map[sequence_id] or self._loading_sequence_map[sequence_id] then
      if sequence_manager.UnPrestreamTextures then
        sequence_manager:UnPrestreamTextures(sequence_id)
        _SP.Logger.LogFormat("[ObtainRareItems][SequenceSteamTextures] UnPrestreamTextures sequence=%s", tostring(sequence_id))
      else
        _SP.Logger.LogWarn("[ObtainRareItems][SequenceSteamTextures] Missing UnPrestreamTextures sequence=%s", tostring(sequence_id))
      end
    end
    if self._loaded_sequence_map[sequence_id] then
      sequence_manager:UnLoadSPSequence(sequence_id)
    end
    local bind_id = self._loading_sequence_map[sequence_id]
    if nil ~= bind_id then
      sequence_manager:UnRegisterSPSequenceLoadedCallback(sequence_id, bind_id)
    end
  end
  self._loading_sequence_map[sequence_id] = nil
  self._loaded_sequence_map[sequence_id] = nil
  self._playing_sequence_map[sequence_id] = nil
end

function s_CSM_ORIP_SequencePlayer:_OnSequenceLoaded(sequence_id)
  local sequence_manager = self:_GetSequenceManager()
  local bind_id = self._loading_sequence_map[sequence_id]
  if nil ~= sequence_manager and nil ~= bind_id then
    sequence_manager:UnRegisterSPSequenceLoadedCallback(sequence_id, bind_id)
  end
  self._loading_sequence_map[sequence_id] = nil
  self._loaded_sequence_map[sequence_id] = true
  self:_PlayCurrentCharacterSequence()
  if nil ~= self._waiting_load_all and nil == next(self._loading_sequence_map) then
    _SP.Logger.LogWithGFrameNumber("s_CSM_ORIP_SequencePlayer:_OnSequenceLoaded: Sequence all loaded !")
    self._waiting_load_all:OnWaitingOver()
  end
end

function s_CSM_ORIP_SequencePlayer:_OnSequenceStopped(sequence_id)
  _SP.Logger.LogFormat("[ObtainRareItems] s_CSM_ORIP_SequencePlayer:_OnSequenceStopped: %s", tostring(sequence_id))
  self._playing_sequence_map[sequence_id] = nil
  self.OnSequenceEnded:Broadcast(sequence_id)
end

function s_CSM_ORIP_SequencePlayer:_LoadAudio(audio_id)
  if nil == audio_id then
    return
  end
  _SP.AudioUtil.LoadAudioEventAssetAsync(audio_id)
end

function s_CSM_ORIP_SequencePlayer:_PlayAudio(audio_id)
  if nil == audio_id or nil ~= self._playing_audio_map[audio_id] then
    return
  end
  self._playing_audio_map[audio_id] = _SP.AudioUtil.PlayAudioAt2DSync(audio_id)
end

function s_CSM_ORIP_SequencePlayer:_StopAudio(audio_id)
  if nil == audio_id then
    return
  end
  local playing_id = self._playing_audio_map[audio_id]
  if nil == playing_id then
    return
  end
  self._playing_audio_map[audio_id] = nil
  _SP.AudioUtil.ExecuteActionByPlayingID(playing_id)
end

function s_CSM_ORIP_SequencePlayer:_UnloadAudio(audio_id)
  if nil == audio_id then
    return
  end
  self:_StopAudio(audio_id)
  _SP.AudioUtil.ReleaseAudioEventAsset(audio_id)
end

function s_CSM_ORIP_SequencePlayer:_LoadDisplayData(display_data)
  _SP.Logger.LogFormat("[ObtainRareItems] s_CSM_ORIP_SequencePlayer:_LoadDisplayData: character_id = %s", tostring(display_data.CharacterID))
  if display_data.AcquireSequence ~= nil then
    self:_LoadSequence(display_data.AcquireSequence.SequenceID, display_data.CharacterID)
  end
end

function s_CSM_ORIP_SequencePlayer:_UnloadDisplayData(display_data)
  _SP.Logger.LogFormat("[ObtainRareItems] s_CSM_ORIP_SequencePlayer:_UnloadDisplayData: character_id = %s", tostring(display_data.CharacterID))
  if display_data.AcquireSequence ~= nil then
    self:_UnloadSequence(display_data.AcquireSequence.SequenceID)
  end
end

function s_CSM_ORIP_SequencePlayer:_UpdateCurrentDisplayData(character_id)
  character_id = character_id or 0
  if character_id <= 0 then
    _SP.Logger.LogWarn("[ObtainRareItems] s_CSM_ORIP_SequencePlayer:_UpdateCurrentDisplayData: character_id is invalid = %s", tostring(character_id))
    return
  end
  if not self._current_display_map[character_id] then
    local display_data = self._display_data[character_id]
    if nil ~= display_data then
      self:_LoadDisplayData(display_data)
      self._current_display_map[character_id] = display_data
    else
      _SP.Logger.LogWarn("[ObtainRareItems] s_CSM_ORIP_SequencePlayer:_UpdateCurrentDisplayData: Display data not found by character id = %s", tostring(character_id))
    end
  end
end

function s_CSM_ORIP_SequencePlayer:_PlayCurrentCharacterSequence()
  if not self._allow_play then
    return
  end
  if self._current_sequence == nil then
    return
  end
  if not self._loaded_sequence_map[self._current_sequence.SequenceID] or self._playing_sequence_map[self._current_sequence.SequenceID] then
    return
  end
  local display_data = self._display_data[self._current_character_id]
  if nil == display_data then
    _SP.Logger.LogWarn("[ObtainRareItems] s_CSM_ORIP_SequencePlayer:_PlayCurrentCharacterSequence: Display data not found by current character id = %s", tostring(self._current_character_id))
    return
  end
  self:_PlaySequence(self._current_sequence.SequenceID)
end

function s_CSM_ORIP_SequencePlayer:_StopCurrentCharacterSequence()
  if self._current_sequence == nil then
    return
  end
  if self._playing_sequence_map[self._current_sequence.SequenceID] then
    self:_StopSequence(self._current_sequence.SequenceID)
  end
  self._current_sequence = nil
end

function s_CSM_ORIP_SequencePlayer:_Reset()
  _SP.Logger.LogFormat("[ObtainRareItems] s_CSM_ORIP_SequencePlayer:_Reset:")
  self:_StopCurrentCharacterSequence()
  local sequence_manager = self:_GetSequenceManager()
  if nil == sequence_manager then
    return
  end
  if nil ~= self._sequence_stopped_bind_id then
    sequence_manager:UnRegisterSPSequenceStopedCallback(self._sequence_stopped_bind_id)
    self._sequence_stopped_bind_id = nil
  end
  for _, character_display_data in pairs(self._current_display_map) do
    self:_UnloadDisplayData(character_display_data)
  end
  self._current_display_map = {}
  self._current_character_id = 0
  self._current_sequence = nil
  self._allow_play = false
  self._sequence_manager = nil
end

function s_CSM_ORIP_SequencePlayer:TryPlaySequence(character_id)
  local display_data = self._display_data[character_id]
  if nil == display_data then
    _SP.Logger.LogWarn("[ObtainRareItems] s_CSM_ORIP_SequencePlayer:InitCharacter: Display data not found by character id = %s", tostring(character_id))
    return false
  end
  _SP.Logger.LogFormat("[ObtainRareItems] s_CSM_ORIP_SequencePlayer:InitCharacter: character_id = %s", tostring(character_id))
  self._current_character_id = character_id
  self:_UpdateCurrentDisplayData(character_id)
  self:_StopCurrentCharacterSequence()
  self._current_sequence = display_data.AcquireSequence
  self._allow_play = true
  self:_PlayCurrentCharacterSequence()
  return true
end

function s_CSM_ORIP_SequencePlayer:TryStopSequence()
  self:_StopCurrentCharacterSequence()
end

function s_CSM_ORIP_SequencePlayer:ReplayCurrentCharacterSequence()
  local current_sequence = self._current_sequence
  if nil == current_sequence then
    return
  end
  self:_StopCurrentCharacterSequence()
  self._current_sequence = current_sequence
  self:_PlayCurrentCharacterSequence()
end

function s_CSM_ORIP_SequencePlayer:AllowPlay(allow_play)
  self._allow_play = allow_play
  if allow_play then
    self:_PlayCurrentCharacterSequence()
  end
end

function s_CSM_ORIP_SequencePlayer:LoadAllSequenceInWaitingList(waiting_list)
  if not waiting_list then
    _SP.Logger.LogWarn("s_CSM_ORIP_SequencePlayer:LoadAll: waiting_list is nil")
    return
  end
  if next(self._loading_sequence_map) ~= nil then
    self._waiting_load_all = waiting_list:RegisterWaitingList("ORIPSequencePlayer_LoadAll")
  else
    self._waiting_load_all = nil
    _SP.Logger.LogWithGFrameNumber("[ObtainRareItems] s_CSM_ORIP_SequencePlayer:LoadAll: Sequence all loaded !")
  end
end

function s_CSM_ORIP_SequencePlayer:PreloadSequenceForCharacters(character_id_list)
  if not character_id_list then
    _SP.Logger.LogWarn("[ObtainRareItems] s_CSM_ORIP_SequencePlayer:PreloadSequenceForCharacters: character_id_list is nil")
    return
  end
  for _, character_id in ipairs(character_id_list) do
    self:_UpdateCurrentDisplayData(character_id)
  end
end

function s_CSM_ORIP_SequencePlayer:RegisterOnSequenceEnded(LuaObject, Callback, ...)
  return self.OnSequenceEnded:Register(LuaObject, Callback, ...)
end

function s_CSM_ORIP_SequencePlayer:UnRegisterOnSequenceEnded(BindID)
  self.OnSequenceEnded:UnRegister(BindID)
end

function s_CSM_ORIP_SequencePlayer:ResetSequencePlayer()
  self:_Reset()
end

return s_CSM_ORIP_SequencePlayer
