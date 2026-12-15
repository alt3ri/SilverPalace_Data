local SM_Common_HomesteadInteractSelectCharUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_HomesteadInteractSelectCharUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_HomesteadInteractSelectCharUI/SMC_Common_HomesteadInteractSelectCharUI"):New()
SM_Common_HomesteadInteractSelectCharUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_HomesteadInteractSelectCharUI/SL_Common_HomesteadInteractSelectCharUI"):New()

function SM_Common_HomesteadInteractSelectCharUI:OnInitialize(MainModuleConfig)
end

function SM_Common_HomesteadInteractSelectCharUI:OnUnInitialize()
end

return SM_Common_HomesteadInteractSelectCharUI
