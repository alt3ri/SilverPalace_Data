local SM_Common_InGameCharacterTrialUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_InGameCharacterTrialUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_InGameCharacterTrialUI/SMC_Common_InGameCharacterTrialUI"):New()
SM_Common_InGameCharacterTrialUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_InGameCharacterTrialUI/SL_Common_InGameCharacterTrialUI"):New()

function SM_Common_InGameCharacterTrialUI:OnInitialize(MainModuleConfig)
end

function SM_Common_InGameCharacterTrialUI:OnUnInitialize()
end

return SM_Common_InGameCharacterTrialUI
