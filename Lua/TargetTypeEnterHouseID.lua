local TargetTypeEnterHouseID = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_House/ModuleSystem/TargetType/TargetTypeBase")

function TargetTypeEnterHouseID:GetTargetValue(TargetData)
  local TargetHouseID = TargetData.TargetParam
  local HouseModule = _SP.ModuleManager.CurrentModule.SubModules.House
  if not HouseModule then
    return 0
  end
  local IsDispatching = HouseModule:IsDispatchingHouse(TargetHouseID)
  return IsDispatching and 1 or 0
end

function TargetTypeEnterHouseID:ShouldShowArrow(TargetData)
  return true
end

function TargetTypeEnterHouseID:OnClicked(TargetData)
  local HouseModule = _SP.ModuleManager.CurrentModule.SubModules.House
  if not HouseModule then
    return
  end
  HouseModule:BroadcastTargetJumpHouse(TargetData.TargetParam)
end

return TargetTypeEnterHouseID
