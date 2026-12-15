local SM_Common_StreetRestorationUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_StreetRestorationUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_StreetRestorationUI/SMC_Common_StreetRestorationUI"):New()
SM_Common_StreetRestorationUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_StreetRestorationUI/SL_Common_StreetRestorationUI"):New()

function SM_Common_StreetRestorationUI:OnInitialize(MainModuleConfig)
end

function SM_Common_StreetRestorationUI:OnUnInitialize()
end

return SM_Common_StreetRestorationUI
