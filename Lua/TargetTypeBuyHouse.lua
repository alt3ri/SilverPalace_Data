local TargetTypeBuyHouse = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_House/ModuleSystem/TargetType/TargetTypeBase")

function TargetTypeBuyHouse:GetTargetValue(TargetData)
  local TargetHouseID = TargetData.TargetParam
  local HouseModule = _SP.ModuleManager.CurrentModule.SubModules.House
  if not HouseModule then
    return 0
  end
  local IsOwned = HouseModule:IsOwnedHouse(TargetHouseID)
  return IsOwned and 1 or 0
end

function TargetTypeBuyHouse:ShouldShowArrow(TargetData)
  return true
end

function TargetTypeBuyHouse:OnClicked(TargetData)
  local HouseModule = _SP.ModuleManager.CurrentModule.SubModules.House
  if not HouseModule then
    return
  end
  HouseModule:BroadcastTargetJumpHouse(TargetData.TargetParam)
end

return TargetTypeBuyHouse
