local SM_Common_BattleTutorialInfo = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_BattleTutorialInfo.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_BattleTutorialInfo/SMC_Common_BattleTutorialInfo"):New()
SM_Common_BattleTutorialInfo.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_BattleTutorialInfo/SL_Common_BattleTutorialInfo"):New()

function SM_Common_BattleTutorialInfo:OnInitialize(MainModuleConfig)
end

function SM_Common_BattleTutorialInfo:OnUnInitialize()
end

return SM_Common_BattleTutorialInfo
