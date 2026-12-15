local FallViewDelegateTable = {}

function FallViewDelegateTable:OnConstruct(InFallViewWidget)
  self.FallViewWidget = InFallViewWidget
  self.DataArray = _SP.DeclarationUtil.LuaArray()
end

function FallViewDelegateTable:name(...)
end

return FallViewDelegateTable
