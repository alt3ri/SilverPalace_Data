local s_CSM_M_Mail = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_M_Mail:OnInitialize()
  self.MailList = {}
  self.MailData = {}
  self.OriginMailList = {}
  self.RegisterNetHandlersID = {}
  self.ReceivedMaxMailID = 0
  self.IsGetAllOldMails = false
  self.UpdateTime = 1
  self.AccTime = 0
  self.LanguageType = _SP.MultiLanguageManager.LanguageType
  self.CurLanguageType = _SP.MultiLanguageManager.LanguageTable
  self.MultiLanguateHandler = _SP.MultiLanguageManager:RegisterLanguageChangedDelegate(self, self.OnLanguageChanged)
  self.OnReqMailDataDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnMailDataReadedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnRecvMailAttachmentsDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnReqDeleteMailDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnReqDeleteAllReadedMailDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnRecvAllMailAttachmentsDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnRealTimeUpdateDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnRecvQueryDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.RegisterNetHandlersID[#self.RegisterNetHandlersID + 1] = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_MAIL_GET_LIST.cmd, self, self.OnSCReceiveMailDataList)
  self.RegisterNetHandlersID[#self.RegisterNetHandlersID + 1] = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_MAIL_RECV_ATTACHMENTS.cmd, self, self.OnSCRecvMailAttachments)
  self.RegisterNetHandlersID[#self.RegisterNetHandlersID + 1] = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_MAIL_DEL.cmd, self, self.OnSCDeleteMail)
  self.RegisterNetHandlersID[#self.RegisterNetHandlersID + 1] = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_MAIL_DEL_ALL_READED.cmd, self, self.OnSCDeleteAllReaded)
  self.RegisterNetHandlersID[#self.RegisterNetHandlersID + 1] = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_MAIL_RECV_ALL_ATTACHMENTS.cmd, self, self.OnSCRecvAllMailAttachments)
  self.RegisterNetHandlersID[#self.RegisterNetHandlersID + 1] = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_MAIL_READ.cmd, self, self.OnSCReadMail)
  self.RegisterNetHandlersID[#self.RegisterNetHandlersID + 1] = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_MAIL_ADD_DEL_NTF.cmd, self, self.OnSCMailUpdate)
  self.RegisterNetHandlersID[#self.RegisterNetHandlersID + 1] = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_RES_WJ_COMPLETION_QUERY.cmd, self, self.OnSCResQuery)
  self.RegisterNetHandlersID[#self.RegisterNetHandlersID + 1] = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_WJ_COMPLETION_NTF.cmd, self, self.OnSCWJNotify)
  self.AccReqTime = 0
  self.bFirstReqMailData = false
end

function s_CSM_M_Mail:OnInitializeNetworkData(waitingList)
end

function s_CSM_M_Mail:OnUnInitialize()
  for i = 1, #self.RegisterNetHandlersID do
    _SP.NetWork:UnRegisterNetHandler(self.RegisterNetHandlersID[i])
  end
  if self.MultiLanguateHandler and _SP.MultiLanguageManager then
    _SP.MultiLanguageManager:UnRegisterLanguageChangedDelegate(self.MultiLanguateHandler)
    self.MultiLanguateHandler = nil
  end
end

function s_CSM_M_Mail:OnLanguageChanged()
  self.CurLanguageType = _SP.MultiLanguageManager.LanguageTable
  self:UpdateMailDataLanguage(self.MailList)
end

function s_CSM_M_Mail:RegisterOnReqMailDataDelegate(luaobject, callback, ...)
  return self.OnReqMailDataDelegate:Register(luaobject, callback, ...)
end

function s_CSM_M_Mail:RegisterOnMailDataReadedDelegate(luaobject, callback, ...)
  return self.OnMailDataReadedDelegate:Register(luaobject, callback, ...)
end

function s_CSM_M_Mail:RegisterOnRecvMailAttachmentsDelegate(luaobject, callback, ...)
  return self.OnRecvMailAttachmentsDelegate:Register(luaobject, callback, ...)
end

function s_CSM_M_Mail:RegisterOnReqDeleteMailDelegate(luaobject, callback, ...)
  return self.OnReqDeleteMailDelegate:Register(luaobject, callback, ...)
end

function s_CSM_M_Mail:RegisterOnReqDeleteAllReadedMailDelegate(luaobject, callback, ...)
  return self.OnReqDeleteAllReadedMailDelegate:Register(luaobject, callback, ...)
end

function s_CSM_M_Mail:RegisterOnRecvAllMailAttachmentsDelegate(luaobject, callback, ...)
  return self.OnRecvAllMailAttachmentsDelegate:Register(luaobject, callback, ...)
end

function s_CSM_M_Mail:RegisterOnRealTimeUpdateDelegate(luaobject, callback, ...)
  return self.OnRealTimeUpdateDelegate:Register(luaobject, callback, ...)
end

function s_CSM_M_Mail:RegisterOnRecvQueryDelegate(luaobject, callback, ...)
  return self.OnRecvQueryDelegate:Register(luaobject, callback, ...)
end

function s_CSM_M_Mail:UnRegisterOnReqMailDataDelegate(bindId)
  return self.OnReqMailDataDelegate:UnRegister(bindId)
end

function s_CSM_M_Mail:UnRegisterOnMailDataReadedDelegate(bindId)
  return self.OnMailDataReadedDelegate:UnRegister(bindId)
end

function s_CSM_M_Mail:UnRegisterOnRecvMailAttachmentsDelegate(bindId)
  return self.OnRecvMailAttachmentsDelegate:UnRegister(bindId)
end

function s_CSM_M_Mail:UnRegisterOnReqDeleteMailDelegate(bindId)
  return self.OnReqDeleteMailDelegate:UnRegister(bindId)
end

function s_CSM_M_Mail:UnRegisterOnReqDeleteAllReadedMailDelegate(bindId)
  return self.OnReqDeleteAllReadedMailDelegate:UnRegister(bindId)
end

function s_CSM_M_Mail:UnRegisterOnRecvAllMailAttachmentsDelegate(bindId)
  return self.OnRecvAllMailAttachmentsDelegate:UnRegister(bindId)
end

function s_CSM_M_Mail:UnRegisterOnRealTimeUpdateDelegate(bindId)
  return self.OnRealTimeUpdateDelegate:UnRegister(bindId)
end

function s_CSM_M_Mail:UnRegisterOnRecvQueryDelegate(bindId)
  return self.OnRecvQueryDelegate:UnRegister(bindId)
end

function s_CSM_M_Mail:GetMailDataByMailID(MailID)
  for i = 1, #self.MailList do
    if self.MailList[i].mail_id == MailID then
      return self.MailList[i]
    end
  end
end

function s_CSM_M_Mail:ReqDeleteAllReadedMail()
  self:CSDeleteAllReadedMail()
end

function s_CSM_M_Mail:CSDeleteAllReadedMail()
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_MAIL_DEL_ALL_READED, {}, false)
end

function s_CSM_M_Mail:OnSCDeleteAllReaded(msg)
  if msg and 0 == msg.result then
    _SP.Logger.Log("SubModule_Mail.s_CSM_M_Mail:OnSCDeleteAllReaded.")
    for i = #self.MailList, 1, -1 do
      if self.MailList[i].open == true and self.MailList[i].important == false and (true == self.MailList[i].has_rcv_attach or self.MailList[i].items == nil or nil == next(self.MailList[i].items)) then
        _SP.Logger.Log("del - mailid = %d", self.MailList[i].mail_id)
        table.remove(self.MailList, i)
      end
    end
    self.OnReqDeleteAllReadedMailDelegate:Broadcast(true, self.MailList)
  elseif msg then
    self.OnReqDeleteAllReadedMailDelegate:Broadcast(false, self.MailList)
    local errorMsg = _SP.NetWork:GetErrorMessage(msg.result)
    _SP.Logger.LogFormat("SubModule_Mail.s_CSM_M_Mail:OnSCDeleteAllReaded: errorMsg: %q", errorMsg)
  end
end

function s_CSM_M_Mail:ReqGetAllMailAttachments()
  self:CSRecvAllMailAttachments()
end

function s_CSM_M_Mail:CSRecvAllMailAttachments()
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_MAIL_RECV_ALL_ATTACHMENTS, {}, false)
end

function s_CSM_M_Mail:OnSCRecvAllMailAttachments(msg)
  if msg and 0 == msg.result then
    for i = #self.MailList, 1, -1 do
      self.MailList[i].open = true
    end
    _SP.Logger.Log("SubModule_Mail.s_CSM_M_Mail:OnSCRecvAllMailAttachments.")
    for i = #msg.mail_ids, 1, -1 do
      local MailData = self:GetMailDataByMailID(msg.mail_ids[i])
      if MailData then
        MailData.open = true
        MailData.has_rcv_attach = true
      end
    end
    self.OnRecvAllMailAttachmentsDelegate:Broadcast(true, msg.mail_ids)
  elseif msg then
    local errorMsg = _SP.NetWork:GetErrorMessage(msg.result)
    for i = #self.MailList, 1, -1 do
      self.MailList[i].open = true
    end
    for i = #msg.mail_ids, 1, -1 do
      local MailData = self:GetMailDataByMailID(msg.mail_ids[i])
      if MailData then
        MailData.open = true
        MailData.has_rcv_attach = true
      end
    end
    self.OnRecvAllMailAttachmentsDelegate:Broadcast(false, msg.mail_ids, errorMsg)
    _SP.Logger.LogFormat("SubModule_Mail.s_CSM_M_Mail:OnSCRecvAllMailAttachments: errorMsg: %q", errorMsg)
  end
end

function s_CSM_M_Mail:ReqDeleteMail(MailID)
  local MailData = self:GetMailDataByMailID(MailID)
  if MailData then
    self:CSDeleteMail(MailID)
  else
    _SP.Logger.LogFormat("SubModule_Mail.s_CSM_M_Mail:ReqDeleteMail: errorMsg: MailData to not exist")
  end
end

function s_CSM_M_Mail:CSDeleteMail(MailID)
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_MAIL_DEL, {mail_id = MailID}, false)
end

function s_CSM_M_Mail:OnSCDeleteMail(msg)
  if msg and 0 == msg.result then
    _SP.Logger.Log("SubModule_Mail.s_CSM_M_Mail:OnSCDeleteMail.")
    for i = #self.MailList, 1, -1 do
      if self.MailList[i].mail_id == msg.mail_id then
        table.remove(self.MailList, i)
        self.OnReqDeleteMailDelegate:Broadcast(msg.mail_id, true)
      end
    end
  elseif msg then
    local errorMsg = _SP.NetWork:GetErrorMessage(msg.result)
    self.OnReqDeleteMailDelegate:Broadcast(msg.mail_id, false, errorMsg)
    _SP.Logger.LogFormat("SubModule_Mail.s_CSM_M_Mail:OnSCDeleteMail: errorMsg: %q", errorMsg)
  end
end

function s_CSM_M_Mail:ReqGetMailAttachments(MailID)
  local MailData = self:GetMailDataByMailID(MailID)
  if MailData then
    self:CSGetMailAttachments(MailID)
  else
    _SP.Logger.LogFormat("SubModule_Mail.s_CSM_M_Mail:ReqGetMailAttachments: errorMsg: MailData  not exist")
  end
end

function s_CSM_M_Mail:CSGetMailAttachments(MailID)
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_MAIL_RECV_ATTACHMENTS, {mail_id = MailID}, false)
end

function s_CSM_M_Mail:OnSCRecvMailAttachments(msg)
  if msg and 0 == msg.result then
    _SP.Logger.Log("SubModule_Mail.s_CSM_M_Mail:OnSCRecvMailAttachments.")
    local MailData = self:GetMailDataByMailID(msg.mail_id)
    if MailData then
      MailData.open = true
      MailData.has_rcv_attach = true
      self.OnRecvMailAttachmentsDelegate:Broadcast(msg.mail_id, true)
    end
  elseif msg and msg.result == _SP.MsgEnum.EnmTextCode.ENM_TEXT_MAIL_ATTACHMENT_ALREADY_RECV then
    local errorMsg = _SP.NetWork:GetErrorMessage(msg.result)
    _SP.Logger.LogFormat("SubModule_Mail.s_CSM_M_Mail:OnSCRecvMailAttachments: already received: %q", errorMsg)
    self.OnRecvMailAttachmentsDelegate:Broadcast(msg.mail_id, false, msg.result)
  elseif msg and msg.result == _SP.MsgEnum.EnmTextCode.ENM_TEXT_MAIL_NOT_FOUND then
    local errorMsg = _SP.NetWork:GetErrorMessage(msg.result)
    self.OnRecvMailAttachmentsDelegate:Broadcast(msg.mail_id, false, msg.result)
    _SP.Logger.LogFormat("SubModule_Mail.s_CSM_M_Mail:OnSCRecvMailAttachments: mail not found in server: %q", errorMsg)
    for i = #self.MailList, 1, -1 do
      if self.MailList[i].mail_id == msg.mail_id then
        table.remove(self.MailList, i)
      end
    end
  elseif msg then
    local errorMsg = _SP.NetWork:GetErrorMessage(msg.result)
    self.OnRecvMailAttachmentsDelegate:Broadcast(msg.mail_id, false, msg.result)
    _SP.Logger.LogFormat("SubModule_Mail.s_CSM_M_Mail:OnSCRecvMailAttachments: errorMsg: %q", errorMsg)
  end
end

function s_CSM_M_Mail:ReqReadMail(MailID)
  local MailData = self:GetMailDataByMailID(MailID)
  if MailData then
    self:CSReadMail(MailID)
  else
    _SP.Logger.LogFormat("SubModule_Mail.s_CSM_M_Mail:ReqReadMail: errorMsg: MailData to read not exist")
  end
end

function s_CSM_M_Mail:CSReadMail(MailID)
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_MAIL_READ, {mail_id = MailID}, false)
end

function s_CSM_M_Mail:OnSCReadMail(msg)
  if msg and 0 == msg.result then
    _SP.Logger.Log("SubModule_Mail.s_CSM_M_Mail:OnSCReadMail.")
    local MailData = self:GetMailDataByMailID(msg.mail_id)
    if MailData then
      MailData.open = true
      self.OnMailDataReadedDelegate:Broadcast(msg.mail_id)
    end
  elseif msg then
    local errorMsg = _SP.NetWork:GetErrorMessage(msg.result)
    _SP.Logger.LogFormat("SubModule_Mail.s_CSM_M_Mail:OnSCReadMail: errorMsg: %q", errorMsg)
  end
end

function s_CSM_M_Mail:ReqMailData(Count)
  if -1 == Count then
    self:DeleteOutDateMails()
    self.OnReqMailDataDelegate:Broadcast(self.MailList, self.IsGetAllOldMails)
  elseif #self.MailList > 0 then
    local FromMailID = self.MailList[1].mail_id
    self:CSReqMailData(FromMailID, Count)
  end
end

function s_CSM_M_Mail:CSReqMailData(MailID, Count)
  local mail_id = MailID
  if -1 == MailID then
    mail_id = self.ReceivedMaxMailID
  end
  local ReqBody = {from_mail_id = mail_id, count = Count}
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_MAIL_GET_LIST, ReqBody, false)
end

function s_CSM_M_Mail:OnSCReceiveMailDataList(msg)
  if msg then
    _SP.Logger.Log("SubModule_Mail.s_CSM_M_Mail:OnSCReceiveMailDataList.")
    self:UpdateMailDataLanguage(msg.mails)
    if msg.count < 0 then
      for i = 1, #msg.mails do
        self.MailList[#self.MailList + 1] = msg.mails[i]
      end
      if #msg.mails > 0 then
        self.ReceivedMaxMailID = self.MailList[#self.MailList].mail_id
      end
    else
      for i = 1, #msg.mails do
        table.insert(self.MailList, 1, msg.mails[i])
      end
      if 0 == #msg.mails then
        self.IsGetAllOldMails = true
      end
    end
    self:CheckIfTemplateMail(self.MailList)
    self:CheckIfURL(self.MailList)
    self.OnReqMailDataDelegate:Broadcast(self.MailList, self.IsGetAllOldMails)
  end
end

function s_CSM_M_Mail:OnSCMailUpdate(msg)
  if msg then
    local AddMailIds = {}
    if msg.add_mails then
      self:UpdateMailDataLanguage(msg.add_mails)
      self:CheckIfTemplateMail(msg.add_mails)
      self:CheckIfURL(msg.add_mails)
      for i = 1, #msg.add_mails do
        self.MailList[#self.MailList + 1] = msg.add_mails[i]
        AddMailIds[#AddMailIds + 1] = msg.add_mails[i].mail_id
      end
      if #msg.add_mails > 0 then
        self.ReceivedMaxMailID = self.MailList[#self.MailList].mail_id
      end
    end
    if msg.del_mail_ids then
      for i = 1, #msg.del_mail_ids do
        for j = #self.MailList, 1, -1 do
          if self.MailList[j].mail_id == msg.del_mail_ids[i] then
            _SP.Logger.Log("Updatedelete - mailid = %d", self.MailList[j].mail_id)
            table.remove(self.MailList, j)
          end
        end
      end
    end
    self.OnRealTimeUpdateDelegate:Broadcast(self.MailList, AddMailIds, msg.del_mail_ids)
  end
end

function s_CSM_M_Mail:CSReqQuestionnaireData(QuestionnaireID)
  local ReqBody = {
    survey_ids = {QuestionnaireID}
  }
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_REQ_WJ_COMPLETION_QUERY, ReqBody, false)
end

function s_CSM_M_Mail:OnSCResQuery(msg)
  if msg and 0 == msg.result then
    if msg.items then
      for i = 1, #msg.items do
        local CurMail, QuestionnaireData = self:GetMailByQuestionnaireID(msg.items[i].survey_id)
        if CurMail then
          QuestionnaireData.completed = msg.items[i].completed
          self.OnRecvQueryDelegate:Broadcast(CurMail.mail_id, msg.items[i].survey_id, msg.items[i].completed)
        end
      end
    end
  elseif msg then
    local errorMsg = _SP.NetWork:GetErrorMessage(msg.result)
    _SP.Logger.LogFormat("SubModule_Mail.s_CSM_M_Mail:OnSCMailUpdate: errorMsg: %q", errorMsg)
  end
end

function s_CSM_M_Mail:OnSCWJNotify(msg)
  if msg and msg.survey_ids then
    for i = 1, #msg.survey_ids do
      local CurMail, QuestionnaireData = self:GetMailByQuestionnaireID(msg.survey_ids[i])
      if CurMail then
        local OriginMailInfo = self:FindOriginMailByID(CurMail.mail_id)
        if nil ~= OriginMailInfo and OriginMailInfo.questionnaires then
          for j = 1, #OriginMailInfo.questionnaires do
            OriginMailInfo.questionnaires[j].completed = true
          end
        end
        QuestionnaireData.completed = true
        self.OnRecvQueryDelegate:Broadcast(CurMail.mail_id, msg.survey_ids[i], true)
      end
    end
  end
end

function s_CSM_M_Mail:FindOriginMailByID(InID)
  for i = 1, #self.OriginMailList do
    if self.OriginMailList[i].mail_id == InID then
      return self.OriginMailList[i]
    end
  end
end

function s_CSM_M_Mail:FindLanguageQuestionnaire(InQuestionnaires)
  if nil == InQuestionnaires then
    return nil
  end
  for i = 1, #InQuestionnaires do
    if self.LanguageType[InQuestionnaires[i].language] == self.CurLanguageType then
      return InQuestionnaires[i]
    end
  end
  return nil
end

function s_CSM_M_Mail:UpdateMailDataLanguage(List)
  for i = 1, #List do
    local CurMailInfo = List[i]
    local CopyMailInfo = {}
    _SP.DeepCopyTable(CurMailInfo, CopyMailInfo)
    local OriginMailInfo = self:FindOriginMailByID(CurMailInfo.mail_id)
    if nil == OriginMailInfo then
      self.OriginMailList[#self.OriginMailList + 1] = CopyMailInfo
      OriginMailInfo = CopyMailInfo
    end
    local CorrectQ = self:FindLanguageQuestionnaire(OriginMailInfo.questionnaires)
    if nil ~= CorrectQ then
      CurMailInfo.questionnaires = {CorrectQ}
    elseif CurMailInfo.questionnaires and #CurMailInfo.questionnaires > 0 then
      CurMailInfo.questionnaires = {
        CurMailInfo.questionnaires[1]
      }
    end
    if 2 == CurMailInfo.type then
      local templateMailData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_TemplateMailTable, CurMailInfo.template_id)
      if templateMailData then
        CurMailInfo.title = _SP.MultiLanguageManager:GetLanguageTransData(templateMailData.Title)
        CurMailInfo.from = _SP.MultiLanguageManager:GetLanguageTransData(templateMailData.From)
        CurMailInfo.content = _SP.MultiLanguageManager:GetLanguageTransData(templateMailData.Content)
      end
    else
      CurMailInfo.title = ""
      CurMailInfo.from = ""
      CurMailInfo.content = ""
      if CurMailInfo.contents then
        for j = 1, #CurMailInfo.contents do
          local CurContent = CurMailInfo.contents[j]
          if 1 == j then
            CurMailInfo.title = CurContent.title
            CurMailInfo.from = CurContent.from
            CurMailInfo.content = CurContent.content
          end
          if self.LanguageType[CurContent.language] == self.CurLanguageType then
            CurMailInfo.title = CurContent.title
            CurMailInfo.from = CurContent.from
            CurMailInfo.content = CurContent.content
            break
          end
        end
      end
    end
  end
end

function s_CSM_M_Mail:CheckIfTemplateMail(List)
  for i = #List, 1, -1 do
    local curMailInfo = List[i]
    if curMailInfo and 2 == curMailInfo.type then
      local templateMailData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_TemplateMailTable, curMailInfo.template_id)
      if nil == templateMailData then
        _SP.Logger.Log("s_CSM_M_Mail: CheckIfTemplateMail templateMailData is nil, but mailtype is 2, templateid = " .. curMailInfo.template_id)
        table.remove(List, i)
      else
        if nil == curMailInfo.items or 0 == #curMailInfo.items then
          curMailInfo.items = {}
          if templateMailData.Items then
            for i = 1, #templateMailData.Items do
              curMailInfo.items[i] = {}
              local curItemsInfo = templateMailData.Items[i]
              local splitArray = _SP.SPUtil.split(curItemsInfo, ":")
              curMailInfo.items[i].item_id = tonumber(splitArray[1])
              curMailInfo.items[i].count = tonumber(splitArray[2])
            end
          end
        end
        curMailInfo.title = _SP.MultiLanguageManager:GetLanguageTransData(templateMailData.Title)
        curMailInfo.from = _SP.MultiLanguageManager:GetLanguageTransData(templateMailData.From)
        curMailInfo.expire_time = templateMailData.Expiration * 3600 * 24 + curMailInfo.time
        curMailInfo.content = _SP.MultiLanguageManager:GetLanguageTransData(templateMailData.Content)
        curMailInfo.important = templateMailData.Important
      end
    end
  end
end

function s_CSM_M_Mail:CheckIfURL(List)
  for i = 1, #List do
    local curMailInfo = List[i]
    if curMailInfo then
      local mailDesc = curMailInfo.content
      local mailType = curMailInfo.type
      if 2 == mailType and curMailInfo and next(curMailInfo.template_content_params) ~= nil then
        for i = 1, #curMailInfo.template_content_params do
          local repStr = "{" .. tostring(i - 1) .. "}"
          mailDesc = string.gsub(mailDesc, repStr, curMailInfo.template_content_params[i].param)
        end
      end
      for attrs, description in string.gmatch(mailDesc, "<hyperlink (.-)>(.-)</>") do
        local url = string.match(attrs, "href=\"(.-)\"")
        local id = string.match(attrs, "id=\"(.-)\"")
        if url then
          if nil == curMailInfo.URLDatas then
            curMailInfo.URLDatas = {}
          end
          local URLData = {}
          URLData.url = url
          URLData.title = description
          URLData.id = id or 0
          curMailInfo.URLDatas[#curMailInfo.URLDatas + 1] = URLData
        end
      end
      mailDesc = string.gsub(mailDesc, "<hyperlink href=\"[^\"]+\">.-</>", "")
      curMailInfo.content = mailDesc
    end
  end
end

function s_CSM_M_Mail:ExtractIdFromUrl(url)
  local TempUrl = url
  TempUrl = TempUrl:gsub("/$", "")
  local id = TempUrl:match("([^/]+)/[^/]+$")
  return id
end

function s_CSM_M_Mail:GetMailByQuestionnaireID(InID)
  for i = 1, #self.MailList do
    if self.MailList[i].questionnaires then
      local questionnaires = self.MailList[i].questionnaires
      for j = 1, #questionnaires do
        if questionnaires[j].survey_id == InID then
          return self.MailList[i], questionnaires[j]
        end
      end
    end
  end
end

function s_CSM_M_Mail:DeleteOutDateMails()
  for i = #self.MailList, 1, -1 do
    if self:CheckIfMailOutOfDate(self.MailList[i]) then
      _SP.Logger.Log("del OutofDate mailid = %d", self.MailList[i].mail_id)
      table.remove(self.MailList, i)
    end
  end
end

function s_CSM_M_Mail:CheckIfMailOutOfDate(curMailInfo)
  local curTime = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
  local expireTime = curMailInfo.expire_time
  if nil ~= curTime and curTime > expireTime then
    return true
  end
  return false
end

function s_CSM_M_Mail:GetRules()
  local Title = _SP.MultiLanguageManager:GetLanguageTransData(1010400036)
  local Content = _SP.MultiLanguageManager:GetLanguageTransData(1010400037)
  return Title, Content
end

function s_CSM_M_Mail:OnCoreTick(DeltaTime)
  self.AccTime = self.AccTime + DeltaTime
  if self.AccTime > 1 then
    self.AccTime = 0
    self:DeleteOutOfDateMails()
  end
  if self.bFirstReqMailData == false then
    self.AccReqTime = self.AccReqTime + DeltaTime
    if self.AccReqTime > 3 then
      self.bFirstReqMailData = true
      self.ReceivedMaxMailID = 0
      self.MailList = {}
      self:CSReqMailData(-1, -1)
    end
  end
end

function s_CSM_M_Mail:DeleteOutOfDateMails(DeltaTime)
  local DelMailIds = {}
  for i = #self.MailList, 1, -1 do
    if self:CheckIfMailOutOfDate(self.MailList[i]) then
      _SP.Logger.Log("del OutofDate mailid = %d", self.MailList[i].mail_id)
      DelMailIds[#DelMailIds + 1] = self.MailList[i].mail_id
      table.remove(self.MailList, i)
    end
  end
  if #DelMailIds > 0 then
    self.OnRealTimeUpdateDelegate:Broadcast(self.MailList, {}, DelMailIds)
  end
end

return s_CSM_M_Mail
