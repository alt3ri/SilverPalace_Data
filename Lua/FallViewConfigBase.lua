local FVC_GMUI = {}

function FVC_GMUI:New(o)
  o = o or {}
  self.__index = self
  o.super = self
  setmetatable(o, self)
  self:OnConstruct()
  return o
end

FVC_GMUI.FallViewConfig = {}
FVC_GMUI.FallViewList = {}

local function ConfigNewIndex(t, k, v)
  if type(v) ~= "table" then
    _SP.Logger.LogError("FallViewConfig Value is no table!!")
    return
  end
  local TableData = require("Global/Common/TableDataMonitor"):New(v)
  TableData:OpenNewIndex(true)
  rawset(FVC_GMUI.FallViewConfig, k, require("Global/Common/TableDataMonitor"):New(v))
end

function FVC_GMUI:OnConstruct()
  local mt = {__newindex = ConfigNewIndex}
  setmetatable(FVC_GMUI.FallViewConfig, mt)
  for key, value in pairs(FVC_GMUI.FallViewList) do
    local tableData = require("Global/Common/TableDataMonitor"):New({})
    tableData:SetWhiteList(value)
    self.FallViewConfig[key] = tableData
  end
end

return FVC_GMUI
