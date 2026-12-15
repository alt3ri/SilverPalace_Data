local SM_HD_HomeDecorationHUD = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_HD_HomeDecorationHUD.SubModuleConfig = _SP.MakeClass("Module/MainModule_HomeDecoration/SM_HD_HomeDecorationHUD/SMC_HD_HomeDecorationHUD"):New()
SM_HD_HomeDecorationHUD.SystemListConfig = _SP.MakeClass("Module/MainModule_HomeDecoration/SM_HD_HomeDecorationHUD/SL_HD_HomeDecorationHUD"):New()

function SM_HD_HomeDecorationHUD:OnConstruct(MainModuleConfig)
end

function SM_HD_HomeDecorationHUD:OnInitialize(MainModuleConfig)
end

function SM_HD_HomeDecorationHUD:OnUnInitialize()
end

return SM_HD_HomeDecorationHUD
