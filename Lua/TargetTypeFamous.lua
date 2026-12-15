local TargetTypeFamous = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_House/ModuleSystem/TargetType/TargetTypeBase")

function TargetTypeFamous:GetTargetValue(TargetData)
  local PropertyTypeConfig = _SP.CommonEnumType.HousePropertyTypeEnum
  return _SP.ModuleManager.CurrentModule.SubModules.House:GetPropertyValue(PropertyTypeConfig.Famous)
end

return TargetTypeFamous
