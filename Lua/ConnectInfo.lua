local ConnectInfo = {}
ConnectInfo.TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
ConnectInfo.Config = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/ConnectConfig")

local function BuildReverseMap(tbl)
  local map = {}
  for k, v in pairs(tbl) do
    map[v] = k
  end
  return map
end

local ConnectTypeNameMap = BuildReverseMap(ConnectInfo.Config.ConnectType)
local ConnectEventTypeNameMap = BuildReverseMap(ConnectInfo.Config.ConnectEventType)
local UDPCmdSet = BuildReverseMap(ConnectInfo.Config.UDPCMDid)
local CmdInfoMap = {}
local CmdInfoSource

local function GetMsgInfoByCmd(cmd)
  local source = _SP.MsgInfo.MsgType
  if CmdInfoSource ~= source then
    CmdInfoSource = source
    CmdInfoMap = {}
    for _, v in pairs(source) do
      CmdInfoMap[v.cmd] = v
    end
  end
  return CmdInfoMap[cmd]
end

function ConnectInfo:OnUnInitialize()
  _SP.Logger.LogWarn("ConnectInfo:OnUnInitialize")
  self.ConnectState = nil
  self.connectName = nil
  self.protoQueue = nil
  self.nonLogMsgSet = nil
  self.RecvEventList = nil
  self.CurrentEstablishPendingInfo = nil
  self.DispatchingEstablishPending = nil
  self.EstablishPendingReady = nil
  self.MaxBroadCastCount = nil
  self.ReconnectTime = nil
  self:DisConnectServer()
end

function ConnectInfo:OnPostInitialize()
end

function ConnectInfo:DefaultInit(Manager)
  self.NetMgr = Manager
  self.RecvMsgList = {}
  self.RecvMsgHead = 1
  self.RecvMsgTail = 0
  self.nonLogMsgSet = {}
  self.RecvEventList = {}
  self.CurrentEstablishPendingInfo = nil
  self.DispatchingEstablishPending = false
  self.EstablishPendingReady = false
  self.ConnectState = false
  self.ReConnecting = false
  self:SetConnectionState(self.TypeConfig.ConnectionState.Disconnected)
  self.ReconnectTime = 0
  self:AddNonLogMsg(20002)
  self.LockSend = false
  self:SetLockSendInput(false)
  self.lockCmdID = nil
  self.ReconnectingDuration = 0
  self.MaxBroadCastCount = ConnectInfo.Config.MaxBroadCastCount
  self.NetConnector = UE.FNetExtension.GetNetCommon_CPP(_SP.GetWorld())
  self.NetConnector:Empty_CPP()
end

function ConnectInfo:InitAndConnect(ConnectName, ip, port)
  self.DisconnectInfo = nil
  self.connectName = ConnectName
  self:SetConnectionState(self.TypeConfig.ConnectionState.Connecting)
  local Config = ConnectInfo.Config
  self.NetConnector:Init_CPP(Config.Timeout, Config.EncryptType, Config.LoopInterval, Config.ClearBuffWhenReconnect, Config.MaxMsgPkgSize, Config.MaxSendBuffLen, Config.MaxRecvBuffLen, Config.HeartBeatOverSecond, Config.DisconnectOverSecond, Config.Wait1OverSecond, Config.ReconnectOverSecond, Config.ReconnectFailMaxCnt)
  self.NetConnector:Connect_CPP(self.Config.ConnectType.ECONNECT_TYPE_TCP, ip, port, 0)
end

function ConnectInfo:GetServerInfo()
  self.serverinfo = UE.FNetExtension.GetServerInfo_CPP(_SP.GetWorld())
  return self.serverinfo
end

function ConnectInfo:GetServerTimeMs()
  return self.NetConnector:GetServerTimeMS_CPP()
end

function ConnectInfo:GetServerLatencyMs()
  if not self.ConnectState or self.ReConnecting then
    return 999
  end
  return self.NetConnector:GetServerLatencyMS_CPP()
end

function ConnectInfo:OnConnect(OpenId, Auth, Token, Chacnnel)
end

function ConnectInfo:ChgUDPConncect(ConnectInfo, role_id)
  self.NetConnector:Connect_CPP(self.Config.ConnectType.ECONNECT_TYPE_UDP, ConnectInfo.ip, ConnectInfo.port, role_id)
end

function ConnectInfo:TryReconnect()
  if self.ReConnecting == false then
    self.ReConnecting = true
    self:SetConnectionState(self.TypeConfig.ConnectionState.Reconnecting)
    self.NetMgr:ChgLockState(true)
  end
end

function ConnectInfo:OnEventProcess(EventId, EventInfo)
  _SP.NetWork:BroadCastNetMsg(EventId, EventInfo)
end

function ConnectInfo.OnMsgProcess(EventId, MsgInfo)
  _SP.NetWork:BroadCastNetMsg(EventId, MsgInfo)
end

function ConnectInfo:SetConnectionState(state)
  self.connectionState = state
end

function ConnectInfo:GetConnectionState()
  return self.connectionState
end

function ConnectInfo:IsConnected()
  return self.ConnectSuc
end

function ConnectInfo:OnTick(DeltaTime)
  if self.NetConnector == nil then
    return
  end
  self.NetConnector:Tick_CPP()
  self:OnRecvEvent()
  self:OnRecvMsg()
  self:OnBroadCastEvent()
  self:OnBroadCastMsg()
end

function ConnectInfo:ReconnectFailed()
  self.ReconnectingDuration = 0
  self.ReConnecting = false
  self:SetConnectionState(self.TypeConfig.ConnectionState.Disconnected)
  self:SetLockSendInput(false)
  self:OnEventProcess(self.TypeConfig.ConnectEvent.ReconnectAck, nil)
  _SP.Logger.LogError("ConnectInfo:ReconnectFailed - reconnect failed, disconnect")
  _SP.NetWork:DisConnect()
end

function ConnectInfo:OnSendMsgTest(msg, length, MsgSendType)
  self.NetConnector:Send_CPP(msg, length, nil, MsgSendType)
end

function ConnectInfo:IsConnect_CPP(MsgSendType)
  if self.NetConnector ~= nil then
    return self.NetConnector:IsConnect_CPP(MsgSendType)
  else
    _SP.Logger.LogError("ConnectInfo:IsConnect_CPP,self.NetConnector == nil")
    return false
  end
end

function ConnectInfo:OnSendDummyMsg(id, msgBody)
  local msgType = GetMsgInfoByCmd(id)
  if msgType then
    local bodyBytes = assert(_SP.pb.encode(msgType.message, msgBody))
    self:PushRecvMsg(msgType.cmd, bodyBytes)
    if _SP.NetWork.LogPackageInfo then
      self:LogPackageInfo({
        version = 1,
        cmd = msgType.cmd,
        game_id = 1
      }, "\229\143\145\229\140\133 \229\140\133\229\164\180")
    end
  end
end

function ConnectInfo:SetLockSend(LockSend, CmdID)
  if not LockSend and self.lockCmdID == nil then
    return
  end
  _SP.Logger.LogWithGFrameNumber("ConnectInfo:SetLockSend, LockSend : %s, CmdID : %s self : %s", tostring(LockSend), tostring(CmdID), tostring(self))
  if not LockSend then
    if self.lockCmdID ~= nil and self.lockCmdID == CmdID - 1 then
      _SP.Logger.Log("set self.lockSend to " .. tostring(false) .. " and lockcmdid is " .. tostring(CmdID))
      self.LockSend = false
      self:SetLockSendInput(false)
      self.lockCmdID = nil
      self.NetMgr:ChgLockState(self.LockSend)
    elseif self.lockCmdID ~= nil then
      _SP.Logger.LogWithGFrameNumber("set self.lockSend to " .. tostring(false) .. " and lockcmdid is " .. tostring(CmdID) .. " but current lockcmdid is " .. tostring(self.lockCmdID))
    end
  else
    if self.lockCmdID ~= nil then
      _SP.Logger.LogError("lockSend state is true , and have new lockSend. msg id is " .. tostring(CmdID))
      return
    end
    if self.LockSend then
      _SP.Logger.LogError("lockSend state is true , and have new lockSend.")
      return
    end
    if nil == CmdID then
      _SP.Logger.LogError("set lockSend state to true , but cmd id is nil")
      return
    end
    self.LockSend = true
    self:SetLockSendInput(true)
    self.lockCmdID = CmdID
    _SP.Logger.Log("set self.lockSend to " .. tostring(true) .. " and lockcmdid is " .. tostring(self.lockCmdID))
    self.NetMgr:ChgLockState(self.LockSend)
  end
end

function ConnectInfo:SetLockSendInput(bLock)
  if bLock then
    _SP.UIManager:DisableInput("NetWork:LockSend")
  else
    _SP.UIManager:EnableInput("NetWork:LockSend")
  end
end

function ConnectInfo:IsLock()
  if self.LockSend == nil then
    return false
  end
  return self.LockSend
end

function ConnectInfo:GetMsgSendType(CmdId)
  if UDPCmdSet[CmdId] then
    return self.Config.ConnectType.ECONNECT_TYPE_UDP
  end
  return self.Config.ConnectType.ECONNECT_TYPE_TCP
end

function ConnectInfo:SetLogState(Enable)
  if self.NetConnector then
    self.NetConnector:SetLogState(Enable)
  end
end

function ConnectInfo:OnSendMsg(MsgInfo, msgBody, lockSend)
  local MsgType = self:GetMsgSendType(MsgInfo.cmd)
  if self:IsConnect_CPP(MsgType) then
    if self.NetConnector == nil then
      _SP.Logger.Log("connect for msgType : " .. tostring(MsgType) .. "SendMsg Error, NetConnector is nil")
      return
    end
    local bAllowPendingSend = nil ~= self.CurrentEstablishPendingInfo
    if not (self.ConnectState or bAllowPendingSend) or self.ReConnecting then
      _SP.Logger.Log("Reconnecting or " .. tostring(MsgType) .. " is not connected")
      return
    end
    local bodyBytes = assert(_SP.pb.encode(MsgInfo.message, msgBody))
    local SendMsg = {
      body = bodyBytes,
      head = {
        version = 1,
        cmd = MsgInfo.cmd,
        game_id = 1
      }
    }
    local bytes = assert(_SP.pb.encode("msg.CSMsgPkg", SendMsg))
    if _SP.NetWork.LogPackageInfo and not self:IsNonLogMsg(MsgInfo.cmd) then
      self:LogPackageInfo(SendMsg.head, "\229\143\145\229\140\133 \229\140\133\229\164\180")
    end
    if #bytes < self.NetConnector:GetMsgMaxAllowSize_CPP() then
      self.NetConnector:Send_CPP(bytes, #bytes, MsgType)
      self.LastSendMsgId = MsgInfo.cmd
      if lockSend then
        self:SetLockSend(true, MsgInfo.cmd)
      end
      if _SP.NetWork.LogPackageInfo and _SP.NetWork.LogPackageBodyInfo and not self:IsNonLogMsg(MsgInfo.cmd) then
        self:LogPackageInfo(msgBody, "\229\143\145\229\140\133 \229\140\133\228\189\147")
      end
    else
      _SP.Logger.Log("Send message length is larger then max allow size")
    end
  else
    _SP.Logger.Log("connect for msgType : " .. tostring(MsgType) .. " is not connected")
  end
end

function ConnectInfo:OnConnectSuc(info)
  self:SetConnectionState(self.TypeConfig.ConnectionState.Connected)
  self:OnEventProcess(self.TypeConfig.ConnectEvent.Connected, info)
end

function ConnectInfo:HasEstablishPendingHandler()
  local eventDispatcher = self.NetMgr and self.NetMgr.EventDispatcher
  local eventListenerTable = eventDispatcher and eventDispatcher.EventListenerTable
  local establishPendingTable = eventListenerTable and eventListenerTable[self.TypeConfig.ConnectEvent.EstablishPending]
  return nil ~= establishPendingTable and nil ~= next(establishPendingTable)
end

function ConnectInfo:Establish(info)
  if self.CurrentEstablishPendingInfo ~= nil then
    _SP.Logger.LogWarn("ConnectInfo:Establish ignored because current pending establish is not completed")
    return
  end
  self.CurrentEstablishPendingInfo = info
  self:SetConnectionState(self.TypeConfig.ConnectionState.EstablishPending)
  if self:HasEstablishPendingHandler() then
    self.DispatchingEstablishPending = true
    self.EstablishPendingReady = false
    self:OnEventProcess(self.TypeConfig.ConnectEvent.EstablishPending, info)
    self.DispatchingEstablishPending = false
    if self.EstablishPendingReady then
      self:CompleteEstablishPending()
    end
    return
  end
  self:CompleteEstablishPending()
end

function ConnectInfo:CompleteEstablishPending()
  local info = self.CurrentEstablishPendingInfo
  if nil == info then
    _SP.Logger.LogWarn("ConnectInfo:CompleteEstablishPending current pending info is nil")
    return false
  end
  if self.DispatchingEstablishPending then
    self.EstablishPendingReady = true
    return true
  end
  self.CurrentEstablishPendingInfo = nil
  self.EstablishPendingReady = false
  self.ConnectState = true
  self.ReConnecting = false
  self.ReconnectingDuration = 0
  self:SetConnectionState(self.TypeConfig.ConnectionState.Established)
  self.NetMgr:ChgLockState(false)
  self:OnEventProcess(self.TypeConfig.ConnectEvent.OnEstablish, info)
  return true
end

function ConnectInfo:OnReconnectSuc(info)
  self.ReConnecting = false
  self.ReconnectingDuration = 0
  self:Establish(info)
end

function ConnectInfo:OnDisConnect(info)
  self:SetConnectionState(self.ReConnecting and self.TypeConfig.ConnectionState.Reconnecting or self.TypeConfig.ConnectionState.Disconnected)
  self:SetLockSendInput(false)
  local hasPendingEstablish = self.CurrentEstablishPendingInfo ~= nil
  if self.ConnectState == true or hasPendingEstablish or _SP.VersionUpdateManager:IsInLoginProcedure() then
    _SP.Logger.LogWarn("ConnectInfo:DisConnect , conType is :" .. tostring(info.ConnectType))
    self.ConnectState = false
    self.CurrentEstablishPendingInfo = nil
    self.DispatchingEstablishPending = false
    self.EstablishPendingReady = false
    self:OnEventProcess(self.TypeConfig.ConnectEvent.DisConnected, info)
  end
end

function ConnectInfo:DisConnectServer()
  self.DisconnectInfo = nil
  self:SetConnectionState(self.TypeConfig.ConnectionState.Disconnected)
  self:SetLockSendInput(false)
  self.CurrentEstablishPendingInfo = nil
  self.DispatchingEstablishPending = false
  self.EstablishPendingReady = false
  self.NetConnector:DisconnectServer_CPP(self.Config.ConnectType.ECONNECT_TYPE_ALL)
end

function ConnectInfo:OnRecvEvent()
  if self.NetConnector == nil then
    return
  end
  local UnNeedRecv = self.NetConnector:EventIsEmpty_CPP()
  if UnNeedRecv then
    return
  end
  while false == UnNeedRecv do
    local NetConnCallBackParam = self.NetConnector:RecvEvent_CPP()
    if nil ~= NetConnCallBackParam then
      local ConnectEvent = {}
      ConnectEvent.ConnId = NetConnCallBackParam.ConnId
      ConnectEvent.GameId = NetConnCallBackParam.GameId
      ConnectEvent.ConnectType = self:GetConnectType(NetConnCallBackParam.SilverConType)
      ConnectEvent.Code = NetConnCallBackParam.Code
      ConnectEvent.Reason = NetConnCallBackParam.Reason
      ConnectEvent.NetEventType = self:GetConnectEventType(NetConnCallBackParam.EventType)
      ConnectEvent.ChannelUserName = self:GetChannelUserName(NetConnCallBackParam.Email, NetConnCallBackParam.Phone)
      table.insert(self.RecvEventList, ConnectEvent)
    else
      _SP.Logger.Log("OnRecvEvent get nil")
    end
    UnNeedRecv = self.NetConnector:EventIsEmpty_CPP()
  end
end

function ConnectInfo:OnRecvMsg()
  if self.NetConnector == nil or self.ReConnecting then
    return
  end
  local UnNeedRecv = self.NetConnector:MsgIsEmpty_CPP()
  if UnNeedRecv then
    return
  end
  while false == UnNeedRecv do
    local Msg = self.NetConnector:RecvMsg_CPP()
    local bytes = assert(_SP.pb.decode("msg.CSMsgPkg", Msg))
    if nil == bytes or "" == bytes then
      _SP.Logger.LogWarn("ConnectInfo:OnRecvMsg, bytes is nil or empty")
      return
    end
    local cmd = bytes.head.cmd
    self.LastRecvMsgId = cmd
    if _SP.NetWork.LogPackageInfo and not self:IsNonLogMsg(cmd) then
      self:LogPackageInfo(bytes, "\230\148\182\229\140\133 \229\140\133\229\164\180")
    end
    self:PushRecvMsg(cmd, bytes.body)
    self:SetLockSend(false, cmd)
    UnNeedRecv = self.NetConnector:MsgIsEmpty_CPP()
  end
end

function ConnectInfo:LogPackageInfo(PackageInfo, OtherInfo)
  _SP.Logger.Log(OtherInfo, "{" .. _SP.TableToString(PackageInfo) .. "}")
end

function ConnectInfo:PushRecvMsg(id, msg)
  self.RecvMsgTail = self.RecvMsgTail + 1
  self.RecvMsgList[self.RecvMsgTail] = {id = id, msg = msg}
end

function ConnectInfo:OnBroadCastMsg()
  local ProcesCount = 0
  while self.RecvMsgHead <= self.RecvMsgTail do
    if ProcesCount >= self.MaxBroadCastCount then
      return
    end
    local v = self.RecvMsgList[self.RecvMsgHead]
    self.RecvMsgList[self.RecvMsgHead] = nil
    self.RecvMsgHead = self.RecvMsgHead + 1
    ProcesCount = ProcesCount + 1
    local info = GetMsgInfoByCmd(v.id)
    local message = info and info.message
    local DecodeOk, MsgData = xpcall(_SP.pb.decode, debug.traceback, message, v.msg)
    if not DecodeOk or not MsgData then
      assert(false, "ConnectInfo:OnBroadCastMsg, decode msg failed, MsgData is nil , \239\188\140\229\140\133ID :" .. tostring(v.id) .. ", error: " .. tostring(MsgData))
    end
    if _SP.NetWork.LogPackageInfo and _SP.NetWork.LogPackageBodyInfo and not self:IsNonLogMsg(v.id) then
      self:LogPackageInfo(MsgData, "\230\148\182\229\140\133\232\167\163\230\158\144\239\188\140\229\140\133ID :" .. tostring(v.id))
    end
    self.OnMsgProcess(v.id, MsgData)
  end
  self.RecvMsgHead = 1
  self.RecvMsgTail = 0
end

function ConnectInfo:GetConnectType(index)
  return ConnectTypeNameMap[index]
end

function ConnectInfo:GetConnectEventType(index)
  return ConnectEventTypeNameMap[index]
end

function ConnectInfo:GetChannelUserName(Email, Phone)
  return "" ~= Email and Email or "" ~= Phone and Phone or nil
end

function ConnectInfo:OnBroadCastEvent()
  for k, v in ipairs(self.RecvEventList) do
    if v.NetEventType == "SocketConnected" then
      self:OnConnectSuc(v)
    elseif v.NetEventType == "SessionEstablished" then
      self.DisconnectInfo = nil
      self:Establish(v)
    elseif v.NetEventType == "LinkDown" then
      if self.DisconnectInfo == nil then
        self.DisconnectInfo = v
      end
      self:OnDisConnect(v)
    elseif v.NetEventType == "DirRequestFailed" then
      _SP.Logger.Log("GetServerInfoError, Code = " .. v.Code)
      if _SP.NetWork.SetDirCfgCallBack then
        _SP.NetWork.SetDirCfgCallBack:Broadcast(v.Code)
      end
    elseif v.NetEventType == "DirSuccessWithAuthInfo" then
      _SP.Logger.Log("DirSuccessWithAuthInfo")
      if _SP.NetWork.SetDirCfgCallBack then
        _SP.NetWork.SetDirCfgCallBack:Broadcast()
      end
    elseif v.NetEventType == "DirSuccessNoAuthInfo" then
      _SP.Logger.Log("DirSuccessNoAuthInfo")
      if _SP.NetWork.SetDirCfgCallBack then
        _SP.NetWork.SetDirCfgCallBack:Broadcast()
      end
    elseif v.NetEventType == "Reconnecting" then
      _SP.NetWork:Reconnect(self.DisconnectInfo)
      self.ReconnectTime = self.ReconnectTime + 1
    elseif v.NetEventType == "SessionDead" then
      _SP.Logger.LogWarn("ConnectInfo:OnConnectInnerError ,  _SP.NetWork:ReconnectAck")
      self:SetLockSendInput(false)
      _SP.NetWork:ReconnectAck(v)
      self.ReconnectTime = 0
    elseif v.NetEventType == "SessionResumed" then
      _SP.Logger.Log("ConnectInfo:OnConnectInnerSuc ,  _SP.NetWork:SessionResumed")
      self.LockSend = false
      self:SetLockSendInput(false)
      self.lockCmdID = nil
      self:OnReconnectSuc(v)
      _SP.NetWork:ReconnectSuc()
      self.DisconnectInfo = nil
      self.ReconnectTime = 0
    end
  end
  if #self.RecvEventList > 0 then
    self.RecvEventList = {}
  end
end

function ConnectInfo:ShowNetSateError(ErrorInfo)
  local errorStr = " Net State Error, Error Type is :" .. tostring(ErrorInfo.NetEventType) .. " ConnId is :" .. tostring(ErrorInfo.ConnId) .. ", GameId is :" .. tostring(ErrorInfo.GameId)
  errorStr = errorStr .. [[

 ConnectType is :]] .. tostring(ErrorInfo.ConnectType)
  local playerInfo = _SP.NetWork.roleBaseInfo
  if nil ~= playerInfo then
    errorStr = errorStr .. [[

 Role_id is ]] .. tostring(playerInfo.role_id) .. " role_name is :" .. tostring(playerInfo.role_name)
  end
  if nil ~= self.LastRecvMsgId then
    errorStr = errorStr .. [[

 LastRecvMsgId is ]] .. tostring(self.LastRecvMsgId)
  else
    errorStr = errorStr .. [[

 LastRecvMsgId is nil]]
  end
  if nil ~= self.LastSendMsgId then
    errorStr = errorStr .. [[

 LastSendMsgId is ]] .. tostring(self.LastSendMsgId)
  else
    errorStr = errorStr .. [[

 LastSendMsgId is nil]]
  end
  if nil ~= self.NetConnector then
    local LocationTCPPort = self.NetConnector:GetPortInfo_CPP(true, self.Config.ConnectType.ECONNECT_TYPE_TCP)
    local LocationTCPRemotePort = self.NetConnector:GetPortInfo_CPP(false, self.Config.ConnectType.ECONNECT_TYPE_TCP)
    local LocationUDPPort = self.NetConnector:GetPortInfo_CPP(true, self.Config.ConnectType.ECONNECT_TYPE_UDP)
    local LocationUDPRemotePort = self.NetConnector:GetPortInfo_CPP(false, self.Config.ConnectType.ECONNECT_TYPE_UDP)
    errorStr = errorStr .. [[

 LocationTCPPort is ]] .. tostring(LocationTCPPort)
    errorStr = errorStr .. [[

 LocationTCPRemotePort is ]] .. tostring(LocationTCPRemotePort)
    errorStr = errorStr .. [[

 LocationUDPPort is ]] .. tostring(LocationUDPPort)
    errorStr = errorStr .. [[

 LocationUDPRemotePort is ]] .. tostring(LocationUDPRemotePort)
    errorStr = errorStr .. "\n \233\186\187\231\131\166\229\129\156\230\173\162\232\191\144\232\161\140\229\185\182\233\135\141\229\144\175\230\184\184\230\136\143\239\188\140\230\132\159\232\176\162\227\128\130 "
  end
  _SP.UIManager:ShowErrorPanel(errorStr, "")
end

function ConnectInfo:OnConnectInnerError()
  self.ConnectSuc = false
  _SP.Logger.LogError("ConnectInfo:OnConnectInnerError , server's net plugin have inner error")
end

function ConnectInfo:AddNonLogMsg(MsgId)
  self.nonLogMsgSet[MsgId] = true
end

function ConnectInfo:ResetNonLogMsg()
  self.nonLogMsgSet = {}
end

function ConnectInfo:IsNonLogMsg(MsgId)
  return self.nonLogMsgSet ~= nil and self.nonLogMsgSet[MsgId] == true
end

return ConnectInfo
