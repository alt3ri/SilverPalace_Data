local SystemFunctionConfig = {}

function SystemFunctionConfig:OnConstruct(SystemIDTableRow)
  self.SystemFunctionType = SystemIDTableRow.SystemFunctionType
  self.Category = SystemIDTableRow.Category
  self.SubModuleName = SystemIDTableRow.SubModuleName
  self.DefaultUnlock = 1 == SystemIDTableRow.DefaultUnlock and 1 or 0
  self.DefaultEnable = SystemIDTableRow.DefaultEnable
  self.ShowCursor = 1 == SystemIDTableRow.ShowCursor
end

return _SP.LuaClass(SystemFunctionConfig)
