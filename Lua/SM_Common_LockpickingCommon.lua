local SM_Common_LockpickingCommon = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_LockpickingCommon.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_LockpickingCommon/SMC_Common_LockpickingCommon"):New()
SM_Common_LockpickingCommon.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_LockpickingCommon/SL_Common_LockpickingCommon"):New()

function SM_Common_LockpickingCommon:OnConstruct(MainModuleConfig)
  self.CommonDataSystem = self:GetCommonDataSystem()
end

function SM_Common_LockpickingCommon:OnInitialize(MainModuleConfig)
end

function SM_Common_LockpickingCommon:OnUnInitialize()
  self.CommonDataSystem = nil
end

function SM_Common_LockpickingCommon:GetCommonDataSystem()
  return self:GetSubModuleSystem("CommonData")
end

function SM_Common_LockpickingCommon:OpenLockpicking(Params)
  if _SP.NetWork:IsNetMode() and _SP.NetWork:GetConnectionState() ~= _SP.NetWork.ConnectionState.Established then
    local PopupModule = self:GetOtherSubModule("Popup")
    if nil ~= PopupModule then
      PopupModule:ShowToastWidgetByID(1010700112)
    end
    _SP.Logger.LogWarn("SM_Common_LockpickingCommon:OpenLockpicking network is not established")
    return nil
  end
  if nil == self.CommonDataSystem then
    _SP.Logger.LogWarn("SM_Common_LockpickingCommon:OpenLockpicking CommonDataSystem is unavailable")
    return nil
  end
  return _SP.SystemFunctionController:SwitchMutexGroup("LockpickingUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "LockpickingUI", Params or {}, false)
end

function SM_Common_LockpickingCommon:RequestPinData(WaitingList)
  if self.CommonDataSystem == nil then
    return false
  end
  return self.CommonDataSystem:RequestPinData(WaitingList)
end

function SM_Common_LockpickingCommon:RequestPinAction(LockInstanceID, DurabilityConsume, IsSuccess)
  if self.CommonDataSystem == nil then
    return false
  end
  return self.CommonDataSystem:RequestPinAction(LockInstanceID, DurabilityConsume, IsSuccess)
end

function SM_Common_LockpickingCommon:IsDataReady()
  return self.CommonDataSystem ~= nil and self.CommonDataSystem:IsDataReady()
end

function SM_Common_LockpickingCommon:GetLockPickingInfo()
  if self.CommonDataSystem == nil then
    return nil
  end
  return self.CommonDataSystem:GetLockPickingInfo()
end

function SM_Common_LockpickingCommon:RegisterPinActionResponse(LuaObject, Callback)
  if self.CommonDataSystem == nil then
    return nil
  end
  return self.CommonDataSystem:RegisterPinActionResponse(LuaObject, Callback)
end

function SM_Common_LockpickingCommon:UnRegisterPinActionResponse(BindID)
  if self.CommonDataSystem ~= nil then
    self.CommonDataSystem:UnRegisterPinActionResponse(BindID)
  end
end

function SM_Common_LockpickingCommon:RegisterLockPickingInfoUpdated(LuaObject, Callback)
  if self.CommonDataSystem == nil then
    return nil
  end
  return self.CommonDataSystem:RegisterLockPickingInfoUpdated(LuaObject, Callback)
end

function SM_Common_LockpickingCommon:UnRegisterLockPickingInfoUpdated(BindID)
  if self.CommonDataSystem ~= nil then
    self.CommonDataSystem:UnRegisterLockPickingInfoUpdated(BindID)
  end
end

function SM_Common_LockpickingCommon:OnProtocolErrorCode(ErrorCode)
  local EnmTextCode = _SP.MsgEnum and _SP.MsgEnum.EnmTextCode
  local code = tonumber(ErrorCode)
  local GAME_FAILED = EnmTextCode and EnmTextCode.ENM_TEXT_LOCK_PICKING_GAME_FAILED
  if code == GAME_FAILED then
    _SP.Logger.Log("Lockpicking game failed (normal gameplay result): %s", _SP.NetWork:GetErrorMessage(ErrorCode))
    return
  end
  _SP.Logger.LogError("Lockpicking protocol error code: %s, message: %s", tostring(ErrorCode), _SP.NetWork:GetErrorMessage(ErrorCode))
  self:_ShowErrorToast(code)
end

function SM_Common_LockpickingCommon:_ShowErrorToast(ErrorCode)
  if nil == ErrorCode then
    return
  end
  local PopupModule = self:GetOtherSubModule("Popup")
  if nil == PopupModule then
    return
  end
  local ToastID = self.SubModuleConfig.ServerErrorTextTable and self.SubModuleConfig.ServerErrorTextTable[ErrorCode]
  if nil ~= ToastID then
    PopupModule:ShowToastWidgetByID(ToastID)
  else
    PopupModule:ShowErrorCodeToast(ErrorCode)
  end
end

return SM_Common_LockpickingCommon
