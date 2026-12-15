local SM_Common_WantedPosterBattlePassUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_WantedPosterBattlePassUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_WantedPosterBattlePassUI/SMC_Common_WantedPosterBattlePassUI"):New()
SM_Common_WantedPosterBattlePassUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_WantedPosterBattlePassUI/SL_Common_WantedPosterBattlePassUI"):New()

function SM_Common_WantedPosterBattlePassUI:OnInitialize(MainModuleConfig)
end

function SM_Common_WantedPosterBattlePassUI:OnUnInitialize()
end

return SM_Common_WantedPosterBattlePassUI
