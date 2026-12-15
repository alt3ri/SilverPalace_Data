local s_CSM_BMC_NetWork = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_BMC_NetWork:OnConstruct()
end

function s_CSM_BMC_NetWork:OnInitialize()
end

function s_CSM_BMC_NetWork:OnUnInitialize()
end

function s_CSM_BMC_NetWork:ReqBigMonthCardInfo(actionID)
  local msgBody = {action_id = actionID}
  if self.ParentSubModule.SubModuleConfig.FakeNetWorkEnable then
    local rewards = {}
    for i = 1, 50 do
      local bUnlocked = i <= 10
      local reward = {
        level = i,
        slots = {
          {
            reward_grade = self.ParentSubModule.SubModuleConfig.EnmBigMonthCardGrade.ENM_BIG_MONTH_CARD_GRADE_NONE,
            unlocked = bUnlocked,
            claimed = false
          },
          {
            reward_grade = self.ParentSubModule.SubModuleConfig.EnmBigMonthCardGrade.ENM_BIG_MONTH_CARD_GRADE_PAID,
            unlocked = false,
            claimed = false
          }
        }
      }
      table.insert(rewards, reward)
    end
    local events = {}
    local circlePeriod = self.ParentSubModule:GetBigMonthCardCirclePeriod()
    local eventConfigData = _SP.DataManager:GetTable(self.ParentSubModule.SubModuleConfig.BigMonthCardEventTable[circlePeriod])
    if eventConfigData then
      for id, eventData in pairs(eventConfigData) do
        local eventConfig = {
          id = id,
          event_period = eventData.EventPeriod,
          sub_type = eventData.SubType,
          need_count = eventData.NeedCount,
          args = eventData.Args,
          add_exp = eventData.AddExp,
          is_charge_show = eventData.IsChargeShow,
          pre_condition = eventData.PreCondition,
          trans_id = eventData.EventDesc,
          jump_id = eventData.JumpID,
          sort_weight = eventData.SortWeight
        }
        local event = {
          cfg = eventConfig,
          progress = 2,
          claimed = false
        }
        table.insert(events, event)
      end
    end
    local data = {
      grade = self.ParentSubModule.SubModuleConfig.EnmBigMonthCardGrade.ENM_BIG_MONTH_CARD_GRADE_NONE,
      level = 10,
      exp = 700,
      total_daily_exp = 200,
      total_weekly_exp = 3000,
      rewards = rewards,
      events = events
    }
    local msg = {result = 0, data = data}
    self.FakeData = msg
    local response = {
      id = _SP.MsgInfo.MsgType.SC_BIG_MONTH_CARD_DATA_RSP.cmd,
      msg = msg
    }
    _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_BIG_MONTH_CARD_DATA_REQ, msgBody, false, true, response)
    return
  end
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_BIG_MONTH_CARD_DATA_REQ, msgBody, false)
end

function s_CSM_BMC_NetWork:ReqBigMonthCardBuyLevel(incrementLevel, level, original)
  local msgBody = {buy_level = incrementLevel, original = original}
  if self.ParentSubModule.SubModuleConfig.FakeNetWorkEnable then
    if not self.FakeData or not self.FakeData.data then
      _SP.Logger.LogWarn("s_CSM_BMC_NetWork:ReqBigMonthCardBuyLevel self.FakeData is nil")
      return
    end
    self.FakeData.data.level = level
    local response = {
      id = _SP.MsgInfo.MsgType.SC_BIG_MONTH_CARD_BUY_LEVEL_RSP.cmd,
      msg = self.FakeData
    }
    _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_BIG_MONTH_CARD_BUY_LEVEL_REQ, msgBody, false, true, response)
    return
  end
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_BIG_MONTH_CARD_BUY_LEVEL_REQ, msgBody, false)
end

function s_CSM_BMC_NetWork:ReqBigMonthCardReceiveAward(receiveLevel, bReceiveAll)
  local msgBody = {level = receiveLevel, claim_auto = bReceiveAll}
  if self.ParentSubModule.SubModuleConfig.FakeNetWorkEnable then
    local msg = {
      result = 0,
      level = {
        1,
        2,
        3,
        4,
        5,
        6,
        7,
        8,
        9,
        10
      },
      claim_auto = bReceiveAll,
      awarded = {},
      trick_trigger = false
    }
    local response = {
      id = _SP.MsgInfo.MsgType.SC_BIG_MONTH_CARD_CLAIM_AWARD_RSP.cmd,
      msg = msg
    }
    _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_BIG_MONTH_CARD_CLAIM_AWARD_REQ, msgBody, false, true, response)
    return
  end
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_BIG_MONTH_CARD_CLAIM_AWARD_REQ, msgBody, false)
end

function s_CSM_BMC_NetWork:ReqBigMonthCardReceiveEventExp(receiveEventID, bReceiveAll)
  local msgBody = {event_id = receiveEventID, claim_auto = bReceiveAll}
  if self.ParentSubModule.SubModuleConfig.FakeNetWorkEnable then
    local msg = {
      result = 0,
      event_id = {
        1001,
        1003,
        1005,
        1007,
        1009
      },
      claim_auto = bReceiveAll,
      total_exp = 9999,
      new_level = 13,
      new_exp = 200
    }
    local response = {
      id = _SP.MsgInfo.MsgType.SC_BIG_MONTH_CARD_CLAIM_EVENT_EXP_RSP.cmd,
      msg = msg
    }
    _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_BIG_MONTH_CARD_CLAIM_EVENT_EXP_REQ, msgBody, false, true, response)
    return
  end
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_BIG_MONTH_CARD_CLAIM_EVENT_EXP_REQ, msgBody, false)
end

return s_CSM_BMC_NetWork
