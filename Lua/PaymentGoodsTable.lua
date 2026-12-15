local dkjson = require("Util/Json/dkjson")
local PaymentGoodsTable = {}
PaymentGoodsTable.PriceSource = {
  SDK = "SDK",
  Server = "Server",
  Fiat = "Fiat"
}
local SDK_RAW_FIELDS = {
  "Sku",
  "SkuType",
  "ShowPrice",
  "ExpiresTime",
  "AutoRenew",
  "PaymentState",
  "OrderId",
  "PurchaseTime",
  "PurchaseUid",
  "EntitlementLabel",
  "CatalogItemId"
}
local SDK_PSN_FIELDS = {"PSN_Name", "PSN_Desc"}
local SDK_OUTPUT_FIELDS = {}
for _, field in ipairs(SDK_RAW_FIELDS) do
  SDK_OUTPUT_FIELDS[#SDK_OUTPUT_FIELDS + 1] = field
end
for _, field in ipairs(SDK_PSN_FIELDS) do
  SDK_OUTPUT_FIELDS[#SDK_OUTPUT_FIELDS + 1] = field
end
PaymentGoodsTable.SDKLogFields = {
  "GoodsId",
  "Currency",
  "Price",
  "Extra"
}
for _, field in ipairs(SDK_RAW_FIELDS) do
  PaymentGoodsTable.SDKLogFields[#PaymentGoodsTable.SDKLogFields + 1] = field
end

local function ParseExtra(Extra, Goods_id)
  if nil == Extra or "" == Extra then
    return nil, nil
  end
  local ok, decoded = pcall(dkjson.decode, Extra)
  if not ok or type(decoded) ~= "table" then
    _SP.Logger.LogError("[payment] PaymentGoodsTable.ParseExtra decode failed, goods_id=%s extra=%s", tostring(Goods_id), tostring(Extra))
    return nil, nil
  end
  local name = type(decoded.name) == "string" and decoded.name or nil
  local desc = "string" == type(decoded.desc) and decoded.desc or nil
  if nil == name and nil == desc then
    _SP.Logger.LogError("[payment] PaymentGoodsTable.ParseExtra no name/desc in extra, goods_id=%s extra=%s", tostring(Goods_id), tostring(Extra))
  end
  return name, desc
end

function PaymentGoodsTable.FromChargeTable(ChargeTable)
  local localTable = {}
  if nil == ChargeTable then
    return localTable
  end
  for _, v in pairs(ChargeTable) do
    localTable[v.ID] = {
      ID = v.ID,
      Charge_Type = v.Charge_Type,
      Sub_ID = v.Sub_ID,
      Price_Tier = v.Price_Tier
    }
  end
  return localTable
end

function PaymentGoodsTable.FromSDKProducts(Products)
  local sdkTable = {}
  if nil == Products then
    _SP.Logger.LogWarn("[payment] PaymentGoodsTable.FromSDKProducts products is nil")
    return sdkTable
  end
  for _, v in pairs(Products) do
    local goodsId = tonumber(v.GoodsId)
    if nil == goodsId then
      _SP.Logger.LogError("[payment] PaymentGoodsTable.FromSDKProducts invalid GoodsId=%s", tostring(v.GoodsId))
    else
      local psnName, psnDesc = ParseExtra(v.Extra, v.GoodsId)
      local info = {
        ID = goodsId,
        Price = v.Price,
        Currency = v.Currency,
        PSN_Name = psnName,
        PSN_Desc = psnDesc
      }
      for _, field in ipairs(SDK_RAW_FIELDS) do
        info[field] = v[field]
      end
      sdkTable[goodsId] = info
    end
  end
  return sdkTable
end

function PaymentGoodsTable.FromServerGoodsList(GoodsList)
  local serverTable = {}
  if nil == GoodsList then
    return serverTable
  end
  for _, v in pairs(GoodsList) do
    serverTable[v.goods_id] = {
      ID = v.goods_id,
      Charge_Type = v.charge_type,
      Sub_ID = v.sub_id,
      Price = v.price,
      Currency = v.currency
    }
  end
  return serverTable
end

local function GetFiatPrice(FiatTable, Price_Tier, Region)
  if nil == FiatTable or nil == Price_Tier then
    return nil
  end
  local tierRow = FiatTable[Price_Tier]
  if not tierRow then
    return nil
  end
  local price = tierRow[Region]
  if nil == price or "" == price then
    return nil
  end
  return price
end

local function ResolvePrice(LocalInfo, SDKInfo, ServerInfo, Context)
  if nil ~= SDKInfo and nil ~= SDKInfo.Price and SDKInfo.Price ~= "" then
    local currency = nil ~= SDKInfo.Currency and "" ~= SDKInfo.Currency and SDKInfo.Currency or Context.Currency
    return SDKInfo.Price, currency, PaymentGoodsTable.PriceSource.SDK
  end
  if nil ~= ServerInfo and nil ~= ServerInfo.Price and ServerInfo.Price ~= "" and nil ~= ServerInfo.Currency and "" ~= ServerInfo.Currency then
    return ServerInfo.Price, ServerInfo.Currency, PaymentGoodsTable.PriceSource.Server
  end
  local fiatPrice = GetFiatPrice(Context.FiatTable, LocalInfo and LocalInfo.Price_Tier, Context.Region)
  if nil ~= fiatPrice then
    return fiatPrice, Context.Currency, PaymentGoodsTable.PriceSource.Fiat
  end
  return nil, nil, nil
end

local function CollectGoodsIds(LocalTable, SDKTable, ServerTable)
  local goodsIds = {}
  for goodsId in pairs(LocalTable) do
    goodsIds[goodsId] = true
  end
  for goodsId in pairs(ServerTable) do
    if nil == LocalTable[goodsId] then
      _SP.Logger.LogError("[payment] PaymentGoodsTable.Assemble no client goods info, goods_id=%s", tostring(goodsId))
    end
    goodsIds[goodsId] = true
  end
  for goodsId in pairs(SDKTable) do
    if nil == goodsIds[goodsId] then
      _SP.Logger.LogError("[payment] PaymentGoodsTable.Assemble unknown SDK goods, not in local or server table, goods_id=%s", tostring(goodsId))
    end
  end
  return goodsIds
end

function PaymentGoodsTable.Assemble(LocalTable, SDKTable, ServerTable, Context)
  local goodsTable = {}
  local nSDK, nServer, nFiat, nNoPrice, nStrictHidden = 0, 0, 0, 0, 0
  for goodsId in pairs(CollectGoodsIds(LocalTable, SDKTable, ServerTable)) do
    local localInfo = LocalTable[goodsId]
    local sdkInfo = SDKTable[goodsId]
    local serverInfo = ServerTable[goodsId]
    if Context.bStrictSDKOnly and nil == sdkInfo then
      nStrictHidden = nStrictHidden + 1
    else
      local info = {
        ID = goodsId,
        Charge_Type = serverInfo and serverInfo.Charge_Type or localInfo and localInfo.Charge_Type,
        Sub_ID = serverInfo and serverInfo.Sub_ID or localInfo and localInfo.Sub_ID,
        Price_Tier = localInfo and localInfo.Price_Tier,
        HasSDKData = nil ~= sdkInfo,
        HasServerData = nil ~= serverInfo
      }
      if nil ~= sdkInfo then
        for _, field in ipairs(SDK_OUTPUT_FIELDS) do
          info[field] = sdkInfo[field]
        end
      end
      local price, currency, source = ResolvePrice(localInfo, sdkInfo, serverInfo, Context)
      info.Price = price
      info.Currency = currency
      info.PriceSource = source
      if source == PaymentGoodsTable.PriceSource.SDK then
        nSDK = nSDK + 1
      elseif source == PaymentGoodsTable.PriceSource.Server then
        nServer = nServer + 1
      elseif source == PaymentGoodsTable.PriceSource.Fiat then
        nFiat = nFiat + 1
      else
        nNoPrice = nNoPrice + 1
        _SP.Logger.LogCfgError("P_FiatCurrencyTable", info.Price_Tier, Context.Region, "[payment] PaymentGoodsTable no price from SDK/Server/Fiat, goods_id=%s tier=%s region=%s channel=%s", tostring(goodsId), tostring(info.Price_Tier), tostring(Context.Region), tostring(Context.ChannelName))
      end
      goodsTable[goodsId] = info
    end
  end
  _SP.Logger.LogFormat("[payment] PaymentGoodsTable.Assemble region=%s currency=%s channel=%s strict=%s | sdk=%d server=%d fiat=%d no_price=%d strict_hidden=%d", tostring(Context.Region), tostring(Context.Currency), tostring(Context.ChannelName), tostring(Context.bStrictSDKOnly), nSDK, nServer, nFiat, nNoPrice, nStrictHidden)
  return goodsTable
end

return PaymentGoodsTable
