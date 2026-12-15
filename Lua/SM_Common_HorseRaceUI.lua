local SM_Common_HorseRaceUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_Common_HorseRaceUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_HorseRaceUI/SMC_Common_HorseRaceUI"):New()
SM_Common_HorseRaceUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_HorseRaceUI/SL_Common_HorseRaceUI"):New()

function SM_Common_HorseRaceUI:OnInitialize(MainModuleConfig)
end

function SM_Common_HorseRaceUI:OnUnInitialize()
end

return SM_Common_HorseRaceUI
