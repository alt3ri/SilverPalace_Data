local TargetTypeSettle = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_House/ModuleSystem/TargetType/TargetTypeBase")

function TargetTypeSettle:GetTargetValue(TargetData)
  return _SP.ModuleManager.CurrentModule.SubModules.House:GetTotalDispatchNumber()
end

return TargetTypeSettle
