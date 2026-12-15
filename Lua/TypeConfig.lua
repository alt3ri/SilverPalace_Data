local TypeConfig = {}
TypeConfig.ConnectionState = {
  Disconnected = 0,
  Connecting = 1,
  Connected = 5,
  EstablishPending = 2,
  Established = 3,
  Reconnecting = 4
}
TypeConfig.ConnectState = {
  Running = 0,
  Reconnecting = 1,
  Reconnected = 2,
  StayInQueue = 3,
  Error = 4
}
TypeConfig.ConnectError = {
  ConnectFailed = 1,
  TimeOut = 2,
  InvalidToken = 3,
  UnkonwError = 10086
}
TypeConfig.ConnectEvent = {
  Connected = 1,
  DisConnected = 2,
  Reconnecting = 3,
  EstablishPending = 4,
  OnEstablish = 5,
  ReconnectAck = 6
}
return TypeConfig
