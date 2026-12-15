local SM_BW_UrbanMemoryBookUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_BW_UrbanMemoryBookUI.SubModuleConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_UrbanMemoryBookUI/SMC_BW_UrbanMemoryBookUI"):New()
SM_BW_UrbanMemoryBookUI.SystemListConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_UrbanMemoryBookUI/SL_BW_UrbanMemoryBookUI"):New()

function SM_BW_UrbanMemoryBookUI:OnConstruct(MainModuleConfig)
end

function SM_BW_UrbanMemoryBookUI:OnInitialize(MainModuleConfig)
end

function SM_BW_UrbanMemoryBookUI:OnUnInitialize()
end

return SM_BW_UrbanMemoryBookUI
