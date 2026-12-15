local s_CSM_CGB_Data = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_CGB_Data:OnConstruct(waitingList)
  self._current_character_id = 0
  self._tab_index = self.ParentSubModule.SubModuleConfig.TabIndex.Material
  self._owned_character_data_list = {}
  self._unowned_character_data_list = {}
  self._player_detail_data_module = self:GetOtherSubModule("PlayerDetailDataModule")
  self:_BuildCharacterDataLists()
end

function s_CSM_CGB_Data:OnInitialize(waitingList)
end

function s_CSM_CGB_Data:OnInitializeNetworkData(waitingList)
end

function s_CSM_CGB_Data:OnActive()
end

function s_CSM_CGB_Data:OnClear(waitingList)
end

function s_CSM_CGB_Data:OnUnInitialize()
end

function s_CSM_CGB_Data:_BuildCharacterDataLists()
  local player_detail_data_module = self:GetOtherSubModule("PlayerDetailDataModule")
  if nil == player_detail_data_module then
    _SP.Logger.LogError("s_CSM_CGB_Data:_BuildCharacterDataLists: PlayerDetailDataModule not found")
    return
  end
  local character_data_source = player_detail_data_module.CharacterDataSource
  local owned_character_data_map = player_detail_data_module:GetCharacterDataMap(character_data_source.Server)
  local owned_character_data_by_character_id = player_detail_data_module:BorrowTempTable()
  if nil ~= owned_character_data_map then
    for _, character_data in pairs(owned_character_data_map) do
      if nil == owned_character_data_by_character_id[character_data.character_id] then
        owned_character_data_by_character_id[character_data.character_id] = character_data
      end
    end
  end
  local character_id_list = player_detail_data_module:BorrowTempTable()
  player_detail_data_module:GetCharacterIDListByDisplayType(_SP.DataManager.DataEnumTypeConfig.CharacterDisplayType.Normal, character_id_list)
  for _, character_id in ipairs(character_id_list) do
    local character_data = owned_character_data_by_character_id[character_id]
    if nil ~= character_data then
      self._owned_character_data_list[#self._owned_character_data_list + 1] = character_data:Const()
    end
  end
  for index = #character_id_list, 1, -1 do
    character_id_list[index] = nil
  end
  player_detail_data_module:GetCharacterIDListByDisplayType(nil, character_id_list)
  for _, character_id in ipairs(character_id_list) do
    if nil == owned_character_data_by_character_id[character_id] then
      local character_data = player_detail_data_module:GetCharacterDataByTID(character_id, character_data_source.Preview)
      if nil ~= character_data then
        self._unowned_character_data_list[#self._unowned_character_data_list + 1] = character_data:Const()
      end
    end
  end
  player_detail_data_module:ReturnTempTable(character_id_list)
  player_detail_data_module:ReturnTempTable(owned_character_data_by_character_id)
end

function s_CSM_CGB_Data:GetCurrentCharacterID()
  return self._current_character_id
end

function s_CSM_CGB_Data:SetCurrentCharacterID(character_id)
  if self._current_character_id == character_id then
    return false
  end
  self._current_character_id = character_id
  return true
end

function s_CSM_CGB_Data:GetTabIndex()
  return self._tab_index
end

function s_CSM_CGB_Data:SetTabIndex(index)
  if self._tab_index == index then
    return false
  end
  self._tab_index = index
  return true
end

function s_CSM_CGB_Data:IsTabAvailable(index)
  local system_function_type = self.ParentSubModule.SubModuleConfig.TabSystemFunctionType[index]
  if nil == system_function_type then
    return false
  end
  if false == system_function_type then
    return true
  end
  return _SP.SystemFunctionController:IsSystemFunctionUnlock(system_function_type) and _SP.SystemFunctionController:IsSystemFunctionEnable(system_function_type)
end

function s_CSM_CGB_Data:GetOwnedCharacterDataList()
  return self._owned_character_data_list
end

function s_CSM_CGB_Data:GetUnownedCharacterDataList()
  return self._unowned_character_data_list
end

function s_CSM_CGB_Data:SortCharacterDataList(sort_type, sort_order, character_data_list)
  if self._player_detail_data_module == nil then
    _SP.Logger.LogError("s_CSM_CGB_Data:SortCharacterDataList: PlayerDetailData module not found")
    return
  end
  self._player_detail_data_module:SetCharacterSortData(_SP.DataManager.DataEnumTypeConfig.CharacterEntryType.Character, sort_type, sort_order)
  local sorter = self._player_detail_data_module:MakeCharacterSorter(_SP.DataManager.DataEnumTypeConfig.CharacterEntryType.Character, math.huge)
  table.sort(character_data_list, sorter)
end

return s_CSM_CGB_Data
