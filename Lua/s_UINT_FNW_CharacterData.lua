local s_UINT_FNW_CharacterData = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_UINT_FNW_CharacterData:OnConstruct()
  self.P_CharacterTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_CharacterTable)
  if self.P_CharacterTable == nil then
    _SP.Logger.LogCfgError("P_CharacterTable", nil, nil, "s_UINT_FNW_CharacterData:OnConstruct: P_CharacterTable not found !")
  end
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_RES_CHARACTER_LEVEL_UP.cmd, self, self.FakeResponse_Character_LevelUp)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_CHARACTER_LEVEL_BREAK.cmd, self, self.FakeResponse_Character_LevelBreak)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_CHARACTER_BREAK_REWARD_CLAIM.cmd, self, self.FakeResponse_Character_BreakRewardClaim)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_OUTSIDE_ATTRIB_DETAILS_QUERY_RSP.cmd, self, self.FakeResponse_OutsideAttributeDetails)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_CHARACTER_CHANGE_SKIN_RSP.cmd, self, self.FakeResponse_Character_ChangeSkin)
end

function s_UINT_FNW_CharacterData:OnInitialize()
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if nil ~= PlayerDetailDataModule then
    self.CharacterDataSystem = PlayerDetailDataModule:GetSubModuleSystem("CharacterData")
  end
  self.BagTestSystem = self:GetSubModuleOtherSystem("BagData")
  self.OutsideAttributeModule = self:GetOtherSubModule("OutsideAttribute")
  if nil == self.OutsideAttributeModule then
    _SP.Logger.LogWarn("s_UINT_FNW_CharacterData:OnInitialize: SubModule \"OutsideAttribute\" not found !")
  end
  local P_CharacterSkinTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_CharacterSkinTable)
  if nil ~= P_CharacterSkinTable then
    local skin_id_list = {}
    for _, row in pairs(P_CharacterSkinTable) do
      if nil ~= row.UnlockItemID then
        skin_id_list[#skin_id_list + 1] = row.ID
      end
    end
    self:UnlockCharacterSkins(skin_id_list)
  end
end

function s_UINT_FNW_CharacterData:OnUnInitialize()
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_RES_CHARACTER_LEVEL_UP.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_CHARACTER_LEVEL_BREAK.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_CHARACTER_BREAK_REWARD_CLAIM.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_OUTSIDE_ATTRIB_DETAILS_QUERY_RSP.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_CHARACTER_CHANGE_SKIN_RSP.cmd)
end

local character_inst_id = 0

function s_UINT_FNW_CharacterData:_BuildCharacterData(character_id, level, exp, break_level)
  character_inst_id = character_inst_id + 1
  return {
    inst_id = character_inst_id,
    character_id = character_id,
    level = level or 1,
    exp = exp or 0,
    break_level = break_level or 0,
    claimed_break_lvs = {},
    motive_uniq_id = 0
  }
end

function s_UINT_FNW_CharacterData:_BuildCharacterDataFromCurrent(inst_id)
  if self.CharacterDataSystem == nil then
    return nil
  end
  local character_data = self.CharacterDataSystem:GetCharacterBaseInfo(inst_id)
  if nil == character_data then
    return nil
  end
  return {
    inst_id = inst_id,
    character_id = character_data.character_id,
    level = character_data.level,
    exp = character_data.exp,
    break_level = character_data.break_level,
    claimed_break_lvs = _SP.DeepCopyTable(character_data.claimed_break_lvs, {}),
    motive_uniq_id = character_data.motive_uniq_id,
    skin_id = character_data.skin_id or 0
  }
end

function s_UINT_FNW_CharacterData:_BuildOutsideAttributeSourceList(outside_attribute_data)
  local source_element_map = {}
  for attrib_source, total_base in pairs(outside_attribute_data.ModValue_Base or {}) do
    source_element_map[attrib_source] = {
      attrib_source = attrib_source,
      total_base = total_base,
      total_add = 0,
      total_multi = 0
    }
  end
  for attrib_source, total_add in pairs(outside_attribute_data.ModValue_Add or {}) do
    local source_element = source_element_map[attrib_source]
    if nil == source_element then
      source_element = {
        attrib_source = attrib_source,
        total_base = 0,
        total_add = 0,
        total_multi = 0
      }
      source_element_map[attrib_source] = source_element
    end
    source_element.total_add = total_add
  end
  for attrib_source, total_multi in pairs(outside_attribute_data.ModValue_Multi or {}) do
    local source_element = source_element_map[attrib_source]
    if nil == source_element then
      source_element = {
        attrib_source = attrib_source,
        total_base = 0,
        total_add = 0,
        total_multi = 0
      }
      source_element_map[attrib_source] = source_element
    end
    source_element.total_multi = total_multi
  end
  local source_list = {}
  for _, source_element in pairs(source_element_map) do
    source_list[#source_list + 1] = source_element
  end
  _SP.SPUtil.SortByField(source_list, "attrib_source", true)
  return source_list
end

function s_UINT_FNW_CharacterData:_BuildOutsideAttributeDetailList(attribute_data_map)
  local detail_list = {}
  for _, outside_attribute_data in pairs(attribute_data_map) do
    local attrib_type = outside_attribute_data:GetBaseEnum()
    if nil ~= attrib_type then
      detail_list[#detail_list + 1] = {
        attrib_type = attrib_type,
        sources = self:_BuildOutsideAttributeSourceList(outside_attribute_data)
      }
    end
  end
  _SP.SPUtil.SortByField(detail_list, "attrib_type", true)
  return detail_list
end

function s_UINT_FNW_CharacterData:FakeResponse_OutsideAttributeDetails(lua_obj, callback, body)
  if type(body) ~= "table" or type(body.inst_id) ~= "number" or body.inst_id <= 0 then
    _SP.Logger.LogWarn("s_UINT_FNW_CharacterData:FakeResponse_OutsideAttributeDetails: Invalid request body !")
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  if self.OutsideAttributeModule == nil then
    _SP.Logger.LogWarn("s_UINT_FNW_CharacterData:FakeResponse_OutsideAttributeDetails: SubModule \"OutsideAttribute\" not found !")
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  local attribute_data_map = self.OutsideAttributeModule:GetCharacterAttributeDataMap(body.inst_id)
  if nil == attribute_data_map then
    attribute_data_map = self.OutsideAttributeModule:GetTempCharacterAttributeDataMap(body.inst_id)
  end
  if nil == attribute_data_map then
    _SP.Logger.LogWarn("s_UINT_FNW_CharacterData:FakeResponse_OutsideAttributeDetails: Attribute data not found by inst_id = %s !", tostring(body.inst_id))
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  self.ParentSubModule:Call(lua_obj, callback, {
    result = 0,
    inst_id = body.inst_id,
    data = self:_BuildOutsideAttributeDetailList(attribute_data_map)
  })
end

function s_UINT_FNW_CharacterData:FakeResponse_Character_LevelUp(lua_obj, callback, body)
  if self.CharacterDataSystem == nil then
    _SP.Logger.LogWarn("s_UINT_FNW_CharacterData:FakeResponse_Character_LevelUp: System \"CharacterData\" not found !")
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  local character_data = self:_BuildCharacterDataFromCurrent(body.inst_id)
  if nil == character_data then
    _SP.Logger.LogWarn("s_UINT_FNW_CharacterData:FakeResponse_Character_LevelUp: Character data not found by inst_id = %s !", tostring(body.inst_id))
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  local total_exp, _, dest_level, dest_exp = self.CharacterDataSystem:GetDestLevelByExpItem(body.inst_id, body.items)
  if nil == total_exp or nil == dest_level or nil == dest_exp then
    _SP.Logger.LogWarn("s_UINT_FNW_CharacterData:FakeResponse_Character_LevelUp: Calculate dest level failed ! Cost item list: %s", _SP.TableToString(body.items, 3))
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  local valid_exp = dest_exp - character_data.exp
  for level = character_data.level, dest_level - 1 do
    valid_exp = valid_exp + self.CharacterDataSystem:GetMaxExpFromTable(character_data.character_id, level)
  end
  local recycle_items = {}
  local recycle_exp = total_exp - valid_exp
  local exp_item_list = self.CharacterDataSystem:GetExpItemList()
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
  character_data.level = dest_level
  character_data.exp = dest_exp
  self.ParentSubModule:Call(lua_obj, callback, {
    result = 0,
    current_data = character_data,
    recycle_items = recycle_items
  })
end

function s_UINT_FNW_CharacterData:FakeResponse_Character_LevelBreak(lua_obj, callback, body)
  if self.CharacterDataSystem == nil then
    _SP.Logger.LogWarn("s_UINT_FNW_CharacterData:FakeResponse_Character_LevelBreak: System \"CharacterData\" not found !")
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  local character_data = self:_BuildCharacterDataFromCurrent(body.inst_id)
  if nil == character_data then
    _SP.Logger.LogWarn("s_UINT_FNW_CharacterData:FakeResponse_Character_LevelBreak: Character data not found by inst_id = %s !", tostring(body.inst_id))
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  if not self.CharacterDataSystem:IsNeedBreak(body.inst_id, true) then
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  character_data.break_level = math.min(character_data.break_level + 1, self.CharacterDataSystem:GetMaxBreakLevelFromTable(character_data.character_id))
  self.ParentSubModule:Call(lua_obj, callback, {result = 0, current_data = character_data})
end

function s_UINT_FNW_CharacterData:FakeResponse_Character_BreakRewardClaim(lua_obj, callback, body)
  _SP.Logger.LogWithGFrameNumber("s_UINT_FNW_CharacterData:FakeResponse_Character_BreakRewardClaim: inst_id = %s, break_lv = %s", tostring(body and body.inst_id), tostring(body and body.break_lv))
  if self.CharacterDataSystem == nil or type(body) ~= "table" then
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  local character_data = self:_BuildCharacterDataFromCurrent(body.inst_id)
  if nil == character_data or type(body.break_lv) ~= "number" or body.break_lv < 0 or 0 ~= body.break_lv % 1 or body.break_lv > character_data.break_level then
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  for _, claimed_break_lv in ipairs(character_data.claimed_break_lvs) do
    if claimed_break_lv == body.break_lv then
      self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
      return
    end
  end
  character_data.claimed_break_lvs[#character_data.claimed_break_lvs + 1] = body.break_lv
  self.ParentSubModule:Call(lua_obj, callback, {result = 0, current_data = character_data})
end

function s_UINT_FNW_CharacterData:FakeResponse_Character_ChangeSkin(lua_obj, callback, body)
  if type(body) ~= "table" or type(body.inst_id) ~= "number" or "number" ~= type(body.skin_id) then
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  self.ParentSubModule:Call(lua_obj, callback, {
    result = 0,
    inst_id = body.inst_id,
    skin_id = body.skin_id
  })
end

function s_UINT_FNW_CharacterData:UnlockCharacterSkins(skin_id_list)
  if self.CharacterDataSystem ~= nil then
    local notify = rawget(self.CharacterDataSystem, "_Notify_SkinUnlock")
    if type(notify) == "function" then
      notify(self.CharacterDataSystem, {unlocked_skin_ids = skin_id_list})
    end
  end
end

function s_UINT_FNW_CharacterData:AddCharacter(character_id)
  local convert_items = {}
  if self.CharacterDataSystem == nil then
    _SP.Logger.LogWarn("s_UINT_FNW_CharacterData:SetCharacterMotive: System \"CharacterData\" not found !")
    return convert_items
  end
  local character_data_map = self.CharacterDataSystem:GetCharacterList()
  for _, character_data in pairs(character_data_map) do
    if character_data.character_id == character_id then
      local character_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CharacterTable, character_id)
      if nil ~= character_cfg and type(character_cfg.Awaken_Item_Id) == "number" and nil ~= _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ItemTable, character_cfg.Awaken_Item_Id) then
        convert_items[#convert_items + 1] = self.BagTestSystem:BuildItemIdCount(character_cfg.Awaken_Item_Id, 1)
      end
      return convert_items
    end
  end
  local Notify_NewComer = rawget(self.CharacterDataSystem, "Notify_NewComer")
  if type(Notify_NewComer) ~= "function" then
    _SP.Logger.LogWarn("s_UINT_FNW_CharacterData:AddCharacter: Function \"Notify_NewComer\" not found !")
    return convert_items
  end
  self.ParentSubModule:Call(self.CharacterDataSystem, Notify_NewComer, {
    characters = {
      self:_BuildCharacterData(character_id)
    }
  })
  return convert_items
end

function s_UINT_FNW_CharacterData:SetCharacterMotive(inst_id, motive_uniq_id)
  if self.CharacterDataSystem == nil then
    _SP.Logger.LogWarn("s_UINT_FNW_CharacterData:SetCharacterMotive: System \"CharacterData\" not found !")
    return
  end
  local character_data = self:_BuildCharacterDataFromCurrent(inst_id)
  if nil == character_data then
    _SP.Logger.LogWarn("s_UINT_FNW_CharacterData:SetCharacterMotive: Character data not found by inst_id = %s", tostring(inst_id))
    return
  end
  if character_data.motive_uniq_id == motive_uniq_id then
    _SP.Logger.LogWarn("s_UINT_FNW_CharacterData:SetCharacterMotive: Motive %s already equipped by character %s", tostring(motive_uniq_id), tostring(inst_id))
    return
  end
  character_data.motive_uniq_id = motive_uniq_id
  local Notify_CharacterData = rawget(self.CharacterDataSystem, "Notify_CharacterData")
  if type(Notify_CharacterData) ~= "function" then
    _SP.Logger.LogWarn("s_UINT_FNW_CharacterData:SetCharacterMotive: Function \"Notify_CharacterData\" not found !")
    return
  end
  self.ParentSubModule:Call(self.CharacterDataSystem, Notify_CharacterData, {
    characters = {character_data}
  })
end

return s_UINT_FNW_CharacterData
