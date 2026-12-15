local SystemFunctionControllerHandle = {}

function SystemFunctionControllerHandle:OnConstruct(SystemFunctionType, ParentSystem)
  self.SystemSubFunctionType = SystemFunctionType
  self.ParentSystem = ParentSystem
  self.Delegate_OnFunctionLock = _SP.DeclarationUtil.LuaDelegate()
  self.Delegate_OnFunctionUnLock = _SP.DeclarationUtil.LuaDelegate()
  self.Delegate_OnFunctionLoad = _SP.DeclarationUtil.LuaDelegate()
  self.Delegate_OnFunctionUnLoad = _SP.DeclarationUtil.LuaDelegate()
  self.Delegate_OnFunctionActive = _SP.DeclarationUtil.LuaDelegate()
  self.Delegate_OnFunctionUpdate = _SP.DeclarationUtil.LuaDelegate()
  self.Delegate_OnFunctionDeActive = _SP.DeclarationUtil.LuaDelegate()
  self.Delegate_OnFunctionEnable = _SP.DeclarationUtil.LuaDelegate()
  self.Delegate_OnFunctionDisable = _SP.DeclarationUtil.LuaDelegate()
  self.Delegate_OnFunctionSwitchStart = _SP.DeclarationUtil.LuaDelegate()
  self.Delegate_OnFunctionSwitchBeforeStep = _SP.DeclarationUtil.LuaDelegate()
  self.Delegate_OnFunctionSwitchAfterStep = _SP.DeclarationUtil.LuaDelegate()
  self.Delegate_OnFunctionSwitchFinish = _SP.DeclarationUtil.LuaDelegate()
end

function SystemFunctionControllerHandle:OnDestroyHandle()
  self:UnRegisterAll()
  self.ParentSystem = nil
end

function SystemFunctionControllerHandle:IsValid()
  return self.ParentSystem ~= nil
end

function SystemFunctionControllerHandle:OnLock(Params)
  if not self:IsValid() then
    return
  end
  if not self.Delegate_OnFunctionLock:IsBinded() then
    if self.ParentSystem.ParentSubModule:IsVerboseLog() then
      _SP.Logger.LogWithGFrameNumber("[SystemFunctionController] SystemFunctionControllerHandle:OnLock Not supported: %s", tostring(self.SystemSubFunctionType))
    end
    return
  end
  self.Delegate_OnFunctionLock:ExecuteIfBind(Params)
end

function SystemFunctionControllerHandle:OnUnLock(Params)
  if not self:IsValid() then
    return
  end
  if not self.Delegate_OnFunctionUnLock:IsBinded() then
    if self.ParentSystem.ParentSubModule:IsVerboseLog() then
      _SP.Logger.LogWithGFrameNumber("[SystemFunctionController] SystemFunctionControllerHandle:OnUnLock Not supported: %s", tostring(self.SystemSubFunctionType))
    end
    return
  end
  self.Delegate_OnFunctionUnLock:ExecuteIfBind(Params)
end

function SystemFunctionControllerHandle:OnLoad(WaitingList, Params)
  if not self:IsValid() then
    return
  end
  if not self.Delegate_OnFunctionLoad:IsBinded() then
    if self.ParentSystem.ParentSubModule:IsVerboseLog() then
      _SP.Logger.LogWithGFrameNumber("[SystemFunctionController] SystemFunctionControllerHandle:OnLoad Not supported: %s", tostring(self.SystemSubFunctionType))
    end
    return
  end
  self.Delegate_OnFunctionLoad:ExecuteIfBind(Params, WaitingList)
end

function SystemFunctionControllerHandle:OnUnLoad(Params)
  if not self:IsValid() then
    return
  end
  if not self.Delegate_OnFunctionUnLoad:IsBinded() then
    if self.ParentSystem.ParentSubModule:IsVerboseLog() then
      _SP.Logger.LogWithGFrameNumber("[SystemFunctionController] SystemFunctionControllerHandle:OnUnLoad Not supported: %s", tostring(self.SystemSubFunctionType))
    end
    return
  end
  self.Delegate_OnFunctionUnLoad:ExecuteIfBind(Params)
end

function SystemFunctionControllerHandle:OnEnable(Params)
  if not self:IsValid() then
    return
  end
  if not self.Delegate_OnFunctionEnable:IsBinded() then
    if self.ParentSystem.ParentSubModule:IsVerboseLog() then
      _SP.Logger.LogWithGFrameNumber("[SystemFunctionController] SystemFunctionControllerHandle:OnEnable Not supported: %s", tostring(self.SystemSubFunctionType))
    end
    return
  end
  self.Delegate_OnFunctionEnable:ExecuteIfBind(Params)
end

function SystemFunctionControllerHandle:OnDisable(Params)
  if not self:IsValid() then
    return
  end
  if not self.Delegate_OnFunctionDisable:IsBinded() then
    if self.ParentSystem.ParentSubModule:IsVerboseLog() then
      _SP.Logger.LogWithGFrameNumber("[SystemFunctionController] SystemFunctionControllerHandle:OnDisable Not supported: %s", tostring(self.SystemSubFunctionType))
    end
    return
  end
  self.Delegate_OnFunctionDisable:ExecuteIfBind(Params)
end

function SystemFunctionControllerHandle:OnActive(Params)
  if not self:IsValid() then
    return
  end
  if not self.Delegate_OnFunctionActive:IsBinded() then
    if self.ParentSystem.ParentSubModule:IsVerboseLog() then
      _SP.Logger.LogWarn("[SystemFunctionController] SystemFunctionControllerHandle:OnActive is not binded SystemSubFunctionType : %s", tostring(self.SystemSubFunctionType))
    end
    return
  end
  self.Delegate_OnFunctionActive:ExecuteIfBind(Params)
end

function SystemFunctionControllerHandle:OnUpdate(Params, Reason)
  if not self:IsValid() then
    return
  end
  if not self.Delegate_OnFunctionUpdate:IsBinded() then
    if self.ParentSystem.ParentSubModule:IsVerboseLog() then
      _SP.Logger.LogWarn("[SystemFunctionController] SystemFunctionControllerHandle:OnUpdate is not binded SystemSubFunctionType : %s", tostring(self.SystemSubFunctionType))
    end
    return
  end
  self.Delegate_OnFunctionUpdate:ExecuteIfBind(Params, Reason)
end

function SystemFunctionControllerHandle:OnDeActive(Params)
  if not self:IsValid() then
    return
  end
  if not self.Delegate_OnFunctionDeActive:IsBinded() then
    if self.ParentSystem.ParentSubModule:IsVerboseLog() then
      _SP.Logger.LogWarn("[SystemFunctionController] SystemFunctionControllerHandle:OnDeActive is not binded SystemSubFunctionType : %s", tostring(self.SystemSubFunctionType))
    end
    return
  end
  self.Delegate_OnFunctionDeActive:ExecuteIfBind(Params)
end

function SystemFunctionControllerHandle:OnSwitchStart(SwitcherHandle, SystemFunctionGroup_From, SystemFunctionGroup_To, SystemFunctionGroup_Belong)
  if not self:IsValid() then
    return
  end
  if not self.Delegate_OnFunctionSwitchStart:IsBinded() then
    if self.ParentSystem.ParentSubModule:IsVerboseLog() then
      _SP.Logger.LogWithGFrameNumber("[SystemFunctionController] SystemFunctionControllerHandle:OnSwitchStart Not supported: %s", tostring(self.SystemSubFunctionType))
    end
    return
  end
  self.Delegate_OnFunctionSwitchStart:ExecuteIfBind(SwitcherHandle, SystemFunctionGroup_From, SystemFunctionGroup_To, SystemFunctionGroup_Belong)
end

function SystemFunctionControllerHandle:OnSwitchBeforeStep(SwitcherHandle, SystemFunctionGroup_From, SystemFunctionGroup_To, SystemFunctionGroup_Belong, StepName)
  if not self:IsValid() then
    return
  end
  if not self.Delegate_OnFunctionSwitchBeforeStep:IsBinded() then
    if self.ParentSystem.ParentSubModule:IsVerboseLog() then
      _SP.Logger.LogWithGFrameNumber("[SystemFunctionController] SystemFunctionControllerHandle:OnSwitchBeforeStep %s Not supported: %s", StepName, tostring(self.SystemSubFunctionType))
    end
    return
  end
  self.Delegate_OnFunctionSwitchBeforeStep:ExecuteIfBind(SwitcherHandle, SystemFunctionGroup_From, SystemFunctionGroup_To, SystemFunctionGroup_Belong, StepName)
end

function SystemFunctionControllerHandle:OnSwitchAfterStep(SwitcherHandle, SystemFunctionGroup_From, SystemFunctionGroup_To, SystemFunctionGroup_Belong, StepName)
  if not self:IsValid() then
    return
  end
  if not self.Delegate_OnFunctionSwitchAfterStep:IsBinded() then
    if self.ParentSystem.ParentSubModule:IsVerboseLog() then
      _SP.Logger.LogWithGFrameNumber("[SystemFunctionController] SystemFunctionControllerHandle:OnSwitchAfterStep %s Not supported: %s", StepName, tostring(self.SystemSubFunctionType))
    end
    return
  end
  self.Delegate_OnFunctionSwitchAfterStep:ExecuteIfBind(SwitcherHandle, SystemFunctionGroup_From, SystemFunctionGroup_To, SystemFunctionGroup_Belong, StepName)
end

function SystemFunctionControllerHandle:OnSwitchFinish(SwitcherHandle, SystemFunctionGroup_From, SystemFunctionGroup_To, SystemFunctionGroup_Belong, Result)
  if not self:IsValid() then
    return
  end
  if not self.Delegate_OnFunctionSwitchFinish:IsBinded() then
    if self.ParentSystem.ParentSubModule:IsVerboseLog() then
      _SP.Logger.LogWithGFrameNumber("[SystemFunctionController] SystemFunctionControllerHandle:OnSwitchFinish Not supported: %s", tostring(self.SystemSubFunctionType))
    end
    return
  end
  self.Delegate_OnFunctionSwitchFinish:ExecuteIfBind(SwitcherHandle, SystemFunctionGroup_From, SystemFunctionGroup_To, SystemFunctionGroup_Belong, Result)
end

function SystemFunctionControllerHandle:RegisterOnSystemFunctionLock(LuaObject, CallBack)
  if not self:IsValid() then
    return
  end
  if self.Delegate_OnFunctionLock:IsBinded() then
    _SP.Logger.LogWarn("[SystemFunctionController] SystemFunctionControllerHandle:RegisterOnSystemFunctionLock is already binded SystemSubFunctionType : %s", tostring(self.SystemSubFunctionType))
    return
  end
  self.Delegate_OnFunctionLock:Bind(LuaObject, CallBack)
end

function SystemFunctionControllerHandle:RegisterOnSystemFunctionUnlock(LuaObject, CallBack)
  if not self:IsValid() then
    return
  end
  if self.Delegate_OnFunctionUnLock:IsBinded() then
    _SP.Logger.LogWarn("[SystemFunctionController] SystemFunctionControllerHandle:RegisterOnSystemFunctionUnlock is already binded SystemSubFunctionType : %s", tostring(self.SystemSubFunctionType))
    return
  end
  self.Delegate_OnFunctionUnLock:Bind(LuaObject, CallBack)
end

function SystemFunctionControllerHandle:RegisterOnSystemFunctionEnable(LuaObject, CallBack)
  if not self:IsValid() then
    return
  end
  if self.Delegate_OnFunctionEnable:IsBinded() then
    _SP.Logger.LogWarn("[SystemFunctionController] SystemFunctionControllerHandle:RegisterOnSystemFunctionEnable is already binded SystemSubFunctionType : %s", tostring(self.SystemSubFunctionType))
    return
  end
  self.Delegate_OnFunctionEnable:Bind(LuaObject, CallBack)
end

function SystemFunctionControllerHandle:RegisterOnSystemFunctionDisable(LuaObject, CallBack)
  if not self:IsValid() then
    return
  end
  if self.Delegate_OnFunctionDisable:IsBinded() then
    _SP.Logger.LogWarn("[SystemFunctionController] SystemFunctionControllerHandle:RegisterOnSystemFunctionDisable is already binded SystemSubFunctionType : %s", tostring(self.SystemSubFunctionType))
    return
  end
  self.Delegate_OnFunctionDisable:Bind(LuaObject, CallBack)
end

function SystemFunctionControllerHandle:RegisterOnSystemFunctionActive(LuaObject, CallBack)
  if not self:IsValid() then
    return
  end
  if self.Delegate_OnFunctionActive:IsBinded() then
    _SP.Logger.LogWarn("[SystemFunctionController] SystemFunctionControllerHandle:RegisterOnSystemFunctionActive is already binded SystemSubFunctionType : %s", tostring(self.SystemSubFunctionType))
    return
  end
  self.Delegate_OnFunctionActive:Bind(LuaObject, CallBack)
end

function SystemFunctionControllerHandle:OnSystemFunctionActiveFinish()
  if not self:IsValid() then
    _SP.Logger.LogWarn("[SystemFunctionController] SystemFunctionControllerHandle:OnSystemFunctionActiveFinish handle is destroyed, SystemSubFunctionType : %s", tostring(self.SystemSubFunctionType))
    return
  end
  local SystemFunctionSwitchController = self.ParentSystem:GetSubModuleOtherSystem("SystemFunctionSwitchController")
  if nil == SystemFunctionSwitchController then
    _SP.Logger.LogError("[SystemFunctionController] SystemFunctionSwitchController not found !")
    return
  end
  SystemFunctionSwitchController:OnSystemFunctionActiveFinish(self.SystemSubFunctionType)
end

function SystemFunctionControllerHandle:RegisterOnSystemFunctionUpdate(LuaObject, CallBack)
  if not self:IsValid() then
    return
  end
  if self.Delegate_OnFunctionUpdate:IsBinded() then
    _SP.Logger.LogWarn("[SystemFunctionController] SystemFunctionControllerHandle:RegisterOnSystemFunctionUpdate is already binded SystemSubFunctionType : %s", tostring(self.SystemSubFunctionType))
    return
  end
  self.Delegate_OnFunctionUpdate:Bind(LuaObject, CallBack)
end

function SystemFunctionControllerHandle:RegisterOnSystemFunctionDeActive(LuaObject, CallBack)
  if not self:IsValid() then
    return
  end
  if self.Delegate_OnFunctionDeActive:IsBinded() then
    _SP.Logger.LogWarn("[SystemFunctionController] SystemFunctionControllerHandle:RegisterOnSystemFunctionDeActive is already binded SystemSubFunctionType : %s", tostring(self.SystemSubFunctionType))
    return
  end
  self.Delegate_OnFunctionDeActive:Bind(LuaObject, CallBack)
end

function SystemFunctionControllerHandle:OnSystemFunctionDeActiveFinish()
  if not self:IsValid() then
    _SP.Logger.LogWarn("[SystemFunctionController] SystemFunctionControllerHandle:OnSystemFunctionDeActiveFinish handle is destroyed, SystemSubFunctionType : %s", tostring(self.SystemSubFunctionType))
    return
  end
  local SystemFunctionSwitchController = self.ParentSystem:GetSubModuleOtherSystem("SystemFunctionSwitchController")
  if nil == SystemFunctionSwitchController then
    _SP.Logger.LogError("[SystemFunctionController] SystemFunctionSwitchController not found !")
    return
  end
  SystemFunctionSwitchController:OnSystemFunctionDeActiveFinish(self.SystemSubFunctionType)
end

function SystemFunctionControllerHandle:RegisterOnSystemFunctionLoad(LuaObject, CallBack)
  if not self:IsValid() then
    return
  end
  if self.Delegate_OnFunctionLoad:IsBinded() then
    _SP.Logger.LogWarn("[SystemFunctionController] SystemFunctionControllerHandle:RegisterOnSystemFunctionLoad is already binded SystemSubFunctionType : %s", tostring(self.SystemSubFunctionType))
    return
  end
  self.Delegate_OnFunctionLoad:Bind(LuaObject, CallBack)
end

function SystemFunctionControllerHandle:RegisterOnSystemFunctionUnLoad(LuaObject, CallBack)
  if not self:IsValid() then
    return
  end
  if self.Delegate_OnFunctionUnLoad:IsBinded() then
    _SP.Logger.LogWarn("[SystemFunctionController] SystemFunctionControllerHandle:RegisterOnSystemFunctionUnLoad is already binded SystemSubFunctionType : %s", tostring(self.SystemSubFunctionType))
    return
  end
  self.Delegate_OnFunctionUnLoad:Bind(LuaObject, CallBack)
end

function SystemFunctionControllerHandle:RegisterOnSystemFunctionSwitchStart(LuaObject, CallBack)
  if not self:IsValid() then
    return
  end
  if self.Delegate_OnFunctionSwitchStart:IsBinded() then
    _SP.Logger.LogWarn("[SystemFunctionController] SystemFunctionControllerHandle:RegisterOnSystemFunctionSwitchStart is already binded SystemSubFunctionType : %s", tostring(self.SystemSubFunctionType))
    return
  end
  self.Delegate_OnFunctionSwitchStart:Bind(LuaObject, CallBack)
end

function SystemFunctionControllerHandle:RegisterOnSystemFunctionSwitchBeforeStep(LuaObject, CallBack)
  if not self:IsValid() then
    return
  end
  if self.Delegate_OnFunctionSwitchBeforeStep:IsBinded() then
    _SP.Logger.LogWarn("[SystemFunctionController] SystemFunctionControllerHandle:RegisterOnSystemFunctionSwitchBeforeStep is already binded SystemSubFunctionType : %s", tostring(self.SystemSubFunctionType))
    return
  end
  self.Delegate_OnFunctionSwitchBeforeStep:Bind(LuaObject, CallBack)
end

function SystemFunctionControllerHandle:RegisterOnSystemFunctionSwitchAfterStep(LuaObject, CallBack)
  if not self:IsValid() then
    return
  end
  if self.Delegate_OnFunctionSwitchAfterStep:IsBinded() then
    _SP.Logger.LogWarn("[SystemFunctionController] SystemFunctionControllerHandle:RegisterOnSystemFunctionSwitchAfterStep is already binded SystemSubFunctionType : %s", tostring(self.SystemSubFunctionType))
    return
  end
  self.Delegate_OnFunctionSwitchAfterStep:Bind(LuaObject, CallBack)
end

function SystemFunctionControllerHandle:RegisterOnSystemFunctionSwitchFinish(LuaObject, CallBack, ...)
  if not self:IsValid() then
    return
  end
  if self.Delegate_OnFunctionSwitchFinish:IsBinded() then
    _SP.Logger.LogWarn("[SystemFunctionController] SystemFunctionControllerHandle:RegisterOnSystemFunctionSwitchFinish is already binded SystemSubFunctionType : %s", tostring(self.SystemSubFunctionType))
    return
  end
  self.Delegate_OnFunctionSwitchFinish:Bind(LuaObject, CallBack, ...)
end

function SystemFunctionControllerHandle:UnRegisterOnSystemFunctionLock()
  if not self:IsValid() then
    return
  end
  self.Delegate_OnFunctionLock:UnBind()
end

function SystemFunctionControllerHandle:UnRegisterOnSystemFunctionUnLock()
  if not self:IsValid() then
    return
  end
  self.Delegate_OnFunctionUnLock:UnBind()
end

function SystemFunctionControllerHandle:UnRegisterOnSystemFunctionEnable()
  if not self:IsValid() then
    return
  end
  self.Delegate_OnFunctionEnable:UnBind()
end

function SystemFunctionControllerHandle:UnRegisterOnSystemFunctionDisable()
  if not self:IsValid() then
    return
  end
  self.Delegate_OnFunctionDisable:UnBind()
end

function SystemFunctionControllerHandle:UnRegisterOnSystemFunctionActive()
  if not self:IsValid() then
    return
  end
  self.Delegate_OnFunctionActive:UnBind()
end

function SystemFunctionControllerHandle:UnRegisterOnSystemFunctionUpdate()
  if not self:IsValid() then
    return
  end
  self.Delegate_OnFunctionUpdate:UnBind()
end

function SystemFunctionControllerHandle:UnRegisterOnSystemFunctionDeActive()
  if not self:IsValid() then
    return
  end
  self.Delegate_OnFunctionDeActive:UnBind()
end

function SystemFunctionControllerHandle:UnRegisterOnSystemFunctionLoad()
  if not self:IsValid() then
    return
  end
  self.Delegate_OnFunctionLoad:UnBind()
end

function SystemFunctionControllerHandle:UnRegisterOnSystemFunctionUnLoad()
  if not self:IsValid() then
    return
  end
  self.Delegate_OnFunctionUnLoad:UnBind()
end

function SystemFunctionControllerHandle:UnRegisterOnSystemFunctionSwitchStart()
  if not self:IsValid() then
    return
  end
  self.Delegate_OnFunctionSwitchStart:UnBind()
end

function SystemFunctionControllerHandle:UnRegisterOnSystemFunctionSwitchBeforeStep()
  if not self:IsValid() then
    return
  end
  self.Delegate_OnFunctionSwitchBeforeStep:UnBind()
end

function SystemFunctionControllerHandle:UnRegisterOnSystemFunctionSwitchAfterStep()
  if not self:IsValid() then
    return
  end
  self.Delegate_OnFunctionSwitchAfterStep:UnBind()
end

function SystemFunctionControllerHandle:UnRegisterOnSystemFunctionSwitchFinish()
  if not self:IsValid() then
    return
  end
  self.Delegate_OnFunctionSwitchFinish:UnBind()
end

function SystemFunctionControllerHandle:UnRegisterAll()
  if not self:IsValid() then
    return
  end
  self:UnRegisterOnSystemFunctionLock()
  self:UnRegisterOnSystemFunctionUnLock()
  self:UnRegisterOnSystemFunctionEnable()
  self:UnRegisterOnSystemFunctionDisable()
  self:UnRegisterOnSystemFunctionActive()
  self:UnRegisterOnSystemFunctionUpdate()
  self:UnRegisterOnSystemFunctionDeActive()
  self:UnRegisterOnSystemFunctionLoad()
  self:UnRegisterOnSystemFunctionUnLoad()
  self:UnRegisterOnSystemFunctionSwitchStart()
  self:UnRegisterOnSystemFunctionSwitchBeforeStep()
  self:UnRegisterOnSystemFunctionSwitchAfterStep()
  self:UnRegisterOnSystemFunctionSwitchFinish()
end

return SystemFunctionControllerHandle
