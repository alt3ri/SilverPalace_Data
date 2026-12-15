local s_WP_WPR_Recover = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_WP_WPR_Recover:OnConstruct()
  self.OnRecoverResultCallback = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function s_WP_WPR_Recover:OnInitialize()
end

function s_WP_WPR_Recover:OnUnInitialize()
  if self.RecoverHandle then
    _SP.NetWork:UnRegisterNetHandler(self.RecoverHandle)
    self.RecoverHandle = nil
  end
end

function s_WP_WPR_Recover:RequestRecover()
  if self.RecoverHandle ~= nil then
    _SP.Logger.LogWarn("s_WP_WPR_Recover:RequestRecover -- Previous recover request still pending, ignoring new request")
    return
  end
  self.RecoverHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_WANTED_RECOVER_RES.cmd, self, self.OnRecoverRsp)
  _SP.Logger.Log("s_WP_WPR_Recover:RequestRecover -- Sending recover request")
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_WANTED_RECOVER_REQ, {}, true)
end

function s_WP_WPR_Recover:OnRecoverRsp(MsgInfo)
  if self.RecoverHandle then
    _SP.NetWork:UnRegisterNetHandler(self.RecoverHandle)
    self.RecoverHandle = nil
  end
  if nil == MsgInfo then
    _SP.Logger.LogError("s_WP_WPR_Recover:OnRecoverRsp -- MsgInfo is nil")
    self.OnRecoverResultCallback:Broadcast(1)
    return
  end
  if 0 == MsgInfo.result then
    _SP.Logger.Log("s_WP_WPR_Recover:OnRecoverRsp -- recover success")
    local PopupModule = self:GetOtherSubModule("Popup")
    if PopupModule then
      local PopupSystem = PopupModule:GetSubModuleSystem("PopupSystem")
      if PopupSystem then
        PopupSystem:ShowToastWidgetByID(1910000111)
      end
    end
    self.OnRecoverResultCallback:Broadcast(0)
  else
    _SP.Logger.LogWarn("s_WP_WPR_Recover:OnRecoverRsp -- failed with error code:%q", MsgInfo.result)
    self.OnRecoverResultCallback:Broadcast(1)
  end
end

return s_WP_WPR_Recover
