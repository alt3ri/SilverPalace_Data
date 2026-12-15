local OutsideAttributeDataClass = require("Module/CommonSubModule/SubModule_OutsideAttribute/Utility/OutsideAttributeData")
local OutsideAttributeContainer = {}
OutsideAttributeContainer.__metatable = false
OutsideAttributeContainer.__index = OutsideAttributeContainer

function OutsideAttributeContainer:__newindex(key, value)
  _SP.Logger.LogWarn("[OutsideAttributeContainer] Can't add new member (key = %s, value = %s) !", tostring(key), tostring(value))
end

function OutsideAttributeContainer:__tostring()
  return self:ToString()
end

function OutsideAttributeContainer.New(id)
  if type(id) ~= "number" then
    _SP.Logger.LogWarn("[OutsideAttributeContainer] Invalid id = %s !", tostring(id))
    return nil
  end
  local instance = setmetatable({
    ID = id,
    AttributeDataMap = {}
  }, OutsideAttributeContainer)
  return instance
end

function OutsideAttributeContainer.NewFromInstance(instance)
  if nil == instance then
    _SP.Logger.LogWarn("[OutsideAttributeContainer] Instance is nil !")
    return nil
  end
  local new_instance = OutsideAttributeContainer.New(instance.ID)
  if nil == new_instance then
    return nil
  end
  new_instance:Copy(instance)
  return new_instance
end

function OutsideAttributeContainer.NewFromProtocolData(protocol_data)
  if nil == protocol_data then
    _SP.Logger.LogWarn("[OutsideAttributeContainer] Protocol data is nil !")
    return nil
  end
  local instance = OutsideAttributeContainer.New(protocol_data.inst_id)
  if nil == instance then
    return nil
  end
  instance:ParseProtocol(protocol_data)
  return instance
end

function OutsideAttributeContainer:GetID()
  return self.ID
end

function OutsideAttributeContainer:SetAttributeData(outside_attribute_data)
  if not OutsideAttributeDataClass.Validate(outside_attribute_data) then
    return false
  end
  local attr_enum = outside_attribute_data:GetEnum()
  local existing_outside_attribute_data = self.AttributeDataMap[attr_enum]
  if nil ~= existing_outside_attribute_data then
    existing_outside_attribute_data:Copy(outside_attribute_data)
  elseif outside_attribute_data:IsBaseEnum() then
    self.AttributeDataMap[attr_enum] = OutsideAttributeDataClass.NewFromInstance(outside_attribute_data)
  else
    if nil == outside_attribute_data.ModValue_Base then
      return false
    end
    local base_attr_enum = outside_attribute_data:GetBaseEnum()
    if nil == base_attr_enum then
      return false
    end
    local new_outside_attribute_data = OutsideAttributeDataClass.New(base_attr_enum)
    if nil == new_outside_attribute_data then
      return false
    end
    for attr_source, attr_value in pairs(new_outside_attribute_data.ModValue_Base) do
      new_outside_attribute_data:SetModValue(attr_enum, attr_source, attr_value, true)
    end
    new_outside_attribute_data:RefreshValue()
    self.AttributeDataMap[base_attr_enum] = new_outside_attribute_data
  end
  self:_ClearConstSelf()
  return true
end

function OutsideAttributeContainer:SetAttributeModifyValue(attr_source, any_attr_enum, attr_value)
  if not OutsideAttributeDataClass.IsSourceValid(attr_source) or not OutsideAttributeDataClass.IsAttrValid(any_attr_enum) then
    return
  end
  local attr_base_enum = OutsideAttributeDataClass.GetAttrBaseEnum(any_attr_enum)
  if nil == attr_base_enum then
    return
  end
  local outside_attribute_data = self.AttributeDataMap[attr_base_enum]
  if nil == outside_attribute_data then
    if 0 == attr_value then
      return
    end
    outside_attribute_data = OutsideAttributeDataClass.New(attr_base_enum)
    self.AttributeDataMap[attr_base_enum] = outside_attribute_data
    self:_ClearConstSelf()
  end
  if nil == outside_attribute_data then
    return
  end
  outside_attribute_data:SetModValue(any_attr_enum, attr_source, attr_value)
end

function OutsideAttributeContainer:CopyAttributeModifyValue(other_outside_attribute_data, attr_source)
  if not OutsideAttributeDataClass.Validate(other_outside_attribute_data) then
    return
  end
  local attr_base_enum = other_outside_attribute_data:GetBaseEnum()
  if nil == attr_base_enum then
    return
  end
  local outside_attribute_data = self.AttributeDataMap[attr_base_enum]
  if nil == outside_attribute_data then
    outside_attribute_data = OutsideAttributeDataClass.New(attr_base_enum)
    self.AttributeDataMap[attr_base_enum] = outside_attribute_data
    self:_ClearConstSelf()
  end
  if nil == outside_attribute_data then
    return
  end
  local attr_enum = other_outside_attribute_data:GetEnum()
  if attr_base_enum == attr_enum then
    outside_attribute_data:CopyModValue(other_outside_attribute_data, attr_source)
  elseif nil ~= other_outside_attribute_data.ModValue_Base and nil ~= other_outside_attribute_data.ModValue_Base[attr_source] and outside_attribute_data:SetModValue(attr_enum, attr_source, other_outside_attribute_data.ModValue_Base[attr_source], true) then
    outside_attribute_data:RefreshValue()
  end
end

function OutsideAttributeContainer:GetAttributeData(attr_enum)
  local attribute_data = self.AttributeDataMap[attr_enum]
  return nil ~= attribute_data and attribute_data:Const() or nil
end

function OutsideAttributeContainer:GetAttributeValue(attr_enum)
  local attribute_data = self.AttributeDataMap[attr_enum]
  return nil ~= attribute_data and attribute_data.Value or 0
end

function OutsideAttributeContainer:SetAttributeDataMap(attribute_data_map)
  local new_attribute_data_map = {}
  for _, outside_attribute_data in pairs(attribute_data_map) do
    local attr_enum = outside_attribute_data:GetEnum()
    local new_outside_attribute_data = self.AttributeDataMap[attr_enum]
    if nil ~= new_outside_attribute_data then
      new_outside_attribute_data:Copy(outside_attribute_data)
    elseif outside_attribute_data:IsBaseEnum() then
      new_outside_attribute_data = OutsideAttributeDataClass.NewFromInstance(outside_attribute_data)
    elseif nil ~= outside_attribute_data.ModValue_Base then
      local base_attr_enum = outside_attribute_data:GetBaseEnum()
      if nil ~= base_attr_enum then
        new_outside_attribute_data = OutsideAttributeDataClass.New(base_attr_enum)
        if nil ~= new_outside_attribute_data then
          for attr_source, attr_value in pairs(outside_attribute_data.ModValue_Base) do
            new_outside_attribute_data:SetModValue(attr_enum, attr_source, attr_value, true)
          end
          new_outside_attribute_data:RefreshValue()
        end
        attr_enum = base_attr_enum
      end
    end
    new_attribute_data_map[attr_enum] = new_outside_attribute_data
  end
  self.AttributeDataMap = new_attribute_data_map
  self:_ClearConstSelf()
end

function OutsideAttributeContainer:FillFixedAttributeData(fixed_attribute_id)
  OutsideAttributeDataClass.FillFixedAttributeToMap(fixed_attribute_id, self.AttributeDataMap)
  self:_ClearConstSelf()
end

function OutsideAttributeContainer:GetAttributeDataMap()
  local const_self = self:Const()
  return const_self.AttributeDataMap
end

function OutsideAttributeContainer:GetAttributeDataList(sorter)
  local attribute_data_list = {}
  for _, outside_attribute_data in pairs(self.AttributeDataMap) do
    attribute_data_list[#attribute_data_list + 1] = outside_attribute_data:Const()
  end
  if type(sorter) == "function" then
    table.sort(attribute_data_list, sorter)
  end
  return attribute_data_list
end

function OutsideAttributeContainer:Copy(outside_attribute_container)
  if nil == outside_attribute_container then
    return
  end
  self.ID = outside_attribute_container.ID
  self:SetAttributeDataMap(outside_attribute_container.AttributeDataMap)
end

function OutsideAttributeContainer:ParseProtocol(protocol_data)
  if nil == protocol_data then
    return
  end
  local attribute_data_map = {}
  for _, attribute_data in pairs(protocol_data.attrib_data) do
    local outside_attribute_data = self.AttributeDataMap[attribute_data.attrib_type]
    if nil ~= outside_attribute_data then
      outside_attribute_data:ParseProtocol(attribute_data)
    else
      outside_attribute_data = OutsideAttributeDataClass.NewFromProtocolData(attribute_data)
    end
    attribute_data_map[attribute_data.attrib_type] = outside_attribute_data
  end
  self.ID = protocol_data.inst_id
  self.AttributeDataMap = attribute_data_map
  self:_ClearConstSelf()
end

function OutsideAttributeContainer:_ClearConstSelf()
  rawset(self, "_const_self", nil)
end

function OutsideAttributeContainer:Const()
  if self._const_self == nil then
    rawset(self, "_const_self", _SP.SPUtil.MakeDeepConst(self))
  end
  return self._const_self
end

function OutsideAttributeContainer:ToString()
  return string.format("OutsideAttributeContainer[%d]", self.ID)
end

function OutsideAttributeContainer:ToDetailsString()
  local attribute_data_list = {}
  for _, outside_attribute_data in pairs(self.AttributeDataMap) do
    attribute_data_list[#attribute_data_list + 1] = outside_attribute_data
  end
  local section_list = {}
  section_list[#section_list + 1] = string.format("ID: %d", self.ID)
  if #attribute_data_list > 0 then
    table.sort(attribute_data_list, function(left, right)
      return left.ID < right.ID
    end)
    for _, outside_attribute_data in ipairs(attribute_data_list) do
      section_list[#section_list + 1] = outside_attribute_data:ToString()
    end
  else
    section_list[#section_list + 1] = "No attribute data !"
  end
  return table.concat(section_list, "\r\n")
end

return OutsideAttributeContainer
