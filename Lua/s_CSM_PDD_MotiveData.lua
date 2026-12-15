local MotiveDataClass = require("Module/CommonSubModule/SubModule_PlayerDetailData/ModuleSystem/Utils/MotiveData")
local s_CSM_PDD_MotiveData = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_PDD_MotiveData:OnConstruct(waitingList)
  self.CharacterDataSystem = self:_GetSystem("CharacterData")
  self.CharacterOutsideAttributeSystem = self:_GetSystem("CharacterOutsideAttribute")
  
  local function ParseMotiveConstNumber(key, is_client)
    local value_str = _SP.DataManager:GetTablePairValue(is_client and _SP.DataManager.DBConfig.TableType.C_MotiveConstConfig or _SP.DataManager.DBConfig.TableType.P_MotiveConstConfig, key)
    local value = tonumber(value_str)
    if nil == value then
      _SP.Logger.LogCfgError("P_MotiveConstConfig", key, nil, "s_CSM_PDD_MotiveData:OnConstruct: P_MotiveConstConfig %s = \"%s\" is invalid !", tostring(key), tostring(value_str))
    end
    return value
  end
  
  self.MotiveConst = {
    LevelMin = ParseMotiveConstNumber("LevelMin"),
    LevelMax = 1,
    LevelUpCurrencyID = ParseMotiveConstNumber("LevelUpCurrencyID"),
    LevelUpItemID1 = ParseMotiveConstNumber("LevelUpItemID1"),
    LevelUpItemID2 = ParseMotiveConstNumber("LevelUpItemID2"),
    LevelUpItemID3 = ParseMotiveConstNumber("LevelUpItemID3"),
    LevelUpItemID4 = ParseMotiveConstNumber("LevelUpItemID4"),
    SSRExp = ParseMotiveConstNumber("SSRExp"),
    SRExp = ParseMotiveConstNumber("SRExp"),
    RExp = ParseMotiveConstNumber("RExp"),
    ExpRecycleRate = ParseMotiveConstNumber("ExpRecycleRate"),
    BreakLevelMin = ParseMotiveConstNumber("BreakLevelMin"),
    BreakLevelMax = 0,
    BreakUpCurrencyID = ParseMotiveConstNumber("BreakUpCurrencyID"),
    RefineMin = ParseMotiveConstNumber("RefineMin"),
    CostCountMax = ParseMotiveConstNumber("CostCountMax"),
    SkinRewardBreakLevel = ParseMotiveConstNumber("SkinRewardBreakLevel") or 0,
    BreakLevelShowMax = ParseMotiveConstNumber("BreakLevelShowMax", true) or 6
  }
  self._data_add_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._data_remove_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._item_data_add_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._item_data_remove_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._level_up_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._break_up_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._refine_up_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._lock_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._decompose_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._motive_data_changed_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._skin_changed_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._skin_unlock_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._level_up_event_id = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_MOTIVE_LEVEUP.cmd, self, self._Response_LevelUp)
  self._break_up_event_id = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_MOTIVE_BREAK.cmd, self, self._Response_LevelBreak)
  self._refine_up_event_id = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_MOTIVE_REFINEUP.cmd, self, self._Response_RefineUp)
  self._decompose_event_id = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_MOTIVE_DECOMPOSE.cmd, self, self._Response_Decompose)
  self._lock_event_id = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_MOTIVE_LOCK.cmd, self, self._Response_Lock)
  self._data_query_event_id = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_MOTIVE_QUERY.cmd, self, self._Response_Query)
  self._data_add_event_id = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_MOTIVE_ADD_NTF.cmd, self, self._Notify_Add)
  self._data_remove_event_id = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_MOTIVE_REMOVE_NTF.cmd, self, self._Notify_Remove)
  self._skin_unlock_event_id = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_MOTIVE_SKIN_UNLOCK_NTF.cmd, self, self._Notify_SkinUnlock)
  self._change_skin_event_id = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_MOTIVE_CHANGE_SKIN_RSP.cmd, self, self._Response_ChangeSkin)
  self._motive_data_map = {}
  self._motive_item_data_map = {}
  self._temp_motive_data_map = {}
  self._temp_uid_counter = 0
  self._unlocked_skin_id_set = {}
  self:_BuildMotiveItemCache()
  self:_InitFilterData()
  self:_InitSortData()
  self:_BuildRefineTemplateCache()
  self:_BuildBreakLimitCache()
  self:_BuildBreakUpTemplateCache()
  self:_BuildLevelUpTemplateCache()
  self:_BuildAttributeDisplayCache()
end

function s_CSM_PDD_MotiveData:OnInitializeNetworkData(waiting_list)
  if not _SP.NetWork:IsNetMode() then
    return
  end
  self:Request_Query()
  self._data_waiting_handle = waiting_list:RegisterWaitingList("s_CSM_PDD_MotiveData")
end

function s_CSM_PDD_MotiveData:OnInitialize(waiting_list)
  self:_UpdateMotiveOwner()
  self.CharacterDataSystem:RegisterOnMotiveUniqueIDMapChanged(self, self._UpdateMotiveOwner)
  self._motive_owner_changed_bind_id = self.CharacterDataSystem:RegisterOnMotiveUniqueIDMapChanged(self, self._OnMotiveOwnerChanged)
  self._new_character_bind_id = self.CharacterDataSystem:RegisterOnNewCharacter(self, self._OnNewCharacter)
  self:_RefreshMotiveCanWearRedDot()
end

function s_CSM_PDD_MotiveData:OnUnInitialize()
  if self._motive_owner_changed_bind_id ~= nil then
    self.CharacterDataSystem:UnRegisterOnMotiveUniqueIDMapChanged(self._motive_owner_changed_bind_id)
    self._motive_owner_changed_bind_id = nil
  end
  if nil ~= self._new_character_bind_id then
    self.CharacterDataSystem:UnRegisterOnNewCharacter(self._new_character_bind_id)
    self._new_character_bind_id = nil
  end
  _SP.NetWork:UnRegisterNetHandler(self._data_remove_event_id)
  _SP.NetWork:UnRegisterNetHandler(self._data_add_event_id)
  _SP.NetWork:UnRegisterNetHandler(self._data_query_event_id)
  _SP.NetWork:UnRegisterNetHandler(self._lock_event_id)
  _SP.NetWork:UnRegisterNetHandler(self._decompose_event_id)
  _SP.NetWork:UnRegisterNetHandler(self._refine_up_event_id)
  _SP.NetWork:UnRegisterNetHandler(self._break_up_event_id)
  _SP.NetWork:UnRegisterNetHandler(self._level_up_event_id)
  _SP.NetWork:UnRegisterNetHandler(self._change_skin_event_id)
  _SP.NetWork:UnRegisterNetHandler(self._skin_unlock_event_id)
  _SP.SPUtil.ResetTable(self._motive_data_map)
  _SP.SPUtil.ResetTable(self._motive_item_data_map)
  _SP.SPUtil.ResetTable(self._temp_motive_data_map)
  _SP.SPUtil.ResetTable(self._unlocked_skin_id_set)
  self._temp_uid_counter = 0
  self:_FinishDataWaiting()
end

function s_CSM_PDD_MotiveData:Request_Query(page, local_resp)
  _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_MotiveData:Request_Query: page: %s", tostring(page or 1))
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_MOTIVE_QUERY, {
    page = page or 1
  }, false, nil ~= local_resp, local_resp)
  return true
end

function s_CSM_PDD_MotiveData:_OnEstablish()
  self:_ClearFormalMotiveDataForReconnect()
  self:Request_Query()
end

function s_CSM_PDD_MotiveData:_ClearFormalMotiveDataForReconnect()
  local owner_inst_id_set = {}
  for _, motive_data in pairs(self._motive_data_map) do
    if motive_data.OwnerInstID > 0 then
      owner_inst_id_set[motive_data.OwnerInstID] = true
    end
  end
  local attr_source = _SP.DataManager.DataEnumTypeConfig.OutsideAttributeSource.Motive
  for owner_inst_id in pairs(owner_inst_id_set) do
    self.CharacterOutsideAttributeSystem:SetAttributeDataMap(owner_inst_id, attr_source, nil)
  end
  _SP.SPUtil.ResetTable(self._motive_data_map)
  _SP.SPUtil.ResetTable(self._motive_item_data_map)
  _SP.SPUtil.ResetTable(self._unlocked_skin_id_set)
end

function s_CSM_PDD_MotiveData:_Response_Query(msg)
  local motive_elems = msg.motive_elems
  local motive_count = type(motive_elems) == "table" and #motive_elems or 0
  _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_MotiveData:_Response_Query: result: %s, page_cur: %s, page_max: %s, motive_count: %s", tostring(msg.result), tostring(msg.page_cur), tostring(msg.page_max), tostring(motive_count))
  if 0 ~= msg.result then
    self.ParentSubModule:OnProtocolErrorCode("s_CSM_PDD_MotiveData:_Response_Query", msg.result)
    self:_FinishDataWaiting()
    return
  end
  if "table" == type(msg.unlocked_skin_ids) then
    for _, skin_id in ipairs(msg.unlocked_skin_ids) do
      if nil ~= skin_id and skin_id > 0 and not self._unlocked_skin_id_set[skin_id] then
        self._unlocked_skin_id_set[skin_id] = true
      end
    end
  end
  if nil ~= motive_elems then
    for _, protocol_data in ipairs(motive_elems) do
      self:_UpsertMotiveData(protocol_data)
    end
  end
  if msg.page_cur < msg.page_max then
    self:Request_Query(msg.page_cur + 1)
    return
  end
  self:_UpdateMotiveOwner()
  self:_FinishDataWaiting()
  self:_RefreshMotiveCanWearRedDot()
end

function s_CSM_PDD_MotiveData:_Notify_Add(msg)
  local motive_elems = msg.motive_elems
  local motive_count = type(motive_elems) == "table" and #motive_elems or 0
  _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_MotiveData:_Notify_Add: reason: %s, motive_count: %s", tostring(msg.reason), tostring(motive_count))
  if motive_count < 1 then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:_Notify_Add: Empty motive_elems")
    return
  end
  local added_motive_data_list = self.ParentSubModule:BorrowTempTable()
  local added_motive_item_data_list = self.ParentSubModule:BorrowTempTable()
  for _, protocol_data in ipairs(motive_elems) do
    local motive_data, motive_has_update, is_added = self:_UpsertMotiveData(protocol_data)
    if nil ~= motive_data and motive_has_update and is_added then
      added_motive_data_list[#added_motive_data_list + 1] = motive_data:Const()
      local motive_item_data = self._motive_item_data_map[motive_data.UniqueID]
      if nil ~= motive_item_data then
        added_motive_item_data_list[#added_motive_item_data_list + 1] = motive_item_data
      end
    end
  end
  if #added_motive_data_list > 0 then
    self._data_add_delegate:Broadcast(added_motive_data_list, msg.reason)
  end
  if #added_motive_item_data_list > 0 then
    self._item_data_add_delegate:Broadcast(added_motive_item_data_list, msg.reason)
  end
  self:_UpdateMotiveOwner()
  self:_RefreshMotiveCanWearRedDot(1)
  self.ParentSubModule:ReturnTempTable(added_motive_data_list)
  self.ParentSubModule:ReturnTempTable(added_motive_item_data_list)
end

function s_CSM_PDD_MotiveData:_Notify_Remove(msg)
  local motive_unique_id_list = msg.motive_uniq_ids
  local motive_count = type(motive_unique_id_list) == "table" and #motive_unique_id_list or 0
  _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_MotiveData:_Notify_Remove: reason: %s, motive_count: %s", tostring(msg.reason), tostring(motive_count))
  if motive_count < 1 then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:_Notify_Remove: Empty motive_uniq_ids")
    return
  end
  local removed_motive_data_list = self.ParentSubModule:BorrowTempTable()
  local removed_motive_item_data_list = self.ParentSubModule:BorrowTempTable()
  local attr_source = _SP.DataManager.DataEnumTypeConfig.OutsideAttributeSource.Motive
  for _, motive_unique_id in ipairs(motive_unique_id_list) do
    local motive_data = self._motive_data_map[motive_unique_id]
    if nil ~= motive_data then
      local motive_item_data = self._motive_item_data_map[motive_unique_id]
      if motive_data.OwnerInstID > 0 then
        self.CharacterOutsideAttributeSystem:SetAttributeDataMap(motive_data.OwnerInstID, attr_source, nil)
      end
      self._motive_data_map[motive_unique_id] = nil
      self._motive_item_data_map[motive_unique_id] = nil
      removed_motive_data_list[#removed_motive_data_list + 1] = motive_data:Const()
      if nil ~= motive_item_data then
        removed_motive_item_data_list[#removed_motive_item_data_list + 1] = motive_item_data
      end
    end
  end
  if #removed_motive_data_list > 0 then
    self._data_remove_delegate:Broadcast(removed_motive_data_list, msg.reason)
  end
  if #removed_motive_item_data_list > 0 then
    self._item_data_remove_delegate:Broadcast(removed_motive_item_data_list, msg.reason)
  end
  self:_UpdateMotiveOwner()
  self:_RefreshMotiveCanWearRedDot(2)
  self.ParentSubModule:ReturnTempTable(removed_motive_data_list)
  self.ParentSubModule:ReturnTempTable(removed_motive_item_data_list)
end

function s_CSM_PDD_MotiveData:Request_LevelUp(unique_id, cost_item_list, local_resp)
  if type(unique_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:Request_LevelUp: Invalid unique id = %s !", tostring(unique_id))
    return false
  end
  if type(cost_item_list) ~= "table" then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:Request_LevelUp: Invalid cost_item_list = %s !", tostring(cost_item_list))
    return false
  end
  if #cost_item_list < 1 then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:Request_LevelUp: Cost item list can't be empty !")
    return false
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_MotiveData:Request_LevelUp: %s, %s", tostring(unique_id), _SP.TableToString(cost_item_list, 2))
  local motive_data = self:_RawGetMotiveData(unique_id, false)
  if nil == motive_data then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:Request_LevelUp: Motive data not found by unique id = %s !", tostring(unique_id))
    return false
  end
  if motive_data.Level >= self:GetCurrentMaxLevelByTableID(motive_data.ID, motive_data.Break) then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:Request_LevelUp: Motive %s current max level already reached !", tostring(unique_id))
    return false
  end
  local items = {}
  local motive_uniq_ids = {}
  for _, cost_item in ipairs(cost_item_list) do
    if nil ~= cost_item.motive_unique_id then
      if not self:IsCanBeLevelUpCostMotive(cost_item.motive_unique_id, true) then
        _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:Request_LevelUp: Motive (unique id = %q) can't be level up cost !", cost_item.motive_unique_id)
        return false
      end
      motive_uniq_ids[#motive_uniq_ids + 1] = cost_item.motive_unique_id
    else
      items[#items + 1] = {
        item_id = cost_item.item_id,
        count = cost_item.count
      }
    end
  end
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_MOTIVE_LEVEUP, {
    motive_uniq_id = unique_id,
    items = items,
    motive_uniq_ids = motive_uniq_ids
  }, true, nil ~= local_resp, local_resp)
  return true
end

function s_CSM_PDD_MotiveData:_Response_LevelUp(msg)
  if 0 ~= msg.result then
    self.ParentSubModule:OnProtocolErrorCode("s_CSM_PDD_MotiveData:_Response_LevelUp", msg.result)
    return
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_MotiveData:_Response_LevelUp: %s, %s => %s", tostring(msg.motive_uniq_id), tostring(msg.old_level), tostring(msg.new_level))
  local motive_data = self:_RawGetMotiveData(msg.motive_uniq_id, false)
  if nil ~= motive_data then
    local need_refresh_attribute = motive_data.Level ~= msg.new_level
    motive_data.Level = msg.new_level
    motive_data.Exp = msg.exp
    if need_refresh_attribute then
      self:_RefreshMotiveAttribute(msg.motive_uniq_id)
    end
  end
  self._level_up_delegate:Broadcast(msg.motive_uniq_id, msg.new_level, msg.old_level, msg.recycle_items)
end

function s_CSM_PDD_MotiveData:Request_LevelBreak(unique_id, local_resp)
  if type(unique_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:Request_LevelBreak: Invalid unique id = %s !", tostring(unique_id))
    return false
  end
  if not self:IsCanBreak(unique_id, true) then
    return false
  end
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_MOTIVE_BREAK, {motive_uniq_id = unique_id}, true, nil ~= local_resp, local_resp)
  return true
end

function s_CSM_PDD_MotiveData:_Response_LevelBreak(msg)
  if 0 ~= msg.result then
    self.ParentSubModule:OnProtocolErrorCode("s_CSM_PDD_MotiveData:_Response_LevelBreak", msg.result)
    return
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_MotiveData:_Response_LevelBreak: %s, %s => %s", tostring(msg.motive_uniq_id), tostring(msg.old_break_level), tostring(msg.new_break_level))
  local motive_data = self:_RawGetMotiveData(msg.motive_uniq_id, false)
  if nil ~= motive_data then
    motive_data.Break = msg.new_break_level
    local motive_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_MotiveTable, motive_data.ID)
    if nil ~= motive_cfg and self.MotiveConst.SkinRewardBreakLevel > 0 and msg.new_break_level >= self.MotiveConst.SkinRewardBreakLevel and (motive_cfg.BreakSkinID or 0) > 0 then
      motive_data.SkinID = motive_cfg.BreakSkinID
    end
    self:_RefreshMotiveAttribute(msg.motive_uniq_id)
  end
  self._break_up_delegate:Broadcast(msg.motive_uniq_id, msg.old_break_level, msg.new_break_level)
end

function s_CSM_PDD_MotiveData:Request_RefineUp(target_unique_id, cost_unique_id_list, local_resp)
  if type(target_unique_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:Request_RefineUp: Invalid unique id = %s !", tostring(target_unique_id))
    return false
  end
  if type(cost_unique_id_list) ~= "table" then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:Request_RefineUp: Invalid cost list = %s !", tostring(cost_unique_id_list))
    return false
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_MotiveData:Request_RefineUp: %q, %q", target_unique_id, _SP.SPUtil.print_r_dump(cost_unique_id_list))
  local target_motive_data = self:_RawGetMotiveData(target_unique_id, false)
  if nil == target_motive_data then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:Request_RefineUp: Target motive data not found by unique id = %q", target_unique_id)
    return false
  end
  local available_refine = self:GetMaxRefineByTableID(target_motive_data.ID) - target_motive_data.Refine
  if available_refine < 1 then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:Request_RefineUp: Target motive is already max refine !")
    return false
  end
  if #cost_unique_id_list < 1 then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:Request_RefineUp: Cost motive list can't be empty !")
    return false
  end
  local duplicated_check_map = {}
  for _, cost_unique_id in ipairs(cost_unique_id_list) do
    if not self:IsCanBeRefineCost(cost_unique_id, target_unique_id, true, true) then
      _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:Request_RefineUp: Motive (unique id = %q) can't be refine cost !", cost_unique_id)
      return false
    end
    if not duplicated_check_map[cost_unique_id] then
      duplicated_check_map[cost_unique_id] = true
    else
      _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:Request_RefineUp: Duplicated cost motive (unique id = %q) !", cost_unique_id)
      return false
    end
  end
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_MOTIVE_REFINEUP, {motive_uniq_id = target_unique_id, refine_motive_uniq_ids = cost_unique_id_list}, true, nil ~= local_resp, local_resp)
  return true
end

function s_CSM_PDD_MotiveData:_Response_RefineUp(msg)
  _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_MotiveData:_Response_RefineUp: %q, %q => %q", msg.motive_uniq_id, msg.old_refine, msg.current_refine)
  if 0 ~= msg.result then
    self.ParentSubModule:OnProtocolErrorCode("s_CSM_PDD_MotiveData:_Response_RefineUp", msg.result)
    return
  end
  local motive_data = self:_RawGetMotiveData(msg.motive_uniq_id, false)
  if nil ~= motive_data and motive_data.Refine ~= msg.current_refine then
    motive_data.Refine = msg.current_refine
    motive_data.EffectID = self:_CalcMotiveEffectID(motive_data.ID, motive_data.Refine)
    self:_ValidateMotiveEffect(motive_data)
    self:_RefreshMotiveAttribute(msg.motive_uniq_id)
  end
  self._refine_up_delegate:Broadcast(msg.motive_uniq_id, msg.current_refine, msg.old_refine)
end

function s_CSM_PDD_MotiveData:Request_Lock(unique_id, lock_state, local_resp)
  if type(unique_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:Request_Lock: Invalid unique id = %q !", tostring(unique_id))
    return false
  end
  if type(lock_state) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:Request_Lock: Invalid lock state = %q !", tostring(lock_state))
    return false
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_MotiveData:Request_Lock: %q %q", unique_id, lock_state)
  local motive_data = self:_RawGetMotiveData(unique_id, false)
  if nil == motive_data then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:Request_Lock: Motive data not found by unique id = %q !", unique_id)
    return false
  end
  if 0 ~= lock_state and 1 ~= lock_state then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:Request_Lock: Lock state value should be 0 or 1, can't be %q !", lock_state)
    return false
  end
  if motive_data.LockState == lock_state then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:Request_Lock: New lock state should be different with current lock state !")
    return false
  end
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_MOTIVE_LOCK, {
    motive_uniq_id = unique_id,
    lock_state = 1 == lock_state
  }, false, nil ~= local_resp, local_resp)
  return true
end

function s_CSM_PDD_MotiveData:_Response_Lock(msg)
  _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_MotiveData:_Response_Lock: %q, %q", msg.motive_uniq_id, msg.lock_state)
  if 0 ~= msg.result then
    self.ParentSubModule:OnProtocolErrorCode("s_CSM_PDD_MotiveData:_Response_Lock", msg.result)
    return
  end
  local motive_data = self:_RawGetMotiveData(msg.motive_uniq_id, false)
  if nil ~= motive_data then
    motive_data.LockState = msg.lock_state and 1 or 0
  end
  self._lock_delegate:Broadcast(msg.motive_uniq_id, msg.lock_state)
end

function s_CSM_PDD_MotiveData:Request_Decompose(unique_id_list, local_resp)
  if type(unique_id_list) ~= "table" then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:Request_Decompose: Invalid unique id list = %q !", tostring(unique_id_list))
    return false
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_MotiveData:Request_Decompose: %q", _SP.SPUtil.print_r_dump(unique_id_list))
  if #unique_id_list < 1 then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:Request_Decompose: Motive list can't be empty !")
    return false
  end
  for _, unique_id in ipairs(unique_id_list) do
    if not self:IsCanDecompose(unique_id, true) then
      _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:Request_Decompose: Motive (unique id = %q) can't decompose !", unique_id)
      return false
    end
  end
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_MOTIVE_DECOMPOSE, {motive_uniq_ids = unique_id_list}, true, nil ~= local_resp, local_resp)
  return true
end

function s_CSM_PDD_MotiveData:_Response_Decompose(msg)
  _SP.Logger.LogTable("s_CSM_PDD_MotiveData:_Response_Decompose:", msg)
  if 0 ~= msg.result then
    self.ParentSubModule:OnProtocolErrorCode("s_CSM_PDD_MotiveData:_Response_Decompose", msg.result)
    return
  end
  self._decompose_delegate:Broadcast(msg.recycle_items)
end

function s_CSM_PDD_MotiveData:_Notify_SkinUnlock(msg)
  local added_skin_ids = {}
  for _, skin_id in ipairs(msg.unlocked_skin_ids) do
    if nil ~= skin_id and skin_id > 0 and not self._unlocked_skin_id_set[skin_id] then
      self._unlocked_skin_id_set[skin_id] = true
      added_skin_ids[#added_skin_ids + 1] = skin_id
    end
  end
  if #added_skin_ids > 0 then
    _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_MotiveData:_Notify_SkinUnlock: { %s }", table.concat(added_skin_ids, ", "))
    self._skin_unlock_delegate:Broadcast(added_skin_ids)
  end
end

function s_CSM_PDD_MotiveData:Request_ChangeSkin(motive_unique_id, skin_id, local_resp)
  if nil == skin_id or skin_id < 0 then
    return false
  end
  local motive_data = self:_RawGetMotiveData(motive_unique_id, true)
  if nil == motive_data or not self:_IsSkinUsable(motive_data, skin_id) then
    return false
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_MotiveData:Request_ChangeSkin: %s, %s => %s", tostring(motive_unique_id), tostring(motive_data.SkinID), tostring(skin_id))
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_MOTIVE_CHANGE_SKIN_REQ, {motive_uniq_id = motive_unique_id, skin_id = skin_id}, true, nil ~= local_resp, local_resp)
  return true
end

function s_CSM_PDD_MotiveData:_Response_ChangeSkin(msg)
  if 0 ~= msg.result then
    self.ParentSubModule:OnProtocolErrorCode("s_CSM_PDD_MotiveData:_Response_ChangeSkin", msg.result)
    return
  end
  local motive_data = self:_RawGetMotiveData(msg.motive_uniq_id, false)
  _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_MotiveData:_Response_ChangeSkin: %s, %s => %s", tostring(msg.motive_uniq_id), nil ~= motive_data and tostring(motive_data.SkinID) or "nil", tostring(msg.skin_id))
  if nil == motive_data then
    return
  end
  motive_data.SkinID = msg.skin_id
  self._skin_changed_delegate:Broadcast(motive_data.UniqueID, msg.skin_id)
end

function s_CSM_PDD_MotiveData:_GetSystem(system_name)
  local system = self:GetSubModuleOtherSystem(system_name)
  if nil == system then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:_GetSystem: System not found by name = %q", system_name)
  end
  return system
end

function s_CSM_PDD_MotiveData:_BuildMotiveItemCache()
  self._item_id_to_motive_id = {}
  self._motive_id_to_item_id = {}
  local P_ItemTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_ItemTable)
  if nil == P_ItemTable then
    _SP.Logger.LogCfgError("P_ItemTable", nil, nil, "s_CSM_PDD_MotiveData:_BuildMotiveItemCache: P_ItemTable not found !")
    return
  end
  local P_MotiveTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_MotiveTable)
  if nil == P_MotiveTable then
    _SP.Logger.LogCfgError("P_MotiveTable", nil, nil, "s_CSM_PDD_MotiveData:_BuildMotiveItemCache: P_MotiveTable not found !")
    return
  end
  local UseEffectType = _SP.DataManager.DataEnumTypeConfig.UseEffectType.AddMotive
  for _, row in pairs(P_ItemTable) do
    if row.UseType == UseEffectType and nil ~= row.Param and nil ~= row.Param[1] then
      local motive_tid = row.Param[1]
      if nil ~= P_MotiveTable[motive_tid] then
        if self._motive_id_to_item_id[motive_tid] == nil then
          self._item_id_to_motive_id[row.ID] = motive_tid
          self._motive_id_to_item_id[motive_tid] = row.ID
        else
          _SP.Logger.LogCfgError("P_ItemTable", row.ID, "Param", "s_CSM_PDD_MotiveData:_BuildMotiveItemCache: Motive %s has repeatedly matched item %s and item %s", tostring(motive_tid), tostring(self._motive_id_to_item_id[motive_tid]), tostring(row.ID))
        end
      else
        _SP.Logger.LogCfgError("P_ItemTable", row.ID, "Param", "s_CSM_PDD_MotiveData:_BuildMotiveItemCache: Motive %s not found in P_MotiveTable with item ID = %s", tostring(motive_tid), tostring(row.ID))
      end
    end
  end
end

function s_CSM_PDD_MotiveData:_InitFilterData()
  local MotiveEntryType = _SP.DataManager.DataEnumTypeConfig.MotiveEntryType
  self._filter_data_map = {
    [MotiveEntryType.Character] = {},
    [MotiveEntryType.Bag] = {has_filter = false}
  }
end

function s_CSM_PDD_MotiveData:_InitSortData()
  local MotiveEntryType = _SP.DataManager.DataEnumTypeConfig.MotiveEntryType
  local MotiveSortType = _SP.DataManager.DataEnumTypeConfig.MotiveSortType
  local MotiveSortOrder = _SP.DataManager.DataEnumTypeConfig.MotiveSortOrder
  self._sort_context = {
    MotiveEntryType = MotiveEntryType,
    MotiveSortType = MotiveSortType,
    MotiveSortOrder = MotiveSortOrder
  }
  self._sort_data_map = {}
  local character_entry_data = {
    type = MotiveSortType.Rare,
    order = MotiveSortOrder.Descending,
    data_sorter = function(left, right)
      return self:_CharacterEntrySorterInternal(left, right)
    end
  }
  self._sort_context.character_entry_data = character_entry_data
  self._sort_data_map[MotiveEntryType.Character] = character_entry_data
  local bag_entry_data = {
    type = MotiveSortType.Rare,
    order = MotiveSortOrder.Descending,
    data_sorter = function(left, right)
      return self:_BagEntrySorterInternal(left, right)
    end
  }
  self._sort_context.bag_entry_data = bag_entry_data
  self._sort_data_map[MotiveEntryType.Bag] = bag_entry_data
end

function s_CSM_PDD_MotiveData:_GetFieldBySortType(motive_data, sort_type)
  local MotiveSortType = _SP.DataManager.DataEnumTypeConfig.MotiveSortType
  if MotiveSortType.Rare == sort_type then
    return motive_data.Rare
  elseif MotiveSortType.Level == sort_type then
    return motive_data.Level * 10 + motive_data.Break
  elseif MotiveSortType.GainTimestamp == sort_type then
    return motive_data.GainTimestamp
  elseif MotiveSortType.Name == sort_type then
    local motive_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_MotiveTable, motive_data.ID)
    return nil ~= motive_cfg and motive_cfg.NameSort or motive_data.ID
  elseif MotiveSortType.Identity == sort_type then
    return motive_data.Identity
  elseif MotiveSortType.MAXHP == sort_type then
    local attribute_data = motive_data.AttributeMap[_SP.DataManager.DataEnumTypeConfig.Attr_Enum.MAXHP]
    return nil ~= attribute_data and attribute_data:GetModValueBase(_SP.DataManager.DataEnumTypeConfig.OutsideAttributeSource.Motive) or nil
  elseif MotiveSortType.ATK == sort_type then
    local attribute_data = motive_data.AttributeMap[_SP.DataManager.DataEnumTypeConfig.Attr_Enum.ATK]
    return nil ~= attribute_data and attribute_data:GetModValueBase(_SP.DataManager.DataEnumTypeConfig.OutsideAttributeSource.Motive) or nil
  else
    local attr_name = _SP.FindValueKeyInTbl(MotiveSortType, sort_type)
    if nil == attr_name then
      return nil
    end
    local attr_enum = self.CharacterOutsideAttributeSystem:GetAttributeEnum(attr_name)
    if nil == attr_enum then
      return nil
    end
    local motive_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_MotiveTable, motive_data.ID)
    if nil == motive_cfg then
      return nil
    end
    if nil == motive_cfg.SubAttributeType then
      return nil
    end
    for index, sub_attr_name in ipairs(motive_cfg.SubAttributeType) do
      local sub_attr_enum = self.CharacterOutsideAttributeSystem:GetAttributeEnum(sub_attr_name)
      sub_attr_enum = nil ~= sub_attr_enum and self.CharacterOutsideAttributeSystem:GetAttributeBaseEnum(sub_attr_enum) or nil
      if attr_enum == sub_attr_enum then
        return motive_cfg.SubAttributeValue[index]
      end
    end
    return nil
  end
end

function s_CSM_PDD_MotiveData:_CompareFieldBySortType(left, right, sort_type, sort_order)
  local field_left = self:_GetFieldBySortType(left, sort_type)
  local field_right = self:_GetFieldBySortType(right, sort_type)
  if field_left ~= field_right then
    if nil == field_left or nil == field_right then
      if self._sort_context.MotiveSortOrder.Ascending == sort_order then
        return true, nil == field_left
      else
        return true, nil == field_right
      end
    elseif self._sort_context.MotiveSortOrder.Ascending == sort_order then
      return true, field_left < field_right
    else
      return true, field_left > field_right
    end
  end
  return false, false
end

function s_CSM_PDD_MotiveData:_CommonSorterInternal(left, right, sort_order)
  local MotiveSortType = self._sort_context.MotiveSortType
  local different, order = false, false
  different, order = self:_CompareFieldBySortType(left, right, MotiveSortType.Rare, sort_order)
  if different then
    return order
  end
  if 0 ~= left.OwnerInstID or 0 ~= right.OwnerInstID then
    if self._sort_context.MotiveSortOrder.Ascending == sort_order then
      if 0 ~= left.OwnerInstID and 0 == right.OwnerInstID then
        return false
      elseif 0 == left.OwnerInstID and 0 ~= right.OwnerInstID then
        return true
      end
    elseif 0 ~= left.OwnerInstID and 0 == right.OwnerInstID then
      return true
    elseif 0 == left.OwnerInstID and 0 ~= right.OwnerInstID then
      return false
    end
  end
  different, order = self:_CompareFieldBySortType(left, right, MotiveSortType.Level, sort_order)
  if different then
    return order
  end
  different, order = self:_CompareFieldBySortType(left, right, MotiveSortType.Refine, sort_order)
  if different then
    return order
  end
  different, order = self:_CompareFieldBySortType(left, right, MotiveSortType.Identity, sort_order)
  if different then
    return order
  end
  if self._sort_context.MotiveSortOrder.Ascending == sort_order then
    return left.ID < right.ID
  else
    return left.ID > right.ID
  end
  different, order = self:_CompareFieldBySortType(left, right, MotiveSortType.GainTimestamp, sort_order)
  if different then
    return order
  end
  return order
end

function s_CSM_PDD_MotiveData:_CharacterEntrySorterInternal(left, right)
  if left == right then
    return false
  end
  local context = self._sort_context
  if left.OwnerInstID == context.character_inst_id then
    return true
  elseif right.OwnerInstID == context.character_inst_id then
    return false
  end
  if context.character_identity ~= nil then
    local sort_type = context.MotiveSortType.Identity
    local identity_left = self:_GetFieldBySortType(left, sort_type)
    local identity_right = self:_GetFieldBySortType(right, sort_type)
    if identity_left ~= identity_right then
      if identity_left == context.character_identity then
        return true
      elseif identity_right == context.character_identity then
        return false
      end
    end
  end
  local sort_order = context.character_entry_data.order
  local different, order = self:_CompareFieldBySortType(left, right, context.character_entry_data.type, sort_order)
  if different then
    return order
  end
  return self:_CommonSorterInternal(left, right, sort_order)
end

function s_CSM_PDD_MotiveData:_BagEntrySorterInternal(left, right)
  if left == right then
    return false
  end
  local context = self._sort_context
  local sort_order = context.bag_entry_data.order
  local different, order = self:_CompareFieldBySortType(left, right, context.bag_entry_data.type, sort_order)
  if different then
    return order
  end
  return self:_CommonSorterInternal(left, right, sort_order)
end

function s_CSM_PDD_MotiveData:_BuildRefineTemplateCache()
  self._refine_template_cache = {}
  self._refine_template_max_level_cache = {}
  local P_MotiveRefineTemplateTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_MotiveRefineTemplateTable)
  if nil == P_MotiveRefineTemplateTable then
    _SP.Logger.LogCfgError("P_MotiveRefineTemplateTable", nil, nil, "s_CSM_PDD_MotiveData:_BuildRefineTemplateCache: P_MotiveRefineTemplateTable not found !")
    return
  end
  for _, row in pairs(P_MotiveRefineTemplateTable) do
    local attr_scale_map = self._refine_template_cache[row.TemplateID]
    if nil == attr_scale_map then
      attr_scale_map = {}
      self._refine_template_cache[row.TemplateID] = attr_scale_map
    end
    attr_scale_map[row.RefineLevel] = row.SubAttributeScale
    local max_refine_level = self._refine_template_max_level_cache[row.TemplateID]
    if nil == max_refine_level or max_refine_level < row.RefineLevel then
      self._refine_template_max_level_cache[row.TemplateID] = row.RefineLevel
    end
  end
end

function s_CSM_PDD_MotiveData:_GetMotiveUIConfigByTableID(motive_id)
  local table_type = _SP.DataManager.DBConfig.TableType.C_MotiveTable
  if nil == table_type then
    _SP.Logger.LogCfgError("C_MotiveTable", motive_id, nil, "s_CSM_PDD_MotiveData: C_MotiveTable table type is missing")
    return nil
  end
  local item_table_reader_module = self:GetOtherSubModule("ItemTableReader")
  local motive_cfg
  if nil ~= item_table_reader_module then
    motive_cfg = item_table_reader_module:GetMotiveUIConfig(motive_id)
  else
    motive_cfg = _SP.DataManager:GetTableRowByID(table_type, motive_id)
  end
  if nil == motive_cfg then
    _SP.Logger.LogCfgError("C_MotiveTable", motive_id, nil, "s_CSM_PDD_MotiveData: C_MotiveTable row not found by id = %q", motive_id)
  end
  return motive_cfg
end

function s_CSM_PDD_MotiveData:_GetMotiveSkinConfigByTableID(skin_id)
  local item_table_reader_module = self:GetOtherSubModule("ItemTableReader")
  if nil ~= item_table_reader_module then
    return item_table_reader_module:GetMotiveSkinConfig(skin_id)
  end
  local table_type = _SP.DataManager.DBConfig.TableType.P_MotiveSkinTable
  return nil ~= table_type and _SP.DataManager:GetTableRowByID(table_type, skin_id) or nil
end

function s_CSM_PDD_MotiveData:_GetMotiveAssetPathBaseByTableID(path_base_key)
  local table_type = _SP.DataManager.DBConfig.TableType.C_MotiveConstConfig
  if nil == table_type then
    _SP.Logger.LogCfgError("C_MotiveConstConfig", path_base_key, nil, "s_CSM_PDD_MotiveData: C_MotiveConstConfig table type is missing")
    return ""
  end
  local path_base = _SP.DataManager:GetTablePairValue(table_type, path_base_key)
  if type(path_base) ~= "string" or "" == path_base then
    _SP.Logger.LogCfgError("C_MotiveConstConfig", path_base_key, nil, "s_CSM_PDD_MotiveData: asset path base is invalid")
    return ""
  end
  return path_base
end

function s_CSM_PDD_MotiveData:_GetMotiveItemUIConfigByTableID(motive_id)
  local item_id = self:GetItemIDByMotiveID(motive_id, true)
  if nil == item_id then
    _SP.Logger.LogCfgError("P_ItemTable", nil, nil, "s_CSM_PDD_MotiveData: Item id not found by motive id = %q", motive_id)
    return nil
  end
  local table_type = _SP.DataManager.DBConfig.TableType.C_ItemUITable
  if nil == table_type then
    _SP.Logger.LogCfgError("C_ItemUITable", item_id, nil, "s_CSM_PDD_MotiveData: C_ItemUITable table type is missing")
    return nil
  end
  local item_table_reader_module = self:GetOtherSubModule("ItemTableReader")
  local item_cfg
  if nil ~= item_table_reader_module then
    item_cfg = item_table_reader_module:GetItemUIConfig(item_id)
  else
    item_cfg = _SP.DataManager:GetTableRowByID(table_type, item_id)
  end
  if nil == item_cfg then
    _SP.Logger.LogCfgError("C_ItemUITable", item_id, nil, "s_CSM_PDD_MotiveData: C_ItemUITable row not found by id = %q", item_id)
  end
  return item_cfg
end

function s_CSM_PDD_MotiveData:_GetSubAttributeScale(template_id, refine_level)
  local attr_scale_map = self._refine_template_cache[template_id]
  if nil == attr_scale_map then
    return 1
  end
  local attr_scale = attr_scale_map[refine_level]
  if nil == attr_scale then
    return 1
  end
  return attr_scale * 1.0E-4
end

function s_CSM_PDD_MotiveData:_GetRefineMaxByTemplateID(template_id)
  local max_refine_level = self._refine_template_max_level_cache[template_id]
  if nil == max_refine_level then
    _SP.Logger.LogCfgError("P_MotiveRefineTemplateTable", template_id, "RefineLevel", "s_CSM_PDD_MotiveData:_GetRefineMaxByTemplateID: Template not found by template id = %q !", tostring(template_id))
    return self.MotiveConst.RefineMin
  end
  return max_refine_level
end

function s_CSM_PDD_MotiveData:_BuildBreakLimitCache()
  self._break_limit_cache = {}
  local P_MotiveBreakLimitTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_MotiveBreakLimitTable)
  if nil == P_MotiveBreakLimitTable then
    _SP.Logger.LogCfgError("P_MotiveBreakLimitTable", nil, nil, "s_CSM_PDD_MotiveData:_BuildBreakLimitCache: P_MotiveBreakLimitTable not found !")
    return
  end
  for _, row in pairs(P_MotiveBreakLimitTable) do
    self._break_limit_cache[row.BreakLevel] = {
      MaxLevel = 0,
      NeedWorldLevel = row.NeedWorldLevel or 0
    }
  end
end

function s_CSM_PDD_MotiveData:_GetMaxLevelByBreakLevel(break_level)
  local break_limit_data = self._break_limit_cache[break_level]
  return nil ~= break_limit_data and break_limit_data.MaxLevel or self:GetMinLevel()
end

function s_CSM_PDD_MotiveData:_GetBreakNeedWorldLevel(break_level)
  local break_limit_data = self._break_limit_cache[break_level]
  return nil ~= break_limit_data and break_limit_data.NeedWorldLevel or 0
end

function s_CSM_PDD_MotiveData:_GuessBreakLevel(level)
  local result_break_level
  for break_level, cache_info in pairs(self._break_limit_cache) do
    if level <= cache_info.MaxLevel and (nil == result_break_level or break_level < result_break_level) then
      result_break_level = break_level
    end
  end
  return result_break_level or self.MotiveConst.BreakLevelMax or 0
end

function s_CSM_PDD_MotiveData:_BuildBreakUpTemplateCache()
  self._break_up_template_cache = {}
  local P_MotiveBreakTemplateTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_MotiveBreakTemplateTable)
  if nil == P_MotiveBreakTemplateTable then
    _SP.Logger.LogCfgError("P_MotiveBreakTemplateTable", nil, nil, "s_CSM_PDD_MotiveData:_BuildBreakUpTemplateCache: P_MotiveBreakTemplateTable not found !")
    return
  end
  for _, row in pairs(P_MotiveBreakTemplateTable) do
    if nil == self._break_up_template_cache[row.TemplateID] then
      self._break_up_template_cache[row.TemplateID] = {}
    end
    local template_cache = self._break_up_template_cache[row.TemplateID]
    local current_max = template_cache.MaxBreakLevel or self.MotiveConst.BreakLevelMin
    if type(row.BreakLevel) == "number" and current_max < row.BreakLevel then
      template_cache.MaxBreakLevel = row.BreakLevel
      if row.BreakLevel > self.MotiveConst.BreakLevelMax then
        self.MotiveConst.BreakLevelMax = row.BreakLevel
      end
    end
    local CostItemList
    if type(row.CostItemID) == "table" and "table" == type(row.CostItemCount) then
      CostItemList = {}
      for index, item_id in ipairs(row.CostItemID) do
        if nil ~= row.CostItemCount[index] then
          CostItemList[#CostItemList + 1] = {
            item_id = item_id,
            count = row.CostItemCount[index]
          }
        else
          _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:_BuildBreakUpTemplateCache: P_MotiveBreakTemplateTable row %s CostItemCount not match item id %s", tostring(row.ID), tostring(item_id))
        end
      end
    end
    if nil ~= self._break_up_template_cache[row.TemplateID][row.BreakLevel] then
      _SP.Logger.LogCfgError("P_MotiveBreakTemplateTable", row.ID, "BreakLevel", "s_CSM_PDD_MotiveData:_BuildBreakUpTemplateCache: duplicated break level %s in template %s", tostring(row.BreakLevel), tostring(row.TemplateID))
    end
    self._break_up_template_cache[row.TemplateID][row.BreakLevel] = {
      CostItemList = CostItemList,
      CostCurrency = row.CostCurrency
    }
  end
end

function s_CSM_PDD_MotiveData:_GetBreakUpTemplateInfo(break_template_id, break_level)
  local break_template_map = self._break_up_template_cache[break_template_id]
  if nil == break_template_map then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:_GetBreakUpTemplateInfo: P_MotiveBreakTemplateTable row not found by TemplateID = %s", tostring(break_template_id))
    return nil
  end
  local break_template_info = break_template_map[break_level]
  if nil == break_template_info then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:_GetBreakUpTemplateInfo: P_MotiveBreakTemplateTable row not found by template id = %s and break level = %s !", tostring(break_template_id), tostring(break_level))
    return nil
  end
  return break_template_info
end

function s_CSM_PDD_MotiveData:_BuildLevelUpTemplateCache()
  self._level_up_template_cache = {}
  local P_MotiveLevelTemplateTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_MotiveLevelTemplateTable)
  if nil ~= P_MotiveLevelTemplateTable then
    for _, row in pairs(P_MotiveLevelTemplateTable) do
      if self.MotiveConst.LevelMax < row.Level then
        self.MotiveConst.LevelMax = row.Level
      end
      local level_up_data = self._level_up_template_cache[row.Level]
      if nil == level_up_data then
        level_up_data = {}
        self._level_up_template_cache[row.Level] = level_up_data
      end
      local attribute_scale_map = level_up_data.attribute_scale_map
      if nil == attribute_scale_map then
        attribute_scale_map = {}
        level_up_data.attribute_scale_map = attribute_scale_map
      end
      if nil == attribute_scale_map[row.BreakLevel] then
        attribute_scale_map[row.BreakLevel] = {
          MAXHP = row.Scale_MAXHP,
          ATK = row.Scale_ATK
        }
      else
        _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:_BuildLevelUpTemplateCache: Duplicated BreakLevel = %s and Level = %s found in P_MotiveLevelTemplateTable !", tostring(row.BreakLevel), tostring(row.Level))
      end
      local limit_data = self._break_limit_cache[row.BreakLevel]
      if nil == limit_data then
        limit_data = {MaxLevel = 0, NeedWorldLevel = 0}
        self._break_limit_cache[row.BreakLevel] = limit_data
      end
      if limit_data.MaxLevel < row.Level then
        limit_data.MaxLevel = row.Level
      end
    end
  else
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:_BuildLevelUpTemplateCache: P_MotiveLevelTemplateTable not found !")
  end
  local P_MotiveLevelCostTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_MotiveLevelCostTable)
  if nil ~= P_MotiveLevelCostTable then
    for _, row in pairs(P_MotiveLevelCostTable) do
      local level_up_data = self._level_up_template_cache[row.Level]
      if nil == level_up_data then
        level_up_data = {}
        self._level_up_template_cache[row.Level] = level_up_data
      end
      local cost_map = level_up_data.cost_map
      if nil == cost_map then
        cost_map = {}
        level_up_data.cost_map = cost_map
      end
      if nil == cost_map[row.Rare] then
        cost_map[row.Rare] = {
          MaxExp = row.MaxExp,
          Money = row.Money
        }
      else
        _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:_BuildLevelUpTemplateCache: Duplicated Rare = %s and Level = %s found in P_MotiveLevelCostTable !", tostring(row.Rare), tostring(row.Level))
      end
    end
  else
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:_BuildLevelUpTemplateCache: P_MotiveLevelCostTable not found !")
  end
end

function s_CSM_PDD_MotiveData:_GetMainAttributeScale_MAXHP(level, break_level)
  local level_up_data = self._level_up_template_cache[level]
  return (level_up_data and level_up_data.attribute_scale_map and level_up_data.attribute_scale_map[break_level] and level_up_data.attribute_scale_map[break_level].MAXHP or 10000) * 1.0E-4
end

function s_CSM_PDD_MotiveData:_GetMainAttributeScale_ATK(level, break_level)
  local level_up_data = self._level_up_template_cache[level]
  return (level_up_data and level_up_data.attribute_scale_map and level_up_data.attribute_scale_map[break_level] and level_up_data.attribute_scale_map[break_level].ATK or 10000) * 1.0E-4
end

function s_CSM_PDD_MotiveData:_GetLevelUpCostInfo(rare, level)
  local level_up_data = self._level_up_template_cache[level]
  return level_up_data and level_up_data.cost_map and level_up_data.cost_map[rare] or nil
end

function s_CSM_PDD_MotiveData:_BuildAttributeDisplayCache()
  self._attr_display_cache = {}
  local EntryDetailsTable = self.CharacterOutsideAttributeSystem:GetAttributeDisplayEntryDetailsTable(_SP.DataManager.DataEnumTypeConfig.OutsideAttributeDisplayEntry.CharacterMotive)
  if nil == EntryDetailsTable then
    return
  end
  for _, row in pairs(EntryDetailsTable) do
    local cache = {}
    _SP.SPUtil.MergeTable(cache, row)
    _SP.SPUtil.MergeTable(cache, self.CharacterOutsideAttributeSystem:GetAttributeDisplayConfigByName(row.Attribute))
    cache.ID = nil
    self._attr_display_cache[row.Attribute] = cache
  end
end

function s_CSM_PDD_MotiveData:_CalcMotiveEffectID(motive_id, refine)
  return math.tointeger(motive_id * 10 + refine)
end

function s_CSM_PDD_MotiveData:_TryBuildMotiveData(protocol_data)
  if type(protocol_data) ~= "table" then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:_TryBuildMotiveData: Invalid protocol data")
    return nil
  end
  local motive_id = math.tointeger(protocol_data.motive_id)
  if nil == motive_id then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:_TryBuildMotiveData: Invalid motive_id = %s", tostring(protocol_data.motive_id))
    return nil
  end
  local motive_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_MotiveTable, motive_id)
  if nil == motive_cfg then
    _SP.Logger.LogCfgError("P_MotiveTable", motive_id, nil, "s_CSM_PDD_MotiveData:_TryBuildMotiveData: P_MotiveTable row not found by id = %q", motive_id)
    return nil
  end
  local item_id = self:GetItemIDByMotiveID(motive_id, true)
  if nil == item_id then
    _SP.Logger.LogCfgError("P_ItemTable", nil, nil, "s_CSM_PDD_MotiveData:_TryBuildMotiveData: Item id not found by motive id = %q", motive_id)
    return nil
  end
  local motive_data = MotiveDataClass.NewFromProtocol(protocol_data, item_id)
  if nil == motive_data then
    return nil
  end
  self:_ValidateMotiveEffect(motive_data)
  return motive_data
end

function s_CSM_PDD_MotiveData:_ValidateMotiveEffect(motive_data)
  if motive_data.EffectID <= 0 then
    return
  end
  if _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_MotiveEffectTable, motive_data.EffectID) == nil then
    _SP.Logger.LogCfgError("P_MotiveEffectTable", motive_data.EffectID, nil, "s_CSM_PDD_MotiveData:_ValidateMotiveEffect: P_MotiveEffectTable row not found by id = %q", motive_data.EffectID)
    motive_data.EffectID = 0
  end
end

function s_CSM_PDD_MotiveData:_HasMotiveProtocolUpdate(motive_data, protocol_data)
  return motive_data.GainTimestamp ~= (protocol_data.claim_time or motive_data.GainTimestamp) or motive_data.Level ~= (protocol_data.level or motive_data.Level) or motive_data.Refine ~= (protocol_data.refine or motive_data.Refine) or motive_data.LockState ~= (protocol_data.lock_state or motive_data.LockState) or motive_data.Exp ~= (protocol_data.exp or motive_data.Exp) or motive_data.Break ~= (protocol_data.break_level or motive_data.Break) or motive_data.SkinID ~= (protocol_data.skin_id or motive_data.SkinID or 0)
end

function s_CSM_PDD_MotiveData:_IsSkinUsable(motive_data, skin_id)
  if 0 == skin_id then
    return true
  end
  local skin_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_MotiveSkinTable, skin_id)
  if nil == skin_cfg or skin_cfg.MotiveID ~= motive_data.ID then
    return false
  end
  local motive_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_MotiveTable, motive_data.ID)
  if nil ~= motive_cfg and motive_cfg.BreakSkinID == skin_id then
    return motive_data.Break >= self.MotiveConst.SkinRewardBreakLevel
  end
  return self._unlocked_skin_id_set[skin_id] == true
end

function s_CSM_PDD_MotiveData:_IsSkinFieldConfigured(skin_id, field_name)
  if 0 == skin_id then
    return true
  end
  if type(skin_id) ~= "number" then
    return false
  end
  local skin_cfg = self:_GetMotiveSkinConfigByTableID(skin_id)
  if nil == skin_cfg then
    return false
  end
  local field_value = skin_cfg[field_name]
  if "BackgroundDesc" == field_name then
    return type(field_value) == "number" and field_value > 0
  end
  return type(field_value) == "string" and "" ~= field_value
end

local function IndexMotiveItemData(data, key)
  local motive_data = rawget(data, "MotiveData")
  if nil ~= motive_data then
    local value = motive_data[key]
    if nil ~= value then
      return value
    end
  end
  local item_info = rawget(data, "ItemInfo")
  return nil ~= item_info and item_info[key] or nil
end

local MOTIVE_ITEM_DATA_META = {__index = IndexMotiveItemData}

function s_CSM_PDD_MotiveData:_BuildMotiveItemData(motive_data)
  local item_table_reader_module = self:GetOtherSubModule("ItemTableReader")
  local item_info = nil ~= item_table_reader_module and item_table_reader_module:GetReadonlyItemInfoById(motive_data.ItemID) or nil
  if nil == item_info then
    return nil
  end
  local motive_item_data = setmetatable({
    MotiveData = motive_data:Const(),
    ItemInfo = item_info
  }, MOTIVE_ITEM_DATA_META)
  return _SP.SPUtil.MakeConst(motive_item_data)
end

function s_CSM_PDD_MotiveData:_UpsertMotiveData(protocol_data)
  if type(protocol_data) ~= "table" then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:_UpsertMotiveData: Invalid protocol data")
    return nil, false, false
  end
  local motive_unique_id = math.tointeger(protocol_data.motive_uniq_id)
  local motive_id = math.tointeger(protocol_data.motive_id)
  if nil == motive_unique_id or motive_unique_id <= 0 or nil == motive_id then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:_UpsertMotiveData: Invalid motive_uniq_id = %s or motive_id = %s", tostring(protocol_data.motive_uniq_id), tostring(protocol_data.motive_id))
    return nil, false, false
  end
  local motive_data = self._motive_data_map[motive_unique_id]
  if nil == motive_data then
    motive_data = self:_TryBuildMotiveData(protocol_data)
    if nil == motive_data then
      return nil, false, false
    end
    self._motive_data_map[motive_unique_id] = motive_data
    self._motive_item_data_map[motive_unique_id] = self:_BuildMotiveItemData(motive_data)
    self:_RefreshMotiveAttribute(motive_unique_id)
    return motive_data, true, true
  end
  if motive_data.ID ~= motive_id then
    local replacement_data = self:_TryBuildMotiveData(protocol_data)
    if nil == replacement_data then
      return nil, false, false
    end
    self._motive_data_map[motive_unique_id] = replacement_data
    self._motive_item_data_map[motive_unique_id] = self:_BuildMotiveItemData(replacement_data)
    self:_RefreshMotiveAttribute(motive_unique_id)
    return replacement_data, true, false
  end
  if not self:_HasMotiveProtocolUpdate(motive_data, protocol_data) then
    return motive_data, false, false
  end
  local need_refresh_attribute = motive_data.Level ~= (protocol_data.level or motive_data.Level) or motive_data.Break ~= (protocol_data.break_level or 0) or motive_data.Refine ~= (protocol_data.refine or motive_data.Refine)
  motive_data:ParseFromProtocol(protocol_data)
  self:_ValidateMotiveEffect(motive_data)
  if need_refresh_attribute then
    self:_RefreshMotiveAttribute(motive_unique_id)
  end
  return motive_data, true, false
end

function s_CSM_PDD_MotiveData:_RawGetMotiveData(motive_unique_id, also_find_temp, try)
  local motive_data = self._motive_data_map[motive_unique_id]
  if nil == motive_data and also_find_temp then
    motive_data = self._temp_motive_data_map[motive_unique_id]
  end
  if nil == motive_data and not try then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:_RawGetMotiveData: Motive data not found by unique id = %s", tostring(motive_unique_id))
  end
  return motive_data
end

function s_CSM_PDD_MotiveData:_FinishDataWaiting()
  if self._data_waiting_handle ~= nil then
    self._data_waiting_handle:OnWaitingOver()
    self._data_waiting_handle = nil
  end
end

function s_CSM_PDD_MotiveData:_UpdateMotiveOwner()
  local character_motive_unique_id_map = self.CharacterDataSystem:GetCharacterMotiveUniqueIDMap()
  local unique_id_to_inst_id_map = {}
  for inst_id, motive_unique_id in pairs(character_motive_unique_id_map) do
    unique_id_to_inst_id_map[motive_unique_id] = inst_id
  end
  local change_info = {}
  local attr_source = _SP.DataManager.DataEnumTypeConfig.OutsideAttributeSource.Motive
  for _, motive_data in pairs(self._motive_data_map) do
    local new_owner_inst_id = unique_id_to_inst_id_map[motive_data.UniqueID] or 0
    if motive_data.OwnerInstID ~= new_owner_inst_id then
      change_info[#change_info + 1] = string.format("%s: %s => %s", tostring(motive_data.UniqueID), tostring(motive_data.OwnerInstID), tostring(new_owner_inst_id))
      if motive_data.OwnerInstID > 0 then
        self.CharacterOutsideAttributeSystem:SetAttributeDataMap(motive_data.OwnerInstID, attr_source, nil)
      end
      motive_data.OwnerInstID = new_owner_inst_id
      if motive_data.OwnerInstID > 0 then
        self.CharacterOutsideAttributeSystem:SetAttributeDataMap(motive_data.OwnerInstID, attr_source, motive_data.AttributeMap)
      end
    end
  end
  if #change_info > 0 then
    _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_MotiveData:_UpdateMotiveOwner: %s", table.concat(change_info, ", "))
  end
end

function s_CSM_PDD_MotiveData:_FillAttributeData(attribute_data_map, attr_enum, attr_value)
  local attribute_data = attribute_data_map[attr_enum]
  if nil == attribute_data then
    attribute_data = self.CharacterOutsideAttributeSystem:BuildAttributeData(attr_enum)
    attribute_data_map[attr_enum] = attribute_data
  end
  if nil ~= attribute_data then
    attribute_data:SetModValue(attr_enum, _SP.DataManager.DataEnumTypeConfig.OutsideAttributeSource.Motive, attr_value)
  end
  return attribute_data
end

function s_CSM_PDD_MotiveData:_CalcMotiveAttribute(motive_id, level, break_level, refine_level)
  local attribute_map = {}
  local motive_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_MotiveTable, motive_id)
  if nil == motive_cfg then
    _SP.Logger.LogCfgError("P_MotiveTable", motive_id, nil, "s_CSM_PDD_MotiveData:_CalcMotiveAttribute: P_MotiveTable row not found by id = %q", motive_id)
    return attribute_map
  end
  if nil ~= motive_cfg.MAXHP then
    self:_FillAttributeData(attribute_map, _SP.DataManager.DataEnumTypeConfig.Attr_Enum.MAXHP, motive_cfg.MAXHP * self:_GetMainAttributeScale_MAXHP(level, break_level))
  end
  if nil ~= motive_cfg.ATK then
    self:_FillAttributeData(attribute_map, _SP.DataManager.DataEnumTypeConfig.Attr_Enum.ATK, motive_cfg.ATK * self:_GetMainAttributeScale_ATK(level, break_level))
  end
  if nil ~= motive_cfg.SubAttributeType and nil ~= motive_cfg.SubAttributeValue then
    for index, attr_name in ipairs(motive_cfg.SubAttributeType) do
      local attr_enum = self.CharacterOutsideAttributeSystem:GetAttributeEnum(attr_name)
      local attr_value = motive_cfg.SubAttributeValue[index]
      if nil ~= attr_enum and nil ~= attr_value then
        self:_FillAttributeData(attribute_map, attr_enum, attr_value * self:_GetSubAttributeScale(motive_cfg.RefineTemplateID, refine_level))
      else
        _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:_CalcMotiveAttribute: Invalid SubAttributeType = %s and SubAttributeValue = %s found by ID = %s", tostring(attr_name), tostring(attr_value), tostring(motive_id))
      end
    end
  end
  return attribute_map
end

function s_CSM_PDD_MotiveData:_RefreshMotiveAttribute(motive_unique_id)
  _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_MotiveData:_RefreshMotiveAttribute: %q", motive_unique_id)
  local motive_data = self._motive_data_map[motive_unique_id]
  if nil == motive_data then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:_RefreshMotiveAttribute: Motive data not found by unique id = %q !", motive_unique_id)
    return
  end
  motive_data:SetAttributeMap(self:_CalcMotiveAttribute(motive_data.ID, motive_data.Level, motive_data.Break, motive_data.Refine))
  if motive_data.OwnerInstID > 0 then
    self.CharacterOutsideAttributeSystem:SetAttributeDataMap(motive_data.OwnerInstID, _SP.DataManager.DataEnumTypeConfig.OutsideAttributeSource.Motive, motive_data.AttributeMap)
  end
end

function s_CSM_PDD_MotiveData:_HasWearableMotiveForIdentity(character_identity)
  if type(character_identity) ~= "number" then
    return false
  end
  for _, motive_data in pairs(self._motive_data_map) do
    if 0 == motive_data.OwnerInstID and motive_data.Identity == character_identity then
      return true
    end
  end
  return false
end

function s_CSM_PDD_MotiveData:_RefreshMotiveCanWearRedDotForCharacter(inst_id)
  local RedDotUI = self.ParentSubModule.RedDotUI
  if nil == RedDotUI then
    return
  end
  local ConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType
  local worn_motive_unique_id = self.CharacterDataSystem:GetMotiveUniqueID(inst_id)
  local has_wearable = false
  if nil == worn_motive_unique_id then
    local character_identity = self.CharacterDataSystem:GetCharacterIdentity(inst_id)
    has_wearable = self:_HasWearableMotiveForIdentity(character_identity)
  end
  RedDotUI:SetRedDotActive(ConfigType.Character_Motive_CanWear, inst_id, has_wearable, "MotiveCanWear:Refresh")
end

function s_CSM_PDD_MotiveData:_RefreshMotiveCanWearRedDot(change_type)
  local RedDotUI = self.ParentSubModule.RedDotUI
  if nil == RedDotUI then
    return
  end
  local character_map = self.ParentSubModule:GetCharacterDataMap(self.ParentSubModule.CharacterDataSource.Server)
  if nil == character_map then
    return
  end
  local ConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType
  for inst_id in pairs(character_map) do
    local is_active = RedDotUI:IsRedDotActive(ConfigType.Character_Motive_CanWear, inst_id)
    if not (nil ~= change_type and (1 ~= change_type or is_active)) or 2 == change_type and is_active then
      self:_RefreshMotiveCanWearRedDotForCharacter(inst_id)
    end
  end
end

function s_CSM_PDD_MotiveData:_OnMotiveOwnerChanged()
  self:_UpdateMotiveOwner()
  self:_RefreshMotiveCanWearRedDot()
end

function s_CSM_PDD_MotiveData:_OnNewCharacter(inst_id)
  self:_RefreshMotiveCanWearRedDotForCharacter(inst_id)
end

function s_CSM_PDD_MotiveData:GetMotiveIDByItemID(item_id, try)
  local motive_id = self._item_id_to_motive_id[item_id]
  if nil == motive_id and not try then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetMotiveIDByItemID: motive id not found by item id = %s", tostring(item_id))
  end
  return motive_id
end

function s_CSM_PDD_MotiveData:GetItemIDByMotiveID(motive_id, try)
  local item_id = self._motive_id_to_item_id[motive_id]
  if nil == item_id and not try then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetItemIDByMotiveID: Item id not found by motive id = %s", tostring(motive_id))
  end
  return item_id
end

function s_CSM_PDD_MotiveData:GetMotiveData(motive_unique_id)
  if type(motive_unique_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetMotiveData: Invalid motive_unique_id = %s", tostring(motive_unique_id))
    return nil
  end
  local motive_data = self:_RawGetMotiveData(motive_unique_id, true)
  return nil ~= motive_data and motive_data:Const() or nil
end

function s_CSM_PDD_MotiveData:HasMotiveData(motive_unique_id)
  return self:_RawGetMotiveData(motive_unique_id, true, true) ~= nil
end

function s_CSM_PDD_MotiveData:GetAllMotiveDataMap()
  local const_motive_data_map = _SP.SPUtil.MakeDeepConst(self._motive_data_map)
  return const_motive_data_map
end

function s_CSM_PDD_MotiveData:GetAllTempMotiveDataMap()
  local const_motive_data_map = _SP.SPUtil.MakeDeepConst(self._temp_motive_data_map)
  return const_motive_data_map
end

function s_CSM_PDD_MotiveData:GetAllMotiveDataList(out_motive_data_list)
  if type(out_motive_data_list) ~= "table" then
    out_motive_data_list = {}
  end
  for _, motive_data in pairs(self._motive_data_map) do
    out_motive_data_list[#out_motive_data_list + 1] = motive_data:Const()
  end
  return out_motive_data_list
end

function s_CSM_PDD_MotiveData:GetMotiveItemData(motive_unique_id)
  return self._motive_item_data_map[motive_unique_id]
end

function s_CSM_PDD_MotiveData:GetAllMotiveItemDataMap()
  return _SP.SPUtil.MakeConst(self._motive_item_data_map)
end

function s_CSM_PDD_MotiveData:GetAllMotiveItemDataList(out_motive_item_data_list)
  if type(out_motive_item_data_list) ~= "table" then
    out_motive_item_data_list = {}
  end
  for _, motive_item_data in pairs(self._motive_item_data_map) do
    out_motive_item_data_list[#out_motive_item_data_list + 1] = motive_item_data
  end
  return out_motive_item_data_list
end

function s_CSM_PDD_MotiveData:GetAllTempMotiveDataList(out_motive_data_list)
  if type(out_motive_data_list) ~= "table" then
    out_motive_data_list = {}
  end
  for _, motive_data in pairs(self._temp_motive_data_map) do
    out_motive_data_list[#out_motive_data_list + 1] = motive_data:Const()
  end
  return out_motive_data_list
end

function s_CSM_PDD_MotiveData:GetMotiveCount(motive_id)
  local count = 0
  for _, motive_data in pairs(self._motive_data_map) do
    if nil == motive_id or motive_data.ID == motive_id then
      count = count + 1
    end
  end
  return count
end

function s_CSM_PDD_MotiveData:GetMotiveUnlockCount()
  local count = 0
  local motive_id_set = self.ParentSubModule:BorrowTempTable()
  for _, motive_data in pairs(self._motive_data_map) do
    if not motive_id_set[motive_data.ID] then
      count = count + 1
      motive_id_set[motive_data.ID] = true
    end
  end
  self.ParentSubModule:ReturnTempTable(motive_id_set)
  return count
end

function s_CSM_PDD_MotiveData:GetCharacterMotiveData(inst_id)
  local data_source = self.ParentSubModule:GuessCharacterDataSource(inst_id)
  if data_source == _SP.DataManager.DataEnumTypeConfig.CharacterDataSource.Server then
    return self:_RawGetMotiveData(self.CharacterDataSystem:GetMotiveUniqueID(inst_id) or 0, true, true)
  else
    for _, motive_data in pairs(self._temp_motive_data_map) do
      if motive_data.OwnerInstID == inst_id then
        return motive_data
      end
    end
  end
  return nil
end

function s_CSM_PDD_MotiveData:GetAllCharacterMotiveDataMap()
  local character_motive_unique_id_map = self.CharacterDataSystem:GetCharacterMotiveUniqueIDMap()
  local character_motive_data_map = {}
  for inst_id, unique_id in pairs(character_motive_unique_id_map) do
    local motive_data = self._motive_data_map[unique_id]
    if nil ~= motive_data then
      character_motive_data_map[inst_id] = motive_data:Const()
    end
  end
  for _, motive_data in pairs(self._temp_motive_data_map) do
    if nil == character_motive_data_map[motive_data.OwnerInstID] then
      character_motive_data_map[motive_data.OwnerInstID] = motive_data:Const()
    end
  end
  return character_motive_data_map
end

function s_CSM_PDD_MotiveData:GetAllCharacterMotiveDataList(include_temp_motive_data, out_character_motive_data_list)
  local character_motive_unique_id_map = self.CharacterDataSystem:GetCharacterMotiveUniqueIDMap()
  if type(out_character_motive_data_list) ~= "table" then
    out_character_motive_data_list = {}
  end
  for _, unique_id in pairs(character_motive_unique_id_map) do
    local motive_data = self._motive_data_map[unique_id]
    if nil ~= motive_data then
      out_character_motive_data_list[#out_character_motive_data_list + 1] = motive_data:Const()
    end
  end
  if include_temp_motive_data then
    for _, motive_data in pairs(self._temp_motive_data_map) do
      out_character_motive_data_list[#out_character_motive_data_list + 1] = motive_data:Const()
    end
  end
  return out_character_motive_data_list
end

function s_CSM_PDD_MotiveData:GetOwnerInstID(motive_unique_id)
  local motive_data = self:_RawGetMotiveData(motive_unique_id, true)
  return nil ~= motive_data and motive_data.OwnerInstID or 0
end

function s_CSM_PDD_MotiveData:GetAffixesFromMotive(inst_id_list)
  local character_affix_list_map = {}
  if type(inst_id_list) ~= "table" then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetAffixesFromMotive: Invalid inst_id_list = %s", tostring(inst_id_list))
    return character_affix_list_map
  end
  local P_MotiveEffectTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_MotiveEffectTable)
  if nil == P_MotiveEffectTable then
    _SP.Logger.LogCfgError("P_MotiveEffectTable", nil, nil, "s_CSM_PDD_MotiveData:GetAffixesFromMotive: P_MotiveEffectTable not found !")
    return character_affix_list_map
  end
  for _, inst_id in pairs(inst_id_list) do
    local character_data = self.ParentSubModule:GetCharacterData(inst_id)
    local motive_unique_id = nil ~= character_data and character_data.motive_uniq_id or 0
    local motive_data = self:_RawGetMotiveData(motive_unique_id, true)
    if nil ~= character_data and nil ~= motive_data and character_data.Identity_Type == motive_data.Identity then
      local motive_effect_cfg = P_MotiveEffectTable[motive_data.EffectID]
      if nil ~= motive_effect_cfg then
        character_affix_list_map[inst_id] = _SP.CopyTable(motive_effect_cfg.AffixID, {})
      else
        _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetAffixesFromMotive: P_MotiveEffectTable not found by id = %q", motive_data.EffectID)
      end
    end
  end
  return character_affix_list_map
end

function s_CSM_PDD_MotiveData:BuildPreviewData(item_id, level, refine, explicit_break_level, explicit_skin_id)
  if type(item_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:BuildPreviewData: Invalid item id = %s !", tostring(item_id))
    return nil
  end
  local item_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ItemTable, item_id)
  if nil == item_cfg then
    _SP.Logger.LogCfgError("P_ItemTable", item_id, nil, "s_CSM_PDD_MotiveData:BuildPreviewData: P_ItemTable row not found by id = %q", item_id)
    return nil
  end
  if nil == item_cfg.ShowType then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:BuildPreviewData: Invalid item type by id = %q", item_id)
    return nil
  end
  local bIsFakeMotive = nil ~= item_cfg.UseType and item_cfg.UseType == _SP.DataManager.DataEnumTypeConfig.UseEffectType.FakeMotive
  if not bIsFakeMotive then
    local type_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ItemTypeTable, item_cfg.ShowType)
    if nil == type_cfg then
      _SP.Logger.LogCfgError("P_ItemTypeTable", item_cfg.ShowType, nil, "s_CSM_PDD_MotiveData:BuildPreviewData: P_ItemTypeTable row not found by item_cfg.ShowType = %q", item_cfg.ShowType)
      return nil
    end
    if type_cfg.ItemType ~= _SP.DataManager.DataEnumTypeConfig.ItemType.Motive then
      _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:BuildPreviewData: Wrong item type = %s", tostring(item_cfg.ItemType))
      return nil
    end
  end
  local motive_id = math.tointeger(item_cfg.Param[1])
  if nil == motive_id then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:BuildPreviewData: Invalid motive id = %s !", tostring(item_cfg.Param[1]))
    return nil
  end
  local min_level, max_level = self:GetMinLevel(), self:GetMaxLevelByTableID(motive_id)
  if type(level) ~= "number" or level < min_level then
    level = min_level
  elseif max_level < level then
    level = max_level
  end
  local break_level = explicit_break_level or self:_GuessBreakLevel(level)
  local min_refine, max_refine = self:GetMinRefine(), self:GetMaxRefineByTableID(motive_id)
  if type(refine) ~= "number" or refine < min_refine then
    refine = min_refine
  elseif max_refine < refine then
    refine = max_refine
  end
  local motive_data = MotiveDataClass.New(motive_id, item_id, {
    gain_timestamp = os.time() * 1000,
    level = level,
    break_level = break_level,
    skin_id = explicit_skin_id or 0,
    refine = refine,
    is_temp = true
  })
  if nil == motive_data then
    return nil
  end
  motive_data:SetAttributeMap(self:_CalcMotiveAttribute(motive_id, level, break_level, refine))
  return motive_data
end

function s_CSM_PDD_MotiveData:BuildMaxPreviewData(item_id, refine)
  if type(item_id) ~= "number" then
    return nil
  end
  local item_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ItemTable, item_id)
  local motive_id = nil ~= item_cfg and type(item_cfg.Param) == "table" and math.tointeger(item_cfg.Param[1]) or nil
  if nil == motive_id then
    return nil
  end
  local max_break = self:GetMaxBreakLevelByTableID(motive_id)
  local max_level = self:GetCurrentMaxLevelByTableID(motive_id, max_break)
  local motive_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_MotiveTable, motive_id)
  local skin_id = 0
  if nil ~= motive_cfg and max_break >= self.MotiveConst.SkinRewardBreakLevel then
    skin_id = motive_cfg.BreakSkinID or 0
  end
  return self:BuildPreviewData(item_id, max_level, refine, max_break, skin_id)
end

function s_CSM_PDD_MotiveData:BuildMotiveDataByState(motive_id, level, refine, break_level, owner_inst_id)
  local item_id = self:GetItemIDByMotiveID(motive_id, true)
  if nil == item_id then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:BuildMotiveDataByState: Item id not found by motive id = %s", tostring(motive_id))
    return nil, nil
  end
  local target_break_level = break_level or self:_GuessBreakLevel(level)
  local options = self.ParentSubModule:BorrowTempTable()
  options.unique_id = motive_id
  options.owner_inst_id = owner_inst_id or 0
  options.level = level
  options.break_level = target_break_level
  options.refine = refine
  options.is_temp = true
  local motive_data = MotiveDataClass.New(motive_id, item_id, options)
  self.ParentSubModule:ReturnTempTable(options)
  if nil == motive_data then
    return nil, nil
  end
  local attribute_map = self:_CalcMotiveAttribute(motive_id, level, target_break_level, refine)
  motive_data:SetAttributeMap(attribute_map)
  return motive_data, attribute_map
end

function s_CSM_PDD_MotiveData:GetBreakLevelByMotiveLevel(level)
  return self:_GuessBreakLevel(level)
end

function s_CSM_PDD_MotiveData:GetAttributeDataMap(motive_unique_id)
  if type(motive_unique_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetAttributeDataMap: Invalid motive_unique_id = %s", tostring(motive_unique_id))
    return nil
  end
  local motive_data = self:_RawGetMotiveData(motive_unique_id, true)
  if nil == motive_data then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetAttributeDataMap: Motive data not found by motive_unique_id = %q", motive_unique_id)
    return nil
  end
  local const_attribute_map = _SP.SPUtil.MakeDeepConst(motive_data.AttributeMap)
  return const_attribute_map
end

function s_CSM_PDD_MotiveData:GetAttributeValueMap(motive_unique_id)
  if type(motive_unique_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetAttributeValueMap: Invalid motive_unique_id = %s", tostring(motive_unique_id))
    return nil
  end
  local motive_data = self:_RawGetMotiveData(motive_unique_id, true)
  if nil == motive_data then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetAttributeValueMap: Motive data not found by motive_unique_id = %q", motive_unique_id)
    return nil
  end
  local attr_enum_to_value_map = {}
  for _, outside_attribute_data in pairs(motive_data.AttributeMap) do
    attr_enum_to_value_map[outside_attribute_data.ID] = outside_attribute_data.Value
  end
  return attr_enum_to_value_map
end

function s_CSM_PDD_MotiveData:GetInitAttributeDataMap(motive_id)
  if type(motive_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetInitAttributeDataMap: Invalid motive_id = %s", tostring(motive_id))
    return nil
  end
  return self:_CalcMotiveAttribute(motive_id, self.MotiveConst.LevelMin, 0, 1)
end

function s_CSM_PDD_MotiveData:GetInitAttributeValueMap(motive_id)
  if type(motive_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetInitAttributeValueMap: Invalid motive_id = %s", tostring(motive_id))
    return nil
  end
  local attribute_data_map = self:GetInitAttributeDataMap(motive_id)
  if nil == attribute_data_map then
    return nil
  end
  local attr_enum_to_value_map = {}
  for _, outside_attribute_data in pairs(attribute_data_map) do
    attr_enum_to_value_map[outside_attribute_data.ID] = outside_attribute_data.Value
  end
  return attr_enum_to_value_map
end

function s_CSM_PDD_MotiveData:_MakeMotiveLevelUpAttributeInfo(attr_enum, name, order, attr_value_before, attr_value_after)
  local is_percent_value = self.CharacterOutsideAttributeSystem:IsPercentageAttribute(attr_enum)
  local attribute_info = {}
  attribute_info.ID = attr_enum
  attribute_info.ShowName = _SP.MultiLanguageManager:GetLanguageTransData(name)
  attribute_info.Icon = self.ParentSubModule.OutsideAttribute:GetAttributeIconPath(attr_enum)
  attribute_info.Order = order or math.huge
  attribute_info.RawValueBefore = attr_value_before
  attribute_info.ValueBefore = is_percent_value and string.format("%.2f%%", attr_value_before * 0.01) or tostring(math.floor(attr_value_before))
  attribute_info.RawValueAfter = attr_value_after
  attribute_info.ValueAfter = is_percent_value and string.format("%.2f%%", attr_value_after * 0.01) or tostring(math.floor(attr_value_after))
  attribute_info.IsPercentValue = is_percent_value
  return attribute_info
end

function s_CSM_PDD_MotiveData:GetLevelUpAttribute(motive_unique_id)
  if type(motive_unique_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetLevelUpAttribute: Invalid motive_unique_id = %s", tostring(motive_unique_id))
    return nil
  end
  local motive_data = self:_RawGetMotiveData(motive_unique_id, true)
  if nil == motive_data then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetLevelUpAttribute: Motive data not found by unique id = %q !", motive_unique_id)
    return nil
  end
  return self:GetLevelUpAttributeByTableID(motive_data.ID, motive_data.Level, motive_data.Break, motive_data.Refine)
end

function s_CSM_PDD_MotiveData:GetLevelUpAttributeByTableID(motive_id, level, break_level, refine_level)
  local motive_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_MotiveTable, motive_id)
  if nil == motive_cfg then
    _SP.Logger.LogCfgError("P_MotiveTable", motive_id, nil, "s_CSM_PDD_MotiveData:GetLevelUpAttributeByTableID: P_MotiveTable row not found by id = %q", motive_id)
    return nil
  end
  local attribute_info_list = {}
  if nil ~= motive_cfg.MAXHP and nil ~= self._attr_display_cache.MAXHP then
    local attr_enum = _SP.DataManager.DataEnumTypeConfig.Attr_Enum.MAXHP
    local attr_value = motive_cfg.MAXHP * self:_GetMainAttributeScale_MAXHP(level, break_level)
    attribute_info_list[#attribute_info_list + 1] = self:_MakeMotiveLevelUpAttributeInfo(attr_enum, self._attr_display_cache.MAXHP.Name, self._attr_display_cache.MAXHP.Order, attr_value, attr_value)
  end
  if nil ~= motive_cfg.ATK and nil ~= self._attr_display_cache.ATK then
    local attr_enum = _SP.DataManager.DataEnumTypeConfig.Attr_Enum.ATK
    local attr_value = motive_cfg.ATK * self:_GetMainAttributeScale_ATK(level, break_level)
    attribute_info_list[#attribute_info_list + 1] = self:_MakeMotiveLevelUpAttributeInfo(attr_enum, self._attr_display_cache.ATK.Name, self._attr_display_cache.ATK.Order, attr_value, attr_value)
  end
  if nil ~= motive_cfg.SubAttributeType and nil ~= motive_cfg.SubAttributeValue then
    for index, attr_name in ipairs(motive_cfg.SubAttributeType) do
      local attr_enum = self.CharacterOutsideAttributeSystem:GetAttributeEnum(attr_name)
      local attr_value = motive_cfg.SubAttributeValue[index]
      if nil ~= attr_enum and nil ~= attr_value then
        local display_data = self._attr_display_cache[attr_name]
        if nil ~= display_data then
          attr_value = attr_value * self:_GetSubAttributeScale(motive_cfg.RefineTemplateID, refine_level)
          attribute_info_list[#attribute_info_list + 1] = self:_MakeMotiveLevelUpAttributeInfo(attr_enum, display_data.Name, display_data.Order, attr_value, attr_value)
        end
      else
        _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetLevelUpAttributeByTableID: Invalid SubAttributeType = %s and SubAttributeValue = %s found by ID = %s", tostring(attr_name), tostring(attr_value), tostring(motive_id))
      end
    end
  end
  _SP.SPUtil.SortByField(attribute_info_list, "Order", true)
  return attribute_info_list
end

function s_CSM_PDD_MotiveData:GetLevelUpAttributeDifference(motive_unique_id, level_to, changed_only)
  if type(motive_unique_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetLevelUpAttributeDifference: Invalid motive_unique_id = %s", tostring(motive_unique_id))
    return nil
  end
  local motive_data = self:_RawGetMotiveData(motive_unique_id, false)
  if nil == motive_data then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetLevelUpAttributeDifference: Motive data not found by unique id = %q !", motive_unique_id)
    return nil
  end
  if level_to <= motive_data.Level then
    return self:GetLevelUpAttribute(motive_unique_id)
  end
  return self:GetLevelUpAttributeDifferenceByTableID(motive_data.ID, motive_data.Break, motive_data.Refine, level_to, motive_data.Level, changed_only)
end

function s_CSM_PDD_MotiveData:GetLevelUpAttributeDifferenceByTableID(motive_id, break_level, refine_level, level_to, level_from, changed_only)
  if type(motive_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetLevelUpAttributeDifferenceByTableID: Invalid motive_id = %s", tostring(motive_id))
    return nil
  end
  if type(break_level) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetLevelUpAttributeDifferenceByTableID: Invalid break_level = %s", tostring(break_level))
    return nil
  end
  if type(refine_level) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetLevelUpAttributeDifferenceByTableID: Invalid refine_level = %s", tostring(refine_level))
    return nil
  end
  local motive_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_MotiveTable, motive_id)
  if nil == motive_cfg then
    _SP.Logger.LogCfgError("P_MotiveTable", motive_id, nil, "s_CSM_PDD_MotiveData:GetLevelUpAttributeDifferenceByTableID: P_MotiveTable row not found by id = %s", tostring(motive_id))
    return nil
  end
  if type(level_to) ~= "number" or level_to < self.MotiveConst.LevelMin or level_to > self:GetMaxLevelByTableID(motive_id) then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetLevelUpAttributeDifferenceByTableID: Invalid target level (%s)", tostring(level_to))
    return nil
  end
  if type(level_from) ~= "number" or level_to <= level_from then
    level_from = level_to - 1
  end
  local attribute_info_list = {}
  if nil ~= motive_cfg.MAXHP and nil ~= self._attr_display_cache.MAXHP then
    local attr_enum = _SP.DataManager.DataEnumTypeConfig.Attr_Enum.MAXHP
    local value_from = motive_cfg.MAXHP * self:_GetMainAttributeScale_MAXHP(level_from, break_level)
    local value_to = motive_cfg.MAXHP * self:_GetMainAttributeScale_MAXHP(level_to, break_level)
    if not changed_only or value_to ~= value_from then
      attribute_info_list[#attribute_info_list + 1] = self:_MakeMotiveLevelUpAttributeInfo(attr_enum, self._attr_display_cache.MAXHP.Name, self._attr_display_cache.MAXHP.Order, value_from, value_to)
    end
  end
  if nil ~= motive_cfg.ATK and nil ~= self._attr_display_cache.ATK then
    local attr_enum = _SP.DataManager.DataEnumTypeConfig.Attr_Enum.ATK
    local value_from = motive_cfg.ATK * self:_GetMainAttributeScale_ATK(level_from, break_level)
    local value_to = motive_cfg.ATK * self:_GetMainAttributeScale_ATK(level_to, break_level)
    if not changed_only or value_to ~= value_from then
      attribute_info_list[#attribute_info_list + 1] = self:_MakeMotiveLevelUpAttributeInfo(attr_enum, self._attr_display_cache.ATK.Name, self._attr_display_cache.ATK.Order, value_from, value_to)
    end
  end
  if not changed_only and nil ~= motive_cfg.SubAttributeType and nil ~= motive_cfg.SubAttributeValue then
    for index, attr_name in ipairs(motive_cfg.SubAttributeType) do
      local attr_enum = self.CharacterOutsideAttributeSystem:GetAttributeEnum(attr_name)
      local attr_value = motive_cfg.SubAttributeValue[index]
      if nil ~= attr_enum and nil ~= attr_value then
        local display_data = self._attr_display_cache[attr_name]
        if nil ~= display_data then
          attr_value = attr_value * self:_GetSubAttributeScale(motive_cfg.RefineTemplateID, refine_level)
          attribute_info_list[#attribute_info_list + 1] = self:_MakeMotiveLevelUpAttributeInfo(attr_enum, display_data.Name, display_data.Order, attr_value, attr_value)
        end
      else
        _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetLevelUpAttributeDifferenceByTableID: Invalid SubAttributeType = %s and SubAttributeValue = %s found by ID = %s", tostring(attr_name), tostring(attr_value), tostring(motive_id))
      end
    end
  end
  _SP.SPUtil.SortByField(attribute_info_list, "Order", true)
  return attribute_info_list
end

function s_CSM_PDD_MotiveData:GetBreakUpAttributeDifference(motive_unique_id, changed_only)
  if type(motive_unique_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetBreakUpAttributeDifference: Invalid motive_unique_id = %s", tostring(motive_unique_id))
    return nil
  end
  local motive_data = self:_RawGetMotiveData(motive_unique_id, false)
  if nil == motive_data then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetBreakUpAttributeDifference: Motive data not found by unique id = %q !", motive_unique_id)
    return nil
  end
  return self:GetBreakUpAttributeDifferenceByTableID(motive_data.ID, motive_data.Level, motive_data.Refine, motive_data.Break + 1, motive_data.Break, changed_only)
end

function s_CSM_PDD_MotiveData:GetBreakUpAttributeDifferenceByTableID(motive_id, level, refine_level, break_level_to, break_level_from, changed_only)
  if type(motive_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetBreakUpAttributeDifferenceByTableID: Invalid motive_id = %s", tostring(motive_id))
    return nil
  end
  if type(level) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetBreakUpAttributeDifferenceByTableID: Invalid level = %s", tostring(level))
    return nil
  end
  if type(refine_level) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetBreakUpAttributeDifferenceByTableID: Invalid refine_level = %s", tostring(refine_level))
    return nil
  end
  local motive_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_MotiveTable, motive_id)
  if nil == motive_cfg then
    _SP.Logger.LogCfgError("P_MotiveTable", motive_id, nil, "s_CSM_PDD_MotiveData:GetBreakUpAttributeDifferenceByTableID: P_MotiveTable row not found by id = %s", tostring(motive_id))
    return nil
  end
  if type(break_level_to) ~= "number" or break_level_to < self:GetMinBreakLevel() or break_level_to > self:GetMaxBreakLevelByTableID(motive_id) then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetBreakUpAttributeDifferenceByTableID: Invalid target break level (%s)", tostring(break_level_to))
    return nil
  end
  if type(break_level_from) ~= "number" or break_level_to <= break_level_from then
    break_level_from = break_level_to - 1
  end
  local attribute_info_list = {}
  if nil ~= motive_cfg.MAXHP and nil ~= self._attr_display_cache.MAXHP then
    local attr_enum = _SP.DataManager.DataEnumTypeConfig.Attr_Enum.MAXHP
    local value_from = motive_cfg.MAXHP * self:_GetMainAttributeScale_MAXHP(level, break_level_from)
    local value_to = motive_cfg.MAXHP * self:_GetMainAttributeScale_MAXHP(level, break_level_to)
    if not changed_only or value_to ~= value_from then
      attribute_info_list[#attribute_info_list + 1] = self:_MakeMotiveLevelUpAttributeInfo(attr_enum, self._attr_display_cache.MAXHP.Name, self._attr_display_cache.MAXHP.Order, value_from, value_to)
    end
  end
  if nil ~= motive_cfg.ATK and nil ~= self._attr_display_cache.ATK then
    local attr_enum = _SP.DataManager.DataEnumTypeConfig.Attr_Enum.ATK
    local value_from = motive_cfg.ATK * self:_GetMainAttributeScale_ATK(level, break_level_from)
    local value_to = motive_cfg.ATK * self:_GetMainAttributeScale_ATK(level, break_level_to)
    if not changed_only or value_to ~= value_from then
      attribute_info_list[#attribute_info_list + 1] = self:_MakeMotiveLevelUpAttributeInfo(attr_enum, self._attr_display_cache.ATK.Name, self._attr_display_cache.ATK.Order, value_from, value_to)
    end
  end
  if not changed_only and nil ~= motive_cfg.SubAttributeType and nil ~= motive_cfg.SubAttributeValue then
    for index, attr_name in ipairs(motive_cfg.SubAttributeType) do
      local attr_enum = self.CharacterOutsideAttributeSystem:GetAttributeEnum(attr_name)
      local attr_value = motive_cfg.SubAttributeValue[index]
      if nil ~= attr_enum and nil ~= attr_value then
        local display_data = self._attr_display_cache[attr_name]
        if nil ~= display_data then
          attr_value = attr_value * self:_GetSubAttributeScale(motive_cfg.RefineTemplateID, refine_level)
          attribute_info_list[#attribute_info_list + 1] = self:_MakeMotiveLevelUpAttributeInfo(attr_enum, display_data.Name, display_data.Order, attr_value, attr_value)
        end
      else
        _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetBreakUpAttributeDifferenceByTableID: Invalid SubAttributeType = %s and SubAttributeValue = %s found by ID = %s", tostring(attr_name), tostring(attr_value), tostring(motive_id))
      end
    end
  end
  _SP.SPUtil.SortByField(attribute_info_list, "Order", true)
  return attribute_info_list
end

function s_CSM_PDD_MotiveData:GetRefineUpAttribute(motive_unique_id)
  if type(motive_unique_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetRefineUpAttribute: Invalid motive_unique_id = %s", tostring(motive_unique_id))
    return nil
  end
  local motive_data = self:_RawGetMotiveData(motive_unique_id, true)
  if nil == motive_data then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetRefineUpAttribute: Motive data not found by unique id = %q !", motive_unique_id)
    return nil
  end
  return self:GetRefineUpAttributeByTableID(motive_data.ID, motive_data.Refine)
end

function s_CSM_PDD_MotiveData:GetRefineUpAttributeByTableID(motive_id, refine_level)
  local motive_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_MotiveTable, motive_id)
  if nil == motive_cfg then
    _SP.Logger.LogCfgError("P_MotiveTable", motive_id, nil, "s_CSM_PDD_MotiveData:GetRefineUpAttributeByTableID: P_MotiveTable row not found by id = %q", motive_id)
    return nil
  end
  local attribute_info_list = {}
  if nil ~= motive_cfg.SubAttributeType and nil ~= motive_cfg.SubAttributeValue then
    local attr_scale = self:_GetSubAttributeScale(motive_cfg.RefineTemplateID, refine_level)
    for index, attr_name in ipairs(motive_cfg.SubAttributeType) do
      local attr_enum = self.CharacterOutsideAttributeSystem:GetAttributeEnum(attr_name)
      local attr_value = motive_cfg.SubAttributeValue[index]
      if nil ~= attr_enum and nil ~= attr_value then
        local display_data = self._attr_display_cache[attr_name]
        if nil ~= display_data then
          attr_value = attr_value * attr_scale
          attribute_info_list[#attribute_info_list + 1] = self:_MakeMotiveLevelUpAttributeInfo(attr_enum, display_data.Name, display_data.Order, attr_value, attr_value)
        end
      else
        _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetRefineUpAttributeByTableID: Invalid SubAttributeType = %s and SubAttributeValue = %s found by ID = %s", tostring(attr_name), tostring(attr_value), tostring(motive_id))
      end
    end
  end
  _SP.SPUtil.SortByField(attribute_info_list, "Order", true)
  return attribute_info_list
end

function s_CSM_PDD_MotiveData:GetRefineUpAttributeDifference(motive_unique_id, refine_to, changed_only)
  if type(motive_unique_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetRefineUpAttributeDifference: Invalid motive_unique_id = %s", tostring(motive_unique_id))
    return nil
  end
  local motive_data = self:_RawGetMotiveData(motive_unique_id, false)
  if nil == motive_data then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetRefineUpAttributeDifference: Motive data not found by unique id = %q !", motive_unique_id)
    return nil
  end
  if refine_to <= motive_data.Refine then
    return self:GetRefineUpAttribute(motive_unique_id)
  end
  return self:GetRefineUpAttributeDifferenceByTableID(motive_data.ID, refine_to, motive_data.Refine, changed_only)
end

function s_CSM_PDD_MotiveData:GetRefineUpAttributeDifferenceByTableID(motive_id, refine_to, refine_from, changed_only)
  if type(motive_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetRefineUpAttributeDifferenceByTableID: Invalid motive_id = %s", tostring(motive_id))
    return nil
  end
  local motive_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_MotiveTable, motive_id)
  if nil == motive_cfg then
    _SP.Logger.LogCfgError("P_MotiveTable", motive_id, nil, "s_CSM_PDD_MotiveData:GetRefineUpAttributeDifferenceByTableID: P_MotiveTable row not found by id = %s", tostring(motive_id))
    return nil
  end
  if type(refine_to) ~= "number" or refine_to < self:GetMinRefine() or refine_to > self:GetMaxRefineByTableID(motive_id) then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetRefineUpAttributeDifferenceByTableID: Invalid target level (%s)", tostring(refine_to))
    return nil
  end
  if type(refine_from) ~= "number" or refine_to <= refine_from then
    refine_from = refine_to - 1
  end
  local attribute_info_list = {}
  if not changed_only and nil ~= motive_cfg.SubAttributeType and nil ~= motive_cfg.SubAttributeValue then
    local attr_scale_from = self:_GetSubAttributeScale(motive_cfg.RefineTemplateID, refine_from)
    local attr_scale_to = self:_GetSubAttributeScale(motive_cfg.RefineTemplateID, refine_to)
    for index, attr_name in ipairs(motive_cfg.SubAttributeType) do
      local attr_enum = self.CharacterOutsideAttributeSystem:GetAttributeEnum(attr_name)
      local attr_value = motive_cfg.SubAttributeValue[index]
      if nil ~= attr_enum and nil ~= attr_value then
        local display_data = self._attr_display_cache[attr_name]
        if nil ~= display_data then
          local value_from = attr_value * attr_scale_from
          local value_to = attr_value * attr_scale_to
          attribute_info_list[#attribute_info_list + 1] = self:_MakeMotiveLevelUpAttributeInfo(attr_enum, display_data.Name, display_data.Order, value_from, value_to)
        end
      else
        _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetRefineUpAttributeByTableID: Invalid SubAttributeType = %s and SubAttributeValue = %s found by ID = %s", tostring(attr_name), tostring(attr_value), tostring(motive_id))
      end
    end
  end
  _SP.SPUtil.SortByField(attribute_info_list, "Order", true)
  return attribute_info_list
end

function s_CSM_PDD_MotiveData:GetExp(motive_unique_id)
  local motive_data = self:_RawGetMotiveData(motive_unique_id, true)
  return nil ~= motive_data and motive_data.Exp or 0
end

function s_CSM_PDD_MotiveData:GetMaxExp(motive_unique_id)
  local motive_data = self:_RawGetMotiveData(motive_unique_id, true)
  return nil ~= motive_data and self:GetMaxExpInternal(motive_data.Rare, motive_data.Level) or 0
end

function s_CSM_PDD_MotiveData:GetMaxExpInternal(rare, level)
  local cost_info = self:_GetLevelUpCostInfo(rare, level)
  return nil ~= cost_info and cost_info.MaxExp or 0
end

function s_CSM_PDD_MotiveData:GetLevel(motive_unique_id)
  local motive_data = self:_RawGetMotiveData(motive_unique_id, true)
  return nil ~= motive_data and motive_data.Level or self.MotiveConst.LevelMin
end

function s_CSM_PDD_MotiveData:GetMinLevel()
  return self.MotiveConst.LevelMin
end

function s_CSM_PDD_MotiveData:GetMoneyType()
  return self.MotiveConst.LevelUpCurrencyID
end

function s_CSM_PDD_MotiveData:GetMaxLevel(motive_unique_id)
  local motive_data = self:_RawGetMotiveData(motive_unique_id, true)
  if nil == motive_data then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetMaxLevel: Motive data not found by unique id = %q !", motive_unique_id)
    return self.MotiveConst.LevelMin
  end
  return self:GetMaxLevelByTableID(motive_data.ID)
end

function s_CSM_PDD_MotiveData:GetMaxLevelByTableID(motive_id)
  return self.MotiveConst.LevelMax
end

function s_CSM_PDD_MotiveData:GetCurrentMaxLevel(motive_unique_id)
  local motive_data = self:_RawGetMotiveData(motive_unique_id, true)
  if nil == motive_data then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetCurrentMaxLevel: Motive data not found by unique id = %q !", motive_unique_id)
    return self.MotiveConst.LevelMin
  end
  return self:GetCurrentMaxLevelByTableID(motive_data.ID, motive_data.Break)
end

function s_CSM_PDD_MotiveData:GetCurrentMaxLevelByTableID(motive_id, break_level)
  return self:_GetMaxLevelByBreakLevel(break_level)
end

function s_CSM_PDD_MotiveData:GetLevelUpCurrencyID()
  return self.MotiveConst.LevelUpCurrencyID
end

local level_up_cost_item_list

function s_CSM_PDD_MotiveData:GetExpItemList()
  if nil == level_up_cost_item_list then
    local item_id_list = {
      self.MotiveConst.LevelUpItemID1,
      self.MotiveConst.LevelUpItemID2,
      self.MotiveConst.LevelUpItemID3,
      self.MotiveConst.LevelUpItemID4
    }
    for _, item_id in ipairs(item_id_list) do
      local item_info = nil ~= self.ParentSubModule.ItemTableReader and self.ParentSubModule.ItemTableReader:GetReadonlyItemInfoById(item_id) or nil
      if nil ~= item_info then
        if type(item_info.Param) == "table" and #item_info.Param > 0 and item_info.Param[1] > 0 then
          if nil == level_up_cost_item_list then
            level_up_cost_item_list = {}
          end
          level_up_cost_item_list[#level_up_cost_item_list + 1] = {
            item_id = item_id,
            rare = item_info.Rare,
            exp = item_info.Param[1]
          }
        else
          _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetExpItemList: Exp item %s has invalid config exp = %s", tostring(item_id), _SP.TableToString(item_info.Param, 1))
        end
      else
        _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetExpItemList: Exp item config not found by id = %s", tostring(item_id))
      end
    end
    if nil ~= level_up_cost_item_list then
      table.sort(level_up_cost_item_list, function(left, right)
        return left.exp < right.exp
      end)
      level_up_cost_item_list = _SP.SPUtil.MakeConst(level_up_cost_item_list)
    end
  end
  return level_up_cost_item_list
end

function s_CSM_PDD_MotiveData:IsCanBeLevelUpCostMotive(motive_unique_id, print_log)
  local motive_data = self:_RawGetMotiveData(motive_unique_id, false)
  if nil == motive_data then
    if print_log then
      _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_MotiveData:IsCanBeLevelUpCostMotive: Motive data not found by unique id = %q", motive_unique_id)
    end
    return false
  end
  if motive_data:IsSouvenir() then
    if print_log then
      _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_MotiveData:IsCanBeLevelUpCostMotive: Motive (unique id = %q) is souvenir !", motive_unique_id)
    end
    return false
  end
  return true
end

function s_CSM_PDD_MotiveData:_GetExpItemListByRare(rare, count_max, out_exp_item_list)
  local pure_exp_item_list = self:GetExpItemList()
  if nil == pure_exp_item_list then
    return out_exp_item_list
  end
  local BagData = self:GetSubModuleOtherSystem("BagData")
  for _, exp_item in ipairs(pure_exp_item_list) do
    if nil == rare or rare == exp_item.rare then
      local count = BagData:GetItemNumByID(exp_item.item_id)
      if count > 0 then
        out_exp_item_list[#out_exp_item_list + 1] = {
          item_id = exp_item.item_id,
          exp = exp_item.exp,
          count = count
        }
        if count_max <= #out_exp_item_list then
          return out_exp_item_list
        end
      end
    end
  end
  return out_exp_item_list
end

function s_CSM_PDD_MotiveData:_GetExpMotiveListByRare(rare, count_max, exclude_motive, out_exp_motive_list)
  local ItemRare = _SP.DataManager.DataEnumTypeConfig.ItemRare
  if nil == rare or rare >= ItemRare.Blue and rare <= ItemRare.Gold then
    for _, motive_data in pairs(self._motive_data_map) do
      if (nil == rare or rare == motive_data.Rare) and (nil == exclude_motive or exclude_motive ~= motive_data.UniqueID) and 0 == motive_data.LockState and 0 == motive_data.OwnerInstID and self:IsCanBeLevelUpCostMotive(motive_data.UniqueID, false) then
        out_exp_motive_list[#out_exp_motive_list + 1] = {
          motive_unique_id = motive_data.UniqueID,
          item_id = motive_data.ItemID,
          exp = self:GetRecycleExpByTableID(motive_data.Rare, motive_data.Level),
          count = 1
        }
        if count_max <= #out_exp_motive_list then
          return out_exp_motive_list
        end
      end
    end
  end
  return out_exp_motive_list
end

function s_CSM_PDD_MotiveData:GetExpItemListIncludingMotive(rare, count_max, exclude_motive)
  if type(count_max) ~= "number" then
    count_max = 100
  end
  local exp_item_list = {}
  self:_GetExpItemListByRare(rare, count_max, exp_item_list)
  self:_GetExpMotiveListByRare(rare, count_max, exclude_motive, exp_item_list)
  return exp_item_list
end

function s_CSM_PDD_MotiveData:GetRecycleExp(motive_unique_id)
  if type(motive_unique_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetRecycleExp: Invalid motive_unique_id = %s", tostring(motive_unique_id))
    return 0
  end
  local motive_data = self:_RawGetMotiveData(motive_unique_id, false)
  if nil == motive_data then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetRecycleExp: Motive data not found by unique id = %q !", motive_unique_id)
    return 0
  end
  return self:GetRecycleExpByTableID(motive_data.Rare, motive_data.Level)
end

function s_CSM_PDD_MotiveData:GetRecycleExpByTableID(rare, level)
  local rare_exp = 0
  local ItemRare = _SP.DataManager.DataEnumTypeConfig.ItemRare
  if rare == ItemRare.Gold then
    rare_exp = self.MotiveConst.SSRExp
  elseif rare == ItemRare.Purple then
    rare_exp = self.MotiveConst.SRExp
  elseif rare == ItemRare.Blue then
    rare_exp = self.MotiveConst.RExp
  else
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetRecycleExpByTableID: No exp config found by rare = %s", tostring(rare))
  end
  if level == self.MotiveConst.LevelMin then
    return rare_exp
  end
  local level_exp = 0
  for level = self.MotiveConst.LevelMin, level - 1 do
    local cost_info = self:_GetLevelUpCostInfo(rare, level)
    if nil ~= cost_info then
      level_exp = level_exp + cost_info.MaxExp
    else
      _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetRecycleExpByTableID: P_MotiveLevelCostTable cost info not found by rare = %q and level = %q !", rare, level)
    end
  end
  return math.floor(rare_exp + level_exp * self.MotiveConst.ExpRecycleRate * 1.0E-4)
end

function s_CSM_PDD_MotiveData:GetAutoMatchExpItem(motive_unique_id, count_max, rare_max, out_cost_item_list)
  local motive_data = self:_RawGetMotiveData(motive_unique_id, false)
  if nil == motive_data then
    return nil, 0
  end
  local level_max = self:GetCurrentMaxLevel(motive_unique_id)
  local total_exp = -motive_data.Exp
  for level = motive_data.Level, level_max - 1 do
    local level_cost_info = self:_GetLevelUpCostInfo(motive_data.Rare, level)
    if nil ~= level_cost_info then
      total_exp = total_exp + level_cost_info.MaxExp
    else
      _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetAutoMatchExpItemByTableID: P_MotiveLevelCostTable row not found by rare = %s and level = %s !", tostring(motive_data.Rare), tostring(level))
    end
  end
  if total_exp <= 0 then
    return nil, 0
  end
  if type(count_max) ~= "number" then
    count_max = 100
  end
  local ItemRare = _SP.DataManager.DataEnumTypeConfig.ItemRare
  local rare_min = ItemRare.Green
  if type(rare_max) ~= "number" then
    rare_max = ItemRare.Purple
  end
  local current_exp = 0
  local existing_cost_item_map = self.ParentSubModule:BorrowTempTable()
  if nil ~= out_cost_item_list then
    current_exp = self:GetDestLevelByExpItem(motive_unique_id, out_cost_item_list) or 0
    if total_exp <= current_exp or count_max < #out_cost_item_list then
      self.ParentSubModule:ReturnTempTable(existing_cost_item_map)
      local spill_exp = math.max(current_exp - total_exp, 0)
      return out_cost_item_list, spill_exp
    end
    for _, cost_item in ipairs(out_cost_item_list) do
      existing_cost_item_map[cost_item.motive_unique_id or cost_item.item_id] = cost_item
    end
  else
    out_cost_item_list = {}
  end
  local exp_item_cache = self.ParentSubModule:BorrowTempTable()
  local break_flag = false
  for rare = rare_min, rare_max do
    if break_flag then
      break
    end
    local exp_item_list = self:_GetExpItemListByRare(rare, count_max - #out_cost_item_list, self.ParentSubModule:BorrowTempTable())
    for _, exp_item in ipairs(exp_item_list) do
      local existing_cost_item = existing_cost_item_map[exp_item.motive_unique_id or exp_item.item_id]
      local count = math.min(math.ceil((total_exp - current_exp) / exp_item.exp), nil ~= existing_cost_item and math.max(exp_item.count - existing_cost_item.count, 0) or exp_item.count)
      if count > 0 then
        if nil == existing_cost_item then
          out_cost_item_list[#out_cost_item_list + 1] = {
            motive_unique_id = exp_item.motive_unique_id,
            item_id = exp_item.item_id,
            count = count
          }
        else
          existing_cost_item.count = existing_cost_item.count + count
        end
        exp_item_cache[#exp_item_cache + 1] = exp_item
        current_exp = current_exp + count * exp_item.exp
        if total_exp <= current_exp or count_max <= #out_cost_item_list then
          break_flag = true
          break
        end
      end
    end
    self.ParentSubModule:ReturnTempTable(exp_item_list)
  end
  for rare = rare_min, rare_max do
    if break_flag then
      break
    end
    local exp_item_list = self:_GetExpMotiveListByRare(rare, count_max - #out_cost_item_list, motive_unique_id, self.ParentSubModule:BorrowTempTable())
    for _, exp_item in ipairs(exp_item_list) do
      local existing_cost_item = existing_cost_item_map[exp_item.motive_unique_id or exp_item.item_id]
      local count = math.min(math.ceil((total_exp - current_exp) / exp_item.exp), nil ~= existing_cost_item and math.max(exp_item.count - existing_cost_item.count, 0) or exp_item.count)
      if count > 0 then
        if nil == existing_cost_item then
          out_cost_item_list[#out_cost_item_list + 1] = {
            motive_unique_id = exp_item.motive_unique_id,
            item_id = exp_item.item_id,
            count = count
          }
        else
          existing_cost_item.count = existing_cost_item.count + count
        end
        exp_item_cache[#exp_item_cache + 1] = exp_item
        current_exp = current_exp + count * exp_item.exp
        if total_exp <= current_exp or count_max <= #out_cost_item_list then
          break_flag = true
          break
        end
      end
    end
    self.ParentSubModule:ReturnTempTable(exp_item_list)
  end
  self.ParentSubModule:ReturnTempTable(existing_cost_item_map)
  local spill_exp = math.max(current_exp - total_exp, 0)
  if nil ~= out_cost_item_list and spill_exp > 0 then
    for i = #exp_item_cache, 1, -1 do
      local exp_item = exp_item_cache[i]
      local spill_count = math.floor(spill_exp / exp_item.exp)
      if spill_count > 0 then
        for index, cost_item in ipairs(out_cost_item_list) do
          if cost_item.motive_unique_id == exp_item.motive_unique_id and cost_item.item_id == exp_item.item_id then
            if spill_count < cost_item.count then
              spill_exp = spill_exp - spill_count * exp_item.exp
              cost_item.count = cost_item.count - spill_count
              break
            end
            spill_exp = spill_exp - cost_item.count * exp_item.exp
            table.remove(out_cost_item_list, index)
            break
          end
        end
      end
    end
  end
  self.ParentSubModule:ReturnTempTable(exp_item_cache)
  return out_cost_item_list, spill_exp
end

function s_CSM_PDD_MotiveData:GetAutoMatchExpItemByTableID(rare, exp, level, level_max, count_max, rare_max)
  local total_exp = -exp
  for level = level, level_max - 1 do
    local level_cost_info = self:_GetLevelUpCostInfo(rare, level)
    if nil ~= level_cost_info then
      total_exp = total_exp + level_cost_info.MaxExp
    else
      _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetAutoMatchExpItemByTableID: P_MotiveLevelCostTable row not found by rare = %s and level = %s !", tostring(rare), tostring(level))
    end
  end
  if total_exp <= 0 then
    return nil, 0
  end
  if type(count_max) ~= "number" then
    count_max = 100
  end
  local ItemRare = _SP.DataManager.DataEnumTypeConfig.ItemRare
  local rare_min = ItemRare.Green
  if type(rare_max) ~= "number" then
    rare_max = ItemRare.Purple
  end
  local cost_item_list = {}
  local exp_item_cache = {}
  local current_exp = 0
  local break_flag = false
  for rare = rare_min, rare_max do
    local exp_item_list = self:GetExpItemListIncludingMotive(rare, count_max - #cost_item_list)
    for _, exp_item in ipairs(exp_item_list) do
      local count = math.min(math.ceil((total_exp - current_exp) / exp_item.exp), exp_item.count)
      if count > 0 then
        cost_item_list[#cost_item_list + 1] = {
          motive_unique_id = exp_item.motive_unique_id,
          item_id = exp_item.item_id,
          count = count
        }
        exp_item_cache[#exp_item_cache + 1] = exp_item
        current_exp = current_exp + count * exp_item.exp
        if total_exp <= current_exp or count_max <= #cost_item_list then
          break_flag = true
          break
        end
      end
    end
    if break_flag then
      break
    end
  end
  local spill_exp = math.max(current_exp - total_exp, 0)
  if spill_exp > 0 then
    for i = #exp_item_cache, 1, -1 do
      local exp_item = exp_item_cache[i]
      local spill_count = math.floor(spill_exp / exp_item.exp)
      if spill_count > 0 then
        for index, cost_item in ipairs(cost_item_list) do
          if cost_item.motive_unique_id == exp_item.motive_unique_id and cost_item.item_id == exp_item.item_id then
            if spill_count < cost_item.count then
              spill_exp = spill_exp - spill_count * exp_item.exp
              cost_item.count = cost_item.count - spill_count
              break
            end
            spill_exp = spill_exp - cost_item.count * exp_item.exp
            table.remove(cost_item_list, index)
            break
          end
        end
      end
    end
  end
  return cost_item_list, spill_exp
end

function s_CSM_PDD_MotiveData:GetDestLevelByExpItem(motive_unique_id, cost_item_list)
  local motive_data = self:_RawGetMotiveData(motive_unique_id, false)
  if nil ~= motive_data then
    local total_exp, currency_count, dest_level, dest_exp = self:GetDestLevelByExpItemByTableID(motive_data.Rare, motive_data.Exp, motive_data.Level, self:GetCurrentMaxLevelByTableID(motive_data.ID, motive_data.Break), cost_item_list)
    return total_exp, currency_count, dest_level, dest_exp
  else
    return nil, nil, nil, nil
  end
end

function s_CSM_PDD_MotiveData:GetDestLevelByExpItemByTableID(rare, exp, level, level_max, cost_item_list)
  local exp_item_list = self:GetExpItemList()
  if nil == exp_item_list then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetDestLevelByExpItemByTableID: Exp item list not found !")
    return nil, nil, nil, nil
  end
  local total_exp = 0
  for _, cost_item in ipairs(cost_item_list) do
    if nil ~= cost_item.motive_unique_id then
      total_exp = total_exp + self:GetRecycleExp(cost_item.motive_unique_id) * cost_item.count
    else
      for _, exp_item in ipairs(exp_item_list) do
        if exp_item.item_id == cost_item.item_id then
          total_exp = total_exp + exp_item.exp * cost_item.count
          break
        end
      end
    end
  end
  local cost_money = 0
  local current_exp = total_exp + exp
  for current_level = level, level_max - 1 do
    local level_cost_info = self:_GetLevelUpCostInfo(rare, current_level)
    if nil ~= level_cost_info then
      if current_exp >= level_cost_info.MaxExp then
        current_exp = current_exp - level_cost_info.MaxExp
        cost_money = cost_money + level_cost_info.Money
      else
        return total_exp, cost_money, current_level, current_exp
      end
    else
      _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetDestLevelByExpItemByTableID: P_MotiveLevelCostTable row not found by rare = %s and level = %s !", tostring(rare), tostring(current_level))
      return total_exp, cost_money, current_level, current_exp
    end
  end
  return total_exp, cost_money, level_max, 0
end

function s_CSM_PDD_MotiveData:GetBreakTemplateID(motive_unique_id)
  local motive_data = self:_RawGetMotiveData(motive_unique_id, false)
  return nil ~= motive_data and motive_data.BreakTemplateID
end

function s_CSM_PDD_MotiveData:GetBreakTemplateIDByTableID(motive_id)
  local motive_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_MotiveTable, motive_id)
  if nil == motive_cfg then
    _SP.Logger.LogCfgError("P_MotiveTable", motive_id, nil, "s_CSM_PDD_MotiveData:GetBreakTemplateIDByTableID: P_MotiveTable row not found by id = %q", motive_id)
  end
  return nil ~= motive_cfg and motive_cfg.BreakTemplateID or 0
end

function s_CSM_PDD_MotiveData:GetAfterBreakMaxLevel(motive_unique_id)
  local motive_data = self:_RawGetMotiveData(motive_unique_id, false)
  return nil ~= motive_data and self:GetAfterBreakMaxLevelFromTable(motive_data.ID, motive_data.Break) or 0
end

function s_CSM_PDD_MotiveData:GetAfterBreakMaxLevelFromTable(motive_id, break_level)
  return self:_GetMaxLevelByBreakLevel(break_level + 1)
end

function s_CSM_PDD_MotiveData:GetBreakLevel(motive_unique_id)
  local motive_data = self:_RawGetMotiveData(motive_unique_id, true)
  return nil ~= motive_data and motive_data.Break or self:GetMinBreakLevel()
end

function s_CSM_PDD_MotiveData:GetMinBreakLevel()
  return self.MotiveConst.BreakLevelMin
end

function s_CSM_PDD_MotiveData:GetMaxBreakLevel(motive_unique_id)
  local motive_data = self:_RawGetMotiveData(motive_unique_id, true)
  return nil ~= motive_data and self:GetMaxBreakLevelByTableID(motive_data.ID) or self:GetMinBreakLevel()
end

function s_CSM_PDD_MotiveData:GetMaxBreakLevelByTableID(motive_id)
  local motive_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_MotiveTable, motive_id)
  if nil == motive_cfg then
    _SP.Logger.LogCfgError("P_MotiveTable", motive_id, nil, "s_CSM_PDD_MotiveData:GetMaxBreakLevelByTableID: P_MotiveTable row not found by id = %q", motive_id)
    return self:GetMinBreakLevel()
  end
  local break_template_map = self._break_up_template_cache[motive_cfg.BreakTemplateID]
  return nil ~= break_template_map and break_template_map.MaxBreakLevel or self:GetMinBreakLevel()
end

function s_CSM_PDD_MotiveData:GetBreakLevelShowMax()
  return self.MotiveConst.BreakLevelShowMax
end

function s_CSM_PDD_MotiveData:GetBreakNeedWorldLevel(motive_unique_id)
  local motive_data = self:_RawGetMotiveData(motive_unique_id, false)
  return nil ~= motive_data and self:GetBreakNeedWorldLevelByTableID(motive_data.ID, motive_data.Break) or math.huge
end

function s_CSM_PDD_MotiveData:GetBreakNeedWorldLevelByTableID(motive_id, break_level)
  return self:_GetBreakNeedWorldLevel(break_level)
end

function s_CSM_PDD_MotiveData:GetBreakUpCost(motive_unique_id)
  local motive_data = self:_RawGetMotiveData(motive_unique_id, false)
  if nil == motive_data then
    return nil, nil
  end
  local cost_items, cost_currency = self:GetBreakUpCostByTableID(motive_data.ID, motive_data.Break)
  return cost_items, cost_currency
end

function s_CSM_PDD_MotiveData:GetBreakUpCostByTableID(motive_id, break_level)
  local break_template_info = self:_GetBreakUpTemplateInfo(self:GetBreakTemplateIDByTableID(motive_id), break_level)
  if nil == break_template_info then
    return nil, nil
  end
  local BagData = self:GetSubModuleOtherSystem("BagData")
  local cost_item_list = {}
  if type(break_template_info.CostItemList) == "table" then
    for _, cost_item in pairs(break_template_info.CostItemList) do
      cost_item_list[#cost_item_list + 1] = {
        item_id = cost_item.item_id,
        cost_count = cost_item.count,
        current_count = BagData:GetItemNumByID(cost_item.item_id)
      }
    end
  end
  local cost_currency = {
    item_id = self.MotiveConst.BreakUpCurrencyID,
    current_count = _SP.NetWork:GetMoneyAmount(self.MotiveConst.BreakUpCurrencyID),
    cost_count = break_template_info.CostCurrency or 0
  }
  return cost_item_list, cost_currency
end

function s_CSM_PDD_MotiveData:IsNeedBreak(motive_unique_id, print_warn)
  if self._temp_motive_data_map[motive_unique_id] ~= nil then
    return false
  end
  local motive_data = self:_RawGetMotiveData(motive_unique_id, false)
  if nil == motive_data then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:IsNeedBreak: Motive data not found by unique id = %q !", motive_unique_id)
    return false
  end
  if motive_data.Break >= self:GetMaxBreakLevelByTableID(motive_data.ID) then
    if print_warn then
      _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:IsNeedBreak: Motive %s already max break !", tostring(motive_unique_id))
    end
    return false
  end
  local max_level = self:_GetMaxLevelByBreakLevel(motive_data.Break)
  if max_level > motive_data.Level then
    if print_warn then
      _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:IsNeedBreak: Motive %s level %s not reach max level %s !", tostring(motive_unique_id), tostring(motive_data.Level), tostring(max_level))
    end
    return false
  end
  return true
end

function s_CSM_PDD_MotiveData:IsReachBreakWorldLevel(motive_unique_id)
  return _SP.NetWork:GetWorldLevelMax() >= self:GetBreakNeedWorldLevel(motive_unique_id)
end

function s_CSM_PDD_MotiveData:IsBreakCostEnough(motive_unique_id)
  local cost_items, cost_currency = self:GetBreakUpCost(motive_unique_id)
  if nil == cost_items then
    return false
  end
  if nil == cost_currency then
    return false
  end
  for _, cost_item in pairs(cost_items) do
    if cost_item.current_count < cost_item.cost_count then
      return false
    end
  end
  if cost_currency.current_count < cost_currency.cost_count then
    return false
  end
  return true
end

function s_CSM_PDD_MotiveData:IsCanBreak(motive_unique_id, print_warn)
  if not self:IsNeedBreak(motive_unique_id, print_warn) then
    return false
  end
  if not self:IsReachBreakWorldLevel(motive_unique_id) then
    if print_warn then
      _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:IsCanBreak: Current world level %s not reach target world level %s !", tostring(_SP.NetWork:GetWorldLevelMax()), tostring(self:GetBreakNeedWorldLevel(motive_unique_id)))
    end
    return false
  end
  if not self:IsBreakCostEnough(motive_unique_id) then
    if print_warn then
      _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:IsCanBreak: Break cost not enough !")
    end
    return false
  end
  return true
end

function s_CSM_PDD_MotiveData:IsCanLevelUp(motive_unique_id, print_warn)
  local motive_data = self:_RawGetMotiveData(motive_unique_id, true)
  if nil == motive_data then
    return false
  end
  local can_level_up = motive_data.Level < self:GetCurrentMaxLevelByTableID(motive_data.ID, motive_data.Break)
  if not can_level_up and print_warn then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:IsCanLevelUp: Motive %s already reaches current max level", tostring(motive_unique_id))
  end
  return can_level_up
end

function s_CSM_PDD_MotiveData:IsCanExtraBreak(motive_unique_id, print_warn)
  if self:GetCultivationStage(motive_unique_id) ~= "ExtraBreak" then
    return false
  end
  return self:IsCanBreak(motive_unique_id, print_warn)
end

function s_CSM_PDD_MotiveData:GetCultivationStage(motive_unique_id)
  local motive_data = self:_RawGetMotiveData(motive_unique_id, true)
  if nil == motive_data then
    return "Invalid"
  end
  local max_level = self:GetCurrentMaxLevelByTableID(motive_data.ID, motive_data.Break)
  if max_level > motive_data.Level then
    return "LevelUp"
  end
  local max_break = self:GetMaxBreakLevelByTableID(motive_data.ID)
  if max_break <= motive_data.Break then
    return "Complete"
  end
  local next_break = motive_data.Break + 1
  local motive_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_MotiveTable, motive_data.ID)
  if nil ~= motive_cfg and (motive_cfg.BreakSkinID or 0) > 0 and self.MotiveConst.SkinRewardBreakLevel > 0 and next_break == self.MotiveConst.SkinRewardBreakLevel and max_break >= next_break then
    return "ExtraBreak"
  end
  return "Break"
end

function s_CSM_PDD_MotiveData:GetRefine(motive_unique_id)
  local motive_data = self:_RawGetMotiveData(motive_unique_id, true)
  return nil ~= motive_data and motive_data.Refine or self.MotiveConst.RefineMin
end

function s_CSM_PDD_MotiveData:GetMinRefine()
  return self.MotiveConst.RefineMin
end

function s_CSM_PDD_MotiveData:GetMaxRefine(motive_unique_id)
  local motive_data = self:_RawGetMotiveData(motive_unique_id, true)
  if nil == motive_data then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetMaxRefine: Motive data not found by unique id = %q !", motive_unique_id)
    return self.MotiveConst.RefineMin
  end
  return self:GetMaxRefineByTableID(motive_data.ID)
end

function s_CSM_PDD_MotiveData:GetMaxRefineByTableID(motive_id)
  if type(motive_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetMaxRefineByTableID: Invalid motive_id = %s", tostring(motive_id))
    return self.MotiveConst.RefineMin
  end
  local motive_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_MotiveTable, motive_id)
  if nil == motive_cfg then
    _SP.Logger.LogCfgError("P_MotiveTable", motive_id, nil, "s_CSM_PDD_MotiveData:GetMaxRefineByTableID: P_MotiveTable row not found by id = %q !", motive_id)
    return self.MotiveConst.RefineMin
  end
  return self:_GetRefineMaxByTemplateID(motive_cfg.RefineTemplateID)
end

function s_CSM_PDD_MotiveData:IsCanBeRefineCost(cost_motive_unique_id, target_motive_unique_id, check_lock_state, print_log)
  if cost_motive_unique_id == target_motive_unique_id then
    if print_log then
      _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_MotiveData:IsCanBeRefineCost: Cost motive (unique id = %q) can't be itself !", cost_motive_unique_id)
    end
    return false
  end
  local cost_motive_data = self:_RawGetMotiveData(cost_motive_unique_id, false)
  if nil == cost_motive_data then
    if print_log then
      _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_MotiveData:IsCanBeRefineCost: Cost motive (unique id = %q) not found !", cost_motive_unique_id)
    end
    return false
  end
  local target_motive_data = self:_RawGetMotiveData(target_motive_unique_id, false)
  if nil == target_motive_data then
    if print_log then
      _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_MotiveData:IsCanBeRefineCost: Target motive (unique id = %q) not found !", target_motive_data)
    end
    return false
  end
  if cost_motive_data.ID ~= target_motive_data.ID then
    if print_log then
      _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_MotiveData:IsCanBeRefineCost: Cost motive (motive id = %q) and target motive (motive id = %q) not match !", cost_motive_data.ID, target_motive_data.ID)
    end
    return false
  end
  if cost_motive_data.OwnerInstID > 0 then
    if print_log then
      _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_MotiveData:IsCanBeRefineCost: Cost motive (unique id = %q) is owned by character %q !", cost_motive_unique_id, cost_motive_data.OwnerInstID)
    end
    return false
  end
  if check_lock_state and 0 ~= cost_motive_data.LockState then
    if print_log then
      _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_MotiveData:IsCanBeRefineCost: Cost motive (unique id = %q) is locked !", cost_motive_unique_id)
    end
    return false
  end
  if cost_motive_data:IsSouvenir() then
    if print_log then
      _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_MotiveData:IsCanBeRefineCost: Cost motive (unique id = %q) is souvenir !", cost_motive_unique_id)
    end
    return false
  end
  return true
end

function s_CSM_PDD_MotiveData:GetRefineUpCostCandidates(motive_unique_id)
  local cost_candidates = {}
  if type(motive_unique_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetRefineUpCostCandidates: Invalid motive_unique_id = %s", tostring(motive_unique_id))
    return cost_candidates
  end
  local motive_data = self:_RawGetMotiveData(motive_unique_id, false)
  if nil == motive_data then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetRefineUpCostCandidates: Motive data not found by unique id = %q !", motive_unique_id)
    return cost_candidates
  end
  for _, cost_motive_data in pairs(self._motive_data_map) do
    if self:IsCanBeRefineCost(cost_motive_data.UniqueID, motive_unique_id) then
      cost_candidates[#cost_candidates + 1] = cost_motive_data:Const()
    end
  end
  return cost_candidates
end

function s_CSM_PDD_MotiveData:GetRefineUpCostPlan(motive_unique_id)
  local cost_plan = {}
  if type(motive_unique_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetRefineUpCostPlan: Invalid motive_unique_id = %s", tostring(motive_unique_id))
    return cost_plan
  end
  local motive_data = self:_RawGetMotiveData(motive_unique_id, false)
  if nil == motive_data then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetRefineUpCostPlan: Motive data not found by unique id = %q !", motive_unique_id)
    return cost_plan
  end
  local refine_diff = self:GetMaxRefineByTableID(motive_data.ID) - motive_data.Refine
  if refine_diff < 1 then
    return cost_plan
  end
  local min_level = self:GetMinLevel()
  local min_refine = self:GetMinRefine()
  local cost_candidates = self:GetRefineUpCostCandidates(motive_unique_id)
  for _, cost_candidate in ipairs(cost_candidates) do
    if cost_candidate.Level == min_level and cost_candidate.Refine == min_refine and 0 == cost_candidate.LockState then
      cost_plan[#cost_plan + 1] = cost_candidate
      refine_diff = refine_diff - min_refine
      if refine_diff < 1 then
        break
      end
    end
  end
  return cost_plan
end

function s_CSM_PDD_MotiveData:GetReachableMaxRefine(motive_unique_id)
  if type(motive_unique_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetReachableMaxRefine: Invalid motive_unique_id = %s", tostring(motive_unique_id))
    return self:GetMinRefine()
  end
  local motive_data = self:_RawGetMotiveData(motive_unique_id, false)
  if nil == motive_data then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetReachableMaxRefine: Motive data not found by unique id = %q !", motive_unique_id)
    return self:GetMinRefine()
  end
  local max_refine = self:GetMaxRefineByTableID(motive_data.ID)
  local refine_diff = max_refine - motive_data.Refine
  if refine_diff < 1 then
    return motive_data.Refine
  end
  for _, other_motive_data in pairs(self._motive_data_map) do
    if self:IsCanBeRefineCost(other_motive_data.UniqueID, motive_unique_id) then
      refine_diff = refine_diff - other_motive_data.Refine
      if refine_diff < 1 then
        return max_refine
      end
    end
  end
  return motive_data.Refine
end

function s_CSM_PDD_MotiveData:GetMotiveSkinID(motive_unique_id)
  local motive_data = self:_RawGetMotiveData(motive_unique_id, true)
  return nil ~= motive_data and motive_data.SkinID or 0
end

function s_CSM_PDD_MotiveData:IsMotiveSkinUsable(motive_unique_id, skin_id)
  local motive_data = self:_RawGetMotiveData(motive_unique_id, true)
  return nil ~= motive_data and type(skin_id) == "number" and self:_IsSkinUsable(motive_data, skin_id)
end

function s_CSM_PDD_MotiveData:IsSkinHasBackgroundDesc(skin_id)
  return self:_IsSkinFieldConfigured(skin_id, "BackgroundDesc")
end

function s_CSM_PDD_MotiveData:GetSkinBackgroundDesc(skin_id)
  if type(skin_id) ~= "number" or skin_id <= 0 then
    return -1
  end
  local skin_cfg = self:_GetMotiveSkinConfigByTableID(skin_id)
  return nil ~= skin_cfg and "number" == type(skin_cfg.BackgroundDesc) and skin_cfg.BackgroundDesc > 0 and skin_cfg.BackgroundDesc or -1
end

function s_CSM_PDD_MotiveData:IsSkinHasIcon(skin_id)
  return self:_IsSkinFieldConfigured(skin_id, "Icon")
end

function s_CSM_PDD_MotiveData:GetSkinIcon(skin_id)
  if type(skin_id) ~= "number" or skin_id <= 0 then
    return ""
  end
  local skin_cfg = self:_GetMotiveSkinConfigByTableID(skin_id)
  local asset_name = nil ~= skin_cfg and skin_cfg.Icon or nil
  if type(asset_name) ~= "string" or "" == asset_name then
    return ""
  end
  return self:_GetMotiveAssetPathBaseByTableID("IconPathBase") .. asset_name .. "." .. asset_name
end

function s_CSM_PDD_MotiveData:IsSkinHasSurface(skin_id)
  return self:_IsSkinFieldConfigured(skin_id, "Surface")
end

function s_CSM_PDD_MotiveData:GetSkinSurface(skin_id)
  if type(skin_id) ~= "number" or skin_id <= 0 then
    return ""
  end
  local skin_cfg = self:_GetMotiveSkinConfigByTableID(skin_id)
  local asset_name = nil ~= skin_cfg and skin_cfg.Surface or nil
  if type(asset_name) ~= "string" or "" == asset_name then
    return ""
  end
  return self:_GetMotiveAssetPathBaseByTableID("SurfacePathBase") .. asset_name .. "." .. asset_name
end

function s_CSM_PDD_MotiveData:IsSkinHasArtwork(skin_id)
  return self:_IsSkinFieldConfigured(skin_id, "Artwork")
end

function s_CSM_PDD_MotiveData:GetSkinArtwork(skin_id)
  if type(skin_id) ~= "number" or skin_id <= 0 then
    return ""
  end
  local skin_cfg = self:_GetMotiveSkinConfigByTableID(skin_id)
  local asset_name = nil ~= skin_cfg and skin_cfg.Artwork or nil
  if type(asset_name) ~= "string" or "" == asset_name then
    return ""
  end
  return self:_GetMotiveAssetPathBaseByTableID("ArtworkPathBase") .. asset_name .. "." .. asset_name
end

function s_CSM_PDD_MotiveData:GetCharacterMotiveFilterMap(inst_id)
  if type(inst_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetCharacterMotiveFilterMap: Invalid inst_id = %s", tostring(inst_id))
    return nil
  end
  local filter_map = self._filter_data_map[_SP.DataManager.DataEnumTypeConfig.MotiveEntryType.Character][inst_id]
  return nil ~= filter_map and _SP.SPUtil.MakeConst(filter_map) or nil
end

function s_CSM_PDD_MotiveData:SetCharacterMotiveFilterMap(inst_id, identity_type_map)
  if type(inst_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:SetCharacterMotiveFilterMap: Invalid inst_id = %s", tostring(inst_id))
    return
  end
  if type(identity_type_map) ~= "table" then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:SetCharacterMotiveFilterMap: Invalid identity_type_map = %s", tostring(identity_type_map))
    return
  end
  local has_filter = false
  local first_can_show
  for _, identity_type in pairs(_SP.DataManager.DataEnumTypeConfig.IdentityType) do
    local can_show = not not identity_type_map[identity_type]
    if nil == first_can_show then
      first_can_show = can_show
    elseif first_can_show ~= can_show then
      has_filter = true
      break
    end
  end
  self._filter_data_map[_SP.DataManager.DataEnumTypeConfig.MotiveEntryType.Character][inst_id] = has_filter and identity_type_map or nil
end

function s_CSM_PDD_MotiveData:MakeCharacterMotiveDataFilter()
  local character_filter_map = self._filter_data_map[_SP.DataManager.DataEnumTypeConfig.MotiveEntryType.Character]
  return function(inst_id, motive_data)
    if nil == motive_data then
      return false
    end
    local filter_map = character_filter_map[inst_id]
    if nil ~= filter_map and not filter_map[motive_data.Identity] then
      return false
    end
    return true
  end
end

function s_CSM_PDD_MotiveData:GetBagMotiveFilterMap()
  local filter_map = self._filter_data_map[_SP.DataManager.DataEnumTypeConfig.MotiveEntryType.Bag]
  return filter_map.has_filter and _SP.SPUtil.MakeConst(filter_map) or nil
end

function s_CSM_PDD_MotiveData:SetBagMotiveFilterMap(identity_type_map)
  if type(identity_type_map) ~= "table" then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:SetBagFilterMap: Invalid identity_type_map = %s", tostring(identity_type_map))
    return
  end
  local filter_map = self._filter_data_map[_SP.DataManager.DataEnumTypeConfig.MotiveEntryType.Bag]
  local has_filter = false
  local first_can_show
  for _, identity_type in pairs(_SP.DataManager.DataEnumTypeConfig.IdentityType) do
    local can_show = not not identity_type_map[identity_type]
    if nil == first_can_show then
      first_can_show = can_show
    elseif first_can_show ~= can_show then
      has_filter = true
    end
    filter_map[identity_type] = can_show
  end
  filter_map.has_filter = has_filter
end

function s_CSM_PDD_MotiveData:MakeBagMotiveDataFilter()
  local filter_map = self._filter_data_map[_SP.DataManager.DataEnumTypeConfig.MotiveEntryType.Bag]
  return function(motive_data)
    if nil == motive_data then
      return false
    end
    if filter_map.has_filter and not filter_map[motive_data.Identity] then
      return false
    end
    return true
  end
end

function s_CSM_PDD_MotiveData:GetMotiveSortInfo(entry_type)
  local sort_info = self._sort_data_map[entry_type]
  return sort_info.type, sort_info.order
end

function s_CSM_PDD_MotiveData:SetMotiveSortInfo(entry_type, sort_type, sort_order)
  local sort_info = self._sort_data_map[entry_type]
  sort_info.type = sort_type
  sort_info.order = sort_order
end

function s_CSM_PDD_MotiveData:MakeMotiveDataSorter(entry_type, inst_id)
  local character_identity
  if type(inst_id) == "number" then
    character_identity = self.CharacterDataSystem:GetCharacterIdentity(inst_id)
    self._sort_context.character_inst_id = inst_id
  else
    self._sort_context.character_inst_id = nil
  end
  if type(character_identity) == "number" then
    self._sort_context.character_identity = character_identity
  else
    self._sort_context.character_identity = nil
  end
  return self._sort_data_map[entry_type].data_sorter
end

function s_CSM_PDD_MotiveData:GetCharacterMotiveSortInfo()
  local type, order = self:GetMotiveSortInfo(_SP.DataManager.DataEnumTypeConfig.MotiveEntryType.Character)
  return type, order
end

function s_CSM_PDD_MotiveData:SetCharacterMotiveSortInfo(type, order)
  self:SetMotiveSortInfo(_SP.DataManager.DataEnumTypeConfig.MotiveEntryType.Character, type, order)
end

function s_CSM_PDD_MotiveData:MakeCharacterMotiveDataSorter(inst_id)
  return self:MakeMotiveDataSorter(_SP.DataManager.DataEnumTypeConfig.MotiveEntryType.Character, inst_id)
end

function s_CSM_PDD_MotiveData:GetBagMotiveSortInfo()
  local type, order = self:GetMotiveSortInfo(_SP.DataManager.DataEnumTypeConfig.MotiveEntryType.Bag)
  return type, order
end

function s_CSM_PDD_MotiveData:SetBagMotiveSortInfo(type, order)
  self:SetMotiveSortInfo(_SP.DataManager.DataEnumTypeConfig.MotiveEntryType.Bag, type, order)
end

function s_CSM_PDD_MotiveData:MakeBagMotiveDataSorter()
  return self:MakeMotiveDataSorter(_SP.DataManager.DataEnumTypeConfig.MotiveEntryType.Bag)
end

function s_CSM_PDD_MotiveData:IsCanDecompose(motive_unique_id, print_log)
  local motive_data = self:_RawGetMotiveData(motive_unique_id, false)
  if nil == motive_data then
    if print_log then
      _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_MotiveData:IsCanDecompose: Motive data not found by unique id = %q", motive_unique_id)
    end
    return false
  end
  if motive_data:IsSouvenir() then
    if print_log then
      _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_MotiveData:IsCanDecompose: Motive (unique id = %q) is souvenir !", motive_unique_id)
    end
    return false
  end
  if motive_data.OwnerInstID > 0 then
    if print_log then
      _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_MotiveData:IsCanDecompose: Motive (unique id = %q) is owned by character %q !", motive_unique_id, motive_data.OwnerInstID)
    end
    return false
  end
  if motive_data.Rare >= 5 then
    if print_log then
      _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_MotiveData:IsCanDecompose: Motive (unique id = %q) is %q star !", motive_unique_id, motive_data.Rare)
    end
    return false
  end
  if 1 == motive_data.LockState then
    if print_log then
      _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_MotiveData:IsCanDecompose: Motive (unique id = %q) is locked !", motive_unique_id)
    end
    return false
  end
  return true
end

function s_CSM_PDD_MotiveData:Request_RefreshCanWearRedDot()
  self:_UpdateMotiveOwner()
  self:_RefreshMotiveCanWearRedDot()
end

function s_CSM_PDD_MotiveData:AddTempMotiveData(motive_info)
  local item_id = self:GetItemIDByMotiveID(motive_info.motive_id)
  if nil == item_id then
    return nil
  end
  local motive_data = self:BuildPreviewData(item_id, motive_info.level, motive_info.refine)
  if nil == motive_data then
    return nil
  end
  self._temp_uid_counter = self._temp_uid_counter - 1
  motive_data.UniqueID = self._temp_uid_counter
  motive_data.OwnerInstID = motive_info.owner
  self._temp_motive_data_map[self._temp_uid_counter] = motive_data
  self.CharacterOutsideAttributeSystem:SetAttributeDataMap(motive_data.OwnerInstID, _SP.DataManager.DataEnumTypeConfig.OutsideAttributeSource.Motive, motive_data.AttributeMap)
  return self._temp_uid_counter
end

function s_CSM_PDD_MotiveData:UpdateTempMotiveData(motive_unique_id, motive_info)
  local motive_data = self._temp_motive_data_map[motive_unique_id]
  if nil == motive_data then
    return
  end
  local need_update_attribute = false
  if motive_data.Level ~= motive_info.level then
    need_update_attribute = true
    motive_data.Level = motive_info.level
    motive_data.Break = self:_GuessBreakLevel(motive_info.level)
  end
  if motive_data.Refine ~= motive_info.refine then
    need_update_attribute = true
    motive_data.Refine = motive_info.refine
    motive_data.EffectID = self:_CalcMotiveEffectID(motive_info.ID, motive_info.Refine)
  end
  if need_update_attribute then
    motive_data:SetAttributeMap(self:_CalcMotiveAttribute(motive_data.ID, motive_data.Level, motive_data.Break, motive_data.Refine))
    self.CharacterOutsideAttributeSystem:SetAttributeDataMap(motive_data.OwnerInstID, _SP.DataManager.DataEnumTypeConfig.OutsideAttributeSource.Motive, motive_data.AttributeMap)
  end
end

function s_CSM_PDD_MotiveData:RemoveTempMotiveData(motive_unique_id)
  local motive_data = self._temp_motive_data_map[motive_unique_id]
  if nil == motive_data then
    return
  end
  self._temp_motive_data_map[motive_unique_id] = nil
  self.CharacterOutsideAttributeSystem:SetAttributeDataMap(motive_data.OwnerInstID, _SP.DataManager.DataEnumTypeConfig.OutsideAttributeSource.Motive, nil)
end

function s_CSM_PDD_MotiveData:BroadcastMotiveDataChanged(inst_id)
  self._motive_data_changed_delegate:Broadcast(inst_id)
end

function s_CSM_PDD_MotiveData:RegisterMotiveDataChangedDelegate(lua_object, callback, ...)
  return self._motive_data_changed_delegate:Register(lua_object, callback, ...)
end

function s_CSM_PDD_MotiveData:UnRegisterMotiveDataChangedDelegate(bind_id)
  self._motive_data_changed_delegate:UnRegister(bind_id)
end

function s_CSM_PDD_MotiveData:RegisterAddDelegate(lua_object, callback, ...)
  return self._data_add_delegate:Register(lua_object, callback, ...)
end

function s_CSM_PDD_MotiveData:UnRegisterAddDelegate(bind_id)
  self._data_add_delegate:UnRegister(bind_id)
end

function s_CSM_PDD_MotiveData:RegisterRemoveDelegate(lua_object, callback, ...)
  return self._data_remove_delegate:Register(lua_object, callback, ...)
end

function s_CSM_PDD_MotiveData:UnRegisterRemoveDelegate(bind_id)
  self._data_remove_delegate:UnRegister(bind_id)
end

function s_CSM_PDD_MotiveData:RegisterMotiveItemDataAddDelegate(lua_object, callback, ...)
  return self._item_data_add_delegate:Register(lua_object, callback, ...)
end

function s_CSM_PDD_MotiveData:UnRegisterMotiveItemDataAddDelegate(bind_id)
  self._item_data_add_delegate:UnRegister(bind_id)
end

function s_CSM_PDD_MotiveData:RegisterMotiveItemDataRemoveDelegate(lua_object, callback, ...)
  return self._item_data_remove_delegate:Register(lua_object, callback, ...)
end

function s_CSM_PDD_MotiveData:UnRegisterMotiveItemDataRemoveDelegate(bind_id)
  self._item_data_remove_delegate:UnRegister(bind_id)
end

function s_CSM_PDD_MotiveData:RegisterLevelUpDelegate(lua_object, callback, ...)
  return self._level_up_delegate:Register(lua_object, callback, ...)
end

function s_CSM_PDD_MotiveData:UnRegisterLevelUpDelegate(bind_id)
  self._level_up_delegate:UnRegister(bind_id)
end

function s_CSM_PDD_MotiveData:RegisterBreakUpDelegate(lua_object, callback, ...)
  return self._break_up_delegate:Register(lua_object, callback, ...)
end

function s_CSM_PDD_MotiveData:UnRegisterBreakUpDelegate(bind_id)
  self._break_up_delegate:UnRegister(bind_id)
end

function s_CSM_PDD_MotiveData:RegisterRefineUpDelegate(lua_object, callback, ...)
  return self._refine_up_delegate:Register(lua_object, callback, ...)
end

function s_CSM_PDD_MotiveData:UnRegisterRefineUpDelegate(bind_id)
  self._refine_up_delegate:UnRegister(bind_id)
end

function s_CSM_PDD_MotiveData:RegisterLockDelegate(lua_object, callback, ...)
  return self._lock_delegate:Register(lua_object, callback, ...)
end

function s_CSM_PDD_MotiveData:UnRegisterLockDelegate(bind_id)
  self._lock_delegate:UnRegister(bind_id)
end

function s_CSM_PDD_MotiveData:RegisterDecomposeDelegate(lua_object, callback, ...)
  return self._decompose_delegate:Register(lua_object, callback, ...)
end

function s_CSM_PDD_MotiveData:UnRegisterDecomposeDelegate(bind_id)
  self._decompose_delegate:UnRegister(bind_id)
end

function s_CSM_PDD_MotiveData:RegisterMotiveSkinChangedDelegate(lua_object, callback, ...)
  return self._skin_changed_delegate:Register(lua_object, callback, ...)
end

function s_CSM_PDD_MotiveData:UnRegisterMotiveSkinChangedDelegate(bind_id)
  self._skin_changed_delegate:UnRegister(bind_id)
end

function s_CSM_PDD_MotiveData:RegisterMotiveSkinUnlockDelegate(lua_object, callback, ...)
  return self._skin_unlock_delegate:Register(lua_object, callback, ...)
end

function s_CSM_PDD_MotiveData:UnRegisterMotiveSkinUnlockDelegate(bind_id)
  self._skin_unlock_delegate:UnRegister(bind_id)
end

function s_CSM_PDD_MotiveData:GetMotiveName(motive_unique_id)
  if type(motive_unique_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetMotiveName: Invalid motive_unique_id = %s", tostring(motive_unique_id))
    return -1
  end
  local motive_data = self:_RawGetMotiveData(motive_unique_id, true)
  return nil ~= motive_data and motive_data:GetMotiveName() or -1
end

function s_CSM_PDD_MotiveData:GetMotiveNameByTableID(motive_id)
  if type(motive_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetMotiveNameByTableID: Invalid motive_id = %s", tostring(motive_id))
    return -1
  end
  local item_cfg = self:_GetMotiveItemUIConfigByTableID(motive_id)
  if nil == item_cfg then
    return -1
  end
  return item_cfg.Name or -1
end

function s_CSM_PDD_MotiveData:GetMotiveRare(motive_unique_id)
  if type(motive_unique_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetMotiveRare: Invalid motive_unique_id = %s", tostring(motive_unique_id))
    return -1
  end
  local motive_data = self:_RawGetMotiveData(motive_unique_id, true)
  return nil ~= motive_data and motive_data.Rare or -1
end

function s_CSM_PDD_MotiveData:GetMotiveRareFromTableID(motive_id)
  if type(motive_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetMotiveRareFromTableID: Invalid motive_id = %s", tostring(motive_id))
    return -1
  end
  local motive_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_MotiveTable, motive_id)
  if nil == motive_cfg then
    _SP.Logger.LogCfgError("P_MotiveTable", motive_id, nil, "s_CSM_PDD_MotiveData:GetMotiveRareFromTableID: P_MotiveTable row not found by id = %q", motive_id)
  end
  return nil ~= motive_cfg and motive_cfg.Rare or -1
end

function s_CSM_PDD_MotiveData:GetMotiveIdentity(motive_unique_id)
  if type(motive_unique_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetMotiveIdentity: Invalid motive_unique_id = %s", tostring(motive_unique_id))
    return -1
  end
  local motive_data = self:_RawGetMotiveData(motive_unique_id, true)
  return nil ~= motive_data and motive_data.Identity or -1
end

function s_CSM_PDD_MotiveData:GetMotiveIdentityFromTableID(motive_id)
  if type(motive_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetMotiveIdentityFromTableID: Invalid motive_id = %s", tostring(motive_id))
    return -1
  end
  local motive_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_MotiveTable, motive_id)
  if nil == motive_cfg then
    _SP.Logger.LogCfgError("P_MotiveTable", motive_id, nil, "s_CSM_PDD_MotiveData:GetMotiveIdentityFromTableID: P_MotiveTable row not found by id = %q", motive_id)
  end
  return nil ~= motive_cfg and motive_cfg.Identity or -1
end

function s_CSM_PDD_MotiveData:GetMotiveType(motive_unique_id)
  if type(motive_unique_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetMotiveType: Invalid motive_unique_id = %s", tostring(motive_unique_id))
    return -1
  end
  local motive_data = self:_RawGetMotiveData(motive_unique_id, true)
  return nil ~= motive_data and motive_data:GetMotiveType() or -1
end

function s_CSM_PDD_MotiveData:GetMotiveTypeFromTableID(motive_id)
  if type(motive_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetMotiveTypeFromTableID: Invalid motive_id = %s", tostring(motive_id))
    return -1
  end
  local motive_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_MotiveTable, motive_id)
  if nil == motive_cfg then
    _SP.Logger.LogCfgError("P_MotiveTable", motive_id, nil, "s_CSM_PDD_MotiveData:GetMotiveTypeFromTableID: P_MotiveTable row not found by id = %q", motive_id)
    return -1
  end
  local motive_type = motive_cfg.MotiveType
  if type(motive_type) ~= "number" then
    return _SP.DataManager.DataEnumTypeConfig.MotiveType.Normal
  end
  return motive_type
end

function s_CSM_PDD_MotiveData:GetMotiveDesc(motive_unique_id)
  if type(motive_unique_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetMotiveDesc: Invalid motive_unique_id = %s", tostring(motive_unique_id))
    return -1
  end
  local motive_data = self:_RawGetMotiveData(motive_unique_id, true)
  return nil ~= motive_data and motive_data:GetMotiveDesc() or -1
end

function s_CSM_PDD_MotiveData:GetMotiveDescByTableID(motive_id)
  if type(motive_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetMotiveDescByTableID: Invalid motive_id = %s", tostring(motive_id))
    return -1
  end
  local item_cfg = self:_GetMotiveItemUIConfigByTableID(motive_id)
  if nil == item_cfg then
    return -1
  end
  return nil ~= item_cfg and item_cfg.BackgroundDesc or -1
end

function s_CSM_PDD_MotiveData:GetMotiveTypeDesc(motive_unique_id)
  if type(motive_unique_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetMotiveTypeDesc: Invalid motive_unique_id = %s", tostring(motive_unique_id))
    return ""
  end
  local motive_data = self:_RawGetMotiveData(motive_unique_id, true)
  return nil ~= motive_data and self:GetMotiveTypeDescByTableID(motive_data.ID) or ""
end

function s_CSM_PDD_MotiveData:GetMotiveTypeDescByTableID(motive_id)
  if type(motive_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetMotiveTypeDescByTableID: Invalid motive_id = %s", tostring(motive_id))
    return ""
  end
  local item_id = self:GetItemIDByMotiveID(motive_id, true)
  if nil == item_id then
    _SP.Logger.LogCfgError("P_ItemTable", nil, nil, "s_CSM_PDD_MotiveData:GetMotiveTypeDescByTableID: Item id not found by motive id = %q", motive_id)
    return ""
  end
  local item_info = nil ~= self.ParentSubModule.ItemTableReader and self.ParentSubModule.ItemTableReader:GetReadonlyItemInfoById(item_id) or nil
  if nil == item_info then
    _SP.Logger.LogCfgError("C_ItemUITable", item_id, nil, "s_CSM_PDD_MotiveData:GetMotiveTypeDescByTableID: Item config not found by id = %q", item_id)
  end
  return nil ~= item_info and item_info.TypeDesc or ""
end

function s_CSM_PDD_MotiveData:GetMotiveIconPath(motive_unique_id)
  if type(motive_unique_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetMotiveIconPath: Invalid motive_unique_id = %s", tostring(motive_unique_id))
    return ""
  end
  local motive_data = self:_RawGetMotiveData(motive_unique_id, true)
  return nil ~= motive_data and motive_data:GetMotiveIconPath() or ""
end

function s_CSM_PDD_MotiveData:GetMotiveIconPathByTableID(motive_id)
  if type(motive_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetMotiveIconPathByTableID: Invalid motive_id = %s", tostring(motive_id))
    return ""
  end
  local item_cfg = self:_GetMotiveItemUIConfigByTableID(motive_id)
  if nil == item_cfg then
    return ""
  end
  return item_cfg.Icon
end

function s_CSM_PDD_MotiveData:GetMotiveSurfacePath(motive_unique_id)
  if type(motive_unique_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetMotiveSurfacePath: Invalid motive_unique_id = %s", tostring(motive_unique_id))
    return ""
  end
  local motive_data = self:_RawGetMotiveData(motive_unique_id, true)
  return nil ~= motive_data and motive_data:GetMotiveSurfacePath() or ""
end

function s_CSM_PDD_MotiveData:GetMotiveSurfacePathByTableID(motive_id)
  if type(motive_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetMotiveSurfacePathByTableID: Invalid motive_id = %s", tostring(motive_id))
    return ""
  end
  local motive_cfg = self:_GetMotiveUIConfigByTableID(motive_id)
  if nil == motive_cfg then
    return ""
  end
  local asset_name = motive_cfg.Surface
  if type(asset_name) ~= "string" or "" == asset_name then
    return ""
  end
  return self:_GetMotiveAssetPathBaseByTableID("SurfacePathBase") .. asset_name .. "." .. asset_name
end

function s_CSM_PDD_MotiveData:GetMotiveArtworkPath(motive_unique_id)
  if type(motive_unique_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetMotiveArtworkPath: Invalid motive_unique_id = %s", tostring(motive_unique_id))
    return ""
  end
  local motive_data = self:_RawGetMotiveData(motive_unique_id, true)
  return nil ~= motive_data and motive_data:GetMotiveArtworkPath() or ""
end

function s_CSM_PDD_MotiveData:GetMotiveArtworkPathByTableID(motive_id)
  if type(motive_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetMotiveArtworkPathByTableID: Invalid motive_id = %s", tostring(motive_id))
    return ""
  end
  local motive_cfg = self:_GetMotiveUIConfigByTableID(motive_id)
  if nil == motive_cfg then
    return ""
  end
  local asset_name = motive_cfg.Artwork
  if type(asset_name) ~= "string" or "" == asset_name then
    return ""
  end
  return self:_GetMotiveAssetPathBaseByTableID("ArtworkPathBase") .. asset_name .. "." .. asset_name
end

function s_CSM_PDD_MotiveData:GetMotivePortraitPath(motive_unique_id)
  if type(motive_unique_id) ~= "number" then
    return ""
  end
  local motive_data = self:_RawGetMotiveData(motive_unique_id, true)
  return nil ~= motive_data and motive_data:GetMotivePortraitPath() or ""
end

function s_CSM_PDD_MotiveData:GetMotivePortraitPathByTableID(motive_id)
  if type(motive_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetMotivePortraitPathByTableID: Invalid motive_id = %s", tostring(motive_id))
    return ""
  end
  local motive_cfg = self:_GetMotiveUIConfigByTableID(motive_id)
  if nil == motive_cfg then
    return ""
  end
  local asset_name = motive_cfg.Portrait
  if type(asset_name) ~= "string" or "" == asset_name then
    return ""
  end
  return self:_GetMotiveAssetPathBaseByTableID("PortraitPathBase") .. asset_name .. "." .. asset_name
end

function s_CSM_PDD_MotiveData:GetMotiveAcquireMoviePath(motive_unique_id)
  if type(motive_unique_id) ~= "number" then
    return ""
  end
  local motive_data = self:_RawGetMotiveData(motive_unique_id, true)
  return nil ~= motive_data and motive_data:GetMotiveAcquireMoviePath() or ""
end

function s_CSM_PDD_MotiveData:GetMotiveAcquireMoviePathByTableID(motive_id)
  if type(motive_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetMotiveAcquireMoviePathByTableID: Invalid motive_id = %s", tostring(motive_id))
    return ""
  end
  local motive_cfg = self:_GetMotiveUIConfigByTableID(motive_id)
  if nil == motive_cfg then
    return ""
  end
  local asset_name = motive_cfg.AcquireMovie
  if type(asset_name) ~= "string" or "" == asset_name then
    return ""
  end
  return _SP.PathUtil.GetMoviePath(self:_GetMotiveAssetPathBaseByTableID("AcquireMoviePathBase") .. asset_name)
end

function s_CSM_PDD_MotiveData:GetMotiveEffectName(motive_unique_id)
  if type(motive_unique_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetMotiveEffectName: Invalid motive_unique_id = %s", tostring(motive_unique_id))
    return -1
  end
  local motive_data = self:_RawGetMotiveData(motive_unique_id, true)
  return nil ~= motive_data and self:GetMotiveEffectNameByTableID(motive_data.EffectID) or -1
end

function s_CSM_PDD_MotiveData:GetMotiveEffectNameByTableID(motive_effect_id)
  if type(motive_effect_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetMotiveEffectNameByTableID: Invalid motive_effect_id = %s", tostring(motive_effect_id))
    return -1
  end
  local motive_effect_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_MotiveEffectTable, motive_effect_id)
  return nil ~= motive_effect_cfg and motive_effect_cfg.Name or -1
end

function s_CSM_PDD_MotiveData:GetMotiveEffectDesc(motive_unique_id)
  if type(motive_unique_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetMotiveEffectDesc: Invalid motive_unique_id = %s", tostring(motive_unique_id))
    return -1, {}
  end
  local motive_data = self:_RawGetMotiveData(motive_unique_id, true)
  local trans_index, params = -1
  if nil ~= motive_data then
    trans_index, params = self:GetMotiveEffectDescByTableID(motive_data.EffectID)
  end
  return trans_index, params or {}
end

function s_CSM_PDD_MotiveData:GetMotiveEffectDescByTableID(motive_effect_id)
  if type(motive_effect_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetMotiveEffectDescByTableID: Invalid motive_effect_id = %s", tostring(motive_effect_id))
    return -1, {}
  end
  local motive_effect_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_MotiveEffectTable, motive_effect_id)
  if nil ~= motive_effect_cfg then
    return motive_effect_cfg.Desc, motive_effect_cfg.DescParams
  else
    return -1, {}
  end
end

function s_CSM_PDD_MotiveData:GetMotiveEffectDescByTableIDAndRefine(motive_id, refine)
  if type(motive_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetMotiveEffectDescByTableIDAndRefine: Invalid motive_id = %s", tostring(motive_id))
    return -1, {}
  end
  if type(refine) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:GetMotiveEffectDescByTableIDAndRefine: Invalid refine = %s", tostring(refine))
    return -1, {}
  end
  local motive_effect_id = self:_CalcMotiveEffectID(motive_id, refine)
  if nil == motive_effect_id then
    return -1, {}
  end
  local trans_index, params = self:GetMotiveEffectDescByTableID(motive_effect_id)
  return trans_index, params
end

function s_CSM_PDD_MotiveData:IsCanShowDecompose(motive_unique_id)
  if type(motive_unique_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_MotiveData:IsCanShowDecompose: Invalid motive_unique_id = %s", tostring(motive_unique_id))
    return false
  end
  local motive_data = self:_RawGetMotiveData(motive_unique_id, false, true)
  if nil == motive_data then
    return false
  end
  if motive_data.OwnerInstID > 0 then
    return false
  end
  if motive_data.Rare >= 5 then
    return false
  end
  return true
end

function s_CSM_PDD_MotiveData:GetConstCostCountMax()
  return self.MotiveConst.CostCountMax or 20
end

return s_CSM_PDD_MotiveData
