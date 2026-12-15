local GameSubModuleSystemBase = {}

function GameSubModuleSystemBase:OnConstruct_SubModuleSystemBase(ParentSubModule, WaitingList)
  self.ParentSubModule = ParentSubModule
  self.SubModuleConfig = ParentSubModule.SubModuleConfig
  self.MainModuleConfig = ParentSubModule.MainModuleConfig
  self:OnConstruct(WaitingList)
end

function GameSubModuleSystemBase:OnConstruct(WaitingList)
end

function GameSubModuleSystemBase:OnSystemFunctionConstruct_SubModuleSystemBase(Params, WaitingList)
  self:OnSystemFunctionConstruct(Params, WaitingList)
end

function GameSubModuleSystemBase:OnSystemFunctionConstruct(Params, WaitingList)
end

function GameSubModuleSystemBase:OnCoreTick(DeltaTime)
end

function GameSubModuleSystemBase:GetSubModule()
  return self.ParentSubModule
end

function GameSubModuleSystemBase:GetOtherSubModule(TargetSubModule)
  if self.ParentSubModule ~= nil then
    return self.ParentSubModule:GetOtherSubModule(TargetSubModule)
  end
end

function GameSubModuleSystemBase:GetSubModuleOtherSystem(SystemName)
  return self.ParentSubModule:GetSubModuleSystem(SystemName)
end

function GameSubModuleSystemBase:RequestGlobalSystemPause(PauseType)
  if _SP.OwningGameInstance ~= nil and nil ~= _SP.OwningGameInstance.RequestGlobalSystemPause then
    _SP.OwningGameInstance:RequestGlobalSystemPause(PauseType, self.SubSystemName)
  end
end

function GameSubModuleSystemBase:CancelGlobalSystemPause(PauseType)
  if _SP.OwningGameInstance ~= nil and nil ~= _SP.OwningGameInstance.CancelGlobalSystemPause then
    _SP.OwningGameInstance:CancelGlobalSystemPause(PauseType, self.SubSystemName)
  end
end

function GameSubModuleSystemBase:OnInitialize_SubModuleSystemBase(ParentSubModule, WaitingList)
  if self.ParentSubModule and self.ParentSubModule.bCreatedViewModel == true then
    self.ViewModel = self.ParentSubModule:GetViewModel()
  end
  self:OnInitialize(WaitingList)
end

function GameSubModuleSystemBase:OnUnInitialize_SubModuleSystemBase()
  _SP.Logger.LogWithGFrameNumber("GameSubModuleSystemBase:OnUnInitialize_SubModuleSystemBase SubSystem : %s , SubModulePath : %s", tostring(self.SubSystemName), tostring(self.ParentSubModule.SubModulePath))
  self:OnUnInitialize()
end

function GameSubModuleSystemBase:OnActive_SubModuleSystemBase(WaitingList)
  _SP.Logger.LogWithGFrameNumber("GameSubModuleSystemBase:OnActive_SubModuleSystemBase SubSystem : %s , SubModulePath : %s", tostring(self.SubSystemName), tostring(self.ParentSubModule.SubModulePath))
  self:OnActive(WaitingList)
end

function GameSubModuleSystemBase:OnClear_SubModuleSystemBase(WaitingList)
  _SP.Logger.LogWithGFrameNumber("GameSubModuleSystemBase:OnClear_SubModuleSystemBase SubSystem : %s , SubModulePath : %s", tostring(self.SubSystemName), tostring(self.ParentSubModule.SubModulePath))
  self:OnClear(WaitingList)
end

function GameSubModuleSystemBase:OnInitializeNetworkData_SubModuleSystemBase(WaitingList)
  _SP.Logger.LogWithGFrameNumber("GameSubModuleSystemBase:OnInitializeNetworkData_SubModuleSystemBase SubSystem : %s , SubModulePath : %s", tostring(self.SubSystemName), tostring(self.ParentSubModule.SubModulePath))
  self:OnInitializeNetworkData(WaitingList)
end

function GameSubModuleSystemBase:OnInitializeNetworkData(WaitingList)
end

function GameSubModuleSystemBase:OnActive(WaitingList)
end

function GameSubModuleSystemBase:OnClear(WaitingList)
end

function GameSubModuleSystemBase:OnInitialize(WaitingList)
end

function GameSubModuleSystemBase:OnUnInitialize()
end

function GameSubModuleSystemBase:GetEnableDebug()
end

function GameSubModuleSystemBase:OnSystemFunctionLock(Params, SystemFunctionType)
end

function GameSubModuleSystemBase:OnSystemFunctionUnLock(Params, SystemFunctionType)
end

function GameSubModuleSystemBase:OnSystemFunctionEnable(Params, SystemFunctionType)
end

function GameSubModuleSystemBase:OnSystemFunctionDisable(Params, SystemFunctionType)
end

function GameSubModuleSystemBase:OnSystemFunctionLoad(Params, WaitingList, SystemFunctionType)
end

function GameSubModuleSystemBase:OnSystemFunctionActive(Params, SystemFunctionType)
  local Proxy = self.ParentSubModule:GetSystemFunctionHandleProxy(SystemFunctionType)
  if nil == Proxy then
    return
  end
  Proxy:OpenWidget(self.ParentSubModule, Proxy.FunctionHandleParam)
end

function GameSubModuleSystemBase:OnSystemFunctionUpdate(Params, Reason, SystemFunctionType)
end

function GameSubModuleSystemBase:OnSystemFunctionDeActive(Params, SystemFunctionType)
  local Proxy = self.ParentSubModule:GetSystemFunctionHandleProxy(SystemFunctionType)
  if nil == Proxy then
    return
  end
  Proxy:CloseWidget(self.ParentSubModule, Proxy.FunctionHandleParam)
end

function GameSubModuleSystemBase:OnSystemFunctionUnLoad(Params, SystemFunctionType)
end

function GameSubModuleSystemBase:OnSystemFunctionSwitchStart(SwitcherHandle, SystemFunctionGroup_From, SystemFunctionGroup_To, SystemFunctionGroup_Belong, SystemFunctionType)
end

function GameSubModuleSystemBase:OnSystemFunctionSwitchBeforeStep(SwitcherHandle, SystemFunctionGroup_From, SystemFunctionGroup_To, SystemFunctionGroup_Belong, StepName, SystemFunctionType)
end

function GameSubModuleSystemBase:OnSystemFunctionSwitchAfterStep(SwitcherHandle, SystemFunctionGroup_From, SystemFunctionGroup_To, SystemFunctionGroup_Belong, StepName, SystemFunctionType)
end

function GameSubModuleSystemBase:OnSystemFunctionSwitchFinish(SwitcherHandle, SystemFunctionGroup_From, SystemFunctionGroup_To, SystemFunctionGroup_Belong, Result, SystemFunctionType)
end

return GameSubModuleSystemBase
