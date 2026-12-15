local SM_BW_AssassinateAbility = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_BW_AssassinateAbility.SubModuleConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_AssassinateAbility/SMC_BW_AssassinateAbility"):New()
SM_BW_AssassinateAbility.SystemListConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_AssassinateAbility/SL_BW_AssassinateAbility"):New()

function SM_BW_AssassinateAbility:OnInitialize(MainModuleConfig)
end

function SM_BW_AssassinateAbility:OnUnInitialize(MainModuleConfig)
end

function SM_BW_AssassinateAbility:TryAssassinate(NPCID)
  local Sys = self:GetSubModuleSystem("AssassinateAbility")
  if not Sys then
    _SP.Logger.LogError("SM_BW_AssassinateAbility:TryAssassinate: AssassinateAbility system is nil")
    return false, 0
  end
  return Sys:TryAssassinate(NPCID)
end

function SM_BW_AssassinateAbility:CanAssassinateNPC(NPCID)
  local Sys = self:GetSubModuleSystem("AssassinateAbility")
  if not Sys then
    return false, "AssassinateAbility system nil"
  end
  return Sys:CanAssassinateNPC(NPCID)
end

function SM_BW_AssassinateAbility:IsInAssassinate()
  local Sys = self:GetSubModuleSystem("AssassinateAbility")
  if not Sys then
    return false
  end
  return Sys:IsInAssassinate()
end

return SM_BW_AssassinateAbility
