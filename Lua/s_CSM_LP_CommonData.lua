local s_CSM_LP_CommonData = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_LP_CommonData:OnConstruct()
  self.DataResponseHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_LOCK_PICKING_DATA_RSP.cmd, self, self.OnPinDataResponse)
  self.ActionResponseHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_LOCK_PICKING_ACTION_RSP.cmd, self, self.OnPinActionResponse)
  self.UpdateNotifyHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_LOCK_PICKING_UPDATE_NTF.cmd, self, self.OnUpdateNotify)
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.NetHandler_NetDisConnected = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.DisConnected, self, self.OnDisconnected)
  self.NetHandler_NetEstablished = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.OnEstablished)
  self.DataWaitingHandle = nil
  self.bDataRequestPending = false
  self.bActionRequestPending = false
  self.bDisconnected = false
  self.bDataReady = false
  self.LockPickingInfo = nil
  self.PendingPinActionReq = nil
  self.OnPinActionResponseEvent = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnLockPickingInfoUpdatedEvent = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function s_CSM_LP_CommonData:OnInitializeNetworkData(WaitingList)
  if _SP.NetWork:IsNetMode() then
    self:RequestPinData(WaitingList)
  end
end

function s_CSM_LP_CommonData:OnUnInitialize()
  self:_FinishDataWaiting()
  if self.DataResponseHandle ~= nil then
    _SP.NetWork:UnRegisterNetHandler(self.DataResponseHandle)
    self.DataResponseHandle = nil
  end
  if nil ~= self.ActionResponseHandle then
    _SP.NetWork:UnRegisterNetHandler(self.ActionResponseHandle)
    self.ActionResponseHandle = nil
  end
  if nil ~= self.UpdateNotifyHandle then
    _SP.NetWork:UnRegisterNetHandler(self.UpdateNotifyHandle)
    self.UpdateNotifyHandle = nil
  end
  if nil ~= self.NetHandler_NetDisConnected then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandler_NetDisConnected)
    self.NetHandler_NetDisConnected = nil
  end
  if nil ~= self.NetHandler_NetEstablished then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandler_NetEstablished)
    self.NetHandler_NetEstablished = nil
  end
  self.bDataRequestPending = false
  self.bActionRequestPending = false
  self.bDisconnected = false
  self.bDataReady = false
  self.LockPickingInfo = nil
  self.PendingPinActionReq = nil
  self.OnPinActionResponseEvent = nil
  self.OnLockPickingInfoUpdatedEvent = nil
end

function s_CSM_LP_CommonData:_FinishDataWaiting()
  if self.DataWaitingHandle ~= nil then
    self.DataWaitingHandle:OnWaitingOver()
    self.DataWaitingHandle = nil
  end
end

function s_CSM_LP_CommonData:_ApplyServerInfo(info)
  if type(info) ~= "table" then
    _SP.Logger.LogWarn("s_CSM_LP_CommonData: received invalid LockPickingInfo")
    return false
  end
  self.LockPickingInfo = _SP.DeepCopyTable(info, {})
  self.bDataReady = true
  return true
end

function s_CSM_LP_CommonData:RequestPinData(WaitingList)
  if not _SP.NetWork:IsNetMode() then
    return false
  end
  if nil ~= WaitingList then
    self:_FinishDataWaiting()
    self.DataWaitingHandle = WaitingList:RegisterWaitingList("LockPickingCommonData")
    self.bDataReady = false
  end
  if self.bDataRequestPending then
    return true
  end
  self.bDataRequestPending = true
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_LOCK_PICKING_DATA_REQ, {}, false)
  return true
end

function s_CSM_LP_CommonData:OnPinDataResponse(msg)
  self.bDataRequestPending = false
  self:_FinishDataWaiting()
  if type(msg) ~= "table" then
    _SP.Logger.LogWarn("s_CSM_LP_CommonData:OnPinDataResponse received invalid message")
    return
  end
  if 0 ~= msg.result then
    self.ParentSubModule:OnProtocolErrorCode(msg.result)
    if not self.bDataReady then
      _SP.Logger.LogWarn("s_CSM_LP_CommonData:OnPinDataResponse init failed, result=%s", tostring(msg.result))
    else
      _SP.Logger.LogWarn("s_CSM_LP_CommonData:OnPinDataResponse refresh failed, keep cache, result=%s", tostring(msg.result))
    end
    return
  end
  if not self:_ApplyServerInfo(msg.info) then
    if not self.bDataReady then
      _SP.Logger.LogWarn("s_CSM_LP_CommonData:OnPinDataResponse received invalid LockPickingInfo")
    else
      _SP.Logger.LogWarn("s_CSM_LP_CommonData:OnPinDataResponse invalid info, keep cache")
    end
  end
end

function s_CSM_LP_CommonData:RequestPinAction(LockInstanceID, DurabilityConsume, IsSuccess)
  if not _SP.NetWork:IsNetMode() or type(LockInstanceID) ~= "number" or type(DurabilityConsume) ~= "number" or type(IsSuccess) ~= "boolean" or LockInstanceID <= 0 or DurabilityConsume < 0 or LockInstanceID ~= math.floor(LockInstanceID) or DurabilityConsume ~= math.floor(DurabilityConsume) or self.bActionRequestPending then
    return false
  end
  self.PendingPinActionReq = {
    lock_instance_id = LockInstanceID,
    durability_consume = DurabilityConsume,
    is_success = IsSuccess
  }
  self.bActionRequestPending = true
  self:_SendPendingPinAction()
  return true
end

function s_CSM_LP_CommonData:OnPinActionResponse(msg)
  local bWasPending = self.bActionRequestPending
  self.bActionRequestPending = false
  self.PendingPinActionReq = nil
  if type(msg) ~= "table" then
    _SP.Logger.LogWarn("s_CSM_LP_CommonData:OnPinActionResponse received invalid message")
    if bWasPending and nil ~= self.OnPinActionResponseEvent then
      self.OnPinActionResponseEvent:Broadcast(-1, false, nil, false)
    end
    return
  end
  if 0 ~= msg.result and bWasPending then
    self.ParentSubModule:OnProtocolErrorCode(msg.result)
  end
  local bInfoApplied = self:_ApplyServerInfo(msg.info)
  if not bWasPending then
    return
  end
  local authoritativeInfo
  if bInfoApplied then
    authoritativeInfo = self:GetLockPickingInfo()
  end
  if nil ~= self.OnPinActionResponseEvent then
    self.OnPinActionResponseEvent:Broadcast(msg.result, msg.is_success == true, authoritativeInfo, true == msg.no_consume)
  end
end

function s_CSM_LP_CommonData:OnUpdateNotify(msg)
  if type(msg) ~= "table" then
    _SP.Logger.LogWarn("s_CSM_LP_CommonData:OnUpdateNotify received invalid message")
    return
  end
  if not self:_ApplyServerInfo(msg.info) or self.OnLockPickingInfoUpdatedEvent == nil then
    return
  end
  self.OnLockPickingInfoUpdatedEvent:Broadcast(self:GetLockPickingInfo())
end

function s_CSM_LP_CommonData:OnDisconnected()
  self.bDisconnected = true
  _SP.Logger.Log("s_CSM_LP_CommonData:OnDisconnected")
end

function s_CSM_LP_CommonData:OnEstablished()
  if not _SP.NetWork:IsNetMode() then
    return
  end
  if not self.bDisconnected then
    return
  end
  self.bDisconnected = false
  _SP.Logger.Log("s_CSM_LP_CommonData:OnEstablished reconnect, dataPending=%s actionPending=%s waiting=%s", tostring(self.bDataRequestPending), tostring(self.bActionRequestPending), tostring(self.DataWaitingHandle ~= nil))
  self.bDataRequestPending = false
  self:RequestPinData()
  self:_SendPendingPinAction()
end

function s_CSM_LP_CommonData:_SendPendingPinAction()
  if not self.bActionRequestPending or type(self.PendingPinActionReq) ~= "table" then
    return
  end
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_LOCK_PICKING_ACTION_REQ, self.PendingPinActionReq, true)
end

function s_CSM_LP_CommonData:IsDataReady()
  return self.bDataReady == true
end

function s_CSM_LP_CommonData:HasAvailablePin()
  if not self.bDataReady or type(self.LockPickingInfo) ~= "table" then
    return false
  end
  local pinInfo = self.LockPickingInfo.pin_info
  if type(pinInfo) ~= "table" then
    return false
  end
  return (tonumber(pinInfo.count) or 0) > 0 or (tonumber(pinInfo.durability) or 0) > 0
end

function s_CSM_LP_CommonData:GetLockPickingInfo()
  if not self.bDataReady or self.LockPickingInfo == nil then
    return nil
  end
  return _SP.DeepCopyTable(self.LockPickingInfo, {})
end

function s_CSM_LP_CommonData:RegisterPinActionResponse(LuaObject, Callback)
  if self.OnPinActionResponseEvent == nil then
    return nil
  end
  return self.OnPinActionResponseEvent:Register(LuaObject, Callback)
end

function s_CSM_LP_CommonData:UnRegisterPinActionResponse(BindID)
  if self.OnPinActionResponseEvent ~= nil and nil ~= BindID then
    self.OnPinActionResponseEvent:UnRegister(BindID)
  end
end

function s_CSM_LP_CommonData:RegisterLockPickingInfoUpdated(LuaObject, Callback)
  if self.OnLockPickingInfoUpdatedEvent == nil then
    return nil
  end
  return self.OnLockPickingInfoUpdatedEvent:Register(LuaObject, Callback)
end

function s_CSM_LP_CommonData:UnRegisterLockPickingInfoUpdated(BindID)
  if self.OnLockPickingInfoUpdatedEvent ~= nil and nil ~= BindID then
    self.OnLockPickingInfoUpdatedEvent:UnRegister(BindID)
  end
end

return s_CSM_LP_CommonData
