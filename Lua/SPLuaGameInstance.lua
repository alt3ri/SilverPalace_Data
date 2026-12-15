local SPLuaGameInstance = UnLua.Class()
print("Require SPLuaGameInstance")

function SPLuaGameInstance:ReceiveBeginPlay()
  self.GlobalManager = require("Global/g_GlobalManager")
  self.GlobalManager:OnInitialize()
  _SP.StartUpLogger = require("LuaBoot/StartUpLogger")
  self:RequireUtils()
  if _SP.StartUpFinished then
    _SP.StartUpLogger.Error("already startup finish , can not start again ")
  end
  _SP.OwningGameInstance = self
  self:BeginGameStart()
  _SP.StartUpFinished = true
end

function SPLuaGameInstance:RequireUtils()
  print("SPLuaGameInstance:RequireUtils")
  _SP.CPPUtil = require("Util/CPPUtil")
  _SP.SPUtil = require("Util/SPUtil")
  _SP.UIUtil = require("Util/UIUtil/UIUtil")
  _SP.DeclarationUtil = require("Util/DeclarationUtil")
  _SP.AudioUtil = require("Util/ThirdParty/Audio/AudioUtil")
  _SP.FileLoaderHelper = require("Util/FileLoaderHelper")
  _SP.DebugDrawUtil = require("Util/DebugUtil/DebugDrawUtil")
  _SP.BaseTypeUtil = require("Util/BaseTypeUtil")
  _SP.RichTextUtil = require("Util/RichTextUtil/RichTextUtil")
  _SP.LocalizeUtil = require("Util/LocalizeUtil/LocalizeUtil")
  _SP.PathUtil = require("Util/PathUtil/PathUtil")
  _SP.ReporterUtil = require("Util/ReporterUtil")
  _SP.ProfilerUtil = require("Util/LuaProfiler/ProfilerUtil")
end

function SPLuaGameInstance:BeginGameStart()
  local SPGameLuaEntry = require("LuaBoot/SPGameLuaEntry")
  SPGameLuaEntry:Init()
end

function SPLuaGameInstance:OnGameShutdown()
  _SP.StartUpLogger.Log("SPLuaGameInstance:OnGameShutdown")
  if _SP.SPGameLuaEntry ~= nil then
    _SP.SPGameLuaEntry:DeInit()
  end
  _SP.StartUpFinished = false
end

return SPLuaGameInstance
