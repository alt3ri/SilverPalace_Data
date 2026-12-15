local SystemFunctionHandleProxy_SubSys = _SP.MakeClass("Util/SystemFunction/SystemFunctionHandleProxyBase")

function SystemFunctionHandleProxy_SubSys:OnConstruct(GameSubModuleBase, TargetSubSystem, FunctionHandleParam)
  self.GameSubModuleBase = GameSubModuleBase
  self.TargetSubSystem = TargetSubSystem
  self.FunctionHandleParam = FunctionHandleParam
  self.SystemFunctionHandle = nil
  self.SwitchHandle = nil
end

function SystemFunctionHandleProxy_SubSys:OnInitialize()
  self:RegistSystemFunctionHandleDelegates()
end

function SystemFunctionHandleProxy_SubSys:OnUnInitialize()
  _SP.SystemFunctionController:ReleaseSystemFunctionHandle(self.FunctionHandleParam.SystemFunctionType)
  self.SystemFunctionHandle = nil
  self.SwitchHandle = nil
end

function SystemFunctionHandleProxy_SubSys:RegistSystemFunctionHandleDelegates()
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

function SystemFunctionHandleProxy_SubSys:OnSystemFunctionLock(Params)
  self.TargetSubSystem:OnSystemFunctionLock(Params, self.FunctionHandleParam.SystemFunctionType)
end

function SystemFunctionHandleProxy_SubSys:OnSystemFunctionUnLock(Params)
  self.TargetSubSystem:OnSystemFunctionUnLock(Params, self.FunctionHandleParam.SystemFunctionType)
end

function SystemFunctionHandleProxy_SubSys:OnSystemFunctionEnable(Params)
  self.TargetSubSystem:OnSystemFunctionEnable(Params, self.FunctionHandleParam.SystemFunctionType)
end

function SystemFunctionHandleProxy_SubSys:OnSystemFunctionDisable(Params)
  self.TargetSubSystem:OnSystemFunctionDisable(Params, self.FunctionHandleParam.SystemFunctionType)
end

function SystemFunctionHandleProxy_SubSys:OnSystemFunctionLoad(Params, WaitingList)
  self.SwitchHandle = Params.SwitcherHandle
  self.TargetSubSystem:OnSystemFunctionLoad(Params, WaitingList, self.FunctionHandleParam.SystemFunctionType)
end

function SystemFunctionHandleProxy_SubSys:OnSystemFunctionActive(Params)
  self.TargetSubSystem:OnSystemFunctionActive(Params, self.FunctionHandleParam.SystemFunctionType)
end

function SystemFunctionHandleProxy_SubSys:OnSystemFunctionUpdate(Params, Reason)
  self.TargetSubSystem:OnSystemFunctionUpdate(Params, Reason, self.FunctionHandleParam.SystemFunctionType)
end

function SystemFunctionHandleProxy_SubSys:OnSystemFunctionDeActive(Params)
  self.TargetSubSystem:OnSystemFunctionDeActive(Params, self.FunctionHandleParam.SystemFunctionType)
end

function SystemFunctionHandleProxy_SubSys:OnSystemFunctionUnLoad(Params)
  self.TargetSubSystem:OnSystemFunctionUnLoad(Params, self.FunctionHandleParam.SystemFunctionType)
end

function SystemFunctionHandleProxy_SubSys:OnSystemFunctionSwitchStart(SwitcherHandle, SystemFunctionGroup_From, SystemFunctionGroup_To, SystemFunctionGroup_Belong)
  self.TargetSubSystem:OnSystemFunctionSwitchStart(SwitcherHandle, SystemFunctionGroup_From, SystemFunctionGroup_To, SystemFunctionGroup_Belong, self.FunctionHandleParam.SystemFunctionType)
end

function SystemFunctionHandleProxy_SubSys:OnSystemFunctionSwitchBeforeStep(SwitcherHandle, SystemFunctionGroup_From, SystemFunctionGroup_To, SystemFunctionGroup_Belong, StepName)
  self.TargetSubSystem:OnSystemFunctionSwitchBeforeStep(SwitcherHandle, SystemFunctionGroup_From, SystemFunctionGroup_To, SystemFunctionGroup_Belong, StepName, self.FunctionHandleParam.SystemFunctionType)
end

function SystemFunctionHandleProxy_SubSys:OnSystemFunctionSwitchAfterStep(SwitcherHandle, SystemFunctionGroup_From, SystemFunctionGroup_To, SystemFunctionGroup_Belong, StepName)
  self.TargetSubSystem:OnSystemFunctionSwitchAfterStep(SwitcherHandle, SystemFunctionGroup_From, SystemFunctionGroup_To, SystemFunctionGroup_Belong, StepName, self.FunctionHandleParam.SystemFunctionType)
end

function SystemFunctionHandleProxy_SubSys:OnSystemFunctionSwitchFinish(SwitcherHandle, SystemFunctionGroup_From, SystemFunctionGroup_To, SystemFunctionGroup_Belong, Result)
  self.TargetSubSystem:OnSystemFunctionSwitchFinish(SwitcherHandle, SystemFunctionGroup_From, SystemFunctionGroup_To, SystemFunctionGroup_Belong, Result, self.FunctionHandleParam.SystemFunctionType)
end

return SystemFunctionHandleProxy_SubSys
