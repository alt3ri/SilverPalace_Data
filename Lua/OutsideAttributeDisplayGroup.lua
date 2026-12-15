local OutsideAttributeDisplayGroup = {}
OutsideAttributeDisplayGroup.__metatable = false
OutsideAttributeDisplayGroup.__index = OutsideAttributeDisplayGroup

function OutsideAttributeDisplayGroup:__newindex(key, value)
  _SP.Logger.LogWarn("[OutsideAttributeDisplayGroup] Can't add new member (key = %s, value = %s) !", tostring(key), tostring(value))
end

function OutsideAttributeDisplayGroup:__tostring()
  return self:ToString()
end

function OutsideAttributeDisplayGroup.GetOutsideAttributeGroupTable(try)
  local C_OutsideAttributeGroupTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_OutsideAttributeGroupTable)
  if nil == C_OutsideAttributeGroupTable and not try then
    _SP.Logger.LogCfgError("C_OutsideAttributeGroupTable", nil, nil, "[OutsideAttributeDisplayGroup] C_OutsideAttributeGroupTable not found !")
  end
  return C_OutsideAttributeGroupTable
end

function OutsideAttributeDisplayGroup.GetOutsideAttributeGroupConfig(group_id, try)
  local C_OutsideAttributeGroupTable = OutsideAttributeDisplayGroup.GetOutsideAttributeGroupTable(try)
  if nil == C_OutsideAttributeGroupTable then
    return nil
  end
  local config = C_OutsideAttributeGroupTable[group_id]
  if nil == config and not try then
    _SP.Logger.LogWarn("[OutsideAttributeDisplayGroup] C_OutsideAttributeGroupTable row not found by ID = %s", tostring(group_id))
  end
  return config
end

function OutsideAttributeDisplayGroup.New(group_id)
  local group_cfg = OutsideAttributeDisplayGroup.GetOutsideAttributeGroupConfig(group_id)
  if nil == group_cfg then
    return nil
  end
  local instance = setmetatable({
    ID = group_id,
    ShowName = _SP.MultiLanguageManager:GetLanguageTransData(group_cfg.Name),
    Order = group_cfg.Order,
    AttributeList = {}
  }, OutsideAttributeDisplayGroup)
  return instance
end

function OutsideAttributeDisplayGroup:ToString()
  return string.format("%s(ID: %s, Attributes: %s)", tostring(self.ShowName), tostring(self.ID), tostring(#self.AttributeList))
end

return OutsideAttributeDisplayGroup
