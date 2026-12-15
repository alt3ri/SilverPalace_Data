local TargetTypeMoney = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_House/ModuleSystem/TargetType/TargetTypeBase")

function TargetTypeMoney:GetTargetValue(TargetData)
  return _SP.ModuleManager.CurrentModule.SubModules.House:GetHouseV2Money()
end

return TargetTypeMoney
