local s_CSM_PCL_LimitData = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_PCL_LimitData:OnConstruct()
  self._count_map = {}
  self._const_count_map = _SP.SPUtil.MakeConst(self._count_map)
  self._full_data_event_id = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_LIMIT_GROUP_RES.cmd, self, self._Response_FullData)
  self._update_data_event_id = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_LIMIT_GROUP_NTF.cmd, self, self._Notify_UpdateData)
  self._count_changed_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function s_CSM_PCL_LimitData:OnInitializeNetworkData(waiting_list)
  if not _SP.NetWork:IsNetMode() then
    return
  end
  self:Request_FullData()
  self._full_data_waiting_handle = waiting_list:RegisterWaitingList("s_CSM_PCL_LimitData")
end

function s_CSM_PCL_LimitData:OnInitialize()
end

function s_CSM_PCL_LimitData:OnUnInitialize()
  _SP.NetWork:UnRegisterNetHandler(self._full_data_event_id)
  _SP.NetWork:UnRegisterNetHandler(self._update_data_event_id)
  _SP.SPUtil.ResetTable(self._count_map)
  if self._full_data_waiting_handle ~= nil then
    self._full_data_waiting_handle:OnWaitingOver()
    self._full_data_waiting_handle = nil
  end
end

function s_CSM_PCL_LimitData:Request_FullData(local_resp)
  _SP.Logger.LogWithGFrameNumber("s_CSM_PCL_LimitData:Request_FullData")
  local body = self.ParentSubModule:BorrowTempTable()
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_LIMIT_GROUP_REQ, body, false, nil ~= local_resp, local_resp)
  self.ParentSubModule:ReturnTempTable(body)
  return true
end

function s_CSM_PCL_LimitData:_Response_FullData(msg)
  if self._full_data_waiting_handle ~= nil then
    self._full_data_waiting_handle:OnWaitingOver()
    self._full_data_waiting_handle = nil
  end
  if 0 ~= msg.result then
    self.ParentSubModule:OnProtocolErrorCode("s_CSM_PCL_LimitData:_Response_FullData", msg.result)
    return
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_PCL_LimitData:_Response_FullData")
  _SP.SPUtil.ResetTable(self._count_map)
  for _, group in ipairs(msg.groups) do
    self._count_map[group.id] = group.count
  end
end

function s_CSM_PCL_LimitData:_Notify_UpdateData(msg)
  _SP.Logger.LogWithGFrameNumber("s_CSM_PCL_LimitData:_Notify_UpdateData")
  local changed_map = self.ParentSubModule:BorrowTempTable()
  for _, group in ipairs(msg.groups) do
    changed_map[group.id] = group.count
    self._count_map[group.id] = group.count
  end
  self._count_changed_delegate:Broadcast(changed_map)
  self.ParentSubModule:ReturnTempTable(changed_map)
end

function s_CSM_PCL_LimitData:GetLimitGroupTable(try)
  local table = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_LimitGroupTable)
  if nil == table and not try then
    _SP.Logger.LogCfgError("P_LimitGroupTable", nil, nil, "s_CSM_PCL_LimitData:GetLimitGroupTable: P_LimitGroupTable not found")
  end
  return table
end

function s_CSM_PCL_LimitData:GetLimitGroupConfig(limit_group_id, try)
  local row = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_LimitGroupTable, limit_group_id)
  if nil == row and not try then
    _SP.Logger.LogCfgError("P_LimitGroupTable", limit_group_id, nil, "s_CSM_PCL_LimitData:GetLimitGroupConfig: P_LimitGroupTable row not found by ID = %s", tostring(limit_group_id))
  end
  return row
end

function s_CSM_PCL_LimitData:GetMaxCount(limit_group_id, try)
  local limit_group_cfg = self:GetLimitGroupConfig(limit_group_id, try)
  return nil ~= limit_group_cfg and limit_group_cfg.RewardLimit or 0
end

function s_CSM_PCL_LimitData:GetCurrentCountMap()
  return self._const_count_map
end

function s_CSM_PCL_LimitData:GetCurrentCount(limit_group_id)
  return self._count_map[limit_group_id] or 0
end

function s_CSM_PCL_LimitData:GetRemainCount(limit_group_id)
  return math.max(self:GetMaxCount(limit_group_id) - self:GetCurrentCount(limit_group_id), 0)
end

function s_CSM_PCL_LimitData:RegisterCountChangedDelegate(lua_object, callback, ...)
  return self._count_changed_delegate:Register(lua_object, callback, ...)
end

function s_CSM_PCL_LimitData:UnRegisterCountChangedDelegate(bind_id)
  self._count_changed_delegate:UnRegister(bind_id)
end

return s_CSM_PCL_LimitData
