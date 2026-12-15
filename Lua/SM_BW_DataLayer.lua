local SM_BW_DataLayer = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_BW_DataLayer.SubModuleConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_DataLayer/SMC_BW_DataLayer"):New()
SM_BW_DataLayer.SystemListConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_DataLayer/SL_BW_DataLayer"):New()

function SM_BW_DataLayer:OnConstruct(MainModuleConfig)
end

function SM_BW_DataLayer:OnInitialize(MainModuleConfig)
end

function SM_BW_DataLayer:OnUnInitialize()
end

return SM_BW_DataLayer
