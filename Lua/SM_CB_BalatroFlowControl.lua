local SM_CB_BalatroFlowControl = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_CB_BalatroFlowControl.SubModuleConfig = _SP.MakeClass("Module/MainModule_CasinoBalatro/SM_CB_BalatroFlowControl/SMC_CB_BalatroFlowControl"):New()
SM_CB_BalatroFlowControl.SystemListConfig = _SP.MakeClass("Module/MainModule_CasinoBalatro/SM_CB_BalatroFlowControl/SL_CB_BalatroFlowControl"):New()

function SM_CB_BalatroFlowControl:OnConstruct(MainModuleConfig)
end

function SM_CB_BalatroFlowControl:OnInitialize(MainModuleConfig)
  _SP.SystemFunctionController:SwitchGroupBySystemLogic("Balatro", nil, "Balatro")
end

function SM_CB_BalatroFlowControl:GetLogicDriver()
  local BalatroModule = self:GetOtherSubModule("Balatro")
  if not BalatroModule then
    return nil
  end
  return BalatroModule:GetLogicDriver()
end

function SM_CB_BalatroFlowControl:GetBalatroPlayerID()
  if not self.SubSystems or not self.SubSystems.BalatroFlowControl then
    _SP.Logger.Log("SM_CB_BalatroFlowControl:GetBalatroPlayerID SubSystems or BalatroFlowControl is nil! ")
    return 1
  end
  _SP.Logger.LogFormat("SM_CB_BalatroFlowControl:GetBalatroPlayerID PlayerId: %s", tostring(self.SubSystems.BalatroFlowControl.PlayerId))
  return self.SubSystems.BalatroFlowControl.PlayerId or 1
end

function SM_CB_BalatroFlowControl:OnUnInitialize()
end

return SM_CB_BalatroFlowControl
