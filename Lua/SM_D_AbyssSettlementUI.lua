local SM_D_AbyssSettlementUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_D_AbyssSettlementUI.SubModuleConfig = _SP.MakeClass("Module/MainModule_Dungeon/SM_D_AbyssSettlementUI/SMC_D_AbyssSettlementUI"):New()
SM_D_AbyssSettlementUI.SystemListConfig = _SP.MakeClass("Module/MainModule_Dungeon/SM_D_AbyssSettlementUI/SL_D_AbyssSettlementUI"):New()

function SM_D_AbyssSettlementUI:OnInitialize(MainModuleConfig)
end

function SM_D_AbyssSettlementUI:OnUnInitialize()
end

return SM_D_AbyssSettlementUI
