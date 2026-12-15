local MainModule_CaseInspectTest = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.MainModuleBase)
MainModule_CaseInspectTest.MainModuleConfig = _SP.MakeClass("Module/MainModule_CaseInspectTest/MainModuleConfig_CaseInspectTest"):New()
MainModule_CaseInspectTest.SubModuleListConfig = _SP.MakeClass("Module/MainModule_CaseInspectTest/SubModuleList_CaseInspectTest"):New()

function MainModule_CaseInspectTest:GetMainModuleConfig()
  return self.MainModuleConfig
end

function MainModule_CaseInspectTest:OnInitialize(FromModule, ToModule)
end

function MainModule_CaseInspectTest:GetDefaultInitializeSubModuleGroup(...)
  return {"CommonUI"}
end

return MainModule_CaseInspectTest
