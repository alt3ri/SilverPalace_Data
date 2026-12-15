local SM_CBT_GameFlow = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_CBT_GameFlow.SubModuleConfig = _SP.MakeClass("Module/MainModule_CommonBattleTest/SM_CBT_GameFlow/SMC_CBT_GameFlow"):New()
SM_CBT_GameFlow.SystemListConfig = _SP.MakeClass("Module/MainModule_CommonBattleTest/SM_CBT_GameFlow/SL_CBT_GameFlow"):New()

function SM_CBT_GameFlow:OnInitialize()
end

function SM_CBT_GameFlow:OnUnInitialize()
end

return SM_CBT_GameFlow
