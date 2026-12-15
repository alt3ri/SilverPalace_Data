local SM_Common_ChatUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_Common_ChatUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_ChatUI/SMC_Common_ChatUI"):New()
SM_Common_ChatUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_ChatUI/SL_Common_ChatUI"):New()

function SM_Common_ChatUI:OnInitialize(MainModuleConfig)
end

function SM_Common_ChatUI:OnUnInitialize()
end

return SM_Common_ChatUI
