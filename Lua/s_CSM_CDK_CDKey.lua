local s_CSM_CDK_CDKey = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local Client_ResultCode = {
  EmptyCode = 1010000150,
  SuccessCode = 1010300382,
  TitleCode = 1000100014
}

function s_CSM_CDK_CDKey:OnConstruct()
  self.OnCDKeyExchangeResultDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self:Init()
end

function s_CSM_CDK_CDKey:Init()
  local RedeemRspType = _SP.MsgInfo.MsgType.SC_REDEEM_RSP
  if RedeemRspType then
    self.CDKeyExchangeRspHandle = _SP.NetWork:RegisterNetHandler(RedeemRspType.cmd, self, self.OnCDKeyExchangeRsp)
  else
    _SP.Logger.LogError("[CDKey]s_CSM_CDK_CDKey:Init SC_REDEEM_RSP not found, \229\141\143\232\174\174\230\156\170\230\173\163\231\161\174\229\138\160\232\189\189")
  end
end

function s_CSM_CDK_CDKey:OnUnInitialize()
  if self.CDKeyExchangeRspHandle then
    _SP.NetWork:UnRegisterNetHandler(self.CDKeyExchangeRspHandle)
    self.CDKeyExchangeRspHandle = nil
  end
  self._PendingCode = nil
  if self.OnCDKeyExchangeResultDelegate then
    self.OnCDKeyExchangeResultDelegate:RemoveAll()
    self.OnCDKeyExchangeResultDelegate = nil
  end
end

function s_CSM_CDK_CDKey:ReqCDKeyExchange(code)
  local RawCode = tostring(code or "")
  if nil ~= code then
    code = string.gsub(code, "%s", "")
  end
  if nil == code or "" == code then
    _SP.Logger.LogWarn("[CDKey]s_CSM_CDK_CDKey:ReqCDKeyExchange empty code")
    if self.OnCDKeyExchangeResultDelegate then
      self.OnCDKeyExchangeResultDelegate:Broadcast(Client_ResultCode.EmptyCode)
    end
    self:ShowToast(Client_ResultCode.EmptyCode)
    self:TrackDataReport_CDKey_RedeemCodeSubmit({code_hash = RawCode, status = 0})
    return false
  end
  code = string.upper(code)
  local ReqType = _SP.MsgInfo.MsgType.CS_REDEEM_REQ
  if not ReqType then
    _SP.Logger.LogError("[CDKey]s_CSM_CDK_CDKey:ReqCDKeyExchange CS_REDEEM_REQ not found, \229\141\143\232\174\174\230\156\170\230\173\163\231\161\174\229\138\160\232\189\189")
    return false
  end
  _SP.Logger.LogFormat("[CDKey]s_CSM_CDK_CDKey:ReqCDKeyExchange code=%s", tostring(code))
  self._PendingCode = RawCode
  _SP.NetWork:SendPak(ReqType, {code = code}, true)
  return true
end

function s_CSM_CDK_CDKey:ShowToast(ErrorCode)
  local PopupModule = self:GetOtherSubModule("Popup")
  if not PopupModule then
    return
  end
  local PopupSystem = PopupModule:GetSubModuleSystem("PopupSystem")
  if not PopupSystem then
    return
  end
  PopupSystem:ShowToastWidgetByID(ErrorCode)
end

function s_CSM_CDK_CDKey:ShowSuccessToast()
  local PopupModule = self:GetOtherSubModule("Popup")
  if not PopupModule then
    return
  end
  local content = _SP.MultiLanguageManager:GetLanguageTransData(Client_ResultCode.SuccessCode)
  PopupModule:OnOpenDialog({
    title = _SP.MultiLanguageManager:GetLanguageTransData(Client_ResultCode.TitleCode),
    content = content,
    isNotShowClose = true
  })
end

function s_CSM_CDK_CDKey:RegisterCDKeyExchangeResult(LuaObject, Callback)
  if not self.OnCDKeyExchangeResultDelegate then
    return nil
  end
  return self.OnCDKeyExchangeResultDelegate:Register(LuaObject, Callback)
end

function s_CSM_CDK_CDKey:UnRegisterCDKeyExchangeResult(BindID)
  if not self.OnCDKeyExchangeResultDelegate or not BindID then
    return
  end
  self.OnCDKeyExchangeResultDelegate:UnRegister(BindID)
end

function s_CSM_CDK_CDKey:OnCDKeyExchangeRsp(MsgInfo)
  _SP.Logger.LogFormat("[CDKey]s_CSM_CDK_CDKey:OnCDKeyExchangeRsp result=%s", tostring(MsgInfo.result))
  if 0 ~= MsgInfo.result then
    _SP.Logger.LogFormat("[CDKey]s_CSM_CDK_CDKey:OnCDKeyExchangeRsp fail, result = %q", _SP.NetWork:GetErrorMessage(MsgInfo.result))
    local PopupModule = self:GetOtherSubModule("Popup")
    if nil ~= PopupModule then
      PopupModule:ShowErrorCodeToast(MsgInfo.result)
    end
  else
    self:ShowSuccessToast()
  end
  self:TrackDataReport_CDKey_RedeemCodeSubmit({
    code_hash = self._PendingCode,
    status = 0 == MsgInfo.result and 1 or 0
  })
  self._PendingCode = nil
  if self.OnCDKeyExchangeResultDelegate then
    self.OnCDKeyExchangeResultDelegate:Broadcast(MsgInfo.result)
  end
end

function s_CSM_CDK_CDKey:TrackDataReport_CDKey_RedeemCodeSubmit(Params)
  Params = Params or {}
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = _SP.TrackSystem:UpdateActionID("CDKey")
  event_data.code_hash = tostring(Params.code_hash or "")
  event_data.status = tonumber(Params.status) or 0
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Redeem_Code, config.SubCategoryType.Redeem_Code_Submit, event_data)
end

return s_CSM_CDK_CDKey
