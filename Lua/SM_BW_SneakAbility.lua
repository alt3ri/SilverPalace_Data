local SM_BW_SneakAbility = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_BW_SneakAbility.SubModuleConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_SneakAbility/SMC_BW_SneakAbility"):New()
SM_BW_SneakAbility.SystemListConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_SneakAbility/SL_BW_SneakAbility"):New()

function SM_BW_SneakAbility:OnInitialize(MainModuleConfig)
end

function SM_BW_SneakAbility:OnUnInitialize(MainModuleConfig)
end

function SM_BW_SneakAbility:TryEnterSneak()
  local Sys = self:GetSubModuleSystem("SneakAbility")
  if not Sys then
    _SP.Logger.LogError("SM_BW_SneakAbility:TryEnterSneak: SneakAbility system is nil")
    return false, "sys_nil"
  end
  return Sys:TryEnterSneak()
end

function SM_BW_SneakAbility:TryExitSneak()
  local Sys = self:GetSubModuleSystem("SneakAbility")
  if not Sys then
    _SP.Logger.LogError("SM_BW_SneakAbility:TryExitSneak: SneakAbility system is nil")
    return false
  end
  return Sys:TryExitSneak()
end

function SM_BW_SneakAbility:IsInSneak()
  local Sys = self:GetSubModuleSystem("SneakAbility")
  if not Sys then
    return false
  end
  return Sys:IsInSneak()
end

return SM_BW_SneakAbility
