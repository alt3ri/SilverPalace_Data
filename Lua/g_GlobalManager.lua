local GlobalManager = {}

function GlobalManager:OnInitialize()
  _SP = {}
  _SP.IsEditor = UE.USPGameLuaFunctionLibrary.IsEditor()
  _SP.IsStandaloneGame = UE.USPGameLuaFunctionLibrary.IsStandaloneGame()
  _SP.IsShipping = UE.USPGameLuaFunctionLibrary.IsShipping()
  _SP.Logger = require("Global/Common/Logger")
  _SP.ErrorReporter = require("Global/GlobalSystem/ErrorReporter")
  _SP.GlobalManager = self
  _SP.GDevSetting = require("GDevSetting")
  _SP.CommonDefine = require("Global/Common/CommonDefine")
  _SP.CommonEnumType = require("Global/Common/CommonEnumType")
  _SP.BaseType = require("Global/Common/BaseType")
  _SP.TypeConversion = require("Global/Common/TypeConversion")
  _SP.pb = require("pb")
  _SP.pb.option("enum_as_value")
  _SP.protobuf = require("Util/LuaProto/protoc")
  _SP.socket = require("socket")
  self.LuaSystemList = {}
  _SP.Logger.Log("GlobalManager:OnInitialize")
  require("SPEditor")
  require("Global/Common/GlobalFunction")
  self:CaptureBootSnapshot()
end

function GlobalManager:StartSystemAsyncLoadAsset(WaitingList)
  for _, value in pairs(self.LuaSystemList) do
    local system = _SP[value.key]
    if type(system) == "table" then
      system:StartAsyncLoadAsset_GlobalSystemBase(WaitingList, value.key)
    end
  end
end

function GlobalManager:OnInitializeLogicGame()
  _SP.Logger.Log("GlobalManager:OnInitializeLogicGame")
  local arrayTable = _SP.BaseType.TArray.newFromTable(_SP.CommonDefine.GlobalCppSystemList)
  local classStringArray = _SP.TypeConversion.toUETArray(arrayTable, _SP.TypeConversion.CppBaseType.string)
  UE.USPGameSystemManager.Get(_SP.OwningGameInstance):RegisterAllGameSystemFromLua(classStringArray)
end

function GlobalManager:OnInitializeLuaLogicGame()
  self:OnInitializeLuaLogicGame_Internal(_SP.CommonDefine.LuaLogicGameInitializer)
end

function GlobalManager:OnInitializeLuaLogicGame_Internal(SystemList)
  _SP.Logger.Log("GlobalManager:OnInitializeLuaLogicGame_Internal")
  for _, value in pairs(SystemList) do
    local className = value.key
    local path = value.path
    local GlobalSystem = _SP.MakeClass(path).New()
    _SP[className] = GlobalSystem
    GlobalSystem:OnInitialize()
  end
  self.LuaSystemList = SystemList
  for _, value in pairs(self.LuaSystemList) do
    local system = _SP[value.key]
    if nil ~= system then
      system:OnPostInitialize(system)
    else
      _SP.Logger.LogError("GlobalManager:OnInitializeLuaLogicGame_Internal PostInitialize : " .. tostring(value.key) .. " is not a valid system")
    end
  end
end

local BootLoadedSnapshot = {}
local KEEP_PREFIXES = {"UnLua/"}
local KEEP_EXACT = {}

local function should_keep_module(name)
  if nil == name then
    return true
  end
  if BootLoadedSnapshot[name] then
    return true
  end
  if KEEP_EXACT[name] then
    return true
  end
  for _, p in ipairs(KEEP_PREFIXES) do
    if string.sub(name, 1, #p) == p then
      return true
    end
  end
  return false
end

function GlobalManager:CaptureBootSnapshot()
  BootLoadedSnapshot = {}
  local n = 0
  for k in pairs(package.loaded) do
    BootLoadedSnapshot[k] = true
    n = n + 1
  end
  _SP.Logger.Log(string.format("GlobalManager:CaptureBootSnapshot count=%d", n))
end

function GlobalManager:DeInitLuaLogicGame()
  local luaSystemNum = #self.LuaSystemList
  for i = 1, luaSystemNum do
    local systemConfig = self.LuaSystemList[luaSystemNum - i + 1]
    if nil ~= systemConfig and nil ~= systemConfig.key then
      local system = _SP[systemConfig.key]
      if nil ~= system then
        _SP.Logger.Log("GlobalManager:DeInitLogicGame UnInitialize : " .. tostring(systemConfig.key))
        system:OnUnInitialize(system)
      end
      _SP[systemConfig.key] = nil
    end
  end
  self.LuaSystemList = {}
  local cleared = 0
  local kept = 0
  for k in pairs(package.loaded) do
    if should_keep_module(k) then
      kept = kept + 1
    else
      package.loaded[k] = nil
      cleared = cleared + 1
    end
  end
  local preload_cleared = 0
  for k in pairs(package.preload) do
    if not should_keep_module(k) then
      package.preload[k] = nil
      preload_cleared = preload_cleared + 1
    end
  end
  local hotreload_cleared = 0
  local ok, HotReload = pcall(require, "UnLua/HotReload")
  if ok and HotReload and HotReload.clear_loaded_cache then
    HotReload.clear_loaded_cache(function(name)
      return not should_keep_module(name)
    end)
    hotreload_cleared = 1
  end
end

function GlobalManager:DeInitLogicGame()
  _SP.Logger.Log("GlobalManager:DeInitLogicGame")
  local arrayTable = _SP.BaseType.TArray.newFromTable(_SP.CommonDefine.GlobalCppSystemList)
  local classStringArray = _SP.TypeConversion.toUETArray(arrayTable, _SP.TypeConversion.CppBaseType.string)
  UE.USPGameSystemManager.Get(_SP.OwningGameInstance):UnregisterAllGameSystemFromLua(classStringArray)
end

return GlobalManager
