local SM_Common_BeginnerGameStage = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_BeginnerGameStage.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_BeginnerGameStage/SMC_Common_BeginnerGameStage"):New()
SM_Common_BeginnerGameStage.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_BeginnerGameStage/SL_Common_BeginnerGameStage"):New()

function SM_Common_BeginnerGameStage:OnConstruct(MainModuleConfig)
end

function SM_Common_BeginnerGameStage:OnInitialize(MainModuleConfig)
end

function SM_Common_BeginnerGameStage:OnUnInitialize()
end

return SM_Common_BeginnerGameStage
