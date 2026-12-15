local SM_HD_HomesteadHandbookUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_HD_HomesteadHandbookUI.SubModuleConfig = _SP.MakeClass("Module/MainModule_HomeDecoration/SM_HD_HomesteadHandbookUI/SMC_HD_HomesteadHandbookUI"):New()
SM_HD_HomesteadHandbookUI.SystemListConfig = _SP.MakeClass("Module/MainModule_HomeDecoration/SM_HD_HomesteadHandbookUI/SL_HD_HomesteadHandbookUI"):New()

function SM_HD_HomesteadHandbookUI:OnInitialize(MainModuleConfig)
end

function SM_HD_HomesteadHandbookUI:OnUnInitialize()
end

return SM_HD_HomesteadHandbookUI
