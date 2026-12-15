local OutsideAttributeDataClass = require("Module/CommonSubModule/SubModule_OutsideAttribute/Utility/OutsideAttributeData")
local OutsideAttributeBriefData = {}
OutsideAttributeBriefData.__metatable = false
OutsideAttributeBriefData.__index = OutsideAttributeBriefData

function OutsideAttributeBriefData:__newindex(key, value)
  _SP.Logger.LogWarn("[OutsideAttributeBriefData] Can't add new member (key = %s, value = %s) !", tostring(key), tostring(value))
end

function OutsideAttributeBriefData:__tostring()
  return self:ToString()
end

function OutsideAttributeBriefData.New(type, raw_value)
  local instance = setmetatable({Type = type, Value = raw_value}, OutsideAttributeBriefData)
  return instance
end

function OutsideAttributeBriefData.NewFromName(attr_name, value)
  local attr_enum = OutsideAttributeDataClass.GetAttrEnum(attr_name)
  if nil == attr_enum then
    _SP.Logger.LogWarn("OutsideAttributeBriefData.NewFromName: Attribute not found by attr_name = %s", tostring(attr_name))
    return nil
  end
  if not OutsideAttributeDataClass.IsPercentageAttribute(attr_enum) then
    value = value * 10000
  end
  return OutsideAttributeBriefData.New(attr_name, value)
end

function OutsideAttributeBriefData.NewFromEnum(any_attr_enum, value)
  if not OutsideAttributeDataClass.IsPercentageAttribute(any_attr_enum) then
    value = value * 10000
  end
  return OutsideAttributeBriefData.NewFromEnumRaw(any_attr_enum, value)
end

function OutsideAttributeBriefData.NewFromEnumRaw(any_attr_enum, raw_value)
  local attr_name = OutsideAttributeDataClass.GetAttrName(any_attr_enum)
  if nil == attr_name then
    _SP.Logger.LogWarn("OutsideAttributeBriefData.NewFromEnumRaw: Attribute name not found by attr_enum = %s", tostring(any_attr_enum))
    return nil
  end
  return OutsideAttributeBriefData.New(attr_name, raw_value)
end

function OutsideAttributeBriefData:GetConfig(try)
  return OutsideAttributeDataClass.GetOutsideAttributeConfigByName(self:GetName(), try)
end

function OutsideAttributeBriefData:GetDisplayConfig(try)
  return OutsideAttributeDataClass.GetOutsideAttributeDisplayConfigByName(self:GetName(), try)
end

function OutsideAttributeBriefData:GetShowName()
  local attr_name = self:GetName()
  local display_cfg = OutsideAttributeDataClass.GetOutsideAttributeDisplayConfigByName(attr_name)
  if nil ~= display_cfg then
    return _SP.MultiLanguageManager:GetLanguageTransData(display_cfg.Name)
  else
    return attr_name
  end
end

function OutsideAttributeBriefData:GetIcon()
  local attr_name = self:GetName()
  local display_cfg = OutsideAttributeDataClass.GetOutsideAttributeDisplayConfigByName(attr_name)
  return nil ~= display_cfg and display_cfg.Icon or nil
end

function OutsideAttributeBriefData:GetIconPath()
  local icon_directory = OutsideAttributeDataClass.GetOutsideAttributeIconPathBase()
  if nil == icon_directory then
    return nil
  end
  local icon_name = self:GetIcon()
  if nil == icon_name then
    return nil
  end
  return string.format("%s%s.%s", icon_directory, icon_name, icon_name)
end

function OutsideAttributeBriefData:GetDescription()
  local attr_name = self:GetName()
  local display_cfg = OutsideAttributeDataClass.GetOutsideAttributeDisplayConfigByName(attr_name)
  return nil ~= display_cfg and _SP.MultiLanguageManager:GetLanguageTransData(display_cfg.Desc) or nil
end

function OutsideAttributeBriefData:GetEnum()
  return OutsideAttributeDataClass.GetAttrEnum(self.Type) or 0
end

function OutsideAttributeBriefData:GetBaseEnum()
  local any_attr_enum = self:GetEnum()
  return OutsideAttributeDataClass.GetAttrBaseEnumByAddEnum(any_attr_enum) or OutsideAttributeDataClass.GetAttrBaseEnumByMultiEnum(any_attr_enum) or any_attr_enum
end

function OutsideAttributeBriefData:IsBaseEnum()
  return OutsideAttributeDataClass.IsAttrBaseEnum(self:GetEnum())
end

function OutsideAttributeBriefData:IsPercentage()
  return OutsideAttributeDataClass.IsPercentageAttribute(self:GetEnum())
end

function OutsideAttributeBriefData:GetName()
  return self.Type
end

function OutsideAttributeBriefData:RawGetValue()
  return self.Value
end

function OutsideAttributeBriefData:GetValue()
  return self.Value * 1.0E-4
end

function OutsideAttributeBriefData:GetConfigValue()
  return not self:IsPercentage() and self.Value * 1.0E-4 or self.Value
end

function OutsideAttributeBriefData:RawSetValue(value)
  self.Value = value
end

function OutsideAttributeBriefData:SetValue(value)
  self:RawSetValue(not self:IsPercentage() and value * 10000 or value)
end

function OutsideAttributeBriefData:GetValueString()
  local attr_enum = self:GetEnum()
  if nil ~= attr_enum then
    return OutsideAttributeDataClass.GetOutsideAttributeValueString(attr_enum, self:GetValue())
  else
    return tostring(math.floor(self:GetValue()))
  end
end

function OutsideAttributeBriefData:_ClearConstSelf()
  rawset(self, "_const_self", nil)
end

function OutsideAttributeBriefData:Const()
  if self._const_self == nil then
    rawset(self, "_const_self", _SP.SPUtil.MakeDeepConst(self))
  end
  return self._const_self
end

function OutsideAttributeBriefData:ToString()
  return string.format("%s(%s) = %s", self:GetShowName(), tostring(self:GetEnum()), self:GetValueString())
end

return OutsideAttributeBriefData
