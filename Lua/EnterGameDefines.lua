local EnterGameDefines = {}
EnterGameDefines.StepName = {
  VersionCheck = "VersionCheck",
  PakKey = "PakKey"
}
EnterGameDefines.StepOrder = {
  EnterGameDefines.StepName.VersionCheck,
  EnterGameDefines.StepName.PakKey
}
EnterGameDefines.PakKeyWaitTimeoutSec = 10
EnterGameDefines.TextId = {PakKeyIncomplete = 1010000118, Disconnected = 1010000120}
return EnterGameDefines
