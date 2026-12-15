local s_CSM_MUI_MailUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_MUI_MailUI:OnConstruct(waitingList)
end

function s_CSM_MUI_MailUI:OnInitialize(waitingList)
  self.MailData = {}
  self.MailIds = {}
  self.bShowLog = true
  self.MailCount = 0
  self.SelectIndex = 1
  self.ReceiveNum = 0
  self.NoRcvAttachmentMailCount = 0
  self.MailListShowCount = math.floor(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_ClientGlobalConfig, "MaxMailDisplayCount"))
  self:SetMaxMailCount()
  local mailSubModule = self:GetOtherSubModule("Mail")
  if not mailSubModule then
    return
  end
  self.MailSystem = mailSubModule:GetSubModuleSystem("Mail")
  if not self.MailSystem then
    return
  end
  self.Delegate_MailCountUpdate = _SP.DeclarationUtil.LuaDelegate()
  self.Delegate_UpdateMailList = _SP.DeclarationUtil.LuaDelegate()
  self.Delegate_DeleteMail = _SP.DeclarationUtil.LuaDelegate()
  self.Delegate_AddMail = _SP.DeclarationUtil.LuaDelegate()
  self.Delegate_ReceiveAttachment = _SP.DeclarationUtil.LuaDelegate()
  self.Delegate_ReceiveFail = _SP.DeclarationUtil.LuaDelegate()
  self.Delegate_ReadMail = _SP.DeclarationUtil.LuaDelegate()
  self.ReqMailHandle = self.MailSystem:RegisterOnReqMailDataDelegate(self, self.OnGetMailList)
  self.MailDataReadedDelegateHandle = self.MailSystem:RegisterOnMailDataReadedDelegate(self, self.OnReadMail)
  self.RecvMailAttachmentsDelegateHandle = self.MailSystem:RegisterOnRecvMailAttachmentsDelegate(self, self.OnReceiveAttachment)
  self.ReqDeleteMailDelegateHandle = self.MailSystem:RegisterOnReqDeleteMailDelegate(self, self.OnDeleteMail)
  self.ReqDeleteAllReadedMailDelegateHandle = self.MailSystem:RegisterOnReqDeleteAllReadedMailDelegate(self, self.OnDeleteAllReadMail)
  self.RecvAllMailAttachmentsDelegateHandle = self.MailSystem:RegisterOnRecvAllMailAttachmentsDelegate(self, self.OnReceiveAllAttachment)
  self.RecvRealTimeUpdateDelegateHandle = self.MailSystem:RegisterOnRealTimeUpdateDelegate(self, self.OnRealTimeUpdate)
  self.OnRecvQueryDelegateHandle = self.MailSystem:RegisterOnRecvQueryDelegate(self, self.OnRecvQuery)
  self.ItemChangedHandle = self:GetOtherSubModule("PlayerDetailDataModule"):GetSubModuleSystem("BagData"):RegisterOnBagItemChanged(self, self.OnShowItem)
  self:ReqMailData(-1)
end

function s_CSM_MUI_MailUI:OnInitializeNetworkData(waitingList)
end

function s_CSM_MUI_MailUI:OnActive()
end

function s_CSM_MUI_MailUI:OnClear(waitingList)
end

function s_CSM_MUI_MailUI:OnUnInitialize()
  if self.ReqMailHandle then
    self.MailSystem:UnRegisterOnReqMailDataDelegate(self.ReqMailHandle)
    self.MailSystem:UnRegisterOnMailDataReadedDelegate(self.MailDataReadedDelegateHandle)
    self.MailSystem:UnRegisterOnRecvMailAttachmentsDelegate(self.RecvMailAttachmentsDelegateHandle)
    self.MailSystem:UnRegisterOnReqDeleteMailDelegate(self.ReqDeleteMailDelegateHandle)
    self.MailSystem:UnRegisterOnReqDeleteAllReadedMailDelegate(self.ReqDeleteAllReadedMailDelegateHandle)
    self.MailSystem:UnRegisterOnRecvAllMailAttachmentsDelegate(self.RecvAllMailAttachmentsDelegateHandle)
    self.MailSystem:UnRegisterOnRealTimeUpdateDelegate(self.RecvRealTimeUpdateDelegateHandle)
    self.MailSystem:UnRegisterOnRecvQueryDelegate(self.OnRecvQueryDelegateHandle)
    self:GetOtherSubModule("PlayerDetailDataModule"):GetSubModuleSystem("BagData"):UnRegisterOnBagItemChanged(self.ItemChangedHandle)
  end
end

function s_CSM_MUI_MailUI:GetMailData()
  return self.MailData
end

function s_CSM_MUI_MailUI:IsGetAllMail()
  return self.bIsGetAllOldMails
end

function s_CSM_MUI_MailUI:IsMailDataAppend()
  return self.bMailDataAppend
end

function s_CSM_MUI_MailUI:OnShowItem(ChangedItemData)
end

function s_CSM_MUI_MailUI:OnGetMailList(mailData, IsGetAllOldMails)
  self.bMailDataAppend = false
  local tempMailData = {}
  _SP.DeepCopyTable(mailData, tempMailData)
  self:SortMail(tempMailData)
  for i = 1, #tempMailData do
    local mailId = tempMailData[i].mail_id
    if self.MailCount >= self.MaxMailCount then
      break
    end
    if not self.MailIds[mailId] then
      self.MailIds[mailId] = true
      local MailData = tempMailData[i]
      self.MailData[#self.MailData + 1] = tempMailData[i]
      self.MailCount = self.MailCount + 1
      self:UpdateNoRcvAttachmentMailCount(MailData)
    end
    self:OnMailRedDotChange(mailId)
  end
  self.bIsGetAllOldMails = IsGetAllOldMails
  if self.bShowLog then
    _SP.Logger.LogFormat("s_CSM_MUI_MailUI:OnGetMailList start")
    for i = 1, #mailData do
      _SP.Logger.LogFormat("s_CSM_MUI_MailUI:OnGetMailList mailID is %d", mailData[i].mail_id)
    end
    _SP.Logger.LogFormat("s_CSM_MUI_MailUI:OnGetMailList end")
  end
  self:CheckIfHasValidMailToShow()
  self.Delegate_UpdateMailList:ExecuteIfBind()
end

function s_CSM_MUI_MailUI:OnReadMail(mailID)
  if self.bShowLog then
    _SP.Logger.LogFormat("s_CSM_MUI_MailUI:OnReadMail mailID is %d", mailID)
  end
  local mailIndex = self:GetMailIndex(mailID)
  if mailIndex <= 0 then
    return
  end
  local mailInfo = self.MailData[mailIndex]
  mailInfo.open = true
  self:OnMailRedDotChange(mailID)
  self.Delegate_ReadMail:ExecuteIfBind(mailIndex)
end

function s_CSM_MUI_MailUI:OnMailRedDotChange(mailID)
  if self:GetOtherSubModule("RedDotUI") then
    local mailIndex = self:GetMailIndex(mailID)
    if mailIndex <= 0 then
      return
    end
    local mailInfo = self.MailData[mailIndex]
    local bNoRedDot = mailInfo.open and (not next(mailInfo.items) or mailInfo.has_rcv_attach)
    self:GetOtherSubModule("RedDotUI"):SetRedDotActive(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Mail_Item, mailID, not bNoRedDot)
  end
end

function s_CSM_MUI_MailUI:RemoveAllRedDot()
  if self:GetOtherSubModule("RedDotUI") then
    self:GetOtherSubModule("RedDotUI"):RemoveAllDynamicRedDot(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Mail_Item)
  end
end

function s_CSM_MUI_MailUI:ClearNoEnoughRoomState()
  self.NoEnoughRoomMailID = nil
  for i = 1, #self.MailData do
    self.MailData[i].NoEnoughRoom = false
  end
end

function s_CSM_MUI_MailUI:RestoreNoEnoughRoomState(tempMailData)
  local noEnoughRoomMailMap = {}
  for i = 1, #self.MailData do
    local curMailInfo = self.MailData[i]
    if curMailInfo and curMailInfo.NoEnoughRoom then
      noEnoughRoomMailMap[curMailInfo.mail_id] = true
    end
  end
  self.NoEnoughRoomMailID = nil
  for i = 1, #tempMailData do
    local curMailInfo = tempMailData[i]
    if noEnoughRoomMailMap[curMailInfo.mail_id] and nil ~= next(curMailInfo.items) and not curMailInfo.has_rcv_attach then
      curMailInfo.NoEnoughRoom = true
      if not self.NoEnoughRoomMailID then
        self.NoEnoughRoomMailID = curMailInfo.mail_id
      end
    else
      curMailInfo.NoEnoughRoom = false
    end
  end
end

function s_CSM_MUI_MailUI:MarkNoEnoughRoomMails()
  self.NoEnoughRoomMailID = nil
  for i = 1, #self.MailData do
    local curMailInfo = self.MailData[i]
    if nil ~= next(curMailInfo.items) and not curMailInfo.has_rcv_attach then
      curMailInfo.NoEnoughRoom = true
      if not self.NoEnoughRoomMailID then
        self.NoEnoughRoomMailID = curMailInfo.mail_id
      end
    else
      curMailInfo.NoEnoughRoom = false
    end
  end
end

function s_CSM_MUI_MailUI:OnReceiveAllAttachment(bSuccessful, mail_Ids)
  local Popup = self:GetOtherSubModule("Popup")
  local PopSystem = Popup:GetSubModuleSystem("PopupSystem")
  self:ClearNoEnoughRoomState()
  if not bSuccessful and nil ~= PopSystem then
    PopSystem:ShowToastWidgetByID(1010400018)
  end
  self.ReceiveNum = self.ReceiveNum + #mail_Ids
  local receiveArray = {}
  for i = 1, #mail_Ids do
    local mailID = mail_Ids[i]
    local mailIndex = self:GetMailIndex(mailID)
    local curMailInfo = self.MailData[mailIndex]
    if nil ~= curMailInfo then
      curMailInfo.has_rcv_attach = true
      curMailInfo.NoEnoughRoom = false
      self:UpdateNoRcvAttachmentMailCount(curMailInfo)
      receiveArray[#receiveArray + 1] = mailIndex
      if not bSuccessful then
        self.Delegate_ReceiveAttachment:ExecuteIfBind(mailIndex, false)
      end
    end
  end
  for i = 1, #self.MailData do
    local curMailInfo = self.MailData[i]
    local bWasOpen = curMailInfo.open
    curMailInfo.open = true
    self:OnMailRedDotChange(curMailInfo.mail_id)
    if not bSuccessful and not bWasOpen then
      self.Delegate_ReadMail:ExecuteIfBind(i)
    end
  end
  if 0 == #receiveArray and true == bSuccessful and nil ~= PopSystem then
    PopSystem:ShowToastWidgetByID(1010400017)
  end
  if not bSuccessful then
    self:MarkNoEnoughRoomMails()
    self.Delegate_ReceiveFail:ExecuteIfBind(true)
  end
  if not bSuccessful then
    return
  end
  self:RemoveAllRedDot()
  self.Delegate_ReceiveAttachment:ExecuteIfBind(nil, true)
end

function s_CSM_MUI_MailUI:OnReceiveAttachment(mailID, bSuccessful, errorCode)
  local mailIndex = bSuccessful and self:GetMailIndex(mailID) or self.SelectIndex
  local mailInfo = self.MailData[mailIndex]
  if not bSuccessful then
    local Popup = self:GetOtherSubModule("Popup")
    if errorCode == _SP.MsgEnum.EnmTextCode.ENM_TEXT_MAIL_NOT_FOUND then
      if nil ~= Popup then
        Popup:ShowToastWidgetByID(1010400057)
      end
      self:OnDeleteMail(mailID)
      return
    end
    if nil ~= Popup then
      Popup:ShowToastWidgetByID(1010400018)
    end
    mailInfo.NoEnoughRoom = true
    self.NoEnoughRoomMailID = mailInfo.mail_id
    self.Delegate_ReceiveFail:ExecuteIfBind(false)
    return
  end
  if self.bShowLog then
    _SP.Logger.LogFormat("s_CSM_MUI_MailUI:OnReceiveAttachment mailID is %d", mailID)
  end
  if mailIndex <= 0 then
    return
  end
  self.ReceiveNum = self.ReceiveNum + 1
  mailInfo.has_rcv_attach = true
  mailInfo.NoEnoughRoom = false
  self.NoEnoughRoomMailID = nil
  self:OnMailRedDotChange(mailID)
  self:UpdateNoRcvAttachmentMailCount(mailInfo)
  self.Delegate_ReceiveAttachment:ExecuteIfBind(mailIndex, false)
end

function s_CSM_MUI_MailUI:OnDeleteMail(mailID)
  if self.bShowLog then
    _SP.Logger.LogFormat("s_CSM_MUI_MailUI:OnDeleteMail mailID is %d", mailID)
  end
  local mailIndex = self:GetMailIndex(mailID)
  if mailIndex <= 0 then
    return
  end
  table.remove(self.MailData, mailIndex)
  self.MailCount = self.MailCount - 1
  self.Delegate_DeleteMail:ExecuteIfBind(false)
  self:CheckIfHasValidMailToShow()
end

function s_CSM_MUI_MailUI:OnDeleteAllReadMail(bSuccessful)
  if not bSuccessful then
    if self:GetOtherSubModule("Popup") then
      self:GetOtherSubModule("Popup"):GetSubModuleSystem("PopupSystem"):ShowToastWidgetByID(1010400015)
    end
    return
  end
  local CurSelectID = self.MailData[self.SelectIndex].mail_id
  local _bSelectOld = true
  for i = #self.MailData, 1, -1 do
    local curMailInfo = self.MailData[i]
    if not curMailInfo.bDelete and curMailInfo.open and not curMailInfo.important and (not next(curMailInfo.items) or curMailInfo.has_rcv_attach) then
      table.remove(self.MailData, i)
      self.MailCount = self.MailCount - 1
      if curMailInfo.mail_id == CurSelectID then
        _bSelectOld = false
      end
    end
  end
  self:CheckIfHasValidMailToShow()
  local newSelectIdx = 1
  if _bSelectOld then
    newSelectIdx = self:GetMailIndex(CurSelectID)
    if not newSelectIdx or newSelectIdx <= 0 then
      newSelectIdx = 1
    end
  end
  self.Delegate_DeleteMail:ExecuteIfBind(_bSelectOld, newSelectIdx)
end

function s_CSM_MUI_MailUI:OnRealTimeUpdate(MailList, AddMailIds, DelMailIds)
  local CurSelectID = self.MailData[self.SelectIndex] ~= nil and self.MailData[self.SelectIndex].mail_id or 0
  if 0 ~= #AddMailIds then
    local tempMailData = {}
    local AddMailCount = #AddMailIds
    _SP.DeepCopyTable(MailList, tempMailData)
    self:SortMail(tempMailData)
    self:RestoreNoEnoughRoomState(tempMailData)
    self.MailData = tempMailData
    self.MailIds = {}
    for i = 1, #tempMailData do
      local MailData = tempMailData[i]
      if MailData then
        local mailId = MailData.mail_id
        for _, AddMailId in pairs(AddMailIds) do
          if AddMailId == mailId then
            self:UpdateNoRcvAttachmentMailCount(MailData)
          end
        end
        self.MailIds[mailId] = true
        self:OnMailRedDotChange(mailId, true)
        if i >= self.MaxMailCount then
          break
        end
      end
    end
    self.MailCount = math.min(self.MaxMailCount, #MailList)
    self:CheckIfHasValidMailToShow()
    self.Delegate_AddMail:ExecuteIfBind(AddMailCount)
  end
  if 0 ~= #DelMailIds then
    local bSelectOld = true
    for i, DelMailID in ipairs(DelMailIds) do
      if CurSelectID == DelMailID then
        bSelectOld = false
      end
    end
    local tempMailData = {}
    _SP.DeepCopyTable(MailList, tempMailData)
    self:SortMail(tempMailData)
    self:RestoreNoEnoughRoomState(tempMailData)
    self.MailData = tempMailData
    self.MailCount = math.min(self.MaxMailCount, #MailList)
    self:CheckIfHasValidMailToShow()
    self.Delegate_DeleteMail:ExecuteIfBind(bSelectOld)
  end
end

function s_CSM_MUI_MailUI:OnRecvQuery(MailID, SurveyID, IsComplete)
  self.ViewModel:GetWidgetLuaObject("UMG_Mail_Main_Panel"):OnRecvQuery(MailID, SurveyID, IsComplete)
end

function s_CSM_MUI_MailUI:ReqMailData(count)
  self.bMailDataAppend = true
  self.MailSystem:ReqMailData(count)
end

function s_CSM_MUI_MailUI:ReqReadMail(mailID)
  self.MailSystem:ReqReadMail(mailID)
end

function s_CSM_MUI_MailUI:ReqDeleteAllReadedMail()
  self.MailSystem:ReqDeleteAllReadedMail()
end

function s_CSM_MUI_MailUI:ReqGetAllMailAttachments()
  self.MailSystem:ReqGetAllMailAttachments()
end

function s_CSM_MUI_MailUI:ReqGetMailAttachments(mailID)
  self.MailSystem:ReqGetMailAttachments(mailID)
end

function s_CSM_MUI_MailUI:ReqDeleteMail(mailID)
  self.MailSystem:ReqDeleteMail(mailID)
end

function s_CSM_MUI_MailUI:GetMailIndex(mailID)
  local mailIndex = 0
  local mailInfo
  for i = 1, #self.MailData do
    mailInfo = self.MailData[i]
    if mailInfo and mailInfo.mail_id == mailID then
      mailIndex = i
    end
  end
  return mailIndex
end

function s_CSM_MUI_MailUI:SortMail(tempMailData)
  table.sort(tempMailData, function(MailInfoA, MailInfoB)
    return MailInfoA.mail_id > MailInfoB.mail_id
  end)
end

function s_CSM_MUI_MailUI:SetMaxMailCount()
  self.MaxMailCount = math.floor(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_ClientGlobalConfig, "ShowMailMaxSaveCount"))
end

function s_CSM_MUI_MailUI:SetSelectMailIdx(Index)
  self.SelectIndex = Index
end

function s_CSM_MUI_MailUI:GetMaxMailShowCount()
  return self.MailListShowCount
end

function s_CSM_MUI_MailUI:GetMaxMailCount()
  return self.MaxMailCount
end

function s_CSM_MUI_MailUI:GetMailCount()
  return self.MailCount
end

function s_CSM_MUI_MailUI:GetCacheMailList()
  return self.MailSystem.MailList
end

function s_CSM_MUI_MailUI:CheckIfTemplateMail()
  for i = 1, #self.MailData do
    local curMailInfo = self.MailData[i]
    if curMailInfo and 2 == curMailInfo.type then
      local templateMailData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_TemplateMailTable, curMailInfo.template_id)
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
      curMailInfo.title = _SP.MultiLanguageManager:GetLanguageTransData(templateMailData.Title)
      curMailInfo.from = _SP.MultiLanguageManager:GetLanguageTransData(templateMailData.From)
      curMailInfo.expire_time = templateMailData.Expiration * 3600 * 24 + curMailInfo.time
      curMailInfo.content = _SP.MultiLanguageManager:GetLanguageTransData(templateMailData.Content)
      curMailInfo.important = templateMailData.Important
    end
  end
end

function s_CSM_MUI_MailUI:CheckIfURL()
  for i = 1, #self.MailData do
    local mailInfo = self.MailData[i]
    if mailInfo then
      local mailDesc = mailInfo.content
      local mailType = mailInfo.type
      if 2 == mailType and mailInfo and next(mailInfo.template_content_params) ~= nil then
        for i = 1, #mailInfo.template_content_params do
          local repStr = "{" .. tostring(i - 1) .. "}"
          mailDesc = string.gsub(mailDesc, repStr, mailInfo.template_content_params[i].param)
        end
      end
      local attrs, description = string.match(mailDesc, "<hyperlink (.-)>(.-)</>")
      if attrs then
        local url = string.match(attrs, "href=\"(.-)\"")
        local id = string.match(attrs, "id=\"(.-)\"")
        if url then
          mailInfo.URL = url
          mailInfo.URLDescription = description
        end
        mailInfo.URLID = id or 0
      end
      mailDesc = string.gsub(mailDesc, "<hyperlink href=\"[^\"]+\">.-</>", "")
      mailInfo.content = mailDesc
    end
  end
end

function s_CSM_MUI_MailUI:CheckIfHasValidMailToShow()
  self:CheckIfURL()
  self.Delegate_MailCountUpdate:ExecuteIfBind()
  local tempMailData = {}
  _SP.DeepCopyTable(self.MailSystem.MailList, tempMailData)
  if #tempMailData <= self.MailCount then
    return
  end
  self:SortMail(tempMailData)
  local oldCount = self.MailCount
  for i = oldCount + 1, #tempMailData do
    local mailId = tempMailData[i].mail_id
    if self.MailCount >= self.MaxMailCount then
      break
    end
    if not self.MailIds[mailId] then
      self.MailIds[mailId] = true
      local MailData = tempMailData[i]
      self.MailData[#self.MailData + 1] = MailData
      self.MailCount = self.MailCount + 1
      self:UpdateNoRcvAttachmentMailCount(MailData)
    end
  end
  if oldCount < self.MailCount then
    self.Delegate_UpdateMailList:ExecuteIfBind()
  end
end

function s_CSM_MUI_MailUI:UpdateNoRcvAttachmentMailCount(MailData)
  if not MailData then
    return
  end
  local mailId = MailData.mail_id
  if not mailId then
    return
  end
  self.NoRcvAttachMailMap = self.NoRcvAttachMailMap or {}
  self.NoRcvAttachmentMailCount = self.NoRcvAttachmentMailCount or 0
  if self.bHasNoRcvAttachment == nil then
    self.bHasNoRcvAttachment = false
  end
  local hasItems = nil ~= MailData.items and nil ~= next(MailData.items)
  local isNoRcvAttach = hasItems and not MailData.has_rcv_attach
  if isNoRcvAttach then
    if not self.NoRcvAttachMailMap[mailId] then
      self.NoRcvAttachMailMap[mailId] = true
      self.NoRcvAttachmentMailCount = self.NoRcvAttachmentMailCount + 1
    end
  elseif self.NoRcvAttachMailMap[mailId] then
    self.NoRcvAttachMailMap[mailId] = nil
    self.NoRcvAttachmentMailCount = self.NoRcvAttachmentMailCount - 1
  end
  _SP.Logger.Log(string.format("s_CSM_MUI_MailUI:UpdateNoRcvAttachmentMailCount NoRcvAttachmentMailCount:%s", self.NoRcvAttachmentMailCount))
  local bNew = self.NoRcvAttachmentMailCount > 0
  if bNew ~= self.bHasNoRcvAttachment then
    self.bHasNoRcvAttachment = bNew
    local MailMainPanel = self.ViewModel:GetWidgetLuaObject("UMG_Mail_Main_Panel")
    if MailMainPanel then
      MailMainPanel:OnUpdateNoRcvAttachmentMailCount(self.bHasNoRcvAttachment)
    end
  end
end

function s_CSM_MUI_MailUI:GetIsNoRcvAttachmentMail()
  return self.bHasNoRcvAttachment
end

return s_CSM_MUI_MailUI
