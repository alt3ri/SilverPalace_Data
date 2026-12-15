local MainModule_PortalTest = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.MainModuleBase)
MainModule_PortalTest.MainModuleConfig = _SP.MakeClass("Module/MainModule_PortalTest/MainModuleConfig_PortalTest"):New()
MainModule_PortalTest.SubModuleListConfig = _SP.MakeClass("Module/MainModule_PortalTest/SubModuleList_PortalTest"):New()

function MainModule_PortalTest:OnConstruct()
end

function MainModule_PortalTest:OnInitialize()
end

function MainModule_PortalTest:GetDefaultInitializeSubModuleGroup(...)
  return {"CommonUI"}
end

return MainModule_PortalTest
