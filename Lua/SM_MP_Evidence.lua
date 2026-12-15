local SM_MP_Evidence = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_MP_Evidence.SubModuleConfig = _SP.MakeClass("Module/MainModule_MindPalace/SM_MP_Evidence/SMC_MP_Evidence"):New()
SM_MP_Evidence.SystemListConfig = _SP.MakeClass("Module/MainModule_MindPalace/SM_MP_Evidence/SL_MP_Evidence"):New()

function SM_MP_Evidence:OnConstruct(MainModuleConfig)
end

function SM_MP_Evidence:OnInitialize(MainModuleConfig)
end

function SM_MP_Evidence:OnUnInitialize()
end

return SM_MP_Evidence
