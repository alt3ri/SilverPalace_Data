local s_CSM_PDD_EquipmentData = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_PDD_EquipmentData:OnConstruct()
  s_CSM_PDD_EquipmentData.Instance = self
  self.EquipmentDataClass = require("Module/CommonSubModule/SubModule_PlayerDetailData/ModuleSystem/Utils/EquipmentData")
  self.CharacterEquipmentDataClass = require("Module/CommonSubModule/SubModule_PlayerDetailData/ModuleSystem/Utils/CharacterEquipmentData")
  self._outside_attribute_system = self:GetSubModuleOtherSystem("CharacterOutsideAttribute")
  self._equipment_data_map = {}
  self._equipment_item_data_map = {}
  self._main_equipment_tid_map = {}
  self._sub_equipment_slot_map = {}
  self._sub_equipment_suit_slot_map = {}
  self._temp_equipment_data_map = {}
  self._temp_uid_counter = 0
  self._character_equipment_map = {}
  self._const_number_cache = {}
  self._data_full_event_id = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_EQUIPMENT_DATA.cmd, self, self._Response_Data)
  self._data_add_event_id = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_EQUIPMENT_ADD_NTF.cmd, self, self._Notify_Add)
  self._data_remove_event_id = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_EQUIPMENT_REMOVE_NTF.cmd, self, self._Notify_Remove)
  self._wear_event_id = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_EQUIPMENT_WEAR.cmd, self, self._Response_Wear)
  self._unwear_event_id = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_EQUIPMENT_UNWEAR.cmd, self, self._Response_UnWear)
  self._lock_event_id = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_EQUIPMENT_LOCK.cmd, self, self._Response_Lock)
  self._refine_event_id = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_EQUIPMENT_REFINE_RSP.cmd, self, self._Response_Refine)
  self._enchant_event_id = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_EQUIPMENT_ENCHANT_RSP.cmd, self, self._Response_Enchant)
  self._enchant_confirm_event_id = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_EQUIPMENT_ENCHANT_CONFIRM_RSP.cmd, self, self._Response_EnchantConfirm)
  self._data_add_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._data_remove_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._item_data_add_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._item_data_remove_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._wear_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._unwear_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._lock_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._refine_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._enchant_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._enchant_confirm_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._equipment_data_changed_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self:_BuildEnchantDisplayCache()
end

function s_CSM_PDD_EquipmentData:OnInitializeNetworkData(waiting_list)
  if not _SP.NetWork:IsNetMode() then
    return
  end
  _SP.SPUtil.ResetTable(self._equipment_item_data_map)
  self:Request_Data()
  self._data_waiting_handle = waiting_list:RegisterWaitingList("s_CSM_PDD_EquipmentData")
end

function s_CSM_PDD_EquipmentData:OnInitialize()
  self:_RefreshEquipCanWearRedDot()
end

function s_CSM_PDD_EquipmentData:OnUnInitialize()
  _SP.NetWork:UnRegisterNetHandler(self._enchant_confirm_event_id)
  _SP.NetWork:UnRegisterNetHandler(self._enchant_event_id)
  _SP.NetWork:UnRegisterNetHandler(self._refine_event_id)
  _SP.NetWork:UnRegisterNetHandler(self._lock_event_id)
  _SP.NetWork:UnRegisterNetHandler(self._unwear_event_id)
  _SP.NetWork:UnRegisterNetHandler(self._wear_event_id)
  _SP.NetWork:UnRegisterNetHandler(self._data_remove_event_id)
  _SP.NetWork:UnRegisterNetHandler(self._data_add_event_id)
  _SP.NetWork:UnRegisterNetHandler(self._data_full_event_id)
  _SP.SPUtil.ResetTable(self._character_equipment_map)
  _SP.SPUtil.ResetTable(self._equipment_data_map)
  _SP.SPUtil.ResetTable(self._equipment_item_data_map)
  _SP.SPUtil.ResetTable(self._temp_equipment_data_map)
  self._temp_uid_counter = 0
  if self._data_waiting_handle ~= nil then
    self._data_waiting_handle:OnWaitingOver()
    self._data_waiting_handle = nil
  end
end

function s_CSM_PDD_EquipmentData:Request_Data(page, local_resp)
  _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_EquipmentData:Request_Data: page: %s", tostring(page or 1))
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_EQUIPMENT_DATA, {
    page = page or 1
  }, false, nil ~= local_resp, local_resp)
  return true
end

function s_CSM_PDD_EquipmentData:_OnEstablish()
  self:_ClearFormalEquipmentDataForReconnect()
  self:Request_Data()
end

function s_CSM_PDD_EquipmentData:_ClearFormalEquipmentDataForReconnect()
  local owner_uid_set = {}
  for _, equipment_data in pairs(self._equipment_data_map) do
    if 0 ~= equipment_data.OwnerUID then
      owner_uid_set[equipment_data.OwnerUID] = true
    end
  end
  for owner_uid in pairs(owner_uid_set) do
    local character_equipment_data = self._character_equipment_map[owner_uid]
    if nil ~= character_equipment_data then
      character_equipment_data:Reset(owner_uid)
    end
    self:_RefreshCharacterEquipmentAttribute(owner_uid)
  end
  _SP.SPUtil.ResetTable(self._equipment_data_map)
  _SP.SPUtil.ResetTable(self._equipment_item_data_map)
  _SP.SPUtil.ResetTable(self._main_equipment_tid_map)
  _SP.SPUtil.ResetTable(self._sub_equipment_slot_map)
  _SP.SPUtil.ResetTable(self._sub_equipment_suit_slot_map)
end

function s_CSM_PDD_EquipmentData:_Response_Data(msg)
  _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_EquipmentData:_Response_Data: result: %s, page_cur: %s, page_max: %s, equipment_count: %s", tostring(msg.result), tostring(msg.page_cur), tostring(msg.page_max), tostring(#msg.data))
  if 0 == msg.result then
    for _, protocol_data in ipairs(msg.data) do
      local equipment_data = self.EquipmentDataClass.NewFromProtocol(protocol_data)
      if nil ~= equipment_data then
        self:_AddEquipmentData(protocol_data.tid, protocol_data.uid, equipment_data)
      end
    end
  else
  end
  if msg.page_cur < msg.page_max then
    self:Request_Data(msg.page_cur + 1)
  elseif nil ~= self._data_waiting_handle then
    self._data_waiting_handle:OnWaitingOver()
    self._data_waiting_handle = nil
  end
end

function s_CSM_PDD_EquipmentData:_Notify_Add(msg)
  _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_EquipmentData:_Notify_Add: equipment_count: %s", tostring(#msg.data))
  if #msg.data < 1 then
    _SP.Logger.LogWarn("s_CSM_PDD_EquipmentData:_Notify_Add: Empty data list")
    return
  end
  local equipment_data_list = self.ParentSubModule:BorrowTempTable()
  local equipment_item_data_list = self.ParentSubModule:BorrowTempTable()
  for _, protocol_data in ipairs(msg.data) do
    local equipment_data = self.EquipmentDataClass.NewFromProtocol(protocol_data)
    if nil ~= equipment_data then
      local is_added = self:_AddEquipmentData(protocol_data.tid, protocol_data.uid, equipment_data)
      if is_added then
        equipment_data_list[#equipment_data_list + 1] = equipment_data:Const()
        local equipment_item_data = self._equipment_item_data_map[equipment_data.UID]
        if nil ~= equipment_item_data then
          equipment_item_data_list[#equipment_item_data_list + 1] = equipment_item_data
        end
      end
    end
  end
  if #equipment_data_list > 0 then
    self._data_add_delegate:Broadcast(equipment_data_list)
  end
  if #equipment_item_data_list > 0 then
    self._item_data_add_delegate:Broadcast(equipment_item_data_list, msg.reason)
  end
  self.ParentSubModule:ReturnTempTable(equipment_data_list)
  self.ParentSubModule:ReturnTempTable(equipment_item_data_list)
  self:_RefreshEquipCanWearRedDot(1)
end

function s_CSM_PDD_EquipmentData:_Notify_Remove(msg)
  _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_EquipmentData:_Notify_Remove: equipment_count: %s", tostring(#msg.uids))
  if #msg.uids < 1 then
    _SP.Logger.LogWarn("s_CSM_PDD_EquipmentData:_Notify_Remove: Empty uid list")
    return
  end
  local equipment_data_list = self.ParentSubModule:BorrowTempTable()
  local equipment_item_data_list = self.ParentSubModule:BorrowTempTable()
  for _, uid in ipairs(msg.uids) do
    local equipment_data, equipment_item_data = self:_RemoveEquipmentData(uid)
    if nil ~= equipment_data then
      equipment_data_list[#equipment_data_list + 1] = equipment_data:Const()
    end
    if nil ~= equipment_item_data then
      equipment_item_data_list[#equipment_item_data_list + 1] = equipment_item_data
    end
  end
  if #equipment_data_list > 0 then
    self._data_remove_delegate:Broadcast(equipment_data_list)
  end
  if #equipment_item_data_list > 0 then
    self._item_data_remove_delegate:Broadcast(equipment_item_data_list, msg.reason)
  end
  self.ParentSubModule:ReturnTempTable(equipment_data_list)
  self.ParentSubModule:ReturnTempTable(equipment_item_data_list)
  self:_RefreshEquipCanWearRedDot(2)
end

function s_CSM_PDD_EquipmentData:Request_Wear(equipment_uid, character_inst_id, local_resp)
  if type(equipment_uid) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_EquipmentData:Request_Wear: Invalid equipment_uid = %s", tostring(equipment_uid))
    return false
  end
  if type(character_inst_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_EquipmentData:Request_Wear: Invalid character_inst_id = %s", tostring(character_inst_id))
    return false
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_EquipmentData:Request_Wear: equipment_uid: %s, character_inst_id: %s", tostring(equipment_uid), tostring(character_inst_id))
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_EQUIPMENT_WEAR, {uid = equipment_uid, owner_uid = character_inst_id}, false, nil ~= local_resp, local_resp)
  return true
end

function s_CSM_PDD_EquipmentData:_Response_Wear(msg)
  _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_EquipmentData:_Response_Wear: result: %s, uid: %s, owner_uid: %s, other_uid: %s, other_owner_uid: %s", tostring(msg.result), tostring(msg.uid), tostring(msg.owner_uid), tostring(msg.other_uid), tostring(msg.other_owner_uid))
  if 0 == msg.result then
    local equipment_data = self:_RawGetEquipmentData(msg.uid)
    if nil ~= equipment_data then
      if 0 ~= equipment_data.OwnerUID then
        if equipment_data.OwnerUID == msg.owner_uid then
          _SP.Logger.LogWarn("s_CSM_PDD_EquipmentData:_Response_Wear: %s has already been worn by character %s", equipment_data:GetNameForLog(), tostring(msg.owner_uid))
        end
        local other_character_equipment_data = self:_RawGetCharacterEquipmentData(equipment_data.OwnerUID)
        if nil ~= other_character_equipment_data then
          other_character_equipment_data:UnWear(msg.uid)
          self:_RefreshCharacterEquipmentAttribute(equipment_data.OwnerUID)
        end
        if equipment_data.OwnerUID ~= msg.other_owner_uid then
          _SP.Logger.LogWarn("s_CSM_PDD_EquipmentData:_Response_Wear: %s owner uid %s not match server owner uid %s", equipment_data:GetNameForLog(), tostring(equipment_data.OwnerUID), tostring(msg.other_owner_uid))
          other_character_equipment_data = self:_RawGetCharacterEquipmentData(msg.other_owner_uid)
          if nil ~= other_character_equipment_data then
            other_character_equipment_data:UnWear(msg.uid)
            self:_RefreshCharacterEquipmentAttribute(msg.other_owner_uid)
          end
        end
      end
      local character_equipment_data = self:_RawGetCharacterEquipmentData(msg.owner_uid)
      local other_equipment_data = character_equipment_data:GetEquipmentInSlot(equipment_data.Slot)
      if nil ~= other_equipment_data then
        if other_equipment_data.UID == msg.other_uid then
          other_equipment_data.OwnerUID = msg.other_owner_uid
        else
          _SP.Logger.LogWarn("s_CSM_PDD_EquipmentData:_Response_Wear: Character %s slot %s equipment %s not match server equipment %s", tostring(msg.owner_uid), tostring(equipment_data.Slot), tostring(other_equipment_data.UID), tostring(msg.other_uid))
          other_equipment_data.OwnerUID = 0
          character_equipment_data:UnWear(other_equipment_data.UID)
          other_equipment_data = self:_RawGetEquipmentData(msg.other_uid)
          if nil ~= other_equipment_data then
            other_equipment_data.OwnerUID = msg.other_owner_uid
          end
        end
        if nil ~= other_equipment_data and 0 ~= msg.other_owner_uid then
          local other_character_equipment_data = self:_RawGetCharacterEquipmentData(msg.other_owner_uid)
          if nil ~= other_character_equipment_data then
            other_character_equipment_data:Wear(other_equipment_data)
            self:_RefreshCharacterEquipmentAttribute(msg.other_owner_uid)
          end
        end
      end
      equipment_data.OwnerUID = msg.owner_uid
      if 0 ~= msg.other_uid then
        character_equipment_data:UnWear(msg.other_uid)
      end
      character_equipment_data:Wear(equipment_data)
      self:_RefreshCharacterEquipmentAttribute(msg.owner_uid)
    end
  else
    self.ParentSubModule:OnProtocolErrorCode("s_CSM_PDD_EquipmentData:_Response_Wear", msg.result)
  end
  self._wear_delegate:Broadcast(msg)
  self:_RefreshEquipCanWearRedDot()
end

function s_CSM_PDD_EquipmentData:Request_UnWear(equipment_uid, character_inst_id, local_resp)
  if type(equipment_uid) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_EquipmentData:Request_UnWear: Invalid equipment_uid = %s", tostring(equipment_uid))
    return false
  end
  if type(character_inst_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_EquipmentData:Request_UnWear: Invalid character_inst_id = %s", tostring(character_inst_id))
    return false
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_EquipmentData:Request_UnWear: equipment_uid: %s, character_inst_id: %s", tostring(equipment_uid), tostring(character_inst_id))
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_EQUIPMENT_UNWEAR, {uid = equipment_uid, owner_uid = character_inst_id}, false, nil ~= local_resp, local_resp)
  return true
end

function s_CSM_PDD_EquipmentData:_Response_UnWear(msg)
  _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_EquipmentData:_Response_UnWear: result: %s, uid: %s, owner_uid: %s", tostring(msg.result), tostring(msg.uid), tostring(msg.owner_uid))
  if 0 == msg.result then
    local equipment_data = self:_RawGetEquipmentData(msg.uid)
    local character_equipment_data = self:_RawGetCharacterEquipmentData(msg.owner_uid)
    if nil ~= equipment_data and nil ~= character_equipment_data then
      equipment_data.OwnerUID = 0
      character_equipment_data:UnWear(msg.uid)
      self:_RefreshCharacterEquipmentAttribute(msg.owner_uid)
    end
  else
    self.ParentSubModule:OnProtocolErrorCode("s_CSM_PDD_EquipmentData:_Response_UnWear", msg.result)
  end
  self._unwear_delegate:Broadcast(msg)
  self:_RefreshEquipCanWearRedDot(1)
end

function s_CSM_PDD_EquipmentData:Request_AutoWear(character_inst_id, out_equip_uid_list)
  if type(character_inst_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_EquipmentData:Request_AutoWear: Invalid character_inst_id = %s", tostring(character_inst_id))
    return false
  end
  local character_id = self.ParentSubModule:GetCharacterIDByInstID(character_inst_id)
  if 0 == character_id then
    _SP.Logger.LogWarn("s_CSM_PDD_EquipmentData:Request_AutoWear: Character not found by inst_id = %s", tostring(character_inst_id))
    return false
  end
  local character_level = self.ParentSubModule:GetCharacterLevel(character_inst_id)
  local auto_wear_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_EquipmentAutoWearTable, character_id)
  local main_uid = self:_AutoWear_ProcessMainEquipment(character_inst_id, character_level, auto_wear_cfg)
  local sub_uid_list = self.ParentSubModule:BorrowTempTable()
  self:_AutoWear_ProcessSubEquipment(character_inst_id, character_level, auto_wear_cfg, sub_uid_list)
  local has_request = false
  if nil ~= main_uid and self:Request_Wear(main_uid, character_inst_id) then
    has_request = true
    if nil ~= out_equip_uid_list then
      out_equip_uid_list[#out_equip_uid_list + 1] = main_uid
    end
  end
  if #sub_uid_list > 0 then
    for _, sub_uid in ipairs(sub_uid_list) do
      if self:Request_Wear(sub_uid, character_inst_id) then
        has_request = true
        if nil ~= out_equip_uid_list then
          out_equip_uid_list[#out_equip_uid_list + 1] = sub_uid
        end
      end
    end
  end
  self.ParentSubModule:ReturnTempTable(sub_uid_list)
  return has_request
end

function s_CSM_PDD_EquipmentData:Request_Lock(equipment_uid, lock_state, local_resp)
  if type(equipment_uid) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_EquipmentData:Request_Lock: Invalid equipment_uid = %s", tostring(equipment_uid))
    return false
  end
  if type(lock_state) ~= "boolean" then
    _SP.Logger.LogWarn("s_CSM_PDD_EquipmentData:Request_Lock: Invalid lock_state = %s", tostring(lock_state))
    return false
  end
  local equipment_data = self:_RawGetEquipmentData(equipment_uid)
  if nil == equipment_data then
    _SP.Logger.LogWarn("s_CSM_PDD_EquipmentData:Request_Lock: Equipment(UID=%s) data not found", tostring(equipment_uid))
    return false
  end
  if equipment_data.LockState == lock_state then
    _SP.Logger.LogWarn("s_CSM_PDD_EquipmentData:Request_Lock: Equipment(UID=%s) already %s", tostring(equipment_uid), lock_state and "locked" or "unlocked")
    return false
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_EquipmentData:Request_Lock: equipment_uid: %s, lock_state: %s", tostring(equipment_uid), tostring(lock_state))
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_EQUIPMENT_LOCK, {uid = equipment_uid, lock_state = lock_state}, true, nil ~= local_resp, local_resp)
  return true
end

function s_CSM_PDD_EquipmentData:_Response_Lock(msg)
  _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_EquipmentData:_Response_Lock: result: %s, uid: %s, lock_state: %s", tostring(msg.result), tostring(msg.uid), tostring(msg.lock_state))
  if 0 == msg.result then
    local equipment_data = self:_RawGetEquipmentData(msg.uid)
    if nil ~= equipment_data then
      equipment_data.LockState = msg.lock_state
    end
  else
    self.ParentSubModule:OnProtocolErrorCode("s_CSM_PDD_EquipmentData:_Response_Lock", msg.result)
  end
  self._lock_delegate:Broadcast(msg.uid, msg.lock_state)
end

function s_CSM_PDD_EquipmentData:Request_Refine(equipment_uid, cost_equipment_uid_list, cost_refine_material_count, local_resp)
  if type(equipment_uid) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_EquipmentData:Request_Refine: Invalid equipment_uid = %s", tostring(equipment_uid))
    return false
  end
  if (type(cost_equipment_uid_list) ~= "table" or #cost_equipment_uid_list < 1) and (type(cost_refine_material_count) ~= "number" or cost_refine_material_count < 1) then
    _SP.Logger.LogWarn("s_CSM_PDD_EquipmentData:Request_Refine: Invalid refine parameter cost_equipment_uid_list = %s, cost_refine_material_count = %s", tostring(cost_equipment_uid_list), tostring(cost_refine_material_count))
    return false
  end
  local target_equipment = self:_RawGetEquipmentData(equipment_uid)
  if nil == target_equipment or #target_equipment.SubAttributes < 1 then
    _SP.Logger.LogWarn("s_CSM_PDD_EquipmentData:Request_Refine: Equipment has no valid sub attributes")
    return false
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_EquipmentData:Request_Refine: equipment_uid: %s", tostring(equipment_uid))
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_EQUIPMENT_REFINE_REQ, {
    uid = equipment_uid,
    cost_equip_uid_list = cost_equipment_uid_list or {},
    common_refine_item_cost_count = cost_refine_material_count or 0
  }, true, nil ~= local_resp, local_resp)
  return true
end

function s_CSM_PDD_EquipmentData:_Response_Refine(msg)
  _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_EquipmentData:_Response_Refine: result: %s, uid: %s, refine_level_array: %s", tostring(msg.result), tostring(msg.uid), _SP.TableToString(msg.refine_level_array, 1))
  if 0 == msg.result then
    local equipment_data = self:_RawGetEquipmentData(msg.uid)
    if nil ~= equipment_data then
      equipment_data:SetRefineLevels(msg.refine_level_array)
      if 0 ~= equipment_data.OwnerUID then
        self:_RefreshCharacterEquipmentAttribute(equipment_data.OwnerUID)
      end
    end
  else
    self.ParentSubModule:OnProtocolErrorCode("s_CSM_PDD_EquipmentData:_Response_Refine", msg.result)
  end
  self._refine_delegate:Broadcast(msg)
end

function s_CSM_PDD_EquipmentData:Request_Enchant(equipment_uid, local_resp)
  if type(equipment_uid) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_EquipmentData:Request_Enchant: Invalid equipment_uid = %s", tostring(equipment_uid))
    return false
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_EquipmentData:Request_Enchant: equipment_uid: %s", tostring(equipment_uid))
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_EQUIPMENT_ENCHANT_REQ, {uid = equipment_uid}, true, nil ~= local_resp, local_resp)
  return true
end

function s_CSM_PDD_EquipmentData:_Response_Enchant(msg)
  local candidate_id = msg.candidate
  local upgrade = msg.upgrade
  _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_EquipmentData:_Response_Enchant: result: %s, uid: %s, candidate: %s, upgrade: %s", tostring(msg.result), tostring(msg.uid), tostring(candidate_id), nil ~= upgrade and _SP.TableToString(upgrade, 1) or "nil")
  if 0 == msg.result then
    local equipment_data = self:_RawGetEquipmentData(msg.uid)
    if nil ~= equipment_data then
      equipment_data.TotalEnchantCount = msg.total_enchant_count
      if nil ~= candidate_id then
        equipment_data:SetCandidateEnchantID(nil ~= equipment_data:GetEnchantSlotIndex(candidate_id) and 0 or candidate_id)
      elseif nil ~= upgrade then
        local slot_index = (upgrade.enchant_index or -1) + 1
        if slot_index >= 1 and slot_index <= 4 and (upgrade.enchant_id or 0) > 0 then
          equipment_data:SetEnchantSlot(slot_index, upgrade.enchant_id, upgrade.enchant_level or 0)
        end
        equipment_data:SetCandidateEnchantID(0)
        if 0 ~= equipment_data.OwnerUID then
          self:_RefreshCharacterEquipmentAttribute(equipment_data.OwnerUID)
        end
      else
        _SP.Logger.LogError("s_CSM_PDD_EquipmentData:_Response_Enchant: msg.candidate and msg.upgrade are both nil !")
      end
    end
  else
    self.ParentSubModule:OnProtocolErrorCode("s_CSM_PDD_EquipmentData:_Response_Enchant", msg.result)
  end
  self._enchant_delegate:Broadcast(msg)
end

function s_CSM_PDD_EquipmentData:Request_EnchantConfirm(equipment_uid, enchant_slot, local_resp)
  if type(equipment_uid) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_EquipmentData:Request_EnchantConfirm: Invalid equipment_uid = %s", tostring(equipment_uid))
    return false
  end
  local enchant_index = type(enchant_slot) == "number" and enchant_slot >= 1 and enchant_slot <= 4 and enchant_slot - 1 or -1
  local equipment_data = self:_RawGetEquipmentData(equipment_uid)
  if nil ~= equipment_data and equipment_data:HasCandidateEnchantID() then
    local candidate_id = equipment_data.EnchantIDCandidate
    if enchant_index >= 0 and nil ~= equipment_data:GetEnchantSlotIndex(candidate_id) then
      _SP.Logger.LogWarn("s_CSM_PDD_EquipmentData:Request_EnchantConfirm: matching candidates are handled automatically")
      return false
    end
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_EquipmentData:Request_EnchantConfirm: equipment_uid: %s, enchant_slot: %s", tostring(equipment_uid), tostring(enchant_slot))
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_EQUIPMENT_ENCHANT_CONFIRM_REQ, {uid = equipment_uid, enchant_index = enchant_index}, true, nil ~= local_resp, local_resp)
  return true
end

function s_CSM_PDD_EquipmentData:_Response_EnchantConfirm(msg)
  local enchant = msg.enchant
  _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_EquipmentData:_Response_EnchantConfirm: result: %s, uid: %s, enchant: %s", tostring(msg.result), tostring(msg.uid), _SP.TableToString(enchant, 1))
  if 0 == msg.result then
    local equipment_data = self:_RawGetEquipmentData(msg.uid)
    if nil ~= equipment_data then
      local slot_index = nil ~= enchant and (enchant.enchant_index or -1) + 1 or 0
      if slot_index >= 1 and slot_index <= 4 and nil ~= enchant and (enchant.enchant_id or 0) > 0 then
        equipment_data:SetEnchantSlot(slot_index, enchant.enchant_id, enchant.enchant_level or 0)
      end
      equipment_data:SetCandidateEnchantID(0)
      if 0 ~= equipment_data.OwnerUID then
        self:_RefreshCharacterEquipmentAttribute(equipment_data.OwnerUID)
      end
    end
  else
    self.ParentSubModule:OnProtocolErrorCode("s_CSM_PDD_EquipmentData:_Response_EnchantConfirm", msg.result)
  end
  self._enchant_confirm_delegate:Broadcast(msg)
end

function s_CSM_PDD_EquipmentData:_BuildEnchantDisplayCache()
  local map = {}
  local C_MainEquipmentEnchantTable = self:GetMainEquipmentEnchantClientTable()
  if nil ~= C_MainEquipmentEnchantTable then
    for _, row in pairs(C_MainEquipmentEnchantTable) do
      map[row.ID] = {
        name = row.Name,
        backstory = row.Backstory
      }
    end
  end
  local C_MainEquipmentBackstoryTable = self:GetMainEquipmentBackstoryTable()
  if nil ~= C_MainEquipmentBackstoryTable then
    for _, row in pairs(C_MainEquipmentBackstoryTable) do
      local enchant_display_data = map[row.EnchantID]
      if nil ~= enchant_display_data then
        if nil == enchant_display_data.equip_based_backstory then
          enchant_display_data.equip_based_backstory = {}
        end
        enchant_display_data.equip_based_backstory[row.EquipmentID] = row.BackstorySupplement
      end
    end
  end
  self._enchant_display_cache = _SP.SPUtil.MakeDeepConst(map)
end

local function IndexEquipmentItemData(data, key)
  local equipment_data = rawget(data, "EquipmentData")
  if nil ~= equipment_data then
    local value = equipment_data[key]
    if nil ~= value then
      return value
    end
  end
  local item_info = rawget(data, "ItemInfo")
  return nil ~= item_info and item_info[key] or nil
end

local EQUIPMENT_ITEM_DATA_META = {__index = IndexEquipmentItemData}

function s_CSM_PDD_EquipmentData:_BuildEquipmentItemData(equipment_data)
  local item_table_reader_module = self:GetOtherSubModule("ItemTableReader")
  local item_info = nil ~= item_table_reader_module and item_table_reader_module:GetReadonlyItemInfoById(equipment_data.ItemTID) or nil
  if nil == item_info then
    return nil
  end
  local equipment_item_data = setmetatable({
    EquipmentData = equipment_data:Const(),
    ItemInfo = item_info
  }, EQUIPMENT_ITEM_DATA_META)
  return _SP.SPUtil.MakeConst(equipment_item_data)
end

function s_CSM_PDD_EquipmentData:_AddEquipmentData(tid, uid, equipment_data)
  local existing_equipment_data = self._equipment_data_map[uid]
  local is_added = nil == existing_equipment_data
  if nil ~= existing_equipment_data then
    _SP.Logger.LogWarn([[
s_CSM_PDD_EquipmentData:_AddEquipmentData: Duplicated equipment data (tid_%s|uid_%s) found
Old:
%s
New:
%s]], tostring(tid), tostring(uid), existing_equipment_data:__tostring(), nil ~= equipment_data and equipment_data:__tostring() or "nil")
    self:_RemoveQueryCache(existing_equipment_data)
    if 0 ~= existing_equipment_data.OwnerUID then
      self:_RawGetCharacterEquipmentData(existing_equipment_data.OwnerUID):UnWear(uid)
      self:_RefreshCharacterEquipmentAttribute(existing_equipment_data.OwnerUID)
    end
  end
  if nil ~= equipment_data then
    self._equipment_data_map[uid] = equipment_data
    self._equipment_item_data_map[uid] = self:_BuildEquipmentItemData(equipment_data)
    self:_AddQueryCache(equipment_data)
    if 0 ~= equipment_data.OwnerUID then
      self:_RawGetCharacterEquipmentData(equipment_data.OwnerUID):Wear(equipment_data)
      self:_RefreshCharacterEquipmentAttribute(equipment_data.OwnerUID)
    end
  end
  return is_added and nil ~= equipment_data
end

function s_CSM_PDD_EquipmentData:_RemoveEquipmentData(uid)
  local existing_equipment_data = self._equipment_data_map[uid]
  if nil == existing_equipment_data then
    _SP.Logger.LogWarn("s_CSM_PDD_EquipmentData:_RemoveEquipmentData: Equipment data not found by uid = %s", tostring(uid))
    return nil, nil
  end
  local existing_equipment_item_data = self._equipment_item_data_map[uid]
  self:_RemoveQueryCache(existing_equipment_data)
  if 0 ~= existing_equipment_data.OwnerUID then
    _SP.Logger.LogWarn("s_CSM_PDD_EquipmentData:_RemoveEquipmentData: Remove %s which has owner %s", existing_equipment_data:GetNameForLog(), tostring(existing_equipment_data.OwnerUID))
    self:_RawGetCharacterEquipmentData(existing_equipment_data.OwnerUID):UnWear(uid)
    self:_RefreshCharacterEquipmentAttribute(existing_equipment_data.OwnerUID)
  end
  self._equipment_data_map[uid] = nil
  self._equipment_item_data_map[uid] = nil
  return existing_equipment_data, existing_equipment_item_data
end

function s_CSM_PDD_EquipmentData:_AddQueryCache(equipment_data)
  local uid = equipment_data.UID
  local tid = equipment_data.TID
  if equipment_data.IsMainEquipment then
    local tid_map = self._main_equipment_tid_map[tid]
    if nil == tid_map then
      tid_map = {}
      self._main_equipment_tid_map[tid] = tid_map
    end
    tid_map[uid] = equipment_data
  else
    local slot = equipment_data.Slot
    local slot_map = self._sub_equipment_slot_map[slot]
    if nil == slot_map then
      slot_map = {}
      self._sub_equipment_slot_map[slot] = slot_map
    end
    slot_map[uid] = equipment_data
    local suit_tid = equipment_data.SuitTID
    if nil ~= suit_tid then
      local suit_map = self._sub_equipment_suit_slot_map[suit_tid]
      if nil == suit_map then
        suit_map = {}
        self._sub_equipment_suit_slot_map[suit_tid] = suit_map
      end
      local suit_slot_map = suit_map[slot]
      if nil == suit_slot_map then
        suit_slot_map = {}
        suit_map[slot] = suit_slot_map
      end
      suit_slot_map[uid] = equipment_data
    end
  end
end

function s_CSM_PDD_EquipmentData:_RemoveQueryCache(equipment_data)
  local uid = equipment_data.UID
  local tid = equipment_data.TID
  if equipment_data.IsMainEquipment then
    local tid_map = self._main_equipment_tid_map[tid]
    if nil ~= tid_map then
      tid_map[uid] = nil
    end
  else
    local slot = equipment_data.Slot
    local slot_map = self._sub_equipment_slot_map[slot]
    if nil ~= slot_map then
      slot_map[uid] = nil
    end
    local suit_tid = equipment_data.SuitTID
    if nil ~= suit_tid then
      local suit_map = self._sub_equipment_suit_slot_map[suit_tid]
      if nil ~= suit_map then
        local suit_slot_map = suit_map[slot]
        if nil ~= suit_slot_map then
          suit_slot_map[uid] = nil
        end
      end
    end
  end
end

function s_CSM_PDD_EquipmentData:_RawGetEquipmentData(equipment_uid, try)
  local equipment_data = self._equipment_data_map[equipment_uid]
  if nil == equipment_data and not try then
    _SP.Logger.LogWarn("s_CSM_PDD_EquipmentData:_RawGetEquipmentData: Equipment data not found by uid = %s", tostring(equipment_uid))
  end
  return equipment_data
end

function s_CSM_PDD_EquipmentData:_GetMainEquipmentMapByTID(tid)
  return self._main_equipment_tid_map[tid]
end

function s_CSM_PDD_EquipmentData:_GetSubEquipmentMapBySlot(slot)
  return self._sub_equipment_slot_map[slot]
end

function s_CSM_PDD_EquipmentData:_GetSubEquipmentMapBySuitAndSlot(suit_tid, slot)
  local suit_map = self._sub_equipment_suit_slot_map[suit_tid]
  if nil == suit_map then
    return nil
  end
  return suit_map[slot]
end

function s_CSM_PDD_EquipmentData:_RawGetCharacterEquipmentData(character_inst_id, query_only)
  local character_equipment_data = self._character_equipment_map[character_inst_id]
  if nil == character_equipment_data and not query_only then
    character_equipment_data = self.CharacterEquipmentDataClass.New(character_inst_id)
    self._character_equipment_map[character_inst_id] = character_equipment_data
  end
  return character_equipment_data
end

function s_CSM_PDD_EquipmentData:_GetFieldBySortType(equipment_data, sort_type)
  local EquipmentSortType = _SP.DataManager.DataEnumTypeConfig.EquipmentSortType
  if EquipmentSortType.Rare == sort_type then
    return equipment_data.Rare
  elseif EquipmentSortType.Level == sort_type then
    return equipment_data.Level
  elseif EquipmentSortType.GainTimestamp == sort_type then
    return equipment_data.UID
  end
  _SP.Logger.LogWarn("s_CSM_PDD_EquipmentData:_GetFieldBySortType: Invalid equipment sort type = %s", tostring(sort_type))
  return nil
end

function s_CSM_PDD_EquipmentData:_CompareFieldBySortType(left, right, sort_type, sort_order)
  local field_left = self:_GetFieldBySortType(left, sort_type)
  local field_right = self:_GetFieldBySortType(right, sort_type)
  if field_left ~= field_right then
    if nil == field_left or nil == field_right then
      if _SP.DataManager.DataEnumTypeConfig.EquipmentSortOrder.Ascending == sort_order then
        return true, nil == field_left
      else
        return true, nil == field_right
      end
    elseif _SP.DataManager.DataEnumTypeConfig.EquipmentSortOrder.Ascending == sort_order then
      return true, field_left < field_right
    else
      return true, field_left > field_right
    end
  end
  return false, false
end

function s_CSM_PDD_EquipmentData:_RefreshCharacterEquipmentAttribute(inst_id)
  local character_equipment_data = self:_RawGetCharacterEquipmentData(inst_id, true)
  if nil ~= character_equipment_data then
    local temp_attribute_value_map = self.ParentSubModule:BorrowTempTable()
    self._outside_attribute_system:SetAttributeValueMap(inst_id, _SP.DataManager.DataEnumTypeConfig.OutsideAttributeSource.Equipment, character_equipment_data:GetAttributeValueMap(temp_attribute_value_map, true))
    self.ParentSubModule:ReturnTempTable(temp_attribute_value_map)
  else
    self._outside_attribute_system:SetAttributeValueMap(inst_id, _SP.DataManager.DataEnumTypeConfig.OutsideAttributeSource.Equipment, nil)
  end
end

function s_CSM_PDD_EquipmentData:_AutoWear_FindBestMainEquipment(candidates_map, character_level)
  if nil == candidates_map then
    return nil
  end
  local best
  local best_refine = -1
  for _, equipment_data in pairs(candidates_map) do
    if 0 == equipment_data.OwnerUID and character_level >= equipment_data.Level then
      local refine = equipment_data:GetTotalRefineLevel()
      if best_refine < refine then
        best = equipment_data
        best_refine = refine
      end
    end
  end
  return best
end

function s_CSM_PDD_EquipmentData:_AutoWear_FindBestSubEquipment(candidates_map, character_level)
  if nil == candidates_map then
    return nil
  end
  local best
  for _, equipment_data in pairs(candidates_map) do
    if 0 == equipment_data.OwnerUID and character_level >= equipment_data.Level then
      if nil ~= best then
        if equipment_data.Level > best.Level then
          best = equipment_data
        elseif equipment_data.Level == best.Level and equipment_data.Rare > best.Rare then
          best = equipment_data
        end
      else
        best = equipment_data
      end
    end
  end
  return best
end

function s_CSM_PDD_EquipmentData:_AutoWear_ProcessMainEquipment(character_inst_id, character_level, auto_wear_cfg)
  local main_slot = self:GetMainEquipmentSlot()
  if nil == main_slot then
    return nil
  end
  local character_equipment_data = self:_RawGetCharacterEquipmentData(character_inst_id, true)
  local current_worn = nil ~= character_equipment_data and character_equipment_data:GetEquipmentInSlot(main_slot) or nil
  if nil ~= auto_wear_cfg and nil ~= auto_wear_cfg.MainEquipmentIDList then
    for _, tid in ipairs(auto_wear_cfg.MainEquipmentIDList) do
      local best = self:_AutoWear_FindBestMainEquipment(self:_GetMainEquipmentMapByTID(tid), character_level)
      if nil ~= current_worn and current_worn.TID == tid then
        if nil ~= best and best:GetTotalRefineLevel() > current_worn:GetTotalRefineLevel() then
          return best.UID
        end
        return nil
      end
      if nil ~= best then
        return best.UID
      end
    end
  end
  local tid_list = self.ParentSubModule:BorrowTempTable()
  for tid, _ in pairs(self._main_equipment_tid_map) do
    tid_list[#tid_list + 1] = tid
  end
  table.sort(tid_list)
  local result_uid
  for _, tid in ipairs(tid_list) do
    local best = self:_AutoWear_FindBestMainEquipment(self:_GetMainEquipmentMapByTID(tid), character_level)
    if nil ~= current_worn and current_worn.TID == tid then
      if nil ~= best and best:GetTotalRefineLevel() > current_worn:GetTotalRefineLevel() then
        result_uid = best.UID
      end
      break
    end
    if nil ~= best then
      result_uid = best.UID
      break
    end
  end
  self.ParentSubModule:ReturnTempTable(tid_list)
  return result_uid
end

function s_CSM_PDD_EquipmentData:_AutoWear_ProcessSubEquipment(character_inst_id, character_level, auto_wear_cfg, out_equipment_uid_list)
  local character_equipment_data = self:_RawGetCharacterEquipmentData(character_inst_id, true)
  if nil ~= auto_wear_cfg and nil ~= auto_wear_cfg.SubEquipmentSuitIDList then
    for _, suit_tid in ipairs(auto_wear_cfg.SubEquipmentSuitIDList) do
      local suit_complete = true
      for slot = 1, 4 do
        local best = self:_AutoWear_FindBestSubEquipment(self:_GetSubEquipmentMapBySuitAndSlot(suit_tid, slot), character_level)
        local current_worn = nil ~= character_equipment_data and character_equipment_data:GetEquipmentInSlot(slot) or nil
        if nil ~= current_worn and current_worn.SuitTID == suit_tid then
          if nil ~= best and (best.Level > current_worn.Level or best.Level == current_worn.Level and best.Rare > current_worn.Rare) then
            if nil == out_equipment_uid_list then
              out_equipment_uid_list = {}
            end
            out_equipment_uid_list[#out_equipment_uid_list + 1] = best.UID
          end
        elseif nil ~= best then
          if nil == out_equipment_uid_list then
            out_equipment_uid_list = {}
          end
          out_equipment_uid_list[#out_equipment_uid_list + 1] = best.UID
        else
          suit_complete = false
          break
        end
      end
      if suit_complete then
        return out_equipment_uid_list
      elseif nil ~= out_equipment_uid_list then
        _SP.SPUtil.ResetTable(out_equipment_uid_list)
      end
    end
  end
  for slot = 1, 4 do
    local best = self:_AutoWear_FindBestSubEquipment(self:_GetSubEquipmentMapBySlot(slot), character_level)
    if nil ~= best then
      local current_worn = nil ~= character_equipment_data and character_equipment_data:GetEquipmentInSlot(slot) or nil
      if nil ~= current_worn then
        if best.Level > current_worn.Level or best.Level == current_worn.Level and best.Rare > current_worn.Rare then
          if nil == out_equipment_uid_list then
            out_equipment_uid_list = {}
          end
          out_equipment_uid_list[#out_equipment_uid_list + 1] = best.UID
        end
      else
        if nil == out_equipment_uid_list then
          out_equipment_uid_list = {}
        end
        out_equipment_uid_list[#out_equipment_uid_list + 1] = best.UID
      end
    end
  end
  return out_equipment_uid_list
end

function s_CSM_PDD_EquipmentData:_RefreshEquipCanWearRedDotForCharacter(inst_id, character_level)
  local has_wearable = false
  local char_equip = self:_RawGetCharacterEquipmentData(inst_id, true)
  local main_slot = self:GetMainEquipmentSlot()
  if nil == char_equip or not char_equip:HasEquipmentInSlot(main_slot) then
    for _, tid_map in pairs(self._main_equipment_tid_map) do
      for _, equip in pairs(tid_map) do
        if 0 == equip.OwnerUID and character_level >= equip.Level then
          has_wearable = true
          break
        end
      end
      if has_wearable then
        break
      end
    end
  end
  if not has_wearable then
    local slot_max = self:GetEquipmentSlotMax()
    for slot = 1, slot_max do
      if nil == char_equip or not char_equip:HasEquipmentInSlot(slot) then
        local slot_map = self:_GetSubEquipmentMapBySlot(slot)
        if nil ~= slot_map then
          for _, equip in pairs(slot_map) do
            if 0 == equip.OwnerUID and character_level >= equip.Level then
              has_wearable = true
              break
            end
          end
        end
        if has_wearable then
          break
        end
      end
    end
  end
  local RedDotUI = self.ParentSubModule.RedDotUI
  if nil ~= RedDotUI then
    RedDotUI:SetRedDotActive(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Character_Equipment_CanWear, inst_id, has_wearable, "EquipCanWear:Refresh")
  end
end

function s_CSM_PDD_EquipmentData:_RefreshEquipCanWearRedDot(change_type)
  local RedDotUI = self.ParentSubModule.RedDotUI
  if nil == RedDotUI then
    return
  end
  local character_map = self.ParentSubModule:GetCharacterDataMap(self.ParentSubModule.CharacterDataSource.Server)
  if nil == character_map then
    return
  end
  local ConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType
  for inst_id, char_data in pairs(character_map) do
    local is_active = RedDotUI:IsRedDotActive(ConfigType.Character_Equipment_CanWear, inst_id)
    if not (nil ~= change_type and (1 ~= change_type or is_active)) or 2 == change_type and is_active then
      self:_RefreshEquipCanWearRedDotForCharacter(inst_id, char_data.level)
    end
  end
end

function s_CSM_PDD_EquipmentData:GetEquipmentIDByItemID(item_id, try)
  return self.EquipmentDataClass.GetEquipmentIDByItemID(item_id, try)
end

function s_CSM_PDD_EquipmentData:GetItemIDByEquipmentID(equipment_tid, try)
  return self.EquipmentDataClass.GetItemIDByEquipmentID(equipment_tid, try)
end

function s_CSM_PDD_EquipmentData:CreatePreviewEquipmentData(equip_tid, opts)
  local item_id = self:GetItemIDByEquipmentID(equip_tid)
  if nil == item_id then
    _SP.Logger.LogWarn("s_CSM_PDD_EquipmentData:CreatePreviewEquipmentData: Item id not found by equipment id = %s", tostring(equip_tid))
    return nil
  end
  return self.EquipmentDataClass.New(equip_tid, item_id, opts)
end

function s_CSM_PDD_EquipmentData:CreatePreviewEquipmentDataByItemID(item_tid, opts)
  local equip_tid = self:GetEquipmentIDByItemID(item_tid)
  if nil == equip_tid then
    _SP.Logger.LogWarn("s_CSM_PDD_EquipmentData:CreatePreviewEquipmentDataByItemID: Equipment id not found by item id = %s", tostring(item_tid))
    return nil
  end
  return self.EquipmentDataClass.New(equip_tid, item_tid, opts)
end

function s_CSM_PDD_EquipmentData:BuildCharacterEquipmentDataByState(character_inst_id, equipment_state_map, character_attribute_data_map)
  local character_equipment_data = self.CharacterEquipmentDataClass.New(character_inst_id)
  for slot, state in pairs(equipment_state_map) do
    local equipment_id = state.equipment_id
    local options = self.ParentSubModule:BorrowTempTable()
    options.uid = -math.abs(slot)
    options.owner_uid = character_inst_id
    options.refine_level_array = state.refine_level_array
    options.enchant_ids = state.enchant_ids
    options.enchant_levels = state.enchant_levels
    local equipment_data = self:CreatePreviewEquipmentData(equipment_id, options)
    self.ParentSubModule:ReturnTempTable(options)
    if nil ~= equipment_data then
      if equipment_data.Slot ~= slot then
        _SP.Logger.LogWarn("s_CSM_PDD_EquipmentData:BuildCharacterEquipmentDataByState: Equipment %s slot %s does not match requested slot %s", tostring(equipment_id), tostring(equipment_data.Slot), tostring(slot))
      else
        character_equipment_data:Wear(equipment_data)
      end
    end
  end
  local attribute_data_map = character_equipment_data:GetAttributeDataMap(character_attribute_data_map)
  return character_equipment_data, attribute_data_map
end

function s_CSM_PDD_EquipmentData:GetMainEquipmentPublicTable(try)
  local P_MainEquipmentTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_MainEquipmentTable)
  if nil == P_MainEquipmentTable and not try then
    _SP.Logger.LogCfgError("P_MainEquipmentTable", nil, nil, "s_CSM_PDD_EquipmentData:GetMainEquipmentPublicTable: P_MainEquipmentTable not found")
  end
  return P_MainEquipmentTable
end

function s_CSM_PDD_EquipmentData:GetMainEquipmentPublicConfig(equipment_tid, try)
  local config = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_MainEquipmentTable, equipment_tid)
  if nil == config and not try then
    _SP.Logger.LogCfgError("P_MainEquipmentTable", equipment_tid, nil, "s_CSM_PDD_EquipmentData:GetMainEquipmentPublicConfig: P_MainEquipmentTable row not found by ID = %s", tostring(equipment_tid))
  end
  return config
end

function s_CSM_PDD_EquipmentData:GetMainEquipmentClientTable(try)
  local C_MainEquipmentTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_MainEquipmentTable)
  if nil == C_MainEquipmentTable and not try then
    _SP.Logger.LogCfgError("C_MainEquipmentTable", nil, nil, "s_CSM_PDD_EquipmentData:GetMainEquipmentClientTable: C_MainEquipmentTable not found")
  end
  return C_MainEquipmentTable
end

function s_CSM_PDD_EquipmentData:GetMainEquipmentClientConfig(equipment_tid, try)
  local config = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_MainEquipmentTable, equipment_tid)
  if nil == config and not try then
    _SP.Logger.LogCfgError("C_MainEquipmentTable", equipment_tid, nil, "s_CSM_PDD_EquipmentData:GetMainEquipmentClientConfig: C_MainEquipmentTable row not found by ID = %s", tostring(equipment_tid))
  end
  return config
end

function s_CSM_PDD_EquipmentData:IsMainEquipment(equipment_tid)
  return self:GetMainEquipmentPublicConfig(equipment_tid, true) ~= nil
end

function s_CSM_PDD_EquipmentData:GetMainEquipmentRefineTable(try)
  local P_MainEquipmentRefineTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_MainEquipmentRefineTable)
  if nil == P_MainEquipmentRefineTable and not try then
    _SP.Logger.LogCfgError("P_MainEquipmentRefineTable", nil, nil, "s_CSM_PDD_EquipmentData:GetMainEquipmentRefineTable: P_MainEquipmentRefineTable not found")
  end
  return P_MainEquipmentRefineTable
end

function s_CSM_PDD_EquipmentData:GetMainEquipmentRefineConfig(equipment_tid, try)
  local config = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_MainEquipmentRefineTable, equipment_tid)
  if nil == config and not try then
    _SP.Logger.LogCfgError("P_MainEquipmentRefineTable", equipment_tid, nil, "s_CSM_PDD_EquipmentData:GetMainEquipmentRefineConfig: P_MainEquipmentRefineTable row not found by ID = %s", tostring(equipment_tid))
  end
  return config
end

function s_CSM_PDD_EquipmentData:GetMainEquipmentEnchantPoolTable(try)
  local P_MainEquipmentEnchantPoolTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_MainEquipmentEnchantPoolTable)
  if nil == P_MainEquipmentEnchantPoolTable and not try then
    _SP.Logger.LogCfgError("P_MainEquipmentEnchantPoolTable", nil, nil, "s_CSM_PDD_EquipmentData:GetMainEquipmentEnchantPoolTable: P_MainEquipmentEnchantPoolTable not found")
  end
  return P_MainEquipmentEnchantPoolTable
end

function s_CSM_PDD_EquipmentData:GetMainEquipmentEnchantPoolConfig(pool_id, try)
  local config = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_MainEquipmentEnchantPoolTable, pool_id)
  if nil == config and not try then
    _SP.Logger.LogCfgError("P_MainEquipmentEnchantPoolTable", pool_id, nil, "s_CSM_PDD_EquipmentData:GetMainEquipmentEnchantPoolConfig: P_MainEquipmentEnchantPoolTable row not found by ID = %s", tostring(pool_id))
  end
  return config
end

function s_CSM_PDD_EquipmentData:GetMainEquipmentEnchantPublicTable(try)
  local P_MainEquipmentEnchantTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_MainEquipmentEnchantTable)
  if nil == P_MainEquipmentEnchantTable and not try then
    _SP.Logger.LogCfgError("P_MainEquipmentEnchantTable", nil, nil, "s_CSM_PDD_EquipmentData:GetMainEquipmentEnchantPublicTable: P_MainEquipmentEnchantTable not found")
  end
  return P_MainEquipmentEnchantTable
end

function s_CSM_PDD_EquipmentData:GetMainEquipmentEnchantPublicConfig(enchant_id, try)
  local config = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_MainEquipmentEnchantTable, enchant_id)
  if nil == config and not try then
    _SP.Logger.LogCfgError("P_MainEquipmentEnchantTable", enchant_id, nil, "s_CSM_PDD_EquipmentData:GetMainEquipmentEnchantPublicConfig: P_MainEquipmentEnchantTable row not found by ID = %s", tostring(enchant_id))
  end
  return config
end

function s_CSM_PDD_EquipmentData:GetMainEquipmentEnchantClientTable(try)
  local C_MainEquipmentEnchantTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_MainEquipmentEnchantTable)
  if nil == C_MainEquipmentEnchantTable and not try then
    _SP.Logger.LogCfgError("C_MainEquipmentEnchantTable", nil, nil, "s_CSM_PDD_EquipmentData:GetMainEquipmentEnchantClientTable: C_MainEquipmentEnchantTable not found")
  end
  return C_MainEquipmentEnchantTable
end

function s_CSM_PDD_EquipmentData:GetMainEquipmentEnchantClientConfig(enchant_id, try)
  local config = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_MainEquipmentEnchantTable, enchant_id)
  if nil == config and not try then
    _SP.Logger.LogCfgError("C_MainEquipmentEnchantTable", enchant_id, nil, "s_CSM_PDD_EquipmentData:GetMainEquipmentEnchantClientConfig: C_MainEquipmentEnchantTable row not found by ID = %s", tostring(enchant_id))
  end
  return config
end

function s_CSM_PDD_EquipmentData:GetSubEquipmentTable(try)
  local P_SubEquipmentTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_SubEquipmentTable)
  if nil == P_SubEquipmentTable and not try then
    _SP.Logger.LogCfgError("P_SubEquipmentTable", nil, nil, "s_CSM_PDD_EquipmentData:GetSubEquipmentTable: P_SubEquipmentTable not found")
  end
  return P_SubEquipmentTable
end

function s_CSM_PDD_EquipmentData:GetSubEquipmentConfig(equipment_tid, try)
  local config = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_SubEquipmentTable, equipment_tid)
  if nil == config and not try then
    _SP.Logger.LogCfgError("P_SubEquipmentTable", equipment_tid, nil, "s_CSM_PDD_EquipmentData:GetSubEquipmentConfig: P_SubEquipmentTable row not found by ID = %s", tostring(equipment_tid))
  end
  return config
end

function s_CSM_PDD_EquipmentData:IsSubEquipment(equipment_tid)
  return self:GetSubEquipmentConfig(equipment_tid, true) ~= nil
end

function s_CSM_PDD_EquipmentData:GetSubEquipmentAttrGroupTable(try)
  local P_SubEquipmentAttrGroupTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_SubEquipmentAttrGroupTable)
  if nil == P_SubEquipmentAttrGroupTable and not try then
    _SP.Logger.LogCfgError("P_SubEquipmentAttrGroupTable", nil, nil, "s_CSM_PDD_EquipmentData:GetSubEquipmentAttrGroupTable: P_SubEquipmentAttrGroupTable not found")
  end
  return P_SubEquipmentAttrGroupTable
end

function s_CSM_PDD_EquipmentData:GetSubEquipmentAttrGroupConfig(attr_group_id, try)
  local config = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_SubEquipmentAttrGroupTable, attr_group_id)
  if nil == config and not try then
    _SP.Logger.LogCfgError("P_SubEquipmentAttrGroupTable", attr_group_id, nil, "s_CSM_PDD_EquipmentData:GetSubEquipmentAttrGroupConfig: P_SubEquipmentAttrGroupTable row not found by ID = %s", tostring(attr_group_id))
  end
  return config
end

function s_CSM_PDD_EquipmentData:GetSubEquipmentAttrScaleTable(try)
  local P_SubEquipmentAttrScaleTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_SubEquipmentAttrScaleTable)
  if nil == P_SubEquipmentAttrScaleTable and not try then
    _SP.Logger.LogCfgError("P_SubEquipmentAttrScaleTable", nil, nil, "s_CSM_PDD_EquipmentData:GetSubEquipmentAttrGroupTable: P_SubEquipmentAttrScaleTable not found")
  end
  return P_SubEquipmentAttrScaleTable
end

function s_CSM_PDD_EquipmentData:GetSubEquipmentAttrScaleConfig(attr_scale_id, try)
  local config = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_SubEquipmentAttrScaleTable, attr_scale_id)
  if nil == config and not try then
    _SP.Logger.LogCfgError("P_SubEquipmentAttrScaleTable", attr_scale_id, nil, "s_CSM_PDD_EquipmentData:GetSubEquipmentAttrGroupConfig: P_SubEquipmentAttrScaleTable row not found by ID = %s", tostring(attr_scale_id))
  end
  return config
end

function s_CSM_PDD_EquipmentData:GetSubEquipmentSuitPublicTable(try)
  local P_SubEquipmentSuitTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_SubEquipmentSuitTable)
  if nil == P_SubEquipmentSuitTable and not try then
    _SP.Logger.LogCfgError("P_SubEquipmentSuitTable", nil, nil, "s_CSM_PDD_EquipmentData:GetSubEquipmentSuitPublicTable: P_SubEquipmentSuitTable not found")
  end
  return P_SubEquipmentSuitTable
end

function s_CSM_PDD_EquipmentData:GetSubEquipmentSuitPublicConfig(suit_id, try)
  local config = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_SubEquipmentSuitTable, suit_id)
  if nil == config and not try then
    _SP.Logger.LogCfgError("P_SubEquipmentSuitTable", suit_id, nil, "s_CSM_PDD_EquipmentData:GetSubEquipmentSuitPublicConfig: P_SubEquipmentSuitTable row not found by ID = %s", tostring(suit_id))
  end
  return config
end

function s_CSM_PDD_EquipmentData:GetSubEquipmentSuitClientTable(try)
  local C_EquipmentSuitTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_EquipmentSuitTable)
  if nil == C_EquipmentSuitTable and not try then
    _SP.Logger.LogCfgError("C_EquipmentSuitTable", nil, nil, "s_CSM_PDD_EquipmentData:GetSubEquipmentSuitClientTable: C_EquipmentSuitTable not found")
  end
  return C_EquipmentSuitTable
end

function s_CSM_PDD_EquipmentData:GetSubEquipmentSuitClientConfig(suit_tid, try)
  local config = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_EquipmentSuitTable, suit_tid)
  if nil == config and not try then
    _SP.Logger.LogCfgError("C_EquipmentSuitTable", suit_tid, nil, "s_CSM_PDD_EquipmentData:GetSubEquipmentSuitClientConfig: C_EquipmentSuitTable row not found by ID = %s", tostring(suit_tid))
  end
  return config
end

function s_CSM_PDD_EquipmentData:GetMainEquipmentBackstoryTable(try)
  local C_MainEquipmentBackstoryTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_MainEquipmentBackstoryTable)
  if nil == C_MainEquipmentBackstoryTable and not try then
    _SP.Logger.LogCfgError("C_MainEquipmentBackstoryTable", nil, nil, "s_CSM_PDD_EquipmentData:GetMainEquipmentBackstoryTable: C_MainEquipmentBackstoryTable not found")
  end
  return C_MainEquipmentBackstoryTable
end

function s_CSM_PDD_EquipmentData:GetMainEquipmentEnchantDisplayData(enchant_id, try)
  local enchant_display_data = self._enchant_display_cache[enchant_id]
  if nil == enchant_display_data and not try then
    _SP.Logger.LogWarn("s_CSM_PDD_EquipmentData:GetMainEquipmentEnchantDisplayData: C_MainEquipmentEnchantTable row not found by ID = %s", tostring(enchant_id))
  end
  return enchant_display_data
end

function s_CSM_PDD_EquipmentData:GetMainEquipmentEnchantEffectDesc(enchant_id, level)
  local cfg = self:GetMainEquipmentEnchantPublicConfig(enchant_id, true)
  if nil == cfg then
    return nil
  end
  level = level or 0
  if nil ~= cfg.AttributeType and nil ~= cfg.AttributeType[1] then
    local attr_name = cfg.AttributeType[1]
    local attr_value = math.floor((cfg.AttributeValue and cfg.AttributeValue[1] or 0) * self:GetMainEquipmentEnchantLevelFactor(cfg.UpgradeID, level) * 1.0E-4)
    if nil ~= cfg.Desc then
      return _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(cfg.Desc), attr_value)
    end
    local attr_show_name = self.ParentSubModule.OutsideAttribute:GetAttributeShowNameByName(attr_name) or attr_name
    local value_text = self.ParentSubModule.OutsideAttribute:GetAttributeConfigValueStringByName(attr_name, attr_value)
    return string.format("%s+%s", attr_show_name, value_text or "0")
  end
  if nil ~= cfg.SkillType and nil ~= cfg.SkillType[1] and cfg.SkillLevel and cfg.SkillLevel[1] then
    local skill_type_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_SkillTypeTable, cfg.SkillType[1])
    if nil ~= skill_type_cfg then
      local skill_level = math.floor(cfg.SkillLevel[1] * self:GetMainEquipmentEnchantLevelFactor(cfg.UpgradeID, level) * 1.0E-4)
      if nil ~= cfg.Desc then
        return _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(cfg.Desc), skill_level)
      end
      return string.format("%s%s+%s", _SP.MultiLanguageManager:GetLanguageTransData(skill_type_cfg.Name), _SP.MultiLanguageManager:GetLanguageTransData(self.SubModuleConfig.TransID_Level), tostring(skill_level))
    else
      _SP.Logger.LogCfgError("C_SkillTypeTable", cfg.SkillType[1], nil, "s_CSM_PDD_EquipmentData:GetMainEquipmentEnchantEffectDesc: C_SkillTypeTable row not found by ID = %s !", tostring(cfg.SkillType[1]))
    end
  end
  return nil
end

function s_CSM_PDD_EquipmentData:GetMainEquipmentEnchantLevelFactor(upgrade_id, level)
  return self.EquipmentDataClass.GetMainEquipmentEnchantLevelFactor(upgrade_id, level)
end

function s_CSM_PDD_EquipmentData:GetMainEquipmentEnchantLevelMax(upgrade_id)
  return self.EquipmentDataClass.GetMainEquipmentEnchantLevelMax(upgrade_id)
end

function s_CSM_PDD_EquipmentData:GetMainEquipmentEnchantLevelMaxByEnchantID(enchant_id)
  local cfg = self:GetMainEquipmentEnchantPublicConfig(enchant_id, true)
  return nil ~= cfg and self:GetMainEquipmentEnchantLevelMax(cfg.UpgradeID) or 0
end

function s_CSM_PDD_EquipmentData:IsMainEquipmentEnchantLevelMax(enchant_id, level)
  local cfg = self:GetMainEquipmentEnchantPublicConfig(enchant_id, true)
  return nil ~= cfg and (level or 0) >= self:GetMainEquipmentEnchantLevelMax(cfg.UpgradeID)
end

function s_CSM_PDD_EquipmentData:GetMainEquipmentEnchantEffect(enchant_id, level)
  local cfg = self:GetMainEquipmentEnchantPublicConfig(enchant_id, true)
  if nil == cfg then
    return nil
  end
  local factor = self:GetMainEquipmentEnchantLevelFactor(cfg.UpgradeID, level or 0)
  if nil ~= cfg.AttributeType and nil ~= cfg.AttributeType[1] then
    local attr_name = cfg.AttributeType[1]
    local config_value = math.floor((cfg.AttributeValue and cfg.AttributeValue[1] or 0) * factor * 1.0E-4)
    local attr_value = self.ParentSubModule.OutsideAttribute:GetAttributeValueFromConfigByName(attr_name, config_value)
    return nil ~= attr_value and {
      type = "attribute",
      name = nil ~= cfg.Desc and _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(cfg.Desc), attr_value) or self.ParentSubModule.OutsideAttribute:GetAttributeShowNameByName(attr_name) or attr_name,
      value = attr_value
    } or nil
  end
  if nil ~= cfg.SkillType and nil ~= cfg.SkillType[1] and cfg.SkillLevel and cfg.SkillLevel[1] then
    local skill_type_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_SkillTypeTable, cfg.SkillType[1])
    if nil ~= skill_type_cfg then
      return {
        type = "skill",
        name = nil ~= cfg.Desc and _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(cfg.Desc), math.floor(cfg.SkillLevel[1] * factor * 1.0E-4)) or _SP.MultiLanguageManager:GetLanguageTransData(skill_type_cfg.Name) .. _SP.MultiLanguageManager:GetLanguageTransData(self.SubModuleConfig.TransID_Level),
        value = math.floor(cfg.SkillLevel[1] * factor * 1.0E-4)
      }
    else
      _SP.Logger.LogCfgError("C_SkillTypeTable", cfg.SkillType[1], nil, "s_CSM_PDD_EquipmentData:GetMainEquipmentEnchantEffect: C_SkillTypeTable row not found by ID = %s !", tostring(cfg.SkillType[1]))
    end
  end
  return nil
end

function s_CSM_PDD_EquipmentData:GetMainEquipmentEnchantBackstory(enchant_id, equipment_tid)
  local enchant_display_data = self:GetMainEquipmentEnchantDisplayData(enchant_id)
  if nil == enchant_display_data then
    return nil
  end
  if nil ~= equipment_tid and nil ~= enchant_display_data.equip_based_backstory then
    local trans_index = enchant_display_data.equip_based_backstory[equipment_tid]
    if nil ~= trans_index then
      return trans_index
    end
  end
  return enchant_display_data.backstory
end

function s_CSM_PDD_EquipmentData:GetEquipmentSlotTable(try)
  local C_EquipmentSlotTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_EquipmentSlotTable)
  if nil == C_EquipmentSlotTable and not try then
    _SP.Logger.LogCfgError("C_EquipmentSlotTable", nil, nil, "s_CSM_PDD_EquipmentData:GetEquipmentSlotTable: C_EquipmentSlotTable not found")
  end
  return C_EquipmentSlotTable
end

function s_CSM_PDD_EquipmentData:GetEquipmentSlotConfig(slot_id, try)
  local config = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_EquipmentSlotTable, slot_id)
  if nil == config and not try then
    _SP.Logger.LogCfgError("C_EquipmentSlotTable", slot_id, nil, "s_CSM_PDD_EquipmentData:GetEquipmentSlotConfig: C_EquipmentSlotTable row not found by ID = %s", tostring(slot_id))
  end
  return config
end

function s_CSM_PDD_EquipmentData:GetEquipmentLevel(equipment_tid)
  local equip_cfg = self:GetMainEquipmentPublicConfig(equipment_tid, true)
  if nil == equip_cfg then
    equip_cfg = self:GetSubEquipmentConfig(equipment_tid)
  end
  if nil == equip_cfg then
    _SP.Logger.LogWarn("s_CSM_PDD_EquipmentData:GetEquipmentLevel: Equipment config not found by ID = %s", tostring(equipment_tid))
    return nil
  end
  return equip_cfg.EquipmentLevel
end

function s_CSM_PDD_EquipmentData:GetEquipmentSlotID(equipment_tid)
  local sub_equip_cfg = self:GetSubEquipmentConfig(equipment_tid, true)
  if nil ~= sub_equip_cfg then
    local slot = sub_equip_cfg.Slot
    if type(slot) == "number" then
      return slot
    else
      _SP.Logger.LogWarn("s_CSM_PDD_EquipmentData:GetEquipmentSlotID: Invalid P_SubEquipmentTable column Slot = %s by ID = %s", tostring(slot), tostring(equipment_tid))
      return nil
    end
  end
  local main_equip_cfg = self:GetMainEquipmentPublicConfig(equipment_tid, true)
  if nil == main_equip_cfg then
    _SP.Logger.LogWarn("s_CSM_PDD_EquipmentData:GetEquipmentSlotID: Equipment config not found by ID = %s", tostring(equipment_tid))
    return nil
  end
  local slot = self:GetMainEquipmentSlot()
  if type(slot) == "number" then
    return slot
  else
    _SP.Logger.LogWarn("s_CSM_PDD_EquipmentData:GetEquipmentSlotID: MainEquipmentSlot not found in P_EquipmentConstConfig")
    return nil
  end
end

function s_CSM_PDD_EquipmentData:GetMainEquipmentAffixID(equipment_tid)
  local main_equip_cfg = self:GetMainEquipmentPublicConfig(equipment_tid)
  return nil ~= main_equip_cfg and main_equip_cfg.AffixID or nil
end

function s_CSM_PDD_EquipmentData:GetMainEquipmentAffixDesc(equipment_tid, try)
  local main_equip_cfg = self:GetMainEquipmentClientConfig(equipment_tid, try)
  if nil == main_equip_cfg or type(main_equip_cfg.AffixDesc) ~= "number" then
    return nil
  end
  local desc = _SP.MultiLanguageManager:GetLanguageTransData(main_equip_cfg.AffixDesc)
  local params = main_equip_cfg.AffixDescParams
  if type(params) == "table" and #params > 0 then
    return _SP.LocalizeUtil.FormatText(desc, table.unpack(params))
  end
  return desc
end

function s_CSM_PDD_EquipmentData:GetSubEquipmentSuitEffectDesc(suit_tid, index, try)
  local suit_cfg_client = self:GetSubEquipmentSuitClientConfig(suit_tid, try)
  if nil == suit_cfg_client or type(suit_cfg_client.Desc) ~= "table" then
    return nil
  end
  local trans_index = suit_cfg_client.Desc[index]
  if type(trans_index) ~= "number" then
    return nil
  end
  local desc = _SP.MultiLanguageManager:GetLanguageTransData(trans_index)
  local params_string = "table" == type(suit_cfg_client.DescParams) and suit_cfg_client.DescParams[index] or nil
  if type(params_string) == "string" and "" ~= params_string then
    local params = _SP.SPUtil.split(params_string, "$", true)
    if type(params) == "table" and #params > 0 then
      return _SP.LocalizeUtil.FormatText(desc, table.unpack(params))
    end
  end
  return desc
end

function s_CSM_PDD_EquipmentData:GetSubEquipmentSuitID(equipment_tid)
  local sub_equip_cfg = self:GetSubEquipmentConfig(equipment_tid)
  return nil ~= sub_equip_cfg and sub_equip_cfg.SuitID or nil
end

function s_CSM_PDD_EquipmentData:GetSuitEquipmentIDList(suit_tid, out_equipment_tid_list, try)
  local P_SubEquipmentTable = self:GetSubEquipmentTable(try)
  if nil == P_SubEquipmentTable then
    return out_equipment_tid_list or {}
  end
  if type(out_equipment_tid_list) ~= "table" then
    out_equipment_tid_list = {}
  end
  for _, row in pairs(P_SubEquipmentTable) do
    if row.SuitID == suit_tid then
      out_equipment_tid_list[#out_equipment_tid_list + 1] = row.ID
    end
  end
  return out_equipment_tid_list
end

function s_CSM_PDD_EquipmentData:GetSubEquipmentAttributeGroupConfig(equipment_tid)
  local sub_equip_cfg = self:GetSubEquipmentConfig(equipment_tid)
  return nil ~= sub_equip_cfg and self:GetSubEquipmentAttrGroupConfig(sub_equip_cfg.AttributeGroupID) or nil
end

function s_CSM_PDD_EquipmentData:GetConstNumber(key)
  local value = self._const_number_cache[key]
  if nil ~= value then
    return value
  end
  local value_str = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.P_EquipmentConstConfig, key)
  value = tonumber(value_str)
  if nil ~= value then
    self._const_number_cache[key] = value
  else
    _SP.Logger.LogCfgError("P_EquipmentConstConfig", key, nil, "s_CSM_PDD_EquipmentData:GetConstNumber: P_EquipmentConstConfig %s = \"%s\" is invalid number !", tostring(key), tostring(value_str))
  end
  return value
end

function s_CSM_PDD_EquipmentData:GetEquipmentSlotMax()
  return self:GetConstNumber("EquipmentSlotMax")
end

function s_CSM_PDD_EquipmentData:GetMainEquipmentSlot()
  return self:GetConstNumber("MainEquipmentSlot")
end

function s_CSM_PDD_EquipmentData:GetMainEquipmentRefineCostCountMax()
  return self:GetConstNumber("MainEquipmentRefineCostCountMax")
end

function s_CSM_PDD_EquipmentData:GetMainEquipmentRefineCostItemID()
  return self:GetConstNumber("MainEquipmentRefineCostItemID")
end

function s_CSM_PDD_EquipmentData:GetMainEquipmentRefineCostMoneyType()
  return self:GetConstNumber("MainEquipmentRefineCostMoneyType")
end

function s_CSM_PDD_EquipmentData:GetMainEquipmentRefineCostMoneyCount()
  return self:GetConstNumber("MainEquipmentRefineCostMoneyCount")
end

function s_CSM_PDD_EquipmentData:GetMainEquipmentRefineLevelMin()
  return 0
end

function s_CSM_PDD_EquipmentData:GetMainEquipmentRefineLevelMax()
  return self:GetConstNumber("MainEquipmentRefineLevelMax")
end

function s_CSM_PDD_EquipmentData:GetMainEquipmentEnchantCostItemID()
  return self:GetConstNumber("MainEquipmentEnchantCostItemID")
end

function s_CSM_PDD_EquipmentData:GetMainEquipmentEnchantCostItemCount()
  return self:GetConstNumber("MainEquipmentEnchantCostItemCount")
end

function s_CSM_PDD_EquipmentData:GetMainEquipmentEnchantRecycleRate()
  return self:GetConstNumber("MainEquipmentEnchantRecycleRate")
end

function s_CSM_PDD_EquipmentData:GetMainEquipmentEnchantSubsistenceAllowance()
  return self:GetConstNumber("MainEquipmentEnchantSubsistenceAllowance")
end

function s_CSM_PDD_EquipmentData:GetMainEquipmentEnchantSlotCountMax()
  return self:GetConstNumber("MainEquipmentEnchantSlotCountMax")
end

function s_CSM_PDD_EquipmentData:GetMainEquipmentEnchantCostMoneyType()
  return self:GetConstNumber("MainEquipmentEnchantCostMoneyType")
end

function s_CSM_PDD_EquipmentData:GetMainEquipmentEnchantCostMoneyCount()
  return self:GetConstNumber("MainEquipmentEnchantCostMoneyCount")
end

function s_CSM_PDD_EquipmentData:GetMainEquipmentDecomposeItemID()
  return self:GetConstNumber("MainEquipmentDecomposeItemID")
end

function s_CSM_PDD_EquipmentData:GetSubEquipmentDecomposeItemID()
  return self:GetConstNumber("SubEquipmentDecomposeItemID")
end

function s_CSM_PDD_EquipmentData:GetMainAttributeCountMax()
  return self:GetConstNumber("MainAttributeCountMax")
end

function s_CSM_PDD_EquipmentData:GetSubAttributeCountMax()
  return self:GetConstNumber("SubAttributeCountMax")
end

function s_CSM_PDD_EquipmentData:GetSubEquipmentRefineCostCountMax()
  return self:GetConstNumber("SubEquipmentRefineCostCountMax")
end

function s_CSM_PDD_EquipmentData:GetSubEquipmentRefineCostItemID()
  return self:GetConstNumber("SubEquipmentRefineCostItemID")
end

function s_CSM_PDD_EquipmentData:GetSubEquipmentRefineCostMoneyType()
  return self:GetConstNumber("SubEquipmentRefineCostMoneyType")
end

function s_CSM_PDD_EquipmentData:GetSubEquipmentRefineCostMoneyCount()
  return self:GetConstNumber("SubEquipmentRefineCostMoneyCount")
end

function s_CSM_PDD_EquipmentData:GetSubEquipmentRefineLevelMax()
  return self:GetConstNumber("SubEquipmentRefineLevelMax")
end

function s_CSM_PDD_EquipmentData:GetEquipmentData(equipment_uid, try)
  local equipment_data = self:_RawGetEquipmentData(equipment_uid, try)
  return nil ~= equipment_data and equipment_data:Const() or nil
end

function s_CSM_PDD_EquipmentData:HasEquipmentData(equipment_uid)
  return self:_RawGetEquipmentData(equipment_uid, true) ~= nil
end

function s_CSM_PDD_EquipmentData:GetEquipmentEnchantOccupiedCount(equipment_uid)
  local equipment_data = self:_RawGetEquipmentData(equipment_uid)
  return nil ~= equipment_data and equipment_data:GetEnchantOccupiedCount() or 0
end

function s_CSM_PDD_EquipmentData:IsEquipmentEnchantFull(equipment_uid)
  local equipment_data = self:_RawGetEquipmentData(equipment_uid)
  return nil ~= equipment_data and equipment_data:IsEnchantFull() or false
end

function s_CSM_PDD_EquipmentData:GetEquipmentDataList(out_equipment_data_list)
  if type(out_equipment_data_list) ~= "table" then
    out_equipment_data_list = {}
  end
  for _, equipment_data in pairs(self._equipment_data_map) do
    out_equipment_data_list[#out_equipment_data_list + 1] = equipment_data:Const()
  end
  return out_equipment_data_list
end

function s_CSM_PDD_EquipmentData:GetEquipmentItemData(equipment_uid)
  return self._equipment_item_data_map[equipment_uid]
end

function s_CSM_PDD_EquipmentData:GetAllEquipmentItemDataMap()
  return _SP.SPUtil.MakeConst(self._equipment_item_data_map)
end

function s_CSM_PDD_EquipmentData:GetAllEquipmentItemDataList(out_equipment_item_data_list)
  if type(out_equipment_item_data_list) ~= "table" then
    out_equipment_item_data_list = {}
  end
  for _, equipment_item_data in pairs(self._equipment_item_data_map) do
    out_equipment_item_data_list[#out_equipment_item_data_list + 1] = equipment_item_data
  end
  return out_equipment_item_data_list
end

function s_CSM_PDD_EquipmentData:GetCharacterEquipmentData(character_inst_id, query_only)
  local character_equipment_data = self:_RawGetCharacterEquipmentData(character_inst_id, query_only)
  return nil ~= character_equipment_data and character_equipment_data:Const() or nil
end

function s_CSM_PDD_EquipmentData:GetCharacterEquipmentAttributeMap(character_inst_id, specify_attribute_map, out_attribute_map)
  if type(out_attribute_map) ~= "table" then
    out_attribute_map = {}
  end
  local character_equipment_data = self:_RawGetCharacterEquipmentData(character_inst_id)
  if nil == character_equipment_data then
    return out_attribute_map
  end
  return character_equipment_data:GetAttributeBriefDataMap(out_attribute_map, specify_attribute_map)
end

function s_CSM_PDD_EquipmentData:GetCharacterEquipmentAttributeDataMap(character_inst_id, specify_attribute_map, out_attribute_map)
  if type(out_attribute_map) ~= "table" then
    out_attribute_map = {}
  end
  local character_equipment_data = self:_RawGetCharacterEquipmentData(character_inst_id)
  if nil == character_equipment_data then
    return out_attribute_map
  end
  return character_equipment_data:GetAttributeDataMap(self._outside_attribute_system:GetCharacterOutsideAttributeDataMap(character_inst_id), out_attribute_map, specify_attribute_map)
end

function s_CSM_PDD_EquipmentData:GetCharacterEquipmentAttributeDisplayList(character_inst_id, specify_attribute_map)
  local attribute_data_map = self:GetCharacterEquipmentAttributeDataMap(character_inst_id, specify_attribute_map, self.ParentSubModule:BorrowTempTable())
  if nil ~= specify_attribute_map then
    for attr_enum, _ in pairs(specify_attribute_map) do
      if nil == attribute_data_map[attr_enum] then
        attribute_data_map[attr_enum] = self._outside_attribute_system:BuildAttributeData(attr_enum)
      end
    end
  end
  local display_data_list = self.ParentSubModule.OutsideAttribute.Utility:BuildAttributeDisplayDataList(attribute_data_map, _SP.DataManager.DataEnumTypeConfig.OutsideAttributeDisplayEntry.CharacterEquipment)
  for _, display_data in pairs(display_data_list) do
    display_data.Value = display_data.ExtraValue or display_data.BaseValue
  end
  self.ParentSubModule:ReturnTempTable(attribute_data_map)
  return display_data_list
end

function s_CSM_PDD_EquipmentData:GetEquipmentSuitDisplayData(suit_tid)
  local suit_cfg_public = self:GetSubEquipmentSuitPublicConfig(suit_tid)
  if nil == suit_cfg_public then
    return nil
  end
  if type(suit_cfg_public.PieceCount) ~= "table" or #suit_cfg_public.PieceCount < 1 then
    _SP.Logger.LogWarn("s_CSM_PDD_EquipmentData:GetEquipmentSuitDisplayData: P_SubEquipmentSuitTable column PieceCount is empty in row with ID = %s", tostring(suit_tid))
    return nil
  end
  if "table" ~= type(suit_cfg_public.AffixID) or #suit_cfg_public.AffixID < 1 then
    _SP.Logger.LogWarn("s_CSM_PDD_EquipmentData:GetEquipmentSuitDisplayData: P_SubEquipmentSuitTable column AffixID is empty in row with ID = %s", tostring(suit_tid))
    return nil
  end
  if #suit_cfg_public.PieceCount ~= #suit_cfg_public.AffixID then
    _SP.Logger.LogWarn("s_CSM_PDD_EquipmentData:GetEquipmentSuitDisplayData: P_SubEquipmentSuitTable column PieceCount and AffixID not match in row with ID = %s", tostring(suit_tid))
  end
  local suit_cfg_client = self:GetSubEquipmentSuitClientConfig(suit_tid)
  if nil == suit_cfg_client then
    return nil
  end
  if type(suit_cfg_client.Name) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_EquipmentData:GetEquipmentSuitDisplayData: C_EquipmentSuitTable column Name is empty in row with ID = %s", tostring(suit_tid))
  end
  if type(suit_cfg_client.Icon) ~= "string" then
    _SP.Logger.LogWarn("s_CSM_PDD_EquipmentData:GetEquipmentSuitDisplayData: C_EquipmentSuitTable column Icon is empty in row with ID = %s", tostring(suit_tid))
  end
  if "table" ~= type(suit_cfg_client.Desc) then
    _SP.Logger.LogWarn("s_CSM_PDD_EquipmentData:GetEquipmentSuitDisplayData: C_EquipmentSuitTable column Desc is empty in row with ID = %s", tostring(suit_tid))
    return nil
  end
  local suit_effect_count = math.min(#suit_cfg_public.PieceCount, #suit_cfg_public.AffixID)
  if #suit_cfg_client.Desc ~= suit_effect_count then
    suit_effect_count = math.min(#suit_cfg_client.Desc, suit_effect_count)
    _SP.Logger.LogWarn("s_CSM_PDD_EquipmentData:GetEquipmentSuitDisplayData: C_EquipmentSuitTable column Desc not match effect count %s in row with ID = %s", tostring(suit_effect_count), tostring(suit_tid))
  end
  local suit_display_data = {
    id = suit_tid,
    name = _SP.MultiLanguageManager:GetLanguageTransData(suit_cfg_client.Name),
    icon = suit_cfg_client.Icon or "",
    display_group = _SP.DataManager.DataEnumTypeConfig.EquipmentDisplayGroup.GroupA,
    effect_list = {}
  }
  for index = 1, suit_effect_count do
    local suit_effect_display_data = {
      piece_count = suit_cfg_public.PieceCount[index],
      affix_id = suit_cfg_public.AffixID[index],
      desc = self:GetSubEquipmentSuitEffectDesc(suit_tid, index, true),
      is_active = false
    }
    suit_display_data.effect_list[#suit_display_data.effect_list + 1] = suit_effect_display_data
  end
  return suit_display_data
end

function s_CSM_PDD_EquipmentData.CharacterEquipmentSuitDisplayDataSorter(left, right)
  if left.display_group ~= right.display_group then
    return left.display_group < right.display_group
  end
  return left.id < right.id
end

function s_CSM_PDD_EquipmentData:GetCharacterEquipmentSuitDisplayDataList(character_inst_id, out_data_list, active_only)
  if type(out_data_list) ~= "table" then
    out_data_list = {}
  end
  local character_equipment_data = self:_RawGetCharacterEquipmentData(character_inst_id)
  if nil == character_equipment_data then
    return out_data_list
  end
  for _, suit_data in ipairs(character_equipment_data.SuitList) do
    if not active_only or suit_data:IsActive() then
      local suit_display_data = self:GetEquipmentSuitDisplayData(suit_data.TID)
      if nil ~= suit_display_data then
        for index = 1, #suit_display_data.effect_list do
          suit_display_data.effect_list[index].is_active = suit_data:IsActive(index)
        end
        out_data_list[#out_data_list + 1] = suit_display_data
      end
    end
  end
  table.sort(out_data_list, s_CSM_PDD_EquipmentData.CharacterEquipmentSuitDisplayDataSorter)
  return out_data_list
end

function s_CSM_PDD_EquipmentData:CollectCharacterEquipmentSuitAffixIDList(character_inst_id, out_affix_id_list, active_only)
  if type(out_affix_id_list) ~= "table" then
    out_affix_id_list = {}
  end
  local character_equipment_data = self:_RawGetCharacterEquipmentData(character_inst_id)
  if nil == character_equipment_data then
    return out_affix_id_list
  end
  return character_equipment_data:CollectSuitAffixID(out_affix_id_list, active_only)
end

function s_CSM_PDD_EquipmentData:IsMainEquipmentRefineFunctionUnlocked()
  local system_function_type = _SP.SystemFunctionController.Config.SystemFunctionType.CharacterEquipmentRefine
  return _SP.SystemFunctionController:IsSystemFunctionUnlock(system_function_type) and _SP.SystemFunctionController:IsSystemFunctionEnable(system_function_type)
end

function s_CSM_PDD_EquipmentData:IsSubEquipmentRefineFunctionUnlocked()
  local system_function_type = _SP.SystemFunctionController.Config.SystemFunctionType.CharacterSubEquipmentRefine
  return _SP.SystemFunctionController:IsSystemFunctionUnlock(system_function_type) and _SP.SystemFunctionController:IsSystemFunctionEnable(system_function_type)
end

function s_CSM_PDD_EquipmentData:GetEquipmentAutoMatchRefineMaterial(equipment_uid, out_cost_equipment_data_list)
  local equipment_data = self:_RawGetEquipmentData(equipment_uid)
  if nil == equipment_data then
    return nil
  end
  if #equipment_data.SubAttributes < 1 then
    return nil
  end
  local refine_level_max = self:GetMainEquipmentRefineLevelMax()
  if nil == refine_level_max then
    return nil
  end
  local cost_count_max = 0
  for index = 1, #equipment_data.SubAttributes do
    cost_count_max = cost_count_max + math.max(refine_level_max - equipment_data:GetRefineLevel(index), 0)
  end
  cost_count_max = math.min(cost_count_max, self:GetMainEquipmentRefineCostCountMax() or 0)
  if cost_count_max < 1 then
    return nil
  end
  if nil ~= out_cost_equipment_data_list and cost_count_max <= #out_cost_equipment_data_list then
    return out_cost_equipment_data_list
  end
  local existing_cost_equipment_data_map = self.ParentSubModule:BorrowTempTable()
  if nil ~= out_cost_equipment_data_list then
    for _, equipment_data in ipairs(out_cost_equipment_data_list) do
      existing_cost_equipment_data_map[equipment_data.UID] = equipment_data
    end
  end
  local candidate_list = self.ParentSubModule:BorrowTempTable()
  for _, cost_equipment_data in pairs(self._equipment_data_map) do
    if not existing_cost_equipment_data_map[cost_equipment_data.UID] and cost_equipment_data:CanBeRefineMaterial(equipment_data, true) then
      candidate_list[#candidate_list + 1] = cost_equipment_data
    end
  end
  if #candidate_list > 0 then
    if nil == out_cost_equipment_data_list then
      out_cost_equipment_data_list = {}
    end
    table.sort(candidate_list, function(left, right)
      return left.UID < right.UID
    end)
    for _, cost_equipment_data in ipairs(candidate_list) do
      out_cost_equipment_data_list[#out_cost_equipment_data_list + 1] = cost_equipment_data
      if cost_count_max <= #out_cost_equipment_data_list then
        break
      end
    end
  end
  self.ParentSubModule:ReturnTempTable(existing_cost_equipment_data_map)
  self.ParentSubModule:ReturnTempTable(candidate_list)
  return out_cost_equipment_data_list
end

function s_CSM_PDD_EquipmentData:IsMainEquipmentEnchantFunctionUnlocked()
  local system_function_type = _SP.SystemFunctionController.Config.SystemFunctionType.CharacterEquipmentEnchant
  return _SP.SystemFunctionController:IsSystemFunctionUnlock(system_function_type) and _SP.SystemFunctionController:IsSystemFunctionEnable(system_function_type)
end

function s_CSM_PDD_EquipmentData:GetDecomposePreview(equipment_data_list, out_item_id_count_list)
  if type(out_item_id_count_list) ~= "table" then
    out_item_id_count_list = {}
  end
  local money_count = 0
  local out_item_id_count_map = self.ParentSubModule:BorrowTempTable()
  for _, equipment_data in pairs(equipment_data_list) do
    local equipment_tid = equipment_data.TID
    if nil ~= equipment_tid then
      local equip_cfg = self:GetMainEquipmentPublicConfig(equipment_tid, true)
      if nil == equip_cfg then
        equip_cfg = self:GetSubEquipmentConfig(equipment_tid)
      end
      if nil == equip_cfg then
        _SP.Logger.LogWarn("s_CSM_PDD_EquipmentData:GetDecomposePreview: Equipment config not found by ID = %s", tostring(equipment_tid))
      else
        local decompose_items = equip_cfg.DecomposeItems
        if nil == decompose_items then
          _SP.Logger.LogWarn("s_CSM_PDD_EquipmentData:GetDecomposePreview: Decompose items config not found by ID = %s", tostring(equipment_tid))
        else
          local TotalRefineLevel = math.max(equipment_data:GetTotalRefineLevel(), 0)
          for _, decompose_item in pairs(decompose_items) do
            local SplitStrings = _SP.SPUtil.split(decompose_item, "=")
            if #SplitStrings >= 2 then
              local item_id = tonumber(SplitStrings[1])
              local count = tonumber(SplitStrings[2])
              count = count * (TotalRefineLevel + 1)
              if nil ~= item_id and nil ~= count then
                out_item_id_count_map[item_id] = (out_item_id_count_map[item_id] or 0) + count
              end
            end
          end
        end
        if equipment_data.IsMainEquipment then
          local recycle_rate = self:GetMainEquipmentEnchantRecycleRate() or 0
          local recycle_item_count = self:GetMainEquipmentEnchantCostItemCount() or 0
          local recycle_count = math.ceil((equipment_data.TotalEnchantCount or 0) * recycle_item_count * recycle_rate * 1.0E-4)
          if recycle_count > 0 then
            local recycle_item_id = self:GetMainEquipmentEnchantCostItemID()
            out_item_id_count_map[recycle_item_id] = (out_item_id_count_map[recycle_item_id] or 0) + recycle_count
          end
        end
      end
    end
  end
  for item_id, count in pairs(out_item_id_count_map) do
    out_item_id_count_list[#out_item_id_count_list + 1] = {item_id = item_id, count = count}
  end
  self.ParentSubModule:ReturnTempTable(out_item_id_count_map)
  return out_item_id_count_list, money_count
end

function s_CSM_PDD_EquipmentData:GetFilterContext()
  return self._filter_context
end

function s_CSM_PDD_EquipmentData:SetFilterContext(filter_context)
  self._filter_context = filter_context
end

function s_CSM_PDD_EquipmentData.FilterFunction(equipment_data)
  if nil == equipment_data then
    return false
  end
  local self = s_CSM_PDD_EquipmentData.Instance
  local context = self._filter_context
  if nil == context then
    return true
  end
  if nil ~= context.is_lock and context.is_lock ~= equipment_data.LockState then
    return false
  end
  if nil ~= context.has_owner and context.has_owner ~= (0 ~= equipment_data.OwnerUID) then
    return false
  end
  if nil ~= context.suit_id_list and #context.suit_id_list > 0 and not equipment_data.IsMainEquipment then
    local found = false
    for _, suit_id in ipairs(context.suit_id_list) do
      if suit_id == equipment_data.SuitTID then
        found = true
        break
      end
    end
    if not found then
      return false
    end
  end
  if nil ~= context.rare_list and #context.rare_list > 0 then
    local found = false
    for _, rare in ipairs(context.rare_list) do
      if rare == equipment_data.Rare then
        found = true
        break
      end
    end
    if not found then
      return false
    end
  end
  if nil ~= context.main_attribute_list and #context.main_attribute_list > 0 then
    local found = false
    for _, attr_name in ipairs(context.main_attribute_list) do
      if equipment_data:HasMainAttribute(attr_name) then
        found = true
        break
      end
    end
    if not found then
      return false
    end
  end
  if nil ~= context.sub_attribute_list and #context.sub_attribute_list > 0 then
    local found_count_required = 1
    if not context.sub_attribute_exclude and nil ~= context.sub_attribute_include_count then
      found_count_required = math.min(context.sub_attribute_include_count, #context.sub_attribute_list)
    end
    local found_count = 0
    for _, attr_name in ipairs(context.sub_attribute_list) do
      if equipment_data:HasSubAttribute(attr_name) then
        found_count = found_count + 1
      end
    end
    if found_count_required <= found_count == not not context.sub_attribute_exclude then
      return false
    end
  end
  if context.enchant_affix_none == true and equipment_data:HasAnyEnchant() then
    return false
  end
  return true
end

function s_CSM_PDD_EquipmentData:FilterEquipmentData(filter_context, in_equipment_data_list, out_equipment_data_list)
  if type(in_equipment_data_list) ~= "table" or #in_equipment_data_list < 1 then
    return in_equipment_data_list
  end
  self:SetFilterContext(filter_context)
  if type(out_equipment_data_list) ~= "table" then
    out_equipment_data_list = {}
  end
  for _, equipment_data in ipairs(in_equipment_data_list) do
    if s_CSM_PDD_EquipmentData.FilterFunction(equipment_data) then
      out_equipment_data_list[#out_equipment_data_list + 1] = equipment_data
    end
  end
  return out_equipment_data_list
end

function s_CSM_PDD_EquipmentData:GetSorterContext()
  return self._sorter_context
end

function s_CSM_PDD_EquipmentData:SetSorterContext(sorter_context)
  self._sorter_context = sorter_context
end

function s_CSM_PDD_EquipmentData.SorterFunction(equipment_data_left, equipment_data_right)
  local self = s_CSM_PDD_EquipmentData.Instance
  local context = self._sorter_context
  if context.character_inst_id ~= nil then
    if equipment_data_left.OwnerUID ~= equipment_data_right.OwnerUID and (equipment_data_left.OwnerUID == context.character_inst_id or equipment_data_right.OwnerUID == context.character_inst_id) then
      return equipment_data_left.OwnerUID == context.character_inst_id
    end
    if equipment_data_left.Level ~= equipment_data_right.Level then
      local level = self.ParentSubModule:GetCharacterLevel(context.character_inst_id)
      local equippable_left = level >= equipment_data_left.Level
      local equippable_right = level >= equipment_data_right.Level
      if equippable_left ~= equippable_right then
        return equippable_left
      end
    end
  end
  local different, order = self:_CompareFieldBySortType(equipment_data_left, equipment_data_right, context.sort_type, context.sort_order)
  if different then
    return order
  end
  local EquipmentSortType = _SP.DataManager.DataEnumTypeConfig.EquipmentSortType
  if EquipmentSortType.Rare ~= context.sort_type then
    different, order = self:_CompareFieldBySortType(equipment_data_left, equipment_data_right, EquipmentSortType.Rare, context.sort_order)
    if different then
      return order
    end
  end
  if EquipmentSortType.Level ~= context.sort_type then
    different, order = self:_CompareFieldBySortType(equipment_data_left, equipment_data_right, EquipmentSortType.Level, context.sort_order)
    if different then
      return order
    end
  end
  if equipment_data_left.TID ~= equipment_data_right.TID then
    if _SP.DataManager.DataEnumTypeConfig.EquipmentSortOrder.Ascending == context.sort_order then
      return equipment_data_left.TID < equipment_data_right.TID
    else
      return equipment_data_left.TID > equipment_data_right.TID
    end
  end
  if EquipmentSortType.GainTimestamp ~= context.sort_type then
    different, order = self:_CompareFieldBySortType(equipment_data_left, equipment_data_right, EquipmentSortType.GainTimestamp, context.sort_order)
    if different then
      return order
    end
  end
  if _SP.DataManager.DataEnumTypeConfig.EquipmentSortOrder.Ascending == context.sort_order then
    return equipment_data_left.UID < equipment_data_right.UID
  else
    return equipment_data_left.UID > equipment_data_right.UID
  end
  return false
end

function s_CSM_PDD_EquipmentData:SortEquipmentData(sorter_context, equipment_data_list)
  self:SetSorterContext(sorter_context)
  table.sort(equipment_data_list, s_CSM_PDD_EquipmentData.SorterFunction)
end

function s_CSM_PDD_EquipmentData:CollectCharacterEquipmentAffixIDList(character_inst_id, out_affix_id_list)
  if type(out_affix_id_list) ~= "table" then
    out_affix_id_list = {}
  end
  local character_equipment_data = self:_RawGetCharacterEquipmentData(character_inst_id)
  if nil == character_equipment_data then
    return out_affix_id_list
  end
  local main_equip_slot = self:GetMainEquipmentSlot()
  if nil ~= main_equip_slot then
    local main_equipment_data = character_equipment_data:GetEquipmentInSlot(main_equip_slot)
    if nil ~= main_equipment_data and nil ~= main_equipment_data.AffixID and main_equipment_data.AffixID > 0 and nil == _SP.FindValueKeyInTbl(out_affix_id_list, main_equipment_data.AffixID) then
      out_affix_id_list[#out_affix_id_list + 1] = main_equipment_data.AffixID
    end
  end
  return character_equipment_data:CollectSuitAffixID(out_affix_id_list, true)
end

function s_CSM_PDD_EquipmentData:AddTempCharacterEquipmentData(inst_id, equip_info_map)
  local character_equipment_data = self.CharacterEquipmentDataClass.New(inst_id)
  self._character_equipment_map[inst_id] = character_equipment_data
  for _, equip_info in pairs(equip_info_map) do
    self._temp_uid_counter = self._temp_uid_counter - 1
    local temp_equip_info = _SP.CopyTable(equip_info, {})
    temp_equip_info.uid = self._temp_uid_counter
    local equipment_data = self.EquipmentDataClass.NewFromProtocol(temp_equip_info)
    if nil ~= equipment_data then
      self._temp_equipment_data_map[self._temp_uid_counter] = equipment_data
      character_equipment_data:Wear(equipment_data)
    end
  end
  self:_RefreshCharacterEquipmentAttribute(inst_id)
end

function s_CSM_PDD_EquipmentData:UpdateTempCharacterEquipmentData(inst_id, equip_info_map)
  self:RemoveTempCharacterEquipmentData(inst_id)
  self:AddTempCharacterEquipmentData(inst_id, equip_info_map)
end

function s_CSM_PDD_EquipmentData:RemoveTempCharacterEquipmentData(inst_id)
  local character_equipment_data = self:_RawGetCharacterEquipmentData(inst_id, true)
  if nil == character_equipment_data then
    return
  end
  self._character_equipment_map[inst_id] = nil
  for _, equipment_data in pairs(character_equipment_data.EquipmentDataMap) do
    self._temp_equipment_data_map[equipment_data.UID] = nil
  end
  self:_RefreshCharacterEquipmentAttribute(inst_id)
end

function s_CSM_PDD_EquipmentData:BroadcastEquipmentDataChanged(inst_id)
  self._equipment_data_changed_delegate:Broadcast(inst_id)
end

function s_CSM_PDD_EquipmentData:RegisterEquipmentDataChangedDelegate(lua_object, callback, ...)
  return self._equipment_data_changed_delegate:Register(lua_object, callback, ...)
end

function s_CSM_PDD_EquipmentData:UnRegisterEquipmentDataChangedDelegate(bind_id)
  self._equipment_data_changed_delegate:UnRegister(bind_id)
end

function s_CSM_PDD_EquipmentData:RegisterAddDelegate(lua_object, callback, ...)
  return self._data_add_delegate:Register(lua_object, callback, ...)
end

function s_CSM_PDD_EquipmentData:UnRegisterAddDelegate(bind_id)
  self._data_add_delegate:UnRegister(bind_id)
end

function s_CSM_PDD_EquipmentData:RegisterRemoveDelegate(lua_object, callback, ...)
  return self._data_remove_delegate:Register(lua_object, callback, ...)
end

function s_CSM_PDD_EquipmentData:UnRegisterRemoveDelegate(bind_id)
  self._data_remove_delegate:UnRegister(bind_id)
end

function s_CSM_PDD_EquipmentData:RegisterEquipmentItemDataAddDelegate(lua_object, callback, ...)
  return self._item_data_add_delegate:Register(lua_object, callback, ...)
end

function s_CSM_PDD_EquipmentData:UnRegisterEquipmentItemDataAddDelegate(bind_id)
  self._item_data_add_delegate:UnRegister(bind_id)
end

function s_CSM_PDD_EquipmentData:RegisterEquipmentItemDataRemoveDelegate(lua_object, callback, ...)
  return self._item_data_remove_delegate:Register(lua_object, callback, ...)
end

function s_CSM_PDD_EquipmentData:UnRegisterEquipmentItemDataRemoveDelegate(bind_id)
  self._item_data_remove_delegate:UnRegister(bind_id)
end

function s_CSM_PDD_EquipmentData:RegisterWearDelegate(lua_object, callback, ...)
  return self._wear_delegate:Register(lua_object, callback, ...)
end

function s_CSM_PDD_EquipmentData:UnRegisterWearDelegate(bind_id)
  self._wear_delegate:UnRegister(bind_id)
end

function s_CSM_PDD_EquipmentData:RegisterUnWearDelegate(lua_object, callback, ...)
  return self._unwear_delegate:Register(lua_object, callback, ...)
end

function s_CSM_PDD_EquipmentData:UnRegisterUnWearDelegate(bind_id)
  self._unwear_delegate:UnRegister(bind_id)
end

function s_CSM_PDD_EquipmentData:RegisterLockDelegate(lua_object, callback, ...)
  return self._lock_delegate:Register(lua_object, callback, ...)
end

function s_CSM_PDD_EquipmentData:UnRegisterLockDelegate(bind_id)
  self._lock_delegate:UnRegister(bind_id)
end

function s_CSM_PDD_EquipmentData:RegisterRefineDelegate(lua_object, callback, ...)
  return self._refine_delegate:Register(lua_object, callback, ...)
end

function s_CSM_PDD_EquipmentData:UnRegisterRefineDelegate(bind_id)
  self._refine_delegate:UnRegister(bind_id)
end

function s_CSM_PDD_EquipmentData:RegisterEnchantDelegate(lua_object, callback, ...)
  return self._enchant_delegate:Register(lua_object, callback, ...)
end

function s_CSM_PDD_EquipmentData:UnRegisterEnchantDelegate(bind_id)
  self._enchant_delegate:UnRegister(bind_id)
end

function s_CSM_PDD_EquipmentData:RegisterEnchantConfirmDelegate(lua_object, callback, ...)
  return self._enchant_confirm_delegate:Register(lua_object, callback, ...)
end

function s_CSM_PDD_EquipmentData:UnRegisterEnchantConfirmDelegate(bind_id)
  self._enchant_confirm_delegate:UnRegister(bind_id)
end

return s_CSM_PDD_EquipmentData
