local SM_Common_HouseUIV2 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_HouseUIV2.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_HouseUIV2/SMC_Common_HouseUIV2"):New()
SM_Common_HouseUIV2.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_HouseUIV2/SL_Common_HouseUIV2"):New()

function SM_Common_HouseUIV2:OnInitialize(MainModuleConfig)
end

function SM_Common_HouseUIV2:OnUnInitialize()
end

return SM_Common_HouseUIV2
