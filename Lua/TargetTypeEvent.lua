local TargetTypeEvent = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_House/ModuleSystem/TargetType/TargetTypeBase")

function TargetTypeEvent:GetTargetValue(TargetData)
  local HouseId = TargetData.TargetParam
  return _SP.ModuleManager.CurrentModule.SubModules.House:IsDispatchingHouse(HouseId) and 1 or 0
end

function TargetTypeEvent:ShouldShowArrow(TargetData)
  return true
end

function TargetTypeEvent:OnClicked(TargetData)
  local HouseModule = _SP.ModuleManager.CurrentModule.SubModules.House
  if not HouseModule then
    return
  end
  HouseModule:BroadcastTargetJumpHouse(TargetData.TargetParam)
end

return TargetTypeEvent
