local GameplayEntryData = require("Module/CommonSubModule/SubModule_IntelCenter/Data/GameplayEntryData")
local s_CSM_IC_Gameplay = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_IC_Gameplay:OnConstruct()
  self._gameplay_entry_map = {}
  self._gameplay_entry_list = {}
  self._const_gameplay_entry_list = _SP.SPUtil.MakeConst(self._gameplay_entry_list)
  self._system_function_type_map = {}
  self._gameplay_npc_map = {}
  local C_GameplayEntryTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_GameplayEntryTable)
  if nil ~= C_GameplayEntryTable then
    for id, row in pairs(C_GameplayEntryTable) do
      local data = GameplayEntryData.New(row)
      self._gameplay_entry_map[id] = data
      self._gameplay_entry_list[#self._gameplay_entry_list + 1] = data:Const()
      if nil ~= row.SystemFunctionType then
        self._system_function_type_map[row.SystemFunctionType] = id
      end
    end
  end
  local C_GameplayNPCTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_GameplayNPCTable)
  if nil ~= C_GameplayNPCTable then
    local map = {}
    for _, row in pairs(C_GameplayNPCTable) do
      if nil ~= row.EntryID and nil ~= row.NPCID and nil ~= self._gameplay_entry_map[row.EntryID] then
        if nil == self._gameplay_npc_map[row.NPCID] then
          local npc_list = map[row.EntryID]
          if nil == npc_list then
            npc_list = {}
            map[row.EntryID] = npc_list
          end
          npc_list[#npc_list + 1] = row.NPCID
          self._gameplay_npc_map[row.NPCID] = row
        else
          _SP.Logger.LogWarn("s_CSM_IC_Gameplay:OnConstruct: NPC %s has already matched entry %s, can't match another entry %s", tostring(row.NPCID), tostring(self._gameplay_npc_map[row.NPCID].EntryID), tostring(row.EntryID))
        end
      end
    end
    for entry_id, npc_list in pairs(map) do
      local data = self._gameplay_entry_map[entry_id]
      if nil ~= data then
        table.sort(npc_list)
        data:SetNPCList(npc_list)
      end
    end
  end
  self._favorite_changed_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._full_rsp_event_id = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_FAVORITE_GAMEPLAY_FULL_RSP.cmd, self, self._Response_FavoriteFullData)
  self._change_rsp_event_id = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_FAVORITE_GAMEPLAY_CHANGE_RSP.cmd, self, self._Response_FavoriteChange)
end

function s_CSM_IC_Gameplay:OnInitializeNetworkData(waiting_list)
  if not _SP.NetWork:IsNetMode() then
    return
  end
  self:Request_FavoriteFullData()
  self._data_waiting_handle = waiting_list:RegisterWaitingList("IntelCenterGameplay")
end

function s_CSM_IC_Gameplay:OnInitialize()
end

function s_CSM_IC_Gameplay:OnUnInitialize()
  _SP.NetWork:UnRegisterNetHandler(self._change_rsp_event_id)
  _SP.NetWork:UnRegisterNetHandler(self._full_rsp_event_id)
  if self._data_waiting_handle ~= nil then
    self._data_waiting_handle:OnWaitingOver()
    self._data_waiting_handle = nil
  end
  _SP.SPUtil.ResetTable(self._gameplay_entry_map)
  _SP.SPUtil.ResetTable(self._gameplay_entry_list)
  _SP.SPUtil.ResetTable(self._system_function_type_map)
  _SP.SPUtil.ResetTable(self._gameplay_npc_map)
end

function s_CSM_IC_Gameplay:Request_FavoriteFullData(local_resp)
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_FAVORITE_GAMEPLAY_FULL_REQ, {}, false, nil ~= local_resp, local_resp)
  return true
end

function s_CSM_IC_Gameplay:_Response_FavoriteFullData(msg)
  if self._data_waiting_handle ~= nil then
    self._data_waiting_handle:OnWaitingOver()
    self._data_waiting_handle = nil
  end
  if 0 ~= msg.result then
    self.ParentSubModule:OnProtocolErrorCode("s_CSM_IC_Gameplay:_Response_FavoriteFullData", msg.result)
    return
  end
  if nil ~= msg.favorite_ids then
    for _, id in ipairs(msg.favorite_ids) do
      local data = self:_GetEntryDataByID(id)
      if nil ~= data then
        data:SetFavorite(true)
      end
    end
  end
end

function s_CSM_IC_Gameplay:Request_FavoriteChange(entry_id, is_add, local_resp)
  if type(entry_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_IC_Gameplay:Request_FavoriteChange: entry_id is not a number, got %s", type(entry_id))
    return false
  end
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_FAVORITE_GAMEPLAY_CHANGE_REQ, {entry_id = entry_id, is_add = is_add}, true, nil ~= local_resp, local_resp)
  return true
end

function s_CSM_IC_Gameplay:_Response_FavoriteChange(msg)
  if 0 ~= msg.result then
    self.ParentSubModule:OnProtocolErrorCode("s_CSM_IC_Gameplay:_Response_FavoriteChange", msg.result)
    return
  end
  local data = self:_GetEntryDataByID(msg.entry_id)
  if nil ~= data then
    data:SetFavorite(msg.is_add)
  end
  self._favorite_changed_delegate:Broadcast(msg.entry_id, msg.is_add)
end

function s_CSM_IC_Gameplay:_GetEntryDataByID(id, try)
  local data = self._gameplay_entry_map[id]
  if nil == data and not try then
    _SP.Logger.LogWarn("s_CSM_IC_Gameplay:_GetEntryDataByID: data not found by ID = %s", tostring(id))
  end
  return data
end

function s_CSM_IC_Gameplay:_GetEntryDataBySystemFunctionType(system_function_type, try)
  local id = self._system_function_type_map[system_function_type]
  if nil == id then
    if not try then
      _SP.Logger.LogWarn("s_CSM_IC_Gameplay:_GetEntryDataBySystemFunctionType: ID not found by SystemFunctionType = %s", tostring(system_function_type))
    end
    return nil
  end
  return self:_GetEntryDataByID(id, try)
end

function s_CSM_IC_Gameplay._GameplayEntrySorter(left, right)
  local left_fav = left:IsFavorite()
  local right_fav = right:IsFavorite()
  if left_fav ~= right_fav then
    return left_fav
  end
  local left_unlock = left:IsUnlock()
  local right_unlock = right:IsUnlock()
  if left_unlock ~= right_unlock then
    return left_unlock
  end
  local left_order = left:GetOrder()
  local right_order = right:GetOrder()
  if left_order ~= right_order then
    return left_order < right_order
  end
  return left:GetID() < right:GetID()
end

function s_CSM_IC_Gameplay:_SortGameplayEntryList()
  table.sort(self._gameplay_entry_list, s_CSM_IC_Gameplay._GameplayEntrySorter)
end

function s_CSM_IC_Gameplay:GetGameplayEntryTable(try)
  local table = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_GameplayEntryTable)
  if nil == table and not try then
    _SP.Logger.LogCfgError("C_GameplayEntryTable", nil, nil, "s_CSM_IC_Gameplay:GetGameplayEntryTable: C_GameplayEntryTable not found")
  end
  return table
end

function s_CSM_IC_Gameplay:GetGameplayEntryConfig(id, try)
  local row = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_GameplayEntryTable, id)
  if nil == row and not try then
    _SP.Logger.LogCfgError("C_GameplayEntryTable", id, nil, "s_CSM_IC_Gameplay:GetGameplayEntryConfig: C_GameplayEntryTable row not found by ID = %s", tostring(id))
  end
  return row
end

function s_CSM_IC_Gameplay:GetGameplayNPCConfig(npc_id, try)
  local config = self._gameplay_npc_map[npc_id]
  if nil == config and not try then
    _SP.Logger.LogWarn("s_CSM_IC_Gameplay:GetGameplayNPCConfig: C_GameplayNPCTable row not found by NPC ID = %s", tostring(npc_id))
  end
  return config
end

function s_CSM_IC_Gameplay:GetGameplayNPCList(id, try)
  local data = self:_GetEntryDataByID(id, try)
  if nil == data then
    return nil
  end
  return data:GetNPCList()
end

function s_CSM_IC_Gameplay:GetGameplayEntryDataList(no_sort)
  if not no_sort then
    self:_SortGameplayEntryList()
  end
  return self._const_gameplay_entry_list
end

function s_CSM_IC_Gameplay:GetGameplayEntryData(id, try)
  local data = self:_GetEntryDataByID(id, try)
  if nil == data then
    return nil
  end
  return data:Const()
end

function s_CSM_IC_Gameplay:GetGameplayEntryDataBySystemFunctionType(system_function_type, try)
  local data = self:_GetEntryDataBySystemFunctionType(system_function_type, try)
  if nil == data then
    return nil
  end
  return data:Const()
end

function s_CSM_IC_Gameplay:GetGameplayEntryDataByNPCID(npc_id, try)
  local config = self:GetGameplayNPCConfig(npc_id, try)
  if nil == config then
    return nil
  end
  return self:GetGameplayEntryData(config.EntryID, try)
end

function s_CSM_IC_Gameplay:IsGameplayFavorite(id, try)
  local data = self:_GetEntryDataByID(id, try)
  if nil == data then
    return false
  end
  return data:IsFavorite()
end

function s_CSM_IC_Gameplay:IsGameplayFavoriteBySystemFunctionType(system_function_type, try)
  local data = self:_GetEntryDataBySystemFunctionType(system_function_type, try)
  if nil == data then
    return false
  end
  return data:IsFavorite()
end

function s_CSM_IC_Gameplay:SetGameplayStaminaCost(id, min, max)
  local data = self:_GetEntryDataByID(id)
  if nil == data then
    return
  end
  data:SetStaminaCost(min, max)
end

function s_CSM_IC_Gameplay:SetGameplayStaminaCostBySystemFunctionType(system_function_type, min, max)
  local data = self:_GetEntryDataBySystemFunctionType(system_function_type)
  if nil == data then
    return
  end
  data:SetStaminaCost(min, max)
end

function s_CSM_IC_Gameplay:GetGameplayStaminaCost(id, try)
  local data = self:_GetEntryDataByID(id, try)
  if nil == data then
    return 0, 0
  end
  return data:GetStaminaCostMin(), data:GetStaminaCostMax()
end

function s_CSM_IC_Gameplay:GetGameplayStaminaCostBySystemFunctionType(system_function_type, try)
  local data = self:_GetEntryDataBySystemFunctionType(system_function_type, try)
  if nil == data then
    return 0, 0
  end
  return data:GetStaminaCostMin(), data:GetStaminaCostMax()
end

function s_CSM_IC_Gameplay:RegisterFavoriteChangedDelegate(lua_object, callback, ...)
  return self._favorite_changed_delegate:Register(lua_object, callback, ...)
end

function s_CSM_IC_Gameplay:UnRegisterFavoriteChangedDelegate(bind_id)
  self._favorite_changed_delegate:UnRegister(bind_id)
end

return s_CSM_IC_Gameplay
