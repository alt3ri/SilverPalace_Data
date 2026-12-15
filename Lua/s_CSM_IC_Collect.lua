local s_CSM_IC_Collect = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local lt_BW_H_TimedItemOutputValue = require("Module/MainModule_BigWorld/SM_BW_House/ModuleSystem/lt_BW_H_TimedItemOutputValue")

function s_CSM_IC_Collect:OnConstruct()
  self._intel_level = 0
  self._PendingIncomeBase = 0
  self._PendingTimedItemTotal = 0
  self._currentExp = 0
  self._data_waiting_handle = nil
  self._bind_intel_income_changed = nil
  self._timed_output_chars = {}
  self._intel_rate_total_effect = 0
  self._intel_rate_per_house_effect = {}
  self._house_coins_consume_rate_per_minute = 0
  self._money_delegate_id = nil
  self._delegate_intel_center_info = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._delegate_intel_upgrade = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._delegate_claim_intel_income = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._delegate_intelUpgradeRsp = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._delegate_intelCoinEarned = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._delegate_intelTimedItemOutput = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Handle_IntelCenterInfo = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_INTEL_CENTER_INFO_RSP.cmd, self, self.OnRecv_IntelCenterInfo)
  self.Handle_IntelUpgrade = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_INTEL_UPGRADE_NTF.cmd, self, self.OnRecv_IntelCoinEarned)
  self.Handle_IntelUpgradeRsp = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_INTEL_UPGRADE_RSP.cmd, self, self.OnRecv_IntelUpgradeRsp)
  self.Handle_IntelTimedItemOutput = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_INTEL_TIMED_ITEM_OUTPUT_NTF.cmd, self, self.OnRecv_IntelTimedItemOutput)
end

function s_CSM_IC_Collect:OnInitializeNetworkData(WaitingList)
  if _SP.NetWork:IsNetMode() then
    self._data_waiting_handle = WaitingList:RegisterWaitingList("IntelCenterCollect")
    self:Req_IntelCenterInfo()
  end
end

function s_CSM_IC_Collect:OnInitialize()
  local HouseModule = self:GetOtherSubModule("House")
  if HouseModule then
    self._bind_intel_income_changed = HouseModule:RegisterIntelIncomeChangedDelegate(self, self.OnNotify_ClaimIntelIncome)
  end
  local moneyDelegate = _SP.NetWork:GetMoneyDelegate(_SP.DataManager.DataEnumTypeConfig.MoneyType.HouseCoins)
  if moneyDelegate then
    self._money_delegate_id = moneyDelegate:Register(self, self._OnHouseCoinsChange)
  end
end

function s_CSM_IC_Collect:OnUnInitialize()
  if self.Handle_IntelCenterInfo then
    _SP.NetWork:UnRegisterNetHandler(self.Handle_IntelCenterInfo)
    self.Handle_IntelCenterInfo = nil
  end
  if self.Handle_IntelUpgrade then
    _SP.NetWork:UnRegisterNetHandler(self.Handle_IntelUpgrade)
    self.Handle_IntelUpgrade = nil
  end
  if self.Handle_IntelUpgradeRsp then
    _SP.NetWork:UnRegisterNetHandler(self.Handle_IntelUpgradeRsp)
    self.Handle_IntelUpgradeRsp = nil
  end
  if self.Handle_IntelTimedItemOutput then
    _SP.NetWork:UnRegisterNetHandler(self.Handle_IntelTimedItemOutput)
    self.Handle_IntelTimedItemOutput = nil
  end
  if self._bind_intel_income_changed then
    local HouseModule = self:GetOtherSubModule("House")
    if HouseModule then
      HouseModule:UnRegisterIntelIncomeChangedDelegate(self._bind_intel_income_changed)
    end
    self._bind_intel_income_changed = nil
  end
  if self._money_delegate_id then
    local moneyDelegate = _SP.NetWork:GetMoneyDelegate(_SP.DataManager.DataEnumTypeConfig.MoneyType.HouseCoins)
    if moneyDelegate then
      moneyDelegate:UnRegister(self._money_delegate_id)
    end
    self._money_delegate_id = nil
  end
  self._house_coins_consume_rate_per_minute = 0
  if self._delegate_intel_center_info then
    self._delegate_intel_center_info:RemoveAll()
    self._delegate_intel_center_info = nil
  end
  if self._delegate_intel_upgrade then
    self._delegate_intel_upgrade:RemoveAll()
    self._delegate_intel_upgrade = nil
  end
  if self._delegate_claim_intel_income then
    self._delegate_claim_intel_income:RemoveAll()
    self._delegate_claim_intel_income = nil
  end
  if self._delegate_intelUpgradeRsp then
    self._delegate_intelUpgradeRsp:RemoveAll()
    self._delegate_intelUpgradeRsp = nil
  end
  if self._delegate_intelCoinEarned then
    self._delegate_intelCoinEarned:RemoveAll()
    self._delegate_intelCoinEarned = nil
  end
  if self._delegate_intelTimedItemOutput then
    self._delegate_intelTimedItemOutput:RemoveAll()
    self._delegate_intelTimedItemOutput = nil
  end
  if nil ~= self._data_waiting_handle then
    self._data_waiting_handle:OnWaitingOver()
    self._data_waiting_handle = nil
  end
end

function s_CSM_IC_Collect:RegisterIntelCenterInfoDelegate(luaObject, callback)
  return self._delegate_intel_center_info:Register(luaObject, callback)
end

function s_CSM_IC_Collect:UnRegisterIntelCenterInfoDelegate(bindID)
  if self._delegate_intel_center_info then
    self._delegate_intel_center_info:UnRegister(bindID)
  end
end

function s_CSM_IC_Collect:RegisterIntelUpgradeDelegate(luaObject, callback)
  return self._delegate_intel_upgrade:Register(luaObject, callback)
end

function s_CSM_IC_Collect:UnRegisterIntelUpgradeDelegate(bindID)
  if self._delegate_intel_upgrade then
    self._delegate_intel_upgrade:UnRegister(bindID)
  end
end

function s_CSM_IC_Collect:RegisterClaimIntelIncomeDelegate(luaObject, callback)
  return self._delegate_claim_intel_income:Register(luaObject, callback)
end

function s_CSM_IC_Collect:UnRegisterClaimIntelIncomeDelegate(bindID)
  if self._delegate_claim_intel_income then
    self._delegate_claim_intel_income:UnRegister(bindID)
  end
end

function s_CSM_IC_Collect:RegisterIntelUpgradeRspDelegate(luaObject, callback)
  return self._delegate_intelUpgradeRsp:Register(luaObject, callback)
end

function s_CSM_IC_Collect:UnRegisterIntelUpgradeRspDelegate(bindID)
  if self._delegate_intelUpgradeRsp then
    self._delegate_intelUpgradeRsp:UnRegister(bindID)
  end
end

function s_CSM_IC_Collect:RegisterIntelCoinEarnedDelegate(luaObject, callback)
  return self._delegate_intelCoinEarned:Register(luaObject, callback)
end

function s_CSM_IC_Collect:UnRegisterIntelCoinEarnedDelegate(bindID)
  if self._delegate_intelCoinEarned then
    self._delegate_intelCoinEarned:UnRegister(bindID)
  end
end

function s_CSM_IC_Collect:RegisterIntelTimedItemOutputDelegate(luaObject, callback)
  return self._delegate_intelTimedItemOutput:Register(luaObject, callback)
end

function s_CSM_IC_Collect:UnRegisterIntelTimedItemOutputDelegate(bindID)
  if self._delegate_intelTimedItemOutput then
    self._delegate_intelTimedItemOutput:UnRegister(bindID)
  end
end

function s_CSM_IC_Collect:Req_IntelCenterInfo()
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_INTEL_CENTER_INFO_REQ, {}, false)
end

function s_CSM_IC_Collect:Req_IntelUpgrade()
  if self:IsMaxLevel() then
    _SP.Logger.LogWarn("s_CSM_IC_Collect:Req_IntelUpgrade \229\183\178\230\187\161\231\186\167")
    return false
  end
  local currentExp = self:GetCurrentExp()
  local requiredExp = self:GetUpgradeRequiredExp()
  if currentExp < requiredExp then
    _SP.Logger.LogWarn("s_CSM_IC_Collect:Req_IntelUpgrade \231\187\143\233\170\140\228\184\141\232\182\179")
    return false
  end
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_INTEL_UPGRADE_REQ, {}, false)
  return true
end

function s_CSM_IC_Collect:OnRecv_IntelCenterInfo(msg)
  if 0 ~= msg.result then
    self.ParentSubModule:OnProtocolErrorCode("s_CSM_IC_Collect:OnRecv_IntelCenterInfo", msg.result)
    return
  end
  self._intel_level = msg.intel_level
  if msg.pending_income ~= nil then
    self._PendingIncomeBase = msg.pending_income
  end
  if nil ~= msg.timed_item_pending_list then
    self._PendingTimedItemTotal = self:_SumIntelCoinFromTimedList(msg.timed_item_pending_list)
  end
  self._currentExp = msg.total_intel_coin_earned or 0
  self._timed_output_chars = msg.timed_output_char_list or {}
  self:_RecomputeIntelRate()
  if nil ~= self._data_waiting_handle then
    self._data_waiting_handle:OnWaitingOver()
    self._data_waiting_handle = nil
  end
  self._delegate_intel_center_info:Broadcast(msg)
end

function s_CSM_IC_Collect:OnRecv_IntelCoinEarned(msg)
  _SP.Logger.Log("s_CSM_IC_Collect:OnRecv_IntelCoinEarned total_intel_coin_earned=%d", msg.total_intel_coin_earned)
  self._currentExp = msg.total_intel_coin_earned
  self._delegate_intelCoinEarned:Broadcast(msg)
end

function s_CSM_IC_Collect:OnRecv_IntelUpgradeRsp(msg)
  if 0 ~= msg.result then
    self.ParentSubModule:OnProtocolErrorCode("s_CSM_IC_Collect:OnRecv_IntelUpgradeRsp", msg.result)
    return
  end
  _SP.Logger.Log("s_CSM_IC_Collect:OnRecv_IntelUpgradeRsp new_level=%d", msg.new_level)
  self._intel_level = msg.new_level
  self._currentExp = msg.total_intel_coin_earned
  self._delegate_intelUpgradeRsp:Broadcast(msg)
end

function s_CSM_IC_Collect:OnNotify_ClaimIntelIncome(msg)
  _SP.Logger.Log("s_CSM_IC_Collect:OnNotify_ClaimIntelIncome total_income=%d", msg.total_income)
  self._PendingIncomeBase = 0
  self._PendingTimedItemTotal = 0
  self._delegate_claim_intel_income:Broadcast(msg)
end

function s_CSM_IC_Collect:OnRecv_IntelTimedItemOutput(msg)
  _SP.Logger.Log("s_CSM_IC_Collect:OnRecv_IntelTimedItemOutput")
  if msg and msg.timed_item_pending_list ~= nil then
    self._PendingTimedItemTotal = self:_SumIntelCoinFromTimedList(msg.timed_item_pending_list)
  end
  self._timed_output_chars = msg and msg.timed_output_char_list or {}
  self:_RecomputeIntelRate()
  self._delegate_intelTimedItemOutput:Broadcast(msg)
end

function s_CSM_IC_Collect:OnHouseInfoTimedDataUpdate(timedItemPendingList, timedOutputCharList)
  if nil ~= timedItemPendingList then
    self._PendingTimedItemTotal = self:_SumIntelCoinFromTimedList(timedItemPendingList)
  end
  self._timed_output_chars = timedOutputCharList or {}
  self:_RecomputeIntelRate()
  self._delegate_intelTimedItemOutput:Broadcast()
end

function s_CSM_IC_Collect:GetIntelLevel()
  return self._intel_level
end

function s_CSM_IC_Collect:GetPendingIncomeBase()
  return self._PendingIncomeBase
end

function s_CSM_IC_Collect:GetPendingTimedItemTotal()
  return self._PendingTimedItemTotal
end

function s_CSM_IC_Collect:GetTotalPendingIncome()
  return self._PendingIncomeBase + self._PendingTimedItemTotal
end

function s_CSM_IC_Collect:_SumIntelCoinFromTimedList(list)
  if nil == list then
    return 0
  end
  local intelCoinItemID = self.ParentSubModule:GetIntelCoinItemID()
  local total = 0
  for _, entry in ipairs(list) do
    if entry.item_id == intelCoinItemID then
      total = total + (entry.count or 0)
    end
  end
  return total
end

function s_CSM_IC_Collect:GetCurrentExp()
  return self._currentExp
end

function s_CSM_IC_Collect:GetUpgradeRequiredExp()
  local row = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_IntelLevel, self._intel_level + 1)
  return row and row.UpgradeCost or 0
end

function s_CSM_IC_Collect:IsMaxLevel()
  local row = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_IntelLevel, self._intel_level + 1)
  return nil == row
end

function s_CSM_IC_Collect:GetCurrTotalPerTimeUnitIntelOutput()
  local IntervalMin = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.P_IntelCenterConfig, _SP.DataManager.DataEnumTypeConfig.IntelCommType.IntelIncomeInterval)) or 1
  if IntervalMin <= 0 then
    IntervalMin = 1
  end
  local HouseModule = self:GetOtherSubModule("House")
  if not HouseModule then
    return 0, IntervalMin
  end
  local HouseTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HouseTable)
  local IntelHouseTypeSet = HouseModule.SubModuleConfig.IntelHouseTypeSet
  local HouseIDList = {}
  for _, HouseRow in pairs(HouseTable) do
    local HouseID = HouseRow.ID
    local HouseData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HouseTable, HouseID)
    if HouseData and IntelHouseTypeSet[HouseData.HouseType] == true and HouseModule:IsOwnedHouse(HouseID) then
      HouseIDList[#HouseIDList + 1] = HouseID
    end
  end
  table.sort(HouseIDList)
  local TotalPerTimeUnitIntelOutput = 0
  for _, HouseID in ipairs(HouseIDList) do
    local PerMin = HouseModule:GetEffectiveIntelIncomePerMinute(HouseID)
    local EffectRate = self:GetIntelEffectRatePerHourForHouse(HouseID)
    TotalPerTimeUnitIntelOutput = TotalPerTimeUnitIntelOutput + PerMin * IntervalMin + EffectRate * IntervalMin / 60
  end
  return TotalPerTimeUnitIntelOutput, IntervalMin
end

function s_CSM_IC_Collect:GetIntelTotalEffectRatePerHour()
  return self._intel_rate_total_effect * 3600
end

function s_CSM_IC_Collect:GetIntelEffectRatePerHourForHouse(houseID)
  return (self._intel_rate_per_house_effect[houseID] or 0) * 3600
end

function s_CSM_IC_Collect:GetHouseCoinsConsumeRatePerMinute()
  return self._house_coins_consume_rate_per_minute or 0
end

function s_CSM_IC_Collect:_OnHouseCoinsChange()
  self:_RecomputeIntelRate()
end

function s_CSM_IC_Collect:_RecomputeIntelRate()
  self._intel_rate_total_effect = 0
  self._intel_rate_per_house_effect = {}
  self._house_coins_consume_rate_per_minute = 0
  local intelCoinItemID = self.ParentSubModule:GetIntelCoinItemID()
  local TimedOutputType = _SP.DataManager.DataEnumTypeConfig.HouseEffectValue.TimedItemOutput
  local effects = {}
  for _, char in ipairs(self._timed_output_chars or {}) do
    if char and char.effect_list then
      for _, e in ipairs(char.effect_list) do
        local row = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HouseGlobalEffectTable, e.effect_id)
        if row and row.EffectTargetType == TimedOutputType then
          local parsed = lt_BW_H_TimedItemOutputValue:Parse(row)
          if parsed then
            effects[#effects + 1] = {
              row = row,
              parsed = parsed,
              first_tick = (e.last_reward_time or 0) + parsed.interval_seconds,
              house_id = char.house_id
            }
          end
        end
      end
    end
  end
  table.sort(effects, function(a, b)
    return a.first_tick < b.first_tick
  end)
  local balance = _SP.NetWork:GetMoneyAmount(_SP.DataManager.DataEnumTypeConfig.MoneyType.HouseCoins) or 0
  local houseCoinsMoneyType = _SP.DataManager.DataEnumTypeConfig.MoneyType.HouseCoins
  for _, item in ipairs(effects) do
    local p = item.parsed
    local isFree = 0 == p.consume_amount and 0 == p.consume_money_id
    local canProduce
    if isFree then
      canProduce = true
    elseif balance >= p.consume_amount then
      balance = balance - p.consume_amount
      canProduce = true
    else
      canProduce = false
    end
    if canProduce and p.produce_item_id == intelCoinItemID and p.interval_seconds > 0 then
      local addPerSec = p.produce_amount / p.interval_seconds
      self._intel_rate_total_effect = self._intel_rate_total_effect + addPerSec
      local houseID = item.house_id
      self._intel_rate_per_house_effect[houseID] = (self._intel_rate_per_house_effect[houseID] or 0) + addPerSec
      if p.consume_money_id == houseCoinsMoneyType and p.consume_amount > 0 then
        self._house_coins_consume_rate_per_minute = self._house_coins_consume_rate_per_minute + p.consume_amount / p.interval_seconds * 60
      end
    end
  end
end

return s_CSM_IC_Collect
