local LuaApp = {}

function LuaApp:Init()
  _SP.GEnv = require("GEnv")
  _SP.LuaApp = self
  _SP.Logger.Log("LuaApp: PC")
  _SP.Logger.Log("LuaApp: PC GEnv Platform: " .. tostring(_SP.GEnv.Platform))
  _SP.LogStack()
  _SP.Logger.Log("LuaApp: NOT MOBILE")
  _SP.Logger.Log("LuaApp: NOT MOBILE GEnv Platform: " .. tostring(_SP.GEnv.Platform))
  _SP.LogStack()
  self:DetectWindowsLauncher()
  self:InitLogVerbosity()
  self:InitPSOReporter()
  self:LuaCallInitLogicGame()
  self:InitLuaLogicGame()
  _SP.DisableMakeGlobal()
end

function LuaApp:DeInit()
  print("LuaApp:DeInit")
  if _SP.OwningGameInstance ~= nil and nil ~= _SP.OwningGameInstance.ResetGlobalSystemPause then
    _SP.OwningGameInstance:ResetGlobalSystemPause()
  end
  print("LuaApp call _SP.GlobalManager:DeInitLuaLogicGame begin")
  _SP.GlobalManager:DeInitLuaLogicGame()
  print("LuaApp call _SP.GlobalManager:DeInitLuaLogicGame end")
  print("LuaApp call _SP.GlobalManager:DeInitLogicGame begin")
  _SP.GlobalManager:DeInitLogicGame()
  print("LuaApp call _SP.GlobalManager:DeInitLogicGame end")
  _SP.LuaCoreTicker:OnDeInit_FromLua()
  _SP.Logger.Log("LuaApp: PC")
  _SP.Logger.Log("LuaApp: PC GEnv Platform: " .. tostring(_SP.GEnv.Platform))
  _SP.LogStack()
  _SP.Logger.Log("LuaApp: NOT MOBILE")
  _SP.Logger.Log("LuaApp: NOT MOBILE GEnv Platform: " .. tostring(_SP.GEnv.Platform))
  _SP.LogStack()
end

function LuaApp:DELEGATE_Check_FORCE()
end

function LuaApp:DetectWindowsLauncher()
  if not _SP.CPPUtil.IsWindowsLauncher() then
    return
  end
  print("LuaApp:DetectWindowsLauncher")
  local cmdline = UE.USPFunctionLibrary.GetCommandLine()
  print("LuaApp:DetectWindowsLauncher command line: " .. cmdline)
  local startedByLauncher = UE.UWindowsLauncherExt.Get():VerifyLaunchToken(cmdline)
  if startedByLauncher then
    print("LuaApp:DetectWindowsLauncher the game is started by launcher, continue...")
  else
    print("LuaApp:DetectWindowsLauncher the game is not started by launcher, continue without jumping back to launcher...")
    UE.UWindowsLauncherExt.Get():ExitGame()
  end
end

function LuaApp:InitLogVerbosity()
  print("LuaApp:InitLogVerbosity")
  local logVerbosity = _SP.CPPUtil.GetIniInfo("LogVerbosity.ini", "Log", "LogVerbosity")
  if logVerbosity then
    print("LuaApp:InitLogVerbosity logVerbosity: " .. logVerbosity)
    UE.ULogVerbosityExt.Get():SetOutputVerbosity(logVerbosity)
  end
  local reportLogVerbosity = _SP.CPPUtil.GetIniInfo("LogVerbosity.ini", "Log", "ReportLogVerbosity")
  if reportLogVerbosity then
    print("LuaApp:InitLogVerbosity reportLogVerbosity: " .. reportLogVerbosity)
    UE.ULogVerbosityExt.Get():SetReportVerbosity(reportLogVerbosity)
  end
end

function LuaApp:InitPSOReporter()
  print("LuaApp:InitPSOReporter")
  UE.UPSOReporterExt.Get():InitPSOReporter()
end

function LuaApp:LuaCallInitLogicGame()
  print("LuaApp:LuaCallInitLogicGame")
  print("LuaApp:LuaCallInitLogicGame CreateLuaCoreTicker")
  _SP.OwningGameInstance:CreateLuaCoreTicker()
  print("LuaApp:LuaCallInitLogicGame CreateLuaNotifyObject")
  _SP.OwningGameInstance:CreateLuaNotifyObject()
  local bInitializeSpecial = false
  local ModuleType = _SP.CPPUtil.GetModuleTypeOnGameInitialize()
  print("CPPUtil.GetModuleTypeOnGameInitialize" .. tostring(ModuleType))
  print("Ready To Print Platform")
  print(_SP.CPPUtil.GetIniInfo("BaseVersion.ini", "ClientVersion", "TargetType"))
  print("Finished Print Platform")
  if false == bInitializeSpecial then
    print("LuaApp:LuaCallInitLogicGameFromNormalInitialize")
    _SP.GlobalManager:OnInitializeLogicGame()
  end
  print("LuaApp Call USPGameSystemManager StartPlay")
  UE.USPGameSystemManager.Get(_SP.OwningGameInstance):StartPlay()
  print("LuaApp Call USPGameSystemManager StartPlay Finish")
end

function LuaApp:InitLuaLogicGame()
  print("LuaApp:InitLuaLogicGame FromNormal")
  _SP.GlobalManager:OnInitializeLuaLogicGame()
end

return LuaApp
