local SM_Common_WantedPosterTeamRecommendUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_WantedPosterTeamRecommendUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_WantedPosterTeamRecommendUI/SMC_Common_WantedPosterTeamRecommendUI"):New()
SM_Common_WantedPosterTeamRecommendUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_WantedPosterTeamRecommendUI/SL_Common_WantedPosterTeamRecommendUI"):New()

function SM_Common_WantedPosterTeamRecommendUI:OnInitialize(MainModuleConfig)
end

function SM_Common_WantedPosterTeamRecommendUI:OnUnInitialize()
end

return SM_Common_WantedPosterTeamRecommendUI
