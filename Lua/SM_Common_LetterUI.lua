local SM_Common_LetterUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_LetterUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_LetterUI/SMC_Common_LetterUI"):New()
SM_Common_LetterUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_LetterUI/SL_Common_LetterUI"):New()

function SM_Common_LetterUI:OnInitialize(MainModuleConfig)
end

function SM_Common_LetterUI:OnUnInitialize()
end

return SM_Common_LetterUI
