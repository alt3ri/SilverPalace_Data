local SM_WP_WantedPosterCreatureBuild = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_WP_WantedPosterCreatureBuild.SubModuleConfig = _SP.MakeClass("Module/MainModule_WantedPoster/SM_WP_WantedPosterCreatureBuild/SMC_WP_WantedPosterCreatureBuild"):New()
SM_WP_WantedPosterCreatureBuild.SystemListConfig = _SP.MakeClass("Module/MainModule_WantedPoster/SM_WP_WantedPosterCreatureBuild/SL_WP_WantedPosterCreatureBuild"):New()

function SM_WP_WantedPosterCreatureBuild:OnInitialize(MainModuleConfig)
end

function SM_WP_WantedPosterCreatureBuild:OnUnInitialize()
end

return SM_WP_WantedPosterCreatureBuild
