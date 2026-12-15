local SM_Common_IntelligenceCenterDispatchUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_IntelligenceCenterDispatchUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_IntelligenceCenterDispatchUI/SMC_Common_IntelligenceCenterDispatchUI"):New()
SM_Common_IntelligenceCenterDispatchUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_IntelligenceCenterDispatchUI/SL_Common_IntelligenceCenterDispatchUI"):New()

function SM_Common_IntelligenceCenterDispatchUI:OnInitialize(MainModuleConfig)
end

function SM_Common_IntelligenceCenterDispatchUI:OnUnInitialize()
end

return SM_Common_IntelligenceCenterDispatchUI
