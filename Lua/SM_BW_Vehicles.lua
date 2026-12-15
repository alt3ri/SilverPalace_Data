local SM_BW_Vehicles = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_BW_Vehicles.SubModuleConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_Vehicles/SMC_BW_Vehicles"):New()
SM_BW_Vehicles.SystemListConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_Vehicles/SL_BW_Vehicles"):New()

function SM_BW_Vehicles:OnConstruct(MainModuleConfig)
end

function SM_BW_Vehicles:OnInitialize(MainModuleConfig)
end

function SM_BW_Vehicles:NeedAutoTickSystem()
  return false
end

function SM_BW_Vehicles:OnUnInitialize()
end

return SM_BW_Vehicles
