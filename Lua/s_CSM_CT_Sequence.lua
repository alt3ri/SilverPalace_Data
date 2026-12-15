local SequenceState = {
  None = 1,
  Loading = 2,
  Loaded = 3,
  Playing = 4,
  Unloading = 5
}
local SequenceData = {}
SequenceData.__metatable = false
SequenceData.__index = SequenceData

function SequenceData:__newindex(key, value)
  _SP.Logger.LogWarn("[CharacterTrainingSequenceData] Can't add new member (key = %s, value = %s) !", tostring(key), tostring(value))
end

function SequenceData:__tostring()
  return self:GetNameForLog()
end

function SequenceData.New(sequence_id, audio_id)
  if type(sequence_id) ~= "number" then
    _SP.Logger.LogWarn("SequenceData.New: Invalid sequence id = %s", tostring(sequence_id))
    return nil
  end
  local instance = setmetatable({
    ID = sequence_id,
    State = SequenceState.None,
    AudioID = audio_id,
    AudioPlayingID = -1,
    BindID = -1,
    OwnerCharacterID = 0
  }, SequenceData)
  return instance
end

function SequenceData:GetStateName()
  return _SP.FindValueKeyInTbl(SequenceState, self.State) or string.format("UnknownState(%s)", tostring(self.State))
end

function SequenceData:OnLoadBegin(bind_id)
  if self.State ~= SequenceState.None then
    _SP.Logger.LogWarn("SequenceData:OnLoadBegin: Invalid current state = %s", self:GetStateName())
    return false
  end
  self.State = SequenceState.Loading
  self.BindID = bind_id or -1
  return true
end

function SequenceData:OnLoadEnd()
  if self.State ~= SequenceState.Loading then
    _SP.Logger.LogWarn("SequenceData:OnLoadEnd: Invalid current state = %s", self:GetStateName())
    return false
  end
  self.State = SequenceState.Loaded
  self.BindID = -1
  return true
end

function SequenceData:OnLoadCancel()
  if self.State ~= SequenceState.Loading then
    _SP.Logger.LogWarn("SequenceData:OnLoadCancel: Invalid current state = %s", self:GetStateName())
    return false
  end
  self.State = SequenceState.None
  self.BindID = -1
  return true
end

function SequenceData:OnPlayBegin()
  if self.State ~= SequenceState.Loaded then
    _SP.Logger.LogWarn("SequenceData:OnPlayBegin: Invalid current state = %s", self:GetStateName())
    return false
  end
  self.State = SequenceState.Playing
  return true
end

function SequenceData:OnPlayEnd()
  if self.State ~= SequenceState.Playing then
    _SP.Logger.LogWarn("SequenceData:OnPlayEnd: Invalid current state = %s", self:GetStateName())
    return false
  end
  self.State = SequenceState.Loaded
  return true
end

function SequenceData:OnUnloadBegin(bind_id)
  if self.State ~= SequenceState.Loaded then
    _SP.Logger.LogWarn("SequenceData:OnUnloadBegin: Invalid current state = %s", self:GetStateName())
    return false
  end
  self.State = SequenceState.Unloading
  self.BindID = bind_id or -1
  return true
end

function SequenceData:OnUnloadEnd()
  if self.State ~= SequenceState.Unloading then
    _SP.Logger.LogWarn("SequenceData:OnUnloadEnd: Invalid current state = %s", self:GetStateName())
    return false
  end
  self.State = SequenceState.None
  self.BindID = -1
  return true
end

function SequenceData:IsLoading()
  return self.State == SequenceState.Loading
end

function SequenceData:IsLoaded()
  return self.State == SequenceState.Loaded or self.State == SequenceState.Playing
end

function SequenceData:IsPlaying()
  return self.State == SequenceState.Playing
end

function SequenceData:IsUnloading()
  return self.State == SequenceState.Unloading
end

function SequenceData:GetNameForLog()
  return string.format("SequenceData(ID: %s, State: %s, AudioID: %s)", tostring(self.ID), self:GetStateName(), tostring(self.AudioID))
end

local SwitchSequenceData = {}
SwitchSequenceData.__metatable = false
SwitchSequenceData.__index = SwitchSequenceData

function SwitchSequenceData:__newindex(key, value)
  _SP.Logger.LogWarn("[CharacterTrainingSwitchSequenceData] Can't add new member (key = %s, value = %s) !", tostring(key), tostring(value))
end

function SwitchSequenceData:__tostring()
  return "SwitchSequenceData"
end

function SwitchSequenceData.New()
  local instance = setmetatable({
    SwitchCharacterSequenceMap = {},
    SwitchFunctionSequenceMatrix = {}
  }, SwitchSequenceData)
  return instance
end

function SwitchSequenceData:GetSwitchCharacterSequence(training_func)
  return self.SwitchCharacterSequenceMap[training_func]
end

function SwitchSequenceData:AddSwitchCharacterSequence(training_func, sequence_data)
  self.SwitchCharacterSequenceMap[training_func] = sequence_data
end

function SwitchSequenceData:GetSwitchFunctionSequence(training_func_from, training_func_to)
  local sequence_data_map = self.SwitchFunctionSequenceMatrix[training_func_from]
  return nil ~= sequence_data_map and sequence_data_map[training_func_to] or nil
end

function SwitchSequenceData:AddSwitchFunctionSequence(training_func_from, training_func_to, sequence_data)
  local sequence_data_map = self.SwitchFunctionSequenceMatrix[training_func_from]
  if nil == sequence_data_map then
    sequence_data_map = {}
    self.SwitchFunctionSequenceMatrix[training_func_from] = sequence_data_map
  end
  sequence_data_map[training_func_to] = sequence_data
end

local ContextData = {}
ContextData.__metatable = false
ContextData.__index = ContextData

function ContextData:__newindex(key, value)
  _SP.Logger.LogWarn("[CharacterTrainingSequenceManagementContext] Can't add new member (key = %s, value = %s) !", tostring(key), tostring(value))
end

function ContextData:__tostring()
  return "CharacterTrainingSequenceManagementContext"
end

function ContextData.New()
  local instance
  instance = setmetatable({
    _load_tier_max = 1,
    _load_cooldown_map = {
      [0] = 1,
      [1] = 2,
      [2] = 3
    },
    _keep_tier_max = 2,
    _unload_countdown = 3,
    _previous_inst_id = 0,
    _current_inst_id = 0,
    _next_inst_id = 0,
    _previous_training_func = _SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.None,
    _current_training_func = _SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.None,
    _next_training_func = _SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.None,
    _loading_sequence_data = {},
    _loading_tier = -1,
    _loaded_tier_elapsed = 0,
    _loaded_sequence_elapsed = {}
  }, ContextData)
  return instance
end

function ContextData:GetLoadTierMax()
  return self._load_tier_max
end

function ContextData:SetLoadTierMax(tier_max, cooldown)
  if tier_max < 0 then
    return false
  end
  self._load_tier_max = tier_max
  if type(cooldown) == "number" then
    self._load_cooldown_map[tier_max] = cooldown
  end
  if tier_max > self._keep_tier_max then
    self._keep_tier_max = tier_max
  end
  return true
end

function ContextData:GetLoadCooldown(tier)
  return self._load_cooldown_map[tier] or 0
end

function ContextData:GetKeepTierMax()
  return self._keep_tier_max
end

function ContextData:SetKeepTierMax(tier_max)
  if tier_max < self._load_tier_max then
    return false
  end
  self._keep_tier_max = tier_max
  return true
end

function ContextData:GetUnloadCountdown()
  return self._unload_countdown
end

function ContextData:SetUnloadCountdown(countdown)
  if countdown < 0 then
    return false
  end
  self._unload_countdown = countdown
  return true
end

function ContextData:GetPreviousInstID()
  return self._previous_inst_id
end

function ContextData:GetCurrentInstID()
  return self._current_inst_id
end

function ContextData:GetNextInstID()
  return self._next_inst_id
end

function ContextData:SetNextInstID(inst_id)
  if self._current_inst_id == inst_id then
    return false
  end
  self._next_inst_id = inst_id
  return true
end

function ContextData:IsSwitchingCharacter()
  return 0 ~= self._next_inst_id
end

function ContextData:GetPrepareInstID()
  if self:IsSwitchingCharacter() then
    return self._next_inst_id
  else
    return self._current_inst_id
  end
end

function ContextData:OnSwitchCharacterFinish()
  if not self:IsSwitchingCharacter() then
    return false
  end
  self._previous_inst_id = self._current_inst_id
  self._current_inst_id = self._next_inst_id
  self._next_inst_id = 0
  return true
end

function ContextData:GetPreviousTrainingFunction()
  return self._previous_training_func
end

function ContextData:GetCurrentTrainingFunction()
  return self._current_training_func
end

function ContextData:GetNextTrainingFunction()
  return self._next_training_func
end

function ContextData:SetNextTrainingFunction(training_func)
  if self._current_training_func == training_func then
    return false
  end
  self._next_training_func = training_func
  return true
end

function ContextData:IsSwitchingFunction()
  return self._next_training_func ~= _SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.None
end

function ContextData:GetPrepareTrainingFunction()
  if self:IsSwitchingFunction() then
    return self._next_training_func
  else
    return self._current_training_func
  end
end

function ContextData:OnSwitchFunctionFinish()
  if not self:IsSwitchingFunction() then
    return false
  end
  self._previous_training_func = self._current_training_func
  self._current_training_func = self._next_training_func
  self._next_training_func = _SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.None
  return true
end

function ContextData:MarkPrepareSequence(sequence_data)
  if nil == sequence_data then
    return false
  end
  if nil ~= self._prepare_sequence_data then
    _SP.Logger.LogWarn("ContextData:MarkPrepareSequence: Can't prepare %s during another prepare %s", sequence_data:GetNameForLog(), self._prepare_sequence_data:GetNameForLog())
    return false
  end
  rawset(self, "_prepare_sequence_data", sequence_data)
  return true
end

function ContextData:IsPrepareSequence(sequence_data)
  if self._prepare_sequence_data == nil then
    return false
  end
  if nil ~= sequence_data then
    return self._prepare_sequence_data.ID == sequence_data.ID
  end
  return true
end

function ContextData:IsPrepareSequenceReady()
  return self._prepare_sequence_data ~= nil and self._prepare_sequence_data:IsLoaded()
end

function ContextData:ClearPrepareSequence()
  local prepare_sequence_data = self._prepare_sequence_data
  rawset(self, "_prepare_sequence_data", nil)
  return prepare_sequence_data
end

function ContextData:DiscardSwitch()
  local prepare_sequence_data = self:ClearPrepareSequence()
  self._next_inst_id = 0
  self._next_training_func = _SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.None
  return prepare_sequence_data
end

function ContextData:GetLoadingSequenceList(tier)
  return self._loading_sequence_data[tier]
end

function ContextData:SetLoadingSequence(tier, sequence_data)
  if tier > self._load_tier_max then
    return false
  end
  if nil == sequence_data then
    return false
  end
  if sequence_data:IsUnloading() then
    return false
  end
  local sequence_data_list = self._loading_sequence_data[tier]
  if nil == sequence_data_list then
    sequence_data_list = {}
    self._loading_sequence_data[tier] = sequence_data_list
  end
  for _, existing_sequence_data in ipairs(sequence_data_list) do
    if existing_sequence_data.ID == sequence_data.ID then
      return false
    end
  end
  sequence_data_list[#sequence_data_list + 1] = sequence_data
  if not sequence_data:IsLoaded() and (not self:IsLoading() or tier < self:GetLoadingTier()) then
    self:SetLoadingTier(tier)
  end
  return true
end

function ContextData:RemoveLoadingSequence(sequence_data)
  local removed = false
  for _, sequence_data_list in pairs(self._loading_sequence_data) do
    for i = #sequence_data_list, 1, -1 do
      if sequence_data_list[i] == sequence_data then
        table.remove(sequence_data_list, i)
        removed = true
      end
    end
  end
  return removed
end

function ContextData:ClearLoadingSequence()
  for _, sequence_data_list in pairs(self._loading_sequence_data) do
    _SP.SPUtil.ResetTable(sequence_data_list)
  end
  self:ResetLoadingTier()
end

function ContextData:GetLoadingTier()
  return self._loading_tier
end

function ContextData:IsLoading()
  return self._loading_tier > -1
end

function ContextData:SetLoadingTier(loading_tier)
  if loading_tier > self._load_tier_max then
    return false
  end
  self._loading_tier = loading_tier
  self:ResetLoadedTierElapsed()
  return true
end

function ContextData:ResetLoadingTier()
  self:SetLoadingTier(-1)
end

function ContextData:GetLoadedTierElapsed()
  return self._loaded_tier_elapsed
end

function ContextData:IsLoadingTierAllLoaded()
  if not self:IsLoading() then
    return false
  end
  local sequence_data_list = self._loading_sequence_data[self._loading_tier]
  if nil == sequence_data_list or 0 == #sequence_data_list then
    return true
  end
  for _, sequence_data in ipairs(sequence_data_list) do
    if not sequence_data:IsLoaded() then
      return false
    end
  end
  return true
end

function ContextData:AppendLoadedTierElapsed(delta_secs)
  if not self:IsLoading() then
    return false
  end
  if not self:IsLoadingTierAllLoaded() then
    return false
  end
  self._loaded_tier_elapsed = self._loaded_tier_elapsed + delta_secs
  return self._loaded_tier_elapsed >= self:GetLoadCooldown(self:GetLoadingTier())
end

function ContextData:ResetLoadedTierElapsed()
  self._loaded_tier_elapsed = 0
end

function ContextData:MarkSequenceToUnload(sequence_data)
  if nil == sequence_data then
    return false
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_CT_Sequence:MarkSequenceToUnload: %s", sequence_data:GetNameForLog())
  self._loaded_sequence_elapsed[sequence_data] = 0
  return true
end

function ContextData:IsSequenceToUnload(sequence_data)
  return self._loaded_sequence_elapsed[sequence_data] ~= nil
end

function ContextData:UnMarkSequenceToUnload(sequence_data)
  if self._loaded_sequence_elapsed[sequence_data] == nil then
    return false
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_CT_Sequence:UnMarkSequenceToUnload: %s", sequence_data:GetNameForLog())
  self._loaded_sequence_elapsed[sequence_data] = nil
  return true
end

function ContextData:AppendLoadedSequenceElapsed(delta_secs, out_unload_sequence_list)
  if type(out_unload_sequence_list) ~= "table" then
    out_unload_sequence_list = {}
  end
  local unload_cooldown = self:GetUnloadCountdown()
  for sequence_data, elapsed in pairs(self._loaded_sequence_elapsed) do
    local new_elapsed = elapsed + delta_secs
    self._loaded_sequence_elapsed[sequence_data] = new_elapsed
    if unload_cooldown <= new_elapsed and sequence_data:IsLoaded() and not self:IsPrepareSequence(sequence_data) and not sequence_data:IsUnloading() then
      out_unload_sequence_list[#out_unload_sequence_list + 1] = sequence_data
    end
  end
  return out_unload_sequence_list
end

local s_CSM_CT_Sequence = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_CT_Sequence:OnConstruct()
  self._data_system = self:GetSubModuleOtherSystem("Data")
  self._sequence_data_map = {}
  self._switch_sequence_data_map = {}
  self._character_tab_sequence_map = {}
  self._skin_switch_sequence_data_map = {}
  self._skin_character_tab_sequence_map = {}
  self._context = ContextData.New()
  self._is_preparing_exit = false
  self._collect_garbage_flag = false
  self._switch_ready_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._exit_ready_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function s_CSM_CT_Sequence:OnSystemFunctionConstruct(params, waiting_list)
  self:_InitializeData()
end

function s_CSM_CT_Sequence:OnInitialize()
end

function s_CSM_CT_Sequence:OnCoreTick(delta_time)
  self:_TickLoadingSequence(delta_time)
  if self._collect_garbage_flag == true then
    self._collect_garbage_flag = false
  end
end

function s_CSM_CT_Sequence:OnUnInitialize()
  self:_CancelLoadingSequencesOnUnInitialize()
  self._context:ClearPrepareSequence()
  self:PrepareExit()
  self._collect_garbage_flag = false
end

function s_CSM_CT_Sequence:_GetSequenceData(sequence_id, try)
  local sequence_data = self._sequence_data_map[sequence_id]
  if nil == sequence_data and not try then
    _SP.Logger.LogWarn("s_CSM_CT_Sequence:_GetSequenceData: Sequence data not found by id = %s", tostring(sequence_id))
  end
  return sequence_data
end

function s_CSM_CT_Sequence:_AddSequenceData(sequence_id, audio_id, character_id)
  local sequence_data = self._sequence_data_map[sequence_id]
  if nil ~= sequence_data then
    return sequence_data
  end
  sequence_data = SequenceData.New(sequence_id, audio_id)
  if nil ~= sequence_data then
    sequence_data.OwnerCharacterID = character_id
    self._sequence_data_map[sequence_id] = sequence_data
  end
  return sequence_data
end

function s_CSM_CT_Sequence:_GetSwitchSequenceData(character_id, try)
  local switch_sequence_data = self._switch_sequence_data_map[character_id]
  if nil == switch_sequence_data and not try then
    _SP.Logger.LogWarn("s_CSM_CT_Sequence:_GetSwitchSequenceData: Switch sequence data not found by id = %s", tostring(character_id))
  end
  return switch_sequence_data
end

function s_CSM_CT_Sequence:_HasSwitchSequenceData(character_id, skin_id)
  if nil ~= skin_id and 0 ~= skin_id and nil ~= self._skin_switch_sequence_data_map[skin_id] then
    return true
  end
  return nil ~= self._switch_sequence_data_map[character_id]
end

function s_CSM_CT_Sequence:_AddSwitchSequenceData(character_id)
  local switch_sequence_data = self._switch_sequence_data_map[character_id]
  if nil ~= switch_sequence_data then
    return switch_sequence_data
  end
  switch_sequence_data = SwitchSequenceData.New()
  self._switch_sequence_data_map[character_id] = switch_sequence_data
  return switch_sequence_data
end

function s_CSM_CT_Sequence:_GetTabSequenceMap(character_id, try)
  local tab_sequence_map = self._character_tab_sequence_map[character_id]
  if nil == tab_sequence_map and not try then
    _SP.Logger.LogWarn("s_CSM_CT_Sequence:_GetTabSequenceMap: Tab sequence map not found by character id = %s", tostring(character_id))
  end
  return tab_sequence_map
end

function s_CSM_CT_Sequence:_AddTabSequenceMap(character_id)
  local tab_sequence_map = self._character_tab_sequence_map[character_id]
  if nil ~= tab_sequence_map then
    return tab_sequence_map
  end
  tab_sequence_map = {}
  self._character_tab_sequence_map[character_id] = tab_sequence_map
  return tab_sequence_map
end

function s_CSM_CT_Sequence:_GetTabFunctionSequenceList(character_id, training_tab, skin_id, try)
  if nil ~= skin_id and 0 ~= skin_id then
    local skin_tab_sequence_map = self._skin_character_tab_sequence_map[skin_id]
    local skin_sequence_list = nil ~= skin_tab_sequence_map and skin_tab_sequence_map[training_tab] or nil
    if nil ~= skin_sequence_list then
      return skin_sequence_list
    end
  end
  local tab_sequence_map = self:_GetTabSequenceMap(character_id, try)
  if nil == tab_sequence_map then
    return nil
  end
  local sequence_list = tab_sequence_map[training_tab]
  if nil == sequence_list and not try then
    _SP.Logger.LogWarn("s_CSM_CT_Sequence:_GetTabFunctionSequenceList: Tab function sequence list not found by character id = %s and training tab = %s", tostring(character_id), self._data_system:GetTrainingTabName(training_tab))
  end
  return sequence_list
end

function s_CSM_CT_Sequence:_AddTabFunctionSequence(character_id, training_func_from, training_func_to, sequence_data)
  local training_tab_from = self._data_system:GetTrainingTabByFunction(training_func_from, true)
  if nil == training_tab_from then
    return false
  end
  local training_tab_to = self._data_system:GetTrainingTabByFunction(training_func_to, true)
  if nil == training_tab_to then
    return false
  end
  if training_tab_from ~= training_tab_to then
    return false
  end
  local tab_sequence_map = self:_AddTabSequenceMap(character_id)
  local sequence_list = tab_sequence_map[training_tab_from]
  if nil == sequence_list then
    sequence_list = {}
    tab_sequence_map[training_tab_from] = sequence_list
  end
  sequence_list[#sequence_list + 1] = sequence_data
  return true
end

function s_CSM_CT_Sequence:_GetSwitchCharacterSequence(character_id, training_func, skin_id, try)
  if training_func == _SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.Select and self._data_system:GetCurrentTrainingTab() ~= _SP.DataManager.DataEnumTypeConfig.CharacterTrainingTab.Identity then
    training_func = self._data_system:GetTrainingTabEntryFunction(self._data_system:GetCurrentTrainingTab())
  end
  local sequence_data
  if nil ~= skin_id and 0 ~= skin_id then
    local skin_switch_sequence_data = self._skin_switch_sequence_data_map[skin_id]
    if nil ~= skin_switch_sequence_data then
      sequence_data = nil ~= training_func and skin_switch_sequence_data:GetSwitchCharacterSequence(training_func) or nil
    end
  end
  if nil == sequence_data then
    local switch_sequence_data = self:_GetSwitchSequenceData(character_id, try)
    if nil == switch_sequence_data then
      return nil
    end
    sequence_data = nil ~= training_func and switch_sequence_data:GetSwitchCharacterSequence(training_func) or nil
  end
  if nil == sequence_data and not try then
    _SP.Logger.LogWarn("s_CSM_CT_Sequence:_GetSwitchCharacterSequence: Switch character sequence not found by character id = %s and training function = %s", tostring(character_id), self._data_system:GetTrainingFunctionName(training_func))
  end
  return sequence_data
end

function s_CSM_CT_Sequence:_AddSwitchCharacterSequence(character_id, training_func, sequence_data)
  local switch_sequence_data = self:_AddSwitchSequenceData(character_id)
  if switch_sequence_data:GetSwitchCharacterSequence(training_func) ~= nil then
    return false
  end
  switch_sequence_data:AddSwitchCharacterSequence(training_func, sequence_data)
  return true
end

function s_CSM_CT_Sequence:_GetSwitchFunctionSequence(character_id, training_func_from, training_func_to, skin_id, try)
  local sequence_data
  if nil ~= skin_id and 0 ~= skin_id then
    local skin_switch_sequence_data = self._skin_switch_sequence_data_map[skin_id]
    if nil ~= skin_switch_sequence_data then
      sequence_data = skin_switch_sequence_data:GetSwitchFunctionSequence(training_func_from, training_func_to)
    end
  end
  if nil == sequence_data then
    local switch_sequence_data = self:_GetSwitchSequenceData(character_id, try)
    if nil == switch_sequence_data then
      return nil
    end
    sequence_data = switch_sequence_data:GetSwitchFunctionSequence(training_func_from, training_func_to)
  end
  if nil == sequence_data and not try then
    _SP.Logger.LogWarn("s_CSM_CT_Sequence:_GetSwitchFunctionSequence: Switch function sequence not found by character id = %s and from training function = %s and to training function = %s", tostring(character_id), self._data_system:GetTrainingFunctionName(training_func_from), self._data_system:GetTrainingFunctionName(training_func_to))
  end
  return sequence_data
end

function s_CSM_CT_Sequence:_AddSwitchFunctionSequence(character_id, training_func_from, training_func_to, sequence_data)
  local switch_sequence_data = self:_AddSwitchSequenceData(character_id)
  switch_sequence_data:AddSwitchFunctionSequence(training_func_from, training_func_to, sequence_data)
  self:_AddTabFunctionSequence(character_id, training_func_from, training_func_to, sequence_data)
end

function s_CSM_CT_Sequence:_AddSkinSwitchSequenceData(skin_id)
  local switch_sequence_data = self._skin_switch_sequence_data_map[skin_id]
  if nil ~= switch_sequence_data then
    return switch_sequence_data
  end
  switch_sequence_data = SwitchSequenceData.New()
  self._skin_switch_sequence_data_map[skin_id] = switch_sequence_data
  return switch_sequence_data
end

function s_CSM_CT_Sequence:_MakeSkinTabSequenceMap(skin_id)
  local tab_sequence_map = self._skin_character_tab_sequence_map[skin_id]
  if nil ~= tab_sequence_map then
    return tab_sequence_map
  end
  tab_sequence_map = {}
  local base_tab_sequence_map = self._character_tab_sequence_map[self:_GetSkinOwnerCharacterID(skin_id)]
  if nil ~= base_tab_sequence_map then
    for training_tab, sequence_list in pairs(base_tab_sequence_map) do
      local copied_list = {}
      for index, sequence_data in ipairs(sequence_list) do
        copied_list[index] = sequence_data
      end
      tab_sequence_map[training_tab] = copied_list
    end
  end
  self._skin_character_tab_sequence_map[skin_id] = tab_sequence_map
  return tab_sequence_map
end

function s_CSM_CT_Sequence:_AddSkinTabFunctionSequence(skin_id, training_func_from, training_func_to, sequence_data)
  local training_tab_from = self._data_system:GetTrainingTabByFunction(training_func_from, true)
  if nil == training_tab_from then
    return false
  end
  local training_tab_to = self._data_system:GetTrainingTabByFunction(training_func_to, true)
  if nil == training_tab_to then
    return false
  end
  if training_tab_from ~= training_tab_to then
    return false
  end
  local tab_sequence_map = self._skin_character_tab_sequence_map[skin_id]
  if nil == tab_sequence_map then
    tab_sequence_map = self:_MakeSkinTabSequenceMap(skin_id)
  end
  local sequence_list = tab_sequence_map[training_tab_from]
  if nil == sequence_list then
    sequence_list = {}
    tab_sequence_map[training_tab_from] = sequence_list
  end
  sequence_list[#sequence_list + 1] = sequence_data
  return true
end

function s_CSM_CT_Sequence:_GetSkinOwnerCharacterID(skin_id)
  local skin_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CharacterSkinTable, skin_id)
  return nil ~= skin_cfg and math.tointeger(skin_cfg.CharacterID) or 0
end

function s_CSM_CT_Sequence:_InitializeData()
  local switch_character_sequence_table = self._data_system:GetSwitchCharacterSequenceTable()
  if nil ~= switch_character_sequence_table then
    for _, row in pairs(switch_character_sequence_table) do
      if nil == row.CharacterID then
        _SP.Logger.LogWarn("s_CSM_CT_Sequence:_InitializeData: C_SwitchCharacterSequenceTable column CharacterID is empty at row with ID = %s", tostring(row.ID))
      elseif nil == row.Function then
        _SP.Logger.LogWarn("s_CSM_CT_Sequence:_InitializeData: C_SwitchCharacterSequenceTable column Function is empty at row with ID = %s", tostring(row.ID))
      elseif nil == row.SequenceID then
        _SP.Logger.LogWarn("s_CSM_CT_Sequence:_InitializeData: C_SwitchCharacterSequenceTable column SequenceID is empty at row with ID = %s", tostring(row.ID))
      else
        local sequence_data = self:_AddSequenceData(row.SequenceID, row.AudioID, row.CharacterID)
        if nil ~= sequence_data and not self:_AddSwitchCharacterSequence(row.CharacterID, row.Function, sequence_data) then
          _SP.Logger.LogWarn("s_CSM_CT_Sequence:_InitializeData: C_SwitchCharacterSequenceTable duplicated Function found at row with ID = %s", tostring(row.ID))
        end
      end
    end
  end
  local switch_function_sequence_table = self._data_system:GetSwitchFunctionSequenceTable()
  if nil ~= switch_function_sequence_table then
    for _, row in pairs(switch_function_sequence_table) do
      if nil == row.CharacterID then
        _SP.Logger.LogWarn("s_CSM_CT_Sequence:_InitializeData: C_SwitchFunctionSequenceTable column CharacterID is empty at row with ID = %s", tostring(row.ID))
      elseif nil == row.FunctionFrom then
        _SP.Logger.LogWarn("s_CSM_CT_Sequence:_InitializeData: C_SwitchFunctionSequenceTable column FunctionFrom is empty at row with ID = %s", tostring(row.ID))
      elseif nil == row.FunctionTo then
        _SP.Logger.LogWarn("s_CSM_CT_Sequence:_InitializeData: C_SwitchFunctionSequenceTable column FunctionTo is empty at row with ID = %s", tostring(row.ID))
      elseif nil == row.SequenceID then
        _SP.Logger.LogWarn("s_CSM_CT_Sequence:_InitializeData: C_SwitchFunctionSequenceTable column SequenceID is empty at row with ID = %s", tostring(row.ID))
      else
        local sequence_data = self:_AddSequenceData(row.SequenceID, row.AudioID, row.CharacterID)
        if nil ~= sequence_data then
          if nil == self:_GetSwitchFunctionSequence(row.CharacterID, row.FunctionFrom, row.FunctionTo, nil, true) then
            self:_AddSwitchFunctionSequence(row.CharacterID, row.FunctionFrom, row.FunctionTo, sequence_data)
          else
            _SP.Logger.LogWarn("s_CSM_CT_Sequence:_InitializeData: C_SwitchFunctionSequenceTable duplicated FunctionFrom and FunctionTo found at row with ID = %s", tostring(row.ID))
          end
        end
      end
    end
  end
  self:_InitializeSkinSequenceData()
end

function s_CSM_CT_Sequence:_InitializeSkinSequenceData()
  local skin_character_sequence_table = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SkinCharacterSequenceTable)
  if nil ~= skin_character_sequence_table then
    for _, row in pairs(skin_character_sequence_table) do
      if nil == row.SkinID then
        _SP.Logger.LogWarn("s_CSM_CT_Sequence:_InitializeSkinSequenceData: C_SkinCharacterSequenceTable column SkinID is empty at row with ID = %s", tostring(row.ID))
      elseif nil == row.Function then
        _SP.Logger.LogWarn("s_CSM_CT_Sequence:_InitializeSkinSequenceData: C_SkinCharacterSequenceTable column Function is empty at row with ID = %s", tostring(row.ID))
      elseif nil == row.SequenceID then
        _SP.Logger.LogWarn("s_CSM_CT_Sequence:_InitializeSkinSequenceData: C_SkinCharacterSequenceTable column SequenceID is empty at row with ID = %s", tostring(row.ID))
      else
        local sequence_data = self:_AddSequenceData(row.SequenceID, row.AudioID, self:_GetSkinOwnerCharacterID(row.SkinID))
        if nil ~= sequence_data then
          local skin_switch_sequence_data = self:_AddSkinSwitchSequenceData(row.SkinID)
          if nil == skin_switch_sequence_data:GetSwitchCharacterSequence(row.Function) then
            skin_switch_sequence_data:AddSwitchCharacterSequence(row.Function, sequence_data)
          else
            _SP.Logger.LogWarn("s_CSM_CT_Sequence:_InitializeSkinSequenceData: C_SkinCharacterSequenceTable duplicated Function found at row with ID = %s", tostring(row.ID))
          end
        end
      end
    end
  end
  local skin_function_sequence_table = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SkinFunctionSequenceTable)
  if nil ~= skin_function_sequence_table then
    for _, row in pairs(skin_function_sequence_table) do
      if nil == row.SkinID then
        _SP.Logger.LogWarn("s_CSM_CT_Sequence:_InitializeSkinSequenceData: C_SkinFunctionSequenceTable column SkinID is empty at row with ID = %s", tostring(row.ID))
      elseif nil == row.FunctionFrom then
        _SP.Logger.LogWarn("s_CSM_CT_Sequence:_InitializeSkinSequenceData: C_SkinFunctionSequenceTable column FunctionFrom is empty at row with ID = %s", tostring(row.ID))
      elseif nil == row.FunctionTo then
        _SP.Logger.LogWarn("s_CSM_CT_Sequence:_InitializeSkinSequenceData: C_SkinFunctionSequenceTable column FunctionTo is empty at row with ID = %s", tostring(row.ID))
      elseif nil == row.SequenceID then
        _SP.Logger.LogWarn("s_CSM_CT_Sequence:_InitializeSkinSequenceData: C_SkinFunctionSequenceTable column SequenceID is empty at row with ID = %s", tostring(row.ID))
      else
        local sequence_data = self:_AddSequenceData(row.SequenceID, row.AudioID, self:_GetSkinOwnerCharacterID(row.SkinID))
        if nil ~= sequence_data then
          local skin_switch_sequence_data = self:_AddSkinSwitchSequenceData(row.SkinID)
          if nil == skin_switch_sequence_data:GetSwitchFunctionSequence(row.FunctionFrom, row.FunctionTo) then
            skin_switch_sequence_data:AddSwitchFunctionSequence(row.FunctionFrom, row.FunctionTo, sequence_data)
            self:_AddSkinTabFunctionSequence(row.SkinID, row.FunctionFrom, row.FunctionTo, sequence_data)
          else
            _SP.Logger.LogWarn("s_CSM_CT_Sequence:_InitializeSkinSequenceData: C_SkinFunctionSequenceTable duplicated FunctionFrom and FunctionTo found at row with ID = %s", tostring(row.ID))
          end
        end
      end
    end
  end
end

function s_CSM_CT_Sequence:_GetSequenceManager()
  if self._sequence_manager ~= nil then
    return self._sequence_manager
  end
  local SPSequenceManagerModule = self:GetOtherSubModule("SPSequenceManager")
  if nil == SPSequenceManagerModule then
    _SP.Logger.LogWarn("s_CSM_CT_Sequence:_GetSequenceManager: Module \"SPSequenceManager\" not found !")
    return nil
  end
  self._sequence_manager = SPSequenceManagerModule:GetSubModuleSystem("SPSequenceManager")
  if self._sequence_manager == nil then
    _SP.Logger.LogWarn("s_CSM_CT_Sequence:_GetSequenceManager: System \"SPSequenceManager\" not found !")
    return nil
  end
  return self._sequence_manager
end

function s_CSM_CT_Sequence:_LoadSequence(sequence_data)
  if sequence_data.State ~= SequenceState.None then
    return false
  end
  local sequence_manager = self:_GetSequenceManager()
  if nil == sequence_manager then
    return false
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_CT_Sequence:_LoadSequence: %s", sequence_data:GetNameForLog())
  if not sequence_manager:LoadSPCharacterShowSequence(sequence_data.ID, sequence_data.OwnerCharacterID) then
    _SP.Logger.LogWarn("s_CSM_CT_Sequence:_LoadSequence: s_Common_SPSequenceManager:LoadSPCharacterShowSequence(%s, %s) returns false", tostring(sequence_data.ID), tostring(sequence_data.OwnerCharacterID))
    return false
  end
  sequence_manager:PrestreamTextures(sequence_data.ID)
  sequence_data:OnLoadBegin(sequence_manager:RegisterSPSequenceLoadedCallback(sequence_data.ID, self, self._OnSequenceLoaded))
  return true
end

function s_CSM_CT_Sequence:_OnSequenceLoaded(sequence_id)
  _SP.Logger.LogWithGFrameNumber("s_CSM_CT_Sequence:_OnSequenceLoaded: %s", tostring(sequence_id))
  local sequence_data = self:_GetSequenceData(sequence_id)
  if nil == sequence_data then
    return
  end
  local sequence_manager = self:_GetSequenceManager()
  if nil ~= sequence_manager and sequence_data.BindID > -1 then
    sequence_manager:UnRegisterSPSequenceLoadedCallback(sequence_id, sequence_data.BindID)
  end
  sequence_data:OnLoadEnd()
  if self._is_preparing_exit then
    self:_UnloadSequence(sequence_data)
    return
  end
  if self._context:IsPrepareSequence(sequence_data) then
    self:_CheckSwitchReady()
  elseif self._context:IsSequenceToUnload(sequence_data) then
    self:_UnloadSequence(sequence_data)
  end
end

function s_CSM_CT_Sequence:_PlaySequence(sequence_data)
  if sequence_data.State ~= SequenceState.Loaded then
    return false
  end
  local sequence_manager = self:_GetSequenceManager()
  if nil == sequence_manager then
    return false
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_CT_Sequence:_PlaySequence: %s", sequence_data:GetNameForLog())
  sequence_manager:PlaySPSequence(sequence_data.ID)
  if nil ~= sequence_data.AudioID then
    sequence_data.AudioPlayingID = _SP.AudioUtil.PlayAudioAt2DSync(sequence_data.AudioID, "s_CSM_CT_Sequence")
  end
  sequence_data:OnPlayBegin()
  return true
end

function s_CSM_CT_Sequence:_StopSequence(sequence_data)
  if sequence_data.State ~= SequenceState.Playing then
    return false
  end
  local sequence_manager = self:_GetSequenceManager()
  if nil == sequence_manager then
    return false
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_CT_Sequence:_StopSequence: %s", sequence_data:GetNameForLog())
  sequence_manager:StopSPSequence(sequence_data.ID)
  if -1 ~= sequence_data.AudioPlayingID then
    _SP.AudioUtil.StopPlayAudio(sequence_data.AudioPlayingID, "s_CSM_CT_Sequence")
    sequence_data.AudioPlayingID = -1
  end
  sequence_data:OnPlayEnd()
  return true
end

function s_CSM_CT_Sequence:_UnloadSequence(sequence_data)
  if not sequence_data:IsLoaded() then
    return false
  end
  self._context:RemoveLoadingSequence(sequence_data)
  if sequence_data:IsPlaying() then
    self:_StopSequence(sequence_data)
  end
  local sequence_manager = self:_GetSequenceManager()
  if nil == sequence_manager then
    return false
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_CT_Sequence:_UnloadSequence: %s", sequence_data:GetNameForLog())
  sequence_manager:UnPrestreamTextures(sequence_data.ID)
  sequence_manager:UnLoadSPSequence(sequence_data.ID)
  sequence_data:OnUnloadBegin(sequence_manager:RegisterSPSequenceUnloadedCallback(sequence_data.ID, self, self._OnSequenceUnloaded))
  return true
end

function s_CSM_CT_Sequence:_CancelLoadingSequencesOnUnInitialize()
  local sequence_manager = self:_GetSequenceManager()
  if nil == sequence_manager then
    return
  end
  for _, sequence_data in pairs(self._sequence_data_map) do
    if sequence_data:IsLoading() then
      _SP.Logger.LogWithGFrameNumber("s_CSM_CT_Sequence:_CancelLoadingSequencesOnUnInitialize: %s", sequence_data:GetNameForLog())
      if sequence_data.BindID > -1 then
        sequence_manager:UnRegisterSPSequenceLoadedCallback(sequence_data.ID, sequence_data.BindID)
      end
      sequence_manager:UnPrestreamTextures(sequence_data.ID)
      sequence_manager:UnLoadSPSequence(sequence_data.ID)
      self._context:UnMarkSequenceToUnload(sequence_data)
      sequence_data:OnLoadCancel()
    end
  end
end

function s_CSM_CT_Sequence:_OnSequenceUnloaded(sequence_id)
  _SP.Logger.LogWithGFrameNumber("s_CSM_CT_Sequence:_OnSequenceUnloaded: %s", tostring(sequence_id))
  self._collect_garbage_flag = true
  local sequence_data = self:_GetSequenceData(sequence_id)
  if nil == sequence_data then
    return
  end
  local sequence_manager = self:_GetSequenceManager()
  if nil ~= sequence_manager and sequence_data.BindID > -1 then
    sequence_manager:UnRegisterSPSequenceUnloadedCallback(sequence_id, sequence_data.BindID)
  end
  sequence_data:OnUnloadEnd()
  self._context:UnMarkSequenceToUnload(sequence_data)
  if self._is_preparing_exit then
    self:_CheckExitReady()
  elseif self._context:IsPrepareSequence(sequence_data) then
    self:_LoadSequence(sequence_data)
  end
end

function s_CSM_CT_Sequence:_GetSequenceDataToSwitch(character_from, character_to, training_func_from, training_func_to, character_to_skin_id)
  if character_from == character_to and training_func_from == training_func_to then
    return self._current_sequence_data
  end
  local sequence_data
  if training_func_from ~= training_func_to then
    sequence_data = self:_GetSwitchFunctionSequence(character_to, training_func_from, training_func_to, character_to_skin_id, true)
  end
  if nil == sequence_data and (character_from ~= character_to or self._current_sequence_data == nil) then
    sequence_data = self:_GetSwitchCharacterSequence(character_to, training_func_to, character_to_skin_id, true)
  end
  return sequence_data
end

function s_CSM_CT_Sequence:_GetCurrentSequenceData()
  return self._current_sequence_data
end

function s_CSM_CT_Sequence:_SetCurrentSequenceData(sequence_data)
  if self._current_sequence_data == sequence_data then
    return false
  end
  self._current_sequence_data = sequence_data
  return true
end

function s_CSM_CT_Sequence:_PrepareNextSequence()
  local switching_character = self._context:IsSwitchingCharacter()
  local switching_function = self._context:IsSwitchingFunction()
  if not switching_character and not switching_function then
    return false
  end
  local prepare_inst_id = self._context:GetPrepareInstID()
  local character_to = self._data_system:GetCharacterTableID(prepare_inst_id)
  if nil == character_to then
    self:_OnSwitchReady()
    return true
  end
  local prepare_character_data = self._data_system:GetCharacterData(prepare_inst_id)
  local character_to_skin_id = nil ~= prepare_character_data and prepare_character_data.skin_id or nil
  local sequence_data = self:_GetSequenceDataToSwitch(self._data_system:GetCharacterTableID(self._context:GetCurrentInstID()) or 0, character_to, self._context:GetCurrentTrainingFunction(), self._context:GetPrepareTrainingFunction(), character_to_skin_id)
  if nil == sequence_data then
    self:_OnSwitchReady()
    return true
  end
  if not self._context:MarkPrepareSequence(sequence_data) or sequence_data:IsLoaded() then
    self:_OnSwitchReady()
    return true
  end
  if sequence_data:IsLoading() or sequence_data:IsUnloading() then
    return true
  end
  return self:_LoadSequence(sequence_data)
end

function s_CSM_CT_Sequence:_FillSequenceTier(tier_base, tier_max, character_from, character_to, character_to_skin_id, tab_cfg_list, current_tab_index, current_training_func, out_sequence_tier_map)
  if not self:_HasSwitchSequenceData(character_to, character_to_skin_id) then
    return
  end
  if character_from ~= character_to then
    local switch_character_sequence_data = self:_GetSequenceDataToSwitch(character_from, character_to, current_training_func, current_training_func, character_to_skin_id)
    if nil ~= switch_character_sequence_data and (nil == out_sequence_tier_map[switch_character_sequence_data] or tier_base < out_sequence_tier_map[switch_character_sequence_data]) then
      out_sequence_tier_map[switch_character_sequence_data] = tier_base
    end
  end
  local max_tab_diff = tier_max - tier_base
  local tab_start = math.max(1, current_tab_index - max_tab_diff)
  local tab_end = math.min(#tab_cfg_list, current_tab_index + max_tab_diff)
  for tab_index = tab_start, tab_end do
    local tab_cfg = tab_cfg_list[tab_index]
    local tab_diff = math.abs(current_tab_index - tab_index)
    local tab_tier = tier_base + tab_diff
    if tab_diff > 0 and tier_max >= tab_tier then
      local switch_tab_sequence_data = self:_GetSequenceDataToSwitch(character_from, character_to, current_training_func, tab_cfg.EntryFunction, character_to_skin_id)
      if nil ~= switch_tab_sequence_data then
        out_sequence_tier_map[switch_tab_sequence_data] = tab_tier
      end
    end
    local tab_func_tier = tab_tier + 1
    if tier_max >= tab_func_tier then
      local tab_function_sequence_list = self:_GetTabFunctionSequenceList(character_to, tab_cfg.Tab, character_to_skin_id, true)
      if nil ~= tab_function_sequence_list then
        for _, tab_function_sequence_data in ipairs(tab_function_sequence_list) do
          if nil == out_sequence_tier_map[tab_function_sequence_data] or tab_func_tier < out_sequence_tier_map[tab_function_sequence_data] then
            out_sequence_tier_map[tab_function_sequence_data] = tab_func_tier
          end
        end
      end
    end
  end
end

function s_CSM_CT_Sequence:_UpdateLoadingSequence()
  local tier_max = self._context:GetKeepTierMax()
  local current_inst_id = self._context:GetCurrentInstID()
  local current_character_index = self._data_system:GetCharacterIndex(current_inst_id)
  if nil == current_character_index then
    _SP.Logger.LogWarn("s_CSM_CT_Sequence:_UpdateLoadingSequence: Character index not found by instance id = %s", tostring(current_inst_id))
    return
  end
  local character_data_list = self._data_system:GetCharacterDataList()
  local current_character_data = character_data_list[current_character_index]
  if nil == current_character_data then
    _SP.Logger.LogWarn("s_CSM_CT_Sequence:_UpdateLoadingSequence: Character data not found by index = %s in list = %s", tostring(current_character_index), _SP.TableToString(character_data_list, 1))
    return
  end
  local current_training_func = self._context:GetCurrentTrainingFunction()
  local current_training_tab = self._data_system:GetTrainingTabByFunction(current_training_func)
  if nil == current_training_tab then
    _SP.Logger.LogWarn("s_CSM_CT_Sequence:_UpdateLoadingSequence: Training tab not found by training function = %s", self._data_system:GetTrainingFunctionName(current_training_func))
    return
  end
  local current_tab_index = self._data_system:GetTrainingTabIndex(current_training_tab)
  if nil == current_tab_index then
    _SP.Logger.LogWarn("s_CSM_CT_Sequence:_UpdateLoadingSequence: Training tab index not found by training tab = %s", self._data_system:GetTrainingTabName(current_training_tab))
    return
  end
  local tab_cfg_list = self.ParentSubModule:BorrowTempTable()
  self._data_system:GetCurrentTrainingTabConfigList(tab_cfg_list)
  local sequence_tier_map = self.ParentSubModule:BorrowTempTable()
  local current_sequence_data = self:_GetCurrentSequenceData()
  if nil ~= current_sequence_data then
    sequence_tier_map[current_sequence_data] = 0
  end
  for tier = 0, tier_max do
    local character_data_left = current_character_index > tier and character_data_list[current_character_index - tier] or nil
    if nil ~= character_data_left then
      self:_FillSequenceTier(tier, tier_max, current_character_data.character_id, character_data_left.character_id, character_data_left.skin_id, tab_cfg_list, current_tab_index, current_training_func, sequence_tier_map)
    end
    local character_data_right = character_data_list[current_character_index + tier]
    if nil ~= character_data_right and character_data_right ~= character_data_left then
      self:_FillSequenceTier(tier, tier_max, current_character_data.character_id, character_data_right.character_id, character_data_right.skin_id, tab_cfg_list, current_tab_index, current_training_func, sequence_tier_map)
    end
  end
  self._context:SetLoadingTier(0)
  for tier = 0, tier_max do
    local sequence_data_list = self._context:GetLoadingSequenceList(tier)
    if nil ~= sequence_data_list then
      local write_index = 0
      for i = 1, #sequence_data_list do
        local sequence_data = sequence_data_list[i]
        local new_tier = sequence_tier_map[sequence_data]
        if nil ~= new_tier then
          self._context:UnMarkSequenceToUnload(sequence_data)
          if new_tier == tier then
            sequence_tier_map[sequence_data] = nil
            write_index = write_index + 1
            sequence_data_list[write_index] = sequence_data
          end
        elseif sequence_data:IsLoaded() or sequence_data:IsLoading() then
          self._context:MarkSequenceToUnload(sequence_data)
        end
      end
      for i = #sequence_data_list, write_index + 1, -1 do
        sequence_data_list[i] = nil
      end
    end
  end
  for sequence_data, tier in pairs(sequence_tier_map) do
    self._context:UnMarkSequenceToUnload(sequence_data)
    self._context:SetLoadingSequence(tier, sequence_data)
  end
  self.ParentSubModule:ReturnTempTable(sequence_tier_map)
  self.ParentSubModule:ReturnTempTable(tab_cfg_list)
end

function s_CSM_CT_Sequence:_TickLoadingSequence(delta_secs)
  if self._is_preparing_exit then
    return
  end
  if self._context:AppendLoadedTierElapsed(delta_secs) then
    local next_tier = self._context:GetLoadingTier() + 1
    if next_tier > self._context:GetLoadTierMax() then
      self._context:ResetLoadingTier()
    else
      local need_load_sequence_list = self._context:GetLoadingSequenceList(next_tier)
      if nil ~= need_load_sequence_list and #need_load_sequence_list > 0 then
        for _, sequence_data in ipairs(need_load_sequence_list) do
          self:_LoadSequence(sequence_data)
        end
      end
      self._context:SetLoadingTier(next_tier)
    end
  end
  local need_unload_sequence_list = self.ParentSubModule:BorrowTempTable()
  self._context:AppendLoadedSequenceElapsed(delta_secs, need_unload_sequence_list)
  for _, sequence_data in ipairs(need_unload_sequence_list) do
    self:_UnloadSequence(sequence_data)
  end
  self.ParentSubModule:ReturnTempTable(need_unload_sequence_list)
end

function s_CSM_CT_Sequence:_CheckSwitchReady()
  if not self._context:IsPrepareSequenceReady() then
    return
  end
  self:_OnSwitchReady()
end

function s_CSM_CT_Sequence:_OnSwitchReady()
  _SP.Logger.LogWithGFrameNumber("s_CSM_CT_Sequence:_OnSwitchReady")
  local character_id = self._context:GetPrepareInstID()
  local training_func = self._context:GetPrepareTrainingFunction()
  self._switch_ready_delegate:Broadcast(character_id, training_func)
end

function s_CSM_CT_Sequence:_CheckExitReady()
  if not self._is_preparing_exit then
    return
  end
  for _, sequence_data in pairs(self._sequence_data_map) do
    if sequence_data.State ~= SequenceState.None then
      return
    end
  end
  self:_OnExitReady()
end

function s_CSM_CT_Sequence:_OnExitReady()
  _SP.Logger.LogWithGFrameNumber("s_CSM_CT_Sequence:_OnExitReady")
  self._exit_ready_delegate:Broadcast()
end

function s_CSM_CT_Sequence:IsPrepareSequence()
  return self._context:IsPrepareSequence()
end

function s_CSM_CT_Sequence:IsPlayingSequence()
  return self._current_sequence_data ~= nil and self._current_sequence_data:IsPlaying()
end

function s_CSM_CT_Sequence:PrepareSwitch(inst_id, training_func)
  if self._context:IsPrepareSequence() then
    _SP.Logger.LogWarn("s_CSM_CT_Sequence:PrepareSwitch: Can't prepare another switch inst_id = %s, training_func = %s", tostring(inst_id), tostring(training_func))
    return false
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_CT_Sequence:PrepareSwitch: inst_id = %s, training_func = %s", tostring(inst_id), tostring(training_func))
  self._context:SetNextInstID(inst_id)
  self._context:SetNextTrainingFunction(training_func)
  return self:_PrepareNextSequence()
end

function s_CSM_CT_Sequence:ApplySwitch()
  _SP.Logger.LogWithGFrameNumber("s_CSM_CT_Sequence:ApplySwitch: inst_id = %s, training_func = %s", tostring(self._context:GetPrepareInstID()), tostring(self._context:GetPrepareTrainingFunction()))
  local current_sequence_data = self:_GetCurrentSequenceData()
  local next_sequence_data = self._context:ClearPrepareSequence()
  if current_sequence_data ~= next_sequence_data and (nil ~= next_sequence_data or self._context:IsSwitchingCharacter()) then
    if nil ~= current_sequence_data and current_sequence_data:IsPlaying() then
      self:_StopSequence(current_sequence_data)
    end
    if nil ~= next_sequence_data then
      self:_PlaySequence(next_sequence_data)
      self:_SetCurrentSequenceData(next_sequence_data)
    end
  end
  self._context:OnSwitchCharacterFinish()
  self._context:OnSwitchFunctionFinish()
  self:_UpdateLoadingSequence()
end

function s_CSM_CT_Sequence:DiscardSwitch()
  _SP.Logger.LogWithGFrameNumber("s_CSM_CT_Sequence:DiscardSwitch: inst_id = %s, training_func = %s", tostring(self._context:GetPrepareInstID()), tostring(self._context:GetPrepareTrainingFunction()))
  local prepare_sequence_data = self._context:DiscardSwitch()
  if nil == prepare_sequence_data or prepare_sequence_data == self._current_sequence_data then
    return
  end
  if prepare_sequence_data:IsLoading() or prepare_sequence_data:IsLoaded() then
    self._context:MarkSequenceToUnload(prepare_sequence_data)
  end
end

function s_CSM_CT_Sequence:PrepareExit()
  if self._is_preparing_exit then
    return
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_CT_Sequence:PrepareExit")
  self._is_preparing_exit = true
  for _, sequence_data in pairs(self._sequence_data_map) do
    if sequence_data:IsLoaded() then
      self:_UnloadSequence(sequence_data)
    end
  end
  self:_SetCurrentSequenceData(nil)
  self:_CheckExitReady()
end

function s_CSM_CT_Sequence:RegisterSwitchReadyDelegate(lua_object, callback, ...)
  return self._switch_ready_delegate:Register(lua_object, callback, ...)
end

function s_CSM_CT_Sequence:UnRegisterSwitchReadyDelegate(bind_id)
  self._switch_ready_delegate:UnRegister(bind_id)
end

function s_CSM_CT_Sequence:RegisterExitReadyDelegate(lua_object, callback, ...)
  return self._exit_ready_delegate:Register(lua_object, callback, ...)
end

function s_CSM_CT_Sequence:UnRegisterExitReadyDelegate(bind_id)
  self._exit_ready_delegate:UnRegister(bind_id)
end

function s_CSM_CT_Sequence:JumpToConstellationPoint(from_point_index, to_point_index)
  _SP.Logger.LogWithGFrameNumber("s_CSM_CT_Sequence:_JumpToConstellationPoint from_point_index : %d, to_point_index : %d", from_point_index, to_point_index)
  local characterData = self.ParentSubModule:GetCurrentCharacterData()
  local characterID = characterData and characterData.character_id or 0
  local skinID = characterData and characterData.skin_id or nil
  if self._sequence_manager and self:_GetSwitchFunctionSequence(characterID, _SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.Cognito, _SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.CognitoActive, skinID, true) ~= nil then
    self._sequence_manager:Constellation_JumpTo(from_point_index, to_point_index)
  end
end

return s_CSM_CT_Sequence
