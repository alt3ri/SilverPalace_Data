local SM_Common_WantedPosterEnterUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_WantedPosterEnterUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_WantedPosterEnterUI/SMC_Common_WantedPosterEnterUI"):New()
SM_Common_WantedPosterEnterUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_WantedPosterEnterUI/SL_Common_WantedPosterEnterUI"):New()

function SM_Common_WantedPosterEnterUI:OnInitialize(MainModuleConfig)
end

function SM_Common_WantedPosterEnterUI:OnUnInitialize()
end

return SM_Common_WantedPosterEnterUI
