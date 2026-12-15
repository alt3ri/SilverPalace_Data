local SM_WP_WantedPosterGemUpgradeLinkUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_WP_WantedPosterGemUpgradeLinkUI.SubModuleConfig = _SP.MakeClass("Module/MainModule_WantedPoster/SM_WP_WantedPosterGemUpgradeLinkUI/SMC_WP_WantedPosterGemUpgradeLinkUI"):New()
SM_WP_WantedPosterGemUpgradeLinkUI.SystemListConfig = _SP.MakeClass("Module/MainModule_WantedPoster/SM_WP_WantedPosterGemUpgradeLinkUI/SL_WP_WantedPosterGemUpgradeLinkUI"):New()

function SM_WP_WantedPosterGemUpgradeLinkUI:OnInitialize(MainModuleConfig)
end

function SM_WP_WantedPosterGemUpgradeLinkUI:OnUnInitialize()
end

return SM_WP_WantedPosterGemUpgradeLinkUI
