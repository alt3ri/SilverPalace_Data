local s_CSM_S_CumulativePurchaseReward = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local MAX_REWARD_ITEM_COUNT = 20
local REWARD_RED_DOT_DYNAMIC_ID = 1
local ACTIVE_RED_DOT_DYNAMIC_ID = 1
local CONFIG_TABLE_NAME = "P_PurchaseRewardConfig"
local CFG_KEY_START_TIME = 1
local CFG_KEY_END_TIME = 2
local CFG_KEY_ITEMS = 3
local CFG_TIME_PATTERN = "^%d+%-%d+%-%d+ %d+:%d+:%d+$"

local function _ToPositiveInteger(value)
  if type(value) ~= "number" then
    return nil
  end
  if value <= 0 then
    return nil
  end
  if math.floor(value) ~= value then
    return nil
  end
  return value
end

local function _ResolveConfigKey(rawKey)
  if rawKey == CFG_KEY_START_TIME then
    return "start"
  end
  if rawKey == CFG_KEY_END_TIME then
    return "end"
  end
  if rawKey == CFG_KEY_ITEMS then
    return "items"
  end
  return nil
end

local function _NormalizeScalarText(value)
  if type(value) == "string" then
    return value
  end
  if type(value) == "table" then
    local first = value[1]
    if type(first) == "string" then
      return first
    end
  end
  return nil
end

local function _ParseRewardItems(value, cap)
  local result = {}
  local tokens = {}
  if type(value) == "string" then
    for token in string.gmatch(value, "([^#,%s]+)") do
      tokens[#tokens + 1] = token
    end
  elseif type(value) == "table" then
    for i = 1, #value do
      tokens[#tokens + 1] = value[i]
    end
  end
  for i = 1, #tokens - 1, 2 do
    local itemID = _ToPositiveInteger(tonumber(tokens[i]))
    local count = _ToPositiveInteger(tonumber(tokens[i + 1]))
    if nil ~= itemID and nil ~= count then
      result[#result + 1] = {ItemID = itemID, Count = count}
      if cap <= #result then
        break
      end
    end
  end
  return result
end

function s_CSM_S_CumulativePurchaseReward:OnConstruct(waitingList)
  self._LogTag = "s_CSM_S_CumulativePurchaseReward"
  self._RewardItems = {}
  self._ActivityStartTimestamp = nil
  self._ActivityEndTimestamp = nil
  self._ConfigErrorCount = 0
  self._bConfigReady = false
  self._bClaimed = false
  self._bBigCardBought = false
  self._bSmallCardBought = false
  self._bStatusReady = false
  self._StateRequestPending = false
  self._NetHandlerStateRsp = nil
  self._NetHandlerClaimRsp = nil
  self._RedDotUIModule = nil
  self._RewardRedDotConfigType = nil
  self._ActiveRedDotChangeRegisterId = nil
  self:_RegisterNetHandlers()
  self._OnRewardClaimedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._OnStatusUpdatedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  _SP.Logger.LogFormat("%s:OnConstruct done", self._LogTag)
end

function s_CSM_S_CumulativePurchaseReward:OnInitializeNetworkData(waitingList)
  self:_ReqState()
end

function s_CSM_S_CumulativePurchaseReward:OnInitialize(waitingList)
  self:_LoadConfig()
  self:_InitializeRewardRedDot()
  _SP.Logger.LogFormat("%s:OnInitialize done configReady[%s]", self._LogTag, tostring(self._bConfigReady))
end

function s_CSM_S_CumulativePurchaseReward:OnUnInitialize()
  self:_UnRegisterNetHandlers()
  if self._OnRewardClaimedDelegate ~= nil then
    self._OnRewardClaimedDelegate:RemoveAll()
    self._OnRewardClaimedDelegate = nil
  end
  if nil ~= self._OnStatusUpdatedDelegate then
    self._OnStatusUpdatedDelegate:RemoveAll()
    self._OnStatusUpdatedDelegate = nil
  end
  if nil ~= self._RedDotUIModule and nil ~= self._ActiveRedDotChangeRegisterId then
    self._RedDotUIModule:UnRegisterRedDotNodeActiveChange(self._ActiveRedDotChangeRegisterId)
  end
  self._ActiveRedDotChangeRegisterId = nil
  self._RedDotUIModule = nil
  self._RewardRedDotConfigType = nil
  self._RewardItems = {}
  self._bClaimed = false
  self._bBigCardBought = false
  self._bSmallCardBought = false
  self._bStatusReady = false
  _SP.Logger.LogFormat("%s:OnUnInitialize done", self._LogTag)
end

function s_CSM_S_CumulativePurchaseReward:_GetConfigTable(tableName)
  local tableTypes = _SP.DataManager.DBConfig and _SP.DataManager.DBConfig.TableType
  local tableType = tableTypes and tableTypes[tableName]
  if nil == tableType then
    _SP.Logger.LogCfgError(tableName, nil, nil, "%s:_GetConfigTable table type not registered: %s", self._LogTag, tostring(tableName))
    return nil
  end
  local tableData = _SP.DataManager:GetTable(tableType)
  if nil == tableData then
    _SP.Logger.LogCfgError(tableName, nil, nil, "%s:_GetConfigTable table data is nil: %s", self._LogTag, tableName)
  end
  return tableData
end

function s_CSM_S_CumulativePurchaseReward:_ParseConfigTime(rawValue, fieldName)
  local text = _NormalizeScalarText(rawValue)
  if nil == text or nil == string.match(text, CFG_TIME_PATTERN) then
    _SP.Logger.LogCfgError(CONFIG_TABLE_NAME, nil, fieldName, "%s invalid time field[%s] value[%s], expect YYYY-MM-DD HH:MM:SS (Excel \229\141\149\229\133\131\230\160\188\233\161\187\228\184\186\230\150\135\230\156\172\230\160\188\229\188\143)", self._LogTag, fieldName, tostring(text))
    return nil
  end
  local timestamp = _SP.GameTimeClockSystem:TimeStringToStamp(text)
  if nil == timestamp or timestamp <= 0 then
    _SP.Logger.LogCfgError(CONFIG_TABLE_NAME, nil, fieldName, "%s time string convert failed field[%s] value[%s]", self._LogTag, fieldName, text)
    return nil
  end
  return timestamp
end

function s_CSM_S_CumulativePurchaseReward:_LoadConfig()
  self._RewardItems = {}
  self._ActivityStartTimestamp = nil
  self._ActivityEndTimestamp = nil
  self._ConfigErrorCount = 0
  self._bConfigReady = false
  local tableData = self:_GetConfigTable(CONFIG_TABLE_NAME)
  if nil == tableData then
    self._ConfigErrorCount = self._ConfigErrorCount + 1
    return
  end
  local startValue, endValue, itemsValue
  for _, row in pairs(tableData) do
    if type(row) == "table" then
      local rawKey = row.Key
      if nil == rawKey then
        rawKey = row.Kye
      end
      local slot = _ResolveConfigKey(rawKey)
      if "start" == slot then
        startValue = row.Value
      elseif "end" == slot then
        endValue = row.Value
      elseif "items" == slot then
        itemsValue = row.Value
      end
    end
  end
  if nil ~= startValue then
    self._ActivityStartTimestamp = self:_ParseConfigTime(startValue, "StartTime")
  end
  if nil ~= endValue then
    self._ActivityEndTimestamp = self:_ParseConfigTime(endValue, "EndTime")
  end
  self._RewardItems = _ParseRewardItems(itemsValue, MAX_REWARD_ITEM_COUNT)
  if self._ActivityStartTimestamp == nil or nil == self._ActivityEndTimestamp then
    self._ConfigErrorCount = self._ConfigErrorCount + 1
    _SP.Logger.LogCfgError(CONFIG_TABLE_NAME, nil, nil, "%s:_LoadConfig missing start/end time", self._LogTag)
  elseif self._ActivityStartTimestamp >= self._ActivityEndTimestamp then
    self._ConfigErrorCount = self._ConfigErrorCount + 1
    _SP.Logger.LogCfgError(CONFIG_TABLE_NAME, nil, nil, "%s:_LoadConfig start>=end start[%s] end[%s]", self._LogTag, tostring(self._ActivityStartTimestamp), tostring(self._ActivityEndTimestamp))
  end
  if 0 == #self._RewardItems then
    self._ConfigErrorCount = self._ConfigErrorCount + 1
    _SP.Logger.LogCfgError(CONFIG_TABLE_NAME, nil, "Items", "%s:_LoadConfig empty/invalid reward items", self._LogTag)
  end
  self._bConfigReady = 0 == self._ConfigErrorCount
end

function s_CSM_S_CumulativePurchaseReward:_ReqState()
  if not _SP.NetWork:IsNetMode() then
    _SP.Logger.LogFormat("%s:_ReqState skip, not net mode", self._LogTag)
    return
  end
  self._StateRequestPending = true
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_MONTHLY_CARD_REWARD_STATUS_REQ, {}, false)
  _SP.Logger.LogFormat("%s:_ReqState sent", self._LogTag)
end

function s_CSM_S_CumulativePurchaseReward:_RegisterNetHandlers()
  self._NetHandlerStateRsp = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_MONTHLY_CARD_REWARD_STATUS_RSP.cmd, self, self.OnRecvState)
  self._NetHandlerClaimRsp = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_MONTHLY_CARD_REWARD_CLAIM_RSP.cmd, self, self.OnRecvClaim)
end

function s_CSM_S_CumulativePurchaseReward:_UnRegisterNetHandlers()
  if self._NetHandlerStateRsp ~= nil then
    _SP.NetWork:UnRegisterNetHandler(self._NetHandlerStateRsp)
    self._NetHandlerStateRsp = nil
  end
  if nil ~= self._NetHandlerClaimRsp then
    _SP.NetWork:UnRegisterNetHandler(self._NetHandlerClaimRsp)
    self._NetHandlerClaimRsp = nil
  end
end

function s_CSM_S_CumulativePurchaseReward:OnStoreReconnect(currentStoreType)
  self._StateRequestPending = false
  _SP.Logger.LogFormat("%s:OnStoreReconnect re-request state currentStoreType[%s]", self._LogTag, tostring(currentStoreType))
  self:_ReqState()
end

function s_CSM_S_CumulativePurchaseReward:_ApplyStatusMsg(Msg)
  self._bClaimed = Msg.reward_state == true
  self._bBigCardBought = true == Msg.big_card_bought
  self._bSmallCardBought = true == Msg.small_card_bought
  self._bStatusReady = true
  self:_NotifyStatusUpdated()
end

function s_CSM_S_CumulativePurchaseReward:_NotifyStatusUpdated()
  if self._OnStatusUpdatedDelegate ~= nil then
    self._OnStatusUpdatedDelegate:Broadcast()
  end
end

function s_CSM_S_CumulativePurchaseReward:OnRecvState(Msg)
  self._StateRequestPending = false
  if type(Msg) ~= "table" then
    _SP.Logger.LogError("%s:OnRecvState invalid Msg", self._LogTag)
    self:_NotifyStatusUpdated()
    return
  end
  if 0 ~= Msg.result then
    _SP.Logger.LogError("%s:OnRecvState server error: %s", self._LogTag, _SP.NetWork:GetErrorMessage(Msg.result))
    self:_NotifyStatusUpdated()
    return
  end
  self:_ApplyStatusMsg(Msg)
  self:_RefreshRewardRedDot("OnRecvState")
  _SP.Logger.LogFormat("%s:OnRecvState applied claimed[%s] big[%s] small[%s]", self._LogTag, tostring(self._bClaimed), tostring(self._bBigCardBought), tostring(self._bSmallCardBought))
end

function s_CSM_S_CumulativePurchaseReward:OnRecvClaim(Msg)
  local bSuccess = 0 == Msg.result
  if bSuccess then
    self:_ApplyStatusMsg(Msg)
  else
    self._bClaimed = false
    self:ShowErrorMsg(Msg.result)
    _SP.Logger.LogFormat("%s:OnRecvClaim server error: %s", self._LogTag, _SP.NetWork:GetErrorMessage(Msg.result))
  end
  self:_NotifyRewardClaimed(Msg.result)
  self:_RefreshRewardRedDot("OnRecvClaim")
  _SP.Logger.LogFormat("%s:OnRecvClaim done success[%s] claimed[%s]", self._LogTag, tostring(bSuccess), tostring(self._bClaimed))
end

function s_CSM_S_CumulativePurchaseReward:ShowErrorMsg(result)
  local PopupModule = self:GetOtherSubModule("Popup")
  if PopupModule then
    local PopupSystem = PopupModule:GetSubModuleSystem("PopupSystem")
    if PopupSystem then
      PopupModule:ShowErrorCodeToast(result)
    end
  end
end

function s_CSM_S_CumulativePurchaseReward:_IsBigCardOwned()
  return self._bBigCardBought
end

function s_CSM_S_CumulativePurchaseReward:_IsMonthCardActive()
  return self._bSmallCardBought
end

function s_CSM_S_CumulativePurchaseReward:_ComputeClaimable()
  return self:_IsBigCardOwned() and self:_IsMonthCardActive() and not self._bClaimed
end

function s_CSM_S_CumulativePurchaseReward:_NotifyRewardClaimed(bSuccess)
  if self._OnRewardClaimedDelegate ~= nil then
    self._OnRewardClaimedDelegate:Broadcast(bSuccess)
  end
end

function s_CSM_S_CumulativePurchaseReward:RegisterOnRewardClaimed(luaObject, callback, ...)
  if self._OnRewardClaimedDelegate == nil then
    return -1
  end
  return self._OnRewardClaimedDelegate:Register(luaObject, callback, ...)
end

function s_CSM_S_CumulativePurchaseReward:UnRegisterOnRewardClaimed(bindID)
  if self._OnRewardClaimedDelegate ~= nil then
    self._OnRewardClaimedDelegate:UnRegister(bindID)
  end
end

function s_CSM_S_CumulativePurchaseReward:RegisterOnStatusUpdated(luaObject, callback, ...)
  if self._OnStatusUpdatedDelegate == nil then
    return -1
  end
  return self._OnStatusUpdatedDelegate:Register(luaObject, callback, ...)
end

function s_CSM_S_CumulativePurchaseReward:UnRegisterOnStatusUpdated(bindID)
  if self._OnStatusUpdatedDelegate ~= nil then
    self._OnStatusUpdatedDelegate:UnRegister(bindID)
  end
end

function s_CSM_S_CumulativePurchaseReward:_InitializeRewardRedDot()
  self._RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  local redDotConfig = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType
  self._RewardRedDotConfigType = redDotConfig and redDotConfig.MonthCardReward_Claim or nil
  if self._RedDotUIModule == nil then
    _SP.Logger.LogWarn("%s:_InitializeRewardRedDot RedDotUI is nil", self._LogTag)
    return
  end
  local recommendChargeType = _SP.DataManager.DataEnumTypeConfig.ChargeType.Recommond
  if nil ~= redDotConfig.MonthCardReward_Active then
    self._RedDotUIModule:AddMultiLayerDynamicRedDotNode({
      {
        RedDotConfigType = redDotConfig.ChargeGoodsTab_New,
        DynamicId = recommendChargeType
      },
      {
        RedDotConfigType = redDotConfig.MonthCardReward_Active,
        DynamicId = ACTIVE_RED_DOT_DYNAMIC_ID
      }
    })
    self._ActiveRedDotChangeRegisterId = self._RedDotUIModule:RegisterRedDotNodeActiveChange(self, self._OnActiveRedDotNodeActiveChange)
    self:_SyncActiveRedDotMirror()
  else
    _SP.Logger.LogCfgError("C_RedDotTable", nil, "NodeEnum", "%s:_InitializeRewardRedDot MonthCardReward_Active is not exported", self._LogTag)
  end
  if self._RewardRedDotConfigType == nil then
    _SP.Logger.LogCfgError("C_RedDotTable", nil, "NodeEnum", "%s:_InitializeRewardRedDot MonthCardReward_Claim is not exported", self._LogTag)
    return
  end
  self._RedDotUIModule:AddMultiLayerDynamicRedDotNode({
    {
      RedDotConfigType = redDotConfig.ChargeGoodsTab,
      DynamicId = recommendChargeType
    },
    {
      RedDotConfigType = self._RewardRedDotConfigType,
      DynamicId = REWARD_RED_DOT_DYNAMIC_ID
    }
  })
  self:_RefreshRewardRedDot("Initialize")
end

function s_CSM_S_CumulativePurchaseReward:MarkActiveRedDotRead()
  if self._RedDotUIModule == nil then
    return
  end
  local activeConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.MonthCardReward_Active
  if nil == activeConfigType then
    return
  end
  if self._RedDotUIModule:IsRedDotActive(activeConfigType, ACTIVE_RED_DOT_DYNAMIC_ID) then
    self._RedDotUIModule:MarkStaticRedDotRead(activeConfigType)
  end
end

function s_CSM_S_CumulativePurchaseReward:_OnActiveRedDotNodeActiveChange(RedDotConfigId, DynamicId, bActive)
  if RedDotConfigId ~= _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.MonthCardReward_Active then
    return
  end
  self:_SyncActiveRedDotMirror()
end

function s_CSM_S_CumulativePurchaseReward:_SyncActiveRedDotMirror()
  if self._RedDotUIModule == nil then
    return
  end
  local activeConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.MonthCardReward_Active
  if nil == activeConfigType then
    return
  end
  local node = _SP.UIManager.UIRedDotManager:GetRedDotNodeByRedDotEnum(activeConfigType)
  local bServerActive = nil ~= node and nil ~= node.OwnCount and node.OwnCount > 0
  self._RedDotUIModule:SetRedDotActive(activeConfigType, ACTIVE_RED_DOT_DYNAMIC_ID, bServerActive, "s_CSM_S_CumulativePurchaseReward:_SyncActiveRedDotMirror")
end

function s_CSM_S_CumulativePurchaseReward:_RefreshRewardRedDot(reason)
  if self._RedDotUIModule == nil or nil == self._RewardRedDotConfigType then
    return
  end
  if not self._bStatusReady then
    return
  end
  local bActive = self:_ComputeClaimable()
  self._RedDotUIModule:SetRedDotActive(self._RewardRedDotConfigType, REWARD_RED_DOT_DYNAMIC_ID, bActive, reason)
end

function s_CSM_S_CumulativePurchaseReward:GetCurrentTimestamp()
  if not _SP.GameTimeClockSystem:IsServerTimeValid() then
    _SP.Logger.LogWarn("%s:GetCurrentTimestamp server time invalid", self._LogTag)
    return nil
  end
  return _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
end

function s_CSM_S_CumulativePurchaseReward:GetPurchaseRewardStatus()
  local bBig = self:_IsBigCardOwned()
  local bMonth = self:_IsMonthCardActive()
  local status = {
    bBigCardOwned = bBig,
    bMonthCardActive = bMonth,
    bClaimed = self._bClaimed,
    bClaimable = bBig and bMonth and not self._bClaimed
  }
  return _SP.SPUtil.MakeDeepConst(status)
end

function s_CSM_S_CumulativePurchaseReward:GetPurchaseRewardItems()
  local items = {}
  for i = 1, #self._RewardItems do
    items[i] = {
      ItemID = self._RewardItems[i].ItemID,
      Count = self._RewardItems[i].Count
    }
  end
  return _SP.SPUtil.MakeDeepConst(items)
end

function s_CSM_S_CumulativePurchaseReward:GetPurchaseRewardActivityTime()
  local info = {
    StartTimestamp = self._ActivityStartTimestamp,
    EndTimestamp = self._ActivityEndTimestamp
  }
  return _SP.SPUtil.MakeDeepConst(info)
end

function s_CSM_S_CumulativePurchaseReward:IsConfigReady()
  return self._bConfigReady
end

function s_CSM_S_CumulativePurchaseReward:GetConfigErrorCount()
  return self._ConfigErrorCount
end

function s_CSM_S_CumulativePurchaseReward:IsActivityActive()
  if not self._bConfigReady then
    return false
  end
  if self._ActivityStartTimestamp == nil or nil == self._ActivityEndTimestamp then
    return false
  end
  local now = self:GetCurrentTimestamp()
  if nil == now then
    return false
  end
  return now >= self._ActivityStartTimestamp and now <= self._ActivityEndTimestamp
end

function s_CSM_S_CumulativePurchaseReward:IsStatusPending()
  return self._StateRequestPending == true
end

function s_CSM_S_CumulativePurchaseReward:RequestState()
  if not _SP.NetWork:IsNetMode() then
    return false
  end
  self:_ReqState()
  return true
end

function s_CSM_S_CumulativePurchaseReward:RequestClaim()
  if not _SP.NetWork:IsNetMode() then
    return false
  end
  _SP.Logger.LogFormat("%s:RequestClaim sent", self._LogTag)
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_MONTHLY_CARD_REWARD_CLAIM_REQ, {})
  return true
end

return s_CSM_S_CumulativePurchaseReward
