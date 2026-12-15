local SM_Common_CommonMaskingUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_CommonMaskingUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_CommonMaskingUI/SMC_Common_CommonMaskingUI"):New()
SM_Common_CommonMaskingUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_CommonMaskingUI/SL_Common_CommonMaskingUI"):New()

function SM_Common_CommonMaskingUI:OnConstruct(MainModuleConfig)
end

function SM_Common_CommonMaskingUI:OnInitialize(MainModuleConfig)
end

function SM_Common_CommonMaskingUI:OnUnInitialize()
end

return SM_Common_CommonMaskingUI
