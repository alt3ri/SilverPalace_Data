local SM_Common_BigMonthCardGradeUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_BigMonthCardGradeUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_BigMonthCardGradeUI/SMC_Common_BigMonthCardGradeUI"):New()
SM_Common_BigMonthCardGradeUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_BigMonthCardGradeUI/SL_Common_BigMonthCardGradeUI"):New()

function SM_Common_BigMonthCardGradeUI:OnInitialize(MainModuleConfig)
end

function SM_Common_BigMonthCardGradeUI:OnUnInitialize()
end

return SM_Common_BigMonthCardGradeUI
