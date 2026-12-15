local SM_BW_HuntSettlementUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_BW_HuntSettlementUI.SubModuleConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_HuntSettlementUI/SMC_BW_HuntSettlementUI"):New()
SM_BW_HuntSettlementUI.SystemListConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_HuntSettlementUI/SL_BW_HuntSettlementUI"):New()

function SM_BW_HuntSettlementUI:OnInitialize(MainModuleConfig)
end

function SM_BW_HuntSettlementUI:OnUnInitialize()
end

return SM_BW_HuntSettlementUI
