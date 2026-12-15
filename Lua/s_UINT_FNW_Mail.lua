local s_UINT_FNW_Mail = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_UINT_FNW_Mail:OnConstruct()
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_MAIL_GET_LIST.cmd, self, self.FakeResponse_GetList)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_MAIL_RECV_ATTACHMENTS.cmd, self, self.FakeResponse_RecvAttachments)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_MAIL_DEL.cmd, self, self.FakeResponse_Delete)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_MAIL_DEL_ALL_READED.cmd, self, self.FakeResponse_DeleteAllReaded)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_MAIL_RECV_ALL_ATTACHMENTS.cmd, self, self.FakeResponse_RecvAllAttachments)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_MAIL_READ.cmd, self, self.FakeResponse_Read)
  self.ParentSubModule:RegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_MAIL_GET_LIST.cmd, _SP.MsgInfo.MsgType.SC_MAIL_GET_LIST.cmd)
  self.ParentSubModule:RegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_MAIL_READ.cmd, _SP.MsgInfo.MsgType.SC_MAIL_READ.cmd)
  self.ParentSubModule:RegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_MAIL_RECV_ATTACHMENTS.cmd, _SP.MsgInfo.MsgType.SC_MAIL_RECV_ATTACHMENTS.cmd)
  self.ParentSubModule:RegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_MAIL_DEL.cmd, _SP.MsgInfo.MsgType.SC_MAIL_DEL.cmd)
  self.ParentSubModule:RegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_MAIL_DEL_ALL_READED.cmd, _SP.MsgInfo.MsgType.SC_MAIL_DEL_ALL_READED.cmd)
  self.ParentSubModule:RegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_MAIL_RECV_ALL_ATTACHMENTS.cmd, _SP.MsgInfo.MsgType.SC_MAIL_RECV_ALL_ATTACHMENTS.cmd)
end

function s_UINT_FNW_Mail:OnInitialize()
  self.PreciousAwardFNW = self.ParentSubModule:GetSubModuleSystem("PreciousAward")
  if self.PreciousAwardFNW == nil then
    _SP.Logger.LogError("s_UINT_FNW_Mail:OnInitialize PreciousAward FNW not found")
  end
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if nil ~= PlayerDetailDataModule then
    self.ItemTableReader = self.ParentSubModule:GetOtherSubModule("ItemTableReader")
  end
  self._MailList = {}
  self._NextMailId = 1
  self._bSentFirstGetList = false
  local P_TemplateMailTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_TemplateMailTable)
  if nil == P_TemplateMailTable then
    _SP.Logger.LogCfgError("P_TemplateMailTable", nil, nil, "s_UINT_FNW_Mail:OnInitialize P_TemplateMailTable not found")
    return
  end
  local CurrentTime = _SP.GameTimeClockSystem:GetCurrentTimeInZone()
  for _, row in pairs(P_TemplateMailTable) do
    local mailData = {
      mail_id = self._NextMailId,
      type = 2,
      template_id = row.ID,
      time = CurrentTime,
      expire_time = CurrentTime + 31536000,
      open = false,
      has_rcv_attach = false,
      important = false,
      items = self:_BuildMockMailItems(self._NextMailId),
      contents = {},
      template_content_params = {}
    }
    self._MailList[#self._MailList + 1] = mailData
    self._NextMailId = self._NextMailId + 1
  end
end

function s_UINT_FNW_Mail:OnUnInitialize()
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_MAIL_GET_LIST.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_MAIL_RECV_ATTACHMENTS.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_MAIL_DEL.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_MAIL_DEL_ALL_READED.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_MAIL_RECV_ALL_ATTACHMENTS.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_MAIL_READ.cmd)
  self.ParentSubModule:UnRegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_MAIL_GET_LIST.cmd)
  self.ParentSubModule:UnRegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_MAIL_READ.cmd)
  self.ParentSubModule:UnRegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_MAIL_RECV_ATTACHMENTS.cmd)
  self.ParentSubModule:UnRegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_MAIL_DEL.cmd)
  self.ParentSubModule:UnRegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_MAIL_DEL_ALL_READED.cmd)
  self.ParentSubModule:UnRegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_MAIL_RECV_ALL_ATTACHMENTS.cmd)
end

function s_UINT_FNW_Mail:FakeResponse_GetList(lua_obj, callback, body)
  _SP.Logger.Log("s_UINT_FNW_Mail:FakeResponse_GetList")
  local mails = self._MailList
  if self._bSentFirstGetList then
    mails = {}
  end
  self._bSentFirstGetList = true
  local msg = {
    from_mail_id = body and body.from_mail_id or 0,
    count = body and body.count or -1,
    mails = mails
  }
  self.ParentSubModule:Call(lua_obj, callback, msg)
end

function s_UINT_FNW_Mail:FakeResponse_Read(lua_obj, callback, body)
  _SP.Logger.Log("s_UINT_FNW_Mail:FakeResponse_Read")
  if nil == body or type(body.mail_id) ~= "number" then
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  local TargetMail = self:_FindMailById(body.mail_id)
  if nil == TargetMail then
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  TargetMail.open = true
  self.ParentSubModule:Call(lua_obj, callback, {
    result = 0,
    mail_id = body.mail_id
  })
end

function s_UINT_FNW_Mail:FakeResponse_RecvAttachments(lua_obj, callback, body)
  _SP.Logger.Log("s_UINT_FNW_Mail:FakeResponse_RecvAttachments")
  if nil == body or type(body.mail_id) ~= "number" then
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  local TargetMail = self:_FindMailById(body.mail_id)
  if nil == TargetMail then
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  if TargetMail.has_rcv_attach == true then
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback, _SP.MsgEnum.EnmTextCode.ENM_TEXT_MAIL_ATTACHMENT_ALREADY_RECV)
    return
  end
  if nil ~= self.PreciousAwardFNW and nil ~= TargetMail.items and #TargetMail.items > 0 then
    local awardItems, highValueItems = self:_BuildAwardItems(TargetMail.items)
    if #awardItems > 0 then
      local reason = _SP.MsgEnum.EnmItemReason.ENM_ITEM_CHANGE_MAIL
      if #highValueItems > 0 then
        self.PreciousAwardFNW:NotifyPreciousAward(highValueItems, reason)
      end
      self.PreciousAwardFNW:NotifyDefaultAward({
        result = 0,
        items = awardItems,
        type = _SP.MsgEnum.EnmAwardShowType.ENM_AST_SCREEN,
        source = reason
      }, reason)
    end
  end
  TargetMail.open = true
  TargetMail.has_rcv_attach = true
  self.ParentSubModule:Call(lua_obj, callback, {
    result = 0,
    mail_id = body.mail_id
  })
end

function s_UINT_FNW_Mail:FakeResponse_RecvAllAttachments(lua_obj, callback, body)
  _SP.Logger.Log("s_UINT_FNW_Mail:FakeResponse_RecvAllAttachments")
  local RecvedMailIds = {}
  local PendingItems = {}
  for _, mail in ipairs(self._MailList) do
    if mail.has_rcv_attach == false and mail.items ~= nil and #mail.items > 0 then
      RecvedMailIds[#RecvedMailIds + 1] = mail.mail_id
      for _, item in ipairs(mail.items) do
        PendingItems[#PendingItems + 1] = item
      end
      mail.open = true
      mail.has_rcv_attach = true
    end
  end
  if nil ~= self.PreciousAwardFNW and #PendingItems > 0 then
    local awardItems, highValueItems = self:_BuildAwardItems(PendingItems)
    if #awardItems > 0 then
      local reason = _SP.MsgEnum.EnmItemReason.ENM_ITEM_CHANGE_MAIL
      if #highValueItems > 0 then
        self.PreciousAwardFNW:NotifyPreciousAward(highValueItems, reason)
      end
      self.PreciousAwardFNW:NotifyDefaultAward({
        result = 0,
        items = awardItems,
        type = _SP.MsgEnum.EnmAwardShowType.ENM_AST_SCREEN,
        source = reason
      }, reason)
    end
  end
  self.ParentSubModule:Call(lua_obj, callback, {result = 0, mail_ids = RecvedMailIds})
end

function s_UINT_FNW_Mail:FakeResponse_Delete(lua_obj, callback, body)
  _SP.Logger.Log("s_UINT_FNW_Mail:FakeResponse_Delete")
  if nil == body or type(body.mail_id) ~= "number" then
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  for i = #self._MailList, 1, -1 do
    if self._MailList[i].mail_id == body.mail_id then
      table.remove(self._MailList, i)
      break
    end
  end
  self.ParentSubModule:Call(lua_obj, callback, {
    result = 0,
    mail_id = body.mail_id
  })
end

function s_UINT_FNW_Mail:FakeResponse_DeleteAllReaded(lua_obj, callback, body)
  _SP.Logger.Log("s_UINT_FNW_Mail:FakeResponse_DeleteAllReaded")
  for i = #self._MailList, 1, -1 do
    local mail = self._MailList[i]
    if mail.open == true and mail.important == false and (true == mail.has_rcv_attach or mail.items == nil or 0 == #mail.items) then
      table.remove(self._MailList, i)
    end
  end
  self.ParentSubModule:Call(lua_obj, callback, {result = 0})
end

function s_UINT_FNW_Mail:_FindMailById(mail_id)
  for _, mail in ipairs(self._MailList) do
    if mail.mail_id == mail_id then
      return mail
    end
  end
  return nil
end

function s_UINT_FNW_Mail:_BuildMockMailItems(mail_id)
  local items = {
    {item_id = 21100001, count = 1},
    {item_id = 21100002, count = 5}
  }
  local bucket = mail_id % 4
  if 1 == bucket then
    items[#items + 1] = {item_id = 11051505, count = 1}
  elseif 2 == bucket then
    items[#items + 1] = {item_id = 12056001, count = 1}
  end
  return items
end

function s_UINT_FNW_Mail:_BuildAwardItems(mailItems)
  local awardItems = {}
  local highValueItems = {}
  if self.PreciousAwardFNW == nil then
    return awardItems, highValueItems
  end
  local ItemType = _SP.DataManager.DataEnumTypeConfig.ItemType
  local ItemRare = _SP.DataManager.DataEnumTypeConfig.ItemRare
  for _, item in ipairs(mailItems) do
    local award = self.PreciousAwardFNW:BuildPreciousAward(item.item_id, false, {}, {})
    awardItems[#awardItems + 1] = award
    local itemCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ItemTable, item.item_id)
    local itemTypeValue = self.ItemTableReader and self.ItemTableReader:GetItemTypeByItemID(item.item_id) or 0
    if nil ~= itemCfg then
      if itemTypeValue == ItemType.CharacterCard then
        highValueItems[#highValueItems + 1] = award
      elseif itemTypeValue == ItemType.Motive and nil ~= itemCfg.Rare and itemCfg.Rare >= ItemRare.Purple then
        highValueItems[#highValueItems + 1] = award
      end
    end
  end
  return awardItems, highValueItems
end

return s_UINT_FNW_Mail
