local SM_ST_SnowballAbility = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_ST_SnowballAbility.SubModuleConfig = _SP.MakeClass("Module/MainModule_SnowballTest/SM_ST_SnowballAbility/SMC_ST_SnowballAbility"):New()
SM_ST_SnowballAbility.SystemListConfig = _SP.MakeClass("Module/MainModule_SnowballTest/SM_ST_SnowballAbility/SL_ST_SnowballAbility"):New()

function SM_ST_SnowballAbility:TryEnterSnowball()
  local Sys = self:GetSubModuleSystem("SnowballAbility")
  if not Sys then
    _SP.Logger.LogError("SM_ST_SnowballAbility:TryEnterSnowball: system is nil")
    return false, "sys_nil"
  end
  return Sys:TryEnterSnowball()
end

function SM_ST_SnowballAbility:TryExitSnowball()
  local Sys = self:GetSubModuleSystem("SnowballAbility")
  if not Sys then
    _SP.Logger.LogError("SM_ST_SnowballAbility:TryExitSnowball: system is nil")
    return false
  end
  return Sys:TryExitSnowball()
end

function SM_ST_SnowballAbility:IsInSnowball()
  local Sys = self:GetSubModuleSystem("SnowballAbility")
  if not Sys then
    return false
  end
  return Sys:IsInSnowball()
end

return SM_ST_SnowballAbility
