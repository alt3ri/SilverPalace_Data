local NetWorkBaseManager = _SP.MakeClass("Global/GlobalSystem/GlobalSystemBase")
NetWorkBaseManager.ConnectionState = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig").ConnectionState

function NetWorkBaseManager:OnInitialize()
  self:OnInitialize_Internal()
end

function NetWorkBaseManager:OnInitialize_Internal()
  self.LogPackageInfo = true
  self.LogPackageBodyInfo = false
  self.IsStandAlone = false
  self.Established = false
  self.EventDispatcher = require("Global/Common/LuaEventDispatcher").New()
  self.EventDispatcher:OnInitialize(false, "NetWorkBaseManager")
  self.LoginDoneCallBack = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.CreateRoleDoneCallBack = _SP.DeclarationUtil.LuaDelegate()
  self.LockStateCallBack = _SP.DeclarationUtil.LuaDelegate()
  self.GateInfo = ""
  self.ServerName = ""
  self.WorldId = ""
  if _SP.VersionUpdateManager.IsHotUpdate then
    self.DelegateHandle_VersionUpdateFinished = _SP.VersionUpdateManager:RegisterOnVersionUpdateFinished(self, self.OnVersionUpdateFinished)
  else
    self:InitProto()
  end
  self.AccountInfo = {}
end

function NetWorkBaseManager:OnUnInitialize()
  if self.DelegateHandle_VersionUpdateFinished then
    _SP.VersionUpdateManager:UnregisterOnVersionUpdateFinished(self.DelegateHandle_VersionUpdateFinished)
    self.DelegateHandle_VersionUpdateFinished = nil
  end
end

function NetWorkBaseManager:OnPostInitialize()
end

function NetWorkBaseManager:onEstablished(info)
  self.ReConnecting = false
  self.connected = true
  self.Established = true
  _SP.Logger.Log("NetWorkBaseManager:onEstablished")
end

function NetWorkBaseManager:onDisConnected(info)
  self.ReConnecting = false
  self.connected = false
  self.Established = false
  _SP.Logger.Log("NetWorkBaseManager:onDisConnected")
end

function NetWorkBaseManager:onConnected(info)
  self.ReConnecting = false
  self.connected = true
  _SP.Logger.Log("NetWorkBaseManager:onConnected")
end

function NetWorkBaseManager:OnVersionUpdateFinished()
  _SP.Logger.Log("NetWorkBaseManager:OnVersionUpdateFinished")
  self:InitProto()
end

function NetWorkBaseManager:SetServerInfo(ServerInfo)
  if nil ~= ServerInfo then
    if nil ~= ServerInfo.addr then
      self.GateInfo = tostring(ServerInfo.addr.ip) .. ":" .. tostring(ServerInfo.addr.port)
    end
    self.ServerName = tostring(ServerInfo.name)
    self.WorldId = tostring(ServerInfo.world_id)
  end
end

function NetWorkBaseManager:SetUserID(UserID)
  if self.AccountInfo ~= nil then
    self.AccountInfo.UserID = UserID
  end
end

function NetWorkBaseManager:SetRoleNotifyId(NotifyId)
  if self.AccountInfo ~= nil then
    self.AccountInfo.NotifyId = nil ~= NotifyId and tostring(NotifyId) or ""
  end
end

function NetWorkBaseManager:SetServerEnv(ServerEnv)
  if self.AccountInfo ~= nil then
    self.AccountInfo.ServerEnv = nil ~= ServerEnv and tostring(ServerEnv) or ""
  end
end

function NetWorkBaseManager:SetLoginTimeStamp(TimeStamp)
  if self.AccountInfo ~= nil then
    self.AccountInfo.Timestamp = TimeStamp
  end
end

function NetWorkBaseManager:GetUserID()
  return self.AccountInfo and self.AccountInfo.UserID or ""
end

function NetWorkBaseManager:GetRoleNotifyId()
  return self.AccountInfo and self.AccountInfo.NotifyId or ""
end

function NetWorkBaseManager:GetServerEnv()
  return self.AccountInfo and self.AccountInfo.ServerEnv or ""
end

function NetWorkBaseManager:GetServerName()
  return self.ServerName
end

function NetWorkBaseManager:GetServerID()
  return self.WorldId
end

function NetWorkBaseManager:GetLoginTimeStamp(TimeStamp)
  return self.AccountInfo.Timestamp or ""
end

function NetWorkBaseManager:GetGateInfo()
  return self.GateInfo
end

function NetWorkBaseManager:InitProto()
  self.protoc = _SP.protobuf.new()
  self.protoc.unknown_import = self.unknown_import
  self.protoc.unknown_type = self.unknown_type
  self.protoc.include_imports = true
  self.protoc:addpath("Proto/comm")
  self.protoc:addpath("Proto/cs")
  self:LoadPBInProtoNeedLoad()
end

function NetWorkBaseManager:LoadPBInProtoNeedLoad()
  local protoNeedLoad = _SP.LoadManager:LoadFile("Proto/proto_need_load.txt", true, "NetWorkManager", _SP.PathUtil.DirectoryType.Content)
  if nil == protoNeedLoad or "" == protoNeedLoad then
    _SP.Logger.Log("no file Proto/proto_need_load.txt")
    return
  end
  for line in string.gmatch(protoNeedLoad, "[^\r\n]+") do
    local converted_path = line:gsub("\\", "/")
    local path = "Proto/" .. converted_path
    _SP.Logger.Log("try LoadPB:", path)
    self:LoadPB(path)
  end
end

function NetWorkBaseManager:LoadPB(Path)
  local pb = _SP.LoadManager:LoadFile(Path, true, "NetWorkManager", _SP.PathUtil.DirectoryType.Content)
  if nil == pb or "" == pb then
    _SP.Logger.Log("load pb construct error")
    return
  end
  self.protoc:load(pb)
end

function NetWorkBaseManager:ChgLockState(IsLock)
  self.LockStateCallBack:ExecuteIfBind(IsLock)
end

function NetWorkBaseManager:Connect(connectType, connectName, ip, port)
  if not self.ConnectObj then
    _SP.Logger.LogError("NetWorkBaseManager:Connect self.ConnectObj is nil")
    return
  end
  if self.ForceDisConnect and not self.ConnectObj:IsConnect_CPP(connectType) then
    self:NewConnectObj()
  end
  self.ConnectObj:InitAndConnect(connectName, ip, port)
  self.ForceDisConnect = false
end

function NetWorkBaseManager:DisConnect()
  if self.ConnectObj then
    self.ConnectObj:DisConnectServer()
    self.ForceDisConnect = true
  end
  _SP.Logger.Log("NetWorkBaseManager:DisConnect")
end

function NetWorkBaseManager:NewConnectObj()
  self.ConnectObj = _SP.MakeClass("Global/GlobalSystem/NetWorkManager/ConnectInfo/ConnectInfo").New()
  self.ConnectObj:DefaultInit(self)
end

function NetWorkBaseManager:GetMsgType(cmd)
  for k, v in pairs(_SP.MsgInfo.MsgType) do
    if v.cmd == cmd then
      return v.message
    end
  end
end

function NetWorkBaseManager:SetNetBad(Enable)
end

function NetWorkBaseManager:DisableNetBad(Disable)
  if Disable then
    self.ConnectObj.Config.HeartBeatOverSecond = 99999
    self.ConnectObj.Config.DisconnectOverSecond = 99999
    self.ConnectObj.Config.Wait1OverSecond = 99999
    self.ConnectObj.Config.ReconnectOverSecond = 99999
  else
    self.ConnectObj.Config.HeartBeatOverSecond = 30
    self.ConnectObj.Config.DisconnectOverSecond = 30
    self.ConnectObj.Config.Wait1OverSecond = 30
    self.ConnectObj.Config.ReconnectOverSecond = 30
  end
end

function NetWorkBaseManager:SetPackageDebug(Enable)
  self.LogPackageInfo = Enable
  _SP.Logger.Log("NetWorkBaseManager:SetPackageDebug LogPackageInfo set to " .. tostring(self.LogPackageInfo))
end

function NetWorkBaseManager:SetBodyDebug(Enable)
  self.LogPackageBodyInfo = Enable
end

function NetWorkBaseManager:AppendNetworkError(content, info)
  if nil == info or nil == info.Reason then
    return content
  end
  local errorText = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1010000202), tostring(info.Reason))
  return content .. "\n" .. errorText
end

function NetWorkBaseManager:AppendNetworkErrorDetails(message, netErrInfo)
  if nil == netErrInfo then
    return message
  end
  return message .. "; " .. tostring(netErrInfo.NetEventType) .. ", reason=" .. tostring(netErrInfo.Reason) .. ", code=" .. tostring(netErrInfo.Code)
end

function NetWorkBaseManager:Reconnect(info)
  _SP.Logger.LogWarn("Disconnect to server, reconnecting...")
  if self.ConnectObj.ReConnecting == false then
    self.ConnectObj:SetConnectionState(self.ConnectionState.Reconnecting)
    _SP.NetWork:BroadCastNetMsg(self.ConnectObj.TypeConfig.ConnectEvent.Reconnecting, info)
  end
  self.ConnectObj:TryReconnect()
  self.ReconnectID = _SP.TrackSystem:UpdateActionID("Reconnect")
  local track_event = {}
  track_event.reconnect_id = self.ReconnectID
  track_event.game_state = _SP.TrackSystem:GetGameState()
  track_event.lost_type = "Weak net"
  track_event.reconnect_strategy = "Actively initiate reconnection"
  local config = _SP.TrackSystem.Config
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.User_Event, config.CategoryType.Game_Reconnect, config.SubCategoryType.Reconnect_Start, track_event)
end

function NetWorkBaseManager:ReconnectAck(info)
  local disconnectInfo = self.ConnectObj.DisconnectInfo
  self.ConnectObj:SetConnectionState(self.ConnectionState.Disconnected)
  _SP.NetWork:BroadCastNetMsg(self.ConnectObj.TypeConfig.ConnectEvent.ReconnectAck, info)
  local track_event = {}
  track_event.reconnect_id = self.ReconnectID
  track_event.game_state = _SP.TrackSystem:GetGameState()
  track_event.reconnect_times = self.ConnectObj.ReconnectTime
  track_event.result = 1
  track_event.message = info and "Reconnect failed" or "Reconnect times exceeds the maximum limit"
  track_event.message = self:AppendNetworkErrorDetails(track_event.message, disconnectInfo)
  track_event.message = self:AppendNetworkErrorDetails(track_event.message, info)
  local config = _SP.TrackSystem.Config
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.User_Event, config.CategoryType.Game_Reconnect, config.SubCategoryType.Reconnect_End, track_event)
end

function NetWorkBaseManager:ReconnectSuc()
  local track_event = {}
  track_event.reconnect_id = self.ReconnectID
  track_event.game_state = _SP.TrackSystem:GetGameState()
  track_event.reconnect_times = self.ConnectObj.ReconnectTime
  track_event.result = 0
  local config = _SP.TrackSystem.Config
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.User_Event, config.CategoryType.Game_Reconnect, config.SubCategoryType.Reconnect_End, track_event)
end

function NetWorkBaseManager:ReturnToStartUp(...)
  _SP.SceneManager:BackToStartUp()
end

function NetWorkBaseManager:SetHighPackLog(Enable)
  if self.ConnectObj == nil then
    return
  end
  if Enable then
    self.ConnectObj:AddNonLogMsg(20002)
  else
    self.ConnectObj:ResetNonLogMsg()
  end
end

function NetWorkBaseManager:IsNetMode()
  return self.ConnectLogin
end

function NetWorkBaseManager:SetNetMode(ConnectNet)
  self.ConnectLogin = ConnectNet
end

function NetWorkBaseManager:SendPak(MsgTypeInfo, body, lockSend, LocalMode, ResPonse)
  if self.ConnectObj == nil then
    _SP.Logger.LogError("NetWorkBaseManager:SendPak ConnectObj is nil")
    return
  end
  if nil == lockSend then
    lockSend = true
  end
  if lockSend and self.ConnectObj:IsLock() then
    _SP.Logger.LogError("send pak for msg :" .. MsgTypeInfo.message .. " failed, msg send is lock , lock msg cmd id is " .. tostring(self.ConnectObj.lockCmdID))
    return
  end
  if self.ConnectObj ~= nil then
    if LocalMode then
      if nil ~= ResPonse then
        self.ConnectObj:OnSendDummyMsg(ResPonse.id, ResPonse.msg)
        return nil
      else
        _SP.Logger.LogError("send pak for LocalMode , but ResPonse is nil")
      end
    elseif (self.ConnectLogin or MsgTypeInfo.cmd < 10013) and (not self.Established or self.Established and not self.IsStandAlone) then
      self.ConnectObj:OnSendMsg(MsgTypeInfo, body, lockSend)
    else
      _SP.Logger.LogError("real send pak for LocalMode, is not allow")
    end
  else
    _SP.Logger.LogError("send pak for msg :" .. MsgTypeInfo.message .. "failed, ConnectObj is nil")
  end
end

function NetWorkBaseManager:RegisterNetHandler(eventkey, luaobject, callback, ...)
  if self.EventDispatcher then
    return self.EventDispatcher:RegisterEvent(eventkey, luaobject, callback, ...)
  end
end

function NetWorkBaseManager:UnRegisterNetHandler(EventID)
  if self.EventDispatcher and EventID then
    self.EventDispatcher:UnRegisterEvent(EventID)
  end
end

function NetWorkBaseManager:BroadCastNetMsg(eventkey, ...)
  if self.EventDispatcher then
    self.EventDispatcher:DispatchEvent(eventkey, ...)
  end
end

function NetWorkBaseManager:OnCoreTick(delta)
  if self.ConnectObj ~= nil then
    self.ConnectObj:OnTick(delta)
  end
end

function NetWorkBaseManager:GetConnectionState()
  if self.ConnectObj ~= nil then
    return self.ConnectObj:GetConnectionState()
  end
  return self.ConnectionState.Disconnected
end

function NetWorkBaseManager:GetServerLatencyMs()
  if self.ConnectObj ~= nil then
    return self.ConnectObj:GetServerLatencyMs()
  end
  return 999
end

return NetWorkBaseManager
