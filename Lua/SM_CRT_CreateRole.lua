local SM_CRT_CreateRole = _SP.MakeClass("Module/MainModule_CreateRole/SM_CR_CreateRole/SM_CR_CreateRole")
SM_CRT_CreateRole.SubModuleConfig = _SP.MakeClass("Module/MainModule_CreateRoleTest/SM_CRT_CreateRole/SMC_CRT_CreateRole"):New()
SM_CRT_CreateRole.SystemListConfig = _SP.MakeClass("Module/MainModule_CreateRoleTest/SM_CRT_CreateRole/SL_CRT_CreateRole"):New()

function SM_CRT_CreateRole:OnSubModuleActive(WaitingList)
  self.DataSystem:StartCreateRole()
end

return SM_CRT_CreateRole
