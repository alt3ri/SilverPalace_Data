local TargetTypePurchase = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_House/ModuleSystem/TargetType/TargetTypeBase")

function TargetTypePurchase:GetTargetValue(TargetData)
  local RegionId = TargetData.CondParam
  if not RegionId then
    return 0
  end
  local HouseModule = _SP.ModuleManager.CurrentModule.SubModules.House
  if not HouseModule then
    return 0
  end
  local Rate = HouseModule:GetRegionFinishRate(RegionId)
  return math.floor(Rate * 100)
end

function TargetTypePurchase:ShouldShowArrow(TargetData)
  return false
end

function TargetTypePurchase:OnClicked(TargetData)
end

return TargetTypePurchase
