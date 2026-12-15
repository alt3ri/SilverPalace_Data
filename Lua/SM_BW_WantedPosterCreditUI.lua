local SM_BW_WantedPosterCreditUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_BW_WantedPosterCreditUI.SubModuleConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_WantedPosterCreditUI/SMC_BW_WantedPosterCreditUI"):New()
SM_BW_WantedPosterCreditUI.SystemListConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_WantedPosterCreditUI/SL_BW_WantedPosterCreditUI"):New()

function SM_BW_WantedPosterCreditUI:OnConstruct(MainModuleConfig)
end

function SM_BW_WantedPosterCreditUI:OnInitialize(MainModuleConfig)
end

function SM_BW_WantedPosterCreditUI:OnUnInitialize()
end

return SM_BW_WantedPosterCreditUI
