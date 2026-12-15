local s_CSM_IC_Stamina = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_IC_Stamina:OnConstruct()
  self._stamina_current = 0
  self._stamina_full_time = 0
  self._stamina_changed_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._rsp_event_id = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_INTEL_RISK_VALUE_RSP.cmd, self, self._Response_Stamina)
  self._ntf_event_id = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_INTEL_RISK_VALUE_NTF.cmd, self, self._Notify_Stamina)
end

function s_CSM_IC_Stamina:OnInitializeNetworkData(waiting_list)
  if not _SP.NetWork:IsNetMode() then
    return
  end
  self:Request_Stamina(true)
  self._stamina_data_waiting_handle = waiting_list:RegisterWaitingList("IntelCenterStamina")
end

function s_CSM_IC_Stamina:OnInitialize()
end

function s_CSM_IC_Stamina:OnUnInitialize()
  _SP.NetWork:UnRegisterNetHandler(self._ntf_event_id)
  _SP.NetWork:UnRegisterNetHandler(self._rsp_event_id)
  if self._stamina_data_waiting_handle ~= nil then
    self._stamina_data_waiting_handle:OnWaitingOver()
    self._stamina_data_waiting_handle = nil
  end
end

function s_CSM_IC_Stamina:Request_Stamina(no_broadcast, local_resp)
  _SP.Logger.LogWithGFrameNumber("s_CSM_IC_Stamina:Request_Stamina: %s", tostring(no_broadcast))
  self._no_broadcast = no_broadcast
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_INTEL_RISK_VALUE_REQ, {}, false, nil ~= local_resp, local_resp)
  return true
end

function s_CSM_IC_Stamina:_Response_Stamina(msg)
  if self._stamina_data_waiting_handle ~= nil then
    self._stamina_data_waiting_handle:OnWaitingOver()
    self._stamina_data_waiting_handle = nil
  end
  if 0 ~= msg.result then
    self.ParentSubModule:OnProtocolErrorCode("s_CSM_IC_Stamina:_Response_Stamina", msg.result)
    self._no_broadcast = nil
    return
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_IC_Stamina:_Response_Stamina: %s, %s", tostring(msg.risk_value), tostring(msg.full_recover_time))
  local stamina_before, capacity_before
  if nil == self._no_broadcast then
    capacity_before = self:GetStaminaCapacity()
    stamina_before = self:GetCurrentStamina()
  end
  self._stamina_current = msg.risk_value
  self._stamina_full_time = msg.full_recover_time
  if nil ~= msg.risk_capacity and msg.risk_capacity > 0 then
    self._stamina_capacity_server = msg.risk_capacity
  end
  if nil ~= stamina_before then
    local stamina_current = self:GetCurrentStamina()
    local capacity_current = self:GetStaminaCapacity()
    if stamina_current ~= stamina_before or capacity_current ~= capacity_before then
      self._stamina_changed_delegate:Broadcast(stamina_current, stamina_before)
    end
  end
  self._no_broadcast = nil
end

function s_CSM_IC_Stamina:_Notify_Stamina(msg)
  _SP.Logger.LogWithGFrameNumber("s_CSM_IC_Stamina:_Notify_Stamina: %s, %s", tostring(msg.risk_value), tostring(msg.full_recover_time))
  local capacity_before = self:GetStaminaCapacity()
  local stamina_before = self:GetCurrentStamina()
  self._stamina_current = msg.risk_value
  self._stamina_full_time = msg.full_recover_time
  if msg.risk_capacity ~= nil and msg.risk_capacity > 0 then
    self._stamina_capacity_server = msg.risk_capacity
  end
  local stamina_current = self:GetCurrentStamina()
  local capacity_current = self:GetStaminaCapacity()
  if stamina_current ~= stamina_before or capacity_current ~= capacity_before then
    self._stamina_changed_delegate:Broadcast(stamina_current, stamina_before)
  end
end

function s_CSM_IC_Stamina:GetStaminaRecoverSeconds()
  if self._stamina_recover_seconds == nil then
    self._stamina_recover_seconds = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.P_IntelCenterConfig, _SP.DataManager.DataEnumTypeConfig.IntelCommType.RiskRocoverTime))
  end
  return self._stamina_recover_seconds
end

function s_CSM_IC_Stamina:GetStaminaCapacity()
  if self._stamina_capacity_server ~= nil then
    return self._stamina_capacity_server
  end
  if nil == self._stamina_capacity then
    self._stamina_capacity = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.P_IntelCenterConfig, _SP.DataManager.DataEnumTypeConfig.IntelCommType.RiskCapacity))
  end
  return self._stamina_capacity
end

function s_CSM_IC_Stamina:GetStaminaLimit()
  if self._stamina_limit == nil then
    self._stamina_limit = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.P_IntelCenterConfig, _SP.DataManager.DataEnumTypeConfig.IntelCommType.RiskLimit))
  end
  return self._stamina_limit
end

function s_CSM_IC_Stamina:GetStaminaRestoreItemID()
  if self._stamina_restore_item_id == nil then
    self._stamina_restore_item_id = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.P_IntelCenterConfig, _SP.DataManager.DataEnumTypeConfig.IntelCommType.AddRiskItemID))
  end
  return self._stamina_restore_item_id
end

function s_CSM_IC_Stamina:GetStaminaRecoverFullTimestamp()
  return self._stamina_full_time
end

function s_CSM_IC_Stamina:GetCurrentStamina()
  local result = self._stamina_current
  local capacity = self:GetStaminaCapacity()
  if nil == capacity then
    return result
  end
  if capacity <= self._stamina_current then
    return result
  end
  local now = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
  if nil == now then
    return result
  end
  local remaining_seconds = self._stamina_full_time - now
  if remaining_seconds > 0 then
    local recover_seconds = self:GetStaminaRecoverSeconds()
    if nil == recover_seconds then
      return result
    end
    result = capacity - math.ceil(remaining_seconds / recover_seconds)
  else
    result = math.max(self._stamina_current, capacity)
  end
  return result
end

function s_CSM_IC_Stamina:RegisterStaminaChangedDelegate(lua_object, callback, ...)
  return self._stamina_changed_delegate:Register(lua_object, callback, ...)
end

function s_CSM_IC_Stamina:UnRegisterStaminaChangedDelegate(bind_id)
  self._stamina_changed_delegate:UnRegister(bind_id)
end

return s_CSM_IC_Stamina
