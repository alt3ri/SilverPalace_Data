local ChargeItem = {}
ChargeItem.__index = ChargeItem

function ChargeItem:stringToEnum(enumTable, enumStr, default)
  return enumTable[enumStr] or default or enumTable.ENM_PERIOD_NONE
end

local function validateNumber(value, default)
  return type(value) == "number" and value or default
end

local function validateString(value, default)
  return type(value) == "string" and value or default
end

local function validateTable(value, default)
  return type(value) == "table" and value or default
end

function ChargeItem:new()
  local self = setmetatable({}, ChargeItem)
  self.ID = 0
  self.ChargeType = 1
  self.SubID = 0
  self.Currency = "cny"
  self.ShowPrice = "0.0"
  self.AreasID = {}
  self.StartTime = 0
  self.EndTime = 0
  self.PeriodType = 0
  self.PeriodNum = -1
  self.IsShow = true
  self.IsFirstPresent = true
  return self
end

function ChargeItem:Update(init)
  self.ID = validateNumber(init and init.ID, 0)
  self.ChargeType = validateNumber(init and init.ChargeType, 1)
  self.SubID = validateNumber(init and init.SubID, 0)
  self.Currency = validateString(init and init.Currency, "cny")
  self.ShowPrice = init.RealPrice or "0.0"
  self.AreasID = validateTable(init and init.AreasID, {})
  self.StartTime = validateNumber(init and init.StartTime, 0)
  self.EndTime = validateNumber(init and init.EndTime, 0)
  self.PeriodType = init.PeriodType or 0
  self.PeriodNum = validateNumber(init and init.PeriodNum, -1)
  self.IsShow = init.IsShow
  self.IsFirstPresent = init.isFirstCharge
end

return ChargeItem
