local s_CSM_G_Launcher = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local DEFAULT_INDEX = -1
local DEFAULT_SEQUENCE_ID = -1

function s_CSM_G_Launcher:OnConstruct()
  self._launch_conditions = {}
  self._finished_guides = {}
  self._finished_sequence_ids = {}
  self._pending_sequence_to_guide_ids = {}
  self._active_sequence_to_guide_ids = {}
  self._sequence_member_ids = {}
  self._sequence_occupancy = {}
  self._paused_sequence_guide_ids = {}
  self._sequence_sibling_complete_sent = {}
  self._active_guide_conditions_Active = false
  self._refreshing_active_guide_pool = false
  self._active_guide_pool_refresh_requested = false
end

function s_CSM_G_Launcher:OnInitialize()
  self:LoadTableData()
end

function s_CSM_G_Launcher:LoadTableData()
  self._finished_sequence_ids = {}
  local P_GuidePlatformTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_GuidePlatformTable)
  if not P_GuidePlatformTable then
    _SP.Logger.LogCfgError("P_GuidePlatformTable", nil, nil, "[Guide] s_CSM_G_Dispatcher:_CheckGuidePlatformTable: P_GuidePlatformTable not found!")
    return
  end
  self:_RebuildSequenceMemberIndex(P_GuidePlatformTable)
  for guide_id, guide_platform_cfg in pairs(P_GuidePlatformTable) do
    if guide_platform_cfg.IsPassively and 0 ~= guide_platform_cfg.IsPassively or self._finished_guides[guide_id] then
    elseif guide_platform_cfg.IsSaveLocal and 1 == guide_platform_cfg.IsSaveLocal then
      if self:IsFirstOpenDevice(guide_id) then
        self:_AddPendingActiveGuide(guide_id, guide_platform_cfg)
      else
        self._finished_guides[guide_id] = true
      end
    else
      self:_AddPendingActiveGuide(guide_id, guide_platform_cfg)
    end
  end
  self:_RefreshActiveGuidePool(false)
end

function s_CSM_G_Launcher:IsFirstOpenDevice(guide_id)
  local local_storage = _SP.LocalCacheManager:GetLCUserSetting(1, _SP.LocalCacheManager.SystemType.Guide, self:GetGuideStorageCacheKey(guide_id))
  _SP.Logger.LogFormat("[Guide] s_CSM_G_Launcher:IsFirstOpenDevice: guide_id %d, local_storage = %s", guide_id, tostring(local_storage))
  return nil == local_storage or "1" ~= local_storage
end

function s_CSM_G_Launcher:SyncNetData(msg)
  if not msg then
    self:_RefreshActiveGuidePool(true)
    return
  end
  local force_start_guides = {}
  for _, guide_info in pairs(msg.guide_infos or {}) do
    if guide_info.is_guide_complete then
      self._finished_guides[guide_info.guide_id] = true
      self:_RemoveActiveGuide(guide_info.guide_id)
      self:_RemovePendingActiveGuide(guide_info.guide_id)
      self:_ClearGuideEventComplete(guide_info.guide_id)
      _SP.Logger.LogFormat("[Guide] s_CSM_G_Launcher:SyncNetData: guide_id %d marked as finished from server last step id %d", guide_info.guide_id, guide_info.step_id)
    elseif guide_info.is_step_start then
      self:_RemovePendingActiveGuide(guide_info.guide_id)
      self:_RemoveActiveGuide(guide_info.guide_id)
      self:_RemovePendingActiveGuide(guide_info.guide_id)
      self:_ClearGuideEventComplete(guide_info.guide_id)
      force_start_guides[#force_start_guides + 1] = guide_info.guide_id
      _SP.Logger.LogFormat("[Guide] s_CSM_G_Launcher:SyncNetData: guide_id %d is in progress, will force start", guide_info.guide_id)
    else
      _SP.Logger.LogFormat("[Guide] s_CSM_G_Launcher:SyncNetData: unknown guide_id: %s", tostring(guide_info.guide_id))
    end
  end
  if #force_start_guides > 1 then
    _SP.Logger.LogError("[Guide] s_CSM_G_Launcher:SyncNetData: incomplete guide number error: %s", table.concat(force_start_guides, ", "))
  end
  if #force_start_guides > 0 then
    local Dispatcher = self:GetSubModuleOtherSystem("Dispatcher")
    if Dispatcher then
      Dispatcher:StartGuide(force_start_guides[1])
      Dispatcher:_TryStartWaitingGuide()
    else
      _SP.Logger.LogError("[Guide] s_CSM_G_Launcher:SyncNetData: Dispatcher sub module system not found!")
    end
  end
  self:_RefreshActiveGuidePool(true)
end

function s_CSM_G_Launcher:Clear()
  if self._active_guide_conditions_Active then
    local SysConditionMgr = self:GetSubModuleOtherSystem("ConditionMgr")
    if SysConditionMgr then
      for _, guide_ids in pairs(self._active_sequence_to_guide_ids) do
        for guide_id in pairs(guide_ids) do
          SysConditionMgr:UnRegistGuideCondition(guide_id)
        end
      end
    end
  end
  self._finished_guides = {}
  self._finished_sequence_ids = {}
  self._pending_sequence_to_guide_ids = {}
  self._active_sequence_to_guide_ids = {}
  self._sequence_member_ids = {}
  self._sequence_occupancy = {}
  self._paused_sequence_guide_ids = {}
  self._sequence_sibling_complete_sent = {}
  self._active_guide_conditions_Active = false
  self._refreshing_active_guide_pool = false
  self._active_guide_pool_refresh_requested = false
  self:_ClearGuideEventComplete()
end

function s_CSM_G_Launcher:OnGuideFinished(guide_id)
  self._finished_guides[guide_id] = true
  self:_RemoveActiveGuide(guide_id)
  self:_RemovePendingActiveGuide(guide_id)
  self:_ClearGuideEventComplete(guide_id)
  self:SaveLocalIfPossible(guide_id)
  self:_FinishOccupiedSequenceLocal(guide_id)
  self:_RefreshActiveGuidePool(self._active_guide_conditions_Active)
end

function s_CSM_G_Launcher:GetGuideStorageCacheKey(guide_id)
  return string.format("Guide_%d", guide_id)
end

function s_CSM_G_Launcher:SaveLocalIfPossible(guide_id)
  local guide_platform_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_GuidePlatformTable, guide_id)
  local result = false
  if not guide_platform_cfg then
    _SP.Logger.LogCfgError("P_GuidePlatformTable", guide_id, nil, "[Guide] s_CSM_G_Launcher:SaveLocalIfPossible: guide_platform_cfg not found for guide_id %d", guide_id)
    return result
  end
  if guide_platform_cfg.IsSaveLocal and 1 == guide_platform_cfg.IsSaveLocal then
    result = _SP.LocalCacheManager:SaveUserSetting(1, _SP.LocalCacheManager.SystemType.Guide, self:GetGuideStorageCacheKey(guide_id), "1")
  else
    result = true
  end
  if not result then
    _SP.Logger.LogError("[Guide] s_CSM_G_Launcher:SaveLocalIfPossible: failed to save local for guide_id %d", guide_id)
  end
  return result
end

function s_CSM_G_Launcher:RestartGuide(guide_id)
  local Dispatcher = self:GetSubModuleOtherSystem("Dispatcher")
  if Dispatcher then
    Dispatcher:StopGuide(guide_id, _SP.DataManager.DataEnumTypeConfig.GuideStopReason.Abort)
  end
  self:_ClearGuideEventComplete(guide_id)
  if self:IsFinished(guide_id) and not self:ClearFinishGuide(guide_id) then
    return
  end
  local guide_platform_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_GuidePlatformTable, guide_id)
  if not guide_platform_cfg then
    _SP.Logger.LogCfgError("P_GuidePlatformTable", guide_id, nil, "[Guide] s_CSM_G_Dispatcher:RestartGuide: guide_platform_cfg not found [%q]!", guide_id)
    return
  end
  self:_DetachGuideFromLaunchPool(guide_id)
  self:_AddPendingActiveGuide(guide_id, guide_platform_cfg, true)
  self:_RefreshActiveGuidePool(self._active_guide_conditions_Active)
  _SP.Logger.LogFormat("[Guide] s_CSM_G_Launcher:RestartGuide: guide_id %d requeued", guide_id)
end

function s_CSM_G_Launcher:ClearFinishGuide(guide_id)
  if not self._finished_guides[guide_id] then
    _SP.Logger.LogWarn("[Guide] s_CSM_G_Launcher:ClearFinishGuide: guide_id %d not finished, cannot clear", guide_id)
    return false
  end
  self._finished_guides[guide_id] = false
  local guide_platform_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_GuidePlatformTable, guide_id)
  if not guide_platform_cfg then
    _SP.Logger.LogCfgError("P_GuidePlatformTable", guide_id, nil, "[Guide] s_CSM_G_Dispatcher:ClearFinishGuide: guide_platform_cfg not found [%q]!", guide_id)
    return false
  end
  local sequence = self:_GetLaunchSequence(guide_id, guide_platform_cfg)
  if not self:CheckIsDefaultSequence(sequence) then
    self._finished_sequence_ids[sequence] = nil
  end
  return true
end

function s_CSM_G_Launcher:IsFinished(guide_id)
  return self._finished_guides and self._finished_guides[guide_id]
end

function s_CSM_G_Launcher:_IsKeyGuideCfg(cfg)
  return nil ~= cfg and not not cfg.IsKeyGuide
end

function s_CSM_G_Launcher:_IsSaveLocalGuideCfg(cfg)
  return nil ~= cfg and 1 == cfg.IsSaveLocal
end

function s_CSM_G_Launcher:_IsSequenceMemberCfg(cfg)
  if not cfg then
    return false
  end
  if cfg.IsPassively and 0 ~= cfg.IsPassively then
    return false
  end
  if self:_IsKeyGuideCfg(cfg) or self:_IsSaveLocalGuideCfg(cfg) then
    return false
  end
  local sequence = self:_NormalizeGuideActiveSequence(cfg.GuideActiveSequence)
  return not self:CheckIsDefaultSequence(sequence)
end

function s_CSM_G_Launcher:_GetLaunchSequence(guide_id, cfg)
  cfg = cfg or _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_GuidePlatformTable, guide_id)
  if not cfg then
    return DEFAULT_SEQUENCE_ID
  end
  if self:_IsKeyGuideCfg(cfg) or self:_IsSaveLocalGuideCfg(cfg) then
    return DEFAULT_SEQUENCE_ID
  end
  return self:_NormalizeGuideActiveSequence(cfg.GuideActiveSequence)
end

function s_CSM_G_Launcher:_RebuildSequenceMemberIndex(P_GuidePlatformTable)
  self._sequence_member_ids = {}
  if not P_GuidePlatformTable then
    return
  end
  for guide_id, cfg in pairs(P_GuidePlatformTable) do
    if self:_IsSequenceMemberCfg(cfg) then
      local sequence = self:_NormalizeGuideActiveSequence(cfg.GuideActiveSequence)
      local members = self._sequence_member_ids[sequence]
      if not members then
        members = {}
        self._sequence_member_ids[sequence] = members
      end
      members[guide_id] = true
    end
  end
end

function s_CSM_G_Launcher:_FindOccupiedSequence(guide_id)
  for sequence, occupying_id in pairs(self._sequence_occupancy) do
    if occupying_id == guide_id then
      return sequence
    end
  end
  return nil
end

function s_CSM_G_Launcher:_ClearSequenceOccupancy(sequence)
  self._sequence_occupancy[sequence] = nil
  self._paused_sequence_guide_ids[sequence] = nil
  self._sequence_sibling_complete_sent[sequence] = nil
end

function s_CSM_G_Launcher:TryOccupySequenceOnWaiting(guide_id)
  local cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_GuidePlatformTable, guide_id)
  if not self:_IsSequenceMemberCfg(cfg) then
    return true
  end
  local sequence = self:_NormalizeGuideActiveSequence(cfg.GuideActiveSequence)
  if self._sequence_occupancy[sequence] then
    _SP.Logger.LogFormat("[Guide] s_CSM_G_Launcher:TryOccupySequenceOnWaiting: sequence %s occupied by %s, reject %s", tostring(sequence), tostring(self._sequence_occupancy[sequence]), tostring(guide_id))
    return false
  end
  self._sequence_occupancy[sequence] = guide_id
  self._sequence_sibling_complete_sent[sequence] = nil
  local paused = {}
  local members = self._sequence_member_ids[sequence]
  if members then
    for member_id in pairs(members) do
      if member_id ~= guide_id and not self:IsFinished(member_id) then
        paused[member_id] = true
        self:_DetachGuideFromLaunchPool(member_id)
      end
    end
  end
  self._paused_sequence_guide_ids[sequence] = paused
  _SP.Logger.LogFormat("[Guide] s_CSM_G_Launcher:TryOccupySequenceOnWaiting: guide_id %s occupied sequence %s", tostring(guide_id), tostring(sequence))
  return true
end

function s_CSM_G_Launcher:OnSequenceMemberStepCompleteSent(guide_id)
  local sequence = self:_FindOccupiedSequence(guide_id)
  if not sequence then
    return
  end
  if self._sequence_sibling_complete_sent[sequence] then
    return
  end
  self._sequence_sibling_complete_sent[sequence] = true
  local network = self:GetSubModuleOtherSystem("NetWork")
  local paused = self._paused_sequence_guide_ids[sequence]
  if not network or not paused then
    return
  end
  for sibling_id in pairs(paused) do
    if sibling_id ~= guide_id and not self:IsFinished(sibling_id) then
      network:ReqGuideStepComplete(sibling_id)
    end
  end
end

function s_CSM_G_Launcher:OnSequenceOccupancyReleased(guide_id)
  local sequence = self:_FindOccupiedSequence(guide_id)
  if not sequence then
    return
  end
  local paused = self._paused_sequence_guide_ids[sequence]
  self:_ClearSequenceOccupancy(sequence)
  if paused then
    for sibling_id in pairs(paused) do
      if not self:IsFinished(sibling_id) then
        local sibling_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_GuidePlatformTable, sibling_id)
        if sibling_cfg then
          self:_AddPendingActiveGuide(sibling_id, sibling_cfg)
        end
      end
    end
  end
  self:_RefreshActiveGuidePool(self._active_guide_conditions_Active)
  _SP.Logger.LogFormat("[Guide] s_CSM_G_Launcher:OnSequenceOccupancyReleased: guide_id %s released sequence %s", tostring(guide_id), tostring(sequence))
end

function s_CSM_G_Launcher:_FinishOccupiedSequenceLocal(guide_id)
  local sequence = self:_FindOccupiedSequence(guide_id)
  if not sequence then
    return
  end
  
  local function finish_member(member_id)
    if self:IsFinished(member_id) then
      return
    end
    self._finished_guides[member_id] = true
    self:_DetachGuideFromLaunchPool(member_id)
    self:_ClearGuideEventComplete(member_id)
  end
  
  local members = self._sequence_member_ids[sequence]
  if members then
    for member_id in pairs(members) do
      finish_member(member_id)
    end
  end
  local paused = self._paused_sequence_guide_ids[sequence]
  if paused then
    for member_id in pairs(paused) do
      finish_member(member_id)
    end
  end
  self._finished_sequence_ids[sequence] = true
  self:_ClearSequenceOccupancy(sequence)
  _SP.Logger.LogFormat("[Guide] s_CSM_G_Launcher:_FinishOccupiedSequenceLocal: guide_id %s finished sequence %s", tostring(guide_id), tostring(sequence))
end

function s_CSM_G_Launcher:LoadGuideEvents()
  self:_RefreshActiveGuidePool(true)
end

function s_CSM_G_Launcher:OnCoreTick(_DeltaTime)
  if self._active_guide_pool_refresh_requested then
    self._active_guide_pool_refresh_requested = false
    self:_RefreshActiveGuidePool(true)
  end
end

function s_CSM_G_Launcher:OnUnInitialize()
end

function s_CSM_G_Launcher:_RefreshActiveGuidePoolInternal(need_sync_condition)
  local old_active_guide_ids = {}
  for _, guide_ids in pairs(self._active_sequence_to_guide_ids) do
    for guide_id in pairs(guide_ids) do
      old_active_guide_ids[guide_id] = true
    end
  end
  local next_active = self:_BuildActiveGuidePool()
  if not need_sync_condition then
    return
  end
  local next_active_guide_ids = {}
  for _, guide_ids in pairs(next_active) do
    for guide_id in pairs(guide_ids) do
      next_active_guide_ids[guide_id] = true
    end
  end
  self:_UpdateActiveGuideConditions(old_active_guide_ids, next_active_guide_ids)
end

function s_CSM_G_Launcher:_RefreshActiveGuidePool(need_sync_condition)
  if self._refreshing_active_guide_pool then
    self._active_guide_pool_refresh_requested = true
    return
  end
  self._refreshing_active_guide_pool = true
  self._active_guide_pool_refresh_requested = false
  self:_RefreshActiveGuidePoolInternal(need_sync_condition)
  self._refreshing_active_guide_pool = false
end

function s_CSM_G_Launcher:_UpdateActiveGuideConditions(old_active_guide_ids, next_active_guide_ids)
  local SysConditionMgr = self:GetSubModuleOtherSystem("ConditionMgr")
  if not SysConditionMgr then
    _SP.Logger.LogError("[Guide] s_CSM_G_Launcher:_RefreshActiveGuidePool: ConditionMgr sub module system not found!")
    return
  end
  if not self._active_guide_conditions_Active then
    for guide_id in pairs(next_active_guide_ids) do
      local cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_GuidePlatformTable, guide_id)
      if cfg then
        SysConditionMgr:RegistGuideCondition(cfg)
      end
    end
    SysConditionMgr:ActivatePendingEvents()
    self._active_guide_conditions_Active = true
    return
  end
  for guide_id in pairs(old_active_guide_ids) do
    if not next_active_guide_ids[guide_id] then
      SysConditionMgr:UnRegistGuideCondition(guide_id)
    end
  end
  for guide_id in pairs(next_active_guide_ids) do
    if not old_active_guide_ids[guide_id] then
      local cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_GuidePlatformTable, guide_id)
      if cfg then
        SysConditionMgr:RegistGuideCondition(cfg)
      end
    end
  end
  SysConditionMgr:ActivatePendingEvents()
end

function s_CSM_G_Launcher:_CalculateActiveSequenceWindow()
  local active_sequences = {}
  local pending_sequences = {}
  for sequence in pairs(self._pending_sequence_to_guide_ids) do
    if not self:CheckIsDefaultSequence(sequence) then
      pending_sequences[#pending_sequences + 1] = sequence
    end
  end
  table.sort(pending_sequences)
  for sequence in pairs(self._active_sequence_to_guide_ids) do
    if not self:CheckIsDefaultSequence(sequence) and self._active_sequence_to_guide_ids[sequence] then
      active_sequences[#active_sequences + 1] = sequence
    end
  end
  table.sort(active_sequences)
  local max_count = self:_GetMaxActiveGuideSequenceCount()
  local max_interval = self:_GetMaxActiveGuideSequenceInterval()
  local evicted_sequences = {}
  local active_set = {}
  for _, sequence in ipairs(active_sequences) do
    active_set[sequence] = true
  end
  while max_count ~= DEFAULT_INDEX and max_count < #active_sequences do
    local sequence = table.remove(active_sequences, 1)
    evicted_sequences[#evicted_sequences + 1] = sequence
    active_set[sequence] = nil
  end
  local pending_index = 1
  while max_count == DEFAULT_INDEX or max_count > #active_sequences do
    local sequence = pending_sequences[pending_index]
    pending_index = pending_index + 1
    if not sequence then
      break
    end
    if not active_set[sequence] then
      active_set[sequence] = true
      active_sequences[#active_sequences + 1] = sequence
    end
  end
  table.sort(active_sequences)
  while #active_sequences > 0 and max_interval ~= DEFAULT_INDEX and max_interval <= active_sequences[#active_sequences] - active_sequences[1] do
    local sequence = table.remove(active_sequences, 1)
    evicted_sequences[#evicted_sequences + 1] = sequence
    active_set[sequence] = nil
    while max_count == DEFAULT_INDEX or max_count > #active_sequences do
      local next_sequence = pending_sequences[pending_index]
      pending_index = pending_index + 1
      if not next_sequence then
        break
      end
      if self._pending_sequence_to_guide_ids[next_sequence] and not active_set[next_sequence] then
        active_set[next_sequence] = true
        active_sequences[#active_sequences + 1] = next_sequence
        table.sort(active_sequences)
        break
      end
    end
  end
  return active_sequences, evicted_sequences
end

function s_CSM_G_Launcher:_FinishEvictedSequence(sequence)
  local active_guide_ids = self._active_sequence_to_guide_ids[sequence]
  local pending_guide_ids = self._pending_sequence_to_guide_ids[sequence]
  local paused_guide_ids = self._paused_sequence_guide_ids[sequence]
  local guide_ids = active_guide_ids or pending_guide_ids
  if not guide_ids and not paused_guide_ids then
    return
  end
  guide_ids = guide_ids or {}
  if active_guide_ids and pending_guide_ids then
    for guide_id in pairs(pending_guide_ids) do
      guide_ids[guide_id] = true
    end
    _SP.Logger.LogError("[Guide] s_CSM_G_Launcher:_FinishEvictedSequence: sequence exists in both active and pending: %s", tostring(sequence))
  end
  if paused_guide_ids then
    for guide_id in pairs(paused_guide_ids) do
      guide_ids[guide_id] = true
    end
  end
  self._active_sequence_to_guide_ids[sequence] = nil
  self._pending_sequence_to_guide_ids[sequence] = nil
  self._finished_sequence_ids[sequence] = true
  self:_ClearSequenceOccupancy(sequence)
  local network = self:GetSubModuleOtherSystem("NetWork")
  for guide_id in pairs(guide_ids) do
    local guide_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_GuidePlatformTable, guide_id)
    if self:_IsSequenceMemberCfg(guide_cfg) then
      self._finished_guides[guide_id] = true
      self:_ClearGuideEventComplete(guide_id)
      if network then
        network:ReqGuideStepComplete(guide_id)
      end
    end
  end
  _SP.Logger.LogWithGFrameNumber("[Guide] s_CSM_G_Launcher:_FinishEvictedSequence sequence: %s", tostring(sequence))
end

function s_CSM_G_Launcher:_BuildActiveGuidePool()
  local next_active = {}
  local active_sequences, evicted_sequences = self:_CalculateActiveSequenceWindow()
  for _, sequence in ipairs(evicted_sequences) do
    self:_FinishEvictedSequence(sequence)
  end
  for _, sequence in ipairs(active_sequences) do
    local pending_guide_ids = self._pending_sequence_to_guide_ids[sequence]
    if pending_guide_ids then
      local active_guide_ids = self._active_sequence_to_guide_ids[sequence]
      if active_guide_ids then
        for guide_id in pairs(pending_guide_ids) do
          active_guide_ids[guide_id] = true
        end
      else
        self._active_sequence_to_guide_ids[sequence] = pending_guide_ids
      end
      self._pending_sequence_to_guide_ids[sequence] = nil
    end
    next_active[sequence] = self._active_sequence_to_guide_ids[sequence]
  end
  local pending_default_guide_ids = self._pending_sequence_to_guide_ids[DEFAULT_SEQUENCE_ID]
  if pending_default_guide_ids then
    local active_default_guide_ids = self._active_sequence_to_guide_ids[DEFAULT_SEQUENCE_ID]
    if active_default_guide_ids then
      for guide_id in pairs(pending_default_guide_ids) do
        active_default_guide_ids[guide_id] = true
      end
    else
      self._active_sequence_to_guide_ids[DEFAULT_SEQUENCE_ID] = pending_default_guide_ids
    end
    self._pending_sequence_to_guide_ids[DEFAULT_SEQUENCE_ID] = nil
  end
  if self._active_sequence_to_guide_ids[DEFAULT_SEQUENCE_ID] then
    next_active[DEFAULT_SEQUENCE_ID] = self._active_sequence_to_guide_ids[DEFAULT_SEQUENCE_ID]
  end
  return next_active
end

function s_CSM_G_Launcher:_AddPendingActiveGuide(guide_id, guide_platform_cfg, force_pending)
  local sequence = self:_GetLaunchSequence(guide_id, guide_platform_cfg)
  local active_guide_ids = self._active_sequence_to_guide_ids[sequence]
  if not force_pending and active_guide_ids then
    active_guide_ids[guide_id] = true
    return
  end
  local guide_ids = self._pending_sequence_to_guide_ids[sequence]
  if not guide_ids then
    guide_ids = {}
    self._pending_sequence_to_guide_ids[sequence] = guide_ids
  end
  guide_ids[guide_id] = true
  _SP.Logger.LogWithGFrameNumber("[Guide] s_CSM_G_Launcher:_AddPendingActiveGuide guide_id: %s", tostring(guide_id))
end

function s_CSM_G_Launcher:_RemovePendingActiveGuide(guide_id)
  local guide_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_GuidePlatformTable, guide_id)
  if not guide_cfg then
    return
  end
  local sequence = self:_GetLaunchSequence(guide_id, guide_cfg)
  local guide_ids = self._pending_sequence_to_guide_ids[sequence]
  if guide_ids then
    guide_ids[guide_id] = nil
    if nil == next(guide_ids) then
      self._pending_sequence_to_guide_ids[sequence] = nil
    end
  end
  _SP.Logger.LogWithGFrameNumber("[Guide] s_CSM_G_Launcher:_RemovePendingActiveGuide guide_id: %s", tostring(guide_id))
end

function s_CSM_G_Launcher:_DetachGuideFromLaunchPool(guide_id)
  self:_RemovePendingActiveGuide(guide_id)
  local guide_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_GuidePlatformTable, guide_id)
  if guide_cfg then
    local sequence = self:_GetLaunchSequence(guide_id, guide_cfg)
    local guide_ids = self._active_sequence_to_guide_ids[sequence]
    if guide_ids then
      guide_ids[guide_id] = nil
      if nil == next(guide_ids) then
        self._active_sequence_to_guide_ids[sequence] = nil
      end
    end
  end
  local SysConditionMgr = self:GetSubModuleOtherSystem("ConditionMgr")
  if SysConditionMgr then
    SysConditionMgr:UnRegistGuideCondition(guide_id)
  end
end

function s_CSM_G_Launcher:_RemoveActiveGuide(guide_id)
  local guide_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_GuidePlatformTable, guide_id)
  if not guide_cfg then
    return
  end
  local sequence = self:_GetLaunchSequence(guide_id, guide_cfg)
  local guide_ids = self._active_sequence_to_guide_ids[sequence]
  if guide_ids then
    guide_ids[guide_id] = nil
    if nil == next(guide_ids) then
      self._active_sequence_to_guide_ids[sequence] = nil
      if not self:CheckIsDefaultSequence(sequence) and not self._sequence_occupancy[sequence] then
        self._finished_sequence_ids[sequence] = true
      end
    end
  end
  _SP.Logger.LogWithGFrameNumber("[Guide] s_CSM_G_Launcher:_RemoveActiveGuide guide_id: %s", tostring(guide_id))
end

function s_CSM_G_Launcher:_NormalizeGuideActiveSequence(sequence)
  if self:CheckIsDefaultSequence(sequence) then
    return DEFAULT_SEQUENCE_ID
  end
  return math.floor(sequence)
end

function s_CSM_G_Launcher:CheckIsDefaultSequence(sequence)
  return type(sequence) ~= "number" or sequence <= 0
end

function s_CSM_G_Launcher:_ClearGuideEventComplete(guide_id)
  local SysConditionMgr = self:GetSubModuleOtherSystem("ConditionMgr")
  if SysConditionMgr then
    SysConditionMgr:ClearGuideEventComplete(guide_id)
  end
end

function s_CSM_G_Launcher:_GetMaxActiveGuideSequenceCount()
  local guide_constants = self.SubModuleConfig and self.SubModuleConfig.GuideConstants or nil
  local constant_id = guide_constants and (guide_constants.MaxActiveGuideSequenceCount or guide_constants.MaxActiveGuidePoolSize) or nil
  if type(constant_id) ~= "number" then
    return DEFAULT_INDEX
  end
  local constants_parser = self:GetSubModuleOtherSystem("ConstansParser")
  if not constants_parser then
    return DEFAULT_INDEX
  end
  local max_active_sequence_count = constants_parser:GetGuideConstant(constant_id)
  if type(max_active_sequence_count) ~= "number" then
    return DEFAULT_INDEX
  end
  if max_active_sequence_count < 1 then
    return DEFAULT_INDEX
  end
  return math.floor(max_active_sequence_count)
end

function s_CSM_G_Launcher:_GetMaxActiveGuideSequenceInterval()
  local guide_constants = self.SubModuleConfig and self.SubModuleConfig.GuideConstants or nil
  local constant_id = guide_constants and (guide_constants.MaxActiveGuideSequenceInterval or guide_constants.MaxActiveGuidePoolIDInterval) or nil
  if type(constant_id) ~= "number" then
    return DEFAULT_INDEX
  end
  local constants_parser = self:GetSubModuleOtherSystem("ConstansParser")
  if not constants_parser then
    return DEFAULT_INDEX
  end
  local max_active_sequence_interval = constants_parser:GetGuideConstant(constant_id)
  if type(max_active_sequence_interval) ~= "number" then
    return DEFAULT_INDEX
  end
  if max_active_sequence_interval == DEFAULT_INDEX then
    return DEFAULT_INDEX
  end
  if max_active_sequence_interval < 1 then
    return DEFAULT_INDEX
  end
  return math.floor(max_active_sequence_interval)
end

return s_CSM_G_Launcher
