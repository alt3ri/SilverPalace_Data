local s_WP_A_Adventure = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_WP_A_Adventure:OnConstruct()
  self.AdventureTbl_P = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WPAdventureTable)
  self.AdvContentTbl_P = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WPAdvContentTable)
  self.AdvDialogTbl_P = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WPAdvDialogTable)
  self.AdvOptionTbl_P = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WPAdvOptionTable)
end

function s_WP_A_Adventure:OnInitializeNetworkData()
  self.Handler_AdventureInfo = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_WANTED_ADVENTURE_RES.cmd, self, self.OnRecv_AdventureInfo)
  self.Handler_AdventureInfoChange = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_WANTED_ADVENTURE_CHANGE_RES.cmd, self, self.OnRecv_AdventureInfoChange)
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_WANTED_ADVENTURE_REQ, {}, false)
end

function s_WP_A_Adventure:OnInitialize()
  self.CurAdventureID = 0
  self.CurContentID = 0
  self.CurContentType = 0
  self.LastFinishDialogID = 0
  self.CurContentLastDialogID = {}
  self.AdventureRecord = {}
  self.AdventureRecordDialog = {}
end

function s_WP_A_Adventure:OnUnInitialize()
  self.CurAdventureID = 0
  self.CurContentID = 0
  self.CurContentType = 0
  self.LastFinishDialogID = 0
  self.CurContentLastDialogID = {}
  self.AdventureRecord = {}
  self.AdventureRecordDialog = {}
  if self.Handler_AdventureInfo then
    _SP.NetWork:UnRegisterNetHandler(self.Handler_AdventureInfo)
    self.Handler_AdventureInfo = nil
  end
  if self.Handler_AdventureInfoChange then
    _SP.NetWork:UnRegisterNetHandler(self.Handler_AdventureInfoChange)
    self.Handler_AdventureInfoChange = nil
  end
end

function s_WP_A_Adventure:ShowAdventure(adventureID)
  if nil == adventureID then
    return
  end
  self.CurAdventureID = adventureID
  self.CurContentID = 0
  if self.AdventureRecord[adventureID] then
    self.CurContentID = self.AdventureRecord[adventureID].Record_ContentID
  end
  local type, list = self:GetAdventureContent()
  _SP.SystemFunctionController:SwitchMutexGroup("WantedPosterAdventureUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "AdventureOpen", {type = type, DialogList = list}, false)
  self.ParentSubModule.Delegate_AdventureStart:Broadcast(self.CurAdventureID)
end

function s_WP_A_Adventure:GetAdventureRecord()
  local curAdvDialogRecord = self.AdventureRecordDialog[self.CurAdventureID]
  if not curAdvDialogRecord then
    return false
  end
  local record = {}
  for contentID, dialogList in pairs(curAdvDialogRecord) do
    local contentInfo = self.AdvContentTbl_P[contentID]
    if contentInfo then
      if contentInfo.Type == _SP.DataManager.DataEnumTypeConfig.ContentType.Dialog then
        for i = #dialogList, 1, -1 do
          table.insert(record, dialogList[i])
        end
      else
        table.insert(record, dialogList[1])
      end
    end
  end
  local finalRecord = {}
  for i = #record, 1, -1 do
    table.insert(finalRecord, record[i])
  end
  return self.LastFinishDialogID, finalRecord
end

function s_WP_A_Adventure:GetNextContent(curDialogID)
  if nil == curDialogID then
    return false
  end
  local curAdvDialogRecord = self.AdventureRecordDialog[self.CurAdventureID]
  if not curAdvDialogRecord then
    return false
  end
  local curDialogInfoList = curAdvDialogRecord[self.CurContentID]
  if not curDialogInfoList then
    return false
  end
  local DialogInfo
  for _, recordInfo in pairs(curDialogInfoList) do
    if recordInfo.DialogType == _SP.DataManager.DataEnumTypeConfig.ContentType.Dialog then
      if recordInfo.DialogVal.ID == curDialogID then
        DialogInfo = recordInfo
      end
    else
      for _, optionInfo in pairs(recordInfo.DialogVal) do
        if optionInfo.ID == curDialogID then
          DialogInfo = recordInfo
        end
      end
    end
  end
  local contentID = self.CurContentLastDialogID[curDialogID]
  if contentID then
    if contentID ~= self.CurContentID then
      return false
    end
    if DialogInfo and DialogInfo.DialogType == _SP.DataManager.DataEnumTypeConfig.ContentType.Option then
      curAdvDialogRecord[self.CurContentID] = nil
    end
    self:Req_AdventureChange(curDialogID)
  elseif DialogInfo then
    self.LastFinishDialogID = DialogInfo.DialogVal.NextID
  end
  return true
end

function s_WP_A_Adventure:GetAdventureContent()
  local adventureInfo = self.AdventureTbl_P[self.CurAdventureID]
  if not adventureInfo then
    return nil
  end
  if 0 == self.CurContentID or self.CurContentID == nil then
    self.CurContentID = adventureInfo.ContentHeadID
  end
  local contentInfo = self.AdvContentTbl_P[self.CurContentID]
  if not contentInfo then
    return nil
  end
  if not self.AdventureRecordDialog[self.CurAdventureID] then
    self.AdventureRecordDialog[self.CurAdventureID] = {}
  end
  local curAdvDialogRecord = self.AdventureRecordDialog[self.CurAdventureID]
  if not curAdvDialogRecord[self.CurContentID] then
    curAdvDialogRecord[self.CurContentID] = {}
  end
  local curContentDialogRecord = curAdvDialogRecord[self.CurContentID]
  self.CurContentType = contentInfo.Type
  local DialogList = {}
  self.CurContentLastDialogID = {}
  self.LastFinishDialogID = 0
  if self.CurContentType == _SP.DataManager.DataEnumTypeConfig.ContentType.Dialog then
    local dialogID = contentInfo.DialogID[1]
    local lastDialogID = 0
    while 0 ~= dialogID do
      local dialogInfo = self.AdvDialogTbl_P[dialogID]
      if dialogInfo then
        local tempDialog = {
          ID = dialogInfo.ID,
          DialogType = self.CurContentType,
          Speaker = dialogInfo.Speaker,
          SpeakerType = dialogInfo.SpeakerType,
          Content = dialogInfo.Content,
          NextID = dialogInfo.NextID
        }
        table.insert(DialogList, tempDialog)
        table.insert(curContentDialogRecord, {
          DialogType = self.CurContentType,
          DialogVal = tempDialog
        })
        if 0 == self.LastFinishDialogID then
          self.LastFinishDialogID = dialogInfo.ID
        end
      end
      dialogID = dialogInfo.NextID or 0
      lastDialogID = dialogInfo.ID
    end
    self.CurContentLastDialogID[lastDialogID] = self.CurContentID
  elseif self.CurContentType == _SP.DataManager.DataEnumTypeConfig.ContentType.Option then
    local temp = {}
    for _, optID in pairs(contentInfo.DialogID) do
      local optInfo = self.AdvOptionTbl_P[optID]
      if optInfo then
        local tempDialog = {
          ID = optInfo.ID,
          DialogType = self.CurContentType,
          OptionTitle = optInfo.OptionTitle,
          OptionContent = optInfo.OptionContent or -1
        }
        table.insert(DialogList, tempDialog)
        table.insert(temp, tempDialog)
        self.CurContentLastDialogID[optInfo.ID] = self.CurContentID
      end
    end
    table.insert(curContentDialogRecord, {
      DialogType = self.CurContentType,
      DialogVal = temp
    })
  end
  return self.CurContentType, DialogList
end

function s_WP_A_Adventure:Req_AdventureChange(optionID)
  local msgBody = {
    adventure_id = self.CurAdventureID,
    content_id = self.CurContentID,
    dialog_id = optionID or 0
  }
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_WANTED_ADVENTURE_CHANGE_REQ, msgBody, false)
end

function s_WP_A_Adventure:OnRecv_AdventureInfo(msg)
  if 0 ~= msg.result then
    return
  end
  self.AdventureRecord = {}
  for _, advInfo in pairs(msg.adventures) do
    self.AdventureRecord[advInfo.adventure_id] = {
      Record_AdventureID = advInfo.adventure_id,
      Record_ContentID = advInfo.content_id,
      Record_OptionID = advInfo.dialog_id,
      Record_OptionRet = advInfo.option_result
    }
  end
end

function s_WP_A_Adventure:OnRecv_AdventureInfoChange(msg)
  if 0 ~= msg.result then
    _SP.Logger.Log("[Adventure] Adv Change Error[" .. msg.result .. "]")
    return
  end
  local msgAdvID = msg.adventure.adventure_id
  local msgContentID = msg.adventure.content_id
  local msgOptionID = msg.adventure.dialog_id
  local msgOptionRet = msg.adventure.option_result
  if msgAdvID ~= self.CurAdventureID or msgContentID ~= self.CurContentID then
    _SP.Logger.LogError("[Adventure] msgAdvID[" .. msgAdvID .. "] not equal advID[" .. self.CurAdventureID .. "]")
    _SP.Logger.LogError("[Adventure] msgContentID[" .. msgContentID .. "] not equal contentID[" .. self.CurContentID .. "]")
    return
  end
  local adventureInfo = self.AdvContentTbl_P[self.CurContentID]
  if not adventureInfo then
    _SP.Logger.Log("[Adventure] msg AdvContentTbl index[" .. self.CurContentID .. "] not found")
    return
  end
  local newContentID = 0
  if adventureInfo.Type == _SP.DataManager.DataEnumTypeConfig.ContentType.Dialog then
    if adventureInfo.NextDialogID and adventureInfo.NextDialogID[1] then
      newContentID = adventureInfo.NextDialogID[1]
    end
  elseif adventureInfo.Type == _SP.DataManager.DataEnumTypeConfig.ContentType.Option then
    if 0 == msgOptionID then
      _SP.Logger.LogError("[Adventure] msgOptionID [" .. msgOptionID .. "] ")
      return
    end
    local optTblInfo = self.AdvOptionTbl_P[msgOptionID]
    if 0 == msgOptionRet then
      newContentID = optTblInfo.SuccessNextContentID
    else
      newContentID = optTblInfo.FailNextContentID
    end
  end
  if 0 == newContentID or nil == newContentID then
    self.ParentSubModule.Delegate_AdventureEnd:Broadcast(self.CurAdventureID)
    return
  end
  self.CurContentID = newContentID
  local type, list = self:GetAdventureContent()
  self.ParentSubModule.Delegate_NextAdvContent:Broadcast(type, list)
end

return s_WP_A_Adventure
