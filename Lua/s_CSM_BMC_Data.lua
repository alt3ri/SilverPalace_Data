local s_CSM_BMC_Data = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_BMC_Data:OnConstruct()
  self.OnBigMonthCardInfoChangeDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnBigMonthCardPeriodChangeDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnBigMonthCardPeriodTimeChangeDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnBigMonthCardGradeChangeDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnBigMonthCardLevelChangeDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnBigMonthCardExpChangeDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnBigMonthCardOpenChargeUIDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnBigMonthCardLevelAwardStatusChangeDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnBigMonthCardEventExpAwardStatusChangeDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.BigMonthCardPeriodInfoRspHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_BIG_MONTH_CARD_PERIOD_RSP.cmd, self, self.ResBigMonthCardPeriodInfo)
  self.BigMonthCardPeriodInfoNtfHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_BIG_MONTH_CARD_PERIOD_NTF.cmd, self, self.NtfBigMonthCardPeriodInfo)
  self.BigMonthCardInfoRspHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_BIG_MONTH_CARD_DATA_RSP.cmd, self, self.ResBigMonthCardInfo)
  self.BigMonthCardInfoChangeNtfHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_BIG_MONTH_CARD_DATA_NTF.cmd, self, self.NtfBigMonthCardInfo)
  self.BigMonthCardPeriodReloadNtfHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_BIG_MONTH_CARD_RELOAD_NTF.cmd, self, self.NtfBigMonthCardPeriodReload)
  self.BigMonthCardBuyLevelRspHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_BIG_MONTH_CARD_BUY_LEVEL_RSP.cmd, self, self.ResBigMonthCardBuyLevel)
  self.BigMonthCardReceiveAwardRspHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_BIG_MONTH_CARD_CLAIM_AWARD_RSP.cmd, self, self.ResBigMonthCardReceiveAward)
  self.BigMonthCardReceiveEventExpRspHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_BIG_MONTH_CARD_CLAIM_EVENT_EXP_RSP.cmd, self, self.ResBigMonthCardReceiveEventExp)
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.NetEstablishedHandle = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.OnEstablished)
  self.BigMonthCardPeriodInfo = {}
  self.BigMonthCardInfo = {}
  self.BigMonthCardOldInfo = {}
  self.BigMonthCardEventInfo = {}
  self.BigMonthCardLevelData = {}
  self.MonthCardGradeSwitcherHandle = nil
  self.PendingBigMonthCardItemUseGrade = nil
  self.ItemUseFailedRegisterID = nil
end

function s_CSM_BMC_Data:OnInitialize()
  local playerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if nil ~= playerDetailDataModule then
    self.ItemUseFailedRegisterID = playerDetailDataModule:RegisterItemUseFailedEvt(self, self.OnItemUseFailed)
  end
end

function s_CSM_BMC_Data:OnInitializeNetworkData(waitingList)
  if _SP.NetWork:IsNetMode() then
    self.ReqBigMonthCardPeriodInfoWaitingHandle = waitingList:RegisterWaitingList("ReqBigMonthCardPeriodInfo")
  end
  self:ReqBigMonthCardPeriodInfo()
end

function s_CSM_BMC_Data:FinishPeriodInfoWaiting()
  if self.ReqBigMonthCardPeriodInfoWaitingHandle ~= nil then
    self.ReqBigMonthCardPeriodInfoWaitingHandle:OnWaitingOver()
    self.ReqBigMonthCardPeriodInfoWaitingHandle = nil
  end
end

function s_CSM_BMC_Data:OnUnInitialize()
  if self.BigMonthCardPeriodInfoRspHandle ~= nil then
    _SP.NetWork:UnRegisterNetHandler(self.BigMonthCardPeriodInfoRspHandle)
    self.BigMonthCardPeriodInfoRspHandle = nil
  end
  if nil ~= self.BigMonthCardPeriodInfoNtfHandle then
    _SP.NetWork:UnRegisterNetHandler(self.BigMonthCardPeriodInfoNtfHandle)
    self.BigMonthCardPeriodInfoNtfHandle = nil
  end
  if nil ~= self.BigMonthCardInfoRspHandle then
    _SP.NetWork:UnRegisterNetHandler(self.BigMonthCardInfoRspHandle)
    self.BigMonthCardInfoRspHandle = nil
  end
  if nil ~= self.BigMonthCardInfoChangeNtfHandle then
    _SP.NetWork:UnRegisterNetHandler(self.BigMonthCardInfoChangeNtfHandle)
    self.BigMonthCardInfoChangeNtfHandle = nil
  end
  if nil ~= self.BigMonthCardPeriodReloadNtfHandle then
    _SP.NetWork:UnRegisterNetHandler(self.BigMonthCardPeriodReloadNtfHandle)
    self.BigMonthCardPeriodReloadNtfHandle = nil
  end
  if nil ~= self.BigMonthCardBuyLevelRspHandle then
    _SP.NetWork:UnRegisterNetHandler(self.BigMonthCardBuyLevelRspHandle)
    self.BigMonthCardBuyLevelRspHandle = nil
  end
  if nil ~= self.BigMonthCardReceiveAwardRspHandle then
    _SP.NetWork:UnRegisterNetHandler(self.BigMonthCardReceiveAwardRspHandle)
    self.BigMonthCardReceiveAwardRspHandle = nil
  end
  if nil ~= self.BigMonthCardReceiveEventExpRspHandle then
    _SP.NetWork:UnRegisterNetHandler(self.BigMonthCardReceiveEventExpRspHandle)
    self.BigMonthCardReceiveEventExpRspHandle = nil
  end
  if nil ~= self.NetEstablishedHandle then
    _SP.NetWork:UnRegisterNetHandler(self.NetEstablishedHandle)
    self.NetEstablishedHandle = nil
  end
  if nil ~= self.OnBigMonthCardInfoChangeDelegate then
    self.OnBigMonthCardInfoChangeDelegate:RemoveAll()
    self.OnBigMonthCardInfoChangeDelegate = nil
  end
  if nil ~= self.OnBigMonthCardPeriodChangeDelegate then
    self.OnBigMonthCardPeriodChangeDelegate:RemoveAll()
    self.OnBigMonthCardPeriodChangeDelegate = nil
  end
  if nil ~= self.OnBigMonthCardPeriodTimeChangeDelegate then
    self.OnBigMonthCardPeriodTimeChangeDelegate:RemoveAll()
    self.OnBigMonthCardPeriodTimeChangeDelegate = nil
  end
  if nil ~= self.OnBigMonthCardGradeChangeDelegate then
    self.OnBigMonthCardGradeChangeDelegate:RemoveAll()
    self.OnBigMonthCardGradeChangeDelegate = nil
  end
  if nil ~= self.OnBigMonthCardLevelChangeDelegate then
    self.OnBigMonthCardLevelChangeDelegate:RemoveAll()
    self.OnBigMonthCardLevelChangeDelegate = nil
  end
  if nil ~= self.OnBigMonthCardExpChangeDelegate then
    self.OnBigMonthCardExpChangeDelegate:RemoveAll()
    self.OnBigMonthCardExpChangeDelegate = nil
  end
  if nil ~= self.OnBigMonthCardOpenChargeUIDelegate then
    self.OnBigMonthCardOpenChargeUIDelegate:RemoveAll()
    self.OnBigMonthCardOpenChargeUIDelegate = nil
  end
  if nil ~= self.OnBigMonthCardLevelAwardStatusChangeDelegate then
    self.OnBigMonthCardLevelAwardStatusChangeDelegate:RemoveAll()
    self.OnBigMonthCardLevelAwardStatusChangeDelegate = nil
  end
  if nil ~= self.OnBigMonthCardEventExpAwardStatusChangeDelegate then
    self.OnBigMonthCardEventExpAwardStatusChangeDelegate:RemoveAll()
    self.OnBigMonthCardEventExpAwardStatusChangeDelegate = nil
  end
  local playerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if nil ~= playerDetailDataModule and nil ~= self.ItemUseFailedRegisterID then
    playerDetailDataModule:UnRegisterItemUseFailedEvt(self.ItemUseFailedRegisterID)
    self.ItemUseFailedRegisterID = nil
  end
  self.BigMonthCardPeriodInfo = {}
  self.BigMonthCardInfo = {}
  self.BigMonthCardOldInfo = {}
  self.BigMonthCardEventInfo = {}
  self.BigMonthCardLevelData = {}
  self.MonthCardGradeSwitcherHandle = nil
end

function s_CSM_BMC_Data:ReqBigMonthCardPeriodInfo()
  if self.ParentSubModule.SubModuleConfig.FakeNetWorkEnable then
    local period = {
      period_id = 1,
      start_time = 1785528000,
      end_time = 1788105600,
      buy_end_time = 1788098400
    }
    local msg = {result = 0, period = period}
    local response = {
      id = _SP.MsgInfo.MsgType.SC_BIG_MONTH_CARD_PERIOD_RSP.cmd,
      msg = msg
    }
    _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_BIG_MONTH_CARD_PERIOD_REQ, {}, false, true, response)
    return
  end
  if not _SP.NetWork:IsNetMode() then
    self:FinishPeriodInfoWaiting()
    return
  end
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_BIG_MONTH_CARD_PERIOD_REQ, {}, false)
end

function s_CSM_BMC_Data:ResBigMonthCardPeriodInfo(resMsg)
  self:FinishPeriodInfoWaiting()
  if resMsg.result == _SP.MsgEnum.EnmTextCode.ENM_TEXT_BIG_MONTH_CARD_PERIOD_NOT_OPEN then
    _SP.Logger.LogFormat("BigMonthCardInfo ResBigMonthCardPeriodInfo resMsg.result is ENM_TEXT_BIG_MONTH_CARD_PERIOD_NOT_OPEN")
    self:SetBigMonthCardUIModuleDisabled("ENM_TEXT_BIG_MONTH_CARD_PERIOD_NOT_OPEN")
    return
  elseif 0 ~= resMsg.result then
    self:ShowErrorCodeToast(resMsg.result)
    return
  end
  self:SetBigMonthCardPeriodInfo(resMsg.period, true)
end

function s_CSM_BMC_Data:NtfBigMonthCardPeriodInfo(resMsg)
  self:SetBigMonthCardPeriodInfo(resMsg.period, false)
end

function s_CSM_BMC_Data:ResBigMonthCardInfo(resMsg)
  if 0 ~= resMsg.result then
    self:ShowErrorCodeToast(resMsg.result)
    return
  end
  self:SetBigMonthCardInfo(resMsg.data, true)
  self.ParentSubModule:ExeReqBigMonthCardInfoCallBack()
end

function s_CSM_BMC_Data:NtfBigMonthCardInfo(resMsg)
  if not resMsg or not resMsg.data then
    _SP.Logger.LogWarn("s_CSM_BMC_Data:NtfBigMonthCardInfo resMsg is Invalid!")
    return
  end
  if resMsg.data.grade > 0 and self.PendingBigMonthCardItemUseGrade ~= nil and self.PendingBigMonthCardItemUseGrade > 0 then
    if self.PendingBigMonthCardItemUseGrade == _SP.DataManager.DataEnumTypeConfig.BigMonthCardBuyGrade.High then
      self:PopUpBigMonthCardItemToast(self.ParentSubModule.SubModuleConfig.BigMonthCardItemUseToastID.HighSuccess)
    elseif self.PendingBigMonthCardItemUseGrade == _SP.DataManager.DataEnumTypeConfig.BigMonthCardBuyGrade.Low then
      self:PopUpBigMonthCardItemToast(self.ParentSubModule.SubModuleConfig.BigMonthCardItemUseToastID.LowSuccess)
    end
  end
  self:ClearPendingBigMonthCardItemUseGrade()
  self:SetBigMonthCardInfo(resMsg.data, false)
end

function s_CSM_BMC_Data:NtfBigMonthCardPeriodReload()
  local active = _SP.SystemFunctionController:IsSystemFunctionActive(_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.BigMonthCardUI)
  if not active then
    _SP.Logger.Log("s_CSM_BMC_Data:NtfBigMonthCardPeriodReload BigMonthCardUI not active!!!")
    return
  end
  local actionID = _SP.TrackSystem:GetActionID("BigMonthCard") or 0
  self.ParentSubModule:ReqBigMonthCardInfo(nil, nil, actionID)
  _SP.Logger.Log("s_CSM_BMC_Data:NtfBigMonthCardPeriodReload Start New Period Req!!!")
end

function s_CSM_BMC_Data:ResBigMonthCardBuyLevel(resMsg)
  if 0 ~= resMsg.result then
    self:ShowErrorCodeToast(resMsg.result)
    return
  end
  self:SetBigMonthCardInfo(resMsg.data, false)
end

function s_CSM_BMC_Data:ResBigMonthCardReceiveAward(resMsg)
  if 0 ~= resMsg.result then
    self:ShowErrorCodeToast(resMsg.result)
    return
  end
  self:SetBigMonthCardLevelAwardInfo(resMsg)
end

function s_CSM_BMC_Data:ResBigMonthCardReceiveEventExp(resMsg)
  if 0 ~= resMsg.result then
    self:ShowErrorCodeToast(resMsg.result)
    return
  end
  self:SetBigMonthCardEventExpAwardInfo(resMsg)
end

function s_CSM_BMC_Data:OnEstablished()
  _SP.Logger.Log("s_CSM_BMC_Data:OnEstablished")
  if not _SP.NetWork:IsNetMode() then
    return
  end
  self:ReqBigMonthCardPeriodInfo()
end

function s_CSM_BMC_Data:SetBigMonthCardPeriodInfo(msgInfo, bInit)
  local periodInfo = _SP.DeepCopyTable(msgInfo, {})
  if not periodInfo then
    _SP.Logger.LogError("BigMonthCardInfo SetBigMonthCardPeriodInfo periodInfo is nil!")
    self:SetBigMonthCardUIModuleDisabled("periodInfo_nil")
    return
  end
  if not periodInfo.period_id or periodInfo.period_id <= 0 then
    self:SetBigMonthCardUIModuleDisabled("period_id is 0")
    _SP.Logger.LogFormat("BigMonthCardInfo SetBigMonthCardPeriodInfo periodInfo.period_id is 0 . period_id: %s", tostring(periodInfo.period_id))
    return
  end
  self:StopBigMonthCardUIModuleDisabled("SetBigMonthCardPeriodInfo")
  local oldInfo = _SP.DeepCopyTable(self.BigMonthCardPeriodInfo, {})
  self.BigMonthCardPeriodInfo = periodInfo
  if not bInit then
    self.ParentSubModule:OnPrintBigMonthCardPeriodInfo("BigMonthCardInfo SetBigMonthCardPeriodInfo OldPeriodInfo", oldInfo)
    self:ParseBigMonthCardPeriodInfo(oldInfo, periodInfo)
  end
  self.ParentSubModule:OnPrintBigMonthCardPeriodInfo("BigMonthCardInfo SetBigMonthCardPeriodInfo NewPeriodInfo", self.BigMonthCardPeriodInfo)
end

function s_CSM_BMC_Data:SetBigMonthCardInfo(msgInfo, bInit)
  local info = _SP.DeepCopyTable(msgInfo, {})
  if not info then
    _SP.Logger.LogError("s_CSM_BMC_Data:SetBigMonthCardInfo info is nil")
    return
  end
  local oldInfo = _SP.DeepCopyTable(self.BigMonthCardInfo, {})
  if not bInit then
    self.BigMonthCardOldInfo = oldInfo
  end
  self.BigMonthCardInfo = info
  if not bInit then
    self.ParentSubModule:OnPrintBigMonthCardFullInfo("BigMonthCardInfo NtfBigMonthCardInfo OldInfo", oldInfo)
    self:ParseBigMonthCardInfo(oldInfo, info)
  end
  self.ParentSubModule:OnPrintBigMonthCardFullInfo("BigMonthCardInfo NtfBigMonthCardInfo NewInfo", self.BigMonthCardInfo)
  if self.BigMonthCardInfo.rewards ~= nil then
    table.sort(self.BigMonthCardInfo.rewards, function(rewardA, rewardB)
      return rewardA.level < rewardB.level
    end)
  end
  self:SetBigMonthCardEventInfoTrans()
  self:SetBigMonthCardEventInfo()
  self:SetBigMonthCardLevelData()
  self.OnBigMonthCardInfoChangeDelegate:Broadcast()
end

function s_CSM_BMC_Data:SetBigMonthCardEventInfoTrans()
  if not self.BigMonthCardInfo then
    return
  end
  local circlePeriod = self.ParentSubModule:GetBigMonthCardCirclePeriod()
  if circlePeriod and circlePeriod > 0 then
    local eventConfigData = _SP.DataManager:GetTable(self.ParentSubModule.SubModuleConfig.BigMonthCardEventTable[circlePeriod])
    if self.BigMonthCardInfo.events ~= nil and nil ~= eventConfigData then
      for i, event in ipairs(self.BigMonthCardInfo.events) do
        if nil ~= event.cfg then
          local cfgData = eventConfigData[event.cfg.id]
          if cfgData then
            event.cfg.trans_id = cfgData.EventDesc
          end
        end
      end
    end
  end
end

function s_CSM_BMC_Data:SetBigMonthCardEventInfo()
  self.BigMonthCardEventInfo = {}
  if not self.BigMonthCardInfo.events then
    _SP.Logger.LogError("s_CSM_BMC_Data:SetBigMonthCardEventInfo self.BigMonthCardInfo.events is nil")
    return
  end
  local eventStatus = {}
  for k, eventInfo in pairs(self.BigMonthCardInfo.events) do
    if eventInfo.cfg ~= nil then
      local eventPeriod = eventInfo.cfg.event_period
      if not self.BigMonthCardEventInfo[eventPeriod] then
        self.BigMonthCardEventInfo[eventPeriod] = {}
      end
      if eventInfo.cfg.id then
        eventStatus[eventInfo.cfg.id] = self:GetBigMonthCardEventStatus(eventInfo.cfg.id)
      end
      table.insert(self.BigMonthCardEventInfo[eventPeriod], eventInfo)
    end
  end
  for eventPeriod, eventInfo in pairs(self.BigMonthCardEventInfo) do
    table.sort(eventInfo, function(eventA, eventB)
      local statusA = eventStatus[eventA.cfg.id] or 0
      local statusB = eventStatus[eventB.cfg.id] or 0
      local weightA = eventA.cfg.sort_weight + statusA * 100
      local weightB = eventB.cfg.sort_weight + statusB * 100
      if weightA ~= weightB then
        return weightA < weightB
      end
      return eventA.cfg.id < eventB.cfg.id
    end)
  end
end

function s_CSM_BMC_Data:SetBigMonthCardLevelData()
  if not (self.BigMonthCardPeriodInfo and self.BigMonthCardPeriodInfo.period_id) or self.BigMonthCardPeriodInfo.period_id <= 0 then
    return
  end
  self.BigMonthCardLevelData = {}
  local circlePeriod = self.ParentSubModule:GetBigMonthCardCirclePeriod()
  if circlePeriod and circlePeriod > 0 then
    local maxLevel = self.ParentSubModule.SubModuleConfig.MaxLevelConst
    for level = 1, maxLevel do
      local id = self.BigMonthCardPeriodInfo.period_id * self.ParentSubModule.SubModuleConfig.LevelRatioConst + level
      local levelData = _SP.DataManager:GetTableRowByID(self.ParentSubModule.SubModuleConfig.BigMonthCardLevelTable[circlePeriod], id)
      if not levelData then
        break
      end
      table.insert(self.BigMonthCardLevelData, levelData)
    end
  else
    _SP.Logger.LogError("s_CSM_BMC_Data:SetBigMonthCardLevelData circlePeriod is nil")
  end
end

function s_CSM_BMC_Data:SetBigMonthCardLevelAwardInfo(resMsg)
  if not self.BigMonthCardInfo then
    _SP.Logger.LogError("s_CSM_BMC_Data:SetBigMonthCardLevelAwardInfo self.BigMonthCardInfo is nil")
    return
  end
  if not resMsg or not resMsg.level then
    _SP.Logger.LogError("s_CSM_BMC_Data:SetBigMonthCardLevelAwardInfo resMsg.level is nil")
    return
  end
  for i, level in ipairs(resMsg.level) do
    if level <= self.BigMonthCardInfo.level then
      local reward = self.BigMonthCardInfo.rewards[level]
      if reward and reward.slots and reward.level == level then
        for i, v in ipairs(reward.slots) do
          local awardSlot = v
          if awardSlot.reward_grade <= self.BigMonthCardInfo.grade then
            awardSlot.unlocked = true
            awardSlot.claimed = true
          end
        end
      end
    end
  end
  local awardList = resMsg.awarded and _SP.DeepCopyTable(resMsg.awarded, {}) or {}
  if resMsg.trick_trigger then
    self.OnBigMonthCardOpenChargeUIDelegate:Broadcast(awardList)
  end
  _SP.Logger.LogFormat("s_CSM_BMC_Data:SetBigMonthCardLevelAwardInfo trick_trigger: %s", tostring(resMsg.trick_trigger))
  self.OnBigMonthCardLevelAwardStatusChangeDelegate:Broadcast(awardList, resMsg.trick_trigger)
  self.ParentSubModule:OnPrintBigMonthCardFullInfo("BigMonthCardInfo SetBigMonthCardLevelAwardInfo UpdateInfo", self.BigMonthCardInfo)
end

function s_CSM_BMC_Data:SetBigMonthCardEventExpAwardInfo(resMsg)
  if not self.BigMonthCardInfo then
    _SP.Logger.LogError("s_CSM_BMC_Data:SetBigMonthCardEventExpAwardInfo self.BigMonthCardInfo is nil")
    return
  end
  if nil == resMsg or nil == resMsg.event_id then
    _SP.Logger.LogError("s_CSM_BMC_Data:SetBigMonthCardEventExpAwardInfo resMsg.event_id is nil")
    return
  end
  local getExpInfo = {}
  _SP.DeepCopyTable(resMsg, getExpInfo)
  getExpInfo.LevelBefore = self.BigMonthCardOldInfo and self.BigMonthCardOldInfo.level or self.BigMonthCardInfo.level
  getExpInfo.ExpBefore = self.BigMonthCardOldInfo and self.BigMonthCardOldInfo.exp or self.BigMonthCardInfo.exp
  for i, eventId in ipairs(resMsg.event_id) do
    if self.BigMonthCardInfo ~= nil and nil ~= self.BigMonthCardInfo.events then
      for k, eventInfo in pairs(self.BigMonthCardInfo.events) do
        if eventInfo.cfg and eventId == eventInfo.cfg.id then
          eventInfo.claimed = true
        end
      end
    end
  end
  self:SetBigMonthCardEventInfo()
  if resMsg.new_level and self.BigMonthCardInfo.level ~= resMsg.new_level then
    self.OnBigMonthCardLevelChangeDelegate:Broadcast(self.BigMonthCardInfo.level, resMsg.new_level)
    self.BigMonthCardInfo.level = resMsg.new_level
  end
  local weeklyEventExpLimit = 0
  local weeklyEventExpLimitCfg = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.P_BigMonthCardConstConfig, self.ParentSubModule.SubModuleConfig.GameConstantsConfig.WeeklyEventExpLimit)
  if weeklyEventExpLimitCfg then
    weeklyEventExpLimit = tonumber(weeklyEventExpLimitCfg)
  end
  self.OnBigMonthCardEventExpAwardStatusChangeDelegate:Broadcast(getExpInfo)
  if self.BigMonthCardInfo.exp ~= resMsg.new_exp then
    self.BigMonthCardInfo.exp = resMsg.new_exp and resMsg.new_exp or 0
    self.OnBigMonthCardExpChangeDelegate:Broadcast(self.BigMonthCardInfo.exp, self.BigMonthCardInfo.total_daily_exp, self.BigMonthCardInfo.total_weekly_exp)
  end
  self.ParentSubModule:OnPrintBigMonthCardFullInfo("BigMonthCardInfo SetBigMonthCardEventExpAwardInfo UpdateInfo", self.BigMonthCardInfo)
end

function s_CSM_BMC_Data:ParseBigMonthCardPeriodInfo(oldInfo, newInfo)
  if not (oldInfo and newInfo and oldInfo.period_id) or not newInfo.period_id then
    return
  end
  if oldInfo.period_id ~= newInfo.period_id then
    self.OnBigMonthCardPeriodChangeDelegate:Broadcast(oldInfo.period_id, newInfo.period_id)
  elseif oldInfo.start_time ~= newInfo.start_time or oldInfo.end_time ~= newInfo.end_time or oldInfo.buy_end_time ~= newInfo.buy_end_time then
    self.OnBigMonthCardPeriodTimeChangeDelegate:Broadcast(newInfo.start_time, newInfo.end_time, newInfo.buy_end_time)
  end
end

function s_CSM_BMC_Data:ParseBigMonthCardInfo(oldInfo, newInfo)
  if not oldInfo or not newInfo then
    return
  end
  self:ParseBigMonthCardInfoGrade(oldInfo.grade, newInfo.grade)
  self:ParseBigMonthCardInfoLevel(oldInfo.level, newInfo.level)
  self:ParseBigMonthCardInfoExp(oldInfo, newInfo)
  self:CheckBigMonthCardTaskDone(oldInfo, newInfo)
end

function s_CSM_BMC_Data:CheckBigMonthCardTaskDone(oldInfo, newInfo)
  if not oldInfo.events or not newInfo.events then
    return
  end
  local oldEventMap = {}
  for _, eventInfo in ipairs(oldInfo.events) do
    if eventInfo and eventInfo.cfg and eventInfo.cfg.id ~= nil then
      oldEventMap[tostring(eventInfo.cfg.id)] = eventInfo
    end
  end
  for _, eventInfo in ipairs(newInfo.events) do
    local eventCfg = eventInfo and eventInfo.cfg
    local oldEventInfo = eventCfg and oldEventMap[tostring(eventCfg.id)]
    if oldEventInfo and oldEventInfo.cfg and nil ~= oldEventInfo.progress and nil ~= eventInfo.progress and nil ~= eventCfg.need_count and oldEventInfo.progress < eventCfg.need_count and eventInfo.progress >= eventCfg.need_count then
      self:TrackDataReport_BigMonthCard_TaskDone(eventInfo)
    end
  end
end

function s_CSM_BMC_Data:TrackDataReport_BigMonthCard_TaskDone(eventInfo)
  if not (eventInfo and eventInfo.cfg) or eventInfo.cfg.id == nil or nil == eventInfo.cfg.event_period then
    _SP.Logger.LogWarn("s_CSM_BMC_Data:TrackDataReport_BigMonthCard_TaskDone invalid event info")
    return
  end
  if not self.BigMonthCardPeriodInfo or nil == self.BigMonthCardPeriodInfo.period_id then
    _SP.Logger.LogWarn("s_CSM_BMC_Data:TrackDataReport_BigMonthCard_TaskDone invalid period info")
    return
  end
  local config = _SP.TrackSystem.Config
  local eventData = _SP.TrackSystem:GetEventDataFromPool()
  eventData.battlepass_id = self.BigMonthCardPeriodInfo.period_id
  eventData.battlepass_task_id = tostring(eventInfo.cfg.id)
  eventData.tab_id = tostring(eventInfo.cfg.event_period)
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.BattlePass, config.SubCategoryType.BattlePass_Task_Done, eventData)
end

function s_CSM_BMC_Data:ParseBigMonthCardInfoGrade(oldGrade, newGrade)
  if nil ~= oldGrade and nil ~= newGrade and oldGrade ~= newGrade then
    self.OnBigMonthCardGradeChangeDelegate:Broadcast(oldGrade, newGrade)
    local gradeParam = {oldGrade = oldGrade, newGrade = newGrade}
    self:BigMonthCardGradeUIPopUp(gradeParam)
  end
end

function s_CSM_BMC_Data:ParseBigMonthCardInfoLevel(oldLevel, newLevel)
  if oldLevel ~= newLevel then
    self.OnBigMonthCardLevelChangeDelegate:Broadcast(oldLevel, newLevel)
  end
end

function s_CSM_BMC_Data:ParseBigMonthCardInfoExp(oldInfo, newInfo)
  if not oldInfo or not newInfo then
    return
  end
  if oldInfo.exp ~= newInfo.exp or oldInfo.total_daily_exp ~= newInfo.total_daily_exp or oldInfo.total_weekly_exp ~= newInfo.total_weekly_exp then
    self.OnBigMonthCardExpChangeDelegate:Broadcast(newInfo.exp, newInfo.total_daily_exp, newInfo.total_weekly_exp)
  end
end

function s_CSM_BMC_Data:GetBigMonthCardBuyDisable()
  local bigMonthCardBuyUISystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.BigMonthCardBuyUI
  local bBigMonthCardBuyUIEnable = _SP.SystemFunctionController:IsSystemFunctionEnable(bigMonthCardBuyUISystemFunctionType)
  local bBigMonthCardBuyUIUnlock = _SP.SystemFunctionController:IsSystemFunctionUnlock(bigMonthCardBuyUISystemFunctionType)
  if not bBigMonthCardBuyUIEnable or not bBigMonthCardBuyUIUnlock then
    return true
  end
  return false
end

function s_CSM_BMC_Data:GetBigMonthCardBuyOpen()
  local periodInfo = self.BigMonthCardPeriodInfo
  if type(periodInfo) ~= "table" then
    _SP.Logger.LogWarn("s_CSM_BMC_Data:GetBigMonthCardBuyOpen BigMonthCardPeriodInfo is invalid")
    return false
  end
  local periodID = periodInfo.period_id
  if type(periodID) ~= "number" or periodID <= 0 then
    _SP.Logger.LogWarn("s_CSM_BMC_Data:GetBigMonthCardBuyOpen period_id is invalid, period_id: %s", tostring(periodID))
    return false
  end
  local buyEndTime = periodInfo.buy_end_time
  if type(buyEndTime) ~= "number" or buyEndTime <= 0 then
    _SP.Logger.LogWarn("s_CSM_BMC_Data:GetBigMonthCardBuyOpen buy_end_time is invalid, buy_end_time: %s", tostring(buyEndTime))
    return false
  end
  local gameTimeClockSystem = _SP.GameTimeClockSystem
  if not gameTimeClockSystem then
    _SP.Logger.LogWarn("s_CSM_BMC_Data:GetBigMonthCardBuyOpen GameTimeClockSystem is nil")
    return false
  end
  if not gameTimeClockSystem:IsServerTimeValid() then
    _SP.Logger.LogWarn("s_CSM_BMC_Data:GetBigMonthCardBuyOpen server time is invalid")
    return false
  end
  local currentServerTime = gameTimeClockSystem:GetGameServerTimeInSeconds()
  if type(currentServerTime) ~= "number" or currentServerTime <= 0 then
    _SP.Logger.LogWarn("s_CSM_BMC_Data:GetBigMonthCardBuyOpen current server time is invalid, currentServerTime: %s", tostring(currentServerTime))
    return false
  end
  return buyEndTime >= currentServerTime
end

function s_CSM_BMC_Data:GetBigMonthCardPeriodHighChargeAward()
  local bigMonthCardPeriodDatas = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_BigMonthCardPeriodTable)
  if not bigMonthCardPeriodDatas then
    return nil
  end
  local circlePeriod = self.ParentSubModule:GetBigMonthCardCirclePeriod()
  if not circlePeriod or circlePeriod <= 0 then
    return nil
  end
  local currentPeriodData = bigMonthCardPeriodDatas[circlePeriod]
  if not currentPeriodData then
    _SP.Logger.LogError("s_CSM_BMC_Data:GetBigMonthCardPeriodHighChargeAward currentPeriodData is nil, circlePeriod: %s", tostring(circlePeriod))
    return nil
  end
  local awardList = currentPeriodData.HighChargeAwardList
  local awardCountList = currentPeriodData.HighChargeAwardCount
  if not awardList or not awardCountList then
    _SP.Logger.LogError("s_CSM_BMC_Data:GetBigMonthCardPeriodHighChargeAward awardList or awardCountList is nil")
    return nil
  end
  local awardListNum = #awardList
  local awardCountListNum = #awardCountList
  if 0 == awardListNum or 0 == awardCountListNum or awardListNum ~= awardCountListNum then
    _SP.Logger.LogError("s_CSM_BMC_Data:GetBigMonthCardPeriodHighChargeAward awardListNum ~= awardCountListNum awardListNum: %s, awardCountListNum: %s", tostring(awardListNum), tostring(awardCountListNum))
    return nil
  end
  local result = {}
  for i = 1, awardListNum do
    local id = awardList[i]
    local count = awardCountList[i]
    local award = {item_id = id, count = count}
    table.insert(result, award)
  end
  return result
end

function s_CSM_BMC_Data:GetBigMonthCardEventInfo(eventPeriod)
  if not self.BigMonthCardEventInfo or not self.BigMonthCardEventInfo[eventPeriod] then
    _SP.Logger.LogWarn("s_CSM_BMC_Data:GetBigMonthCardEventInfo eventPeriod is InValid ! eventPeriod: %s", tostring(eventPeriod))
    return nil
  end
  local result = _SP.DeepCopyTable(self.BigMonthCardEventInfo[eventPeriod], {})
  return result
end

function s_CSM_BMC_Data:GetBigMonthCardEventStatus(eventID)
  if not self.ParentSubModule or not self.ParentSubModule.SubModuleConfig then
    return 0
  end
  local subModuleCfg = self.ParentSubModule.SubModuleConfig
  if not self.BigMonthCardInfo.events then
    return subModuleCfg.EnmBigMonthCardEventStatus.ENM_BIG_MONTH_CARD_EVENT_NONE
  end
  local status = subModuleCfg.EnmBigMonthCardEventStatus.ENM_BIG_MONTH_CARD_EVENT_NONE
  for i, eventInfo in ipairs(self.BigMonthCardInfo.events) do
    if eventInfo and eventInfo.cfg and eventID == eventInfo.cfg.id then
      if eventInfo.claimed then
        status = subModuleCfg.EnmBigMonthCardEventStatus.ENM_BIG_MONTH_CARD_EVENT_FINISH
        break
      end
      if eventInfo.progress >= eventInfo.cfg.need_count then
        status = subModuleCfg.EnmBigMonthCardEventStatus.ENM_BIG_MONTH_CARD_EVENT_CLAIM
        break
      end
      status = subModuleCfg.EnmBigMonthCardEventStatus.ENM_BIG_MONTH_CARD_EVENT_PROGRESS
      break
    end
  end
  return status
end

function s_CSM_BMC_Data:GetBigMonthCardBuyLevelIncrement(level)
  if not self.BigMonthCardLevelData or not self.BigMonthCardInfo then
    return 0
  end
  local maxLevel = #self.BigMonthCardLevelData
  if maxLevel <= 0 or level <= self.BigMonthCardInfo.level then
    return 0
  end
  local incrementLevel = level - self.BigMonthCardInfo.level
  return incrementLevel
end

function s_CSM_BMC_Data:GetBigMonthCardMaxLevel()
  return self.BigMonthCardLevelData and #self.BigMonthCardLevelData or 0
end

function s_CSM_BMC_Data:GetBigMonthCardIsMaxLevel()
  if not self.BigMonthCardInfo then
    return false
  end
  local maxLevel = self:GetBigMonthCardMaxLevel()
  if maxLevel > 0 and maxLevel <= self.BigMonthCardInfo.level then
    return true
  end
  return false
end

function s_CSM_BMC_Data:CheckBigMonthCardBuyLevel(level)
  if not self.BigMonthCardLevelData or not self.BigMonthCardInfo then
    return false
  end
  local maxLevel = #self.BigMonthCardLevelData
  if maxLevel <= 0 then
    return false
  end
  if not level or level <= 0 or level > maxLevel or level <= self.BigMonthCardInfo.level then
    _SP.Logger.LogWarn("s_CSM_BMC_Data:CheckBigMonthCardBuyLevel level <= 0 or level > maxLevel or level <= self.BigMonthCardInfo.level level: %s", tostring(level))
    return false
  end
  if self.PlayerDetailDataModule == nil then
    self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
    if self.PlayerDetailDataModule == nil then
      _SP.Logger:LogError("s_CSM_BMC_Data:CheckBigMonthCardBuyLevel PlayerDetailDataModule is nil")
      return false
    end
  end
  local buyLevelItemIDCfg = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.P_BigMonthCardConstConfig, self.ParentSubModule.SubModuleConfig.GameConstantsConfig.BuyLevelItemID)
  local buyLevelItemCountCfg = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.P_BigMonthCardConstConfig, self.ParentSubModule.SubModuleConfig.GameConstantsConfig.BuyLevelItemCount)
  if not buyLevelItemIDCfg or not buyLevelItemCountCfg then
    _SP.Logger.LogError("s_CSM_BMC_Data:CheckBigMonthCardBuyLevel constConfig is nil !")
    return false
  end
  local buyLevelItemID = tonumber(buyLevelItemIDCfg) or 0
  local buyLevelItemCount = tonumber(buyLevelItemCountCfg) or 0
  if buyLevelItemCount <= 0 then
    _SP.Logger.LogError("s_CSM_BMC_Data:CheckBigMonthCardBuyLevel buyLevelItemCount is 0 !")
    return false
  end
  local needItemCount = (level - self.BigMonthCardInfo.level) * buyLevelItemCount
  local hasItemCount = self.PlayerDetailDataModule:GetItemCount(buyLevelItemID) or 0
  return needItemCount <= hasItemCount
end

function s_CSM_BMC_Data:CheckBigMonthCardReceiveAward(receiveLevel, bReceiveAll)
  if not self.BigMonthCardInfo or not self.BigMonthCardLevelData then
    return false
  end
  local rewards = self.BigMonthCardInfo.rewards
  if not rewards then
    _SP.Logger.LogError("s_CSM_BMC_Data:CheckBigMonthCardReceiveAward rewards is nil")
    return false
  end
  local grade = self.BigMonthCardInfo.grade
  local bHasAward = false
  if bReceiveAll then
    for level, reward in ipairs(rewards) do
      if level <= self.BigMonthCardInfo.level and reward.slots then
        for j, s in ipairs(reward.slots) do
          local slot = s
          if slot and grade >= slot.reward_grade then
            bHasAward = slot.unlocked and not slot.claimed
            if bHasAward then
              break
            end
          end
        end
        if bHasAward then
          break
        end
      end
    end
  else
    local maxLevel = #self.BigMonthCardLevelData
    if not receiveLevel or receiveLevel <= 0 or receiveLevel > maxLevel or receiveLevel > self.BigMonthCardInfo.level then
      _SP.Logger.LogWarn("s_CSM_BMC_Data:CheckBigMonthCardReceiveAward receiveLevel <= 0 or receiveLevel > maxLevel receiveLevel: %s", tostring(receiveLevel))
      return false
    end
    local reward = self.BigMonthCardInfo.rewards[receiveLevel]
    if reward and reward.slots then
      for j, s in ipairs(reward.slots) do
        local slot = s
        if slot and grade >= slot.reward_grade then
          bHasAward = slot.unlocked and not slot.claimed
          if bHasAward then
            break
          end
        end
      end
    end
  end
  _SP.Logger.LogFormat("s_CSM_BMC_Data:CheckBigMonthCardReceiveAward bHasAward: %s, receiveLevel: %s, bReceiveAll: %s", tostring(bHasAward), tostring(receiveLevel), tostring(bReceiveAll))
  return bHasAward
end

function s_CSM_BMC_Data:CheckBigMonthCardReceiveEventExp(receiveEventID, bReceiveAll)
  if not self.BigMonthCardInfo or not self.BigMonthCardInfo.events then
    return false
  end
  local bReceive = false
  for i, event in pairs(self.BigMonthCardInfo.events) do
    if event.cfg ~= nil then
      if bReceiveAll then
        if event.progress >= event.cfg.need_count and not event.claimed then
          bReceive = true
          break
        end
      elseif receiveEventID == event.cfg.id then
        bReceive = event.progress >= event.cfg.need_count and not event.claimed
        break
      end
    end
  end
  return bReceive
end

function s_CSM_BMC_Data:GetPeriodFirstIn()
  if self.BigMonthCardPeriodInfo == nil or nil == self.BigMonthCardPeriodInfo.period_id then
    return false
  end
  local bPeriodFirstIn = false
  local value = _SP.GameSettingSystem:GetCustomSetting(_SP.DataManager.DataEnumTypeConfig.ECustomSettingID.BigMonthCardPeriodStart)
  if type(value) == "number" then
    if value ~= self.BigMonthCardPeriodInfo.period_id then
      bPeriodFirstIn = true
    end
  else
    bPeriodFirstIn = true
  end
  if bPeriodFirstIn then
    local periodFirstInData = {
      version = 1,
      value = self.BigMonthCardPeriodInfo.period_id
    }
    _SP.GameSettingSystem:SetCustomSetting(_SP.DataManager.DataEnumTypeConfig.ECustomSettingType.User, _SP.DataManager.DataEnumTypeConfig.ECustomSettingID.BigMonthCardPeriodStart, periodFirstInData)
    _SP.GameSettingSystem:SaveCustomCommonSetting()
  end
  return bPeriodFirstIn
end

function s_CSM_BMC_Data:BigMonthCardGradeUIPopUp(gradeParam)
  local PopupQueue = self:GetOtherSubModule("PopupQueue")
  if not PopupQueue then
    _SP.Logger.LogError("s_CSM_BMC_Data:BigMonthCardGradeUIPopUp - PopupQueue not found")
    return
  end
  local active = _SP.SystemFunctionController:IsSystemFunctionActive(_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.BigMonthCardUI)
  if not active then
    return
  end
  PopupQueue:EnqueueFullScreen("BigMonthCardGradeUI", gradeParam, self, "BigMonthCardGradeUI")
end

function s_CSM_BMC_Data:OnPopupConsume(Request)
  self.MonthCardGradeSwitcherHandle = nil
  local gradeParam = Request and Request.ShowData
  local switcherHandle
  if _SP.SystemFunctionController and gradeParam then
    switcherHandle = _SP.SystemFunctionController:SwitchGroupBySystemLogic("BigMonthCardGradeUI", gradeParam)
  end
  if switcherHandle then
    _SP.Logger.Log("s_CSM_BMC_Data:OnPopupConsume Switch BigMonthCardGradeUI success")
    self.MonthCardGradeSwitcherHandle = switcherHandle
    return
  end
  _SP.Logger.LogError("s_CSM_BMC_Data:OnPopupConsume Switch BigMonthCardGradeUI failed")
  local PopupQueue = self:GetOtherSubModule("PopupQueue")
  if PopupQueue then
    PopupQueue:NotifyFullScreenFailed(self, true)
  end
end

function s_CSM_BMC_Data:NotifyBigMonthCardGradeFinished(switcherHandle)
  if not switcherHandle or switcherHandle ~= self.MonthCardGradeSwitcherHandle then
    return
  end
  local PopupQueue = self:GetOtherSubModule("PopupQueue")
  if not PopupQueue or PopupQueue:GetActiveFullScreenPopupType() ~= "BigMonthCardGradeUI" then
    return
  end
  self.MonthCardGradeSwitcherHandle = nil
  PopupQueue:NotifyFullScreenFinished(self)
end

function s_CSM_BMC_Data:CheckBigMonthCardLevelRedDot()
  local bReceive = self:CheckBigMonthCardReceiveAward(0, true)
  return bReceive
end

function s_CSM_BMC_Data:CheckBigMonthCardEventRedDot(eventPeriod)
  if not self.BigMonthCardInfo or not self.BigMonthCardInfo.events then
    _SP.Logger.LogError("s_CSM_BMC_Data:CheckRedDotEvent self.BigMonthCardInfo.events is nil")
    return nil
  end
  local bMaxLevel = self:GetBigMonthCardIsMaxLevel()
  if bMaxLevel then
    return nil
  end
  local events = self.BigMonthCardEventInfo[eventPeriod]
  if not events then
    return nil
  end
  local receiveEventIDs = {}
  local unreceiveEventIDs = {}
  local bReceive = false
  for k, eventInfo in pairs(events) do
    if eventInfo and eventInfo.cfg then
      bReceive = eventInfo.progress >= eventInfo.cfg.need_count and not eventInfo.claimed
      if bReceive then
        table.insert(receiveEventIDs, eventInfo.cfg.id)
      else
        table.insert(unreceiveEventIDs, eventInfo.cfg.id)
      end
    end
  end
  return receiveEventIDs, unreceiveEventIDs
end

function s_CSM_BMC_Data:SetBigMonthCardUIModuleDisabled(reason)
  _SP.Logger.LogFormat("s_CSM_BMC_Data:SetBigMonthCardUIModuleDisabled BigMonthCardUIModuleDisabled !!! reason: %s", tostring(reason))
  self.BigMonthCardPeriodInfo = {}
  local systemDisableReason = "BigMonthCardDisable"
  _SP.SystemFunctionController:SetSystemFunctionDisable(_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.BigMonthCardUI, systemDisableReason, nil)
  _SP.SystemFunctionController:SetSystemFunctionUnlockState(_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.BigMonthCardUI, 0, "BigMonthCard")
end

function s_CSM_BMC_Data:StopBigMonthCardUIModuleDisabled(reason)
  _SP.Logger.LogFormat("s_CSM_BMC_Data:StopBigMonthCardUIModuleDisabled BigMonthCardUIModuleStopDisabled !!! reason: %s", tostring(reason))
  local systemDisableReason = "BigMonthCardDisable"
  _SP.SystemFunctionController:StopSystemFunctionDisable(_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.BigMonthCardUI, systemDisableReason)
  _SP.SystemFunctionController:SetSystemFunctionUnlockState(_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.BigMonthCardUI, 1, "BigMonthCard")
end

function s_CSM_BMC_Data:OnItemUseFailed(ret)
  if not ret then
    return
  end
  if not (ret.result and 0 ~= ret.result and ret.item_id) or 0 == ret.item_id then
    return
  end
  local itemId = ret.item_id
  local itemConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ItemTable, itemId)
  if not itemConfig or itemConfig.UseType ~= _SP.DataManager.DataEnumTypeConfig.UseEffectType.ConvertBattlePass then
    return
  end
  self:PopUpBigMonthCardItemToast(self.ParentSubModule.SubModuleConfig.BigMonthCardItemUseToastID.Fail)
  self:ClearPendingBigMonthCardItemUseGrade()
end

function s_CSM_BMC_Data:PopUpBigMonthCardItemToast(toastID)
  local PopupModule = self:GetOtherSubModule("Popup")
  if not PopupModule then
    return
  end
  PopupModule:ShowToastWidgetByID(toastID)
end

function s_CSM_BMC_Data:MarkBigMonthCardItemUse(cardID)
  local grade = self:GetBigMonthCardGradeByCardItemID(cardID)
  if grade and grade > 0 then
    self.PendingBigMonthCardItemUseGrade = grade
  end
end

function s_CSM_BMC_Data:CancelBigMonthCardItemUse(cardID)
  local grade = self:GetBigMonthCardGradeByCardItemID(cardID)
  if self.PendingBigMonthCardItemUseGrade == grade then
    self.PendingBigMonthCardItemUseGrade = nil
  end
end

function s_CSM_BMC_Data:ClearPendingBigMonthCardItemUseGrade()
  self.PendingBigMonthCardItemUseGrade = nil
end

function s_CSM_BMC_Data:GetBigMonthCardGradeByCardItemID(cardID)
  local cardCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ItemTable, cardID)
  if not cardCfg then
    _SP.Logger.LogWarn("s_CSM_BMC_Data:GetBigMonthCardGradeByCardItemID failed cardCfg is Invalid! cardID: %s", tostring(cardID))
    return 0
  end
  local subID = cardCfg.Param and cardCfg.Param[2] or 0
  if nil == subID or 0 == subID then
    _SP.Logger.LogWarn("s_CSM_BMC_Data:GetBigMonthCardGradeByCardItemID failed subID is Invalid! subID: %s", tostring(subID))
    return 0
  end
  local bigMonthCardPeriodDatas = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_BigMonthCardPeriodTable)
  if not bigMonthCardPeriodDatas then
    _SP.Logger.LogWarn("s_CSM_BMC_Data:GetBigMonthCardGradeByCardItemID failed bigMonthCardPeriodDatas is nil!")
    return 0
  end
  local circlePeriod = self.ParentSubModule:GetBigMonthCardCirclePeriod()
  if not circlePeriod or circlePeriod <= 0 then
    _SP.Logger.LogWarn("s_CSM_BMC_Data:GetBigMonthCardGradeByCardItemID failed circlePeriod is nil! circlePeriod: %s", tostring(circlePeriod))
    return 0
  end
  local currentPeriodData = bigMonthCardPeriodDatas[circlePeriod]
  if not currentPeriodData then
    _SP.Logger.LogWarn("s_CSM_BMC_Data:GetBigMonthCardGradeByCardItemID currentPeriodData is nil, circlePeriod: %s", tostring(circlePeriod))
    return 0
  end
  if subID == currentPeriodData.HighChargeID then
    return _SP.DataManager.DataEnumTypeConfig.BigMonthCardBuyGrade.High
  elseif subID == currentPeriodData.LowChargeID then
    return _SP.DataManager.DataEnumTypeConfig.BigMonthCardBuyGrade.Low
  end
  return 0
end

function s_CSM_BMC_Data:ShowErrorCodeToast(ErrorCode)
  local Popup = self:GetOtherSubModule("Popup")
  if Popup then
    Popup:ShowErrorCodeToast(ErrorCode)
  end
end

return s_CSM_BMC_Data
