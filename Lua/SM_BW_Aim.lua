local SM_BW_Aim = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_BW_Aim.SubModuleConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_Aim/SMC_BW_Aim"):New()
SM_BW_Aim.SystemListConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_Aim/SL_BW_Aim"):New()

function SM_BW_Aim:OnInitialize(MainModuleConfig)
end

function SM_BW_Aim:OnUnInitialize()
end

return SM_BW_Aim
