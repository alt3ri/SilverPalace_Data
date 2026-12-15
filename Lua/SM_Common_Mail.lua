local SM_Common_Mail = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_Mail.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_Mail/SMC_Common_Mail"):New()
SM_Common_Mail.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_Mail/SL_Common_Mail"):New()

function SM_Common_Mail:OnConstruct(MainModuleConfig)
end

function SM_Common_Mail:OnInitialize(MainModuleConfig)
end

function SM_Common_Mail:OnUnInitialize()
end

function SM_Common_Mail:RegisterOnReqMailDataDelegate(luaobject, callback, ...)
  return self:GetSubModuleSystem("Mail"):RegisterOnReqMailDataDelegate(luaobject, callback, ...)
end

function SM_Common_Mail:RegisterOnMailDataReadedDelegate(luaobject, callback, ...)
  return self:GetSubModuleSystem("Mail"):RegisterOnMailDataReadedDelegate(luaobject, callback, ...)
end

function SM_Common_Mail:RegisterOnRecvMailAttachmentsDelegate(luaobject, callback, ...)
  return self:GetSubModuleSystem("Mail"):RegisterOnRecvMailAttachmentsDelegate(luaobject, callback, ...)
end

function SM_Common_Mail:RegisterOnReqDeleteMailDelegate(luaobject, callback, ...)
  return self:GetSubModuleSystem("Mail"):RegisterOnReqDeleteMailDelegate(luaobject, callback, ...)
end

function SM_Common_Mail:RegisterOnReqDeleteAllReadedMailDelegate(luaobject, callback, ...)
  return self:GetSubModuleSystem("Mail"):RegisterOnReqDeleteAllReadedMailDelegate(luaobject, callback, ...)
end

function SM_Common_Mail:RegisterOnRecvAllMailAttachmentsDelegate(luaobject, callback, ...)
  return self:GetSubModuleSystem("Mail"):RegisterOnRecvAllMailAttachmentsDelegate(luaobject, callback, ...)
end

function SM_Common_Mail:RegisterOnRealTimeUpdateDelegate(luaobject, callback, ...)
  return self:GetSubModuleSystem("Mail"):RegisterOnRealTimeUpdateDelegate(luaobject, callback, ...)
end

function SM_Common_Mail:UnRegisterOnReqMailDataDelegate(bindId)
  return self:GetSubModuleSystem("Mail"):UnRegisterOnReqMailDataDelegate(bindId)
end

function SM_Common_Mail:UnRegisterOnMailDataReadedDelegate(bindId)
  return self:GetSubModuleSystem("Mail"):UnRegisterOnMailDataReadedDelegate(bindId)
end

function SM_Common_Mail:UnRegisterOnRecvMailAttachmentsDelegate(bindId)
  return self:GetSubModuleSystem("Mail"):UnRegisterOnRecvMailAttachmentsDelegate(bindId)
end

function SM_Common_Mail:UnRegisterOnReqDeleteMailDelegate(bindId)
  return self:GetSubModuleSystem("Mail"):UnRegisterOnReqDeleteMailDelegate(bindId)
end

function SM_Common_Mail:UnRegisterOnReqDeleteAllReadedMailDelegate(bindId)
  return self:GetSubModuleSystem("Mail"):UnRegisterOnReqDeleteAllReadedMailDelegate(bindId)
end

function SM_Common_Mail:UnRegisterOnRecvAllMailAttachmentsDelegate(bindId)
  return self:GetSubModuleSystem("Mail"):UnRegisterOnRecvAllMailAttachmentsDelegate(bindId)
end

function SM_Common_Mail:UnRegisterOnRealTimeUpdateDelegate(bindId)
  return self:GetSubModuleSystem("Mail"):UnRegisterOnRealTimeUpdateDelegate(bindId)
end

function SM_Common_Mail:ReqDeleteAllReadedMail(MailID)
  return self:GetSubModuleSystem("Mail"):ReqDeleteAllReadedMail(MailID)
end

function SM_Common_Mail:ReqGetAllMailAttachments(MailID)
  return self:GetSubModuleSystem("Mail"):ReqGetAllMailAttachments(MailID)
end

function SM_Common_Mail:ReqDeleteMail(MailID)
  return self:GetSubModuleSystem("Mail"):ReqDeleteMail(MailID)
end

function SM_Common_Mail:ReqGetMailAttachments(MailID)
  return self:GetSubModuleSystem("Mail"):ReqGetMailAttachments(MailID)
end

function SM_Common_Mail:ReqReadMail(MailID)
  return self:GetSubModuleSystem("Mail"):ReqReadMail(MailID)
end

function SM_Common_Mail:ReqMailData(Count)
  return self:GetSubModuleSystem("Mail"):ReqMailData(Count)
end

function SM_Common_Mail:GetMailRules()
  return self:GetSubModuleSystem("Mail"):GetRules()
end

function SM_Common_Mail:NeedAutoTickSystem()
  return true
end

return SM_Common_Mail
