local TargetTypeDispatch = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_House/ModuleSystem/TargetType/TargetTypeBase")

function TargetTypeDispatch:GetTargetValue(TargetData)
  local TargetCharacterID = TargetData.TargetParam
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if nil == PlayerDetailDataModule then
    _SP.Logger.LogWarn("s_CSM_OAUI_DisplayList:_ParseCharacter: SubModule PlayerDetailDataModule not found !")
    return false
  end
  local InstID = PlayerDetailDataModule:GetInstIDByCharacterID(TargetCharacterID)
  if InstID <= 0 then
    return false
  end
  return _SP.ModuleManager.CurrentModule.SubModules.House:IsCharacterDispatching(InstID)
end

return TargetTypeDispatch
