local SM_PT_PortalTest = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_PT_PortalTest.SubModuleConfig = _SP.MakeClass("Module/MainModule_PortalTest/SM_PT_PortalTest/SMC_PT_PortalTest"):New()
SM_PT_PortalTest.SystemListConfig = _SP.MakeClass("Module/MainModule_PortalTest/SM_PT_PortalTest/SL_PT_PortalTest"):New()

function SM_PT_PortalTest:OnConstruct(MainModuleConfig)
end

function SM_PT_PortalTest:OnInitialize(MainModuleConfig)
end

function SM_PT_PortalTest:OnUnInitialize()
end

function SM_PT_PortalTest:NeedAutoTickSystem()
  return true
end

return SM_PT_PortalTest
