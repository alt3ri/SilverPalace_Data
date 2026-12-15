local QueueDefines = {}
QueueDefines.NtfHeartbeatTimeoutSec = 20
QueueDefines.State = {
  Default = 0,
  InQueue = 1,
  QueueFinished = 2
}
return QueueDefines
