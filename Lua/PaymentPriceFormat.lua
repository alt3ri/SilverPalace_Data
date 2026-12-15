local PaymentPriceFormat = {}
local GROUP_WESTERN = 1
local GROUP_INDIAN = 2
local FORMATS = {
  CNY = {
    Group = ",",
    Decimal = ".",
    Digits = 2
  },
  USD = {
    Group = ",",
    Decimal = ".",
    Digits = 2
  },
  EUR = {
    Group = ".",
    Decimal = ",",
    Digits = 2,
    bSuffix = true,
    bSpace = true
  },
  AUD = {
    Group = ",",
    Decimal = ".",
    Digits = 2
  },
  BRL = {
    Group = ".",
    Decimal = ",",
    Digits = 2
  },
  CAD = {
    Group = ",",
    Decimal = ".",
    Digits = 2
  },
  GBP = {
    Group = ",",
    Decimal = ".",
    Digits = 2
  },
  HKD = {
    Group = ",",
    Decimal = ".",
    Digits = 2
  },
  IDR = {Group = ".", Digits = 0},
  INR = {
    Group = ",",
    Decimal = ".",
    Digits = 2,
    Style = GROUP_INDIAN
  },
  JPY = {Group = ",", Digits = 0},
  KRW = {Group = ",", Digits = 0},
  MYR = {
    Group = ",",
    Decimal = ".",
    Digits = 2
  },
  SGD = {
    Group = ",",
    Decimal = ".",
    Digits = 2
  },
  THB = {
    Group = ",",
    Decimal = ".",
    Digits = 2
  },
  TWD = {
    Group = ",",
    Decimal = ".",
    Digits = 2
  },
  PHP = {
    Group = ",",
    Decimal = ".",
    Digits = 2
  },
  RUB = {
    Group = " ",
    Digits = 0,
    bSuffix = true,
    bSpace = true
  }
}

function PaymentPriceFormat.HasFormat(Currency)
  return nil ~= Currency and nil ~= FORMATS[Currency]
end

local function GroupDigits(IntStr, Sep, Style)
  if nil == Sep or "" == Sep or #IntStr <= 3 then
    return IntStr
  end
  if Style == GROUP_INDIAN then
    local parts = {
      IntStr:sub(-3)
    }
    local rest = IntStr:sub(1, -4)
    while #rest > 2 do
      table.insert(parts, 1, rest:sub(-2))
      rest = rest:sub(1, -3)
    end
    if #rest > 0 then
      table.insert(parts, 1, rest)
    end
    return table.concat(parts, Sep)
  end
  local out, cnt = IntStr
  repeat
    out, cnt = out:gsub("^(%d+)(%d%d%d)", "%1" .. Sep .. "%2")
  until 0 == cnt
  return out
end

function PaymentPriceFormat.Format(Amount, Currency, Symbol)
  if type(Amount) ~= "number" or Amount ~= Amount or Amount == math.huge or Amount == -math.huge then
    _SP.Logger.LogWarn("[payment] PaymentPriceFormat.Format invalid amount=%s currency=%s", tostring(Amount), tostring(Currency))
    return nil
  end
  if Amount < 0 then
    _SP.Logger.LogWarn("[payment] PaymentPriceFormat.Format negative amount=%s currency=%s", tostring(Amount), tostring(Currency))
    return nil
  end
  local fmt = nil ~= Currency and FORMATS[Currency]
  if not fmt then
    _SP.Logger.LogWarn("[payment] PaymentPriceFormat.Format no display format for currency=%s, amount=%s", tostring(Currency), tostring(Amount))
    return nil
  end
  if type(Symbol) ~= "string" or "" == Symbol then
    _SP.Logger.LogWarn("[payment] PaymentPriceFormat.Format symbol is empty, currency=%s", tostring(Currency))
    return nil
  end
  local text = string.format("%." .. tostring(fmt.Digits) .. "f", Amount)
  local intStr, decStr = text:match("^(%d+)%.?(%d*)$")
  if nil == intStr then
    _SP.Logger.LogWarn("[payment] PaymentPriceFormat.Format can not split number, text=%s currency=%s", tostring(text), tostring(Currency))
    return nil
  end
  local number = GroupDigits(intStr, fmt.Group, fmt.Style)
  if fmt.Digits > 0 then
    number = number .. fmt.Decimal .. decStr
  end
  if fmt.bSuffix then
    return number .. (fmt.bSpace and " " or "") .. Symbol
  end
  return Symbol .. (fmt.bSpace and " " or "") .. number
end

return PaymentPriceFormat
