local SM_WP_WantedPosterCommonUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_WP_WantedPosterCommonUI.SubModuleConfig = _SP.MakeClass("Module/MainModule_WantedPoster/SM_WP_WantedPosterCommonUI/SMC_WP_WantedPosterCommonUI"):New()
SM_WP_WantedPosterCommonUI.SystemListConfig = _SP.MakeClass("Module/MainModule_WantedPoster/SM_WP_WantedPosterCommonUI/SL_WP_WantedPosterCommonUI"):New()

function SM_WP_WantedPosterCommonUI:OnInitialize(MainModuleConfig)
end

function SM_WP_WantedPosterCommonUI:OnUnInitialize()
end

return SM_WP_WantedPosterCommonUI
