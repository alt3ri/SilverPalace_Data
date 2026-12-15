local SM_Common_AniPopUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_AniPopUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_AniPopUI/SMC_Common_AniPopUI"):New()
SM_Common_AniPopUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_AniPopUI/SL_Common_AniPopUI"):New()

function SM_Common_AniPopUI:OnInitialize(MainModuleConfig)
end

function SM_Common_AniPopUI:OnUnInitialize()
end

return SM_Common_AniPopUI
