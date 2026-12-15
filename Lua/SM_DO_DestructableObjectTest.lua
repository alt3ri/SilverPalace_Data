local SM_DO_DestructableObjectTest = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_DO_DestructableObjectTest.SubModuleConfig = _SP.MakeClass("Module/MainModule_DestructableObject/SM_DO_DestructableObjectTest/SMC_DO_DestructableObjectTest"):New()
SM_DO_DestructableObjectTest.SystemListConfig = _SP.MakeClass("Module/MainModule_DestructableObject/SM_DO_DestructableObjectTest/SL_DO_DestructableObjectTest"):New()

function SM_DO_DestructableObjectTest:OnConstruct(MainModuleConfig)
end

function SM_DO_DestructableObjectTest:OnInitialize(MainModuleConfig)
end

function SM_DO_DestructableObjectTest:OnUnInitialize()
end

return SM_DO_DestructableObjectTest
