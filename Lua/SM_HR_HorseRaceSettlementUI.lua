local SM_HR_HorseRaceSettlementUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_HR_HorseRaceSettlementUI.SubModuleConfig = _SP.MakeClass("Module/MainModule_HorseRace/SM_HR_HorseRaceSettlementUI/SMC_HR_HorseRaceSettlementUI"):New()
SM_HR_HorseRaceSettlementUI.SystemListConfig = _SP.MakeClass("Module/MainModule_HorseRace/SM_HR_HorseRaceSettlementUI/SL_HR_HorseRaceSettlementUI"):New()

function SM_HR_HorseRaceSettlementUI:OnInitialize(MainModuleConfig)
end

function SM_HR_HorseRaceSettlementUI:OnUnInitialize()
end

return SM_HR_HorseRaceSettlementUI
