local TargetTypeTotalEnterNum = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_House/ModuleSystem/TargetType/TargetTypeBase")

function TargetTypeTotalEnterNum:GetTargetValue(TargetData)
  local HouseModule = _SP.ModuleManager.CurrentModule.SubModules.House
  if not HouseModule then
    return 0
  end
  local CurrentDispatchCount = HouseModule:GetCurrentDispatchCount(true)
  return CurrentDispatchCount or 0
end

return TargetTypeTotalEnterNum
