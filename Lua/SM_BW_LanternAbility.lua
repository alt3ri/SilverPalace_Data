local SM_BW_LanternAbility = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_BW_LanternAbility.SubModuleConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_LanternAbility/SMC_BW_LanternAbility"):New()
SM_BW_LanternAbility.SystemListConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_LanternAbility/SL_BW_LanternAbility"):New()

function SM_BW_LanternAbility:OnInitialize(MainModuleConfig)
end

function SM_BW_LanternAbility:OnUnInitialize(MainModuleConfig)
end

function SM_BW_LanternAbility:TryEnterLantern()
  local Sys = self:GetSubModuleSystem("LanternAbility")
  if not Sys then
    _SP.Logger.LogError("SM_BW_LanternAbility:TryEnterLantern: LanternAbility system is nil")
    return false, "sys_nil"
  end
  return Sys:TryEnterLantern()
end

function SM_BW_LanternAbility:TryExitLantern(bForceExit)
  local Sys = self:GetSubModuleSystem("LanternAbility")
  if not Sys then
    _SP.Logger.LogError("SM_BW_LanternAbility:TryExitLantern: LanternAbility system is nil")
    return false
  end
  return Sys:TryExitLantern(bForceExit)
end

function SM_BW_LanternAbility:IsInLantern()
  local Sys = self:GetSubModuleSystem("LanternAbility")
  if not Sys then
    return false
  end
  return Sys:IsInLantern()
end

function SM_BW_LanternAbility:HasLanternAbility()
  local Sys = self:GetSubModuleSystem("LanternAbility")
  if not Sys then
    return false
  end
  return Sys:HasLanternAbility()
end

return SM_BW_LanternAbility
