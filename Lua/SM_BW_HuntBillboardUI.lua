local SM_BW_HuntBillboardUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_BW_HuntBillboardUI.SubModuleConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_HuntBillboardUI/SMC_BW_HuntBillboardUI"):New()
SM_BW_HuntBillboardUI.SystemListConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_HuntBillboardUI/SL_BW_HuntBillboardUI"):New()

function SM_BW_HuntBillboardUI:OnInitialize(MainModuleConfig)
end

function SM_BW_HuntBillboardUI:OnUnInitialize()
end

return SM_BW_HuntBillboardUI
