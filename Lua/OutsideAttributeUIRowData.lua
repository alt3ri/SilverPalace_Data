local OutsideAttributeUIRowType = {
  AttributeGroupTitle = 0,
  Attribute = 1,
  AttributeSourceGroupTitle = 2,
  AttributeSource = 3
}
local OutsideAttributeUIRowData = {
  OutsideAttributeUIRowType = _SP.SPUtil.MakeDeepConst(OutsideAttributeUIRowType)
}
OutsideAttributeUIRowData.__metatable = false
OutsideAttributeUIRowData.__index = OutsideAttributeUIRowData

function OutsideAttributeUIRowData:__newindex(key, value)
  _SP.Logger.LogWarn("[OutsideAttributeUIRowData] Can't add new member (key = %s, value = %s) !", tostring(key), tostring(value))
end

function OutsideAttributeUIRowData.New(index, row_type, data, parent)
  local instance = setmetatable({
    Index = index,
    Type = row_type,
    Data = data,
    Parent = parent,
    Children = nil
  }, OutsideAttributeUIRowData)
  return instance
end

function OutsideAttributeUIRowData.NewSourceGroupTitleData(text_id, value, is_extra)
  return {
    TextID = text_id,
    Value = value,
    IsExtra = is_extra
  }
end

function OutsideAttributeUIRowData:AddChild(child)
  if self.Children == nil then
    rawset(self, "Children", {})
  end
  rawset(child, "Parent", self)
  self.Children[#self.Children + 1] = child
end

return OutsideAttributeUIRowData
