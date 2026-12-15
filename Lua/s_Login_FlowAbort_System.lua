local s_Login_FlowAbort_System = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
s_Login_FlowAbort_System.ResetReason = {Abort = "abort", Quit = "quit"}

function s_Login_FlowAbort_System:OnConstruct(WaitingList)
  self.DelResetParticipants = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.bTerminating = false
end

function s_Login_FlowAbort_System:Terminate(textId, netErrInfo, errorCode)
  if self.bTerminating then
    _SP.Logger.Log("[LoginProcedure] s_Login_FlowAbort_System:Terminate reentered, ignored textId=" .. tostring(textId))
    return
  end
  self.bTerminating = true
  _SP.Logger.LogError("[LoginProcedure] s_Login_FlowAbort_System:Terminate textId=" .. tostring(textId))
  if nil ~= textId then
    local rawErrorCode = errorCode
    if nil == rawErrorCode and nil ~= netErrInfo then
      rawErrorCode = netErrInfo.Reason
    end
    local args = {
      title = _SP.MultiLanguageManager:GetLanguageTransData(1040),
      content = _SP.UIUtil.AppendErrorCode(_SP.MultiLanguageManager:GetLanguageTransData(textId), rawErrorCode),
      isNotShowClose = true
    }
    if textId == _SP.VersionUpdateManager.VersionQuery.TextId.OutOfDate then
      args.ConfirmDescId = 1010000048
      args.luaObject = _SP.VersionUpdateManager
      args.confirmCallBack = _SP.VersionUpdateManager.JumpToVersionUpdate
    end
    _SP.UIManager:ShowCommonDialogWidget_Hover(args)
  end
  local SystemV1 = self:GetSubModuleOtherSystem("SystemV1")
  if SystemV1 then
    SystemV1:ResetConnectionForRelogin()
  end
  _SP.NetWork:DisConnect()
  self:ResetParticipants(s_Login_FlowAbort_System.ResetReason.Abort)
  self.bTerminating = false
end

function s_Login_FlowAbort_System:ResetParticipants(reason)
  _SP.Logger.Log("[LoginProcedure] s_Login_FlowAbort_System:ResetParticipants reason=" .. tostring(reason))
  _SP.VersionUpdateManager.VersionQuery:Reset()
  self.DelResetParticipants:Broadcast(reason)
end

function s_Login_FlowAbort_System:RegisterResetHandler(luaObj, callback, ...)
  return self.DelResetParticipants:Register(luaObj, callback, ...)
end

function s_Login_FlowAbort_System:UnregisterResetHandler(bindId)
  self.DelResetParticipants:UnRegister(bindId)
end

return s_Login_FlowAbort_System
