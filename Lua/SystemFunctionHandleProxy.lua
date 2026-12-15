local SystemFunctionHandleProxy = _SP.MakeClass("Util/SystemFunction/SystemFunctionHandleProxyBase")

function SystemFunctionHandleProxy:OnConstruct(GameSubModuleBase, FunctionHandleParam)
  self.GameSubModuleBase = GameSubModuleBase
  self.FunctionHandleParam = FunctionHandleParam
  self.SystemFunctionHandle = nil
  self.SwitchHandle = nil
end

function SystemFunctionHandleProxy:OnInitialize()
  self:RegistSystemFunctionHandleDelegates()
end

function SystemFunctionHandleProxy:OnUnInitialize()
  _SP.SystemFunctionController:ReleaseSystemFunctionHandle(self.FunctionHandleParam.SystemFunctionType)
  self.SystemFunctionHandle = nil
  self.SwitchHandle = nil
end

function SystemFunctionHandleProxy:RegistSystemFunctionHandleDelegates()
  self.SystemFunctionHandle = _SP.SystemFunctionController:RequestSystemFunctionHandle(self.FunctionHandleParam.SystemFunctionType)
  if self.SystemFunctionHandle ~= nil then
    self.SystemFunctionHandle:RegisterOnSystemFunctionLock(self, self.OnSystemFunctionLock)
    self.SystemFunctionHandle:RegisterOnSystemFunctionUnlock(self, self.OnSystemFunctionUnLock)
    self.SystemFunctionHandle:RegisterOnSystemFunctionEnable(self, self.OnSystemFunctionEnable)
    self.SystemFunctionHandle:RegisterOnSystemFunctionDisable(self, self.OnSystemFunctionDisable)
    self.SystemFunctionHandle:RegisterOnSystemFunctionLoad(self, self.OnSystemFunctionLoad)
    self.SystemFunctionHandle:RegisterOnSystemFunctionActive(self, self.OnSystemFunctionActive)
    self.SystemFunctionHandle:RegisterOnSystemFunctionUpdate(self, self.OnSystemFunctionUpdate)
    self.SystemFunctionHandle:RegisterOnSystemFunctionDeActive(self, self.OnSystemFunctionDeActive)
    self.SystemFunctionHandle:RegisterOnSystemFunctionUnLoad(self, self.OnSystemFunctionUnLoad)
    self.SystemFunctionHandle:RegisterOnSystemFunctionSwitchStart(self, self.OnSystemFunctionSwitchStart)
    self.SystemFunctionHandle:RegisterOnSystemFunctionSwitchBeforeStep(self, self.OnSystemFunctionSwitchBeforeStep)
    self.SystemFunctionHandle:RegisterOnSystemFunctionSwitchAfterStep(self, self.OnSystemFunctionSwitchAfterStep)
    self.SystemFunctionHandle:RegisterOnSystemFunctionSwitchFinish(self, self.OnSystemFunctionSwitchFinish)
  end
end

function SystemFunctionHandleProxy:OnSystemFunctionLock(Params)
  self.GameSubModuleBase:OnSystemFunctionLock(Params, self.FunctionHandleParam.SystemFunctionType)
end

function SystemFunctionHandleProxy:OnSystemFunctionUnLock(Params)
  self.GameSubModuleBase:OnSystemFunctionUnLock(Params, self.FunctionHandleParam.SystemFunctionType)
end

function SystemFunctionHandleProxy:OnSystemFunctionEnable(Params)
  self.GameSubModuleBase:OnSystemFunctionEnable(Params, self.FunctionHandleParam.SystemFunctionType)
end

function SystemFunctionHandleProxy:OnSystemFunctionDisable(Params)
  self.GameSubModuleBase:OnSystemFunctionDisable(Params, self.FunctionHandleParam.SystemFunctionType)
end

function SystemFunctionHandleProxy:OnSystemFunctionLoad(Params, WaitingList)
  self.SwitchHandle = Params.SwitcherHandle
  self.GameSubModuleBase:OnSystemFunctionLoad(Params, WaitingList, self.FunctionHandleParam.SystemFunctionType)
end

function SystemFunctionHandleProxy:OnSystemFunctionActive(Params)
  self.GameSubModuleBase:OnSystemFunctionActive_SubModuleBase(Params, self.FunctionHandleParam.SystemFunctionType)
end

function SystemFunctionHandleProxy:OnSystemFunctionUpdate(Params, Reason)
  self.GameSubModuleBase:OnSystemFunctionUpdate(Params, Reason, self.FunctionHandleParam.SystemFunctionType)
end

function SystemFunctionHandleProxy:OnSystemFunctionDeActive(Params)
  self.GameSubModuleBase:OnSystemFunctionDeActive_SubModuleBase(Params, self.FunctionHandleParam.SystemFunctionType)
end

function SystemFunctionHandleProxy:OnSystemFunctionUnLoad(Params)
  self.GameSubModuleBase:OnSystemFunctionUnLoad(Params, self.FunctionHandleParam.SystemFunctionType)
end

function SystemFunctionHandleProxy:OnSystemFunctionSwitchStart(SwitcherHandle, SystemFunctionGroup_From, SystemFunctionGroup_To, SystemFunctionGroup_Belong)
  self.GameSubModuleBase:OnSystemFunctionSwitchStart(SwitcherHandle, SystemFunctionGroup_From, SystemFunctionGroup_To, SystemFunctionGroup_Belong, self.FunctionHandleParam.SystemFunctionType)
end

function SystemFunctionHandleProxy:OnSystemFunctionSwitchBeforeStep(SwitcherHandle, SystemFunctionGroup_From, SystemFunctionGroup_To, SystemFunctionGroup_Belong, StepName)
  self.GameSubModuleBase:OnSystemFunctionSwitchBeforeStep(SwitcherHandle, SystemFunctionGroup_From, SystemFunctionGroup_To, SystemFunctionGroup_Belong, StepName, self.FunctionHandleParam.SystemFunctionType)
end

function SystemFunctionHandleProxy:OnSystemFunctionSwitchAfterStep(SwitcherHandle, SystemFunctionGroup_From, SystemFunctionGroup_To, SystemFunctionGroup_Belong, StepName)
  self.GameSubModuleBase:OnSystemFunctionSwitchAfterStep(SwitcherHandle, SystemFunctionGroup_From, SystemFunctionGroup_To, SystemFunctionGroup_Belong, StepName, self.FunctionHandleParam.SystemFunctionType)
end

function SystemFunctionHandleProxy:OnSystemFunctionSwitchFinish(SwitcherHandle, SystemFunctionGroup_From, SystemFunctionGroup_To, SystemFunctionGroup_Belong, Result)
  self.GameSubModuleBase:OnSystemFunctionSwitchFinish(SwitcherHandle, SystemFunctionGroup_From, SystemFunctionGroup_To, SystemFunctionGroup_Belong, Result, self.FunctionHandleParam.SystemFunctionType)
end

return SystemFunctionHandleProxy
