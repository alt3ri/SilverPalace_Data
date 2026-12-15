local s_CSM_L_LetterData = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local ProtoCommMacroEnum = require("Global.GlobalSystem.NetWorkManager.ProtoCommMacroEnum")
local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")

function s_CSM_L_LetterData:OnConstruct()
  self.OnLetterReadDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnLetterReplyDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnLetterGetRewardDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnLetterRecvDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnLetterGetAllDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnLetterAllReadDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.WaitInitNetDataHandle = nil
  self.LetterGetRewardEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_LETTER_GET_REWARD_RSP.cmd, self, self._OnLetterGetReward)
  self.LetterReadEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_LETTER_READ_RSP.cmd, self, self._OnLetterRead)
  self.LetterReplyEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_LETTER_REPLY_RSP.cmd, self, self._OnLetterReply)
  self.LetterAllEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_LETTER_ALL_RSP.cmd, self, self._OnGetLetterAll)
  self.LetterNotifyEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_LETTER_RECV_NTF.cmd, self, self._OnLetterNotify)
  self.LetterMarkPageOpenedID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_LETTER_MARK_PAGE_OPENED_RSP.cmd, self, self._OnLetterMarkPageOpened)
  if _SP.NetWork:IsNetMode() then
    self.IsDisConnected = false
    self.NetHandler_NetDisConnected = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.DisConnected, self, self._OnDisConnected)
    self.NetHandler_NetEstablished = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self._OnEstablished)
  end
  self.bLetterOpened = false
  self.LetterDataByLetterId = {}
  self.LetterUIInfoByLetterId = {}
  self.DelayedLetterUIInfoByLetterId = {}
  self.DelayedLetterDataByLetterId = {}
  self.LetterReplyOptionDataByOptionId = {}
  self.LetterReplyOptionIdListByTemplateId = {}
  self.LetterReplayTypeByTemplateId = {}
  self.LetterIdListByGroup = {}
  self.LetterIdListByCategory = {}
  self.UnreadLetterIdMap = {}
  self.LetterDelayTimerBind = {}
end

function s_CSM_L_LetterData:OnInitialize()
end

function s_CSM_L_LetterData:OnUnInitialize()
  _SP.NetWork:UnRegisterNetHandler(self.LetterGetRewardEventID)
  _SP.NetWork:UnRegisterNetHandler(self.LetterAllEventID)
  _SP.NetWork:UnRegisterNetHandler(self.LetterNotifyEventID)
  _SP.NetWork:UnRegisterNetHandler(self.LetterReadEventID)
  _SP.NetWork:UnRegisterNetHandler(self.LetterReplyEventID)
  _SP.NetWork:UnRegisterNetHandler(self.LetterMarkPageOpenedID)
  if _SP.NetWork:IsNetMode() then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandler_NetDisConnected)
    _SP.NetWork:UnRegisterNetHandler(self.NetHandler_NetEstablished)
  end
  if self.WaitInitNetDataHandle ~= nil then
    self.WaitInitNetDataHandle:OnWaitingOver()
    self.WaitInitNetDataHandle = nil
  end
  self.OnLetterRecvDelegate:RemoveAll()
  self.OnLetterReadDelegate:RemoveAll()
  self.OnLetterReplyDelegate:RemoveAll()
  self.OnLetterGetRewardDelegate:RemoveAll()
  self.OnLetterAllReadDelegate:RemoveAll()
  self.OnLetterGetAllDelegate:RemoveAll()
end

function s_CSM_L_LetterData:OnInitializeNetworkData(WaitingList)
  self:InitLetterReplyOption()
  if _SP.NetWork:IsNetMode() then
    if not _SP.SystemFunctionController:IsSystemFunctionUnlock(_SP.SystemFunctionController.Config.SystemFunctionType.LetterUI) then
      _SP.Logger.Log("s_CSM_L_LetterData:OnInitializeNetworkData LetterUI system function is lock, skip request letter all")
      return
    end
    self.WaitInitNetDataHandle = WaitingList:RegisterWaitingList("WaitLetterAllMsg")
    self:_RequestLetterAll()
  else
    local FakeNetWork = self:GetOtherSubModule("FakeNetWork")
    if FakeNetWork then
      self:_RequestLetterAll()
    end
  end
end

function s_CSM_L_LetterData:OnCoreTick(DeltaTime)
  for _, Timer in pairs(self.LetterDelayTimerBind) do
    Timer:TickEvent(DeltaTime)
  end
end

function s_CSM_L_LetterData:DoesLetterDelayTimerNeedTick()
  return self.bNeedTickLetterDelay or false
end

function s_CSM_L_LetterData:CreateLetterDataFromTableConfig(LetterId)
  local LetterInfoTableRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_Letters, LetterId)
  if LetterInfoTableRow then
    local NewLetterData = {
      LetterId = LetterId,
      State = ProtoCommMacroEnum.EnmLetterState.ENM_LETTER_STATE_NONE,
      RecvTime = 0,
      ReadTime = 0,
      ReplyTime = 0,
      RepliedOptionId = 0,
      bRewarded = false,
      DelayTime = LetterInfoTableRow.Delay or 0,
      Rewards = {},
      CommittedItems = {},
      bNeedWaitDelay = false,
      ReplyTemplateId = LetterInfoTableRow.ReplyTemp or -1,
      bNeedReply = LetterInfoTableRow.ReplyTemp and LetterInfoTableRow.ReplyTemp > 0 or false,
      LetterTriggerType = LetterInfoTableRow.Event,
      LetterTriggerParam = LetterInfoTableRow.TriggerIntArgs or {}
    }
    if LetterInfoTableRow.Reward then
      for i = 1, #LetterInfoTableRow.Reward do
        local ItemCountSplitArray = _SP.SPUtil.split(LetterInfoTableRow.Reward[i], "=")
        NewLetterData.Rewards[i] = {}
        NewLetterData.Rewards[i].item_id = tonumber(ItemCountSplitArray[1])
        NewLetterData.Rewards[i].count = tonumber(ItemCountSplitArray[2])
      end
    end
    self.LetterDataByLetterId[LetterId] = NewLetterData
    local LetterUIInfoTableRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_Letter_Info, LetterId)
    if LetterUIInfoTableRow then
      local NewLetterUIInfo = {}
      NewLetterUIInfo.LetterId = LetterId
      NewLetterUIInfo.ReplyOptionType = self.LetterReplayTypeByTemplateId[NewLetterData.ReplyTemplateId] or -1
      NewLetterUIInfo.LetterOpenType = LetterUIInfoTableRow.OpenType
      NewLetterUIInfo.GroupId = LetterUIInfoTableRow.GroupId or 0
      NewLetterUIInfo.Category = LetterUIInfoTableRow.Category
      NewLetterUIInfo.SenderName = LetterUIInfoTableRow.SenderName
      NewLetterUIInfo.SenderIcon = LetterUIInfoTableRow.SenderIcon
      NewLetterUIInfo.ReceiverName = LetterUIInfoTableRow.ReceiverName
      NewLetterUIInfo.ReplyRecieverName = LetterUIInfoTableRow.ReplyRecieverName
      NewLetterUIInfo.Content = LetterUIInfoTableRow.Content
      NewLetterUIInfo.Title = LetterUIInfoTableRow.Title
      self.LetterUIInfoByLetterId[LetterId] = NewLetterUIInfo
      if LetterUIInfoTableRow.GroupId then
        self.LetterIdListByGroup[LetterUIInfoTableRow.GroupId] = self.LetterIdListByGroup[LetterUIInfoTableRow.GroupId] or {}
        self.LetterIdListByGroup[LetterUIInfoTableRow.GroupId][LetterId] = LetterId
      end
      self.LetterIdListByCategory[LetterUIInfoTableRow.Category] = self.LetterIdListByCategory[LetterUIInfoTableRow.Category] or {}
      self.LetterIdListByCategory[LetterUIInfoTableRow.Category][LetterId] = LetterId
    else
      _SP.Logger.LogWarn("s_CSM_L_LetterData:CreateLetterDataFromTableConfig LetterUIInfoTableRow is nil LetterId: %d", LetterId)
    end
  else
    _SP.Logger.LogWarn("s_CSM_L_LetterData:CreateLetterDataFromTableConfig LetterInfoTableRow is nil LetterId: %d", LetterId)
  end
end

function s_CSM_L_LetterData:_RequestLetterAll()
  _SP.Logger.Log("s_CSM_L_LetterData: _RequestLetterAll")
  local reqBody = {}
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_LETTER_ALL_REQ, reqBody, false)
end

function s_CSM_L_LetterData:_OnGetLetterAll(msg)
  if 0 ~= msg.result then
    if self.WaitInitNetDataHandle ~= nil then
      self.WaitInitNetDataHandle:OnWaitingOver()
      self.WaitInitNetDataHandle = nil
    end
    _SP.Logger.LogWarn("s_CSM_L_LetterData: _OnGetLetterAll failed, result: %d", msg.result)
    self.OnLetterGetAllDelegate:Broadcast(false)
    return
  end
  _SP.Logger.Log("s_CSM_L_LetterData: _OnGetLetterAll")
  self.bLetterOpened = msg.has_opened_page or false
  for i = 1, #msg.letter_datas do
    local LetterMsgData = msg.letter_datas[i]
    if not self.LetterDataByLetterId[LetterMsgData.id] then
      self:CreateLetterDataFromTableConfig(LetterMsgData.id)
    end
    local LetterData = self.LetterDataByLetterId[LetterMsgData.id]
    if LetterData then
      LetterData.State = LetterMsgData.state
      LetterData.ReadTime = LetterMsgData.read_time
      LetterData.RecvTime = LetterMsgData.recv_time
      LetterData.ReplyTime = LetterMsgData.reply_time
      LetterData.RepliedOptionId = LetterMsgData.option_id
      for i = 1, #LetterMsgData.commit_items do
        local ItemId = LetterMsgData.commit_items[i].item_id
        local Count = LetterMsgData.commit_items[i].count
        LetterData.CommittedItems[i] = {item_id = ItemId, count = Count}
      end
      LetterData.bRewarded = LetterMsgData.is_rewarded
      local bLetterNeedDelay = false
      if LetterData.DelayTime > 0 then
        local DelayTime = LetterData.RecvTime + LetterData.DelayTime - _SP.GameTimeClockSystem:GetCurrentTimeInSeconds()
        if DelayTime > 0 then
          bLetterNeedDelay = true
          self:_AddLetterRecvDelay(LetterMsgData.id, DelayTime)
        end
      end
      if not bLetterNeedDelay and LetterData.State == ProtoCommMacroEnum.EnmLetterState.ENM_LETTER_STATE_UNREAD then
        self.UnreadLetterIdMap[LetterMsgData.id] = true
      end
    end
  end
  if self.WaitInitNetDataHandle ~= nil then
    self.WaitInitNetDataHandle:OnWaitingOver()
    self.WaitInitNetDataHandle = nil
  end
  self.OnLetterGetAllDelegate:Broadcast(true)
end

function s_CSM_L_LetterData:RequestLetterRead(LetterId)
  _SP.Logger.LogWithGFrameNumber("s_CSM_L_LetterData: RequestLetterRead")
  if not self.LetterDataByLetterId[LetterId] then
    _SP.Logger.LogWarn("s_CSM_L_LetterData:RequestLetterRead LetterData not exist. LetterId: %d", LetterId)
    return
  end
  if self.LetterDataByLetterId[LetterId].State ~= ProtoCommMacroEnum.EnmLetterState.ENM_LETTER_STATE_UNREAD then
    _SP.Logger.LogWarn("s_CSM_L_LetterData:RequestLetterRead LetterState is not UnRead. LetterId: %d, State: %d", LetterId, self.LetterDataByLetterId[LetterId].State)
  end
  local reqBody = {letter_id = LetterId}
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_LETTER_READ_REQ, reqBody, false)
end

function s_CSM_L_LetterData:_OnLetterRead(msg)
  if 0 ~= msg.result then
    self:PrintMsgErrorCode("s_CSM_L_LetterData: _OnLetterRead", msg.result)
    return
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_L_LetterData: _OnLetterRead")
  if not self.LetterDataByLetterId[msg.letter_id] then
    _SP.Logger.LogWarn("s_CSM_L_LetterData:_OnLetterRead LetterData not exist. LetterId: %d", msg.letter_id)
    return
  end
  self.LetterDataByLetterId[msg.letter_id].State = ProtoCommMacroEnum.EnmLetterState.ENM_LETTER_STATE_READ
  self.UnreadLetterIdMap[msg.letter_id] = nil
  if not next(self.UnreadLetterIdMap) then
    self.OnLetterAllReadDelegate:Broadcast()
  end
  self.OnLetterReadDelegate:Broadcast(msg.letter_id)
end

function s_CSM_L_LetterData:RequestLetterMarkPageOpened()
  _SP.Logger.LogWithGFrameNumber("s_CSM_L_LetterData: RequestLetterMarkPageOpened")
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_LETTER_MARK_PAGE_OPENED_REQ, {}, false)
end

function s_CSM_L_LetterData:_OnLetterMarkPageOpened(msg)
  if 0 ~= msg.result then
    self:PrintMsgErrorCode("s_CSM_L_LetterData: _OnLetterMarkPageOpened", msg.result)
    return
  end
  self.bLetterOpened = true
end

function s_CSM_L_LetterData:_OnLetterNotify(msg)
  _SP.Logger.LogWithGFrameNumber("s_CSM_L_LetterData: _OnLetterNotify LetterId: %d", msg.letter_data.id)
  local LetterMsgData = msg.letter_data
  if not self.LetterDataByLetterId[LetterMsgData.id] then
    self:CreateLetterDataFromTableConfig(LetterMsgData.id)
  end
  local LetterData = self.LetterDataByLetterId[LetterMsgData.id]
  if not LetterData then
    _SP.Logger.LogWarn("s_CSM_L_LetterData: _OnLetterNotify LetterData not exist. LetterId: %d", LetterMsgData.id)
    return
  end
  LetterData.State = LetterMsgData.state
  LetterData.ReadTime = LetterMsgData.read_time
  LetterData.RecvTime = LetterMsgData.recv_time
  LetterData.ReplyTime = LetterMsgData.reply_time
  LetterData.RepliedOptionId = LetterMsgData.option_id
  for i = 1, #LetterMsgData.commit_items do
    local ItemId = LetterMsgData.commit_items[i].item_id
    local Count = LetterMsgData.commit_items[i].count
    LetterData.CommittedItems[i] = {item_id = ItemId, count = Count}
  end
  LetterData.bRewarded = LetterMsgData.is_rewarded
  if LetterData.DelayTime > 0 then
    local DelayTime = LetterData.RecvTime + LetterData.DelayTime - _SP.GameTimeClockSystem:GetCurrentTimeInSeconds()
    if DelayTime > 0 then
      self:_AddLetterRecvDelay(LetterMsgData.id, DelayTime)
      return
    end
  end
  if LetterData.State == ProtoCommMacroEnum.EnmLetterState.ENM_LETTER_STATE_UNREAD then
    self.UnreadLetterIdMap[LetterMsgData.id] = true
  end
  self.OnLetterRecvDelegate:Broadcast(LetterMsgData.id)
end

function s_CSM_L_LetterData:RequestLetterReply(LetterId, ReplyOptionId, ItemIdCount)
  _SP.Logger.LogWithGFrameNumber("s_CSM_L_LetterData: RequestLetterReply")
  if not self.LetterDataByLetterId[LetterId] then
    _SP.Logger.LogWarn("s_CSM_L_LetterData:RequestLetterReply LetterData not exist. LetterId: %d", LetterId)
    return
  end
  if not self.LetterReplyOptionDataByOptionId[ReplyOptionId] then
    _SP.Logger.LogWarn("s_CSM_L_LetterData:RequestLetterReply LetterReplyOptionData not exist. ReplyOptionId: %d", ReplyOptionId)
    return
  end
  if self.LetterDataByLetterId[LetterId].State ~= ProtoCommMacroEnum.EnmLetterState.ENM_LETTER_STATE_READ then
    _SP.Logger.LogWarn("s_CSM_L_LetterData:RequestLetterReply LetterState is not Read. LetterId: %d, State: %d", LetterId, self.LetterDataByLetterId[LetterId].State)
  end
  if self.LetterReplyOptionDataByOptionId[ReplyOptionId].ReplyOptionType == _SP.DataManager.DataEnumTypeConfig.LetterOptionType.Item then
    local NeedCommitItems = self.LetterReplyOptionDataByOptionId[ReplyOptionId].CommitItem
    for i = 1, #ItemIdCount do
      local ItemId = ItemIdCount[i].item_id
      local ItemCount = ItemIdCount[i].count
      if NeedCommitItems[ItemId] then
        NeedCommitItems[ItemId] = NeedCommitItems[ItemId] - ItemCount
        if NeedCommitItems[ItemId] <= 0 then
          NeedCommitItems[ItemId] = nil
        end
      end
    end
    if next(NeedCommitItems) then
      _SP.Logger.LogWarn("s_CSM_L_LetterData:RequestLetterReply NeedCommitItems not enough. LetterId: %d, ReplyOptionId: %d", LetterId, ReplyOptionId)
      return
    end
    local reqBody = {
      letter_id = LetterId,
      option_id = ReplyOptionId,
      commit_items = ItemIdCount
    }
    _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_LETTER_REPLY_REQ, reqBody, false)
  elseif self.LetterReplyOptionDataByOptionId[ReplyOptionId].ReplyOptionType == _SP.DataManager.DataEnumTypeConfig.LetterOptionType.AffinityItem then
    local reqBody = {
      letter_id = LetterId,
      option_id = ReplyOptionId,
      commit_items = ItemIdCount
    }
    _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_LETTER_REPLY_REQ, reqBody, false)
  elseif self.LetterReplyOptionDataByOptionId[ReplyOptionId].ReplyOptionType == _SP.DataManager.DataEnumTypeConfig.LetterOptionType.Text then
    local reqBody = {
      letter_id = LetterId,
      option_id = ReplyOptionId,
      commit_items = {}
    }
    _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_LETTER_REPLY_REQ, reqBody, false)
  end
end

function s_CSM_L_LetterData:_OnLetterReply(msg)
  if 0 ~= msg.result then
    self:PrintMsgErrorCode("s_CSM_L_LetterData: _OnLetterReply", msg.result)
    return
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_L_LetterData: _OnLetterReply")
  local LetterMsgData = msg.letter_data
  if not self.LetterDataByLetterId[LetterMsgData.id] then
    _SP.Logger.LogWarn("s_CSM_L_LetterData: _OnLetterReply LetterData not exist. LetterId: %d", LetterMsgData.id)
    return
  end
  local LetterData = self.LetterDataByLetterId[LetterMsgData.id]
  LetterData.State = LetterMsgData.state
  LetterData.ReadTime = LetterMsgData.read_time
  LetterData.RecvTime = LetterMsgData.recv_time
  LetterData.ReplyTime = LetterMsgData.reply_time
  LetterData.RepliedOptionId = LetterMsgData.option_id
  LetterData.bRewarded = LetterMsgData.is_rewarded
  for i = 1, #LetterMsgData.commit_items do
    local ItemId = LetterMsgData.commit_items[i].item_id
    local Count = LetterMsgData.commit_items[i].count
    LetterData.CommittedItems[i] = {item_id = ItemId, count = Count}
  end
  self.OnLetterReplyDelegate:Broadcast(LetterMsgData.id)
end

function s_CSM_L_LetterData:RequestLetterGetReward(LetterId)
  _SP.Logger.LogWithGFrameNumber("s_CSM_L_LetterData: RequestLetterGetReward")
  if not self.LetterDataByLetterId[LetterId] then
    _SP.Logger.LogWarn("s_CSM_L_LetterData:RequestLetterGetReward LetterData not exist. LetterId: %d", LetterId)
    return
  end
  local reqBody = {letter_id = LetterId}
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_LETTER_GET_REWARD_REQ, reqBody, false)
end

function s_CSM_L_LetterData:_OnLetterGetReward(msg)
  if 0 ~= msg.result then
    self:PrintMsgErrorCode("s_CSM_L_LetterData: _OnLetterGetReward", msg.result)
    return
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_L_LetterData: _OnLetterGetReward")
  if not self.LetterDataByLetterId[msg.letter_id] then
    _SP.Logger.LogWarn("s_CSM_L_LetterData:_OnLetterGetReward LetterData not exist. LetterId: %d", msg.letter_id)
    return
  end
  local LetterData = self.LetterDataByLetterId[msg.letter_id]
  LetterData.bRewarded = true
  self.OnLetterGetRewardDelegate:Broadcast(msg.letter_id)
end

function s_CSM_L_LetterData:PrintMsgErrorCode(Text, ErrorCode)
  self.ParentSubModule:OnProtocolErrorCode(Text, ErrorCode)
end

function s_CSM_L_LetterData:_OnDisConnected()
  self.IsDisConnected = true
  if self.WaitInitNetDataHandle ~= nil then
    self.WaitInitNetDataHandle:OnWaitingOver()
    self.WaitInitNetDataHandle = nil
  end
end

function s_CSM_L_LetterData:_OnEstablished()
  if self.IsDisConnected then
    _SP.Logger.Log("s_CSM_L_LetterData: _OnEstablished")
    self.IsDisConnected = false
    self:_ResetDisconnectedData()
    self:_RequestLetterAll()
  end
end

function s_CSM_L_LetterData:_ResetDisconnectedData()
  self.LetterDataByLetterId = {}
  self.LetterUIInfoByLetterId = {}
  self.DelayedLetterUIInfoByLetterId = {}
  self.DelayedLetterDataByLetterId = {}
  self.LetterIdListByGroup = {}
  self.LetterIdListByCategory = {}
  self.UnreadLetterIdMap = {}
  self.bNeedTickLetterDelay = false
  for _, Timer in pairs(self.LetterDelayTimerBind) do
    Timer:UnBind()
    Timer:Reset()
  end
end

function s_CSM_L_LetterData:RegisterOnLetterGetAllDelegate(luaobject, callback, ...)
  return self.OnLetterGetAllDelegate:Register(luaobject, callback, ...)
end

function s_CSM_L_LetterData:UnRegisterOnLetterGetAllDelegate(bindId)
  return self.OnLetterGetAllDelegate:UnRegister(bindId)
end

function s_CSM_L_LetterData:RegisterOnLetterRecvDelegate(luaobject, callback, ...)
  return self.OnLetterRecvDelegate:Register(luaobject, callback, ...)
end

function s_CSM_L_LetterData:UnRegisterOnLetterRecvDelegate(bindId)
  return self.OnLetterRecvDelegate:UnRegister(bindId)
end

function s_CSM_L_LetterData:RegisterOnLetterReadDelegate(luaobject, callback, ...)
  return self.OnLetterReadDelegate:Register(luaobject, callback, ...)
end

function s_CSM_L_LetterData:UnRegisterOnLetterReadDelegate(bindId)
  return self.OnLetterReadDelegate:UnRegister(bindId)
end

function s_CSM_L_LetterData:RegisterOnLetterAllReadDelegate(luaobject, callback, ...)
  return self.OnLetterAllReadDelegate:Register(luaobject, callback, ...)
end

function s_CSM_L_LetterData:UnRegisterOnLetterAllReadDelegate(bindId)
  return self.OnLetterAllReadDelegate:UnRegister(bindId)
end

function s_CSM_L_LetterData:RegisterOnLetterReplyDelegate(luaobject, callback, ...)
  return self.OnLetterReplyDelegate:Register(luaobject, callback, ...)
end

function s_CSM_L_LetterData:UnRegisterOnLetterReplyDelegate(bindId)
  return self.OnLetterReplyDelegate:UnRegister(bindId)
end

function s_CSM_L_LetterData:RegisterOnLetterGetRewardDelegate(luaobject, callback, ...)
  return self.OnLetterGetRewardDelegate:Register(luaobject, callback, ...)
end

function s_CSM_L_LetterData:UnRegisterOnLetterGetRewardDelegate(bindId)
  return self.OnLetterGetRewardDelegate:UnRegister(bindId)
end

function s_CSM_L_LetterData:InitLetterReplyOption()
  local LetterReplyOptionTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_Letter_ReplyContent)
  for _, LetterReplyOptionTableRow in pairs(LetterReplyOptionTable or {}) do
    if not self.LetterReplyOptionIdListByTemplateId[LetterReplyOptionTableRow.TempId] then
      self.LetterReplyOptionIdListByTemplateId[LetterReplyOptionTableRow.TempId] = {}
    end
    local Index = #self.LetterReplyOptionIdListByTemplateId[LetterReplyOptionTableRow.TempId] + 1
    self.LetterReplyOptionIdListByTemplateId[LetterReplyOptionTableRow.TempId][Index] = LetterReplyOptionTableRow.OptionId
    if self.LetterReplayTypeByTemplateId[LetterReplyOptionTableRow.TempId] then
      if self.LetterReplayTypeByTemplateId[LetterReplyOptionTableRow.TempId] ~= LetterReplyOptionTableRow.OptionType then
        _SP.Logger.LogWarn("s_CSM_L_LetterData:InitLetterReplyOption LetterReplyOptionTableRow OptionType is not same for same TempId. TempId: %d", LetterReplyOptionTableRow.TempId)
      end
    else
      self.LetterReplayTypeByTemplateId[LetterReplyOptionTableRow.TempId] = LetterReplyOptionTableRow.OptionType
    end
    local LetterReplyOptionData = {}
    LetterReplyOptionData.ReplyOptionId = LetterReplyOptionTableRow.OptionId
    LetterReplyOptionData.ReplyTemplateId = LetterReplyOptionTableRow.TempId
    LetterReplyOptionData.ReplyOptionType = LetterReplyOptionTableRow.OptionType
    LetterReplyOptionData.CommitItemStr = LetterReplyOptionTableRow.CommitItem
    LetterReplyOptionData.ReplyTriggerEventType = LetterReplyOptionTableRow.Event or -1
    LetterReplyOptionData.ReplyTriggerEventParam = LetterReplyOptionTableRow.TriggerIntArgs or {}
    LetterReplyOptionData.CommitItem = {}
    if LetterReplyOptionTableRow.CommitItem and LetterReplyOptionData.ReplyOptionType == _SP.DataManager.DataEnumTypeConfig.LetterOptionType.Item then
      for i = 1, #LetterReplyOptionData.CommitItemStr do
        local ItemCountSplitArray = _SP.SPUtil.split(LetterReplyOptionData.CommitItemStr[i], "=")
        local ItemId = tonumber(ItemCountSplitArray[1])
        local Count = tonumber(ItemCountSplitArray[2])
        LetterReplyOptionData.CommitItem[ItemId] = Count
      end
    end
    self.LetterReplyOptionDataByOptionId[LetterReplyOptionTableRow.OptionId] = LetterReplyOptionData
  end
end

function s_CSM_L_LetterData:_AddLetterRecvDelay(LetterId, DelayTime)
  local RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  if RedDotUIModule then
    RedDotUIModule:DisableRedDot(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Letter_Item, LetterId)
  end
  local LetterData = self.LetterDataByLetterId[LetterId]
  if not LetterData then
    _SP.Logger.LogWarn("s_CSM_L_LetterData:_AddLetterRecvDelay LetterData not exist. LetterId: %d", LetterId)
    return
  end
  LetterData.bNeedWaitDelay = true
  self.DelayedLetterDataByLetterId[LetterId] = LetterData
  self.LetterDataByLetterId[LetterId] = nil
  if self.LetterUIInfoByLetterId[LetterId] then
    self.DelayedLetterUIInfoByLetterId[LetterId] = self.LetterUIInfoByLetterId[LetterId]
    if self.LetterIdListByGroup[self.LetterUIInfoByLetterId[LetterId].GroupId] then
      self.LetterIdListByGroup[self.LetterUIInfoByLetterId[LetterId].GroupId][LetterId] = nil
    end
    if self.LetterIdListByCategory[self.LetterUIInfoByLetterId[LetterId].Category] then
      self.LetterIdListByCategory[self.LetterUIInfoByLetterId[LetterId].Category][LetterId] = nil
    end
    self.LetterUIInfoByLetterId[LetterId] = nil
  end
  if nil == self.LetterDelayTimerBind[LetterId] then
    local Timer = _SP.DeclarationUtil.LuaTimerEvent()
    self.LetterDelayTimerBind[LetterId] = Timer
  else
    self.LetterDelayTimerBind[LetterId]:UnBind()
    self.LetterDelayTimerBind[LetterId]:Reset()
  end
  self.bNeedTickLetterDelay = true
  self.LetterDelayTimerBind[LetterId]:Bind(self, self._HandleLetterRecvDelay, LetterId)
  self.LetterDelayTimerBind[LetterId]:Start(false, DelayTime)
end

function s_CSM_L_LetterData:_HandleLetterRecvDelay(LetterId)
  self.LetterDelayTimerBind[LetterId]:UnBind()
  self.LetterDelayTimerBind[LetterId] = nil
  if not next(self.LetterDelayTimerBind) then
    self.bNeedTickLetterDelay = false
  end
  local LetterData = self.DelayedLetterDataByLetterId[LetterId]
  if not LetterData then
    _SP.Logger.LogWarn("s_CSM_L_LetterData:_HandleLetterRecvDelay LetterData not exist. LetterId: %d", LetterId)
    return
  end
  LetterData.bNeedWaitDelay = false
  self.LetterDataByLetterId[LetterId] = LetterData
  self.DelayedLetterDataByLetterId[LetterId] = nil
  if LetterData.State == ProtoCommMacroEnum.EnmLetterState.ENM_LETTER_STATE_UNREAD then
    self.UnreadLetterIdMap[LetterId] = true
  end
  if self.DelayedLetterUIInfoByLetterId[LetterId] then
    self.LetterUIInfoByLetterId[LetterId] = self.DelayedLetterUIInfoByLetterId[LetterId]
    self.DelayedLetterUIInfoByLetterId[LetterId] = nil
    if self.LetterUIInfoByLetterId[LetterId].GroupId then
      self.LetterIdListByGroup[self.LetterUIInfoByLetterId[LetterId].GroupId] = self.LetterIdListByGroup[self.LetterUIInfoByLetterId[LetterId].GroupId] or {}
      self.LetterIdListByGroup[self.LetterUIInfoByLetterId[LetterId].GroupId][LetterId] = LetterId
    end
    if self.LetterUIInfoByLetterId[LetterId].Category then
      self.LetterIdListByCategory[self.LetterUIInfoByLetterId[LetterId].Category] = self.LetterIdListByCategory[self.LetterUIInfoByLetterId[LetterId].Category] or {}
      self.LetterIdListByCategory[self.LetterUIInfoByLetterId[LetterId].Category][LetterId] = LetterId
    end
  end
  local RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  if RedDotUIModule then
    RedDotUIModule:RestoreDisabledRedDot(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Letter_Item, LetterId)
  end
  self.OnLetterRecvDelegate:Broadcast(LetterId)
end

function s_CSM_L_LetterData:_UpdateLetterReplyOptionText(ReplyOptionId)
  if not self.LetterReplyOptionDataByOptionId[ReplyOptionId] then
    return
  end
  if self.LetterReplyOptionDataByOptionId[ReplyOptionId].Content then
    return
  end
  local LetterReplyOptionTableRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_Letter_ReplyOption, ReplyOptionId)
  if not LetterReplyOptionTableRow then
    _SP.Logger.LogCfgError("C_Letter_ReplyOption", ReplyOptionId, nil, "s_CSM_L_LetterData:_UpdateLetterReplyOptionText LetterReplyOptionTableRow not exist. ReplyOptionId: %d", ReplyOptionId)
    return
  end
  self.LetterReplyOptionDataByOptionId[ReplyOptionId].Title = LetterReplyOptionTableRow.Title
  self.LetterReplyOptionDataByOptionId[ReplyOptionId].Content = LetterReplyOptionTableRow.Content
end

function s_CSM_L_LetterData:IsAnyValidLetterUnRead()
  for _, LetterData in pairs(self.LetterDataByLetterId) do
    if not LetterData.bNeedWaitDelay and LetterData.State == ProtoCommMacroEnum.EnmLetterState.ENM_LETTER_STATE_UNREAD then
      return true
    end
  end
  return false
end

function s_CSM_L_LetterData:GetLetterReplyOptionListByLetterId(LetterId)
  local LetterData = self.LetterDataByLetterId[LetterId]
  if not LetterData then
    _SP.Logger.LogWarn("s_CSM_L_LetterData:GetLetterReplyOptionListByLetterId LetterData not exist. LetterId: %d", LetterId)
    return nil
  end
  local ReplyOptionIdList = self.LetterReplyOptionIdListByTemplateId[LetterData.ReplyTemplateId]
  if not ReplyOptionIdList or 0 == #ReplyOptionIdList then
    _SP.Logger.LogWarn("s_CSM_L_LetterData:GetLetterReplyOptionListByLetterId ReplyOptionIdList not exist. LetterId: %d", LetterId)
    return nil
  end
  local ResultList = {}
  for _, ReplyOptionId in pairs(ReplyOptionIdList) do
    local LetterReplyOptionData = self:GetLetterReplyOptionDataByOptionId(ReplyOptionId)
    if LetterReplyOptionData then
      ResultList[#ResultList + 1] = LetterReplyOptionData
    end
  end
  return ResultList
end

function s_CSM_L_LetterData:GetLetterReplyOptionDataByOptionId(ReplyOptionId)
  self:_UpdateLetterReplyOptionText(ReplyOptionId)
  return self.LetterReplyOptionDataByOptionId[ReplyOptionId]
end

function s_CSM_L_LetterData:GetSameGroupLetterIdList(LetterId)
  local LetterData = self.LetterUIInfoByLetterId[LetterId]
  if not LetterData then
    _SP.Logger.LogWarn("s_CSM_L_LetterData:GetSameGroupLetterIdList LetterData not exist. LetterId: %d", LetterId)
    return nil
  end
  if not LetterData.GroupId or 0 == LetterData.GroupId then
    return nil
  end
  return self.LetterIdListByGroup[LetterData.GroupId]
end

function s_CSM_L_LetterData:GetLetterIdListByCategory(LetterCategory)
  return self.LetterIdListByCategory[LetterCategory]
end

function s_CSM_L_LetterData:GetLetterDataByLetterId(LetterId)
  return self.LetterDataByLetterId[LetterId]
end

function s_CSM_L_LetterData:GetLetterUIInfoByLetterId(LetterId)
  return self.LetterUIInfoByLetterId[LetterId]
end

function s_CSM_L_LetterData:GetAllLetterIdListByCategory()
  return self.LetterIdListByCategory
end

function s_CSM_L_LetterData:GetLetterUIInfos()
  return self.LetterUIInfoByLetterId
end

function s_CSM_L_LetterData:GetLetterData()
  return self.LetterDataByLetterId
end

return s_CSM_L_LetterData
