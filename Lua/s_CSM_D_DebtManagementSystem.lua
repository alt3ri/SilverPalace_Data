local s_CSM_D_DebtManagementSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_D_DebtManagementSystem:OnConstruct(waitingList)
  self.DebtData = {}
  self.DebtData.DebtMoney = 0
  self.DebtData.RemainingTime = 0
  self.DebtData.State = _SP.MsgEnum.EnmChargeDebtState.ENM_CHARGE_DEBT_STATE_NORMAL
  self.bDebt = false
  self.InPopupQueue = false
  self.DebtStateChangeDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate() or {}
  self.Handle_ChargeDebtStateNtf = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_CHARGE_DEBT_STATE_NTF.cmd, self, self.OnRecv_ChargeDebtStateNtf)
  self.Handle_ChargeDebtStateRsp = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_CHARGE_DEBT_STATE_RSP.cmd, self, self.OnRecv_ChargeDebtStateRsp)
end

function s_CSM_D_DebtManagementSystem:RegisterDebtStateChangeDelegate(LuaObject, Callback, ...)
  return self.DebtStateChangeDelegate:Register(LuaObject, Callback, ...)
end

function s_CSM_D_DebtManagementSystem:UnRegisterDebtStateChangeDelegate(BindId)
  self.DebtStateChangeDelegate:UnRegister(BindId)
end

function s_CSM_D_DebtManagementSystem:OnInitialize(waitingList)
end

function s_CSM_D_DebtManagementSystem:OnInitializeNetworkData(waitingList)
  self:Req_ChargeDebtState()
end

function s_CSM_D_DebtManagementSystem:OnActive()
end

function s_CSM_D_DebtManagementSystem:OnClear(waitingList)
end

function s_CSM_D_DebtManagementSystem:OnUnInitialize()
  if self.Handle_ChargeDebtStateNtf ~= nil then
    _SP.NetWork:UnRegisterNetHandler(self.Handle_ChargeDebtStateNtf)
    self.Handle_ChargeDebtStateNtf = nil
  end
  if nil ~= self.Handle_ChargeDebtStateRsp then
    _SP.NetWork:UnRegisterNetHandler(self.Handle_ChargeDebtStateRsp)
    self.Handle_ChargeDebtStateRsp = nil
  end
  self.DebtData = {}
  self.DebtData.DebtMoney = 0
  self.DebtData.RemainingTime = 0
  self.DebtData.State = _SP.MsgEnum.EnmChargeDebtState.ENM_CHARGE_DEBT_STATE_NORMAL
  self.bDebt = false
end

function s_CSM_D_DebtManagementSystem:GetDebtData()
  return self.DebtData
end

function s_CSM_D_DebtManagementSystem:IsDebt()
  return self.bDebt
end

function s_CSM_D_DebtManagementSystem:SetDebtState(bDebt, DebtData)
  self.bDebt = bDebt and true or false
  if DebtData then
    self.DebtData.DebtMoney = DebtData.DebtMoney or self.DebtData.DebtMoney
    self.DebtData.RemainingTime = DebtData.RemainingTime or self.DebtData.RemainingTime
  end
  if self.DebtStateChangeDelegate and self.DebtStateChangeDelegate.Broadcast then
    self.DebtStateChangeDelegate:Broadcast(self.bDebt)
  end
end

function s_CSM_D_DebtManagementSystem:ShowDebtUI()
  if not self.bDebt then
    return
  end
  local PopupQueue = self:GetOtherSubModule("PopupQueue")
  if not PopupQueue then
    _SP.Logger.LogError("s_CSM_D_DebtManagementSystem:ShowDebtUI PopupQueue is nil")
    return
  end
  PopupQueue:EnqueueFullScreen("PaymentDue", {
    Amount = self.DebtData.DebtMoney,
    EndTime = self.DebtData.RemainingTime,
    State = self.DebtData.State
  }, self, "PaymentDue")
end

function s_CSM_D_DebtManagementSystem:OnPopupConsume(Request)
  self.InPopupQueue = true
  local PopupModule = self:GetOtherSubModule("Popup")
  if nil == PopupModule then
    _SP.Logger.LogError("s_CSM_D_DebtManagementSystem:OnPopupConsume Popup is nil")
    self:_NotifyDebtPopupFinished()
    return
  end
  if not self:ShowDebtPopUpUI(Request and Request.ShowData) then
    self:_NotifyDebtPopupFinished()
  end
end

function s_CSM_D_DebtManagementSystem:OnDebtPopupConfirm()
  _SP.SystemFunctionController:SwitchMutexGroup("StoreUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "active_reason", {
    _SP.DataManager.DataEnumTypeConfig.ChargeType.ChargeMoney,
    nil
  }, false)
  self:_NotifyDebtPopupFinished()
end

function s_CSM_D_DebtManagementSystem:OnDebtPopupCancel()
  self:_NotifyDebtPopupFinished()
end

function s_CSM_D_DebtManagementSystem:_NotifyDebtPopupFinished()
  if not self.InPopupQueue then
    return
  end
  local PopupQueue = self:GetOtherSubModule("PopupQueue")
  if not PopupQueue or PopupQueue:GetActiveFullScreenPopupType() ~= "PaymentDue" then
    return
  end
  self.InPopupQueue = false
  PopupQueue:NotifyFullScreenFinished(self)
end

function s_CSM_D_DebtManagementSystem:ShowDebtPopUpUI(showData)
  if not self.bDebt then
    return false
  end
  local PopupModule = self:GetOtherSubModule("Popup")
  if nil == PopupModule then
    _SP.Logger.LogError("s_CSM_D_DebtManagementSystem:ShowDebtPopUpUI Popup is nil")
    return false
  end
  showData = showData or {}
  PopupModule:ShowPaymentDueReminderPopup({
    Amount = showData.Amount or self.DebtData.DebtMoney,
    EndTime = showData.EndTime or self.DebtData.RemainingTime,
    State = showData.State or self.DebtData.State,
    confirmCallback = self.OnDebtPopupConfirm,
    cancelCallback = self.OnDebtPopupCancel,
    luaObject = self
  })
  return true
end

function s_CSM_D_DebtManagementSystem:CheckDebt()
  if not self.bDebt then
    return false
  end
  local PopupModule = self:GetOtherSubModule("Popup")
  if nil ~= PopupModule then
    local args = {}
    args.subPopupType = PopupModule.SubPopupType.DescriptionDownload
    args.title = _SP.MultiLanguageManager:GetLanguageTransData(1000100014)
    args.content = _SP.MultiLanguageManager:GetLanguageTransData(1010700252)
    args.ConfirmDescId = 1010700253
    
    function args.confirmCallBack()
      _SP.SystemFunctionController:SwitchMutexGroup("StoreUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "active_reason", {
        _SP.DataManager.DataEnumTypeConfig.ChargeType.ChargeMoney,
        nil
      }, false)
    end
    
    function args.cancelCallBack()
    end
    
    args.luaObject = self
    PopupModule:OnOpenDialog(args)
  end
  return true
end

function s_CSM_D_DebtManagementSystem:Req_ChargeDebtState()
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_CHARGE_DEBT_STATE_REQ, {}, false)
  _SP.Logger.Log("s_CSM_D_DebtManagementSystem:Req_ChargeDebtState to server.")
end

function s_CSM_D_DebtManagementSystem:OnRecv_ChargeDebtStateNtf(MsgInfo)
  if nil == MsgInfo then
    return
  end
  _SP.Logger.LogFormat("[Debt] OnRecv_ChargeDebtStateNtf state=%s debt_vc=%s restricted_until=%s", tostring(MsgInfo.state), tostring(MsgInfo.debt_vc_amount), tostring(MsgInfo.restricted_until))
  self:_ApplyServerDebtState(MsgInfo.state, MsgInfo.debt_vc_amount, MsgInfo.restricted_until)
  if MsgInfo.is_login then
    self:ShowDebtUI()
  end
end

function s_CSM_D_DebtManagementSystem:OnRecv_ChargeDebtStateRsp(MsgInfo)
  if nil == MsgInfo then
    return
  end
  if 0 ~= MsgInfo.result then
    _SP.Logger.LogError("[Debt] OnRecv_ChargeDebtStateRsp failed, result=" .. tostring(MsgInfo.result))
    return
  end
  _SP.Logger.LogFormat("[Debt] OnRecv_ChargeDebtStateRsp state=%s debt_vc=%s restricted_until=%s", tostring(MsgInfo.state), tostring(MsgInfo.debt_vc_amount), tostring(MsgInfo.restricted_until))
  self:_ApplyServerDebtState(MsgInfo.state, MsgInfo.debt_vc_amount, MsgInfo.restricted_until)
end

function s_CSM_D_DebtManagementSystem:_ApplyServerDebtState(State, DebtVcAmount, RestrictedUntil)
  State = State or _SP.MsgEnum.EnmChargeDebtState.ENM_CHARGE_DEBT_STATE_NORMAL
  self.DebtData.State = State
  self.DebtData.DebtMoney = DebtVcAmount or 0
  self.DebtData.RemainingTime = RestrictedUntil or 0
  self.bDebt = State ~= _SP.MsgEnum.EnmChargeDebtState.ENM_CHARGE_DEBT_STATE_NORMAL
  if self.DebtStateChangeDelegate and self.DebtStateChangeDelegate.Broadcast then
    self.DebtStateChangeDelegate:Broadcast(self.bDebt)
  end
end

function s_CSM_D_DebtManagementSystem:GetDebtState()
  return self.DebtData.State or _SP.MsgEnum.EnmChargeDebtState.ENM_CHARGE_DEBT_STATE_NORMAL
end

return s_CSM_D_DebtManagementSystem
