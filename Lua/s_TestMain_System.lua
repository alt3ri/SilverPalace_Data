local s_TestMain_System = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_TestMain_System:OnConstruct()
  self.OnViewPageZeroTick = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnPercentChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnViewPageChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.UpdateSerListView = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function s_TestMain_System:UpdateListFirstRow()
end

function s_TestMain_System:OnUnInitialize()
end

function s_TestMain_System:OnCoreTick()
end

return s_TestMain_System
