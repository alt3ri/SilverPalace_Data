local SPGameLuaEntry = {}

function SPGameLuaEntry:Init()
  self:InitBaseEnv()
end

function SPGameLuaEntry:DeInit()
  _SP.ModuleManager:UnInitializeMainModule()
  self.LuaApp:DeInit()
end

function SPGameLuaEntry:InitBaseEnv()
  _SP.SPGameLuaEntry = self
  self.LuaApp = require("LuaBoot/LuaApp")
  self.LuaApp:Init()
end

return SPGameLuaEntry
