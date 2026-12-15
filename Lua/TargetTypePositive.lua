local TargetTypePositive = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_House/ModuleSystem/TargetType/TargetTypeBase")

function TargetTypePositive:GetTargetValue(TargetData)
  local PropertyTypeConfig = _SP.CommonEnumType.HousePropertyTypeEnum
  return _SP.ModuleManager.CurrentModule.SubModules.House:GetPropertyValue(PropertyTypeConfig.Positive)
end

return TargetTypePositive
