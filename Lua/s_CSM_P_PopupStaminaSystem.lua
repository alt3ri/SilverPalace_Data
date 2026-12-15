local s_CSM_P_PopupStaminaSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_P_PopupStaminaSystem:OnConstruct(waitingList)
  self.curStamina = -1
  self.curStaminaFullTime = -1
  self.curStaminaRecoverTime = -1
  self.staminaFullTime = 0
  self.isTickTime = false
  self.isTickShowTime = false
  self.isShowItemWidget = false
  self.returnStaminaRecovereTimer = _SP.DeclarationUtil:LuaTimerEvent()
  self.returnStaminaRecovereTimer:Bind(self, self.OnReturnCurStaminaTimeChange)
  self.staminaRecovereTimeEvent = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.currencyCreateFinishEvent = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnStaminaFullTimeChangeBindID = _SP.NetWork:RegisterStaminaFullTimeChangeDelegate(self, self.OnGetNetCurStaminaFullTime)
  self.OnStaminaCurChangeBindID = _SP.NetWork:RegisterStaminaCurChangeDelegate(self, self.OnGetNetCurStamina)
end

function s_CSM_P_PopupStaminaSystem:OnInitialize(waitingList)
end

function s_CSM_P_PopupStaminaSystem:TryExitSystem()
  if self.SwitcherHandle then
    self.SwitcherHandle:OnSystemExit()
    self.SwitcherHandle = nil
  end
end

function s_CSM_P_PopupStaminaSystem:RegisterOnCurrencyCreateFinished(luaobject, callback, ...)
  return self.currencyCreateFinishEvent:Register(luaobject, callback, ...)
end

function s_CSM_P_PopupStaminaSystem:UnRegisterOnCurrencyCreateFinished(bindId)
  self.currencyCreateFinishEvent:UnRegister(bindId)
end

function s_CSM_P_PopupStaminaSystem:OnInitializeNetworkData(waitingList)
end

function s_CSM_P_PopupStaminaSystem:OnSetIsTickShowTime(isTickTime)
  self.isTickShowTime = isTickTime
  if not self.isTickShowTime and self.returnStaminaRecovereTimer and self.returnStaminaRecovereTimer:IsStart() then
    self.returnStaminaRecovereTimer:Reset()
  end
end

function s_CSM_P_PopupStaminaSystem:OnSetIsTickTime(isTickTime)
  self.isTickTime = isTickTime
end

function s_CSM_P_PopupStaminaSystem:OnSetIsShowItemWidget(isShowItemWidget)
  self.isShowItemWidget = isShowItemWidget
end

function s_CSM_P_PopupStaminaSystem:OnGetNetCurStamina(Value)
  if -1 == self.curStamina then
    self.curStamina = Value
    return
  end
  local addStamina = Value - self.curStamina
  self.curStamina = Value
end

function s_CSM_P_PopupStaminaSystem:OnGetNetCurStaminaFullTime(Time)
  self.staminaFullTime = Time
end

function s_CSM_P_PopupStaminaSystem:OnGetCurStamina()
  return self.curStamina
end

function s_CSM_P_PopupStaminaSystem:OnGetCurStaminaFullTime()
  return self.curStaminaFullTime
end

function s_CSM_P_PopupStaminaSystem:OnGetCurStaminaRecoverTime()
  return self.curStaminaRecoverTime
end

function s_CSM_P_PopupStaminaSystem:OnReturnCurStaminaTimeChange()
  if self.curStaminaRecoverTime < 0 then
    self.curStaminaRecoverTime = self.curStaminaFullTime % _SP.NetWork.ServerGlobalConfig.stamina_regen_interval
  end
  self.staminaRecovereTimeEvent:Broadcast(self.curStaminaRecoverTime, self.curStaminaFullTime)
end

function s_CSM_P_PopupStaminaSystem:UpdateStaminaTime()
  if not _SP.GameTimeClockSystem:IsServerTimeValid() then
    _SP.Logger.LogError("c_UMG_StaminaCurrency_Mobile : OnShowCurStaminaTime : IsServerTimeValid is nil")
    return
  end
  local nowTime = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
  self.curStaminaFullTime = math.floor(self.staminaFullTime / 1000) - nowTime
  self.curStaminaRecoverTime = self.curStaminaFullTime % _SP.NetWork.ServerGlobalConfig.stamina_regen_interval
end

function s_CSM_P_PopupStaminaSystem:OnActive()
end

function s_CSM_P_PopupStaminaSystem:OnClear(waitingList)
end

function s_CSM_P_PopupStaminaSystem:OnCoreTick(DeltaTime)
  if self.isTickTime and self.staminaFullTime > 0 then
    if not _SP.GameTimeClockSystem:IsServerTimeValid() then
      _SP.Logger.LogError("c_UMG_StaminaCurrency_Mobile : OnShowCurStaminaTime : IsServerTimeValid is nil")
      return
    end
    local nowTime = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
    self.curStaminaFullTime = math.floor(self.staminaFullTime / 1000) - nowTime
    self.curStaminaRecoverTime = self.curStaminaFullTime % _SP.NetWork.ServerGlobalConfig.stamina_regen_interval
  end
  if self.isTickShowTime and self.returnStaminaRecovereTimer then
    self.returnStaminaRecovereTimer:TickEvent(DeltaTime)
    self.returnStaminaRecovereTimer:Start(false, 1)
  end
end

function s_CSM_P_PopupStaminaSystem:OnUnInitialize()
  _SP.NetWork:UnRegisterStaminaCurChangeDelegate(self.OnStaminaCurChangeBindID)
  _SP.NetWork:UnRegisterStaminaFullTimeChangeDelegate(self.OnStaminaFullTimeChangeBindID)
  if self.returnStaminaRecovereTimer ~= nil then
    self.returnStaminaRecovereTimer:UnBind()
    self.returnStaminaRecovereTimer:Reset()
    self.returnStaminaRecovereTimer = nil
  end
end

function s_CSM_P_PopupStaminaSystem:GetCanAddStamina()
  local fullStamina = _SP.NetWork.ServerGlobalConfig.stamina_regen_max
  return fullStamina > self.curStamina
end

return s_CSM_P_PopupStaminaSystem
