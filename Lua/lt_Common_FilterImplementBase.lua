local lt_Common_FilterImplementBase = {}

function lt_Common_FilterImplementBase:OnConstruct()
  self.ExpectedFilterCountMap = {}
  self.OnExpectedFilterChanged = _SP.DeclarationUtil.LuaDelegate()
end

function lt_Common_FilterImplementBase:OnInit()
end

function lt_Common_FilterImplementBase:OnUninit()
end

return lt_Common_FilterImplementBase
