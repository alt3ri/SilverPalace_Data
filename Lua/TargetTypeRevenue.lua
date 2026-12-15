local TargetTypeRevenue = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_House/ModuleSystem/TargetType/TargetTypeBase")

function TargetTypeRevenue:GetTargetValue(TargetData)
  return _SP.ModuleManager.CurrentModule.SubModules.House:GetHistoricalCurrencyAmount()
end

return TargetTypeRevenue
