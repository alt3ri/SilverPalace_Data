local TargetTypeLevelUp = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_House/ModuleSystem/TargetType/TargetTypeBase")

function TargetTypeLevelUp:GetTargetValue(TargetData)
  local HouseID = TargetData.CondParam
  if not HouseID then
    return 0
  end
  local HouseModule = _SP.ModuleManager.CurrentModule.SubModules.House
  if not HouseModule then
    return 0
  end
  return HouseModule:GetHouseLevel(HouseID)
end

function TargetTypeLevelUp:ShouldShowArrow(TargetData)
  return true
end

function TargetTypeLevelUp:OnClicked(TargetData)
  local HouseID = TargetData.CondParam
  if not HouseID then
    return
  end
  local HouseModule = _SP.ModuleManager.CurrentModule.SubModules.House
  if not HouseModule then
    return
  end
  HouseModule:BroadcastTargetJumpHouse(HouseID)
end

return TargetTypeLevelUp
