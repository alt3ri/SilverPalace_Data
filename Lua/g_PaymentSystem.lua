local PaymentSystem = _SP.MakeClass("Global/GlobalSystem/GlobalSystemBase")
local PaymentLogUtil = require("Global/GlobalSystem/PaymentSystem/PaymentLogUtil")
local PaymentGoodsTable = require("Global/GlobalSystem/PaymentSystem/PaymentGoodsTable")
local PaymentOrderBook = require("Global/GlobalSystem/PaymentSystem/PaymentOrderBook")
local PaymentTrack = require("Global/GlobalSystem/PaymentSystem/PaymentTrack")
local PaymentPriceFormat = require("Global/GlobalSystem/PaymentSystem/PaymentPriceFormat")
PaymentSystem.PayState = {
  Fail = 0,
  Success = 1,
  Cancel = 2,
  ServerOrderFail = -2,
  OrderInProgress = -3,
  CreateOrderInterrupted = -4,
  CreateOrderTimeout = -5,
  CreateOrderInvalidResponse = -6,
  ClientCheckFail = -7,
  CreateOrderRejected = -8
}
PaymentSystem.PriceSource = PaymentGoodsTable.PriceSource
local TICK_INTERVAL = 1.5
local QUERY_PRODUCT_INTERVAL = 1
local QUERY_PRODUCT_TIMEOUT = 3
local SHIP_TIMEOUT = 60
local ORDER_TIMEOUT = 300
local CREATE_ORDER_TIMEOUT = 3
local MAX_REQUEST_ID = 4294967295
local nextRequestId = 0

local function NewRequestId()
  nextRequestId = nextRequestId % MAX_REQUEST_ID + 1
  return nextRequestId
end

local PAYMENT_CHANNEL_PSN = "psn"

function PaymentSystem:OnInitialize()
  _SP.Logger.Log("[payment] PaymentSystem:OnInitialize")
  self.profileName = "g_PaymentSystem"
  self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_Global(self, self.OnCoreTick)
  self.lastTickTimeStamp = 0
  self.LastQueryProductTimeStamp = 0
  self.OrderBook = PaymentOrderBook.New()
  self.CurrencyInfo = nil
  local channelName, buildChannel = _SP.CPPUtil.GetPaymentChannelName()
  self.ChannelName = channelName
  _SP.Logger.Log(string.format("[payment] PaymentSystem:OnInitialize, BuildChannel = %s, ChannelName = %s", tostring(buildChannel), tostring(self.ChannelName)))
  self.ChargeGoodsListHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_CHARGE_GOODS_LIST.cmd, self, self.OnGetNewPayInfo)
  self.CreateOrderHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_CHARGE_GOODS_ORDER.cmd, self, self.OnOrderCreateRes)
  self.ShipNotifyHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_CHARGE_FINISH.cmd, self, self.OnShippedNotify)
  self.OnHQueryProductDoneEventID = _SP.ThirdPartyCppEventCenter:RegisterCppEvent(UE.EThirdPartyLuaEvent.OnQueryProductDone, self, self.OnQueryProductBySDK)
  self.OnHPayDoneEventID = _SP.ThirdPartyCppEventCenter:RegisterCppEvent(UE.EThirdPartyLuaEvent.OnPayDone, self, self.OnOrderCreateResBySDK)
  self.OnQuertProductDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnPayDoneDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnPayShippedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.NetReconnectingHandle = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.Reconnecting, self, self.OnCreateOrderReconnecting)
  self.NetReconnectAckHandle = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.ReconnectAck, self, self.OnCreateOrderReconnectAck)
  self.LocalGoodsTable = {}
  self:InitLocalGoodsTable()
  self.SDKGoodsTable = {}
  self.ServerGoodsTable = {}
  self.GoodsTable = {}
  self.CurrencyTable = {}
  self:InitCurrencyTable()
  self.FiatCurrencyTable = nil
  self:InitFiatCurrencyTable()
  _SP.Logger.Log("[payment] PaymentSystem:OnInitialize finished.")
end

function PaymentSystem:OnUnInitialize()
  _SP.Logger.Log("[payment] PaymentSystem:OnUnInitialize()")
  if self.CoreTickHandle ~= nil then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_Global(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
  if nil ~= self.CreateOrderHandle then
    _SP.NetWork:UnRegisterNetHandler(self.CreateOrderHandle)
    self.CreateOrderHandle = nil
  end
  if nil ~= self.ShipNotifyHandle then
    _SP.NetWork:UnRegisterNetHandler(self.ShipNotifyHandle)
    self.ShipNotifyHandle = nil
  end
  if nil ~= self.ChargeGoodsListHandle then
    _SP.NetWork:UnRegisterNetHandler(self.ChargeGoodsListHandle)
    self.ChargeGoodsListHandle = nil
  end
  _SP.NetWork:UnRegisterNetHandler(self.NetReconnectingHandle)
  self.NetReconnectingHandle = nil
  _SP.NetWork:UnRegisterNetHandler(self.NetReconnectAckHandle)
  self.NetReconnectAckHandle = nil
  _SP.ThirdPartyCppEventCenter:UnRegisterCppEvent(self.OnHPayDoneEventID)
  self.OnHPayDoneEventID = nil
  _SP.ThirdPartyCppEventCenter:UnRegisterCppEvent(self.OnHQueryProductDoneEventID)
  self.OnHQueryProductDoneEventID = nil
  if self.OnQuertProductDelegate then
    self.OnQuertProductDelegate:RemoveAll()
    self.OnQuertProductDelegate = nil
  end
  if self.OnPayDoneDelegate then
    self.OnPayDoneDelegate:RemoveAll()
    self.OnPayDoneDelegate = nil
  end
  if self.OnPayShippedDelegate then
    self.OnPayShippedDelegate:RemoveAll()
    self.OnPayShippedDelegate = nil
  end
  self.CurrencyInfo = nil
  self.OrderBook:Clear()
  self.LocalGoodsTable = {}
  self.SDKGoodsTable = {}
  self.ServerGoodsTable = {}
  self.GoodsTable = {}
  self.CurrencyTable = {}
  self.FiatCurrencyTable = nil
  self.LastQueryProductTimeStamp = 0
end

function PaymentSystem:OnCoreTick(DeltaTime)
  local now = os.time()
  self:QueryProductTimeOutCheck(now)
  self:CreateOrderTimeOutCheck(now)
  if not self.OrderBook:HasWaiting() then
    return
  end
  if now - self.lastTickTimeStamp >= TICK_INTERVAL then
    self.lastTickTimeStamp = now
    self:OrderTimeOutCheck(now)
  end
end

function PaymentSystem:InitLocalGoodsTable()
  local ChargeTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_ChargeTable)
  if not ChargeTable then
    _SP.Logger.LogCfgError("P_ChargeTable", nil, nil, "[payment] PaymentSystem:InitLocalGoodsTable failed, P_ChargeTable is nil")
    return
  end
  self.LocalGoodsTable = PaymentGoodsTable.FromChargeTable(ChargeTable)
end

function PaymentSystem:InitFiatCurrencyTable()
  local bPSN = self.ChannelName == PAYMENT_CHANNEL_PSN
  local tableName = bPSN and "P_FiatCurrencyTable_PlayStation" or "P_FiatCurrencyTable_Common"
  local tableType = bPSN and _SP.DataManager.DBConfig.TableType.P_FiatCurrencyTable_PlayStation or _SP.DataManager.DBConfig.TableType.P_FiatCurrencyTable_Common
  self.FiatCurrencyTable = _SP.DataManager:GetTable(tableType)
  if not self.FiatCurrencyTable then
    _SP.Logger.LogCfgError(tableName, nil, nil, "[payment] PaymentSystem:InitFiatCurrencyTable failed, table is nil, channel=%s", tostring(self.ChannelName))
  end
end

function PaymentSystem:InitCurrencyTable()
  local CurrencyTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_CurrencySymbolTable)
  if not CurrencyTable then
    _SP.Logger.LogCfgError("P_CurrencySymbolTable", nil, nil, "[payment] PaymentSystem:InitCurrencyTable failed, P_CurrencySymbolTable is nil")
    return
  end
  for _, v in pairs(CurrencyTable) do
    if not v.Currency or v.Currency == "" then
      _SP.Logger.LogCfgError("P_CurrencySymbolTable", v.ID, "Currency", "[payment] PaymentSystem:InitCurrencyTable Currency is empty, region: " .. tostring(v.Region))
    else
      if self.CurrencyTable[v.Currency] then
        _SP.Logger.LogCfgError("P_CurrencySymbolTable", v.ID, "Currency", "[payment] PaymentSystem:InitCurrencyTable duplicated Currency %s, region %s overrides %s", tostring(v.Currency), tostring(v.Region), tostring(self.CurrencyTable[v.Currency].Region))
      end
      self.CurrencyTable[v.Currency] = {}
      self.CurrencyTable[v.Currency].Currency = v.Currency
      self.CurrencyTable[v.Currency].Region = v.Region
      self.CurrencyTable[v.Currency].ShowSymbol = v.ShowSymbol
    end
  end
end

function PaymentSystem:GetFallbackCurrencyInfo()
  local isCN = _SP.CPPUtil.IsCNRegion()
  local currency = isCN and "CNY" or "USD"
  local region = isCN and "CHN" or "USA"
  local info = self.CurrencyTable and self.CurrencyTable[currency]
  info = info or {
    Currency = currency,
    Region = region,
    ShowSymbol = nil
  }
  _SP.Logger.LogFormat("[payment] PaymentSystem:GetFallbackCurrencyInfo isCNRegion=%s, fallback currency=%s region=%s", tostring(isCN), tostring(info.Currency), tostring(info.Region))
  return info
end

function PaymentSystem:RegisterQuertProductDelegate(luaobject, callback, ...)
  if self.OnQuertProductDelegate then
    return self.OnQuertProductDelegate:Register(luaobject, callback, ...)
  end
end

function PaymentSystem:UnRegisterQuertProductDelegate(BindID)
  if self.OnQuertProductDelegate then
    self.OnQuertProductDelegate:UnRegister(BindID)
  end
end

function PaymentSystem:RegisterPayDoneDelegate(luaobject, callback, ...)
  if self.OnPayDoneDelegate then
    return self.OnPayDoneDelegate:Register(luaobject, callback, ...)
  end
end

function PaymentSystem:UnRegisterPayDoneDelegate(BindID)
  if self.OnPayDoneDelegate then
    self.OnPayDoneDelegate:UnRegister(BindID)
  end
end

function PaymentSystem:RegisterPayShippedDelegate(luaobject, callback, ...)
  if self.OnPayShippedDelegate then
    return self.OnPayShippedDelegate:Register(luaobject, callback, ...)
  end
end

function PaymentSystem:UnRegisterPayShippedDelegate(BindID)
  if self.OnPayShippedDelegate then
    self.OnPayShippedDelegate:UnRegister(BindID)
  end
end

function PaymentSystem:GetCurrencyInfo()
  if not self.CurrencyInfo then
    local info = self:GetFallbackCurrencyInfo()
    _SP.Logger.LogError("[payment] PaymentSystem:GetCurrencyInfo not set by SDK products yet, fallback to currency=%s region=%s", tostring(info.Currency), tostring(info.Region))
    return info
  end
  return self.CurrencyInfo
end

function PaymentSystem:GetCurrencySymbol()
  return self:GetCurrencyInfo()
end

function PaymentSystem:GetCurrency()
  return self:GetCurrencyInfo().Currency
end

function PaymentSystem:GetRegion()
  return self:GetCurrencyInfo().Region
end

function PaymentSystem:GetChannelName()
  if not self.ChannelName then
    _SP.Logger.LogError("[payment] PaymentSystem:GetChannelName ChannelName is nil")
  end
  return self.ChannelName
end

function PaymentSystem:GetGoodsInfo(Goods_id)
  local goodsInfo = self.GoodsTable[Goods_id]
  if not goodsInfo then
    _SP.Logger.LogError("[payment] PaymentSystem:GetGoodsInfo goodsInfo is nil, Goods_id: %s", tostring(Goods_id))
  end
  return goodsInfo
end

function PaymentSystem:GetGoodsPriceValue(Goods_id)
  local goodsInfo = self.GoodsTable[Goods_id]
  if not goodsInfo then
    _SP.Logger.LogWarn("[payment] PaymentSystem:GetGoodsPriceValue goods not found, goods_id=%s", tostring(Goods_id))
    return nil
  end
  local price = tonumber(goodsInfo.Price)
  if nil == price then
    _SP.Logger.LogWarn("[payment] PaymentSystem:GetGoodsPriceValue price is not a number, goods_id=%s price=%s price_source=%s", tostring(Goods_id), tostring(goodsInfo.Price), tostring(goodsInfo.PriceSource))
    return nil
  end
  return price, goodsInfo
end

function PaymentSystem:GetFormattedPrice(Goods_id, Goods_id2)
  local price, goodsInfo = self:GetGoodsPriceValue(Goods_id)
  if nil == price then
    return nil
  end
  local currency = goodsInfo.Currency
  if nil == currency or "" == currency then
    _SP.Logger.LogWarn("[payment] PaymentSystem:GetFormattedPrice currency is empty, goods_id=%s", tostring(Goods_id))
    return nil
  end
  if nil ~= Goods_id2 then
    local price2, goodsInfo2 = self:GetGoodsPriceValue(Goods_id2)
    if nil == price2 then
      return nil
    end
    if goodsInfo2.Currency ~= currency then
      _SP.Logger.LogWarn("[payment] PaymentSystem:GetFormattedPrice currency mismatch, goods_id=%s currency=%s, goods_id2=%s currency=%s", tostring(Goods_id), tostring(currency), tostring(Goods_id2), tostring(goodsInfo2.Currency))
      return nil
    end
    price = price + price2
  end
  local currencyInfo = self.CurrencyTable and self.CurrencyTable[currency]
  local symbol = currencyInfo and currencyInfo.ShowSymbol
  if nil == symbol or "" == symbol then
    _SP.Logger.LogWarn("[payment] PaymentSystem:GetFormattedPrice no symbol in P_CurrencySymbolTable, currency=%s goods_id=%s", tostring(currency), tostring(Goods_id))
    return nil
  end
  return PaymentPriceFormat.Format(price, currency, symbol)
end

function PaymentSystem:GetGoodsDataSource(Goods_id)
  local goodsInfo = self.GoodsTable[Goods_id]
  if not goodsInfo then
    _SP.Logger.LogError("[payment] PaymentSystem:GetGoodsDataSource goodsInfo is nil, Goods_id: %s", tostring(Goods_id))
    return false, false
  end
  return goodsInfo.HasSDKData == true, true == goodsInfo.HasServerData
end

function PaymentSystem:SetStoreIconVisible(bVisible, Position)
  if type(bVisible) ~= "boolean" then
    _SP.Logger.LogWarn("[payment] PaymentSystem:SetStoreIconVisible invalid bVisible=%s", tostring(bVisible))
    bVisible = bVisible and true or false
  end
  if nil == Position then
    Position = 2
  elseif 0 ~= Position and 1 ~= Position and 2 ~= Position then
    _SP.Logger.LogWarn("[payment] PaymentSystem:SetStoreIconVisible invalid Position=%s, fallback to 2", tostring(Position))
    Position = 2
  end
  local ret = UE.FPayExtension.SetStoreIconVisible_CPP(bVisible, Position)
  if 0 ~= ret then
    _SP.Logger.LogError("[payment] PaymentSystem:SetStoreIconVisible failed, bVisible=%s position=%s ret=%s", tostring(bVisible), tostring(Position), tostring(ret))
    return false
  end
  return true
end

function PaymentSystem:QueryPayProductInfo()
  _SP.Logger.Log("[payment] PaymentSystem:QueryPayProductInfo query start")
  local now = os.time()
  if 0 == self.LastQueryProductTimeStamp or now - self.LastQueryProductTimeStamp > QUERY_PRODUCT_INTERVAL then
    self.LastQueryProductTimeStamp = now
    PaymentTrack.Report(PaymentTrack.Step.QueryStart, nil, nil, {
      channel = self.ChannelName
    })
    self:QueryAllSDKProducts()
  else
    _SP.Logger.Log("[payment] PaymentSystem:QueryPayProductInfo within query CD, broadcast cached products")
    PaymentTrack.Report(PaymentTrack.Step.QueryCache, nil, nil, nil)
    self:BroadcastProductInfo()
  end
end

function PaymentSystem:QueryAllSDKProducts()
  _SP.Logger.Log("[payment] PaymentSystem:QueryAllSDKProducts send query to SDK")
  UE.FPayExtension.QueryAllProducts_CPP(_SP.GetWorld())
end

function PaymentSystem:OnQueryProductBySDK(State, ProductInfo)
  _SP.Logger.LogFormat("[payment] PaymentSystem:OnQueryProductBySDK State=%s", tostring(State))
  PaymentLogUtil.LogGoodsList("SDKProducts", ProductInfo and ProductInfo.Products, PaymentGoodsTable.SDKLogFields)
  self.SDKGoodsTable = PaymentGoodsTable.FromSDKProducts(ProductInfo and ProductInfo.Products)
  self:UpdateCurrencyInfoBySDK()
  local sdkCount = 0
  for _ in pairs(self.SDKGoodsTable) do
    sdkCount = sdkCount + 1
  end
  PaymentTrack.Report(1 == State and PaymentTrack.Step.QuerySDKSuccess or PaymentTrack.Step.QuerySDKFail, nil, nil, {
    state = State,
    goods_count = sdkCount,
    currency = self:GetCurrency(),
    region = self:GetRegion()
  })
  if self:IsQueryingProductInfo() then
    self:QueryAllServerProducts()
  else
    self:BuildGoodsTable()
    self:BroadcastProductInfo()
  end
end

function PaymentSystem:UpdateCurrencyInfoBySDK()
  local currency
  for _, info in pairs(self.SDKGoodsTable) do
    if info.Currency and info.Currency ~= "" then
      currency = info.Currency
      break
    end
  end
  local currencyInfo = currency and self.CurrencyTable[currency]
  if not currencyInfo then
    _SP.Logger.LogWarn("[payment] PaymentSystem:UpdateCurrencyInfoBySDK can not get currency info from SDK products, currency=%s", tostring(currency))
    currencyInfo = self:GetFallbackCurrencyInfo()
  end
  local oldRegion = self.CurrencyInfo and self.CurrencyInfo.Region
  if nil ~= oldRegion and oldRegion ~= currencyInfo.Region then
    _SP.Logger.LogWarn("[payment] PaymentSystem:UpdateCurrencyInfoBySDK region changed, old=%s new=%s", tostring(oldRegion), tostring(currencyInfo.Region))
  end
  self.CurrencyInfo = currencyInfo
  _SP.Logger.LogFormat("[payment] PaymentSystem:UpdateCurrencyInfoBySDK currency=%s region=%s", tostring(currencyInfo.Currency), tostring(currencyInfo.Region))
end

function PaymentSystem:QueryAllServerProducts()
  local region = self:GetRegion()
  local body = {
    channel = self.ChannelName,
    region = region
  }
  _SP.Logger.LogFormat("[payment] PaymentSystem:QueryAllServerProducts send goods-list req CS_CHARGE_GOODS_LIST channel=%s region=%s", tostring(self.ChannelName), tostring(region))
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_CHARGE_GOODS_LIST, body, false)
end

function PaymentSystem:OnGetNewPayInfo(MsgInfo)
  _SP.Logger.LogFormat("[payment] PaymentSystem:OnGetNewPayInfo result=%s goods_count=%s", tostring(MsgInfo.result), tostring(MsgInfo.goods_list and #MsgInfo.goods_list or 0))
  if 0 ~= MsgInfo.result then
    _SP.Logger.LogWarn("[payment] PaymentSystem:OnGetNewPayInfo failed, result=%s", tostring(MsgInfo.result))
    PaymentTrack.Report(PaymentTrack.Step.QueryServerFail, nil, nil, {
      result = MsgInfo.result
    })
    self.ServerGoodsTable = PaymentGoodsTable.FromServerGoodsList(nil)
    self:BuildGoodsTable()
    self:FinishQueryProductInfo()
    return
  end
  PaymentLogUtil.LogServerGoodsList(MsgInfo.goods_list)
  self.ServerGoodsTable = PaymentGoodsTable.FromServerGoodsList(MsgInfo.goods_list)
  PaymentTrack.Report(PaymentTrack.Step.QueryServerSuccess, nil, nil, {
    result = MsgInfo.result,
    goods_count = MsgInfo.goods_list and #MsgInfo.goods_list or 0
  })
  self:BuildGoodsTable()
  self:FinishQueryProductInfo()
end

function PaymentSystem:IsStrictSDKGoodsMode()
  return self.ChannelName == PAYMENT_CHANNEL_PSN and _SP.IsShipping == true
end

function PaymentSystem:BuildGoodsTable()
  self.GoodsTable = PaymentGoodsTable.Assemble(self.LocalGoodsTable, self.SDKGoodsTable, self.ServerGoodsTable, {
    Region = self:GetRegion(),
    Currency = self:GetCurrency(),
    FiatTable = self.FiatCurrencyTable,
    bStrictSDKOnly = self:IsStrictSDKGoodsMode(),
    ChannelName = self.ChannelName
  })
  local total, noPrice = 0, 0
  for _, info in pairs(self.GoodsTable) do
    total = total + 1
    if info.Price == nil or info.Price == "" then
      noPrice = noPrice + 1
    end
  end
  PaymentTrack.Report(PaymentTrack.Step.QueryFinish, nil, nil, {
    goods_count = total,
    no_price_count = noPrice,
    currency = self:GetCurrency(),
    region = self:GetRegion(),
    strict_sdk_only = self:IsStrictSDKGoodsMode()
  })
end

function PaymentSystem:BroadcastProductInfo(QueryError)
  if self.OnQuertProductDelegate then
    if QueryError then
      self.OnQuertProductDelegate:Broadcast(nil)
    else
      self.OnQuertProductDelegate:Broadcast(self.GoodsTable)
    end
  end
end

function PaymentSystem:FinishQueryProductInfo(QueryError)
  self:BroadcastProductInfo(QueryError)
  self.LastQueryProductTimeStamp = 0
end

function PaymentSystem:IsQueryingProductInfo()
  return self.LastQueryProductTimeStamp > 0
end

function PaymentSystem:QueryProductTimeOutCheck(Now)
  if self.LastQueryProductTimeStamp <= 0 then
    return
  end
  if Now - self.LastQueryProductTimeStamp >= QUERY_PRODUCT_TIMEOUT then
    _SP.Logger.LogWarn("[payment] PaymentSystem:QueryProductTimeOutCheck query timeout, elapsed=%s threshold=%s sdk_goods=%s server_goods=%s", tostring(Now - self.LastQueryProductTimeStamp), tostring(QUERY_PRODUCT_TIMEOUT), tostring(next(self.SDKGoodsTable) ~= nil), tostring(nil ~= next(self.ServerGoodsTable)))
    PaymentTrack.Report(PaymentTrack.Step.QueryTimeout, nil, nil, {
      elapsed = Now - self.LastQueryProductTimeStamp,
      sdk_arrived = next(self.SDKGoodsTable) ~= nil,
      server_arrived = nil ~= next(self.ServerGoodsTable)
    })
    self:FinishQueryProductInfo(true)
  end
end

function PaymentSystem:PayCall(Goods_id, GoodsName)
  local goodsName = GoodsName
  if type(goodsName) ~= "string" or "" == goodsName then
    _SP.Logger.LogWarn("[payment] PaymentSystem:PayCall GoodsName is missing or empty, goods_id=%s, use empty string instead", tostring(Goods_id))
    goodsName = ""
  end
  _SP.Logger.LogFormat("[payment] PaymentSystem:PayCall pay start goods_id=%s goods_name=%s", tostring(Goods_id), goodsName)
  local payInfo = self.GoodsTable[Goods_id]
  PaymentTrack.Report(PaymentTrack.Step.PayCall, Goods_id, nil, {
    goods_name = goodsName,
    price = payInfo and payInfo.Price,
    currency = payInfo and payInfo.Currency,
    price_source = payInfo and payInfo.PriceSource,
    channel = self.ChannelName
  })
  if not self:PreCreateOrder(Goods_id, goodsName) then
    return -1
  else
    return 0
  end
end

function PaymentSystem:IsOrderInProgress()
  return self.OrderBook:IsBusy()
end

function PaymentSystem:InterruptPendingCreateOrder(Reason, State, Now, ErrorCode)
  local pending = self.OrderBook:TakeRequest()
  if nil == pending then
    return false
  end
  local elapsed = (Now or os.time()) - pending.RequestTime
  local state = State or PaymentSystem.PayState.CreateOrderInterrupted
  local errorCode = ErrorCode or state
  _SP.Logger.LogWarn("[payment] PaymentSystem:InterruptPendingCreateOrder goods_id=%s request_id=%s reason=%s state=%s error_code=%s elapsed=%s", tostring(pending.goods_id), tostring(pending.request_id), tostring(Reason), tostring(state), tostring(errorCode), tostring(elapsed))
  PaymentTrack.Report(state == PaymentSystem.PayState.CreateOrderTimeout and PaymentTrack.Step.OrderTimeout or PaymentTrack.Step.OrderInterrupted, pending.goods_id, nil, {
    reason = Reason,
    request_id = pending.request_id,
    elapsed_sec = elapsed,
    state = state,
    error_code = errorCode
  })
  self:BroadcastPayEvent(state, errorCode, Reason, 0, 0, 0, 0)
  return true
end

function PaymentSystem:OnCreateOrderReconnecting()
  self:InterruptPendingCreateOrder("network_reconnecting")
end

function PaymentSystem:OnCreateOrderReconnectAck()
  self:InterruptPendingCreateOrder("network_reconnect_ack")
end

function PaymentSystem:CreateOrderTimeOutCheck(Now)
  local pending = self.OrderBook:GetPendingRequest()
  if nil ~= pending and Now - pending.RequestTime >= CREATE_ORDER_TIMEOUT then
    return self:InterruptPendingCreateOrder("create_order_timeout", PaymentSystem.PayState.CreateOrderTimeout, Now)
  end
  return false
end

function PaymentSystem:CanHandleCreateOrderResponse(MsgInfo, ReceivedTime)
  local pending = self.OrderBook:GetPendingRequest()
  local requestId = MsgInfo and MsgInfo.request_id
  local reason
  if nil == pending then
    reason = "no_pending"
  elseif type(requestId) ~= "number" or requestId < 1 or requestId > MAX_REQUEST_ID or 0 ~= requestId % 1 then
    reason = "missing_request_id"
  elseif requestId ~= pending.request_id then
    reason = "request_id_mismatch"
  end
  if nil ~= reason then
    _SP.Logger.LogError("[payment] PaymentSystem:CanHandleCreateOrderResponse rejected, reason=%s request_id=%s pending_request_id=%s goods_id=%s result=%s", reason, tostring(requestId), tostring(pending and pending.request_id), tostring(MsgInfo and MsgInfo.goods_id), tostring(MsgInfo and MsgInfo.result))
    PaymentTrack.Report(PaymentTrack.Step.OrderResOrphan, MsgInfo and MsgInfo.goods_id, nil, {
      developer_payload = MsgInfo and MsgInfo.developer_payload,
      result = MsgInfo and MsgInfo.result,
      request_id = requestId,
      pending_request_id = pending and pending.request_id,
      reason = reason
    })
    return false
  end
  if self:CreateOrderTimeOutCheck(ReceivedTime or os.time()) then
    return false
  end
  if nil == MsgInfo or nil == MsgInfo.result then
    self:InterruptPendingCreateOrder("create_order_invalid_response", PaymentSystem.PayState.CreateOrderInvalidResponse, nil, _SP.MsgEnum.EnmTextCode.ENM_TEXT_CHARGE_ORDER_STATE)
    return false
  end
  if 0 == MsgInfo.result and nil ~= MsgInfo.goods_id and MsgInfo.goods_id ~= pending.goods_id then
    self:InterruptPendingCreateOrder("create_order_goods_mismatch", PaymentSystem.PayState.CreateOrderInvalidResponse, nil, _SP.MsgEnum.EnmTextCode.ENM_TEXT_CHARGE_ORDER_STATE)
    return false
  end
  return true
end

function PaymentSystem:PreCreateOrder(Goods_id, GoodsName)
  if self:IsOrderInProgress() then
    _SP.Logger.LogWarn("[payment] PaymentSystem:PreCreateOrder rejected, another order is in progress, goods_id=%s cur_order=%s pending_order=%s", tostring(Goods_id), tostring(self.OrderBook:GetCurrentOrder() and self.OrderBook:GetCurrentOrder().developer_payload), tostring(self.OrderBook:GetPendingRequest() and self.OrderBook:GetPendingRequest().goods_id))
    PaymentTrack.Report(PaymentTrack.Step.PayRejectBusy, Goods_id, nil, {
      cur_order = self.OrderBook:GetCurrentOrder() and self.OrderBook:GetCurrentOrder().developer_payload,
      pending_goods_id = self.OrderBook:GetPendingRequest() and self.OrderBook:GetPendingRequest().goods_id
    })
    self:BroadcastPayEvent(PaymentSystem.PayState.OrderInProgress, 0, "another order is in progress", 0, 0, 0, 0)
    return false
  end
  local payInfo = self.GoodsTable[Goods_id]
  if not payInfo then
    _SP.Logger.LogError("[payment] PaymentSystem:PreCreateOrder failed, goods not in GoodsTable, goods_id=%s", tostring(Goods_id))
    PaymentTrack.Report(PaymentTrack.Step.PayRejectNoGoods, Goods_id, nil, {
      strict_sdk_only = self:IsStrictSDKGoodsMode()
    })
    self:BroadcastPayEvent(PaymentSystem.PayState.ClientCheckFail, 0, "goods info not found", 0, 0, 0, 0)
    return false
  end
  if not (payInfo.Currency and payInfo.Currency ~= "" and payInfo.Price) or "" == payInfo.Price then
    _SP.Logger.LogError("[payment] PaymentSystem:PreCreateOrder failed, currency or price is empty, goods_id=%s currency=%s price=%s price_source=%s", tostring(Goods_id), tostring(payInfo.Currency), tostring(payInfo.Price), tostring(payInfo.PriceSource))
    PaymentTrack.Report(PaymentTrack.Step.PayRejectNoPrice, Goods_id, nil, {
      price = payInfo.Price,
      currency = payInfo.Currency,
      price_source = payInfo.PriceSource
    })
    self:BroadcastPayEvent(PaymentSystem.PayState.ClientCheckFail, 0, "goods price or currency is empty", 0, 0, 0, 0)
    return false
  end
  local body = {
    goods_id = Goods_id,
    currency = payInfo.Currency,
    price = payInfo.Price,
    channel = self.ChannelName,
    region = self:GetRegion(),
    request_id = NewRequestId()
  }
  if not self.OrderBook:BeginRequest(Goods_id, GoodsName, os.time(), body.request_id) then
    self:BroadcastPayEvent(PaymentSystem.PayState.CreateOrderRejected, 0, "create order request rejected, another request is pending", 0, 0, 0, 0)
    return false
  end
  _SP.Logger.LogFormat("[payment] PaymentSystem:PreCreateOrder send create-order req CS_CHARGE_GOODS_ORDER goods_id=%s goods_name=%s currency=%s price=%s channel=%s region=%s request_id=%s", tostring(Goods_id), tostring(GoodsName), tostring(body.currency), tostring(body.price), tostring(self.ChannelName), tostring(body.region), tostring(body.request_id))
  PaymentTrack.Report(PaymentTrack.Step.OrderReq, Goods_id, nil, {
    request_id = body.request_id,
    currency = body.currency,
    price = body.price,
    price_source = payInfo.PriceSource,
    channel = body.channel,
    region = body.region
  })
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_CHARGE_GOODS_ORDER, body, false)
  return true
end

function PaymentSystem:OnOrderCreateRes(MsgInfo)
  local receivedTime = os.time()
  if not self:CanHandleCreateOrderResponse(MsgInfo, receivedTime) then
    return
  end
  _SP.Logger.LogFormat("[payment] PaymentSystem:OnOrderCreateRes result=%s goods_id=%s developer_payload=%s request_id=%s", tostring(MsgInfo.result), tostring(MsgInfo.goods_id), tostring(MsgInfo.developer_payload), tostring(MsgInfo.request_id))
  if 0 ~= MsgInfo.result then
    _SP.Logger.LogWarn("[payment] PaymentSystem:OnOrderCreateRes failed, result=%s goods_id=%s", tostring(MsgInfo.result), tostring(MsgInfo.goods_id))
    PaymentTrack.Report(PaymentTrack.Step.OrderFail, MsgInfo.goods_id, nil, {
      request_id = MsgInfo.request_id,
      result = MsgInfo.result
    })
    self.OrderBook:TakeRequest()
    self:BroadcastPayEvent(PaymentSystem.PayState.ServerOrderFail, MsgInfo.result, "server create order failed", 0, 0, 0, 0)
    return
  end
  PaymentTrack.Report(PaymentTrack.Step.OrderSuccess, MsgInfo.goods_id, nil, {
    request_id = MsgInfo.request_id,
    developer_payload = MsgInfo.developer_payload,
    currency = MsgInfo.currency,
    price = MsgInfo.price
  })
  self:CreateOrder(MsgInfo, receivedTime)
end

function PaymentSystem:CreateOrder(MsgInfo, ReceivedTime)
  if not self:CanHandleCreateOrderResponse(MsgInfo, ReceivedTime) then
    return
  end
  _SP.Logger.LogFormat("[payment] PaymentSystem:CreateOrder recv server order info goods_id=%s currency=%s price=%s developer_payload=%s notify_id=%s order_sign=%s", tostring(MsgInfo.goods_id), tostring(MsgInfo.currency), tostring(MsgInfo.price), tostring(MsgInfo.developer_payload), tostring(MsgInfo.notify_id), tostring(MsgInfo.order_sign))
  if 0 ~= MsgInfo.result then
    self:OnOrderCreateRes(MsgInfo)
    return
  end
  local pendingOrder = self.OrderBook:TakeRequest()
  local curOrder = self.OrderBook:GetCurrentOrder()
  if nil ~= curOrder then
    _SP.Logger.LogError("[payment] PaymentSystem:CreateOrder dropped, another order is still open. dropped_payload=%s cur_order_payload=%s", tostring(MsgInfo.developer_payload), tostring(curOrder.developer_payload))
    PaymentTrack.Report(PaymentTrack.Step.PayRejectBusy, MsgInfo.goods_id, nil, {
      dropped_payload = MsgInfo.developer_payload,
      cur_order = curOrder.developer_payload
    })
    self:BroadcastPayEvent(PaymentSystem.PayState.OrderInProgress, 0, "another order is in progress", 0, 0, 0, 0)
    return
  end
  local developerPayload = MsgInfo.developer_payload
  if nil == developerPayload or "" == developerPayload then
    _SP.Logger.LogError("[payment] PaymentSystem:CreateOrder dropped, developer_payload is empty. goods_id=%s", tostring(MsgInfo.goods_id))
    PaymentTrack.Report(PaymentTrack.Step.OrderInvalid, MsgInfo.goods_id, nil, nil)
    self:BroadcastPayEvent(PaymentSystem.PayState.CreateOrderInvalidResponse, _SP.MsgEnum.EnmTextCode.ENM_TEXT_CHARGE_ORDER_STATE, "server order missing developer_payload", 0, 0, 0, 0)
    return
  end
  local goodsName = pendingOrder.name
  local order = {
    OrderTime = os.time(),
    request_id = pendingOrder.request_id,
    goods_id = MsgInfo.goods_id,
    currency = MsgInfo.currency,
    price = MsgInfo.price,
    developer_payload = developerPayload,
    notify_id = MsgInfo.notify_id,
    order_sign = MsgInfo.order_sign,
    game_header_payload = MsgInfo.game_header_payload,
    channel = self.ChannelName,
    name = goodsName,
    desc = ""
  }
  self.OrderBook:OpenOrder(order)
  _SP.Logger.LogFormat("[payment] PaymentSystem:CreateOrder invoke SDK cashier CallPay_CPP goods_id=%s goods_name=%s currency=%s price=%s channel=%s developer_payload=%s order_sign=%s notify_id=%s", tostring(order.goods_id), tostring(order.name), tostring(order.currency), tostring(order.price), tostring(order.channel), tostring(order.developer_payload), tostring(order.order_sign), tostring(order.notify_id))
  PaymentTrack.Report(PaymentTrack.Step.CashierCall, order.goods_id, nil, {
    request_id = order.request_id,
    developer_payload = order.developer_payload,
    currency = order.currency,
    price = order.price,
    channel = order.channel
  })
  UE.FPayExtension.CallPay_CPP(_SP.GetWorld(), order.goods_id, order.currency, order.price, order.name, order.desc, order.channel, order.developer_payload, order.order_sign, order.notify_id)
end

function PaymentSystem:OnOrderCreateResBySDK(State, OrderId, ErrorCode, Message, DeveloperPayload, RemainPaymentAmount, PaymentSingleLimit, PaymentDailyAmount, PaymentMonthAmount)
  local stateDesc = 1 == State and "success" or 0 == State and "fail" or 2 == State and "cancel" or "other(" .. tostring(State) .. ")"
  _SP.Logger.LogFormat("[payment] PaymentSystem:OnOrderCreateResBySDK SDK pay result State=%s(%s) OrderId=%s ErrorCode=%s Message=%s DeveloperPayload=%s remain=%s singleLimit=%s dailyLimit=%s monthlyLimit=%s", tostring(State), stateDesc, tostring(OrderId), tostring(ErrorCode), tostring(Message), tostring(DeveloperPayload), tostring(RemainPaymentAmount), tostring(PaymentSingleLimit), tostring(PaymentDailyAmount), tostring(PaymentMonthAmount))
  if 0 == State then
    _SP.Logger.LogFormat("[payment] PaymentSystem:OnOrderCreateResBySDK pay failed, remove waiting order DeveloperPayload=%s", tostring(DeveloperPayload))
    self.OrderBook:DropWaiting(DeveloperPayload)
  elseif 1 == State then
    local order = self.OrderBook:FindWaiting(DeveloperPayload)
    local bShippedFirst = false
    if nil == order then
      order = self.OrderBook:FindCompleted(DeveloperPayload)
      bShippedFirst = nil ~= order
    end
    if nil ~= order and nil ~= order.PayDoneTime then
      _SP.Logger.LogWarn("[payment] PaymentSystem:OnOrderCreateResBySDK duplicated pay callback, already handled at %s, DeveloperPayload=%s", tostring(order.PayDoneTime), tostring(DeveloperPayload))
      PaymentTrack.Report(PaymentTrack.Step.PayDuplicate, order.goods_id, OrderId, {
        developer_payload = DeveloperPayload,
        pay_done_time = order.PayDoneTime
      })
      self.OrderBook:CloseCurrentOrder()
      return
    end
    if nil == order then
      _SP.Logger.LogWarn("[payment] PaymentSystem:OnOrderCreateResBySDK pay success but order not found, DeveloperPayload=%s", tostring(DeveloperPayload))
      PaymentTrack.Report(PaymentTrack.Step.PayOrderMissing, nil, OrderId, {developer_payload = DeveloperPayload})
    else
      order.PayDoneTime = os.time()
      _SP.Logger.LogFormat("[payment] PaymentSystem:OnOrderCreateResBySDK pay success, mark PayDoneTime, shipped_first=%s DeveloperPayload=%s", tostring(bShippedFirst), tostring(DeveloperPayload))
    end
    if nil == self.OrderBook:GetCurrentOrder() then
      _SP.Logger.LogWarn("[payment] PaymentSystem:OnOrderCreateResBySDK no current order, order time out? DeveloperPayload=%s", tostring(DeveloperPayload))
    end
  elseif 2 == State then
    _SP.Logger.LogFormat("[payment] PaymentSystem:OnOrderCreateResBySDK user cancelled, remove waiting order DeveloperPayload=%s", tostring(DeveloperPayload))
    self.OrderBook:DropWaiting(DeveloperPayload)
  end
  local trackOrder = self.OrderBook:GetCurrentOrder() or self.OrderBook:FindWaiting(DeveloperPayload) or self.OrderBook:FindCompleted(DeveloperPayload)
  local payStep = PaymentTrack.Step.PayUnknown
  if 1 == State then
    payStep = PaymentTrack.Step.PaySuccess
  elseif 0 == State then
    payStep = PaymentTrack.Step.PayFail
  elseif 2 == State then
    payStep = PaymentTrack.Step.PayCancel
  end
  PaymentTrack.Report(payStep, trackOrder and trackOrder.goods_id, OrderId, {
    developer_payload = DeveloperPayload,
    state = State,
    error_code = ErrorCode,
    message = Message,
    order_to_pay_sec = trackOrder and trackOrder.OrderTime and os.time() - trackOrder.OrderTime
  })
  self.OrderBook:CloseCurrentOrder()
  _SP.Logger.LogFormat("[payment] PaymentSystem:OnOrderCreateResBySDK broadcast pay result State=%s(%s)", tostring(State), stateDesc)
  self:BroadcastPayEvent(State, ErrorCode, Message, RemainPaymentAmount, PaymentSingleLimit, PaymentDailyAmount, PaymentMonthAmount)
end

function PaymentSystem:OnShippedNotify(MsgInfo)
  _SP.Logger.LogFormat("[payment] PaymentSystem:OnShippedNotify result=%s goods_id=%s developer_payload=%s", tostring(MsgInfo and MsgInfo.result), tostring(MsgInfo and MsgInfo.goods_id), tostring(MsgInfo and MsgInfo.developer_payload))
  if nil == MsgInfo then
    return
  end
  if 0 ~= MsgInfo.result then
    _SP.Logger.LogWarn("[payment] PaymentSystem:OnShippedNotify ship failed, result=%s goods_id=%s developer_payload=%s", tostring(MsgInfo.result), tostring(MsgInfo.goods_id), tostring(MsgInfo.developer_payload))
    PaymentTrack.Report(PaymentTrack.Step.ShipFail, MsgInfo.goods_id, nil, {
      developer_payload = MsgInfo.developer_payload,
      result = MsgInfo.result
    })
    self:BroadcastShiptInfo(MsgInfo.result, MsgInfo.goods_id)
    return
  end
  local shippedOrder = self.OrderBook:MarkShipped(MsgInfo.developer_payload)
  local payCallbackArrived, payToShipSec, orderToShipSec
  if nil ~= shippedOrder then
    local now = os.time()
    payCallbackArrived = nil ~= shippedOrder.PayDoneTime
    payToShipSec = shippedOrder.PayDoneTime and now - shippedOrder.PayDoneTime
    orderToShipSec = shippedOrder.OrderTime and now - shippedOrder.OrderTime
  end
  _SP.Logger.LogFormat("[payment] PaymentSystem:OnShippedNotify ship success is_game_order=%s goods_id=%s developer_payload=%s pay_callback_arrived=%s pay_to_ship_sec=%s order_to_ship_sec=%s", tostring(nil ~= shippedOrder), tostring(MsgInfo.goods_id), tostring(MsgInfo.developer_payload), tostring(payCallbackArrived), tostring(payToShipSec), tostring(orderToShipSec))
  PaymentTrack.Report(PaymentTrack.Step.ShipSuccess, MsgInfo.goods_id, nil, {
    developer_payload = MsgInfo.developer_payload,
    is_game_order = nil ~= shippedOrder,
    pay_callback_arrived = payCallbackArrived,
    pay_to_ship_sec = payToShipSec,
    order_to_ship_sec = orderToShipSec
  })
  self:BroadcastShiptInfo(MsgInfo.result, MsgInfo.goods_id)
end

function PaymentSystem:OrderTimeOutCheck(CurTime)
  local curOrder = self.OrderBook:GetCurrentOrder()
  if nil ~= curOrder and not curOrder.PayTimeoutLogged and CurTime - curOrder.OrderTime >= ORDER_TIMEOUT then
    curOrder.PayTimeoutLogged = true
    _SP.Logger.LogError("[payment] PaymentSystem:OrderTimeOutCheck pay result not arrived, keep waiting. goods_id=%s developer_payload=%s elapsed=%s", tostring(curOrder.goods_id), tostring(curOrder.developer_payload), tostring(CurTime - curOrder.OrderTime))
    PaymentTrack.Report(PaymentTrack.Step.PayResultMissing, curOrder.goods_id, nil, {
      developer_payload = curOrder.developer_payload,
      elapsed_sec = CurTime - curOrder.OrderTime
    })
  end
  for _, target in self.OrderBook:EachWaiting() do
    local bWaitingShip = nil ~= target.PayDoneTime and 0 ~= target.PayDoneTime
    local bNotCalled = not target.isCall
    if bWaitingShip and bNotCalled and CurTime - target.PayDoneTime >= SHIP_TIMEOUT then
      _SP.Logger.LogWarn("[payment] PaymentSystem:OrderTimeOutCheck ship timeout, goods_id=%s developer_payload=%s", tostring(target.goods_id), tostring(target.developer_payload))
      target.isCall = true
      PaymentTrack.Report(PaymentTrack.Step.ShipTimeout, target.goods_id, nil, {
        developer_payload = target.developer_payload,
        pay_to_now_sec = CurTime - target.PayDoneTime
      })
    end
  end
end

function PaymentSystem:BroadcastPayEvent(State, ErrorCode, Message, RemainPaymentAmount, PaymentSingleLimit, PaymentDailyAmount, PaymentMonthAmount)
  if self.OnPayDoneDelegate then
    self.OnPayDoneDelegate:Broadcast(State, ErrorCode, Message, RemainPaymentAmount, PaymentSingleLimit, PaymentDailyAmount, PaymentMonthAmount)
  end
end

function PaymentSystem:BroadcastShiptInfo(Result, Goods_id)
  if self.OnPayShippedDelegate then
    self.OnPayShippedDelegate:Broadcast(Result, Goods_id)
  end
end

return PaymentSystem
