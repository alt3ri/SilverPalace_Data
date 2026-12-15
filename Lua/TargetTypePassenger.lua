local TargetTypePassenger = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_House/ModuleSystem/TargetType/TargetTypeBase")

function TargetTypePassenger:GetTargetValue(TargetData)
  local PropertyTypeConfig = _SP.CommonEnumType.HousePropertyTypeEnum
  return _SP.ModuleManager.CurrentModule.SubModules.House:GetPropertyValue(PropertyTypeConfig.Passenger)
end

return TargetTypePassenger
