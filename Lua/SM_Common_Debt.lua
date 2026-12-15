local SM_Common_Debt = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_Debt.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_Debt/SMC_Common_Debt"):New()
SM_Common_Debt.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_Debt/SL_Common_Debt"):New()

function SM_Common_Debt:OnConstruct(MainModuleConfig)
end

function SM_Common_Debt:OnInitialize(MainModuleConfig)
end

function SM_Common_Debt:OnUnInitialize()
end

function SM_Common_Debt:GetDebtData()
  return self.SubSystems.DebtManagementSystem:GetDebtData()
end

function SM_Common_Debt:CheckDebt()
  return self.SubSystems.DebtManagementSystem:CheckDebt()
end

function SM_Common_Debt:ShowDebtUI()
  self.SubSystems.DebtManagementSystem:ShowDebtUI()
end

function SM_Common_Debt:IsDebt()
  return self.SubSystems.DebtManagementSystem:IsDebt()
end

function SM_Common_Debt:SetDebtState(bDebt, DebtData)
  self.SubSystems.DebtManagementSystem:SetDebtState(bDebt, DebtData)
end

function SM_Common_Debt:Req_ChargeDebtState()
  self.SubSystems.DebtManagementSystem:Req_ChargeDebtState()
end

function SM_Common_Debt:GetDebtState()
  return self.SubSystems.DebtManagementSystem:GetDebtState()
end

function SM_Common_Debt:RegisterDebtStateChangeDelegate(LuaObject, Callback, ...)
  return self.SubSystems.DebtManagementSystem:RegisterDebtStateChangeDelegate(LuaObject, Callback, ...)
end

function SM_Common_Debt:UnRegisterDebtStateChangeDelegate(BindId)
  self.SubSystems.DebtManagementSystem:UnRegisterDebtStateChangeDelegate(BindId)
end

return SM_Common_Debt
