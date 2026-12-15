local GameSubModuleBase = {}
GameSubModuleBase.SubModuleConfig = _SP.MakeClass("Module/ModuleBase/GameSubModuleConfigBase"):New()
GameSubModuleBase.SystemListConfig = _SP.MakeClass("Module/ModuleBase/GameSubModuleSystemListBase"):New()

function GameSubModuleBase:OnConstruct_SubModuleBase(MainModuleConfig, SubModulePath, MainModule, WaitingList)
  _SP.Logger.LogWithGFrameNumber("GameSubModuleBase:OnConstruct_SubModuleBase MainModule : %s , SubModulePath : %s", tostring(_SP.FindValueKeyInTbl(_SP.CommonDefine.ModuleType, MainModule.ModuleType)), tostring(SubModulePath))
  self.bInitializeOver = false
  self.MainModule = MainModule
  self.MainModuleConfig = MainModuleConfig
  self.SubModulePath = SubModulePath
  self.bIsActive = false
  self.HandleProxies = {}
  self:StartLoadAsset_OnConstruct_SubModuleBase(MainModuleConfig, SubModulePath, WaitingList)
  self:OnConstruct(self.MainModuleConfig, WaitingList)
end

function GameSubModuleBase:OnConstruct(MainModuleConfig, WaitingList)
end

function GameSubModuleBase:OnSystemFunctionConstruct_SubModuleBase(Params, WaitingList)
  self:OnSystemFunctionConstruct(Params, WaitingList)
  for _, SystemConfig in ipairs(self.SystemListConfig.value) do
    local SubSystem = self:GetSubModuleSystem(SystemConfig.SystemName)
    if nil ~= SubSystem then
      SubSystem:OnSystemFunctionConstruct_SubModuleSystemBase(Params, WaitingList)
    end
  end
end

function GameSubModuleBase:OnSystemFunctionConstruct(Params, WaitingList)
end

function GameSubModuleBase:OnInitialize_SubModuleBase(MainModuleConfig, WaitingList)
  _SP.Logger.LogWithGFrameNumber("GameSubModuleBase:OnInitialize_SubModuleBase MainModule : %s , SubModulePath : %s", tostring(_SP.FindValueKeyInTbl(_SP.CommonDefine.ModuleType, self.MainModule.ModuleType)), tostring(self.SubModulePath))
  self:OnInitialize(MainModuleConfig)
  for i = 1, #self.SystemListConfig.value do
    local SubSystemConfig = self.SystemListConfig.value[i]
    if nil == SubSystemConfig then
      _SP.Logger.LogWarn("GameSubModuleBase:OnInitialize_SubModuleBase SubSystemConfig is nil")
    else
      local SubSystem = self.SubSystems[SubSystemConfig.SystemName]
      if nil ~= SubSystem then
        SubSystem:OnInitialize_SubModuleSystemBase(self, WaitingList)
      end
    end
  end
  self.bInitializeOver = true
  if nil ~= _SP.LuaCoreTicker and nil ~= _SP.LuaCoreTicker.NotifySubModuleRegistered then
    _SP.LuaCoreTicker:NotifySubModuleRegistered(self)
  end
end

function GameSubModuleBase:OnInitializeNetworkData_SubModuleBase(WaitingList)
  _SP.Logger.LogWithGFrameNumber("GameSubModuleBase:OnInitializeNetworkData_SubModuleBase SubModulePath : %s", self.SubModulePath)
  for i = 1, #self.SystemListConfig.value do
    local SubSystem = self.SubSystems[self.SystemListConfig.value[i].SystemName]
    if nil ~= SubSystem then
      SubSystem:OnInitializeNetworkData_SubModuleSystemBase(WaitingList)
    end
  end
end

function GameSubModuleBase:GetOtherSubModule(SubModuleName)
  if self.MainModule ~= nil then
    return self.MainModule:GetSubModule(SubModuleName)
  end
end

function GameSubModuleBase:NeedAutoTickSystem_SubModuleBase()
  if self.NeedAutoTickSystem ~= nil then
    return self:NeedAutoTickSystem()
  end
  return false
end

function GameSubModuleBase:NeedAutoTickSystem()
  return false
end

function GameSubModuleBase:GetBIsActive()
  return self.bIsActive
end

function GameSubModuleBase:SetSubModuleActive_SubModuleBase(WaitingList)
  self:OnSubModuleActive_SubModuleBase(WaitingList)
end

function GameSubModuleBase:OnStartFadeToShow()
end

function GameSubModuleBase:OnStartFadeToHide()
end

function GameSubModuleBase:OnSubModuleActive_SubModuleBase(WaitingList)
  self.bIsActive = true
  self:OnSubModuleActive(WaitingList)
  local SystemList = self.SystemListConfig.value
  for i = 1, #SystemList do
    local SubSystem = self.SubSystems[SystemList[i].SystemName]
    if nil ~= SubSystem then
      SubSystem:OnActive_SubModuleSystemBase(WaitingList)
    end
  end
end

function GameSubModuleBase:OnSubModuleClear_SubModuleBase(WaitingList)
  self.bIsActive = false
  self:OnSubModuleClear(WaitingList)
  local SystemList = self.SystemListConfig.value
  for i = 1, #SystemList do
    local SubSystem = self.SubSystems[SystemList[#SystemList - i + 1].SystemName]
    if nil ~= SubSystem then
      SubSystem:OnClear_SubModuleSystemBase(WaitingList)
    end
  end
end

function GameSubModuleBase:OnSubModuleActive(WaitingList)
end

function GameSubModuleBase:OnSubModuleClear(WaitingList)
end

function GameSubModuleBase:StartLoadAsset_OnConstruct_SubModuleBase(MainModuleConfig, SubModulePath, WaitingList)
  _SP.Logger.Log("StartLoadAsset_OnConstruct_SubModuleBase" .. tostring(MainModuleConfig.ModuleType))
  self.SubSystems = {}
  self:CollectSubSystem(self.SubSystems, WaitingList)
  self:StartLoadAsset(self.MainModuleConfig, self.SubModulePath, WaitingList)
end

function GameSubModuleBase:StartLoadAsset(MainModuleConfig, SubModulePath, WaitingList)
end

function GameSubModuleBase:CollectSubSystem(SubSystems, WaitingList)
  for i = 1, #self.SystemListConfig.value do
    _SP.Logger.Log(string.format("GameSubModuleBase:CollectSubSystem CurrentSubModule : %s , SystemName : %s , SystemPath : %s", self.SubModulePath, self.SystemListConfig.value[i].SystemName, self.SystemListConfig.value[i].SystemPath))
    local SubSystem = self:RequireSubSystem(self.SystemListConfig.value[i].SystemPath, WaitingList)
    SubSystem.SubSystemName = self.SystemListConfig.value[i].SystemName
    SubSystems[self.SystemListConfig.value[i].SystemName] = SubSystem
  end
end

function GameSubModuleBase:RequireSubSystem(SubSystemPath, WaitingList)
  local SubSystemClass = _SP.LuaClass_CustomConstruct(require(SubSystemPath), nil)
  local SubSystem = SubSystemClass.New()
  SubSystem.SubSystemPath = SubSystemPath
  SubSystem:OnConstruct_SubModuleSystemBase(self, WaitingList)
  return SubSystem
end

function GameSubModuleBase:OnInitialize(MainModuleConfig)
  _SP.Logger.LogWarn("GameSubModuleBase:OnInitialize Please override OnInitialize function in SubModule CurrentModule : %s", tostring(self.SubModulePath))
end

function GameSubModuleBase:OnUnInitialize_SubModuleBase(MainModuleConfig)
  _SP.Logger.LogWithGFrameNumber("GameSubModuleBase:OnUnInitialize_SubModuleBase CurrentMainModuleType : %s , SubModulePath : %s", tostring(MainModuleConfig.ModuleType), tostring(self.SubModulePath))
  if _SP.LuaCoreTicker ~= nil and nil ~= _SP.LuaCoreTicker.NotifySubModuleUnregistered then
    _SP.LuaCoreTicker:NotifySubModuleUnregistered(self)
  end
  local SystemList = self.SystemListConfig.value
  for i = 1, #SystemList do
    local SubSystem = self.SubSystems[SystemList[#SystemList - i + 1].SystemName]
    if nil ~= SubSystem then
      SubSystem:OnUnInitialize_SubModuleSystemBase()
    end
  end
  self:ReleaseAllProxies()
  self:OnUnInitialize(MainModuleConfig)
end

function GameSubModuleBase:OnCoreTick_SubModuleBase(DeltaTime)
  if self.SubSystems == nil then
    return
  end
  if self.bInitializeOver == false then
    return
  end
  if self:NeedAutoTickSystem_SubModuleBase() then
    if self:NeedAutoTickSubModule() then
      self:OnCoreTick(DeltaTime)
    end
    local SystemList = self.SystemListConfig.value
    for i = 1, #SystemList do
      local SubSystem = self.SubSystems[SystemList[i].SystemName]
      if nil ~= SubSystem then
        SubSystem:OnCoreTick(DeltaTime)
      end
    end
  end
end

function GameSubModuleBase:GetSubModuleSystem(SystemName)
  return self.SubSystems[SystemName]
end

function GameSubModuleBase:OnCoreTick(DeltaTime)
end

function GameSubModuleBase:NeedAutoTickSubModule()
  return false
end

function GameSubModuleBase:EnterPause(PauseType)
end

function GameSubModuleBase:ExitPause(PauseType)
end

function GameSubModuleBase:IsGlobalSystemPauseActive(PauseType)
  return self.GlobalPausedTypes ~= nil and self.GlobalPausedTypes[PauseType] == true
end

function GameSubModuleBase:OnUnInitialize(MainModuleConfig)
  _SP.Logger.LogWarn("GameSubModuleBase:OnUnInitialize Please override OnUnInitialize function in SubModule CurrentSubModule : %s", tostring(self.SubModulePath))
end

function GameSubModuleBase:SetEnableDebug(bEnable)
end

function GameSubModuleBase:GetProfileTag(system)
  local profileTag = "LuaTick_"
  if system.SubSystemName ~= nil then
    local mainModuleName = system.ParentSubModule.MainModule.MainModulePath
    mainModuleName = mainModuleName:match("([^/]+)$")
    mainModuleName = mainModuleName:gsub("MainModule_", "")
    profileTag = profileTag .. mainModuleName .. "_" .. system.SubSystemName
  else
    profileTag = profileTag .. tostring(system)
  end
  return profileTag
end

function GameSubModuleBase:GetEnableDebug()
end

function GameSubModuleBase:InitializeSystemFunctionHandle(FunctionHandleParams)
  if nil == FunctionHandleParams then
    _SP.Logger.LogError("GameSubModuleBase:InitializeSystemFunctionHandle FunctionHandleParams is nil")
    return nil
  end
  if nil == FunctionHandleParams.SystemFunctionType then
    _SP.Logger.LogError("GameSubModuleBase:InitializeSystemFunctionHandle SystemFunctionType is nil : %s", tostring(FunctionHandleParams.SystemFunctionType))
    return nil
  end
  local HandleProxyClass = _SP.MakeClass("/Util/SystemFunction/SystemFunctionHandleProxy")
  self.HandleProxies[FunctionHandleParams.SystemFunctionType] = HandleProxyClass.New(self, FunctionHandleParams)
  self.HandleProxies[FunctionHandleParams.SystemFunctionType]:OnInitialize()
  return self.HandleProxies[FunctionHandleParams.SystemFunctionType]
end

function GameSubModuleBase:InitializeSubSystemFunctionHandle(SubSystem, FunctionHandleParams)
  if nil == FunctionHandleParams then
    _SP.Logger.LogError("GameSubModuleBase:InitializeSubSystemFunctionHandle FunctionHandleParams is nil")
    return nil
  end
  if nil == FunctionHandleParams.SystemFunctionType then
    _SP.Logger.LogError("GameSubModuleBase:InitializeSubSystemFunctionHandle SystemFunctionType is nil : %s", tostring(FunctionHandleParams.SystemFunctionType))
    return nil
  end
  local HandleProxyClass = _SP.MakeClass("/Util/SystemFunction/SystemFunctionHandleProxy_SubSys")
  self.HandleProxies[FunctionHandleParams.SystemFunctionType] = HandleProxyClass.New(self, SubSystem, FunctionHandleParams)
  self.HandleProxies[FunctionHandleParams.SystemFunctionType]:OnInitialize()
  return self.HandleProxies[FunctionHandleParams.SystemFunctionType]
end

function GameSubModuleBase:GetSystemFunctionHandleProxy(SystemFunctionType)
  return self.HandleProxies[SystemFunctionType]
end

function GameSubModuleBase:OnSystemFunctionLock(Params, SystemFunctionType)
end

function GameSubModuleBase:OnSystemFunctionUnLock(Params, SystemFunctionType)
end

function GameSubModuleBase:OnSystemFunctionEnable(Params, SystemFunctionType)
end

function GameSubModuleBase:OnSystemFunctionDisable(Params, SystemFunctionType)
end

function GameSubModuleBase:OnSystemFunctionLoad(Params, WaitingList, SystemFunctionType)
end

function GameSubModuleBase:OnSystemFunctionActive_SubModuleBase(Params, SystemFunctionType)
  self:OnSystemFunctionActive(Params, SystemFunctionType)
end

function GameSubModuleBase:OnSystemFunctionActive(Params, SystemFunctionType)
  local Proxy = self:GetSystemFunctionHandleProxy(SystemFunctionType)
  if nil == Proxy then
    return
  end
  Proxy:OpenWidget(self, Proxy.FunctionHandleParam)
end

function GameSubModuleBase:OnSystemFunctionUpdate(Params, Reason, SystemFunctionType)
end

function GameSubModuleBase:OnSystemFunctionDeActive_SubModuleBase(Params, SystemFunctionType)
  self:OnSystemFunctionDeActive(Params, SystemFunctionType)
end

function GameSubModuleBase:OnSystemFunctionDeActive(Params, SystemFunctionType)
  local Proxy = self:GetSystemFunctionHandleProxy(SystemFunctionType)
  if nil == Proxy then
    return
  end
  Proxy:CloseWidget(self, Proxy.FunctionHandleParam)
end

function GameSubModuleBase:OnSystemFunctionUnLoad(Params, SystemFunctionType)
end

function GameSubModuleBase:OnSystemFunctionSwitchStart(SwitcherHandle, SystemFunctionGroup_From, SystemFunctionGroup_To, SystemFunctionGroup_Belong, SystemFunctionType)
end

function GameSubModuleBase:OnSystemFunctionSwitchBeforeStep(SwitcherHandle, SystemFunctionGroup_From, SystemFunctionGroup_To, SystemFunctionGroup_Belong, StepName, SystemFunctionType)
end

function GameSubModuleBase:OnSystemFunctionSwitchAfterStep(SwitcherHandle, SystemFunctionGroup_From, SystemFunctionGroup_To, SystemFunctionGroup_Belong, StepName, SystemFunctionType)
end

function GameSubModuleBase:OnSystemFunctionSwitchFinish(SwitcherHandle, SystemFunctionGroup_From, SystemFunctionGroup_To, SystemFunctionGroup_Belong, Result, SystemFunctionType)
end

function GameSubModuleBase:ReleaseAllProxies()
  for _, Proxy in pairs(self.HandleProxies) do
    Proxy:OnUnInitialize()
  end
  _SP.SPUtil.ResetTable(self.HandleProxies)
end

return GameSubModuleBase
