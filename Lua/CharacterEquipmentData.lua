local OutsideAttributeData = require("Module/CommonSubModule/SubModule_OutsideAttribute/Utility/OutsideAttributeData")
local OutsideAttributeBriefData = require("Module/CommonSubModule/SubModule_OutsideAttribute/Utility/OutsideAttributeBriefData")
local EquipmentData = require("Module/CommonSubModule/SubModule_PlayerDetailData/ModuleSystem/Utils/EquipmentData")
local EquipmentSuitData = {}
EquipmentSuitData.__metatable = false
EquipmentSuitData.__index = EquipmentSuitData

function EquipmentSuitData:__newindex(key, value)
  _SP.Logger.LogWarn("[EquipmentSuitData] Can't add new member (key = %s, value = %s) !", tostring(key), tostring(value))
end

function EquipmentSuitData:__tostring()
  local equipment_str_list = {}
  for _, equipment_data in ipairs(self.EquipmentDataList) do
    equipment_str_list[#equipment_str_list + 1] = equipment_data:GetNameForLog()
  end
  return string.format("TID: %s, Name: %s, Equipments: { %s }", tostring(self.TID), self:GetName() or "Unknown", table.concat(equipment_str_list, ", "))
end

function EquipmentSuitData.New(tid)
  local instance = setmetatable({
    TID = tid,
    EquipmentDataList = {}
  }, EquipmentSuitData)
  return instance
end

function EquipmentSuitData.Sorter(left, right)
  return left.TID < right.TID
end

function EquipmentSuitData:GetPublicSuitConfig(try)
  local config = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_SubEquipmentSuitTable, self.TID)
  if nil == config and not try then
    _SP.Logger.LogCfgError("P_SubEquipmentSuitTable", self.TID, nil, "EquipmentSuitData:GetPublicSuitConfig: P_SubEquipmentSuitTable row not found by ID = %s", tostring(self.TID))
  end
  return config
end

function EquipmentSuitData:GetClientSuitConfig(try)
  local config = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_EquipmentSuitTable, self.TID)
  if nil == config and not try then
    _SP.Logger.LogCfgError("C_EquipmentSuitTable", self.TID, nil, "EquipmentSuitData:GetClientSuitConfig: C_EquipmentSuitTable row not found by ID = %s", tostring(self.TID))
    return nil
  end
  return config
end

function EquipmentSuitData:GetSuitEffectCount()
  local public_cfg = self:GetPublicSuitConfig()
  if nil == public_cfg then
    return 0
  end
  if type(public_cfg.PieceCount) ~= "table" or "table" ~= type(public_cfg.AffixID) then
    return 0
  end
  return math.min(#public_cfg.PieceCount, #public_cfg.AffixID)
end

function EquipmentSuitData:RawGetName()
  local config = self:GetClientSuitConfig()
  if nil == config then
    return nil
  end
  local trans_index = config.Name
  if type(trans_index) == "number" then
    return trans_index
  else
    _SP.Logger.LogWarn("EquipmentSuitData:RawGetName: Invalid C_EquipmentSuitTable column Name = %s by ID = %s", tostring(trans_index), tostring(self.TID))
    return nil
  end
end

function EquipmentSuitData:GetName()
  local trans_index = self:RawGetName()
  if nil == trans_index then
    return nil
  end
  return _SP.MultiLanguageManager:GetLanguageTransData(trans_index)
end

function EquipmentSuitData:GetIconPath()
  local config = self:GetClientSuitConfig()
  if nil == config then
    return nil
  end
  local icon_path = config.Icon
  if type(icon_path) == "string" then
    return icon_path
  else
    _SP.Logger.LogWarn("EquipmentSuitData:GetIconPath: Invalid C_EquipmentSuitTable column Icon = %s by ID = %s", tostring(icon_path), tostring(self.TID))
    return nil
  end
end

function EquipmentSuitData:RawGetDescription()
  local config = self:GetClientSuitConfig()
  if nil == config then
    return nil
  end
  if type(config.Desc) == "table" then
    return config.Desc
  else
    _SP.Logger.LogWarn("EquipmentSuitData:RawGetDescription: Invalid C_EquipmentSuitTable column Desc = nil by ID = %s", tostring(self.TID))
    return nil
  end
end

function EquipmentSuitData:GetDescription(out_desc_list)
  if nil == out_desc_list then
    return nil
  end
  local trans_index_list = self:RawGetDescription()
  if nil == trans_index_list then
    return nil
  end
  local description_count = #trans_index_list
  for index = 1, description_count do
    out_desc_list[#out_desc_list + 1] = self:GetEffectDesc(index)
  end
  return out_desc_list
end

function EquipmentSuitData:RawGetEffectDesc(index)
  local config = self:GetClientSuitConfig()
  if nil == config then
    return nil
  end
  if type(config.Desc) ~= "table" then
    _SP.Logger.LogWarn("EquipmentSuitData:RawGetEffectDesc: Invalid C_EquipmentSuitTable column Desc = nil by ID = %s", tostring(self.TID))
    return nil
  end
  local trans_index = config.Desc[index]
  if nil == trans_index then
    _SP.Logger.LogWarn("EquipmentSuitData:RawGetEffectDesc: C_EquipmentSuitTable column Desc not found by index = %s in row with ID = %s", tostring(index), tostring(self.TID))
  end
  return trans_index
end

function EquipmentSuitData:GetEffectDesc(index)
  local trans_index = self:RawGetEffectDesc(index)
  if nil == trans_index then
    return nil
  end
  local desc = _SP.MultiLanguageManager:GetLanguageTransData(trans_index)
  local config = self:GetClientSuitConfig(true)
  local params_string = config and type(config.DescParams) == "table" and config.DescParams[index] or nil
  if type(params_string) == "string" and "" ~= params_string then
    local params = _SP.SPUtil.split(params_string, "$", true)
    if type(params) == "table" and #params > 0 then
      return _SP.LocalizeUtil.FormatText(desc, table.unpack(params))
    end
  end
  return desc
end

function EquipmentSuitData:HasEquipment(uid)
  for _, equipment_data in ipairs(self.EquipmentDataList) do
    if equipment_data.UID == uid then
      return true
    end
  end
  return false
end

function EquipmentSuitData:AddEquipment(equipment_data)
  if nil == equipment_data then
    _SP.Logger.LogWarn("EquipmentSuitData:AddEquipment: Parameter equipment_data is nil")
    return false
  end
  if self:HasEquipment(equipment_data.UID) then
    _SP.Logger.LogWarn("EquipmentSuitData:AddEquipment: Equipment %s already exists", equipment_data:GetNameForLog())
    return false
  end
  self.EquipmentDataList[#self.EquipmentDataList + 1] = equipment_data
end

function EquipmentSuitData:RemoveEquipment(uid)
  for index, equipment_data in ipairs(self.EquipmentDataList) do
    if equipment_data.UID == uid then
      table.remove(self.EquipmentDataList, index)
      return true
    end
  end
  return false
end

function EquipmentSuitData:IsActive(index)
  local public_cfg = self:GetPublicSuitConfig()
  if nil == public_cfg then
    return false
  end
  if type(public_cfg.PieceCount) ~= "table" or "table" ~= type(public_cfg.AffixID) then
    return false
  end
  local count = #self.EquipmentDataList
  if type(index) == "number" then
    return nil ~= public_cfg.AffixID[index] and nil ~= public_cfg.PieceCount[index] and count >= public_cfg.PieceCount[index]
  else
    for index, piece_count in ipairs(public_cfg.PieceCount) do
      if nil ~= public_cfg.AffixID[index] and piece_count <= count then
        return true
      end
    end
  end
  return false
end

function EquipmentSuitData:IsEmpty()
  return #self.EquipmentDataList < 1
end

function EquipmentSuitData:CollectAffixID(out_affix_id_list, active_only)
  if type(out_affix_id_list) ~= "table" then
    out_affix_id_list = {}
  end
  local public_cfg = self:GetPublicSuitConfig()
  if nil == public_cfg then
    return out_affix_id_list
  end
  if "table" ~= type(public_cfg.PieceCount) or "table" ~= type(public_cfg.AffixID) then
    return out_affix_id_list
  end
  if #public_cfg.PieceCount ~= #public_cfg.AffixID then
    _SP.Logger.LogWarn("EquipmentSuitData:CollectAffixID: P_SubEquipmentSuitTable column PieceCount and AffixID not match in row with ID = %s", tostring(self.TID))
  end
  local count = #self.EquipmentDataList
  for index = 1, math.min(#public_cfg.PieceCount, #public_cfg.AffixID) do
    if not active_only or count >= public_cfg.PieceCount[index] then
      out_affix_id_list[#out_affix_id_list + 1] = public_cfg.AffixID[index]
    end
  end
  return out_affix_id_list
end

function EquipmentSuitData:FillAttributeValueToMap(out_enum_value_map, use_config_value, specify_base_attribute_map)
  if not self:IsActive() then
    return out_enum_value_map
  end
  local suit_cfg = self:GetPublicSuitConfig()
  if nil ~= suit_cfg and nil ~= suit_cfg.AttributeType and nil ~= suit_cfg.AttributeValue then
    for index, attr_name in ipairs(suit_cfg.AttributeType) do
      local attr_enum = OutsideAttributeData.GetAttrEnum(attr_name)
      local attr_value = suit_cfg.AttributeValue[index]
      if nil ~= attr_enum and nil ~= attr_value and (nil == specify_base_attribute_map or specify_base_attribute_map[OutsideAttributeData.GetAttrBaseEnum(attr_enum)]) then
        if not use_config_value and not OutsideAttributeData.IsPercentageAttribute(attr_enum) then
          attr_value = attr_value * 10000
        end
        out_enum_value_map[attr_enum] = (out_enum_value_map[attr_enum] or 0) + attr_value
      end
    end
  end
  return out_enum_value_map
end

function EquipmentSuitData:GetNameForLog()
  return string.format("%s(%s)", self:GetName() or string.format("Suit_%s", tostring(self.TID)), tostring(#self.EquipmentDataList))
end

local CharacterEquipmentData = {}
CharacterEquipmentData.__metatable = false
CharacterEquipmentData.__index = CharacterEquipmentData

function CharacterEquipmentData:__newindex(key, value)
  _SP.Logger.LogWarn("[CharacterEquipmentData] Can't add new member (key = %s, value = %s) !", tostring(key), tostring(value))
end

function CharacterEquipmentData:__tostring()
  local equipment_str_list = {}
  for slot, equipment_data in pairs(self.EquipmentDataMap) do
    equipment_str_list[#equipment_str_list + 1] = string.format("<%s> %s", tostring(slot), equipment_data:GetNameForLog())
  end
  local suit_str_list = {}
  for _, suit_data in ipairs(self.SuitList) do
    suit_str_list[#suit_str_list + 1] = suit_data:GetNameForLog()
  end
  return string.format("Character: %s, Equipments: { %s }, Suits: { %s }", tostring(self.CharacterInstID), table.concat(equipment_str_list, ", "), table.concat(suit_str_list, ", "))
end

function CharacterEquipmentData:_ClearConstSelf()
  rawset(self, "_const_self", nil)
end

function CharacterEquipmentData:Const()
  if self._const_self == nil then
    rawset(self, "_const_self", _SP.SPUtil.MakeDeepConst(self))
  end
  return self._const_self
end

function CharacterEquipmentData.New(inst_id)
  local instance = setmetatable({
    CharacterInstID = inst_id,
    EquipmentDataMap = {},
    SuitList = {}
  }, CharacterEquipmentData)
  return instance
end

function CharacterEquipmentData.NewFromInstance(instance)
  if nil == instance then
    return nil
  end
  local new_instance = CharacterEquipmentData.New(instance.CharacterInstID)
  for _, equipment_data in pairs(instance.EquipmentDataMap) do
    local equipment_data_copy = EquipmentData.NewFromInstance(equipment_data)
    if nil ~= equipment_data_copy then
      new_instance:Wear(equipment_data_copy)
    end
  end
  return new_instance
end

function CharacterEquipmentData:ParseFromProtocol(protocol_data_list, inst_id)
  if not self:Reset(inst_id or self.CharacterInstID) then
    return false
  end
  for _, protocol_data in ipairs(protocol_data_list or {}) do
    local equipment_data = EquipmentData.NewFromProtocol(protocol_data)
    if nil ~= equipment_data then
      self:Wear(equipment_data)
    end
  end
  return true
end

function CharacterEquipmentData:GetEquipment(uid)
  for _, equipment_data in pairs(self.EquipmentDataMap) do
    if equipment_data.UID == uid then
      return equipment_data
    end
  end
  return nil
end

function CharacterEquipmentData:HasEquipment(uid)
  return self:GetEquipment(uid) ~= nil
end

function CharacterEquipmentData:GetEquipmentInSlot(slot)
  return self.EquipmentDataMap[slot]
end

function CharacterEquipmentData:HasEquipmentInSlot(slot)
  return self.EquipmentDataMap[slot] ~= nil
end

function CharacterEquipmentData:GetSuit(tid)
  for _, suit_data in ipairs(self.SuitList) do
    if suit_data.TID == tid then
      return suit_data
    end
  end
  return nil
end

function CharacterEquipmentData:HasSuit(tid)
  return self:GetSuit(tid) ~= nil
end

function CharacterEquipmentData:IsSuitActive(tid, index)
  for _, suit_data in ipairs(self.SuitList) do
    if suit_data.TID == tid then
      return suit_data:IsActive(index)
    end
  end
  return false
end

function CharacterEquipmentData:IsAnySuitActive()
  for _, suit_data in ipairs(self.SuitList) do
    if suit_data:IsActive() then
      return true
    end
  end
  return false
end

function CharacterEquipmentData:Wear(equipment_data)
  if nil == equipment_data then
    _SP.Logger.LogWarn("CharacterEquipmentData:Wear: Parameter equipment_data is nil")
    return false
  end
  if self:HasEquipment(equipment_data.UID) then
    _SP.Logger.LogWarn("CharacterEquipmentData:Wear: Equipment %s already worn", equipment_data:GetNameForLog())
    return false
  end
  local existing_equipment_data = self.EquipmentDataMap[equipment_data.Slot]
  if nil ~= existing_equipment_data then
    _SP.Logger.LogWarn("CharacterEquipmentData:Wear: Equipment %s can't wear because slot %s already has another equipment %s", equipment_data:GetNameForLog(), tostring(equipment_data.Slot), existing_equipment_data:GetNameForLog())
    return false
  end
  self.EquipmentDataMap[equipment_data.Slot] = equipment_data
  self:_ClearConstSelf()
  local suit_tid = equipment_data.SuitTID
  if nil == suit_tid then
    return true
  end
  local suit_data
  for _, existing_suit_data in ipairs(self.SuitList) do
    if existing_suit_data.TID == suit_tid then
      suit_data = existing_suit_data
      break
    end
  end
  if nil == suit_data then
    suit_data = EquipmentSuitData.New(suit_tid)
    self.SuitList[#self.SuitList + 1] = suit_data
  end
  suit_data:AddEquipment(equipment_data)
  return true
end

function CharacterEquipmentData:UnWear(uid)
  local equipment_data
  for slot, existing_equipment_data in pairs(self.EquipmentDataMap) do
    if existing_equipment_data.UID == uid then
      equipment_data = existing_equipment_data
      self.EquipmentDataMap[slot] = nil
      break
    end
  end
  if nil == equipment_data then
    _SP.Logger.LogWarn("CharacterEquipmentData:UnWear: Equipment not found by uid = %s", tostring(uid))
    return false
  end
  if nil ~= equipment_data.SuitTID then
    for index, existing_suit_data in ipairs(self.SuitList) do
      if existing_suit_data.TID == equipment_data.SuitTID then
        existing_suit_data:RemoveEquipment(uid)
        if existing_suit_data:IsEmpty() then
          table.remove(self.SuitList, index)
        end
        break
      end
    end
  end
  self:_ClearConstSelf()
  return true
end

function CharacterEquipmentData:GetAttributeValueMap(out_attribute_map, use_config_value, specify_attribute_map)
  if type(out_attribute_map) ~= "table" then
    out_attribute_map = {}
  end
  for _, equipment_data in pairs(self.EquipmentDataMap) do
    equipment_data:FillAttributeValueToMap(out_attribute_map, use_config_value, specify_attribute_map)
  end
  for _, suit_data in ipairs(self.SuitList) do
    suit_data:FillAttributeValueToMap(out_attribute_map, use_config_value, specify_attribute_map)
  end
  return out_attribute_map
end

function CharacterEquipmentData:GetAttributeBriefDataMap(out_attribute_map, specify_attribute_map)
  if type(out_attribute_map) ~= "table" then
    out_attribute_map = {}
  end
  self:GetAttributeValueMap(out_attribute_map, false, specify_attribute_map)
  for key, value in pairs(out_attribute_map) do
    local attr_enum = key
    local raw_attr_value = value
    out_attribute_map[attr_enum] = OutsideAttributeBriefData.NewFromEnumRaw(attr_enum, raw_attr_value)
  end
  return out_attribute_map
end

function CharacterEquipmentData:GetAttributeDataMap(character_attribute_data_map, out_attribute_map, specify_attribute_map)
  if type(out_attribute_map) ~= "table" then
    out_attribute_map = {}
  end
  local enum_value_map = self:GetAttributeValueMap({}, true, specify_attribute_map)
  local attr_source = _SP.DataManager.DataEnumTypeConfig.OutsideAttributeSource.Equipment
  for key, value in pairs(enum_value_map) do
    local attr_enum = OutsideAttributeData.GetAttrBaseEnum(key)
    if nil ~= attr_enum then
      local attribute_data = out_attribute_map[attr_enum]
      if nil == attribute_data then
        attribute_data = OutsideAttributeData.New(attr_enum)
        if nil ~= attribute_data and nil ~= character_attribute_data_map and nil ~= character_attribute_data_map[attr_enum] then
          attribute_data:SetModValueBase(attr_source, (OutsideAttributeData.IsPercentageAttribute(attr_enum) and character_attribute_data_map[attr_enum].BaseValue_NoRatio or character_attribute_data_map[attr_enum].BaseValue) - (enum_value_map[attr_enum] or 0), true)
        end
        out_attribute_map[attr_enum] = attribute_data
      end
      if nil ~= attribute_data then
        attribute_data:AddModValue(key, attr_source, value, true)
      end
    end
  end
  for _, attribute_data in pairs(out_attribute_map) do
    attribute_data:RefreshValue()
  end
  return out_attribute_map
end

function CharacterEquipmentData:CollectSuitAffixID(out_affix_id_list, active_only)
  if type(out_affix_id_list) ~= "table" then
    out_affix_id_list = {}
  end
  for _, suit_data in ipairs(self.SuitList) do
    suit_data:CollectAffixID(out_affix_id_list, active_only)
  end
  return out_affix_id_list
end

function CharacterEquipmentData:Reset(inst_id)
  if rawget(self, "__const_cast") ~= nil then
    _SP.Logger.LogWarn("CharacterEquipmentData:Reset: Can't reset const instance")
    return false
  end
  self.CharacterInstID = inst_id or 0
  _SP.SPUtil.ResetTable(self.EquipmentDataMap)
  _SP.SPUtil.ResetTable(self.SuitList)
  self:_ClearConstSelf()
  return true
end

return CharacterEquipmentData
