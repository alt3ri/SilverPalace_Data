local TargetTypeEnterCharID = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_House/ModuleSystem/TargetType/TargetTypeBase")

function TargetTypeEnterCharID:GetTargetValue(TargetData)
  local TargetCharacterID = TargetData.TargetParam
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not PlayerDetailDataModule then
    _SP.Logger.LogWarn("TargetTypeEnterCharID:GetTargetValue - PlayerDetailDataModule not found")
    return 0
  end
  local InstID = PlayerDetailDataModule:GetInstIDByCharacterID(TargetCharacterID)
  if InstID <= 0 then
    return 0
  end
  local HouseModule = _SP.ModuleManager.CurrentModule.SubModules.House
  if not HouseModule then
    return 0
  end
  local IsDispatching = HouseModule:IsCharacterDispatching(InstID)
  return IsDispatching and 1 or 0
end

return TargetTypeEnterCharID
