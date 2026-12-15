local MainModule_CreateRoleTest = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.MainModuleBase)
MainModule_CreateRoleTest.MainModuleConfig = _SP.MakeClass("Module/MainModule_CreateRoleTest/MainModuleConfig_CreateRoleTest"):New()
MainModule_CreateRoleTest.SubModuleListConfig = _SP.MakeClass("Module/MainModule_CreateRoleTest/SubModuleList_CreateRoleTest"):New()

function MainModule_CreateRoleTest:OnConstruct(FromModule, ToModule)
end

function MainModule_CreateRoleTest:OnInitialize(FromModule, ToModule)
  if _SP.GMSystem then
    _SP.GMSystem:HideDebugText()
  end
end

function MainModule_CreateRoleTest:OnUnInitialize()
end

function MainModule_CreateRoleTest:GetMainModuleConfig()
  return self.MainModuleConfig
end

return MainModule_CreateRoleTest
