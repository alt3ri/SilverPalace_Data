local LuaCoreTicker = UnLua.Class()
local LuaCoreTickProxyPath = "Global/GlobalSystem/CoreTicker/lt_LuaCoreTickProxy_Base"
local LuaCoreTickProxyClass
local LuaCoreTickProxyPath_Module = "Global/GlobalSystem/CoreTicker/lt_LuaCoreTickProxy_Module"
local LuaCoreTickProxyClass_Module
local DEFAULT_CORE_TICK_TIME_BUDGET = 1
local DEFAULT_CORE_TICK_MAX_FRAME_COUNT = 3
local CORE_TICK_MODULE_MAGNIFICATION = 5

local function GetLuaCoreTickProxyClass()
  if nil == LuaCoreTickProxyClass then
    LuaCoreTickProxyClass = _SP.MakeClass(LuaCoreTickProxyPath)
  end
  return LuaCoreTickProxyClass
end

local function GetLuaCoreTickProxyClass_Module()
  if nil == LuaCoreTickProxyClass_Module then
    LuaCoreTickProxyClass_Module = _SP.MakeClass(LuaCoreTickProxyPath_Module)
  end
  return LuaCoreTickProxyClass_Module
end

function LuaCoreTicker:OnInit()
  _SP.Logger.Log("LuaCoreTicker:OnInit")
  _SP.LuaCoreTicker = self
  self.ActivePauseTypes = {}
  local ProxyClass = GetLuaCoreTickProxyClass()
  local ProxyClass_Module = GetLuaCoreTickProxyClass_Module()
  local CoreTickTimeBudget = self.CoreTickTimeBudget or DEFAULT_CORE_TICK_TIME_BUDGET
  local CoreTickMaxFrameCount = self.CoreTickMaxFrameCount or DEFAULT_CORE_TICK_MAX_FRAME_COUNT
  print(string.format("[LuaCoreTicker] OnInit TimeBudget : %s , MaxFrameCount : %s", tostring(CoreTickTimeBudget), tostring(CoreTickMaxFrameCount)))
  self.FastTickProxy = ProxyClass.New(0, 1, "Fast", "LuaCoreTicker_FastTick", false)
  self.CoreTickProxy_Global = ProxyClass.New(0, 1, "Core_Global", "LuaCoreTicker_Global", false)
  self.CoreTickProxy_Module = ProxyClass_Module.New(CoreTickTimeBudget, CoreTickMaxFrameCount, "Core_Module", "LuaCoreTicker_Module", false)
  self.CoreTickProxy_Register = ProxyClass.New(CoreTickTimeBudget / CORE_TICK_MODULE_MAGNIFICATION, CoreTickMaxFrameCount, "Core_Register", "LuaCoreTicker_Register", false)
  if _SP.OwningGameInstance ~= nil then
    local Manager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance)
    if nil ~= Manager and nil ~= Manager.GetLoadedPauseConfig then
      local LoadedConfig = Manager:GetLoadedPauseConfig()
      if nil ~= LoadedConfig then
        self:OnPauseConfigReloaded(LoadedConfig)
      end
    end
  end
end

function LuaCoreTicker:OnDeInit()
  self:OnDeInit_FromLua()
end

function LuaCoreTicker:OnDeInit_FromLua()
  if self.CoreTickProxy_Global ~= nil then
    self.CoreTickProxy_Global:Clear()
  end
  if nil ~= self.CoreTickProxy_Module then
    self.CoreTickProxy_Module:Clear()
  end
  if nil ~= self.CoreTickProxy_Register then
    self.CoreTickProxy_Register:Clear()
  end
  if nil ~= self.FastTickProxy then
    self.FastTickProxy:Clear()
  end
end

function LuaCoreTicker:SetCoreTickBudgetInfo(TimeBudget, MaxFrameCount)
  print(string.format("[LuaCoreTicker] SetCoreTickBudgetInfo TimeBudget : %s , MaxFrameCount : %s", tostring(TimeBudget), tostring(MaxFrameCount)))
  self.CoreTickTimeBudget = math.max(tonumber(TimeBudget) or 1, 1)
  self.CoreTickMaxFrameCount = math.max(tonumber(MaxFrameCount) or 1, 1)
  if self.CoreTickProxy_Module ~= nil then
    self.CoreTickProxy_Module:SetBudgetInfo(self.CoreTickTimeBudget, self.CoreTickMaxFrameCount)
  end
  if nil ~= self.CoreTickProxy_Register then
    self.CoreTickProxy_Register:SetBudgetInfo(self.CoreTickTimeBudget / CORE_TICK_MODULE_MAGNIFICATION, self.CoreTickMaxFrameCount)
  end
end

function LuaCoreTicker:SetCoreTickBudgetInfo_FromScale(ScaleLevel)
  local ScalePlatform = _SP.DynamicScaleSystem:GetScalePlatform()
  print(string.format("[LuaCoreTicker] SetCoreTickBudgetInfo_FromScale ScalePlatform : %s , ScaleLevel : %s", tostring(ScalePlatform), tostring(ScaleLevel)))
  if self.LuaCoreTickerConfig == nil then
    self.LuaCoreTickerConfig = require("Global/GlobalSystem/CoreTicker/LuaCoreTickerConfig")
  end
  local Config = self.LuaCoreTickerConfig.DynamicScaleConfig[ScalePlatform]
  if nil == Config or nil == Config[ScaleLevel] then
    print(string.format("[LuaCoreTicker] SetCoreTickBudgetInfo_FromScale Failed, ScalePlatform: %s , MaxFrameCount : %s", tostring(ScalePlatform), tostring(ScaleLevel)))
    return
  end
  local TimeBudget = Config[ScaleLevel].TimeBudget
  local MaxFrameCount = Config[ScaleLevel].MaxFrameCount
  if nil == TimeBudget then
    _SP.Logger.LogError("LuaCoreTicker:SetCoreTickBudgetInfo_FromScale ScaleLevel : %s Config[ScaleLevel].TimeBudget is nil", tostring(ScaleLevel))
    return
  end
  if nil == MaxFrameCount then
    _SP.Logger.LogError("LuaCoreTicker:SetCoreTickBudgetInfo_FromScale ScaleLevel : %s Config[ScaleLevel].MaxFrameCount is nil", tostring(ScaleLevel))
    return
  end
  self:SetCoreTickBudgetInfo(TimeBudget, MaxFrameCount)
end

function LuaCoreTicker:RegisterLuaCoreTick_Global(TableRef, Callback)
  if self.CoreTickProxy_Global == nil then
    _SP.Logger.LogError("LuaCoreTicker:RegisterLuaCoreTick CoreTickProxy is not valid")
    return
  end
  local CallerFileName = "GDefine GET_FUNCTION_CALLER_NAME Not Open"
  local ProfileTag = "GDefine PROFILER Not Open"
  local TickerListenerID = self.CoreTickProxy_Global:AddTickInfo(TableRef, Callback, ProfileTag, CallerFileName)
  if nil ~= TickerListenerID then
    _SP.Logger.LogWithGFrameNumber("LuaCoreTicker:RegisterLuaCoreTick info : %s ID : %s", CallerFileName, tostring(TickerListenerID))
  end
  return TickerListenerID
end

function LuaCoreTicker:UnRegisterLuaCoreTick_Global(tickerlinsterID)
  local CallerFileName = "GDefine GET_FUNCTION_CALLER_NAME Not Open"
  _SP.Logger.LogWithGFrameNumber("LuaCoreTicker:UnRegisterLuaCoreTick info : %s ID : %s", CallerFileName, tostring(tickerlinsterID))
  if self.CoreTickProxy_Global == nil then
    _SP.Logger.LogError("LuaCoreTicker:UnRegisterLuaCoreTick CoreTickProxy is not valid")
    return
  end
  self.CoreTickProxy_Global:RemoveTickInfo(tickerlinsterID, CallerFileName)
end

function LuaCoreTicker:RegisterLuaCoreTick(TableRef, Callback)
  if self.CoreTickProxy_Register == nil then
    _SP.Logger.LogError("LuaCoreTicker:RegisterLuaCoreTick CoreTickProxy is not valid")
    return
  end
  local CallerFileName = "GDefine GET_FUNCTION_CALLER_NAME Not Open"
  local ProfileTag = "GDefine PROFILER Not Open"
  local TickerListenerID = self.CoreTickProxy_Register:AddTickInfo(TableRef, Callback, ProfileTag, CallerFileName)
  if nil ~= TickerListenerID then
    _SP.Logger.LogWithGFrameNumber("LuaCoreTicker:RegisterLuaCoreTick info : %s ID : %s", CallerFileName, tostring(TickerListenerID))
  end
  return TickerListenerID
end

function LuaCoreTicker:UnRegisterLuaCoreTick(tickerlinsterID)
  local CallerFileName = "GDefine GET_FUNCTION_CALLER_NAME Not Open"
  _SP.Logger.LogWithGFrameNumber("LuaCoreTicker:UnRegisterLuaCoreTick info : %s ID : %s", CallerFileName, tostring(tickerlinsterID))
  if self.CoreTickProxy_Register == nil then
    _SP.Logger.LogError("LuaCoreTicker:UnRegisterLuaCoreTick CoreTickProxy is not valid")
    return
  end
  self.CoreTickProxy_Register:RemoveTickInfo(tickerlinsterID, CallerFileName)
end

function LuaCoreTicker:RegisterLuaCoreTick_FastTick(TableRef, Callback)
  if self.FastTickProxy == nil then
    _SP.Logger.LogError("LuaCoreTicker:RegisterLuaCoreTick_FastTick FastTickProxy is not valid")
    return
  end
  local CallerFileName = "GDefine GET_FUNCTION_CALLER_NAME Not Open"
  local ProfileTag = "GDefine PROFILER Not Open"
  local TickerListenerID = self.FastTickProxy:AddTickInfo(TableRef, Callback, ProfileTag, CallerFileName)
  if nil ~= TickerListenerID then
    _SP.Logger.LogWithGFrameNumber("LuaCoreTicker:RegisterLuaCoreTick_FastTick info : %s ID : %s", CallerFileName, tostring(TickerListenerID))
  end
  return TickerListenerID
end

function LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(tickerlinsterID_Fast)
  local CallerFileName = "GDefine GET_FUNCTION_CALLER_NAME Not Open"
  _SP.Logger.LogWithGFrameNumber("LuaCoreTicker:UnRegisterLuaCoreTick_FastTick info : %s ID : %s", CallerFileName, tostring(tickerlinsterID_Fast))
  if self.FastTickProxy == nil then
    _SP.Logger.LogError("LuaCoreTicker:UnRegisterLuaCoreTick_FastTick FastTickProxy is not valid")
    return
  end
  self.FastTickProxy:RemoveTickInfo(tickerlinsterID_Fast)
end

function LuaCoreTicker:ResetTickData_Module()
  local CallerFileName = "GDefine GET_FUNCTION_CALLER_NAME Not Open"
  _SP.Logger.LogWithGFrameNumber("LuaCoreTicker:ResetTickData_Module Caller : %s", tostring(CallerFileName))
  if self.CoreTickProxy_Module ~= nil then
    self.CoreTickProxy_Module:ResetTickData(true)
  else
    _SP.Logger.LogError("LuaCoreTicker:ResetTickData_Module CoreTickProxy_Module is nil")
  end
end

function LuaCoreTicker:ResetTickToModule_Module(InModule)
  local CallerFileName = "GDefine GET_FUNCTION_CALLER_NAME Not Open"
  _SP.Logger.LogWithGFrameNumber("LuaCoreTicker:ResetTickToModule_Module Caller : %s", tostring(CallerFileName))
  if self.CoreTickProxy_Module ~= nil then
    self.CoreTickProxy_Module:ResetToMainModule(InModule)
  else
    _SP.Logger.LogError("LuaCoreTicker:ResetTickToModule_Module CoreTickProxy_Module is nil")
  end
end

function LuaCoreTicker:OnLuaCoreTick(TimeStamp)
  if self.CoreTickProxy_Global ~= nil then
    if nil ~= self.CoreTickProxy_Module and 0 == self.CoreTickProxy_Module.TickPtr then
      self.CoreTickProxy_Global:OnCoreTick(TimeStamp)
    end
  else
    _SP.Logger.LogWarn("LuaCoreTicker:OnLuaCoreTick CoreTickProxy_Global is not valid")
  end
  if nil ~= self.CoreTickProxy_Module then
    self.CoreTickProxy_Module:OnCoreTick(TimeStamp)
  else
    _SP.Logger.LogWarn("LuaCoreTicker:OnLuaCoreTick CoreTickProxy_Module is not valid")
  end
  if nil ~= self.CoreTickProxy_Register then
    self.CoreTickProxy_Register:OnCoreTick(TimeStamp)
  else
    _SP.Logger.LogWarn("LuaCoreTicker:OnLuaCoreTick CoreTickProxy_Register is not valid")
  end
end

function LuaCoreTicker:OnLuaFastCoreTick(TimeStamp)
  _SP.GEnv.GameFrameNumber = UE.USPGameLuaFunctionLibrary.FrameNumber()
  if self.FastTickProxy == nil then
    _SP.Logger.LogError("LuaCoreTicker:OnLuaFastCoreTick FastTickProxy is not valid")
    return
  end
  self.FastTickProxy:OnCoreTick(TimeStamp)
end

local PauseTypeConfigFieldMap = {}
do
  local ESPauseType = UE.ESPGameSystemPauseType
  if nil ~= ESPauseType then
    PauseTypeConfigFieldMap[ESPauseType.UIOpen] = "bEnableUIOpenPause"
    PauseTypeConfigFieldMap[ESPauseType.EnterBattle] = "bEnableEnterBattlePause"
  end
end

local function IsSubModulePauseEnabled(Cache, SubModule, PauseType)
  if nil == Cache then
    return false
  end
  local TypeFlags = Cache[SubModule.SubModuleName]
  return nil ~= TypeFlags and true == TypeFlags[PauseType]
end

local function NotifySubModulesGlobalPause(Ticker, PauseType, bEnter)
  local ModuleManager = _SP.ModuleManager
  local CurrentModule = ModuleManager and ModuleManager.CurrentModule
  if nil == CurrentModule or nil == CurrentModule.SubModules then
    return
  end
  local Cache = Ticker.SubModulePauseCache
  for _, SubModule in pairs(CurrentModule.SubModules) do
    if nil ~= SubModule then
      if bEnter then
        if IsSubModulePauseEnabled(Cache, SubModule, PauseType) then
          SubModule.GlobalPausedTypes = SubModule.GlobalPausedTypes or {}
          SubModule.GlobalPausedTypes[PauseType] = true
          SubModule:EnterPause(PauseType)
        end
      elseif nil ~= SubModule.GlobalPausedTypes and SubModule.GlobalPausedTypes[PauseType] == true then
        SubModule.GlobalPausedTypes[PauseType] = nil
        SubModule:ExitPause(PauseType)
      end
    end
  end
end

function LuaCoreTicker:OnPauseConfigReloaded(Config)
  self.SubModulePauseCache = nil
  if nil == Config then
    return
  end
  local ConfigMap = Config.SubModulePauseConfigMap
  if nil == ConfigMap then
    return
  end
  local Cache = {}
  for SubModuleName, Switch in pairs(ConfigMap) do
    local TypeFlags = {}
    for PauseType, FieldName in pairs(PauseTypeConfigFieldMap) do
      TypeFlags[PauseType] = true == Switch[FieldName]
    end
    Cache[SubModuleName] = TypeFlags
  end
  self.SubModulePauseCache = Cache
end

function LuaCoreTicker:OnEnterGlobalSystemPause(PauseType)
  self.ActivePauseTypes = self.ActivePauseTypes or {}
  self.ActivePauseTypes[PauseType] = true
  NotifySubModulesGlobalPause(self, PauseType, true)
end

function LuaCoreTicker:OnExitGlobalSystemPause(PauseType)
  if self.ActivePauseTypes ~= nil then
    self.ActivePauseTypes[PauseType] = nil
  end
  NotifySubModulesGlobalPause(self, PauseType, false)
end

function LuaCoreTicker:NotifySubModuleRegistered(SubModule)
  if nil == SubModule or nil == self.ActivePauseTypes then
    return
  end
  local Cache = self.SubModulePauseCache
  for PauseType, bActive in pairs(self.ActivePauseTypes) do
    if true == bActive and IsSubModulePauseEnabled(Cache, SubModule, PauseType) then
      SubModule.GlobalPausedTypes = SubModule.GlobalPausedTypes or {}
      SubModule.GlobalPausedTypes[PauseType] = true
      SubModule:EnterPause(PauseType)
    end
  end
end

function LuaCoreTicker:NotifySubModuleUnregistered(SubModule)
  if nil == SubModule or nil == SubModule.GlobalPausedTypes then
    return
  end
  for PauseType, bEntered in pairs(SubModule.GlobalPausedTypes) do
    if true == bEntered then
      SubModule.GlobalPausedTypes[PauseType] = nil
      SubModule:ExitPause(PauseType)
    end
  end
  SubModule.GlobalPausedTypes = nil
end

function LuaCoreTicker:IsGlobalSystemPauseActive(PauseType)
  return self.ActivePauseTypes ~= nil and self.ActivePauseTypes[PauseType] == true
end

function LuaCoreTicker:GetFastProfileTag(StackLevel)
  return ""
end

function LuaCoreTicker:GetProfileTag(system)
  return ""
end

return LuaCoreTicker
