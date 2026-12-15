local OutsideAttributeDataClass = require("Module/CommonSubModule/SubModule_OutsideAttribute/Utility/OutsideAttributeData")
local OutsideAttributeDisplayData = {}
OutsideAttributeDisplayData.__metatable = false
OutsideAttributeDisplayData.__index = OutsideAttributeDisplayData

function OutsideAttributeDisplayData:__newindex(key, value)
  _SP.Logger.LogWarn("[OutsideAttributeDisplayData] Can't add new member (key = %s, value = %s) !", tostring(key), tostring(value))
end

function OutsideAttributeDisplayData:__tostring()
  return self:ToString()
end

function OutsideAttributeDisplayData.GetOutsideAttributeTable(try)
  return OutsideAttributeDataClass.GetOutsideAttributeTable(try)
end

function OutsideAttributeDisplayData.GetOutsideAttributeConfig(attr_enum, try)
  return OutsideAttributeDataClass.GetOutsideAttributeConfig(attr_enum, try)
end

function OutsideAttributeDisplayData.IsPercentageAttribute(any_attr_enum)
  return OutsideAttributeDataClass.IsPercentageAttribute(any_attr_enum)
end

function OutsideAttributeDisplayData.GetOutsideAttributeValueString(any_attr_enum, value)
  return OutsideAttributeDataClass.GetOutsideAttributeValueString(any_attr_enum, value)
end

function OutsideAttributeDisplayData.GetOutsideAttributeDisplayTable(try)
  return OutsideAttributeDataClass.GetOutsideAttributeDisplayTable(try)
end

function OutsideAttributeDisplayData.GetOutsideAttributeDisplayConfig(attr_name, try)
  return OutsideAttributeDataClass.GetOutsideAttributeDisplayConfigByName(attr_name, try)
end

function OutsideAttributeDisplayData.GetOutsideAttributeEntryTable(try)
  local C_OutsideAttributeEntryTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_OutsideAttributeEntryTable)
  if nil == C_OutsideAttributeEntryTable and not try then
    _SP.Logger.LogCfgError("C_OutsideAttributeEntryTable", nil, nil, "[OutsideAttributeDisplayData] C_OutsideAttributeEntryTable not found !")
  end
  return C_OutsideAttributeEntryTable
end

function OutsideAttributeDisplayData.GetOutsideAttributeEntryConfig(display_entry, try)
  local C_OutsideAttributeEntryTable = OutsideAttributeDisplayData.GetOutsideAttributeEntryTable(try)
  if nil == C_OutsideAttributeEntryTable then
    return nil
  end
  for _, row in pairs(C_OutsideAttributeEntryTable) do
    if row.Entry == display_entry then
      return row
    end
  end
  if not try then
    _SP.Logger.LogWarn("[OutsideAttributeDisplayData] C_OutsideAttributeEntryTable row not found by Entry = %s !", tostring(display_entry))
  end
  return nil
end

function OutsideAttributeDisplayData.GetOutsideAttributeEntryDetailsTable(display_entry, try)
  local entry_cfg = OutsideAttributeDisplayData.GetOutsideAttributeEntryConfig(display_entry, try)
  if nil == entry_cfg then
    return nil
  end
  local table_name = entry_cfg.Sheet
  if type(table_name) ~= "string" then
    if not try then
      _SP.Logger.LogWarn("[OutsideAttributeDisplayData] Invalid C_OutsideAttributeEntryTable column Sheet = %s by Entry = %s", tostring(table_name), tostring(display_entry))
    end
    return nil
  end
  local entry_details_table = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType[table_name])
  if nil == entry_details_table and not try then
    _SP.Logger.LogCfgError(table_name, nil, nil, "[OutsideAttributeDisplayData] Table %s not found !", tostring(table_name))
  end
  return entry_details_table
end

function OutsideAttributeDisplayData.GetOutsideAttributeEntryDetailsConfig(display_entry, attr_name, try)
  local entry_details_table = OutsideAttributeDisplayData.GetOutsideAttributeEntryDetailsTable(display_entry, try)
  if nil == entry_details_table then
    return nil
  end
  for _, row in pairs(entry_details_table) do
    if row.Attribute == attr_name then
      return row
    end
  end
  if not try then
    _SP.Logger.LogWarn("[OutsideAttributeDisplayData] Entry details not found by display_entry = %s and attr_name = %s !", tostring(display_entry), tostring(attr_name))
  end
  return nil
end

function OutsideAttributeDisplayData.GetOutsideAttributeIconPathBase()
  return OutsideAttributeDataClass.GetOutsideAttributeIconPathBase()
end

function OutsideAttributeDisplayData.New(display_entry, any_attr_enum, attr_value, attr_base_value, attr_extra_value, source_list)
  local attr_name = OutsideAttributeDataClass.GetAttrName(any_attr_enum)
  if nil == attr_name then
    _SP.Logger.LogWarn("[OutsideAttributeDisplayData] Invalid attr enum = %s !", tostring(any_attr_enum))
    return nil
  end
  local display_cfg = OutsideAttributeDisplayData.GetOutsideAttributeDisplayConfig(attr_name)
  if nil == display_cfg then
    return nil
  end
  local entry_details_cfg = OutsideAttributeDisplayData.GetOutsideAttributeEntryDetailsConfig(display_entry, attr_name, true)
  local trans_index = display_cfg.Name
  local show_name = type(trans_index) == "number" and _SP.MultiLanguageManager:GetLanguageTransData(trans_index) or attr_name
  trans_index = display_cfg.Desc
  local desc = type(trans_index) == "number" and _SP.MultiLanguageManager:GetLanguageTransData(trans_index) or nil
  local value_str = OutsideAttributeDisplayData.GetOutsideAttributeValueString(any_attr_enum, attr_value)
  local base_value_str = type(attr_base_value) == "number" and OutsideAttributeDisplayData.GetOutsideAttributeValueString(any_attr_enum, attr_base_value) or value_str
  local extra_value_str = type(attr_extra_value) == "number" and 0 ~= attr_extra_value and OutsideAttributeDisplayData.GetOutsideAttributeValueString(any_attr_enum, attr_extra_value) or nil
  local instance = setmetatable({
    ID = any_attr_enum,
    Attr_Enum = attr_name,
    Icon = display_cfg.Icon,
    ShowName = show_name,
    Desc = desc,
    BaseValue = base_value_str,
    ExtraValue = extra_value_str,
    Value = value_str,
    Order = nil ~= entry_details_cfg and entry_details_cfg.Order or 0,
    SourceList = source_list
  }, OutsideAttributeDisplayData)
  return instance
end

function OutsideAttributeDisplayData.NewFromData(display_entry, outside_attribute_data)
  if nil == outside_attribute_data then
    return nil
  end
  return OutsideAttributeDisplayData.New(display_entry, outside_attribute_data:GetEnum(), outside_attribute_data:GetValue(), outside_attribute_data:GetBaseValue(), outside_attribute_data:GetExtraValue())
end

function OutsideAttributeDisplayData.NewFromBriefData(display_entry, outside_attribute_brief_data)
  if nil == outside_attribute_brief_data then
    return nil
  end
  return OutsideAttributeDisplayData.New(display_entry, outside_attribute_brief_data:GetEnum(), outside_attribute_brief_data:GetValue())
end

function OutsideAttributeDisplayData:GetIconPath()
  local icon_directory = OutsideAttributeDisplayData.GetOutsideAttributeIconPathBase()
  if nil == icon_directory then
    return nil
  end
  if _SP.SPUtil.IsNullOrEmpty(self.Icon) then
    return nil
  end
  return string.format("%s%s.%s", icon_directory, self.Icon, self.Icon)
end

function OutsideAttributeDisplayData:ToString()
  return string.format("%s(%s) = %s", tostring(self.ShowName), tostring(self.ID), tostring(self.Value))
end

return OutsideAttributeDisplayData
