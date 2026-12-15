local ConnectConfig = {}
ConnectConfig.Timeout = 1
ConnectConfig.EncryptType = 0
ConnectConfig.LoopInterval = 1
ConnectConfig.ClearBuffWhenReconnect = false
ConnectConfig.MaxMsgPkgSize = 1024000
ConnectConfig.MaxSendBuffLen = 1024000
ConnectConfig.MaxRecvBuffLen = 1024000
ConnectConfig.MaxBroadCastCount = 20
ConnectConfig.MaxBufferSize = 64000
ConnectConfig.HeartBeatOverSecond = 20
ConnectConfig.DisconnectOverSecond = 30
ConnectConfig.Wait1OverSecond = 30
ConnectConfig.ReconnectOverSecond = 30
ConnectConfig.ReconnectFailMaxCnt = 3
if _SP.IsEditor then
  ConnectConfig.HeartBeatOverSecond = 99999
end
ConnectConfig.UDPCMDid = {120, 20002}
ConnectConfig.ConnectType = {
  ECONNECT_TYPE_NONE = 0,
  ECONNECT_TYPE_TCP = 5,
  ECONNECT_TYPE_UDP = 9,
  ECONNECT_TYPE_ALL = 99
}
ConnectConfig.ConnectEventType = {
  None = 0,
  SocketConnected = 1,
  SessionEstablished = 2,
  SessionResumed = 3,
  LinkDown = 4,
  Reconnecting = 5,
  SessionDead = 6,
  DirRequestFailed = 16,
  DirSuccessWithAuthInfo = 17,
  DirSuccessNoAuthInfo = 18
}
return ConnectConfig
