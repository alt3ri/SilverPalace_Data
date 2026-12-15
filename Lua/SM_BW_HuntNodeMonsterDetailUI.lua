local SM_BW_HuntNodeMonsterDetailUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_BW_HuntNodeMonsterDetailUI.SubModuleConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_HuntNodeMonsterDetailUI/SMC_BW_HuntNodeMonsterDetailUI"):New()
SM_BW_HuntNodeMonsterDetailUI.SystemListConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_HuntNodeMonsterDetailUI/SL_BW_HuntNodeMonsterDetailUI"):New()

function SM_BW_HuntNodeMonsterDetailUI:OnInitialize(MainModuleConfig)
end

function SM_BW_HuntNodeMonsterDetailUI:OnUnInitialize()
end

return SM_BW_HuntNodeMonsterDetailUI
