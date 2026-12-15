local SM_BA_GameFlow = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_BA_GameFlow.SubModuleConfig = _SP.MakeClass("Module/MainModule_BattleArea/SM_BA_GameFlow/SMC_BA_GameFlow"):New()
SM_BA_GameFlow.SystemListConfig = _SP.MakeClass("Module/MainModule_BattleArea/SM_BA_GameFlow/SL_BA_GameFlow"):New()

function SM_BA_GameFlow:OnInitialize()
  local RoleManagerModule = _SP.ModuleManager:GetSubModule("RoleManager")
  if nil == RoleManagerModule then
    _SP.Logger.LogWarn(string.format("SM_BA_GameFlow:OnMainLevelSwitchStateChange RoleManagerModule is nil, return"))
    return
  end
  if nil ~= self.SubSystems.GameFlow.DefaultTransformUE then
    RoleManagerModule:TeleportCurrentCharacter(self.SubSystems.GameFlow.DefaultTransformUE, false)
  end
end

function SM_BA_GameFlow:OnUnInitialize()
end

return SM_BA_GameFlow
