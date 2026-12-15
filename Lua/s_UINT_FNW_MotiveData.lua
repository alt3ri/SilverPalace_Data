local s_UINT_FNW_MotiveData = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_UINT_FNW_MotiveData:OnConstruct()
  self._uid_counter = 0
  self._motive_data_list = {}
  self._unlocked_skin_id_set = {}
  self.P_MotiveTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_MotiveTable)
  if self.P_MotiveTable == nil then
    _SP.Logger.LogCfgError("P_MotiveTable", nil, nil, "s_UINT_FNW_MotiveData:OnConstruct: P_MotiveTable not found !")
  end
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_MOTIVE_QUERY.cmd, self, self.FakeResponse_Query)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_MOTIVE_EQUIP.cmd, self, self.FakeResponse_Motive_Equip)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_MOTIVE_UNEQUIP.cmd, self, self.FakeResponse_Motive_UnEquip)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_MOTIVE_LEVEUP.cmd, self, self.FakeResponse_Motive_LevelUp)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_MOTIVE_BREAK.cmd, self, self.FakeResponse_Motive_BreakUp)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_MOTIVE_REFINEUP.cmd, self, self.FakeResponse_Motive_RefineUp)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_MOTIVE_DECOMPOSE.cmd, self, self.FakeResponse_Motive_Decompose)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_MOTIVE_LOCK.cmd, self, self.FakeResponse_Motive_Lock)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_MOTIVE_CHANGE_SKIN_RSP.cmd, self, self.FakeResponse_Motive_ChangeSkin)
end

function s_UINT_FNW_MotiveData:OnInitializeNetworkData(waiting_list)
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if nil ~= PlayerDetailDataModule then
    self.MotiveDataSystem = PlayerDetailDataModule:GetSubModuleSystem("MotiveData")
  end
  if nil == self.MotiveDataSystem or nil == self.P_MotiveTable then
    return
  end
  for _, motive_cfg in pairs(self.P_MotiveTable) do
    self._motive_data_list[#self._motive_data_list + 1] = self:_BuildCmdMotiveData(motive_cfg.ID)
  end
  local callback = rawget(self.MotiveDataSystem, "_Response_Query")
  if type(callback) == "function" then
    self:FakeResponse_Query(self.MotiveDataSystem, callback)
  else
    _SP.Logger.LogWarn("s_UINT_FNW_MotiveData:OnInitializeNetworkData: Function \"_Response_Query\" not found !")
  end
end

function s_UINT_FNW_MotiveData:OnInitialize()
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if nil ~= PlayerDetailDataModule then
    self.CharacterDataSystem = PlayerDetailDataModule:GetSubModuleSystem("CharacterData")
    self.MotiveDataSystem = PlayerDetailDataModule:GetSubModuleSystem("MotiveData")
  end
  self.CharacterTestSystem = self:GetSubModuleOtherSystem("CharacterData")
  self.BagTestSystem = self:GetSubModuleOtherSystem("BagData")
end

function s_UINT_FNW_MotiveData:OnUnInitialize()
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_MOTIVE_LOCK.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_MOTIVE_DECOMPOSE.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_MOTIVE_REFINEUP.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_MOTIVE_BREAK.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_MOTIVE_LEVEUP.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_MOTIVE_UNEQUIP.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_MOTIVE_EQUIP.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_MOTIVE_QUERY.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_MOTIVE_CHANGE_SKIN_RSP.cmd)
end

function s_UINT_FNW_MotiveData:_GenerateUID()
  self._uid_counter = self._uid_counter + 1
  return self._uid_counter
end

function s_UINT_FNW_MotiveData:_BuildCmdMotiveData(motive_id)
  return {
    motive_uniq_id = self:_GenerateUID(),
    claim_time = os.time() * 1000,
    level = 1,
    refine = 1,
    lock_state = 0,
    exp = 0,
    break_level = 0,
    motive_id = motive_id,
    skin_id = 0
  }
end

function s_UINT_FNW_MotiveData:_GetCmdMotiveData(motive_unique_id)
  for _, motive_data in ipairs(self._motive_data_list) do
    if motive_data.motive_uniq_id == motive_unique_id then
      return motive_data
    end
  end
  return nil
end

function s_UINT_FNW_MotiveData:_Notify_Add(motive_data_list, reason)
  local callback = self.MotiveDataSystem ~= nil and rawget(self.MotiveDataSystem, "_Notify_Add") or nil
  if type(callback) == "function" then
    self.ParentSubModule:Call(self.MotiveDataSystem, callback, {reason = reason, motive_elems = motive_data_list})
  else
    _SP.Logger.LogWarn("s_UINT_FNW_MotiveData:_Notify_Add: Function \"_Notify_Add\" not found !")
  end
end

function s_UINT_FNW_MotiveData:_Notify_Remove(motive_unique_id_list, reason)
  local callback = self.MotiveDataSystem ~= nil and rawget(self.MotiveDataSystem, "_Notify_Remove") or nil
  if type(callback) == "function" then
    self.ParentSubModule:Call(self.MotiveDataSystem, callback, {reason = reason, motive_uniq_ids = motive_unique_id_list})
  else
    _SP.Logger.LogWarn("s_UINT_FNW_MotiveData:_Notify_Remove: Function \"_Notify_Remove\" not found !")
  end
end

function s_UINT_FNW_MotiveData:FakeResponse_Query(lua_obj, callback, body)
  if self.MotiveDataSystem == nil then
    _SP.Logger.LogWarn("s_UINT_FNW_MotiveData:FakeResponse_Query: System \"MotiveData\" not found !")
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  local unlocked_skin_ids = {}
  for skin_id in pairs(self._unlocked_skin_id_set) do
    unlocked_skin_ids[#unlocked_skin_ids + 1] = skin_id
  end
  self.ParentSubModule:Call(lua_obj, callback, {
    result = 0,
    page_cur = 1,
    page_max = 1,
    motive_elems = self._motive_data_list,
    unlocked_skin_ids = unlocked_skin_ids
  })
end

function s_UINT_FNW_MotiveData:UnlockPublicSkin(skin_id)
  if nil == skin_id or skin_id <= 0 then
    return false
  end
  self._unlocked_skin_id_set[skin_id] = true
  local callback = nil ~= self.MotiveDataSystem and rawget(self.MotiveDataSystem, "_Notify_SkinUnlock") or nil
  if type(callback) == "function" then
    self.ParentSubModule:Call(self.MotiveDataSystem, callback, {
      unlocked_skin_ids = {skin_id}
    })
  end
  return true
end

function s_UINT_FNW_MotiveData:FakeResponse_Motive_Equip(lua_obj, callback, body)
  if self.CharacterDataSystem == nil then
    _SP.Logger.LogWarn("s_UINT_FNW_MotiveData:FakeResponse_Motive_Equip: System \"CharacterData\" not found !")
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  if nil == self.MotiveDataSystem then
    _SP.Logger.LogWarn("s_UINT_FNW_MotiveData:FakeResponse_Motive_Equip: System \"MotiveData\" not found !")
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  local character_data = self.CharacterDataSystem:GetCharacterBaseInfo(body.inst_id)
  if nil == character_data then
    _SP.Logger.LogWarn("s_UINT_FNW_MotiveData:FakeResponse_Motive_Equip: Character data not found by inst_id = %s", tostring(body.inst_id))
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  local motive_data = self.MotiveDataSystem:GetMotiveData(body.motive_uniq_id)
  if nil == motive_data then
    _SP.Logger.LogWarn("s_UINT_FNW_MotiveData:FakeResponse_Motive_Equip: Motive data not found by motive_uniq_id = %s", tostring(body.motive_uniq_id))
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  if body.motive_uniq_id == character_data.motive_uniq_id then
    _SP.Logger.LogWarn("s_UINT_FNW_MotiveData:FakeResponse_Motive_Equip: Motive %s already equipped by character %s", tostring(body.motive_uniq_id), tostring(body.inst_id))
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  local existing_motive_data = self.MotiveDataSystem:GetMotiveData(character_data.motive_uniq_id)
  if nil ~= existing_motive_data then
    local owner_character_data = self.CharacterDataSystem:GetCharacterBaseInfo(motive_data.OwnerInstID)
    if nil ~= owner_character_data then
      self.CharacterTestSystem:SetCharacterMotive(owner_character_data.inst_id, existing_motive_data.UniqueID)
    end
  else
    local owner_character_data = self.CharacterDataSystem:GetCharacterBaseInfo(motive_data.OwnerInstID)
    if nil ~= owner_character_data then
      self.CharacterTestSystem:SetCharacterMotive(owner_character_data.inst_id, 0)
    end
  end
  self.CharacterTestSystem:SetCharacterMotive(body.inst_id, body.motive_uniq_id)
  self.ParentSubModule:Call(lua_obj, callback, {
    result = 0,
    inst_id = body.inst_id,
    motive_uniq_id = body.motive_uniq_id
  })
end

function s_UINT_FNW_MotiveData:FakeResponse_Motive_UnEquip(lua_obj, callback, body)
  if self.CharacterDataSystem == nil then
    _SP.Logger.LogWarn("s_UINT_FNW_MotiveData:FakeResponse_Motive_UnEquip: System \"CharacterData\" not found !")
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  if nil == self.MotiveDataSystem then
    _SP.Logger.LogWarn("s_UINT_FNW_MotiveData:FakeResponse_Motive_UnEquip: System \"MotiveData\" not found !")
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  local character_data = self.CharacterDataSystem:GetCharacterBaseInfo(body.inst_id)
  if nil == character_data then
    _SP.Logger.LogWarn("s_UINT_FNW_MotiveData:FakeResponse_Motive_UnEquip: Character data not found by inst_id = %s", tostring(body.inst_id))
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  local motive_data = self.MotiveDataSystem:GetMotiveData(body.motive_uniq_id)
  if nil == motive_data then
    _SP.Logger.LogWarn("s_UINT_FNW_MotiveData:FakeResponse_Motive_UnEquip: Motive data not found by motive_uniq_id = %s", tostring(body.motive_uniq_id))
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  if body.motive_uniq_id ~= character_data.motive_uniq_id then
    _SP.Logger.LogWarn("s_UINT_FNW_MotiveData:FakeResponse_Motive_UnEquip: Motive %s not equipped by character %s", tostring(body.motive_uniq_id), tostring(body.inst_id))
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  self.CharacterTestSystem:SetCharacterMotive(body.inst_id, 0)
  self.ParentSubModule:Call(lua_obj, callback, {
    result = 0,
    inst_id = body.inst_id,
    motive_uniq_id = body.motive_uniq_id
  })
end

function s_UINT_FNW_MotiveData:FakeResponse_Motive_LevelUp(lua_obj, callback, body)
  if self.MotiveDataSystem == nil then
    _SP.Logger.LogWarn("s_UINT_FNW_MotiveData:FakeResponse_Motive_LevelUp: System \"MotiveData\" not found !")
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  local motive_data = self.MotiveDataSystem:GetMotiveData(body.motive_uniq_id)
  if nil == motive_data then
    _SP.Logger.LogWarn("s_UINT_FNW_MotiveData:FakeResponse_Motive_LevelUp: Motive data not found by motive_uniq_id = %s", tostring(body.motive_uniq_id))
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  local protocol_data = self:_GetCmdMotiveData(body.motive_uniq_id)
  if nil == protocol_data then
    _SP.Logger.LogWarn("s_UINT_FNW_MotiveData:FakeResponse_Motive_LevelUp: Motive protocol data not found by motive_uniq_id = %s", tostring(body.motive_uniq_id))
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  local cost_item_list = {}
  for _, exp_item in pairs(body.items) do
    cost_item_list[#cost_item_list + 1] = {
      item_id = exp_item.item_id,
      count = exp_item.count
    }
  end
  for _, motive_uniq_id in pairs(body.motive_uniq_ids) do
    local cost_motive_data = self.MotiveDataSystem:GetMotiveData(motive_uniq_id)
    if nil ~= cost_motive_data then
      cost_item_list[#cost_item_list + 1] = {
        motive_unique_id = cost_motive_data.UniqueID,
        item_id = cost_motive_data.ItemID,
        count = 1
      }
    else
      _SP.Logger.LogWarn("s_UINT_FNW_MotiveData:FakeResponse_Motive_LevelUp: Cost motive %s not found !", tostring(motive_uniq_id))
    end
  end
  local total_exp, _, dest_level, dest_exp = self.MotiveDataSystem:GetDestLevelByExpItem(body.motive_uniq_id, cost_item_list)
  if nil == total_exp or nil == dest_level or nil == dest_exp then
    _SP.Logger.LogWarn("s_UINT_FNW_MotiveData:FakeResponse_Motive_LevelUp: Calculate dest level failed ! Cost item list: %s", _SP.TableToString(cost_item_list, 3))
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  local old_level = motive_data.Level
  local valid_exp = dest_exp - motive_data.Exp
  for level = old_level, dest_level - 1 do
    valid_exp = valid_exp + self.MotiveDataSystem:GetMaxExpInternal(motive_data.Rare, level)
  end
  protocol_data.level = dest_level
  protocol_data.exp = dest_exp
  self:RemoveMotive(body.motive_uniq_ids, _SP.MsgEnum.EnmItemReason.ENM_ITEM_CHANGE_MOTIVE_LEVEL_UP)
  local recycle_items = {}
  local recycle_exp = (total_exp - valid_exp) * self.MotiveDataSystem.MotiveConst.ExpRecycleRate * 1.0E-4
  local exp_item_list = self.MotiveDataSystem:GetExpItemList()
  if nil ~= exp_item_list and #exp_item_list > 0 and recycle_exp > exp_item_list[1].exp then
    for i = #exp_item_list, 1, -1 do
      local exp_item = exp_item_list[i]
      local count = 0
      if i > 1 then
        count = math.floor(recycle_exp / exp_item.exp)
      else
        count = math.ceil(recycle_exp / exp_item.exp)
      end
      if count > 0 then
        recycle_exp = recycle_exp - exp_item.exp * count
        recycle_items[#recycle_items + 1] = {
          item_id = exp_item.item_id,
          count = count
        }
      end
    end
  end
  for _, recycle_item in ipairs(recycle_items) do
    self.BagTestSystem:AddItem(recycle_item.item_id, recycle_item.count)
  end
  self.ParentSubModule:Call(lua_obj, callback, {
    result = 0,
    motive_uniq_id = body.motive_uniq_id,
    old_level = old_level,
    new_level = dest_level,
    recycle_items = recycle_items,
    exp = dest_exp
  })
end

function s_UINT_FNW_MotiveData:FakeResponse_Motive_BreakUp(lua_obj, callback, body)
  if self.MotiveDataSystem == nil then
    _SP.Logger.LogWarn("s_UINT_FNW_MotiveData:FakeResponse_Motive_BreakUp: System \"MotiveData\" not found !")
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  local motive_data = self.MotiveDataSystem:GetMotiveData(body.motive_uniq_id)
  if nil == motive_data then
    _SP.Logger.LogWarn("s_UINT_FNW_MotiveData:FakeResponse_Motive_BreakUp: Motive data not found by motive_uniq_id = %s", tostring(body.motive_uniq_id))
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  local protocol_data = self:_GetCmdMotiveData(body.motive_uniq_id)
  if nil == protocol_data then
    _SP.Logger.LogWarn("s_UINT_FNW_MotiveData:FakeResponse_Motive_BreakUp: Motive protocol data not found by motive_uniq_id = %s", tostring(body.motive_uniq_id))
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  if not self.MotiveDataSystem:IsNeedBreak(body.motive_uniq_id, true) then
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  local old_break_level = motive_data.Break
  protocol_data.break_level = old_break_level + 1
  local motive_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_MotiveTable, motive_data.ID)
  local motive_const = self.MotiveDataSystem.MotiveConst
  if nil ~= motive_cfg and nil ~= motive_const and motive_const.SkinRewardBreakLevel > 0 and protocol_data.break_level >= motive_const.SkinRewardBreakLevel and (motive_cfg.BreakSkinID or 0) > 0 then
    protocol_data.skin_id = motive_cfg.BreakSkinID
  end
  self.ParentSubModule:Call(lua_obj, callback, {
    result = 0,
    motive_uniq_id = body.motive_uniq_id,
    old_break_level = old_break_level,
    new_break_level = old_break_level + 1
  })
end

function s_UINT_FNW_MotiveData:FakeResponse_Motive_ChangeSkin(lua_obj, callback, body)
  local motive_data = self.MotiveDataSystem ~= nil and self.MotiveDataSystem:GetMotiveData(body.motive_uniq_id) or nil
  if nil == motive_data then
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  local skin_id = math.tointeger(body.skin_id) or 0
  local skin_cfg = skin_id > 0 and _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_MotiveSkinTable, skin_id) or nil
  local motive_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_MotiveTable, motive_data.ID)
  local usable = 0 == skin_id or nil ~= skin_cfg and skin_cfg.MotiveID == motive_data.ID and (nil ~= motive_cfg and motive_cfg.BreakSkinID == skin_id and motive_data.Break >= self.MotiveDataSystem.MotiveConst.SkinRewardBreakLevel or self._unlocked_skin_id_set[skin_id])
  if not usable then
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  local protocol_data = self:_GetCmdMotiveData(body.motive_uniq_id)
  protocol_data.skin_id = skin_id
  self.ParentSubModule:Call(lua_obj, callback, {
    result = 0,
    motive_uniq_id = body.motive_uniq_id,
    skin_id = skin_id
  })
end

function s_UINT_FNW_MotiveData:FakeResponse_Motive_RefineUp(lua_obj, callback, body)
  if self.MotiveDataSystem == nil then
    _SP.Logger.LogWarn("s_UINT_FNW_MotiveData:FakeResponse_Motive_RefineUp: System \"MotiveData\" not found !")
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  local motive_data = self.MotiveDataSystem:GetMotiveData(body.motive_uniq_id)
  if nil == motive_data then
    _SP.Logger.LogWarn("s_UINT_FNW_MotiveData:FakeResponse_Motive_RefineUp: Motive data not found by motive_uniq_id = %s", tostring(body.motive_uniq_id))
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  local max_refine = self.MotiveDataSystem:GetMaxRefineByTableID(motive_data.ID)
  if max_refine <= motive_data.Refine then
    _SP.Logger.LogWarn("s_UINT_FNW_MotiveData:FakeResponse_Motive_RefineUp: Motive %s already max refine !", tostring(body.motive_uniq_id))
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  local protocol_data = self:_GetCmdMotiveData(body.motive_uniq_id)
  if nil == protocol_data then
    _SP.Logger.LogWarn("s_UINT_FNW_MotiveData:FakeResponse_Motive_RefineUp: Motive protocol data not found by motive_uniq_id = %s", tostring(body.motive_uniq_id))
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  local consumed_motive_unique_id_list = {}
  local old_refine = motive_data.Refine
  local new_refine = old_refine
  for _, cost_motive_uniq_id in pairs(body.refine_motive_uniq_ids) do
    local cost_motive_data = self.MotiveDataSystem:GetMotiveData(cost_motive_uniq_id)
    if nil == cost_motive_data then
      _SP.Logger.LogWarn("s_UINT_FNW_MotiveData:FakeResponse_Motive_RefineUp: Cost motive data not found by motive_uniq_id = %s", tostring(cost_motive_uniq_id))
      self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
      return
    end
    if not self.MotiveDataSystem:IsCanBeRefineCost(cost_motive_uniq_id, body.motive_uniq_id, true, true) then
      self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
      return
    end
    consumed_motive_unique_id_list[#consumed_motive_unique_id_list + 1] = cost_motive_uniq_id
    new_refine = math.min(new_refine + cost_motive_data.Refine, max_refine)
    if max_refine <= new_refine then
      break
    end
  end
  self:RemoveMotive(consumed_motive_unique_id_list, _SP.MsgEnum.EnmItemReason.ENM_ITEM_CHANGE_MOTIVE_REFINE_UP)
  protocol_data.refine = new_refine
  self.ParentSubModule:Call(lua_obj, callback, {
    result = 0,
    motive_uniq_id = body.motive_uniq_id,
    old_refine = old_refine,
    current_refine = new_refine
  })
end

function s_UINT_FNW_MotiveData:FakeResponse_Motive_Decompose(lua_obj, callback, body)
  if self.MotiveDataSystem == nil then
    _SP.Logger.LogWarn("s_UINT_FNW_MotiveData:FakeResponse_Motive_Decompose: System \"MotiveData\" not found !")
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  local total_exp = 0
  for _, motive_uniq_id in pairs(body.motive_uniq_ids) do
    local motive_data = self.MotiveDataSystem:GetMotiveData(motive_uniq_id)
    if nil == motive_data then
      _SP.Logger.LogWarn("s_UINT_FNW_MotiveData:FakeResponse_Motive_Decompose: Motive data not found by motive_uniq_id = %s", tostring(motive_uniq_id))
      self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
      return
    end
    total_exp = total_exp + self.MotiveDataSystem:GetRecycleExp(motive_uniq_id)
  end
  self:RemoveMotive(body.motive_uniq_ids, _SP.MsgEnum.EnmItemReason.ENM_ITEM_CHANGE_DECOMPOSE_MOTIVES)
  local recycle_items = {}
  local exp_item_list = self.MotiveDataSystem:GetExpItemList()
  if nil ~= exp_item_list and #exp_item_list > 0 then
    for i = #exp_item_list, 1, -1 do
      local exp_item = exp_item_list[i]
      local count = 0
      if i > 1 then
        count = math.floor(total_exp / exp_item.exp)
      else
        count = math.ceil(total_exp / exp_item.exp)
      end
      if count > 0 then
        total_exp = total_exp - exp_item.exp * count
        recycle_items[#recycle_items + 1] = {
          item_id = exp_item.item_id,
          count = count
        }
      end
    end
  end
  for _, recycle_item in ipairs(recycle_items) do
    self.BagTestSystem:AddItem(recycle_item.item_id, recycle_item.count)
  end
  self.ParentSubModule:Call(lua_obj, callback, {result = 0, recycle_items = recycle_items})
end

function s_UINT_FNW_MotiveData:FakeResponse_Motive_Lock(lua_obj, callback, body)
  if self.MotiveDataSystem == nil then
    _SP.Logger.LogWarn("s_UINT_FNW_MotiveData:FakeResponse_Motive_Lock: System \"MotiveData\" not found !")
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  local motive_data = self.MotiveDataSystem:GetMotiveData(body.motive_uniq_id)
  if nil == motive_data then
    _SP.Logger.LogWarn("s_UINT_FNW_MotiveData:FakeResponse_Motive_Lock: Motive data not found by motive_uniq_id = %s", tostring(body.motive_uniq_id))
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  local protocol_data = self:_GetCmdMotiveData(body.motive_uniq_id)
  if nil == protocol_data then
    _SP.Logger.LogWarn("s_UINT_FNW_MotiveData:FakeResponse_Motive_Lock: Motive protocol data not found by motive_uniq_id = %s", tostring(body.motive_uniq_id))
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  protocol_data.lock_state = body.lock_state and 1 or 0
  self.ParentSubModule:Call(lua_obj, callback, {
    result = 0,
    motive_uniq_id = body.motive_uniq_id,
    lock_state = body.lock_state
  })
end

function s_UINT_FNW_MotiveData:AddMotive(motive_id_list, reason)
  local motive_data_list = {}
  for _, motive_id in ipairs(motive_id_list) do
    local motive_data = self:_BuildCmdMotiveData(motive_id)
    motive_data_list[#motive_data_list + 1] = motive_data
    self._motive_data_list[#self._motive_data_list + 1] = motive_data
  end
  if #motive_data_list < 1 then
    return false
  end
  self:_Notify_Add(motive_data_list, reason or _SP.MsgEnum.EnmItemReason.ENM_ITEM_CHANGE_NORMAL)
  return true
end

function s_UINT_FNW_MotiveData:RemoveMotive(motive_unique_id_list, reason)
  local removed_motive_unique_id_list = {}
  for _, motive_unique_id in ipairs(motive_unique_id_list) do
    for index, motive_data in ipairs(self._motive_data_list) do
      if motive_data.motive_uniq_id == motive_unique_id then
        table.remove(self._motive_data_list, index)
        removed_motive_unique_id_list[#removed_motive_unique_id_list + 1] = motive_unique_id
        break
      end
    end
  end
  if #removed_motive_unique_id_list < 1 then
    return false
  end
  self:_Notify_Remove(removed_motive_unique_id_list, reason or _SP.MsgEnum.EnmItemReason.ENM_ITEM_CHANGE_NORMAL)
  return true
end

return s_UINT_FNW_MotiveData
