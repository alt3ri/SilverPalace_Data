local SystemFunctionControllerObserverHandle = {}

function SystemFunctionControllerObserverHandle:OnConstruct(SystemFunctionType, ParentSystem)
  self.SystemFunctionType = SystemFunctionType
  self.ParentSystem = ParentSystem
  self.Delegate_OnFunctionLock = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_OnFunctionUnLock = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_OnFunctionEnable = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_OnFunctionDisable = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_OnFunctionLoad = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_OnFunctionUnLoad = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_OnFunctionActive = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_OnFunctionUpdate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_OnFunctionDeActive = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_OnFunctionSwitchStart = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_OnFunctionSwitchBeforeStep = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_OnFunctionSwitchAfterStep = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_OnFunctionSwitchFinish = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.ObserverParams = {}
end

function SystemFunctionControllerObserverHandle:OnDestroyHandle()
  self:UnRegisterAll()
  self.ParentSystem = nil
end

function SystemFunctionControllerObserverHandle:IsValid()
  return self.ParentSystem ~= nil
end

function SystemFunctionControllerObserverHandle:OnLock(Params)
  if not self:IsValid() then
    return
  end
  self.Delegate_OnFunctionLock:Broadcast(self.SystemFunctionType, Params)
end

function SystemFunctionControllerObserverHandle:OnUnLock(Params)
  if not self:IsValid() then
    return
  end
  self.Delegate_OnFunctionUnLock:Broadcast(self.SystemFunctionType, Params)
end

function SystemFunctionControllerObserverHandle:OnEnable(Params)
  if not self:IsValid() then
    return
  end
  self.Delegate_OnFunctionEnable:Broadcast(self.SystemFunctionType, Params)
end

function SystemFunctionControllerObserverHandle:OnDisable(Params)
  if not self:IsValid() then
    return
  end
  self.Delegate_OnFunctionDisable:Broadcast(self.SystemFunctionType, Params)
end

function SystemFunctionControllerObserverHandle:OnLoad(WaitingList, Params)
  if not self:IsValid() then
    return
  end
  self.Delegate_OnFunctionLoad:Broadcast(self.SystemFunctionType, WaitingList, Params)
end

function SystemFunctionControllerObserverHandle:OnUnLoad(Params)
  if not self:IsValid() then
    return
  end
  self.Delegate_OnFunctionUnLoad:Broadcast(self.SystemFunctionType, Params)
end

function SystemFunctionControllerObserverHandle:OnActive(Params)
  if not self:IsValid() then
    return
  end
  self.Delegate_OnFunctionActive:Broadcast(self.SystemFunctionType, Params)
end

function SystemFunctionControllerObserverHandle:OnUpdate(Params, Reason)
  if not self:IsValid() then
    return
  end
  self.Delegate_OnFunctionUpdate:Broadcast(self.SystemFunctionType, Params, Reason)
end

function SystemFunctionControllerObserverHandle:OnDeActive(Params)
  if not self:IsValid() then
    return
  end
  self.Delegate_OnFunctionDeActive:Broadcast(self.SystemFunctionType, Params)
end

function SystemFunctionControllerObserverHandle:OnSwitchStart(SystemFunctionGroup_From, SystemFunctionGroup_To, SystemFunctionGroup_Belong)
  if not self:IsValid() then
    return
  end
  self.Delegate_OnFunctionSwitchStart:Broadcast(self.SystemFunctionType, SystemFunctionGroup_From, SystemFunctionGroup_To, SystemFunctionGroup_Belong)
end

function SystemFunctionControllerObserverHandle:OnSwitchBeforeStep(SystemFunctionGroup_From, SystemFunctionGroup_To, SystemFunctionGroup_Belong, StepName)
  if not self:IsValid() then
    return
  end
  self.Delegate_OnFunctionSwitchBeforeStep:Broadcast(self.SystemFunctionType, SystemFunctionGroup_From, SystemFunctionGroup_To, SystemFunctionGroup_Belong, StepName)
end

function SystemFunctionControllerObserverHandle:OnSwitchAfterStep(SystemFunctionGroup_From, SystemFunctionGroup_To, SystemFunctionGroup_Belong, StepName)
  if not self:IsValid() then
    return
  end
  self.Delegate_OnFunctionSwitchAfterStep:Broadcast(self.SystemFunctionType, SystemFunctionGroup_From, SystemFunctionGroup_To, SystemFunctionGroup_Belong, StepName)
end

function SystemFunctionControllerObserverHandle:OnSwitchFinish(SystemFunctionGroup_From, SystemFunctionGroup_To, SystemFunctionGroup_Belong, Result)
  if not self:IsValid() then
    return
  end
  self.Delegate_OnFunctionSwitchFinish:Broadcast(self.SystemFunctionType, SystemFunctionGroup_From, SystemFunctionGroup_To, SystemFunctionGroup_Belong, Result)
end

function SystemFunctionControllerObserverHandle:RegisterOnSystemFunctionLock(LuaObject, CallBack, ...)
  if not self:IsValid() then
    return -1
  end
  return self.Delegate_OnFunctionLock:Register(LuaObject, CallBack, ...)
end

function SystemFunctionControllerObserverHandle:UnRegisterOnSystemFunctionLock(BindID)
  if not self:IsValid() then
    return
  end
  self.Delegate_OnFunctionLock:UnRegister(BindID)
end

function SystemFunctionControllerObserverHandle:RegisterOnSystemFunctionUnLock(LuaObject, CallBack, ...)
  if not self:IsValid() then
    return -1
  end
  return self.Delegate_OnFunctionUnLock:Register(LuaObject, CallBack, ...)
end

function SystemFunctionControllerObserverHandle:UnRegisterOnSystemFunctionUnLock(BindID)
  if not self:IsValid() then
    return
  end
  self.Delegate_OnFunctionUnLock:UnRegister(BindID)
end

function SystemFunctionControllerObserverHandle:RegisterOnSystemFunctionEnable(LuaObject, CallBack, ...)
  if not self:IsValid() then
    return -1
  end
  return self.Delegate_OnFunctionEnable:Register(LuaObject, CallBack, ...)
end

function SystemFunctionControllerObserverHandle:UnRegisterOnSystemFunctionEnable(BindID)
  if not self:IsValid() then
    return
  end
  self.Delegate_OnFunctionEnable:UnRegister(BindID)
end

function SystemFunctionControllerObserverHandle:RegisterOnSystemFunctionDisable(LuaObject, CallBack, ...)
  if not self:IsValid() then
    return -1
  end
  return self.Delegate_OnFunctionDisable:Register(LuaObject, CallBack, ...)
end

function SystemFunctionControllerObserverHandle:UnRegisterOnSystemFunctionDisable(BindID)
  if not self:IsValid() then
    return
  end
  self.Delegate_OnFunctionDisable:UnRegister(BindID)
end

function SystemFunctionControllerObserverHandle:RegisterOnSystemFunctionLoad(LuaObject, CallBack, ...)
  if not self:IsValid() then
    return -1
  end
  return self.Delegate_OnFunctionLoad:Register(LuaObject, CallBack, ...)
end

function SystemFunctionControllerObserverHandle:UnRegisterOnSystemFunctionLoad(BindID)
  if not self:IsValid() then
    return
  end
  self.Delegate_OnFunctionLoad:UnRegister(BindID)
end

function SystemFunctionControllerObserverHandle:RegisterOnSystemFunctionUnLoad(LuaObject, CallBack, ...)
  if not self:IsValid() then
    return -1
  end
  return self.Delegate_OnFunctionUnLoad:Register(LuaObject, CallBack, ...)
end

function SystemFunctionControllerObserverHandle:UnRegisterOnSystemFunctionUnLoad(BindID)
  if not self:IsValid() then
    return
  end
  self.Delegate_OnFunctionUnLoad:UnRegister(BindID)
end

function SystemFunctionControllerObserverHandle:RegisterOnSystemFunctionActive(LuaObject, CallBack, ...)
  if not self:IsValid() then
    return -1
  end
  return self.Delegate_OnFunctionActive:Register(LuaObject, CallBack, ...)
end

function SystemFunctionControllerObserverHandle:UnRegisterOnSystemFunctionActive(BindID)
  if not self:IsValid() then
    return
  end
  self.Delegate_OnFunctionActive:UnRegister(BindID)
end

function SystemFunctionControllerObserverHandle:RegisterOnSystemFunctionUpdate(LuaObject, CallBack, ...)
  if not self:IsValid() then
    return -1
  end
  return self.Delegate_OnFunctionUpdate:Register(LuaObject, CallBack, ...)
end

function SystemFunctionControllerObserverHandle:UnRegisterOnSystemFunctionUpdate(BindID)
  if not self:IsValid() then
    return
  end
  self.Delegate_OnFunctionUpdate:UnRegister(BindID)
end

function SystemFunctionControllerObserverHandle:RegisterOnSystemFunctionDeActive(LuaObject, CallBack, ...)
  if not self:IsValid() then
    return -1
  end
  return self.Delegate_OnFunctionDeActive:Register(LuaObject, CallBack, ...)
end

function SystemFunctionControllerObserverHandle:UnRegisterOnSystemFunctionDeActive(BindID)
  if not self:IsValid() then
    return
  end
  self.Delegate_OnFunctionDeActive:UnRegister(BindID)
end

function SystemFunctionControllerObserverHandle:RegisterOnSystemFunctionSwitchStart(LuaObject, CallBack)
  if not self:IsValid() then
    return -1
  end
  return self.Delegate_OnFunctionSwitchStart:Register(LuaObject, CallBack)
end

function SystemFunctionControllerObserverHandle:UnRegisterOnSystemFunctionSwitchStart(BindID)
  if not self:IsValid() then
    return
  end
  self.Delegate_OnFunctionSwitchStart:UnRegister(BindID)
end

function SystemFunctionControllerObserverHandle:RegisterOnSystemFunctionSwitchBeforeStep(LuaObject, CallBack)
  if not self:IsValid() then
    return -1
  end
  return self.Delegate_OnFunctionSwitchBeforeStep:Register(LuaObject, CallBack)
end

function SystemFunctionControllerObserverHandle:UnRegisterOnSystemFunctionSwitchBeforeStep(BindID)
  if not self:IsValid() then
    return
  end
  self.Delegate_OnFunctionSwitchBeforeStep:UnRegister(BindID)
end

function SystemFunctionControllerObserverHandle:RegisterOnSystemFunctionSwitchAfterStep(LuaObject, CallBack)
  if not self:IsValid() then
    return -1
  end
  return self.Delegate_OnFunctionSwitchAfterStep:Register(LuaObject, CallBack)
end

function SystemFunctionControllerObserverHandle:UnRegisterOnSystemFunctionSwitchAfterStep(BindID)
  if not self:IsValid() then
    return
  end
  self.Delegate_OnFunctionSwitchAfterStep:UnRegister(BindID)
end

function SystemFunctionControllerObserverHandle:RegisterOnSystemFunctionSwitchFinish(LuaObject, CallBack)
  if not self:IsValid() then
    return -1
  end
  return self.Delegate_OnFunctionSwitchFinish:Register(LuaObject, CallBack)
end

function SystemFunctionControllerObserverHandle:UnRegisterOnSystemFunctionSwitchFinish(BindID)
  if not self:IsValid() then
    return
  end
  self.Delegate_OnFunctionSwitchFinish:UnRegister(BindID)
end

function SystemFunctionControllerObserverHandle:UnRegisterAll()
  if not self:IsValid() then
    return
  end
  self.Delegate_OnFunctionLock:RemoveAll()
  self.Delegate_OnFunctionUnLock:RemoveAll()
  self.Delegate_OnFunctionEnable:RemoveAll()
  self.Delegate_OnFunctionDisable:RemoveAll()
  self.Delegate_OnFunctionLoad:RemoveAll()
  self.Delegate_OnFunctionUnLoad:RemoveAll()
  self.Delegate_OnFunctionActive:RemoveAll()
  self.Delegate_OnFunctionUpdate:RemoveAll()
  self.Delegate_OnFunctionDeActive:RemoveAll()
  self.Delegate_OnFunctionSwitchStart:RemoveAll()
  self.Delegate_OnFunctionSwitchBeforeStep:RemoveAll()
  self.Delegate_OnFunctionSwitchAfterStep:RemoveAll()
  self.Delegate_OnFunctionSwitchFinish:RemoveAll()
end

function SystemFunctionControllerObserverHandle:GetAllObserverParams()
  return _SP.SPUtil.MakeDeepConst(self.ObserverParams)
end

function SystemFunctionControllerObserverHandle:HasObserverParams(Observer)
  if nil ~= Observer then
    return nil ~= self.ObserverParams[Observer]
  else
    return nil ~= next(self.ObserverParams)
  end
end

function SystemFunctionControllerObserverHandle:GetObserverParams(Observer)
  return self.ObserverParams[Observer]
end

function SystemFunctionControllerObserverHandle:SetObserverParams(Observer, Params)
  if self.ObserverParams[Observer] == Params then
    return
  end
  self.ObserverParams[Observer] = Params
  self:_OnObserverParamsChanged()
end

function SystemFunctionControllerObserverHandle:ClearObserverParams(Observer)
  if self.ObserverParams[Observer] == nil then
    return
  end
  self.ObserverParams[Observer] = nil
  self:_OnObserverParamsChanged()
end

function SystemFunctionControllerObserverHandle:_OnObserverParamsChanged()
  if not self:IsValid() then
    return
  end
  local FunctionInfo = self.ParentSystem:FindFunctionInfo(self.SystemFunctionType)
  if nil ~= FunctionInfo and FunctionInfo:IsCurrentActive() then
    local ActiveParams = self.ParentSystem:BorrowTempTable()
    FunctionInfo.FunctionActiveData:BuildActiveParams(ActiveParams)
    self.ParentSystem:OnSystemFunctionActiveStateChange(self.SystemFunctionType, true, ActiveParams)
    self.ParentSystem:ReturnTempTable(ActiveParams)
  end
end

return SystemFunctionControllerObserverHandle
