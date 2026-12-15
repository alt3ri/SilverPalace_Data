local OutsideAttributeDisplaySourceData = {}
local attr_common_ratio = 1.0E-4
OutsideAttributeDisplaySourceData.__metatable = false
OutsideAttributeDisplaySourceData.__index = OutsideAttributeDisplaySourceData

function OutsideAttributeDisplaySourceData:__newindex(key, value)
  _SP.Logger.LogWarn("[OutsideAttributeDisplaySourceData] Can't add new member (key = %s, value = %s) !", tostring(key), tostring(value))
end

function OutsideAttributeDisplaySourceData:__tostring()
  return self:ToString()
end

function OutsideAttributeDisplaySourceData.GetOutsideAttributeSourceTable(try)
  local source_table = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_OutsideAttributeSourceTable)
  if nil == source_table and not try then
    _SP.Logger.LogCfgError("C_OutsideAttributeSourceTable", nil, nil, "[OutsideAttributeDisplaySourceData] C_OutsideAttributeSourceTable not found !")
  end
  return source_table
end

function OutsideAttributeDisplaySourceData.GetOutsideAttributeSourceConfig(attr_source, try)
  local source_table = OutsideAttributeDisplaySourceData.GetOutsideAttributeSourceTable(try)
  if nil == source_table then
    return nil
  end
  local source_config = source_table[attr_source]
  if nil == source_config and not try then
    _SP.Logger.LogCfgError("C_OutsideAttributeSourceTable", attr_source, nil, "[OutsideAttributeDisplaySourceData] Source config not found by ID = %s !", tostring(attr_source))
  end
  return source_config
end

function OutsideAttributeDisplaySourceData.New(attr_enum, attr_source, base_value_no_ratio, extra_value_no_ratio)
  local source_config = OutsideAttributeDisplaySourceData.GetOutsideAttributeSourceConfig(attr_source)
  if nil == source_config then
    return nil
  end
  local outside_attribute_data_class = require("Module/CommonSubModule/SubModule_OutsideAttribute/Utility/OutsideAttributeData")
  local floored_base_value = math.floor(base_value_no_ratio)
  local floored_extra_value = math.floor(extra_value_no_ratio)
  local instance = setmetatable({
    Source = attr_source,
    Prefix = source_config.Prefix,
    BaseValue = outside_attribute_data_class.GetOutsideAttributeValueString(attr_enum, floored_base_value * attr_common_ratio),
    ExtraValue = outside_attribute_data_class.GetOutsideAttributeValueString(attr_enum, floored_extra_value * attr_common_ratio),
    Order = source_config.Order or 0,
    _base_value_no_ratio = floored_base_value,
    _extra_value_no_ratio = floored_extra_value,
    _const_self = nil
  }, OutsideAttributeDisplaySourceData)
  return instance
end

function OutsideAttributeDisplaySourceData:Const()
  if self._const_self == nil then
    rawset(self, "_const_self", _SP.SPUtil.MakeDeepConst(self))
  end
  return self._const_self
end

function OutsideAttributeDisplaySourceData:HasBaseValue()
  return 0 ~= self._base_value_no_ratio
end

function OutsideAttributeDisplaySourceData:HasExtraValue()
  return 0 ~= self._extra_value_no_ratio
end

function OutsideAttributeDisplaySourceData:ToString()
  return string.format("%s(Source: %s, Base: %s, Extra: %s)", tostring(self.Prefix), tostring(self.Source), tostring(self.BaseValue), tostring(self.ExtraValue))
end

return OutsideAttributeDisplaySourceData
