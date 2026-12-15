local s_UINT_FNW_EquipmentData = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_UINT_FNW_EquipmentData:OnConstruct()
  self._uid_counter = 0
  self._equipment_data_list = {}
  self._enchant_current_count_map = {}
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_EQUIPMENT_DATA.cmd, self, self.FakeResponse_Data)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_EQUIPMENT_WEAR.cmd, self, self.FakeResponse_Wear)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_EQUIPMENT_UNWEAR.cmd, self, self.FakeResponse_UnWear)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_EQUIPMENT_LOCK.cmd, self, self.FakeResponse_Lock)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_EQUIPMENT_REFINE_RSP.cmd, self, self.FakeResponse_Refine)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_EQUIPMENT_ENCHANT_RSP.cmd, self, self.FakeResponse_Enchant)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_EQUIPMENT_ENCHANT_CONFIRM_RSP.cmd, self, self.FakeResponse_EnchantConfirm)
end

function s_UINT_FNW_EquipmentData:OnInitializeNetworkData(waiting_list)
  local OutsideAttributeModule = self:GetOtherSubModule("OutsideAttribute")
  if nil ~= OutsideAttributeModule then
    self.OutsideAttributeUtilitySystem = OutsideAttributeModule:GetSubModuleSystem("Utility")
  end
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if nil ~= PlayerDetailDataModule then
    self.EquipmentDataSystem = PlayerDetailDataModule:GetSubModuleSystem("EquipmentData")
  end
  if nil ~= self.EquipmentDataSystem then
    local P_MainEquipmentTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_MainEquipmentTable)
    if nil ~= P_MainEquipmentTable then
      for _, row in pairs(P_MainEquipmentTable) do
        for _ = 1, 10 do
          self._equipment_data_list[#self._equipment_data_list + 1] = self:_BuildCmdEquipmentData(row.ID, true)
        end
      end
    end
    local P_SubEquipmentTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_SubEquipmentTable)
    if nil ~= P_SubEquipmentTable then
      for _, row in pairs(P_SubEquipmentTable) do
        self._equipment_data_list[#self._equipment_data_list + 1] = self:_BuildCmdEquipmentData(row.ID, false)
      end
    end
    local callback = rawget(self.EquipmentDataSystem, "_Response_Data")
    if type(callback) == "function" then
      self:FakeResponse_Data(self.EquipmentDataSystem, callback)
    else
      _SP.Logger.LogWarn("s_UINT_FNW_EquipmentData:OnInitializeNetworkData: Function \"_Response_Data\" not found !")
    end
  end
end

function s_UINT_FNW_EquipmentData:OnInitialize()
end

function s_UINT_FNW_EquipmentData:OnUnInitialize()
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_EQUIPMENT_DATA.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_EQUIPMENT_WEAR.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_EQUIPMENT_UNWEAR.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_EQUIPMENT_LOCK.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_EQUIPMENT_REFINE_RSP.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_EQUIPMENT_ENCHANT_RSP.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_EQUIPMENT_ENCHANT_CONFIRM_RSP.cmd)
end

function s_UINT_FNW_EquipmentData:_GenerateUID()
  self._uid_counter = self._uid_counter + 1
  return self._uid_counter
end

function s_UINT_FNW_EquipmentData:_BuildCmdEquipmentData(tid, is_main_equip)
  local uid = self:_GenerateUID()
  self._enchant_current_count_map[uid] = 0
  return {
    tid = tid,
    uid = uid,
    is_main_equipment = is_main_equip,
    owner_uid = 0,
    is_lock = false,
    refine_level_array = is_main_equip and {
      0,
      0,
      0,
      0,
      0
    } or nil,
    enchant_data = is_main_equip and {
      slots = {
        {id = 0, level = 0},
        {id = 0, level = 0},
        {id = 0, level = 0},
        {id = 0, level = 0}
      },
      id_candidate = 0,
      total_count = 0
    } or nil
  }
end

function s_UINT_FNW_EquipmentData:_GetEquipmentData(uid)
  for _, equipment_data in ipairs(self._equipment_data_list) do
    if equipment_data.uid == uid then
      return equipment_data
    end
  end
  return nil
end

function s_UINT_FNW_EquipmentData:_RandomWeightedConfigRow(config_table, field_name, field_value)
  local total_weight = 0
  for _, row in pairs(config_table or {}) do
    local weight = tonumber(row.Weight) or 0
    if row[field_name] == field_value and weight > 0 then
      total_weight = total_weight + weight
    end
  end
  if total_weight < 1 then
    return nil
  end
  local random_weight = math.random(1, total_weight)
  local accumulated_weight = 0
  for _, row in pairs(config_table) do
    local weight = tonumber(row.Weight) or 0
    if row[field_name] == field_value and weight > 0 then
      accumulated_weight = accumulated_weight + weight
      if random_weight <= accumulated_weight then
        return row
      end
    end
  end
  return nil
end

function s_UINT_FNW_EquipmentData:_RandomEnchantPoolID(equipment_data, current_count, subsistence_allowance)
  local pool_type = _SP.DataManager.DataEnumTypeConfig.EquipmentEnchantPoolType.Normal
  if subsistence_allowance <= current_count then
    local equipment_config = self.EquipmentDataSystem:GetMainEquipmentPublicConfig(equipment_data.tid, true)
    local equipment_pool_list = nil ~= equipment_config and equipment_config.EnchantPools or nil
    if nil ~= equipment_pool_list and #equipment_pool_list > 0 then
      return equipment_pool_list[math.random(1, #equipment_pool_list)]
    end
    pool_type = _SP.DataManager.DataEnumTypeConfig.EquipmentEnchantPoolType.SubsistenceAllowance
  end
  local rand_table = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_MainEquipmentEnchantRandTable)
  if nil == rand_table then
    _SP.Logger.LogCfgError("P_MainEquipmentEnchantRandTable", nil, nil, "s_UINT_FNW_EquipmentData:_RandomEnchantPoolID: Table not found !")
    return nil
  end
  local rand_row = self:_RandomWeightedConfigRow(rand_table, "PoolType", pool_type)
  if nil == rand_row then
    _SP.Logger.LogCfgError("P_MainEquipmentEnchantRandTable", pool_type, "PoolType", "s_UINT_FNW_EquipmentData:_RandomEnchantPoolID: Valid weighted row not found by PoolType = %s !", tostring(pool_type))
    return nil
  end
  return rand_row.PoolID
end

function s_UINT_FNW_EquipmentData:FakeResponse_Data(lua_obj, callback, body)
  if self.EquipmentDataSystem == nil then
    _SP.Logger.LogWarn("s_UINT_FNW_EquipmentData:FakeResponse_Data: System \"EquipmentData\" not found !")
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  self.ParentSubModule:Call(lua_obj, callback, {
    result = 0,
    page_cur = 1,
    page_max = 1,
    data = self._equipment_data_list
  })
end

function s_UINT_FNW_EquipmentData:FakeResponse_Wear(lua_obj, callback, body)
  if self.EquipmentDataSystem == nil then
    _SP.Logger.LogWarn("s_UINT_FNW_EquipmentData:FakeResponse_Wear: System \"EquipmentData\" not found !")
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  local slot
  local other_uid = 0
  local other_owner_uid = 0
  local found = false
  for _, equipment_data in ipairs(self._equipment_data_list) do
    if equipment_data.uid == body.uid then
      if equipment_data.owner_uid == body.owner_uid then
        _SP.Logger.LogWarn("s_UINT_FNW_EquipmentData:FakeResponse_Wear: Equipment %s already owned by %s", tostring(body.uid), tostring(body.owner_uid))
        self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
        return
      end
      slot = self.EquipmentDataSystem:GetEquipmentSlotID(equipment_data.tid)
      if nil == slot then
        self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
        return
      end
      other_owner_uid = equipment_data.owner_uid
      equipment_data.owner_uid = body.owner_uid
      found = true
      break
    end
  end
  if not found then
    _SP.Logger.LogWarn("s_UINT_FNW_EquipmentData:FakeResponse_Wear: Equipment %s not found", tostring(body.uid))
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  for _, equipment_data in ipairs(self._equipment_data_list) do
    if equipment_data.owner_uid == body.owner_uid and equipment_data.uid ~= body.uid and self.EquipmentDataSystem:GetEquipmentSlotID(equipment_data.tid) == slot then
      equipment_data.owner_uid = other_owner_uid
      other_uid = equipment_data.uid
      break
    end
  end
  self.ParentSubModule:Call(lua_obj, callback, {
    result = 0,
    uid = body.uid,
    owner_uid = body.owner_uid,
    other_uid = other_uid,
    other_owner_uid = other_owner_uid
  })
end

function s_UINT_FNW_EquipmentData:FakeResponse_UnWear(lua_obj, callback, body)
  if self.EquipmentDataSystem == nil then
    _SP.Logger.LogWarn("s_UINT_FNW_EquipmentData:FakeResponse_UnWear: System \"EquipmentData\" not found !")
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  local found = false
  for _, equipment_data in ipairs(self._equipment_data_list) do
    if equipment_data.uid == body.uid then
      if equipment_data.owner_uid ~= body.owner_uid then
        _SP.Logger.LogWarn("s_UINT_FNW_EquipmentData:FakeResponse_UnWear: Equipment %s not owned by %s", tostring(body.uid), tostring(body.owner_uid))
        self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
        return
      end
      equipment_data.owner_uid = 0
      found = true
      break
    end
  end
  if not found then
    _SP.Logger.LogWarn("s_UINT_FNW_EquipmentData:FakeResponse_UnWear: Equipment %s not found", tostring(body.uid))
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  self.ParentSubModule:Call(lua_obj, callback, {
    result = 0,
    uid = body.uid,
    owner_uid = body.owner_uid
  })
end

function s_UINT_FNW_EquipmentData:FakeResponse_Lock(lua_obj, callback, body)
  if self.EquipmentDataSystem == nil then
    _SP.Logger.LogWarn("s_UINT_FNW_EquipmentData:FakeResponse_Lock: System \"EquipmentData\" not found !")
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  local found = false
  for _, equipment_data in ipairs(self._equipment_data_list) do
    if equipment_data.uid == body.uid then
      equipment_data.is_lock = body.lock_state
      found = true
      break
    end
  end
  if not found then
    _SP.Logger.LogWarn("s_UINT_FNW_EquipmentData:FakeResponse_Lock: Equipment %s not found", tostring(body.uid))
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  self.ParentSubModule:Call(lua_obj, callback, {
    result = 0,
    uid = body.uid,
    lock_state = body.lock_state
  })
end

function s_UINT_FNW_EquipmentData:FakeResponse_Refine(lua_obj, callback, body)
  if self.EquipmentDataSystem == nil then
    _SP.Logger.LogWarn("s_UINT_FNW_EquipmentData:FakeResponse_Refine: System \"EquipmentData\" not found !")
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  local level_max = self.EquipmentDataSystem:GetMainEquipmentRefineLevelMax()
  if nil == level_max then
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  local equipment_data = self:_GetEquipmentData(body.uid)
  if nil == equipment_data then
    _SP.Logger.LogWarn("s_UINT_FNW_EquipmentData:FakeResponse_Refine: Equipment %s not found", tostring(body.uid))
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  local level_up_count = (nil ~= body.cost_equip_uid_list and #body.cost_equip_uid_list or 0) + body.common_refine_item_cost_count
  if level_up_count < 1 then
    _SP.Logger.LogWarn("s_UINT_FNW_EquipmentData:FakeResponse_Refine: No material found !")
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  equipment_data.refine_level_array = equipment_data.refine_level_array or {}
  local attr_count = math.max(#equipment_data.refine_level_array, 3)
  for index = 1, attr_count do
    local level = equipment_data.refine_level_array[index] or 0
    if level_max > level then
      local level_delta = level_max - level
      if level_up_count >= level_delta then
        equipment_data.refine_level_array[index] = level_max
        level_up_count = level_up_count - level_delta
      else
        equipment_data.refine_level_array[index] = level + level_up_count
        level_up_count = 0
      end
      if level_up_count < 1 then
        break
      end
    end
  end
  self.ParentSubModule:Call(lua_obj, callback, {
    result = 0,
    uid = body.uid,
    refine_level_array = equipment_data.refine_level_array
  })
end

function s_UINT_FNW_EquipmentData:FakeResponse_Enchant(lua_obj, callback, body)
  if self.EquipmentDataSystem == nil then
    _SP.Logger.LogWarn("s_UINT_FNW_EquipmentData:FakeResponse_Enchant: System \"EquipmentData\" not found !")
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  local equipment_data = self:_GetEquipmentData(body.uid)
  if nil == equipment_data then
    _SP.Logger.LogWarn("s_UINT_FNW_EquipmentData:FakeResponse_Enchant: Equipment %s not found", tostring(body.uid))
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  if nil == equipment_data.enchant_data then
    _SP.Logger.LogWarn("s_UINT_FNW_EquipmentData:FakeResponse_Enchant: Only main equipment can enchant !")
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  if 0 ~= equipment_data.enchant_data.id_candidate then
    _SP.Logger.LogWarn("s_UINT_FNW_EquipmentData:FakeResponse_Enchant: Last enchant candidate id = %s has not been processed yet", tostring(equipment_data.enchant_data.id_candidate))
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  local subsistence_allowance = self.EquipmentDataSystem:GetMainEquipmentEnchantSubsistenceAllowance()
  if nil == subsistence_allowance or subsistence_allowance < 0 then
    _SP.Logger.LogWarn("s_UINT_FNW_EquipmentData:FakeResponse_Enchant: Invalid MainEquipmentEnchantSubsistenceAllowance = %s !", tostring(subsistence_allowance))
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  local current_count = self._enchant_current_count_map[body.uid] or 0
  local pool_id = self:_RandomEnchantPoolID(equipment_data, current_count, subsistence_allowance)
  if nil == pool_id then
    _SP.Logger.LogWarn("s_UINT_FNW_EquipmentData:FakeResponse_Enchant: Pool ID not found !")
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  local enchant_pool_table = self.EquipmentDataSystem:GetMainEquipmentEnchantPoolTable()
  local random_row = self:_RandomWeightedConfigRow(enchant_pool_table, "PoolID", pool_id)
  if nil == random_row then
    _SP.Logger.LogCfgError("P_MainEquipmentEnchantPoolTable", pool_id, "PoolID", "s_UINT_FNW_EquipmentData:FakeResponse_Enchant: Valid weighted row not found by PoolID = %s !", tostring(pool_id))
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  equipment_data.enchant_data.total_count = equipment_data.enchant_data.total_count + 1
  self._enchant_current_count_map[body.uid] = random_row.Effective == true and 0 or current_count + 1
  local matching_slot_index
  for index, slot in ipairs(equipment_data.enchant_data.slots) do
    if slot.id == random_row.EnchantID then
      matching_slot_index = index
      break
    end
  end
  if nil ~= matching_slot_index then
    local slot = equipment_data.enchant_data.slots[matching_slot_index]
    local enchant_config = self.EquipmentDataSystem:GetMainEquipmentEnchantPublicConfig(random_row.EnchantID, true)
    local max_level = nil ~= enchant_config and self.EquipmentDataSystem:GetMainEquipmentEnchantLevelMax(enchant_config.UpgradeID) or 0
    if max_level > (slot.level or 0) then
      slot.level = (slot.level or 0) + 1
      self.ParentSubModule:Call(lua_obj, callback, {
        result = 0,
        uid = body.uid,
        total_enchant_count = equipment_data.enchant_data.total_count,
        upgrade = {
          enchant_index = matching_slot_index - 1,
          enchant_id = slot.id,
          enchant_level = slot.level
        }
      })
    else
      self.ParentSubModule:Call(lua_obj, callback, {
        result = 0,
        uid = body.uid,
        candidate = random_row.EnchantID,
        total_enchant_count = equipment_data.enchant_data.total_count
      })
    end
  else
    equipment_data.enchant_data.id_candidate = random_row.EnchantID
    self.ParentSubModule:Call(lua_obj, callback, {
      result = 0,
      uid = body.uid,
      candidate = random_row.EnchantID,
      total_enchant_count = equipment_data.enchant_data.total_count
    })
  end
end

function s_UINT_FNW_EquipmentData:FakeResponse_EnchantConfirm(lua_obj, callback, body)
  if self.EquipmentDataSystem == nil then
    _SP.Logger.LogWarn("s_UINT_FNW_EquipmentData:FakeResponse_EnchantConfirm: System \"EquipmentData\" not found !")
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  local equipment_data = self:_GetEquipmentData(body.uid)
  if nil == equipment_data then
    _SP.Logger.LogWarn("s_UINT_FNW_EquipmentData:FakeResponse_EnchantConfirm: Equipment %s not found", tostring(body.uid))
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  if nil == equipment_data.enchant_data then
    _SP.Logger.LogWarn("s_UINT_FNW_EquipmentData:FakeResponse_EnchantConfirm: Only main equipment can enchant !")
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  if 0 == equipment_data.enchant_data.id_candidate then
    _SP.Logger.LogWarn("s_UINT_FNW_EquipmentData:FakeResponse_EnchantConfirm: Should enchant first !")
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  local enchant_index = body.enchant_index or -1
  local response_id, response_level = 0, 0
  if enchant_index >= 0 and enchant_index < 4 then
    local slot = equipment_data.enchant_data.slots[enchant_index + 1]
    if slot.id == equipment_data.enchant_data.id_candidate then
      slot.level = (slot.level or 0) + 1
    else
      slot.id = equipment_data.enchant_data.id_candidate
      slot.level = 0
    end
    response_id, response_level = slot.id, slot.level
  end
  equipment_data.enchant_data.id_candidate = 0
  self.ParentSubModule:Call(lua_obj, callback, {
    result = 0,
    uid = body.uid,
    enchant = {
      enchant_index = enchant_index,
      enchant_id = response_id,
      enchant_level = response_level
    }
  })
end

function s_UINT_FNW_EquipmentData:AddEquipment(tid_list)
  local equipment_data_list = {}
  for _, tid in ipairs(tid_list) do
    local equipment_data = self:_BuildCmdEquipmentData(tid, self.EquipmentDataSystem:IsMainEquipment(tid))
    if nil ~= equipment_data then
      equipment_data_list[#equipment_data_list + 1] = equipment_data
      self._equipment_data_list[#self._equipment_data_list + 1] = equipment_data
    end
  end
  if #equipment_data_list < 1 then
    return false
  end
  local notify_callback = rawget(self.EquipmentDataSystem, "_Notify_Add")
  if type(notify_callback) == "function" then
    self.ParentSubModule:Call(self.EquipmentDataSystem, notify_callback, {data = equipment_data_list})
  else
    _SP.Logger.LogWarn("s_UINT_FNW_EquipmentData:AddEquipment: Function \"_Notify_Add\" not found !")
  end
  return true
end

function s_UINT_FNW_EquipmentData:RemoveEquipment(uid_list)
  local equipment_data_list = {}
  for _, uid in ipairs(uid_list) do
    for index, equipment_data in ipairs(self._equipment_data_list) do
      if equipment_data.uid == uid then
        equipment_data_list[#equipment_data_list + 1] = table.remove(self._equipment_data_list, index)
        self._enchant_current_count_map[uid] = nil
        break
      end
    end
  end
  if #equipment_data_list < 1 then
    return false
  end
  local notify_callback = rawget(self.EquipmentDataSystem, "_Notify_Remove")
  if type(notify_callback) == "function" then
    self.ParentSubModule:Call(self.EquipmentDataSystem, notify_callback, {uids = uid_list})
  else
    _SP.Logger.LogWarn("s_UINT_FNW_EquipmentData:RemoveEquipment: Function \"_Notify_Remove\" not found !")
  end
  return true
end

return s_UINT_FNW_EquipmentData
