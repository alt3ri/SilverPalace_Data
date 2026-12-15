local s_Login_Queue_System = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local QueueDefines = require("Module/MainModule_LoginV1/SM_LoginV1_LoginV1/ModuleSystem/QueueDefines")
local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")

function s_Login_Queue_System:OnConstruct(WaitingList)
  self.LoginQueueNtfID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_LOGIN_QUEUE_NTF.cmd, self, self.OnGetLoginQueueNtf)
  self.DisConnectedID = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.DisConnected, self, self.OnDisConnectedDuringQueue)
  self.ReconnectingID = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.Reconnecting, self, self.OnReconnectingDuringQueue)
  self.OnEstablishID = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.OnReestablishedDuringQueue)
  self.ReconnectAckID = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.ReconnectAck, self, self.OnReconnectAckDuringQueue)
  self.NtfHeartbeat_Timer = nil
  self.bWaitingReconnect = false
  self.CurrentQueueIndex = -1
  self.RemainTime = 0
end

function s_Login_Queue_System:OnUnInitialize()
  if self.LoginQueueNtfID ~= nil then
    _SP.NetWork:UnRegisterNetHandler(self.LoginQueueNtfID)
    self.LoginQueueNtfID = nil
  end
  if nil ~= self.DisConnectedID then
    _SP.NetWork:UnRegisterNetHandler(self.DisConnectedID)
    self.DisConnectedID = nil
  end
  if nil ~= self.ReconnectingID then
    _SP.NetWork:UnRegisterNetHandler(self.ReconnectingID)
    self.ReconnectingID = nil
  end
  if nil ~= self.OnEstablishID then
    _SP.NetWork:UnRegisterNetHandler(self.OnEstablishID)
    self.OnEstablishID = nil
  end
  if nil ~= self.ReconnectAckID then
    _SP.NetWork:UnRegisterNetHandler(self.ReconnectAckID)
    self.ReconnectAckID = nil
  end
  self:StopNtfHeartbeatTimer()
  if nil ~= self.VersionCheckedID then
    _SP.VersionUpdateManager.VersionQuery:UnregisterDelVersionChecked(self.VersionCheckedID)
    self.VersionCheckedID = nil
  end
  if nil ~= self.ResetHandlerID then
    self:GetFlowAbortSystem():UnregisterResetHandler(self.ResetHandlerID)
    self.ResetHandlerID = nil
  end
  if _SP.GEnv.AuthRequired then
    if self.OnHeLoginOutHandle then
      _SP.VersionUpdateManager.Authentic.OnHeLogoutDelegate:UnRegister(self.OnHeLoginOutHandle)
    end
    self.OnHeLoginOutHandle = nil
  end
  local SysLoginV1 = _SP.ModuleManager.CurrentModule.SubModules.LoginV1.SubSystems.SystemV1
  if self.serverInfoUpdateCbId and SysLoginV1 then
    SysLoginV1:UnregisterDelServerInfoReceived(self.serverInfoUpdateCbId)
    self.serverInfoUpdateCbId = nil
  end
  if self.abortLoginId and SysLoginV1 then
    SysLoginV1:UnregisterDelAbortLogin(self.abortLoginId)
    self.abortLoginId = nil
  end
end

function s_Login_Queue_System:OnInitialize(WaitingList)
  _SP.Logger.Log("[LoginProcedure] s_Login_Queue_System:OnInitialize")
  self.State = QueueDefines.State.Default
  _SP.VersionUpdateManager.VersionQuery:Reset()
  self.DelEnterQueue = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.DelUpdateQueueInfo = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.DelQuitQueueCompleted = _SP.DeclarationUtil.LuaMultiCastDelegate()
  if _SP.GEnv.AuthRequired then
    self.OnHeLoginOutHandle = _SP.VersionUpdateManager.Authentic.OnHeLogoutDelegate:Register(self, self.OnHeLoginOut)
  end
  local SysLoginV1 = _SP.ModuleManager.CurrentModule.SubModules.LoginV1.SubSystems.SystemV1
  if SysLoginV1 then
    self.serverInfoUpdateCbId = SysLoginV1:RegisterDelServerInfoReceived(self, self.OnUpdateServerList)
    self.abortLoginId = SysLoginV1:RegisterDelAbortLogin(self, self.OnAbortLogin)
  end
  self.VersionCheckedID = _SP.VersionUpdateManager.VersionQuery:RegisterDelVersionChecked(self, self.OnVersionChecked)
  self.ResetHandlerID = self:GetFlowAbortSystem():RegisterResetHandler(self, self.OnLoginFlowReset)
end

function s_Login_Queue_System:OnCoreTick(DeltaTime)
  if self.NtfHeartbeat_Timer ~= nil then
    self.NtfHeartbeat_Timer:TickEvent(DeltaTime)
  end
end

function s_Login_Queue_System:TryUpdateState(newState)
  if self.State == QueueDefines.State.QueueFinished then
    return
  end
  self.State = newState
end

function s_Login_Queue_System:RestartNtfHeartbeatTimer()
  self:StopNtfHeartbeatTimer()
  self.NtfHeartbeat_Timer = _SP.DeclarationUtil.LuaTimerEvent()
  self.NtfHeartbeat_Timer:Bind(self, self.OnNtfHeartbeatTimeout)
  self.NtfHeartbeat_Timer:Start(false, QueueDefines.NtfHeartbeatTimeoutSec)
end

function s_Login_Queue_System:StopNtfHeartbeatTimer()
  if self.NtfHeartbeat_Timer ~= nil then
    self.NtfHeartbeat_Timer:UnBind()
    self.NtfHeartbeat_Timer = nil
  end
end

function s_Login_Queue_System:OnNtfHeartbeatTimeout()
  _SP.Logger.LogWarn(string.format("[LoginProcedure] s_Login_Queue_System:OnNtfHeartbeatTimeout - no NTF for %ss, treating as disconnect", tostring(QueueDefines.NtfHeartbeatTimeoutSec)))
  self:GetFlowAbortSystem():Terminate(1010000120)
end

function s_Login_Queue_System:OnDisConnectedDuringQueue(info)
  if self.State == QueueDefines.State.Default then
    return
  end
  _SP.Logger.LogWarn("[LoginProcedure] s_Login_Queue_System:OnDisConnectedDuringQueue state=" .. tostring(self.State))
  self:GetFlowAbortSystem():Terminate(1010000120, info)
end

function s_Login_Queue_System:OnReconnectingDuringQueue(info)
  if self.State == QueueDefines.State.Default then
    return
  end
  _SP.Logger.LogWarn("[LoginProcedure] s_Login_Queue_System:OnReconnectingDuringQueue state=" .. tostring(self.State))
  self.bWaitingReconnect = true
  self:StopNtfHeartbeatTimer()
end

function s_Login_Queue_System:OnReestablishedDuringQueue(info)
  if not self.bWaitingReconnect then
    return
  end
  _SP.Logger.Log("[LoginProcedure] s_Login_Queue_System:OnReestablishedDuringQueue reconnect succeeded")
  self.bWaitingReconnect = false
end

function s_Login_Queue_System:OnReconnectAckDuringQueue(info)
  if self.State == QueueDefines.State.Default then
    return
  end
  _SP.Logger.LogWarn("[LoginProcedure] s_Login_Queue_System:OnReconnectAckDuringQueue reconnect exhausted, state=" .. tostring(self.State))
  self.bWaitingReconnect = false
  self:GetFlowAbortSystem():Terminate(1010000120, info)
end

function s_Login_Queue_System:GetFlowAbortSystem()
  return self:GetSubModuleOtherSystem("FlowAbortSystem")
end

function s_Login_Queue_System:GetEnterGameSystem()
  return self:GetSubModuleOtherSystem("EnterGameSystem")
end

function s_Login_Queue_System:GetServerInfo()
  local systemV1 = _SP.ModuleManager.CurrentModule.SubModules.LoginV1.SubSystems.SystemV1
  local serverInfo = systemV1:GetSelectServerInfo()
  return serverInfo
end

function s_Login_Queue_System:QuitQueueReq()
  _SP.Logger.Log("[LoginProcedure] s_Login_Queue_System:QuitQueueReq - disconnecting TCP")
  local SystemV1 = _SP.ModuleManager.CurrentModule.SubModules.LoginV1.SubSystems.SystemV1
  if SystemV1 then
    SystemV1:ResetConnectionForRelogin()
  end
  _SP.NetWork:DisConnect()
  local FlowAbortSystem = self:GetFlowAbortSystem()
  FlowAbortSystem:ResetParticipants(FlowAbortSystem.ResetReason.Quit)
  self.DelQuitQueueCompleted:Broadcast(true, "")
end

function s_Login_Queue_System:OnGetLoginQueueNtf(MessageBody)
  local status = MessageBody.status
  local position = MessageBody.position or 0
  local estWait = MessageBody.est_wait or -1
  _SP.Logger.Log(string.format("[LoginProcedure] OnGetLoginQueueNtf: status=%s position=%s est_wait=%s curState=%s", tostring(status), tostring(position), tostring(estWait), tostring(self.State)))
  if 1 == status then
    self.CurrentQueueIndex = position
    self.RemainTime = estWait
    self:RestartNtfHeartbeatTimer()
    local SystemV1 = _SP.ModuleManager.CurrentModule.SubModules.LoginV1.SubSystems.SystemV1
    if SystemV1 then
      SystemV1:UnBindCheckLoginTimeOut_Timer()
    end
    if self.State == QueueDefines.State.Default then
      _SP.Logger.Log("[LoginProcedure] OnGetLoginQueueNtf: QUEUED first push, entering InQueue")
      self:TryUpdateState(QueueDefines.State.InQueue)
      self.DelEnterQueue:Broadcast(position, estWait, true, "")
      _SP.TrackSystem:ActiveAppLifecycleTrack({result = 0, message = ""}, 175)
      _SP.VersionUpdateManager.VersionQuery:Query(false)
    elseif self.State == QueueDefines.State.InQueue then
      _SP.Logger.Log("[LoginProcedure] OnGetLoginQueueNtf: QUEUED update, position=" .. tostring(position))
      self.DelUpdateQueueInfo:Broadcast(position, estWait, true, "")
      _SP.VersionUpdateManager.VersionQuery:Query(false)
    end
  elseif 0 == status then
    _SP.Logger.LogWarn("[LoginProcedure] s_Login_Queue_System:OnGetLoginQueueNtf received ENTER status, unexpected, ignoring")
  else
    _SP.Logger.LogWarn("[LoginProcedure] s_Login_Queue_System:OnGetLoginQueueNtf unknown status: " .. tostring(status))
    _SP.TrackSystem:ActiveAppLifecycleTrack({
      result = 1,
      message = "unknown_queue_status_" .. tostring(status)
    }, 175)
  end
end

function s_Login_Queue_System:OnAccountLoginReceived(playerInfo)
  self:TryUpdateState(QueueDefines.State.QueueFinished)
  self:StopNtfHeartbeatTimer()
  self:GetEnterGameSystem():OnAccountLoginReceived(playerInfo)
end

function s_Login_Queue_System:RegisterDelQueueFinished(luaObj, callback, ...)
  return self:GetEnterGameSystem():RegisterDelEnterGameReady(luaObj, callback, ...)
end

function s_Login_Queue_System:UnregisterDelQueueFinished(bindId)
  self:GetEnterGameSystem():UnregisterDelEnterGameReady(bindId)
end

function s_Login_Queue_System:TerminateConnectionAndReset()
  self:GetFlowAbortSystem():Terminate(nil)
end

function s_Login_Queue_System:IsInQueue()
  return self.State == QueueDefines.State.InQueue
end

function s_Login_Queue_System:IsLoginFlowActive()
  return self.State ~= QueueDefines.State.Default
end

function s_Login_Queue_System:GetCurState()
  return self.State
end

function s_Login_Queue_System:RegisterDelEnterQueue(luaObj, callback, ...)
  return self.DelEnterQueue:Register(luaObj, callback, ...)
end

function s_Login_Queue_System:UnregisterDelEnterQueue(bindId)
  self.DelEnterQueue:UnRegister(bindId)
end

function s_Login_Queue_System:RegisterDelUpdateQueueInfo(luaObj, callback, ...)
  return self.DelUpdateQueueInfo:Register(luaObj, callback, ...)
end

function s_Login_Queue_System:UnregisterDelUpdateQueueInfo(bindId)
  self.DelUpdateQueueInfo:UnRegister(bindId)
end

function s_Login_Queue_System:RegisterDelQuitQueueCompleted(luaObj, callback, ...)
  return self.DelQuitQueueCompleted:Register(luaObj, callback, ...)
end

function s_Login_Queue_System:UnregisterDelQuitQueueCompleted(bindId)
  self.DelQuitQueueCompleted:UnRegister(bindId)
end

function s_Login_Queue_System:GetCurQueuePos()
  if self.CurrentQueueIndex > 0 then
    return self.CurrentQueueIndex
  end
  return 0
end

function s_Login_Queue_System:GetRemainQueue()
  return self:GetCurQueuePos()
end

function s_Login_Queue_System:GetRemainTime()
  if self.RemainTime > 0 then
    return self.RemainTime
  end
  return 0
end

function s_Login_Queue_System:OnLoginFlowReset(reason)
  _SP.Logger.Log("[LoginProcedure] s_Login_Queue_System:OnLoginFlowReset reason=" .. tostring(reason))
  if reason == self:GetFlowAbortSystem().ResetReason.Abort then
    self.DelEnterQueue:Broadcast(0, 0, false, "")
    self.DelUpdateQueueInfo:Broadcast(0, 0, false, "")
  end
  self.bWaitingReconnect = false
  self.State = QueueDefines.State.Default
  self:StopNtfHeartbeatTimer()
end

function s_Login_Queue_System:OnVersionChecked(bPassed, textId)
  if not self:IsInQueue() then
    _SP.Logger.Log("[LoginProcedure] s_Login_Queue_System:OnVersionChecked ignored, state=" .. tostring(self.State))
    return
  end
  if bPassed then
    return
  end
  _SP.Logger.LogError("[LoginProcedure] s_Login_Queue_System:OnVersionChecked failed, textId=" .. tostring(textId))
  self:GetFlowAbortSystem():Terminate(textId)
end

function s_Login_Queue_System:OnHeLoginOut()
  _SP.Logger.Log("[LoginProcedure] s_Login_Queue_System:OnHeLoginOut")
  if self.State == QueueDefines.State.Default then
    return
  end
  self:GetFlowAbortSystem():Terminate(nil)
end

function s_Login_Queue_System:OnUpdateServerList(serverInfo, bSuccess)
  _SP.Logger.Log("[LoginProcedure] s_Login_Queue_System:UpdateServerListCallback bSuccess: " .. tostring(bSuccess))
  local FlowAbortSystem = self:GetFlowAbortSystem()
  if not serverInfo or not (#serverInfo > 0) then
    _SP.Logger.Log("[LoginProcedure] s_Login_Queue_System:UpdateServerListCallback got invalid server info list, reset state")
    FlowAbortSystem:ResetParticipants(FlowAbortSystem.ResetReason.Quit)
  end
  if not bSuccess then
    _SP.Logger.Log("[LoginProcedure] s_Login_Queue_System:UpdateServerListCallback failed to retrieve server info list, reset state")
    FlowAbortSystem:ResetParticipants(FlowAbortSystem.ResetReason.Quit)
  end
end

function s_Login_Queue_System:OnAbortLogin(errorCode)
  _SP.Logger.Log("[LoginProcedure] s_Login_Queue_System:OnAbortLogin")
  local FlowAbortSystem = self:GetFlowAbortSystem()
  FlowAbortSystem:ResetParticipants(FlowAbortSystem.ResetReason.Quit)
end

return s_Login_Queue_System
