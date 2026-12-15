local SM_Common_CoverAbility = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_CoverAbility.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_CoverAbility/SMC_Common_CoverAbility"):New()
SM_Common_CoverAbility.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_CoverAbility/SL_Common_CoverAbility"):New()

function SM_Common_CoverAbility:RequestPreload(OwnerTag)
  local System = self:GetSubModuleSystem("CoverAbilitySystem")
  return System and System:RequestPreload(OwnerTag) or false
end

function SM_Common_CoverAbility:ReleasePreload(OwnerTag)
  local System = self:GetSubModuleSystem("CoverAbilitySystem")
  return System and System:ReleasePreload(OwnerTag) or false
end

function SM_Common_CoverAbility:TryEnterCover(OccupyParam, SourceID)
  local System = self:GetSubModuleSystem("CoverAbilitySystem")
  if not System then
    return false, "system_nil"
  end
  return System:TryEnterCover(OccupyParam, SourceID)
end

function SM_Common_CoverAbility:TryExitCover(SourceID)
  local System = self:GetSubModuleSystem("CoverAbilitySystem")
  if not System then
    return false, "system_nil"
  end
  return System:TryExitCover(SourceID)
end

function SM_Common_CoverAbility:ForceExitCover()
  local System = self:GetSubModuleSystem("CoverAbilitySystem")
  return System and System:ForceExitCover() or false
end

function SM_Common_CoverAbility:IsCoverRequested()
  local System = self:GetSubModuleSystem("CoverAbilitySystem")
  return System and System:IsCoverRequested() or false
end

function SM_Common_CoverAbility:IsCoverActive()
  local System = self:GetSubModuleSystem("CoverAbilitySystem")
  return System and System:IsCoverActive() or false
end

return SM_Common_CoverAbility
