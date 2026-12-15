local SM_LV1_UserLogin = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_LV1_UserLogin.SubModuleConfig = _SP.MakeClass("Module/MainModule_LoginV1/SM_LV1_UserLogin/SMC_LV1_UserLogin"):New()
SM_LV1_UserLogin.SystemListConfig = _SP.MakeClass("Module/MainModule_LoginV1/SM_LV1_UserLogin/SL_LV1_UserLogin"):New()

function SM_LV1_UserLogin:OnInitialize(MainModuleConfig)
end

function SM_LV1_UserLogin:OnUnInitialize()
end

return SM_LV1_UserLogin
