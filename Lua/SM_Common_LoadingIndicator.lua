local SM_Common_LoadingIndicator = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_Common_LoadingIndicator.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_LoadingIndicator/SMC_Common_LoadingIndicator"):New()
SM_Common_LoadingIndicator.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_LoadingIndicator/SL_Common_LoadingIndicator"):New()

function SM_Common_LoadingIndicator:OnConstruct(MainModuleConfig)
end

function SM_Common_LoadingIndicator:OnInitialize(MainModuleConfig)
  _SP.Logger.Log("SM_Common_LoadingIndicator:OnInitialize")
  _SP.UIManager:UnbindNetworkStateChange()
  self._netLockTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self._netLockTimer:Bind(self, self.OnNetLockTimeOut)
  _SP.NetWork.LockStateCallBack:Bind(self, self.OnNetworkLockStateChange)
end

function SM_Common_LoadingIndicator:OnUnInitialize()
  _SP.Logger.Log("SM_Common_LoadingIndicator:OnUnInitialize")
  _SP.NetWork.LockStateCallBack:UnBind()
  _SP.UIManager:BindNetworkStateChange()
end

function SM_Common_LoadingIndicator:NeedAutoTickSystem()
  return true
end

function SM_Common_LoadingIndicator:NeedAutoTickSubModule()
  return true
end

function SM_Common_LoadingIndicator:OnCoreTick(deltaTime)
  if self._netLockTimer:IsStart() then
    self._netLockTimer:TickEvent(deltaTime)
  end
end

function SM_Common_LoadingIndicator:ShowLoading(bIsStartUp)
  _SP.Logger.Log("SM_Common_LoadingIndicator:ShowLoading")
  self:OpenWidget("StartUp_LoadingIndicator")
end

function SM_Common_LoadingIndicator:HideLoading(bIsStartUp)
  _SP.Logger.Log("SM_Common_LoadingIndicator:HideLoading")
  self:CloseWidget("StartUp_LoadingIndicator")
end

function SM_Common_LoadingIndicator:OnNetworkLockStateChange(bIsLock)
  _SP.Logger.Log("SM_Common_LoadingIndicator:OnNetworkLockStateChange " .. tostring(bIsLock))
  if _SP.VersionUpdateManager:IsInLoginProcedure() then
    return
  end
  self.bNetLocked = bIsLock
  if bIsLock then
    self._netLockTimer:Start(false, 0.5)
  elseif self._netLockTimer:IsStart() then
    self._netLockTimer:Reset()
  end
end

function SM_Common_LoadingIndicator:OnNetLockTimeOut()
  if self.bNetLocked and not _SP.VersionUpdateManager:IsInLoginProcedure() then
    self:ShowLoading()
  end
  self._netLockTimer:Reset()
end

return SM_Common_LoadingIndicator
