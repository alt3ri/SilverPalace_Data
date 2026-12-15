local OutsideAttributeData = {}
local attr_common_unit = 10000
local attr_common_ratio = 1.0E-4
local attr_enum_map = _SP.CopyTable(_SP.DataManager.DataEnumTypeConfig.Attr_Enum, {})
local source_enum_map = _SP.CopyTable(_SP.DataManager.DataEnumTypeConfig.OutsideAttributeSource, {})
local source_enum_to_name_map = _SP.DataManager:CreateReverseLookupTable(source_enum_map)
local attr_enum_to_name_map = _SP.DataManager:CreateReverseLookupTable(attr_enum_map)
local base_attr_enum_to_name_map = _SP.DataManager:CreateReverseLookupTable(attr_enum_map)
local field_type_map = {
  _const_self = "table",
  ID = "number",
  Attr_Enum = "string",
  ModValue_Base = "table",
  ModValue_Add = "table",
  ModValue_Multi = "table",
  BaseValue_NoRatio = "number",
  BaseValue = "number",
  ExtraValue_Add_NoRatio = "number",
  ExtraValue_Add = "number",
  ExtraValue_Multi_NoRatio = "number",
  ExtraValue_Multi = "number",
  ExtraValue_NoRatio = "number",
  ExtraValue = "number",
  Value_NoRatio = "number",
  Value = "number"
}
local field_optional_map = {
  _const_self = true,
  ModValue_Base = true,
  ModValue_Add = true,
  ModValue_Multi = true
}
local attr_name_to_cfg_map = {}
local attr_enum_to_add_enum_map = {}
local add_enum_to_attr_enum_map = {}
local attr_enum_to_multi_enum_map = {}
local multi_enum_to_attr_enum_map = {}
local attr_enum_to_min_value_map = {}
local attr_enum_to_max_value_map = {}

local function clamp(value, min, max)
  return math.max(math.min(value, max), min)
end

local C_BattleAttributeTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_BattleAttributeTable)
if nil ~= C_BattleAttributeTable then
  for _, row in pairs(C_BattleAttributeTable) do
    local attr_name = attr_enum_to_name_map[row.Attr_Enum]
    if nil ~= attr_name then
      local attr_cfg_set = attr_name_to_cfg_map[attr_name]
      if nil == attr_cfg_set then
        attr_cfg_set = {}
        attr_name_to_cfg_map[attr_name] = attr_cfg_set
      end
      attr_cfg_set.public_cfg = row
      local attr_add_name = attr_name .. "_Add"
      local attr_add_enum = -(row.Attr_Enum * 10 + 1)
      attr_enum_map[attr_add_name] = attr_add_enum
      attr_enum_to_name_map[attr_add_enum] = attr_add_name
      attr_enum_to_add_enum_map[row.Attr_Enum] = attr_add_enum
      add_enum_to_attr_enum_map[attr_add_enum] = row.Attr_Enum
      local attr_multi_name = attr_name .. "_Multi"
      local attr_multi_enum = -(row.Attr_Enum * 10 + 2)
      attr_enum_map[attr_multi_name] = attr_multi_enum
      attr_enum_to_name_map[attr_multi_enum] = attr_multi_name
      attr_enum_to_multi_enum_map[row.Attr_Enum] = attr_multi_enum
      multi_enum_to_attr_enum_map[attr_multi_enum] = row.Attr_Enum
      local min_value = row.Minimum or 0
      local max_value = row.Maximum or math.huge
      attr_enum_to_min_value_map[row.Attr_Enum] = min_value
      attr_enum_to_max_value_map[row.Attr_Enum] = max_value
    end
  end
else
  _SP.Logger.LogCfgError("C_BattleAttributeTable", nil, nil, "[OutsideAttributeData] C_BattleAttributeTable not found !")
end
local C_OutsideAttributeDisplayTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_OutsideAttributeDisplayTable)
if nil ~= C_OutsideAttributeDisplayTable then
  local IsNullOrEmpty = _SP.SPUtil.IsNullOrEmpty
  for _, row in pairs(C_OutsideAttributeDisplayTable) do
    if not IsNullOrEmpty(row.Attribute) then
      local attr_cfg_set = attr_name_to_cfg_map[row.Attribute]
      if nil == attr_cfg_set then
        attr_cfg_set = {}
        attr_name_to_cfg_map[row.Attribute] = attr_cfg_set
      end
      attr_cfg_set.display_cfg = row
    end
  end
else
  _SP.Logger.LogCfgError("C_OutsideAttributeDisplayTable", nil, nil, "[OutsideAttributeData] C_OutsideAttributeDisplayTable not found !")
end
OutsideAttributeData.__metatable = false
OutsideAttributeData.__index = OutsideAttributeData

function OutsideAttributeData:__newindex(key, value)
  _SP.Logger.LogWarn("[OutsideAttributeData] Can't add new member (key = %s, value = %s) !", tostring(key), tostring(value))
end

function OutsideAttributeData:__tostring()
  return self:ToString()
end

function OutsideAttributeData.GetSourceEnum(name)
  return source_enum_map[name]
end

function OutsideAttributeData.GetSourceName(attr_source)
  return source_enum_to_name_map[attr_source]
end

function OutsideAttributeData.IsSourceValid(attr_source)
  return nil ~= source_enum_to_name_map[attr_source]
end

function OutsideAttributeData.GetAttrEnum(any_attr_name)
  return attr_enum_map[any_attr_name]
end

function OutsideAttributeData.GetAttrName(any_attr_enum)
  return attr_enum_to_name_map[any_attr_enum]
end

function OutsideAttributeData.IsAttrValid(any_attr_enum)
  return nil ~= attr_enum_to_name_map[any_attr_enum]
end

function OutsideAttributeData.IsAttrBaseEnum(attr_enum)
  return nil ~= base_attr_enum_to_name_map[attr_enum]
end

function OutsideAttributeData.GetAttrBaseEnum(any_attr_enum)
  if OutsideAttributeData.IsAttrBaseEnum(any_attr_enum) then
    return any_attr_enum
  end
  return add_enum_to_attr_enum_map[any_attr_enum] or multi_enum_to_attr_enum_map[any_attr_enum]
end

function OutsideAttributeData.IsAttrAddEnum(attr_add_enum)
  return nil ~= add_enum_to_attr_enum_map[attr_add_enum]
end

function OutsideAttributeData.GetAttrAddEnum(attr_enum)
  return attr_enum_to_add_enum_map[attr_enum]
end

function OutsideAttributeData.GetAttrBaseEnumByAddEnum(attr_add_enum)
  return add_enum_to_attr_enum_map[attr_add_enum]
end

function OutsideAttributeData.IsAttrMultiEnum(attr_multi_enum)
  return nil ~= multi_enum_to_attr_enum_map[attr_multi_enum]
end

function OutsideAttributeData.GetAttrMultiEnum(attr_enum)
  return attr_enum_to_multi_enum_map[attr_enum]
end

function OutsideAttributeData.GetAttrBaseEnumByMultiEnum(attr_multi_enum)
  return multi_enum_to_attr_enum_map[attr_multi_enum]
end

function OutsideAttributeData.GetAttrMinValue(attr_enum)
  return attr_enum_to_min_value_map[attr_enum] or 0
end

function OutsideAttributeData.GetAttrMaxValue(attr_enum)
  return attr_enum_to_max_value_map[attr_enum] or math.huge
end

function OutsideAttributeData.GetOutsideAttributeTable(try)
  if nil == C_BattleAttributeTable and not try then
    _SP.Logger.LogWarn("[OutsideAttributeData] C_BattleAttributeTable not found !")
  end
  return C_BattleAttributeTable
end

function OutsideAttributeData.GetOutsideAttributeConfig(attr_enum, try)
  local C_BattleAttributeTable = OutsideAttributeData.GetOutsideAttributeTable(try)
  if nil == C_BattleAttributeTable then
    return nil
  end
  local config = C_BattleAttributeTable[attr_enum]
  if nil == config and not try then
    _SP.Logger.LogWarn("[OutsideAttributeData] C_BattleAttributeTable row not found by ID = %s", tostring(attr_enum))
  end
  return config
end

function OutsideAttributeData.GetOutsideAttributeConfigByName(attr_name, try)
  local attr_cfg_set = attr_name_to_cfg_map[attr_name]
  if nil == attr_cfg_set then
    if not try then
      _SP.Logger.LogWarn("[OutsideAttributeData] C_BattleAttributeTable row not found by Attr_Enum = %s", tostring(attr_name))
    end
    return nil
  end
  if nil == attr_cfg_set.public_cfg and not try then
    _SP.Logger.LogWarn("[OutsideAttributeData] C_BattleAttributeTable row not found by Attr_Enum = %s", tostring(attr_name))
  end
  return attr_cfg_set.public_cfg
end

function OutsideAttributeData.GetFixedAttributeTable(try)
  local C_FixedAttributeTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_FixedAttributeTable)
  if nil == C_FixedAttributeTable and not try then
    _SP.Logger.LogCfgError("C_FixedAttributeTable", nil, nil, "[OutsideAttributeData] C_FixedAttributeTable not found !")
  end
  return C_FixedAttributeTable
end

function OutsideAttributeData.GetFixedAttributeConfig(fixed_attribute_id, try)
  local C_FixedAttributeTable = OutsideAttributeData.GetFixedAttributeTable(try)
  if nil == C_FixedAttributeTable then
    return nil
  end
  local config = C_FixedAttributeTable[fixed_attribute_id]
  if nil == config and not try then
    _SP.Logger.LogWarn("[OutsideAttributeData] C_FixedAttributeTable row not found by ID = %s", tostring(fixed_attribute_id))
  end
  return config
end

function OutsideAttributeData.FillFixedAttributeToMap(fixed_attribute_id, attribute_data_map)
  if type(attribute_data_map) ~= "table" then
    _SP.Logger.LogWarn("[OutsideAttributeData] Invalid attribute_data_map = %s", tostring(attribute_data_map))
    return
  end
  local fixed_attribute_cfg = OutsideAttributeData.GetFixedAttributeConfig(fixed_attribute_id)
  if nil == fixed_attribute_cfg then
    _SP.Logger.LogWarn("[OutsideAttributeData] C_FixedAttributeTable row not found by fixed_attribute_id = %s", tostring(fixed_attribute_id))
    return
  end
  local attr_source = source_enum_map.Init
  for column, value in pairs(fixed_attribute_cfg) do
    if "ID" ~= column and 0 ~= value then
      local attr_enum = attr_enum_map[column]
      if nil ~= attr_enum then
        local outside_attribute_data = attribute_data_map[attr_enum]
        if nil == outside_attribute_data then
          outside_attribute_data = OutsideAttributeData.New(attr_enum)
          if nil ~= outside_attribute_data then
            outside_attribute_data:SetModValueBase(attr_source, value)
            attribute_data_map[attr_enum] = outside_attribute_data
          end
        end
      else
        _SP.Logger.LogWarn("[OutsideAttributeData] C_FixedAttributeTable column [%s] is not Attr_Enum !", column)
      end
    end
  end
end

function OutsideAttributeData.MergeAttributeDataMap(target_attribute_map, source_attribute_map, attr_source)
  if type(target_attribute_map) ~= "table" or type(attr_source) ~= "number" then
    _SP.Logger.LogWarn("[OutsideAttributeData] Invalid merge target or source = %s", tostring(attr_source))
    return
  end
  for _, source_attribute_data in pairs(source_attribute_map or {}) do
    if OutsideAttributeData.Validate(source_attribute_data) then
      local any_attr_enum = source_attribute_data:GetEnum()
      local base_attr_enum = OutsideAttributeData.GetAttrBaseEnum(any_attr_enum)
      local target_attribute_data = nil ~= base_attr_enum and target_attribute_map[base_attr_enum] or nil
      if nil == target_attribute_data and nil ~= base_attr_enum then
        target_attribute_data = OutsideAttributeData.New(base_attr_enum)
        target_attribute_map[base_attr_enum] = target_attribute_data
      end
      if nil ~= target_attribute_data then
        local base_value = source_attribute_data:IsPercentage() and source_attribute_data.BaseValue_NoRatio or source_attribute_data.BaseValue
        if OutsideAttributeData.IsAttrBaseEnum(any_attr_enum) then
          target_attribute_data:AddModValueBase(attr_source, base_value, true)
          target_attribute_data:AddModValueAdd(attr_source, source_attribute_data:IsPercentage() and source_attribute_data.ExtraValue_Add_NoRatio or source_attribute_data.ExtraValue_Add, true)
          target_attribute_data:AddModValueMulti(attr_source, source_attribute_data.ExtraValue_Multi_NoRatio, true)
        elseif OutsideAttributeData.IsAttrAddEnum(any_attr_enum) then
          target_attribute_data:AddModValueAdd(attr_source, base_value, true)
        elseif OutsideAttributeData.IsAttrMultiEnum(any_attr_enum) then
          target_attribute_data:AddModValueMulti(attr_source, base_value, true)
        end
      end
    end
  end
end

function OutsideAttributeData.GetOutsideAttributeDisplayTable(try)
  if nil == C_OutsideAttributeDisplayTable and not try then
    _SP.Logger.LogWarn("OutsideAttributeData.GetOutsideAttributeDisplayTable: C_OutsideAttributeDisplayTable not found !")
  end
  return C_OutsideAttributeDisplayTable
end

function OutsideAttributeData.GetOutsideAttributeDisplayConfig(any_attr_enum, try)
  local attr_name = attr_enum_to_name_map[any_attr_enum]
  if nil == attr_name then
    if not try then
      _SP.Logger.LogWarn("[OutsideAttributeData] Invalid attr enum = %s", tostring(any_attr_enum))
    end
    return nil
  end
  return OutsideAttributeData.GetOutsideAttributeDisplayConfigByName(attr_name, try)
end

function OutsideAttributeData.GetOutsideAttributeDisplayConfigByName(attr_name, try)
  local attr_cfg_set = attr_name_to_cfg_map[attr_name]
  if nil == attr_cfg_set then
    if not try then
      _SP.Logger.LogWarn("[OutsideAttributeData] C_OutsideAttributeDisplayTable row not found by Attribute = %s", tostring(attr_name))
    end
    return nil
  end
  if nil == attr_cfg_set.display_cfg and not try then
    _SP.Logger.LogWarn("[OutsideAttributeData] C_OutsideAttributeDisplayTable row not found by Attribute = %s", tostring(attr_name))
  end
  return attr_cfg_set.display_cfg
end

function OutsideAttributeData.GetOutsideAttributeIconPathBase()
  return _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_OutsideAttributeConstConfig, "AttributeIconPathBase")
end

function OutsideAttributeData.IsPercentageAttribute(any_attr_enum)
  if OutsideAttributeData.IsAttrMultiEnum(any_attr_enum) then
    return true
  end
  local base_attr_enum = OutsideAttributeData.GetAttrBaseEnumByAddEnum(any_attr_enum) or any_attr_enum
  local config = OutsideAttributeData.GetOutsideAttributeConfig(base_attr_enum)
  return nil ~= config and config.Allow_Permyriad
end

function OutsideAttributeData.GetOutsideAttributeValueString(any_attr_enum, value)
  if OutsideAttributeData.IsPercentageAttribute(any_attr_enum) then
    return string.format("%.2f%%", math.floor(value * 10000) * 0.01)
  else
    return tostring(math.floor(value))
  end
end

function OutsideAttributeData.New(any_attr_enum)
  local attr_name = attr_enum_to_name_map[any_attr_enum]
  if nil == attr_name then
    _SP.Logger.LogWarn("[OutsideAttributeData] Invalid outside attribute enum = %s !", tostring(any_attr_enum))
    return nil
  end
  local instance = setmetatable({
    ID = any_attr_enum,
    Attr_Enum = attr_name,
    ModValue_Base = nil,
    ModValue_Add = nil,
    ModValue_Multi = nil,
    BaseValue_NoRatio = 0,
    BaseValue = 0,
    ExtraValue_Add_NoRatio = 0,
    ExtraValue_Add = 0,
    ExtraValue_Multi_NoRatio = 0,
    ExtraValue_Multi = 0,
    ExtraValue_NoRatio = 0,
    ExtraValue = 0,
    Value_NoRatio = 0,
    Value = 0
  }, OutsideAttributeData)
  return instance
end

function OutsideAttributeData.NewFromInstance(instance)
  if nil == instance then
    _SP.Logger.LogWarn("[OutsideAttributeData] Instance is nil !")
    return nil
  end
  local new_instance = OutsideAttributeData.New(instance.ID)
  if nil == new_instance then
    return nil
  end
  if not new_instance:Copy(instance) then
    return nil
  end
  return new_instance
end

function OutsideAttributeData.NewFromBriefData(outside_attribute_brief_data)
  if nil == outside_attribute_brief_data then
    _SP.Logger.LogWarn("[OutsideAttributeData] Brief data is nil !")
    return nil
  end
  local attr_enum = attr_enum_map[outside_attribute_brief_data.Type]
  local new_instance = OutsideAttributeData.New(attr_enum)
  if nil == new_instance then
    return nil
  end
  if not new_instance:ParseBriefData(outside_attribute_brief_data) then
    return nil
  end
  return new_instance
end

function OutsideAttributeData.NewFromProtocolData(protocol_data)
  if nil == protocol_data then
    _SP.Logger.LogWarn("[OutsideAttributeData] Empty protocol data !")
    return nil
  end
  local instance = OutsideAttributeData.New(protocol_data.attrib_type)
  if nil == instance then
    return nil
  end
  if not instance:ParseProtocol(protocol_data) then
    return nil
  end
  return instance
end

function OutsideAttributeData.Validate(outside_attribute_data)
  if type(outside_attribute_data) ~= "table" then
    _SP.Logger.LogWarn("[OutsideAttributeData] Invalid outside_attribute_data = %s !", tostring(outside_attribute_data))
    return false
  end
  for field_name, _ in pairs(field_type_map) do
    if nil == outside_attribute_data[field_name] and not field_optional_map[field_name] then
      _SP.Logger.LogWarn("[OutsideAttributeData] Field OutsideAttributeData.%s not found !", field_name)
      return false
    end
  end
  for field_name, field_value in pairs(outside_attribute_data) do
    local field_type = field_type_map[field_name]
    if nil ~= field_type then
      if type(field_value) ~= field_type then
        _SP.Logger.LogWarn("[OutsideAttributeData] Invalid field OutsideAttributeData.%s = %s !", field_name, tostring(field_value))
        return false
      end
      if "ID" == field_name and OutsideAttributeData.IsAttrValid(field_value) == false then
        _SP.Logger.LogWarn("[OutsideAttributeData] Invalid field OutsideAttributeData.%s because enum value %s not found !", field_name, tostring(field_value))
        return false
      elseif "Attr_Enum" == field_name and nil == OutsideAttributeData.GetAttrEnum(field_value) then
        _SP.Logger.LogWarn("[OutsideAttributeData] Invalid field OutsideAttributeData.%s because enum key %s not found !", field_name, tostring(field_value))
        return false
      end
    else
      _SP.Logger.LogWarn("[OutsideAttributeData] Invalid field OutsideAttributeData.%s !", field_name)
      return false
    end
  end
  return true
end

function OutsideAttributeData:GetEnum()
  return self.ID
end

function OutsideAttributeData:GetBaseEnum()
  return OutsideAttributeData.GetAttrBaseEnum(self:GetEnum())
end

function OutsideAttributeData:IsBaseEnum()
  return OutsideAttributeData.IsAttrBaseEnum(self:GetEnum())
end

function OutsideAttributeData:GetConfig(try)
  local base_enum = self:GetBaseEnum()
  return nil ~= base_enum and OutsideAttributeData.GetOutsideAttributeConfig(base_enum, try) or nil
end

function OutsideAttributeData:GetDisplayConfig(try)
  local base_enum = self:GetBaseEnum()
  return nil ~= base_enum and OutsideAttributeData.GetOutsideAttributeDisplayConfig(base_enum, try) or nil
end

function OutsideAttributeData:GetName()
  return self.Attr_Enum
end

function OutsideAttributeData:GetShowName()
  local display_cfg = self:GetDisplayConfig(true)
  if nil ~= display_cfg then
    return _SP.MultiLanguageManager:GetLanguageTransData(display_cfg.Name)
  else
    return self:GetName()
  end
end

function OutsideAttributeData:GetIcon()
  local display_cfg = self:GetDisplayConfig(true)
  return nil ~= display_cfg and display_cfg.Icon or nil
end

function OutsideAttributeData:GetIconPath()
  local icon_directory = OutsideAttributeData.GetOutsideAttributeIconPathBase()
  if nil == icon_directory then
    return nil
  end
  local icon_name = self:GetIcon()
  if nil == icon_name then
    return nil
  end
  return string.format("%s%s.%s", icon_directory, icon_name, icon_name)
end

function OutsideAttributeData:GetDescription()
  local display_cfg = self:GetDisplayConfig(true)
  return nil ~= display_cfg and _SP.MultiLanguageManager:GetLanguageTransData(display_cfg.Desc) or nil
end

function OutsideAttributeData:IsPercentage()
  return OutsideAttributeData.IsPercentageAttribute(self:GetEnum())
end

function OutsideAttributeData:_CreateModValueBaseTable()
  if self.ModValue_Base == nil then
    rawset(self, "ModValue_Base", {})
    self:_ClearConstSelf()
  end
  return self.ModValue_Base
end

function OutsideAttributeData:GetModValueBase(attr_source)
  if self.ModValue_Base == nil then
    return 0
  end
  local attr_value = self.ModValue_Base[attr_source]
  if nil == attr_value then
    return 0
  end
  return attr_value * attr_common_ratio
end

function OutsideAttributeData:SetModValueBase(attr_source, attr_value, no_refresh)
  if nil == source_enum_to_name_map[attr_source] then
    _SP.Logger.LogWarn("[OutsideAttributeData] Invalid attr_source = %s", tostring(attr_source))
    return false
  end
  if type(attr_value) ~= "number" then
    _SP.Logger.LogWarn("[OutsideAttributeData] Invalid attr_value = %s", tostring(attr_value))
    return false
  end
  if 0 ~= attr_value then
    if not self:IsPercentage() then
      attr_value = attr_value * attr_common_unit
    end
    self:_CreateModValueBaseTable()[attr_source] = attr_value
  elseif nil ~= self.ModValue_Base then
    self.ModValue_Base[attr_source] = nil
  end
  if not no_refresh then
    self:RefreshValue()
  end
  return true
end

function OutsideAttributeData:AddModValueBase(attr_source, attr_value_delta, no_refresh)
  if nil == source_enum_to_name_map[attr_source] then
    _SP.Logger.LogWarn("[OutsideAttributeData] Invalid attr_source = %s", tostring(attr_source))
    return false
  end
  if type(attr_value_delta) ~= "number" then
    _SP.Logger.LogWarn("[OutsideAttributeData] Invalid attr_value_delta = %s", tostring(attr_value_delta))
    return false
  end
  if not self:IsPercentage() then
    attr_value_delta = attr_value_delta * attr_common_unit
  end
  local attr_value = (nil ~= self.ModValue_Base and self.ModValue_Base[attr_source] or 0) + attr_value_delta
  if 0 ~= attr_value then
    self:_CreateModValueBaseTable()[attr_source] = attr_value
  elseif nil ~= self.ModValue_Base then
    self.ModValue_Base[attr_source] = nil
  end
  if not no_refresh then
    self:RefreshValue()
  end
  return true
end

function OutsideAttributeData:_CreateModValueAddTable()
  if self.ModValue_Add == nil then
    rawset(self, "ModValue_Add", {})
    self:_ClearConstSelf()
  end
  return self.ModValue_Add
end

function OutsideAttributeData:GetModValueAdd(attr_source)
  if self.ModValue_Add == nil then
    return 0
  end
  local attr_value = self.ModValue_Add[attr_source]
  if nil == attr_value then
    return 0
  end
  return attr_value * attr_common_ratio
end

function OutsideAttributeData:SetModValueAdd(attr_source, attr_value, no_refresh)
  if not self:IsBaseEnum() then
    _SP.Logger.LogWarn("[OutsideAttributeData] Can't modify add value to %s", self:GetName())
    return false
  end
  if nil == source_enum_to_name_map[attr_source] then
    _SP.Logger.LogWarn("[OutsideAttributeData] Invalid attr_source = %s", tostring(attr_source))
    return false
  end
  if type(attr_value) ~= "number" then
    _SP.Logger.LogWarn("[OutsideAttributeData] Invalid attr_value = %s", tostring(attr_value))
    return false
  end
  if 0 ~= attr_value then
    if not self:IsPercentage() then
      attr_value = attr_value * attr_common_unit
    end
    self:_CreateModValueAddTable()[attr_source] = attr_value
  elseif nil ~= self.ModValue_Add then
    self.ModValue_Add[attr_source] = nil
  end
  if not no_refresh then
    self:RefreshValue()
  end
  return true
end

function OutsideAttributeData:AddModValueAdd(attr_source, attr_value_delta, no_refresh)
  if not self:IsBaseEnum() then
    _SP.Logger.LogWarn("[OutsideAttributeData] Can't modify add value to %s", self:GetName())
    return false
  end
  if nil == source_enum_to_name_map[attr_source] then
    _SP.Logger.LogWarn("[OutsideAttributeData] Invalid attr_source = %s", tostring(attr_source))
    return false
  end
  if type(attr_value_delta) ~= "number" then
    _SP.Logger.LogWarn("[OutsideAttributeData] Invalid attr_value_delta = %s", tostring(attr_value_delta))
    return false
  end
  if not self:IsPercentage() then
    attr_value_delta = attr_value_delta * attr_common_unit
  end
  local attr_value = (nil ~= self.ModValue_Add and self.ModValue_Add[attr_source] or 0) + attr_value_delta
  if 0 ~= attr_value then
    self:_CreateModValueAddTable()[attr_source] = attr_value
  elseif nil ~= self.ModValue_Add then
    self.ModValue_Add[attr_source] = nil
  end
  if not no_refresh then
    self:RefreshValue()
  end
  return true
end

function OutsideAttributeData:_CreateModValueMultiTable()
  if self.ModValue_Multi == nil then
    rawset(self, "ModValue_Multi", {})
    self:_ClearConstSelf()
  end
  return self.ModValue_Multi
end

function OutsideAttributeData:GetModValueMulti(attr_source)
  return self.ModValue_Multi ~= nil and self.ModValue_Multi[attr_source] or 0
end

function OutsideAttributeData:SetModValueMulti(attr_source, attr_value, no_refresh)
  if not self:IsBaseEnum() then
    _SP.Logger.LogWarn("[OutsideAttributeData] Can't modify multi value to %s", self:GetName())
    return false
  end
  if nil == source_enum_to_name_map[attr_source] then
    _SP.Logger.LogWarn("[OutsideAttributeData] Invalid attr_source = %s", tostring(attr_source))
    return false
  end
  if type(attr_value) ~= "number" then
    _SP.Logger.LogWarn("[OutsideAttributeData] Invalid attr_value = %s", tostring(attr_value))
    return false
  end
  if 0 ~= attr_value then
    self:_CreateModValueMultiTable()[attr_source] = attr_value
  elseif nil ~= self.ModValue_Multi then
    self.ModValue_Multi[attr_source] = nil
  end
  if not no_refresh then
    self:RefreshValue()
  end
  return true
end

function OutsideAttributeData:AddModValueMulti(attr_source, attr_value_delta, no_refresh)
  if not self:IsBaseEnum() then
    _SP.Logger.LogWarn("[OutsideAttributeData] Can't modify multi value to %s", self:GetName())
    return false
  end
  if nil == source_enum_to_name_map[attr_source] then
    _SP.Logger.LogWarn("[OutsideAttributeData] Invalid attr_source = %s", tostring(attr_source))
    return false
  end
  if type(attr_value_delta) ~= "number" then
    _SP.Logger.LogWarn("[OutsideAttributeData] Invalid attr_value_delta = %s", tostring(attr_value_delta))
    return false
  end
  return self:SetModValueMulti(attr_source, self:GetModValueMulti(attr_source) + attr_value_delta, no_refresh)
end

function OutsideAttributeData:SetModValue(any_attr_enum, attr_source, attr_value, no_refresh)
  if nil == any_attr_enum then
    return false
  end
  local attr_enum = self:GetEnum()
  if any_attr_enum == attr_enum then
    return self:SetModValueBase(attr_source, attr_value, no_refresh)
  elseif any_attr_enum == OutsideAttributeData.GetAttrAddEnum(attr_enum) then
    return self:SetModValueAdd(attr_source, attr_value, no_refresh)
  elseif any_attr_enum == OutsideAttributeData.GetAttrMultiEnum(attr_enum) then
    return self:SetModValueMulti(attr_source, attr_value, no_refresh)
  else
    _SP.Logger.LogWarn("OutsideAttributeData:SetModValue: Invalid attr enum = %s", tostring(any_attr_enum))
  end
  return false
end

function OutsideAttributeData:AddModValue(any_attr_enum, attr_source, attr_value_delta, no_refresh)
  if nil == any_attr_enum then
    return false
  end
  local attr_enum = self:GetEnum()
  if any_attr_enum == attr_enum then
    return self:AddModValueBase(attr_source, attr_value_delta, no_refresh)
  elseif any_attr_enum == OutsideAttributeData.GetAttrAddEnum(attr_enum) then
    return self:AddModValueAdd(attr_source, attr_value_delta, no_refresh)
  elseif any_attr_enum == OutsideAttributeData.GetAttrMultiEnum(attr_enum) then
    return self:AddModValueMulti(attr_source, attr_value_delta, no_refresh)
  else
    _SP.Logger.LogWarn("OutsideAttributeData:AddModValue: Invalid attr enum = %s", tostring(any_attr_enum))
  end
  return false
end

function OutsideAttributeData:CopyModValue(outside_attribute_data, attr_source)
  if nil ~= attr_source and OutsideAttributeData.IsSourceValid(attr_source) then
    if nil ~= outside_attribute_data.ModValue_Base then
      self:_CreateModValueBaseTable()[attr_source] = outside_attribute_data.ModValue_Base[attr_source]
    end
    if nil ~= outside_attribute_data.ModValue_Add then
      self:_CreateModValueAddTable()[attr_source] = outside_attribute_data.ModValue_Add[attr_source]
    end
    if nil ~= outside_attribute_data.ModValue_Multi then
      self:_CreateModValueMultiTable()[attr_source] = outside_attribute_data.ModValue_Multi[attr_source]
    end
  else
    if nil ~= outside_attribute_data.ModValue_Base then
      local mod_value_base = self:_CreateModValueBaseTable()
      for source, source_value in pairs(outside_attribute_data.ModValue_Base) do
        mod_value_base[source] = source_value
      end
    end
    if nil ~= outside_attribute_data.ModValue_Add then
      local mod_value_add = self:_CreateModValueAddTable()
      for source, source_value in pairs(outside_attribute_data.ModValue_Add) do
        mod_value_add[source] = source_value
      end
    end
    if outside_attribute_data.ModValue_Multi then
      local mod_value_multi = self:_CreateModValueMultiTable()
      for source, source_value in pairs(outside_attribute_data.ModValue_Multi) do
        mod_value_multi[source] = source_value
      end
    end
  end
  self:RefreshValue()
end

function OutsideAttributeData:GetBaseValue()
  return self.BaseValue
end

function OutsideAttributeData:GetBaseValueString()
  if self:IsPercentage() then
    return string.format("%.2f%%", math.floor(self.BaseValue * 10000) * 0.01)
  else
    return tostring(math.floor(self.BaseValue))
  end
end

function OutsideAttributeData:GetExtraValue()
  return self.ExtraValue
end

function OutsideAttributeData:GetExtraValueString()
  if self:IsPercentage() then
    return string.format("%.2f%%", math.floor(self.ExtraValue * 10000) * 0.01)
  else
    return tostring(math.floor(self.ExtraValue))
  end
end

function OutsideAttributeData:GetValue()
  return self.Value
end

function OutsideAttributeData:GetValueString()
  return OutsideAttributeData.GetOutsideAttributeValueString(self:GetEnum(), self.Value)
end

function OutsideAttributeData:RefreshValue()
  local base = 0
  if self.ModValue_Base ~= nil then
    for _, value in pairs(self.ModValue_Base) do
      base = base + value
    end
  end
  local add = 0
  if nil ~= self.ModValue_Add then
    for _, value in pairs(self.ModValue_Add) do
      add = add + value
    end
  end
  local multi = 0
  if nil ~= self.ModValue_Multi then
    for _, value in pairs(self.ModValue_Multi) do
      multi = multi + value
    end
  end
  self.BaseValue_NoRatio = math.floor(base)
  self.BaseValue = base * attr_common_ratio
  self.ExtraValue_Add_NoRatio = math.floor(add)
  self.ExtraValue_Add = add * attr_common_ratio
  self.ExtraValue_Multi_NoRatio = math.floor(multi)
  self.ExtraValue_Multi = multi * attr_common_ratio
  self.ExtraValue_NoRatio = math.floor(base * multi * attr_common_ratio + add)
  self.ExtraValue = self.ExtraValue_NoRatio * attr_common_ratio
  self.Value_NoRatio = math.floor(clamp(self.BaseValue_NoRatio + self.ExtraValue_NoRatio, OutsideAttributeData.GetAttrMinValue(self:GetEnum()), OutsideAttributeData.GetAttrMaxValue(self:GetEnum())))
  self.Value = self.Value_NoRatio * attr_common_ratio
end

function OutsideAttributeData:ParseProtocol(protocol_data)
  if nil == protocol_data then
    return false
  end
  local attr_name = attr_enum_to_name_map[protocol_data.attrib_type]
  if nil == attr_name then
    _SP.Logger.LogWarn("[OutsideAttributeData] Invalid outside attribute enum = %s !", tostring(protocol_data.attrib_type))
    return false
  end
  self.ID = protocol_data.attrib_type
  self.Attr_Enum = attr_name
  local attr_source = _SP.DataManager.DataEnumTypeConfig.OutsideAttributeSource.Init
  if nil ~= self.ModValue_Base then
    _SP.SPUtil.ResetTable(self.ModValue_Base)
  end
  self:_CreateModValueBaseTable()[attr_source] = protocol_data.total_base or 0
  if nil ~= self.ModValue_Add then
    _SP.SPUtil.ResetTable(self.ModValue_Add)
  end
  self:_CreateModValueAddTable()[attr_source] = protocol_data.total_add or 0
  if nil ~= self.ModValue_Multi then
    _SP.SPUtil.ResetTable(self.ModValue_Multi)
  end
  self:_CreateModValueMultiTable()[attr_source] = protocol_data.total_multi or 0
  self:RefreshValue()
  return true
end

function OutsideAttributeData:ParseBriefData(outside_attribute_brief_data)
  if nil == outside_attribute_brief_data then
    return false
  end
  local attr_enum = attr_enum_map[outside_attribute_brief_data.Type]
  if nil == attr_enum then
    _SP.Logger.LogWarn("[OutsideAttributeData] Invalid outside attribute name = %s !", tostring(outside_attribute_brief_data.Type))
    return false
  end
  self.ID = attr_enum
  self.Attr_Enum = outside_attribute_brief_data.Type
  if nil ~= self.ModValue_Base then
    _SP.SPUtil.ResetTable(self.ModValue_Base)
  end
  if nil ~= self.ModValue_Add then
    _SP.SPUtil.ResetTable(self.ModValue_Add)
  end
  if nil ~= self.ModValue_Multi then
    _SP.SPUtil.ResetTable(self.ModValue_Multi)
  end
  self:_CreateModValueBaseTable()[_SP.DataManager.DataEnumTypeConfig.OutsideAttributeSource.Init] = outside_attribute_brief_data.Value
  self:RefreshValue()
  return true
end

function OutsideAttributeData:Copy(outside_attribute_data)
  if nil == outside_attribute_data then
    return false
  end
  self.ID = outside_attribute_data.ID
  self.Attr_Enum = outside_attribute_data.Attr_Enum
  if nil ~= self.ModValue_Base then
    _SP.SPUtil.ResetTable(self.ModValue_Base)
  end
  if nil ~= outside_attribute_data.ModValue_Base then
    _SP.CopyTable(outside_attribute_data.ModValue_Base, self:_CreateModValueBaseTable())
  end
  if nil ~= self.ModValue_Add then
    _SP.SPUtil.ResetTable(self.ModValue_Add)
  end
  if nil ~= outside_attribute_data.ModValue_Add then
    _SP.CopyTable(outside_attribute_data.ModValue_Add, self:_CreateModValueAddTable())
  end
  if nil ~= self.ModValue_Multi then
    _SP.SPUtil.ResetTable(self.ModValue_Multi)
  end
  if nil ~= outside_attribute_data.ModValue_Multi then
    _SP.CopyTable(outside_attribute_data.ModValue_Multi, self:_CreateModValueMultiTable())
  end
  self:RefreshValue()
  return true
end

function OutsideAttributeData:_ClearConstSelf()
  rawset(self, "_const_self", nil)
end

function OutsideAttributeData:Const()
  if self._const_self == nil then
    rawset(self, "_const_self", _SP.SPUtil.MakeDeepConst(self))
  end
  return self._const_self
end

function OutsideAttributeData:ToString()
  return string.format("%s(%d) = %s", self:GetShowName(), self:GetEnum(), self:GetValueString())
end

function OutsideAttributeData:ToDetailsString()
  local section_list = {}
  section_list[#section_list + 1] = string.format("Name: %s(%d)", self:GetShowName(), self:GetEnum())
  if self.ModValue_Base ~= nil then
    local mod_base_section_list = {}
    for source, source_value in pairs(self.ModValue_Base) do
      mod_base_section_list[#mod_base_section_list + 1] = string.format("%s: %s", source_enum_to_name_map[source] or tostring(source), tostring(source_value))
    end
    if #mod_base_section_list > 0 then
      section_list[#section_list + 1] = string.format("ModValue_Base: { %s }", table.concat(mod_base_section_list, ", "))
    end
  end
  if nil ~= self.ModValue_Add then
    local mod_add_section_list = {}
    for source, source_value in pairs(self.ModValue_Add) do
      mod_add_section_list[#mod_add_section_list + 1] = string.format("%s: %s", source_enum_to_name_map[source] or tostring(source), tostring(source_value))
    end
    if #mod_add_section_list > 0 then
      section_list[#section_list + 1] = string.format("ModValue_Add: { %s }", table.concat(mod_add_section_list, ", "))
    end
  end
  if nil ~= self.ModValue_Multi then
    local mod_mul_section_list = {}
    for source, source_value in pairs(self.ModValue_Multi) do
      mod_mul_section_list[#mod_mul_section_list + 1] = string.format("%s: %s", source_enum_to_name_map[source] or tostring(source), tostring(source_value))
    end
    if #mod_mul_section_list > 0 then
      section_list[#section_list + 1] = string.format("ModValue_Multi: { %s }", table.concat(mod_mul_section_list, ", "))
    end
  end
  section_list[#section_list + 1] = string.format("BaseValue: %s", tostring(self.BaseValue))
  section_list[#section_list + 1] = string.format("ExtraValue: %s", tostring(self.ExtraValue))
  section_list[#section_list + 1] = string.format("FinalValue: %s", self:GetValueString())
  return table.concat(section_list, "\r\n")
end

return OutsideAttributeData
