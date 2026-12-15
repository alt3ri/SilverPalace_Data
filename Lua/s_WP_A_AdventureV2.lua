local s_WP_A_AdventureV2 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_WP_A_AdventureV2:OnConstruct()
  self.AdventureTbl_P = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WPAdventureTable)
  self.AdvContentTbl_P = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WPAdvContentTable)
  self.AdvDialogTbl_P = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WPAdvDialogTable)
  self.AdvOptionTbl_P = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WPAdvOptionTable)
  self.IsDisConnected = false
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.NetHandler_NetDisConnected = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.DisConnected, self, self.onDisConnected)
  self.NetHandler_NetEstablished = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.onEstablished)
  self.Handler_AdventureInfo = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_WANTED_ADVENTURE_RES.cmd, self, self.OnRecv_AdventureInfo)
  self.Handler_AdventureInfoChange = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_WANTED_ADVENTURE_CHANGE_RES.cmd, self, self.OnRecv_AdventureInfoChange)
  self.WPGameplayModule = self:GetOtherSubModule("WantedPosterGameplay")
  self.GameplayDispatch = self:GetOtherSubModule("GameplaySystemDispatcher")
  if self.GameplayDispatch == nil then
    _SP.Logger.LogError("s_WP_A_AdventureV2:OnConstruct GameplaySystemDispatch Error.")
  end
end

function s_WP_A_AdventureV2:onDisConnected()
  self.IsDisConnected = true
  _SP.Logger.Log("s_WP_A_AdventureV2: net work Disconnected!")
  if self.AdventureUISystem ~= nil then
    _SP.Logger.Log("s_WP_A_AdventureV2:UI Close because net work error.")
    self.AdventureUISystem:OnSystemExit()
    self.AdventureUISystem = nil
  end
end

function s_WP_A_AdventureV2:onEstablished()
  _SP.Logger.Log("s_WP_A_AdventureV2: net work reset!")
  local WantedPosterGameplayModule = self:GetOtherSubModule("WantedPosterGameplay")
  if WantedPosterGameplayModule and WantedPosterGameplayModule:HasSettlementFinished() == true then
    _SP.Logger.Log("s_WP_A_AdventureV2: s_WP_A_AdventureV2:onEstablished: WantedPosterGameplay settlement finished, return.")
    return
  end
  self.IsDisConnected = false
  self:OnInitializeNetworkData()
end

function s_WP_A_AdventureV2:OnInitializeNetworkData()
  self.AdventureInfo = {}
  self.AdventureRecordInfo = {}
  self.CurAdventureID = 0
  self.CurContentID = 0
  self.CurDialogID = 0
  self.AdventureFirstDialog = {}
  self.AdventureUISystem = nil
  for advID, advInfo in pairs(self.AdventureTbl_P) do
    self.AdventureFirstDialog[advID] = advInfo.ContentHeadID
    self:CreateDialogObj(advID)
  end
  self:Req_AdventureInfo()
end

function s_WP_A_AdventureV2:OnInitialize()
end

function s_WP_A_AdventureV2:OnUnInitialize()
  if self.Handler_AdventureInfo then
    _SP.NetWork:UnRegisterNetHandler(self.Handler_AdventureInfo)
    self.Handler_AdventureInfo = nil
  end
  if self.Handler_AdventureInfoChange then
    _SP.NetWork:UnRegisterNetHandler(self.Handler_AdventureInfoChange)
    self.Handler_AdventureInfoChange = nil
  end
  if self.NetHandler_NetDisConnected then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandler_NetDisConnected)
    self.NetHandler_NetDisConnected = nil
  end
  if self.NetHandler_NetEstablished then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandler_NetEstablished)
    self.NetHandler_NetEstablished = nil
  end
  self.AdventureUISystem = nil
  self.AdventureFirstDialog = {}
  self.CurDialogID = 0
  self.CurContentID = 0
  self.CurAdventureID = 0
  self.AdventureInfo = {}
end

function s_WP_A_AdventureV2:ShowAdventure(adventureID)
  if self.IsDisConnected then
    return false
  end
  _SP.Logger.LogWithGFrameNumber(string.format("s_WP_A_AdventureV2:ShowAdventure [%d]", adventureID))
  if not self.AdventureInfo[adventureID] then
    _SP.Logger.LogError("s_WP_A_AdventureV2:ShowAdventure not find %d", adventureID)
    return false
  end
  self.CurAdventureID = adventureID
  if not self.AdventureFirstDialog[adventureID] then
    return false
  end
  self.CurContentID = nil
  self.CurDialogID = nil
  local recordAdv = self.AdventureRecordInfo[adventureID]
  if recordAdv and recordAdv.Record_DialogID > 0 then
    local contentInfo = self.AdvContentTbl_P[recordAdv.Record_ContentID]
    if contentInfo then
      local lastDialogInfo
      if contentInfo.Type == _SP.DataManager.DataEnumTypeConfig.ContentType.Dialog then
        lastDialogInfo = self:GetAdvDialogInfo(recordAdv.Record_DialogID)
      elseif contentInfo.Type == _SP.DataManager.DataEnumTypeConfig.ContentType.Option then
        lastDialogInfo = self:GetAdvDialogInfo(recordAdv.Record_ContentID)
      end
      if nil == lastDialogInfo then
        _SP.Logger.LogError("s_WP_A_AdventureV2:ShowAdventure Record Error.")
        return false
      end
      self.CurContentID = lastDialogInfo:GetContentID()
      self.CurDialogID = lastDialogInfo:GetNextDialogID()
      local nextContentID = lastDialogInfo:GetNextContent()
      if not lastDialogInfo:IsDialog() then
        self.CurContentID = nextContentID
      end
      if lastDialogInfo:IsDialog() and 0 == self.CurDialogID and 0 ~= nextContentID then
        self.CurContentID = nextContentID
        self.CurDialogID = nextContentID
      end
    end
  else
    self.CurContentID = self.AdventureFirstDialog[self.CurAdventureID]
    self.CurDialogID = self:GetFirstDialogID()
  end
  if self.CurContentID == nil then
    _SP.Logger.LogError("s_WP_A_AdventureV2:ShowAdventure Content not find %d", adventureID)
    return false
  end
  _SP.Logger.LogWithGFrameNumber(string.format("s_WP_A_AdventureV2:ShowAdventure Content [%d]", self.CurContentID))
  self.AdventureUISystem = _SP.SystemFunctionController:SwitchMutexGroup("WantedPosterAdventureUI", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic, "AdventureOpen", {}, false)
  self.ParentSubModule.Delegate_AdventureStart:Broadcast(self.CurAdventureID)
end

function s_WP_A_AdventureV2:GetCurAdvDialogList()
  if not self.AdventureInfo[self.CurAdventureID] then
    return nil
  end
  return self.AdventureInfo[self.CurAdventureID]
end

function s_WP_A_AdventureV2:GetAdvDialogInfo(dialogID)
  local curDialogList = self:GetCurAdvDialogList()
  if nil == curDialogList then
    return nil
  end
  return curDialogList[dialogID]
end

function s_WP_A_AdventureV2:MarkAsReadDialog(optionID)
  local curDialog = 0 == self.CurDialogID and self:GetFirstDialogID() or self.CurDialogID
  local dialogInfo = self:GetAdvDialogInfo(curDialog)
  if nil == dialogInfo then
    return 0
  end
  if dialogInfo:IsDialog() then
    if dialogInfo:IsContentLastDialog() then
      self:Req_AdventureChange(dialogInfo.DialogID)
      return 0
    else
      dialogInfo:MarkAsRead()
      self.CurDialogID = dialogInfo:GetNextDialogID()
      return self.CurDialogID
    end
  else
    if dialogInfo:CheckSelectedOption(optionID) then
      self:Req_AdventureChange(optionID)
    end
    return 0
  end
end

function s_WP_A_AdventureV2:CreateDialogObj(adventureID)
  if not self.AdventureInfo[adventureID] then
    self.AdventureInfo[adventureID] = {}
  end
  local curAdvInfo = self.AdventureInfo[adventureID]
  for _, row in pairs(self.AdvContentTbl_P) do
    if adventureID == row.AdventureID then
      if row.Type == _SP.DataManager.DataEnumTypeConfig.ContentType.Dialog then
        local nextDialogID = row.DialogID[1]
        while 0 ~= nextDialogID do
          if nextDialogID > 0 then
            curAdvInfo[nextDialogID] = _SP.MakeClass(self.SubModuleConfig.AdvDialogClassPath).New(self, nextDialogID, row.ID, row.NextDialogID)
            nextDialogID = self.AdvDialogTbl_P[nextDialogID].NextID or 0
          end
        end
      else
        curAdvInfo[row.ID] = _SP.MakeClass(self.SubModuleConfig.AdvOptionClassPath).New(self, row.ID, row.DialogID)
      end
    end
  end
end

function s_WP_A_AdventureV2:GetFirstDialogID()
  local firstContentID = self.AdventureFirstDialog[self.CurAdventureID]
  return self.AdvContentTbl_P[firstContentID].DialogID[1]
end

function s_WP_A_AdventureV2:Req_AdventureInfo()
  if self.IsDisConnected then
    return
  end
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_WANTED_ADVENTURE_REQ, {}, false)
end

function s_WP_A_AdventureV2:Req_AdventureChange(optionID)
  if self.IsDisConnected then
    return
  end
  local msgBody = {
    adventure_id = self.CurAdventureID,
    content_id = self.CurContentID,
    dialog_id = optionID or 0
  }
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_WANTED_ADVENTURE_CHANGE_REQ, msgBody, true)
end

function s_WP_A_AdventureV2:OnRecv_AdventureInfo(msg)
  if 0 ~= msg.result then
    _SP.Logger.LogError("s_WP_A_Adventure:OnRecv_AdventureInfo result = %q", _SP.NetWork:GetErrorMessage(msg.result))
    local Popup = self:GetOtherSubModule("Popup")
    if Popup then
      Popup:ShowErrorCodeToast(msg.result)
    end
    return
  end
  self.AdventureRecordInfo = {}
  for _, adv in pairs(msg.adventures) do
    local contentCfg = self.AdvContentTbl_P[adv.content_id]
    if contentCfg then
      local dialogObj
      if contentCfg.Type == _SP.DataManager.DataEnumTypeConfig.ContentType.Dialog then
        dialogObj = self.AdventureInfo[adv.adventure_id][adv.dialog_id]
      elseif contentCfg.Type == _SP.DataManager.DataEnumTypeConfig.ContentType.Option then
        dialogObj = self.AdventureInfo[adv.adventure_id][adv.content_id]
      end
      if dialogObj then
        dialogObj:MarkAsRead(adv.dialog_id, adv.option_result)
      end
    end
    local temp = {
      Record_AdvID = adv.adventure_id,
      Record_ContentID = adv.content_id,
      Record_DialogID = adv.dialog_id,
      Record_OptionID = adv.dialog_id,
      Record_OptRet = adv.option_result
    }
    self.AdventureRecordInfo[adv.adventure_id] = temp
  end
end

function s_WP_A_AdventureV2:OnRecv_AdventureInfoChange(msg)
  if 0 ~= msg.result then
    _SP.Logger.LogError("s_WP_A_AdventureV2:OnRecv_AdventureInfoChange result = %q", _SP.NetWork:GetErrorMessage(msg.result))
    local Popup = self:GetOtherSubModule("Popup")
    if Popup then
      Popup:ShowErrorCodeToast(msg.result)
    end
    return
  end
  local msgAdvID = msg.adventure.adventure_id
  local msgContentID = msg.adventure.content_id
  local msgOptionID = msg.adventure.dialog_id
  local msgOptionRet = msg.adventure.option_result
  if msgAdvID ~= self.CurAdventureID then
    _SP.Logger.LogError("[Adventure] msgAdvID[" .. msgAdvID .. "] not equal advID[" .. self.CurAdventureID .. "]")
    _SP.Logger.LogError("[Adventure] msgContentID[" .. msgContentID .. "] not equal contentID[" .. self.CurContentID .. "]")
    return
  end
  local temp = {
    Record_AdvID = msgAdvID,
    Record_ContentID = msgContentID,
    Record_OptionID = msgOptionID,
    Record_OptRet = msgOptionRet
  }
  local dialogObj = self.AdventureInfo[self.CurAdventureID][msgOptionID]
  if dialogObj and dialogObj:IsDialog() then
    temp.Record_DialogID = dialogObj:GetDialogID()
    dialogObj:MarkAsRead()
    self.CurContentID = dialogObj:GetNextContent()
    self.CurDialogID = dialogObj:GetNextDialogID()
    if 0 == self.CurDialogID and 0 ~= self.CurContentID then
      self.CurDialogID = self.CurContentID
    end
  end
  dialogObj = self.AdventureInfo[self.CurAdventureID][msgContentID]
  if dialogObj and not dialogObj:IsDialog() then
    temp.Record_DialogID = dialogObj:GetDialogID()
    dialogObj:MarkAsRead(msgOptionID, msgOptionRet)
    self.CurContentID = dialogObj:GetNextContent()
    self.CurDialogID = dialogObj:GetNextDialogID()
  end
  self.AdventureRecordInfo[msg.adventure.adventure_id] = temp
  if 0 == self.CurContentID and 0 == self.CurDialogID then
    self.ParentSubModule.Delegate_AdventureEnd:Broadcast(self.CurAdventureID)
    _SP.SystemFunctionController:SwitchDependentGroup("WantedPosterFullScreenNotice", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic, "Normal", {FullScreenNoticeType = 1, IsEventEnd = true}, false)
    return
  end
  self.ParentSubModule.Delegate_NextAdvContent:Broadcast(self.CurDialogID)
end

function s_WP_A_AdventureV2:DialogAction_Battle(optionID, battleNPCID)
  self.ParentSubModule.Delegate_AdventureEnd:Broadcast()
  if self.WPGameplayModule:StartCommonInteraction(battleNPCID) then
    self.BattleOptionID = optionID
    self.AdvBattleLeaveHandler = self.WPGameplayModule:RegisterStepRoleBattleLeaveEvent(self, self.AdvBattleLeave)
    self.AdvBattleFailHandler = self.WPGameplayModule:RegisterStepBattleFailedEvent(self, self.AdvBattleFail)
    self.BattleDialogHandler = self.GameplayDispatch:RegisterSystemDispatchEndDelegate(self, self.OnGameplayDispatchEnd)
  end
end

function s_WP_A_AdventureV2:AdvBattleLeave()
  if self.AdvBattleLeaveHandler ~= nil then
    self.WPGameplayModule:UnRegisterStepRoleBattleLeaveEvent(self.AdvBattleLeaveHandler)
    self.AdvBattleLeaveHandler = nil
  end
  if nil ~= self.AdvBattleFailHandler then
    self.WPGameplayModule:UnRegisterStepBattleFailedEvent(self.AdvBattleFailHandler)
    self.AdvBattleFailHandler = nil
  end
  if nil ~= self.BattleOptionID then
    if nil ~= self.BattleDialogHandler then
      self.GameplayDispatch:UnRegisterSystemDispatchEndDelegate(self.BattleDialogHandler)
      self.BattleDialogHandler = nil
    end
    self:Req_AdventureChange(self.BattleOptionID)
    self.BattleOptionID = nil
  end
end

function s_WP_A_AdventureV2:AdvBattleFail()
  if self.AdvBattleFailHandler ~= nil then
    self.WPGameplayModule:UnRegisterStepBattleFailedEvent(self.AdvBattleFailHandler)
    self.AdvBattleFailHandler = nil
  end
  self.BattleOptionID = nil
end

function s_WP_A_AdventureV2:OnGameplayDispatchEnd(last_system_function_type, execute_params, deactive_finish_params)
  if last_system_function_type == _SP.SystemFunctionController.Config.SystemFunctionType.Transmit then
    if self.BattleDialogHandler ~= nil then
      self.GameplayDispatch:UnRegisterSystemDispatchEndDelegate(self.BattleDialogHandler)
      self.BattleDialogHandler = nil
    end
    self:ShowAdventure(self.CurAdventureID)
  end
end

return s_WP_A_AdventureV2
