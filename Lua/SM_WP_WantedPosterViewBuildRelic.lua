local SM_WP_WantedPosterViewBuildRelic = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_WP_WantedPosterViewBuildRelic.SubModuleConfig = _SP.MakeClass("Module/MainModule_WantedPoster/SM_WP_WantedPosterViewBuildRelic/SMC_WP_WantedPosterViewBuildRelic"):New()
SM_WP_WantedPosterViewBuildRelic.SystemListConfig = _SP.MakeClass("Module/MainModule_WantedPoster/SM_WP_WantedPosterViewBuildRelic/SL_WP_WantedPosterViewBuildRelic"):New()

function SM_WP_WantedPosterViewBuildRelic:OnInitialize(MainModuleConfig)
end

function SM_WP_WantedPosterViewBuildRelic:OnUnInitialize()
end

return SM_WP_WantedPosterViewBuildRelic
