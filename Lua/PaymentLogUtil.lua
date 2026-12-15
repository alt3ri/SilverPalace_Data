local PaymentLogUtil = {}
local LOG_GOODS_PER_LINE = 5

local function AppendKV(Parts, Key, Value)
  if nil == Value then
    return
  end
  local str = tostring(Value)
  if "" == str then
    return
  end
  Parts[#Parts + 1] = tostring(Key) .. "=" .. str
end

function PaymentLogUtil.FormatGoodsLine(Goods, Fields)
  local parts = {}
  if Fields then
    for _, key in ipairs(Fields) do
      AppendKV(parts, key, Goods[key])
    end
  elseif type(Goods) == "table" then
    local keys = {}
    for key in pairs(Goods) do
      keys[#keys + 1] = key
    end
    table.sort(keys, function(a, b)
      return tostring(a) < tostring(b)
    end)
    for _, key in ipairs(keys) do
      local value = Goods[key]
      AppendKV(parts, key, type(value) == "table" and "<table>" or value)
    end
  else
    parts[1] = tostring(Goods)
  end
  return table.concat(parts, ",")
end

function PaymentLogUtil.LogGoodsList(Tag, GoodsList, Fields)
  if nil == GoodsList then
    _SP.Logger.LogFormat("[payment] %s goods list is nil", Tag)
    return
  end
  local lineGoods = {}
  local total = 0
  
  local function FlushLine()
    if #lineGoods > 0 then
      _SP.Logger.LogFormat("[payment] %s %s", Tag, table.concat(lineGoods, " | "))
      lineGoods = {}
    end
  end
  
  for _, v in pairs(GoodsList) do
    total = total + 1
    lineGoods[#lineGoods + 1] = "[" .. PaymentLogUtil.FormatGoodsLine(v, Fields) .. "]"
    if #lineGoods >= LOG_GOODS_PER_LINE then
      FlushLine()
    end
  end
  FlushLine()
  _SP.Logger.LogFormat("[payment] %s total=%d", Tag, total)
end

function PaymentLogUtil.LogServerGoodsList(GoodsList)
  PaymentLogUtil.LogGoodsList("ServerGoods", GoodsList)
end

return PaymentLogUtil
