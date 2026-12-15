local SM_BW_HuntDetailUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_BW_HuntDetailUI.SubModuleConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_HuntDetailUI/SMC_BW_HuntDetailUI"):New()
SM_BW_HuntDetailUI.SystemListConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_HuntDetailUI/SL_BW_HuntDetailUI"):New()

function SM_BW_HuntDetailUI:OnInitialize(MainModuleConfig)
end

function SM_BW_HuntDetailUI:OnUnInitialize()
end

return SM_BW_HuntDetailUI
