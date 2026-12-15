local s_CSM_S_CumulativeSignGiftStore = _SP.MakeClass("Module/CommonSubModule/SubModule_StoreV2/ModuleSystem/s_CSM_S_StoreBaseCore")
local PURCHASE_STATE_UNKNOWN = "Unknown"
local PURCHASE_STATE_UNPURCHASED = "Unpurchased"
local PURCHASE_STATE_PURCHASED = "Purchased"
local STATE_SOURCE_NONE = "None"
local STATE_SOURCE_AUTHORITATIVE = "Authoritative"
local MAX_MILESTONE_COUNT = 5
local MAX_ITEMS_PER_MILESTONE = 2

local function _SortRewardByDay(a, b)
  if a.Day == b.Day then
    return a.ID < b.ID
  end
  return a.Day < b.Day
end

local function _SortGiftByWindow(a, b)
  local aTimestamp = a.OnShelfTimestamp or 0
  local bTimestamp = b.OnShelfTimestamp or 0
  if aTimestamp == bTimestamp then
    return a.ID < b.ID
  end
  return aTimestamp < bTimestamp
end

local function _ToPositiveInteger(value)
  local numberValue = tonumber(value)
  if nil == numberValue or numberValue <= 0 or numberValue ~= math.floor(numberValue) then
    return nil
  end
  return numberValue
end

local function _CopyArray(source)
  local result = {}
  if type(source) ~= "table" then
    return result
  end
  for index, value in ipairs(source) do
    result[index] = value
  end
  return result
end

local function _NormalizeClaimedDays(source)
  local result = {}
  if type(source) ~= "table" then
    return result
  end
  for key, value in pairs(source) do
    if type(key) == "number" and true == value then
      result[key] = true
    else
      local day = _ToPositiveInteger(value)
      if nil ~= day then
        result[day] = true
      end
    end
  end
  return result
end

local function _ToPositiveTimestamp(value)
  local timestamp = tonumber(value)
  if nil == timestamp or timestamp <= 0 then
    return nil
  end
  return timestamp
end

local function _BuildClaimedDaysFromServerRewards(rewards)
  local claimedDays = {}
  if type(rewards) ~= "table" then
    return claimedDays
  end
  for _, reward in ipairs(rewards) do
    local day = type(reward) == "table" and _ToPositiveInteger(reward.day) or nil
    if nil ~= day and reward.claimed == true then
      claimedDays[day] = true
    end
  end
  return claimedDays
end

function s_CSM_S_CumulativeSignGiftStore:_OnPostConstruct()
  self._GiftByID = {}
  self._GiftIDByChargeID = {}
  self._RewardsByGiftID = {}
  self._SortedGiftList = {}
  self._GiftCount = 0
  self._ConfigErrorCount = 0
  self._StateByGiftID = {}
  self._AuthoritativeGiftIDSet = {}
  self._AuthoritativeListReady = false
  self._InitialListRequested = false
  self._ListRequestPending = false
  self._ListRequestRefreshQueued = false
  self._ClaimRequestPendingGiftID = nil
  self._NetHandlerListRsp = nil
  self._NetHandlerClaimRsp = nil
  self._NetHandlerDeliverNtf = nil
  self._NetHandlerRefreshNtf = nil
  self._RedDotUIModule = nil
  self._RewardRedDotConfigType = nil
end

function s_CSM_S_CumulativeSignGiftStore:_GetLogTag()
  return "s_CSM_S_CumulativeSignGiftStore"
end

function s_CSM_S_CumulativeSignGiftStore:_GetChargeType()
  local chargeTypeConfig = _SP.DataManager.DataEnumTypeConfig.ChargeType
  return chargeTypeConfig and chargeTypeConfig.CumulativeSignGift or nil
end

function s_CSM_S_CumulativeSignGiftStore:_OnPostInitialize()
  self:_LoadConfig()
  self:_InitializeRewardRedDots()
  self:_ReqGoodsList()
end

function s_CSM_S_CumulativeSignGiftStore:_ClearGoods()
end

function s_CSM_S_CumulativeSignGiftStore:_ReqGoodsList(bForce)
  if not _SP.NetWork:IsNetMode() then
    _SP.Logger.LogWarn("%s:_ReqGoodsList skip, not net mode", self._LogTag)
    return false
  end
  if self._ListRequestPending then
    if bForce then
      self._ListRequestRefreshQueued = true
    end
    _SP.Logger.LogFormat("%s:_ReqGoodsList skip, request pending", self._LogTag)
    return false
  end
  if self._InitialListRequested and not bForce then
    _SP.Logger.LogFormat("%s:_ReqGoodsList skip duplicate initial request", self._LogTag)
    return false
  end
  self._InitialListRequested = true
  self._ListRequestPending = true
  _SP.Logger.LogFormat("%s:_ReqGoodsList send SIGN_GIFT_LIST_REQ force[%s]", self._LogTag, tostring(true == bForce))
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_SIGN_GIFT_LIST_REQ, {}, false, false, nil)
  return true
end

function s_CSM_S_CumulativeSignGiftStore:_RegisterNetHandlers()
  self._NetHandlerListRsp = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_SIGN_GIFT_LIST_RSP.cmd, self, self.OnRecvSignGiftList)
  self._NetHandlerClaimRsp = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_SIGN_GIFT_CLAIM_RSP.cmd, self, self.OnRecvSignGiftClaim)
  self._NetHandlerDeliverNtf = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_SIGN_GIFT_DELIVER_NTF.cmd, self, self.OnRecvSignGiftDeliver)
  self._NetHandlerRefreshNtf = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_SIGN_GIFT_REFRESH_NTF.cmd, self, self.OnRecvSignGiftRefresh)
  _SP.Logger.LogFormat("%s:_RegisterNetHandlers register 4 net handlers done", self._LogTag)
end

function s_CSM_S_CumulativeSignGiftStore:_UnRegisterNetHandlers()
  if self._NetHandlerListRsp then
    _SP.NetWork:UnRegisterNetHandler(self._NetHandlerListRsp)
    self._NetHandlerListRsp = nil
  end
  if self._NetHandlerClaimRsp then
    _SP.NetWork:UnRegisterNetHandler(self._NetHandlerClaimRsp)
    self._NetHandlerClaimRsp = nil
  end
  if self._NetHandlerDeliverNtf then
    _SP.NetWork:UnRegisterNetHandler(self._NetHandlerDeliverNtf)
    self._NetHandlerDeliverNtf = nil
  end
  if self._NetHandlerRefreshNtf then
    _SP.NetWork:UnRegisterNetHandler(self._NetHandlerRefreshNtf)
    self._NetHandlerRefreshNtf = nil
  end
  _SP.Logger.LogFormat("%s:_UnRegisterNetHandlers done", self._LogTag)
end

function s_CSM_S_CumulativeSignGiftStore:OnRecvSignGiftList(Msg)
  self._ListRequestPending = false
  local bRefreshQueued = self._ListRequestRefreshQueued
  self._ListRequestRefreshQueued = false
  if type(Msg) ~= "table" then
    _SP.Logger.LogError("%s:OnRecvSignGiftList invalid message", self._LogTag)
    if bRefreshQueued then
      self:_ReqGoodsList(true)
    end
    return
  end
  if 0 ~= Msg.result then
    _SP.Logger.LogError("%s:OnRecvSignGiftList result = %q", self._LogTag, _SP.NetWork:GetErrorMessage(Msg.result))
    if bRefreshQueued then
      self:_ReqGoodsList(true)
    end
    return
  end
  self:_ReplaceAuthoritativeGiftList(Msg.gifts)
  if bRefreshQueued then
    self:_ReqGoodsList(true)
  end
end

function s_CSM_S_CumulativeSignGiftStore:OnRecvSignGiftClaim(Msg)
  local pendingGiftID = self._ClaimRequestPendingGiftID
  self._ClaimRequestPendingGiftID = nil
  if type(Msg) ~= "table" then
    _SP.Logger.LogError("%s:OnRecvSignGiftClaim invalid message pendingGiftID[%s]", self._LogTag, tostring(pendingGiftID))
    return
  end
  if 0 ~= Msg.result then
    _SP.Logger.LogError("%s:OnRecvSignGiftClaim result = %q pendingGiftID[%s]", self._LogTag, _SP.NetWork:GetErrorMessage(Msg.result), tostring(pendingGiftID))
    return
  end
  if "table" ~= type(Msg.gift) then
    _SP.Logger.LogError("%s:OnRecvSignGiftClaim success response missing gift, re-request list", self._LogTag)
    self:_ReqGoodsList(true)
    return
  end
  local responseGiftID = _ToPositiveInteger(Msg.gift.gift_id)
  if nil ~= pendingGiftID and responseGiftID ~= pendingGiftID then
    _SP.Logger.LogWarn("%s:OnRecvSignGiftClaim GiftID mismatch pending[%s] response[%s]", self._LogTag, tostring(pendingGiftID), tostring(responseGiftID))
    self:_ReqGoodsList(true)
    return
  end
  if not self:_ApplyServerGiftInfo(Msg.gift) then
    self:_ReqGoodsList(true)
    return
  end
  _SP.Logger.LogFormat("%s:OnRecvSignGiftClaim success GiftID[%s] itemCount[%s]", self._LogTag, tostring(responseGiftID), tostring("table" == type(Msg.got_items) and #Msg.got_items or 0))
  if "table" == type(Msg.got_items) and #Msg.got_items > 0 then
    _SP.Logger.LogTable(self._LogTag .. ":OnRecvSignGiftClaim got_items", Msg.got_items)
  end
end

function s_CSM_S_CumulativeSignGiftStore:OnRecvSignGiftDeliver(Msg)
  if type(Msg) ~= "table" or "table" ~= type(Msg.gift) then
    _SP.Logger.LogError("%s:OnRecvSignGiftDeliver invalid message", self._LogTag)
    return
  end
  self:_ApplyServerGiftInfo(Msg.gift)
  if "table" == type(Msg.got_items) and #Msg.got_items > 0 then
    _SP.Logger.LogTable(self._LogTag .. ":OnRecvSignGiftDeliver got_items", Msg.got_items)
  end
end

function s_CSM_S_CumulativeSignGiftStore:OnRecvSignGiftRefresh(Msg)
  if type(Msg) == "table" and "table" == type(Msg.gift) then
    self:_ApplyServerGiftInfo(Msg.gift)
  else
    _SP.Logger.LogWarn("%s:OnRecvSignGiftRefresh missing gift, re-request list", self._LogTag)
  end
  self:_ReqGoodsList(true)
end

function s_CSM_S_CumulativeSignGiftStore:OnStoreReconnect(currentStoreType)
  self._ListRequestPending = false
  self._ListRequestRefreshQueued = false
  self._ClaimRequestPendingGiftID = nil
  _SP.Logger.LogFormat("%s:OnStoreReconnect force re-request list currentStoreType[%s]", self._LogTag, tostring(currentStoreType))
  self:_ReqGoodsList(true)
end

function s_CSM_S_CumulativeSignGiftStore:_GetConfigTable(tableName)
  local tableTypes = _SP.DataManager.DBConfig and _SP.DataManager.DBConfig.TableType
  local tableType = tableTypes and tableTypes[tableName]
  if nil == tableType then
    _SP.Logger.LogCfgError(tableName, nil, nil, "%s:_GetConfigTable table is not registered: %s", self._LogTag, tableName)
    return nil
  end
  local tableData = _SP.DataManager:GetTable(tableType)
  if nil == tableData then
    _SP.Logger.LogCfgError(tableName, nil, nil, "%s:_GetConfigTable table data is nil: %s", self._LogTag, tableName)
  end
  return tableData
end

function s_CSM_S_CumulativeSignGiftStore:_ParseConfigTime(timeText, timeType, giftID, fieldName)
  if type(timeText) ~= "string" or "" == timeText then
    _SP.Logger.LogCfgError("P_CumulativeSignGiftTable", giftID, fieldName, "%s invalid empty time GiftID[%s] field[%s]", self._LogTag, tostring(giftID), fieldName)
    return nil
  end
  if nil ~= timeType and 0 ~= timeType and 1 ~= timeType then
    _SP.Logger.LogCfgError("P_CumulativeSignGiftTable", giftID, "TimeType", "%s invalid TimeType GiftID[%s] TimeType[%s]", self._LogTag, tostring(giftID), tostring(timeType))
    return nil
  end
  local normalizedTimeType = 1 == timeType and 1 or nil
  local converted = _SP.GameTimeClockSystem:ConvertTimeByTimeType(timeText, normalizedTimeType)
  local timestamp = _SP.GameTimeClockSystem:TimeStringToStamp(converted)
  if nil == timestamp or timestamp <= 0 then
    _SP.Logger.LogCfgError("P_CumulativeSignGiftTable", giftID, fieldName, "%s invalid time GiftID[%s] field[%s] value[%s]", self._LogTag, tostring(giftID), fieldName, tostring(timeText))
    return nil
  end
  return timestamp
end

function s_CSM_S_CumulativeSignGiftStore:_ValidateRewards(rewardRows, giftID)
  if 0 == #rewardRows then
    _SP.Logger.LogCfgError("P_CumulativeSignGiftRewardTable", giftID, "GiftID", "%s no reward rows GiftID[%s]", self._LogTag, tostring(giftID))
    return nil
  end
  if #rewardRows > MAX_MILESTONE_COUNT then
    _SP.Logger.LogCfgError("P_CumulativeSignGiftRewardTable", giftID, "GiftID", "%s too many milestones GiftID[%s] count[%s] max[%s]", self._LogTag, tostring(giftID), tostring(#rewardRows), tostring(MAX_MILESTONE_COUNT))
    return nil
  end
  local result = {}
  local daySet = {}
  local rewardIDSet = {}
  for _, rewardRow in ipairs(rewardRows) do
    local rewardID = _ToPositiveInteger(rewardRow.ID)
    local day = _ToPositiveInteger(rewardRow.Day)
    local items = rewardRow.Items
    if nil == rewardID or rewardIDSet[rewardID] then
      _SP.Logger.LogCfgError("P_CumulativeSignGiftRewardTable", rewardRow.ID, "ID", "%s invalid or duplicate reward row GiftID[%s] RewardID[%s]", self._LogTag, tostring(giftID), tostring(rewardRow.ID))
      return nil
    end
    if nil == day or daySet[day] then
      _SP.Logger.LogCfgError("P_CumulativeSignGiftRewardTable", rewardID, "Day", "%s invalid or duplicate day GiftID[%s] RewardID[%s] Day[%s]", self._LogTag, tostring(giftID), tostring(rewardID), tostring(rewardRow.Day))
      return nil
    end
    if type(items) ~= "table" or 0 == #items or #items > MAX_ITEMS_PER_MILESTONE then
      _SP.Logger.LogCfgError("P_CumulativeSignGiftRewardTable", rewardID, "Items", "%s invalid item count GiftID[%s] RewardID[%s] count[%s] max[%s]", self._LogTag, tostring(giftID), tostring(rewardID), tostring(type(items) == "table" and #items or 0), tostring(MAX_ITEMS_PER_MILESTONE))
      return nil
    end
    for itemIndex, itemText in ipairs(items) do
      local itemIDText, itemCountText
      if type(itemText) == "string" then
        itemIDText, itemCountText = string.match(itemText, "^(%d+)=(%d+)$")
      end
      local itemID = tonumber(itemIDText)
      local itemCount = tonumber(itemCountText)
      if nil == itemID or itemID <= 0 or nil == itemCount or itemCount <= 0 then
        _SP.Logger.LogCfgError("P_CumulativeSignGiftRewardTable", rewardID, "Items", "%s invalid reward item GiftID[%s] RewardID[%s] ItemIndex[%s] Value[%s]", self._LogTag, tostring(giftID), tostring(rewardID), tostring(itemIndex), tostring(itemText))
        return nil
      end
    end
    rewardIDSet[rewardID] = true
    daySet[day] = true
    result[#result + 1] = {
      ID = rewardID,
      GiftID = giftID,
      Day = day,
      Items = _CopyArray(items),
      Jackpot = true == rewardRow.Jackpot
    }
  end
  table.sort(result, _SortRewardByDay)
  return result
end

function s_CSM_S_CumulativeSignGiftStore:_LoadConfig()
  self._GiftByID = {}
  self._GiftIDByChargeID = {}
  self._RewardsByGiftID = {}
  self._SortedGiftList = {}
  self._GiftCount = 0
  self._ConfigErrorCount = 0
  if self.ChargeType == nil then
    _SP.Logger.LogCfgError("P_ChargeTable", nil, "ChargeType", "%s ChargeType.CumulativeSignGift is not exported", self._LogTag)
    return
  end
  local giftTable = self:_GetConfigTable("P_CumulativeSignGiftTable")
  local rewardTable = self:_GetConfigTable("P_CumulativeSignGiftRewardTable")
  local chargeTable = self:_GetConfigTable("P_ChargeTable")
  if nil == giftTable or nil == rewardTable or nil == chargeTable then
    return
  end
  local chargeIDsByGiftID = {}
  for rowKey, chargeRow in pairs(chargeTable) do
    if chargeRow.Charge_Type == self.ChargeType then
      local chargeID = _ToPositiveInteger(chargeRow.ID or rowKey)
      local chargeGiftID = _ToPositiveInteger(chargeRow.Sub_ID)
      if nil == chargeID or nil == chargeGiftID then
        self._ConfigErrorCount = self._ConfigErrorCount + 1
        _SP.Logger.LogCfgError("P_ChargeTable", chargeRow.ID or rowKey, nil, "%s invalid cumulative sign gift charge ChargeID[%s] SubID[%s]", self._LogTag, tostring(chargeRow.ID or rowKey), tostring(chargeRow.Sub_ID))
      else
        local chargeIDs = chargeIDsByGiftID[chargeGiftID]
        if nil == chargeIDs then
          chargeIDs = {}
          chargeIDsByGiftID[chargeGiftID] = chargeIDs
        end
        chargeIDs[#chargeIDs + 1] = chargeID
      end
    end
  end
  local rawRewardsByGiftID = {}
  for rowKey, rewardRow in pairs(rewardTable) do
    local rewardGiftID = _ToPositiveInteger(rewardRow.GiftID)
    if nil == rewardGiftID then
      self._ConfigErrorCount = self._ConfigErrorCount + 1
      _SP.Logger.LogCfgError("P_CumulativeSignGiftRewardTable", rewardRow.ID or rowKey, "GiftID", "%s invalid reward link RewardID[%s] GiftID[%s]", self._LogTag, tostring(rewardRow.ID or rowKey), tostring(rewardRow.GiftID))
    else
      local rows = rawRewardsByGiftID[rewardGiftID]
      if nil == rows then
        rows = {}
        rawRewardsByGiftID[rewardGiftID] = rows
      end
      rows[#rows + 1] = rewardRow
    end
  end
  local candidates = {}
  local seenGiftID = {}
  local duplicateGiftID = {}
  for rowKey, giftRow in pairs(giftTable) do
    local giftID = _ToPositiveInteger(giftRow.ID)
    local bValid = nil ~= giftID and not seenGiftID[giftID]
    if not bValid then
      if nil ~= giftID and seenGiftID[giftID] then
        duplicateGiftID[giftID] = true
      end
      self._ConfigErrorCount = self._ConfigErrorCount + 1
      _SP.Logger.LogCfgError("P_CumulativeSignGiftTable", giftRow.ID or rowKey, "ID", "%s invalid or duplicate gift GiftID[%s]", self._LogTag, tostring(giftRow.ID))
    else
      seenGiftID[giftID] = true
      local chargeIDs = chargeIDsByGiftID[giftID] or {}
      local chargeID = 1 == #chargeIDs and chargeIDs[1] or nil
      if nil == chargeID then
        bValid = false
        self._ConfigErrorCount = self._ConfigErrorCount + 1
        _SP.Logger.LogCfgError("P_ChargeTable", giftID, "Sub_ID", "%s cumulative sign gift charge relation must be unique GiftID[%s] MatchCount[%s] FirstChargeID[%s]", self._LogTag, tostring(giftID), tostring(#chargeIDs), tostring(chargeIDs[1]))
      end
      local bPermanent = (nil == giftRow.OnShelfTime or giftRow.OnShelfTime == "") and (nil == giftRow.PurchaseEndTime or "" == giftRow.PurchaseEndTime) and (nil == giftRow.TakeDownTime or "" == giftRow.TakeDownTime)
      local onShelfTimestamp, purchaseEndTimestamp, takeDownTimestamp
      if not bPermanent then
        onShelfTimestamp = self:_ParseConfigTime(giftRow.OnShelfTime, giftRow.TimeType, giftID, "OnShelfTime")
        purchaseEndTimestamp = self:_ParseConfigTime(giftRow.PurchaseEndTime, giftRow.TimeType, giftID, "PurchaseEndTime")
        takeDownTimestamp = self:_ParseConfigTime(giftRow.TakeDownTime, giftRow.TimeType, giftID, "TakeDownTime")
        if nil == onShelfTimestamp or nil == purchaseEndTimestamp or nil == takeDownTimestamp or onShelfTimestamp >= purchaseEndTimestamp or purchaseEndTimestamp > takeDownTimestamp then
          bValid = false
          self._ConfigErrorCount = self._ConfigErrorCount + 1
          _SP.Logger.LogCfgError("P_CumulativeSignGiftTable", giftID, nil, "%s invalid time order GiftID[%s] OnShelf[%s] PurchaseEnd[%s] TakeDown[%s]", self._LogTag, tostring(giftID), tostring(giftRow.OnShelfTime), tostring(giftRow.PurchaseEndTime), tostring(giftRow.TakeDownTime))
        end
      end
      local rewards = self:_ValidateRewards(rawRewardsByGiftID[giftID] or {}, giftID)
      if nil == rewards then
        bValid = false
        self._ConfigErrorCount = self._ConfigErrorCount + 1
      end
      if bValid then
        candidates[#candidates + 1] = {
          ID = giftID,
          ChargeID = chargeID,
          bPermanent = bPermanent,
          OnShelfTime = giftRow.OnShelfTime,
          PurchaseEndTime = giftRow.PurchaseEndTime,
          TakeDownTime = giftRow.TakeDownTime,
          OnShelfTimestamp = onShelfTimestamp,
          PurchaseEndTimestamp = purchaseEndTimestamp,
          TakeDownTimestamp = takeDownTimestamp,
          TimeType = giftRow.TimeType or 0,
          Title = giftRow.Title,
          SubTitle = giftRow.SubTitle,
          DiscountLabel = giftRow.DiscountLabel,
          InfoID = giftRow.InfoID,
          Rewards = rewards
        }
      end
    end
  end
  for rewardGiftID, rewardRows in pairs(rawRewardsByGiftID) do
    if not seenGiftID[rewardGiftID] then
      for _, rewardRow in ipairs(rewardRows) do
        self._ConfigErrorCount = self._ConfigErrorCount + 1
        _SP.Logger.LogCfgError("P_CumulativeSignGiftRewardTable", rewardRow.ID, "GiftID", "%s orphan reward RewardID[%s] GiftID[%s]", self._LogTag, tostring(rewardRow.ID), tostring(rewardGiftID))
      end
    end
  end
  for chargeGiftID, chargeIDs in pairs(chargeIDsByGiftID) do
    if not seenGiftID[chargeGiftID] then
      for _, chargeID in ipairs(chargeIDs) do
        self._ConfigErrorCount = self._ConfigErrorCount + 1
        _SP.Logger.LogCfgError("P_ChargeTable", chargeID, "Sub_ID", "%s orphan cumulative sign gift charge ChargeID[%s] GiftID[%s]", self._LogTag, tostring(chargeID), tostring(chargeGiftID))
      end
    end
  end
  table.sort(candidates, _SortGiftByWindow)
  local invalidGiftID = duplicateGiftID
  local chargeOwner = {}
  for index, gift in ipairs(candidates) do
    local previousOwner = chargeOwner[gift.ChargeID]
    if nil ~= previousOwner then
      invalidGiftID[previousOwner] = true
      invalidGiftID[gift.ID] = true
      self._ConfigErrorCount = self._ConfigErrorCount + 1
      _SP.Logger.LogCfgError("P_ChargeTable", gift.ChargeID, "ID", "%s duplicate ChargeID GiftID[%s] OtherGiftID[%s] ChargeID[%s]", self._LogTag, tostring(gift.ID), tostring(previousOwner), tostring(gift.ChargeID))
    else
      chargeOwner[gift.ChargeID] = gift.ID
    end
    if not gift.bPermanent then
      for nextIndex = index + 1, #candidates do
        local nextGift = candidates[nextIndex]
        if not nextGift.bPermanent then
          if nextGift.OnShelfTimestamp >= gift.TakeDownTimestamp then
            break
          end
          invalidGiftID[gift.ID] = true
          invalidGiftID[nextGift.ID] = true
          self._ConfigErrorCount = self._ConfigErrorCount + 1
          _SP.Logger.LogCfgError("P_CumulativeSignGiftTable", gift.ID, nil, "%s overlapping windows GiftID[%s] OtherGiftID[%s]", self._LogTag, tostring(gift.ID), tostring(nextGift.ID))
        end
      end
    end
  end
  for _, gift in ipairs(candidates) do
    if not invalidGiftID[gift.ID] then
      local rewards = gift.Rewards
      gift.Rewards = nil
      self._GiftByID[gift.ID] = gift
      self._GiftIDByChargeID[gift.ChargeID] = gift.ID
      self._RewardsByGiftID[gift.ID] = rewards
      self._SortedGiftList[#self._SortedGiftList + 1] = gift
      self._GiftCount = self._GiftCount + 1
    end
  end
  _SP.Logger.LogFormat("%s:_LoadConfig validGiftCount[%s] errorCount[%s]", self._LogTag, tostring(self._GiftCount), tostring(self._ConfigErrorCount))
end

function s_CSM_S_CumulativeSignGiftStore:_InitializeRewardRedDots()
  self._RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  local redDotConfig = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType
  self._RewardRedDotConfigType = redDotConfig and redDotConfig.CumulativeSignGift_RewardItem or nil
  if self._RedDotUIModule == nil then
    _SP.Logger.LogWarn("%s:_InitializeRewardRedDots RedDotUI is nil", self._LogTag)
    return
  end
  if self._RewardRedDotConfigType == nil then
    _SP.Logger.LogCfgError("P_RedDotTable", nil, "NodeEnum", "%s:_InitializeRewardRedDots CumulativeSignGift_RewardItem is not exported", self._LogTag)
    return
  end
  for _, rewards in pairs(self._RewardsByGiftID) do
    for _, reward in ipairs(rewards) do
      self._RedDotUIModule:AddMultiLayerDynamicRedDotNode({
        {
          RedDotConfigType = self._RewardRedDotConfigType,
          DynamicId = reward.ID
        }
      })
    end
  end
  self:_RefreshRewardRedDots("CumulativeSignGiftStore:Initialize")
end

function s_CSM_S_CumulativeSignGiftStore:_IsRewardRedDotActive(giftID, reward, now)
  if not self._AuthoritativeListReady or self._AuthoritativeGiftIDSet[giftID] ~= true or nil == now then
    return false
  end
  local state = self._StateByGiftID[giftID]
  if not (nil ~= state and state.bAuthoritative) or state.PurchaseState ~= PURCHASE_STATE_PURCHASED then
    return false
  end
  if not state.bPermanent and (nil == state.TakeDownTimestamp or now >= state.TakeDownTimestamp) then
    return false
  end
  return reward.Day <= (state.AccumulatedDays or 0) and (nil == state.ClaimedDays or true ~= state.ClaimedDays[reward.Day])
end

function s_CSM_S_CumulativeSignGiftStore:_RefreshRewardRedDots(reason)
  if self._RedDotUIModule == nil or nil == self._RewardRedDotConfigType then
    return
  end
  local now = self:_GetCurrentTimestamp()
  for giftID, rewards in pairs(self._RewardsByGiftID) do
    for _, reward in ipairs(rewards) do
      local bActive = self:_IsRewardRedDotActive(giftID, reward, now)
      self._RedDotUIModule:SetRedDotActive(self._RewardRedDotConfigType, reward.ID, bActive, reason)
    end
  end
end

function s_CSM_S_CumulativeSignGiftStore:_GetCurrentTimestamp()
  if not _SP.GameTimeClockSystem:IsServerTimeValid() then
    return nil
  end
  return _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
end

function s_CSM_S_CumulativeSignGiftStore:_BuildStateSnapshot(giftID)
  local stored = self._StateByGiftID[giftID]
  if nil == stored then
    return {
      GiftID = giftID,
      PurchaseState = PURCHASE_STATE_UNKNOWN,
      Source = STATE_SOURCE_NONE,
      bAuthoritative = false,
      bPermanent = false,
      PurchaseTime = nil,
      AccumulatedDays = 0,
      ClaimedDays = {},
      OnShelfTimestamp = nil,
      PurchaseEndTimestamp = nil,
      TakeDownTimestamp = nil,
      bSystemDisable = false
    }
  end
  local result = {
    GiftID = stored.GiftID,
    PurchaseState = stored.PurchaseState,
    Source = stored.Source,
    bAuthoritative = stored.bAuthoritative,
    bPermanent = stored.bPermanent == true,
    PurchaseTime = stored.PurchaseTime,
    AccumulatedDays = stored.AccumulatedDays or 0,
    ClaimedDays = _NormalizeClaimedDays(stored.ClaimedDays),
    OnShelfTimestamp = stored.OnShelfTimestamp,
    PurchaseEndTimestamp = stored.PurchaseEndTimestamp,
    TakeDownTimestamp = stored.TakeDownTimestamp,
    bSystemDisable = stored.bSystemDisable == true
  }
  return result
end

function s_CSM_S_CumulativeSignGiftStore:_ApplyStateSnapshot(giftID, state, source, bSkipNotify)
  if self._GiftByID[giftID] == nil or type(state) ~= "table" then
    _SP.Logger.LogError("%s:_ApplyStateSnapshot invalid GiftID[%s] source[%s]", self._LogTag, tostring(giftID), source)
    return false
  end
  local purchaseState = state.PurchaseState or PURCHASE_STATE_UNKNOWN
  if purchaseState ~= PURCHASE_STATE_UNKNOWN and purchaseState ~= PURCHASE_STATE_UNPURCHASED and purchaseState ~= PURCHASE_STATE_PURCHASED then
    _SP.Logger.LogError("%s:_ApplyStateSnapshot invalid PurchaseState GiftID[%s] state[%s] source[%s]", self._LogTag, tostring(giftID), tostring(purchaseState), source)
    return false
  end
  local purchaseTime = tonumber(state.PurchaseTime)
  local accumulatedDays = math.max(0, math.floor(tonumber(state.AccumulatedDays) or 0))
  if purchaseState == PURCHASE_STATE_PURCHASED and nil == purchaseTime and accumulatedDays <= 0 then
    _SP.Logger.LogError("%s:_ApplyStateSnapshot purchased state lacks time/day GiftID[%s] source[%s]", self._LogTag, tostring(giftID), source)
    return false
  end
  local claimedDays = _NormalizeClaimedDays(state.ClaimedDays)
  if state.FirstDayAutoClaimed == true then
    claimedDays[1] = true
  end
  self._StateByGiftID[giftID] = {
    GiftID = giftID,
    PurchaseState = purchaseState,
    Source = source,
    bAuthoritative = source == STATE_SOURCE_AUTHORITATIVE,
    bPermanent = source == STATE_SOURCE_AUTHORITATIVE and true == self._GiftByID[giftID].bPermanent and 0 == state.OnShelfTimestamp and 0 == state.PurchaseEndTimestamp and 0 == state.TakeDownTimestamp,
    PurchaseTime = purchaseTime,
    AccumulatedDays = accumulatedDays,
    ClaimedDays = claimedDays,
    OnShelfTimestamp = _ToPositiveTimestamp(state.OnShelfTimestamp),
    PurchaseEndTimestamp = _ToPositiveTimestamp(state.PurchaseEndTimestamp),
    TakeDownTimestamp = _ToPositiveTimestamp(state.TakeDownTimestamp),
    bSystemDisable = true == state.bSystemDisable
  }
  _SP.Logger.LogFormat("%s:_ApplyStateSnapshot GiftID[%s] state[%s] source[%s] disable[%s]", self._LogTag, tostring(giftID), purchaseState, source, tostring(true == state.bSystemDisable))
  if not bSkipNotify then
    self:_RefreshRewardRedDots("CumulativeSignGiftStore:StateUpdate")
    self:_NotifyGoodsRefreshed()
  end
  return true
end

function s_CSM_S_CumulativeSignGiftStore:_ApplyServerGiftInfo(giftInfo, bSkipNotify)
  if type(giftInfo) ~= "table" then
    return false
  end
  local giftID = _ToPositiveInteger(giftInfo.gift_id)
  if nil == giftID or nil == self._GiftByID[giftID] then
    _SP.Logger.LogWarn("%s:_ApplyServerGiftInfo skip unknown GiftID[%s]", self._LogTag, tostring(giftInfo.gift_id))
    return false
  end
  return self:_ApplyStateSnapshot(giftID, {
    PurchaseState = giftInfo.purchased == true and PURCHASE_STATE_PURCHASED or PURCHASE_STATE_UNPURCHASED,
    PurchaseTime = _ToPositiveTimestamp(giftInfo.purchase_time),
    AccumulatedDays = giftInfo.total_days,
    ClaimedDays = _BuildClaimedDaysFromServerRewards(giftInfo.rewards),
    OnShelfTimestamp = giftInfo.on_shelf_time,
    PurchaseEndTimestamp = giftInfo.purchase_end_time,
    TakeDownTimestamp = giftInfo.take_down_time,
    bSystemDisable = true == giftInfo.system_disable
  }, STATE_SOURCE_AUTHORITATIVE, bSkipNotify)
end

function s_CSM_S_CumulativeSignGiftStore:_ReplaceAuthoritativeGiftList(gifts)
  for giftID, state in pairs(self._StateByGiftID) do
    if state.Source == STATE_SOURCE_AUTHORITATIVE then
      self._StateByGiftID[giftID] = nil
    end
  end
  local giftIDSet = {}
  if type(gifts) == "table" then
    for _, giftInfo in ipairs(gifts) do
      local giftID = type(giftInfo) == "table" and _ToPositiveInteger(giftInfo.gift_id) or nil
      if self:_ApplyServerGiftInfo(giftInfo, true) then
        giftIDSet[giftID] = true
      end
    end
  end
  self._AuthoritativeGiftIDSet = giftIDSet
  self._AuthoritativeListReady = true
  _SP.Logger.LogFormat("%s:_ReplaceAuthoritativeGiftList giftCount[%s]", self._LogTag, tostring(type(gifts) == "table" and #gifts or 0))
  self:_RefreshRewardRedDots("CumulativeSignGiftStore:ListReplace")
  self:_NotifyGoodsRefreshed()
end

function s_CSM_S_CumulativeSignGiftStore:_GetPayID(giftID)
  local gift = self._GiftByID[giftID]
  return gift and gift.ChargeID or nil
end

function s_CSM_S_CumulativeSignGiftStore:_IsGoodsValidForBuy(giftID)
  local gift = self._GiftByID[giftID]
  if nil == gift or nil == gift.ChargeID or not self:IsGiftVisible(giftID) then
    return false
  end
  local state = self:_BuildStateSnapshot(giftID)
  if state.PurchaseState ~= PURCHASE_STATE_UNPURCHASED then
    return false
  end
  if state.bSystemDisable then
    _SP.Logger.LogWarn("%s:_IsGoodsValidForBuy gift system disabled GiftID[%s]", self._LogTag, tostring(giftID))
    local PopupModule = self:GetOtherSubModule("Popup")
    if nil ~= PopupModule then
      PopupModule:ShowErrorCodeToast(_SP.MsgEnum.EnmTextCode.ENM_TEXT_SYSTEM_DISABLED_BY_ADMIN)
    end
    return false
  end
  local now = self:_GetCurrentTimestamp()
  local onShelfTimestamp = state.OnShelfTimestamp
  local purchaseEndTimestamp = state.PurchaseEndTimestamp
  return nil ~= now and (state.bPermanent or nil ~= onShelfTimestamp and nil ~= purchaseEndTimestamp and now >= onShelfTimestamp and now < purchaseEndTimestamp)
end

function s_CSM_S_CumulativeSignGiftStore:OnPayShipped(result, chargeID)
  if not self.bActive then
    return
  end
  local giftID = self._GiftIDByChargeID[tonumber(chargeID)]
  _SP.Logger.LogWarn("%s:OnPayShipped authoritative state deferred, generic shipped broadcast suppressed result[%s] ChargeID[%s] GiftID[%s]", self._LogTag, tostring(result), tostring(chargeID), tostring(giftID))
end

function s_CSM_S_CumulativeSignGiftStore:IsConfigReady()
  return self._GiftCount > 0
end

function s_CSM_S_CumulativeSignGiftStore:GetConfigErrorCount()
  return self._ConfigErrorCount
end

function s_CSM_S_CumulativeSignGiftStore:GetAllGifts()
  return _SP.SPUtil.MakeDeepConst(self._GiftByID)
end

function s_CSM_S_CumulativeSignGiftStore:GetGiftByID(giftID)
  local gift = self._GiftByID[giftID]
  return gift and _SP.SPUtil.MakeDeepConst(gift) or nil
end

function s_CSM_S_CumulativeSignGiftStore:GetGiftIDByChargeID(chargeID)
  return self._GiftIDByChargeID[chargeID]
end

function s_CSM_S_CumulativeSignGiftStore:GetGiftByChargeID(chargeID)
  local giftID = self._GiftIDByChargeID[chargeID]
  return giftID and self:GetGiftByID(giftID) or nil
end

function s_CSM_S_CumulativeSignGiftStore:GetRewardsByGiftID(giftID)
  return _SP.SPUtil.MakeDeepConst(self._RewardsByGiftID[giftID] or {})
end

function s_CSM_S_CumulativeSignGiftStore:GetStateSnapshot(giftID)
  return _SP.SPUtil.MakeDeepConst(self:_BuildStateSnapshot(giftID))
end

function s_CSM_S_CumulativeSignGiftStore:GetCurrentTimestamp()
  return self:_GetCurrentTimestamp()
end

function s_CSM_S_CumulativeSignGiftStore:IsAuthoritativeListReady()
  return self._AuthoritativeListReady == true
end

function s_CSM_S_CumulativeSignGiftStore:HasAuthoritativeGift()
  if not self._AuthoritativeListReady then
    return false
  end
  for giftID in pairs(self._AuthoritativeGiftIDSet) do
    if self._GiftByID[giftID] ~= nil then
      return true
    end
  end
  return false
end

function s_CSM_S_CumulativeSignGiftStore:IsGiftVisible(giftID, now)
  return self._AuthoritativeListReady == true and true == self._AuthoritativeGiftIDSet[giftID] and self._GiftByID[giftID] ~= nil
end

function s_CSM_S_CumulativeSignGiftStore:GetCurrentVisibleGift(now)
  if not self._AuthoritativeListReady then
    return nil
  end
  for _, gift in ipairs(self._SortedGiftList) do
    if self:IsGiftVisible(gift.ID) then
      return _SP.SPUtil.MakeDeepConst(gift)
    end
  end
  return nil
end

function s_CSM_S_CumulativeSignGiftStore:GetVisibleDeadline(giftID)
  local gift = self._GiftByID[giftID]
  if nil == gift then
    return nil, nil
  end
  local state = self:_BuildStateSnapshot(giftID)
  if state.PurchaseState == PURCHASE_STATE_PURCHASED then
    return state.TakeDownTimestamp, "Claim"
  end
  if state.PurchaseState == PURCHASE_STATE_UNPURCHASED then
    return state.PurchaseEndTimestamp, "Purchase"
  end
  return nil, "Unknown"
end

function s_CSM_S_CumulativeSignGiftStore:GetPaymentGoodsInfo(giftID)
  local chargeID = self:_GetPayID(giftID)
  local payment = chargeID and self:_GetPayment() or nil
  local goodsInfo = payment and payment:GetGoodsInfo(chargeID) or nil
  return goodsInfo and _SP.SPUtil.MakeDeepConst(goodsInfo) or nil
end

function s_CSM_S_CumulativeSignGiftStore:GetClaimableDays(giftID)
  local state = self:_BuildStateSnapshot(giftID)
  local result = {}
  if state.PurchaseState ~= PURCHASE_STATE_PURCHASED then
    return _SP.SPUtil.MakeDeepConst(result)
  end
  for _, reward in ipairs(self._RewardsByGiftID[giftID] or {}) do
    if reward.Day <= state.AccumulatedDays and not state.ClaimedDays[reward.Day] then
      result[#result + 1] = reward.Day
    end
  end
  return _SP.SPUtil.MakeDeepConst(result)
end

function s_CSM_S_CumulativeSignGiftStore:RequestGoodsList()
  return self:_ReqGoodsList(true)
end

function s_CSM_S_CumulativeSignGiftStore:RequestClaim(giftID)
  giftID = _ToPositiveInteger(giftID)
  if nil == giftID or not self:IsGiftVisible(giftID) then
    _SP.Logger.LogWarn("%s:RequestClaim invalid or invisible GiftID[%s]", self._LogTag, tostring(giftID))
    return false
  end
  if not _SP.NetWork:IsNetMode() then
    _SP.Logger.LogWarn("%s:RequestClaim skip, not net mode GiftID[%s]", self._LogTag, tostring(giftID))
    return false
  end
  if nil ~= self._ClaimRequestPendingGiftID then
    _SP.Logger.LogWarn("%s:RequestClaim request pending GiftID[%s]", self._LogTag, tostring(self._ClaimRequestPendingGiftID))
    return false
  end
  local state = self:_BuildStateSnapshot(giftID)
  local now = self:_GetCurrentTimestamp()
  if not state.bAuthoritative or state.PurchaseState ~= PURCHASE_STATE_PURCHASED or nil == now or not state.bPermanent and (nil == state.TakeDownTimestamp or now >= state.TakeDownTimestamp) then
    _SP.Logger.LogWarn("%s:RequestClaim state or claim window invalid GiftID[%s]", self._LogTag, tostring(giftID))
    return false
  end
  if 0 == #self:GetClaimableDays(giftID) then
    _SP.Logger.LogWarn("%s:RequestClaim no claimable reward GiftID[%s]", self._LogTag, tostring(giftID))
    return false
  end
  self._ClaimRequestPendingGiftID = giftID
  _SP.Logger.LogFormat("%s:RequestClaim send SIGN_GIFT_CLAIM_REQ GiftID[%s]", self._LogTag, tostring(giftID))
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_SIGN_GIFT_CLAIM_REQ, {gift_id = giftID}, false, false, nil)
  return true
end

return s_CSM_S_CumulativeSignGiftStore
