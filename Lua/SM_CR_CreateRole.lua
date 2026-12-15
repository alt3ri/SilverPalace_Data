local SM_CR_CreateRole = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_CR_CreateRole.SubModuleConfig = _SP.MakeClass("Module/MainModule_CreateRole/SM_CR_CreateRole/SMC_CR_CreateRole"):New()
SM_CR_CreateRole.SystemListConfig = _SP.MakeClass("Module/MainModule_CreateRole/SM_CR_CreateRole/SL_CR_CreateRole"):New()

function SM_CR_CreateRole:OnConstruct(MainModuleConfig)
  self.DataSystem = self:GetSubModuleSystem("Data")
end

function SM_CR_CreateRole:OnInitialize(MainModuleConfig)
end

function SM_CR_CreateRole:OnSubModuleActive(WaitingList)
  if self.DataSystem:NeedCreateRole() then
    self.DataSystem:StartCreateRole()
  else
    self.DataSystem:PlayPostScenario()
    self.DataSystem:TravelToNextMap()
  end
end

function SM_CR_CreateRole:OnUnInitialize()
end

function SM_CR_CreateRole:NeedAutoTickSystem()
  return true
end

function SM_CR_CreateRole:NeedCreateRole()
  return self.DataSystem:NeedCreateRole()
end

function SM_CR_CreateRole:IsDuringCreateRoleFlow()
  return self.DataSystem:IsDuringCreateRoleFlow()
end

function SM_CR_CreateRole:GetGender()
  return self.DataSystem:GetGender()
end

function SM_CR_CreateRole:GetNameLengthLimit()
  return self.DataSystem:GetNameLengthLimit()
end

function SM_CR_CreateRole:GetFirstRoleName()
  return self.DataSystem:GetFirstRoleName()
end

function SM_CR_CreateRole:SetFirstRoleName(name)
  return self.DataSystem:SetFirstRoleName(name)
end

function SM_CR_CreateRole:IsFirstRoleNameCheckingSensitiveWord()
  return self.DataSystem:IsFirstRoleNameCheckingSensitiveWord()
end

function SM_CR_CreateRole:IsFirstRoleNameValid()
  return self.DataSystem:IsFirstRoleNameValid()
end

function SM_CR_CreateRole:GetFirstRoleNameTips()
  return self.DataSystem:GetFirstRoleNameTips()
end

function SM_CR_CreateRole:GetSecondRoleName()
  return self.DataSystem:GetSecondRoleName()
end

function SM_CR_CreateRole:SetSecondRoleName(name)
  return self.DataSystem:SetSecondRoleName(name)
end

function SM_CR_CreateRole:IsSecondRoleNameCheckingSensitiveWord()
  return self.DataSystem:IsSecondRoleNameCheckingSensitiveWord()
end

function SM_CR_CreateRole:IsWaitingInitRoleResponse()
  return self.DataSystem:IsWaitingInitRoleResponse()
end

function SM_CR_CreateRole:IsSecondRoleNameValid()
  return self.DataSystem:IsSecondRoleNameValid()
end

function SM_CR_CreateRole:GetSecondRoleNameTips()
  return self.DataSystem:GetSecondRoleNameTips()
end

function SM_CR_CreateRole:GetNameLength(name)
  return self.DataSystem:GetNameLength(name)
end

function SM_CR_CreateRole:ClipInputString(name)
  return self.DataSystem:ClipInputString(name)
end

function SM_CR_CreateRole:LocalCheckName(name)
  local is_valid, tips, log = self.DataSystem:LocalCheckName(name)
  return is_valid, tips, log
end

function SM_CR_CreateRole:ChooseBrother()
  self.DataSystem:ChooseBrother()
end

function SM_CR_CreateRole:ChangeToBrother()
  self.DataSystem:ChangeToBrother()
end

function SM_CR_CreateRole:ConfirmBrotherAsFirstRole(name)
  self.DataSystem:ConfirmBrotherAsFirstRole(name)
end

function SM_CR_CreateRole:RegretBrotherAsFirstRole()
  self.DataSystem:RegretBrotherAsFirstRole()
end

function SM_CR_CreateRole:ConfirmSisterAsSecondRole(name)
  self.DataSystem:ConfirmSisterAsSecondRole(name)
end

function SM_CR_CreateRole:ChooseSister()
  self.DataSystem:ChooseSister()
end

function SM_CR_CreateRole:ChangeToSister()
  self.DataSystem:ChangeToSister()
end

function SM_CR_CreateRole:ConfirmSisterAsFirstRole(name)
  self.DataSystem:ConfirmSisterAsFirstRole(name)
end

function SM_CR_CreateRole:RegretSisterAsFirstRole()
  self.DataSystem:RegretSisterAsFirstRole()
end

function SM_CR_CreateRole:ConfirmBrotherAsSecondRole(name)
  self.DataSystem:ConfirmBrotherAsSecondRole(name)
end

function SM_CR_CreateRole:RegisterFirstRoleNameDelegate(lua_object, callback, ...)
  return self.DataSystem:RegisterFirstRoleNameDelegate(lua_object, callback, ...)
end

function SM_CR_CreateRole:UnRegisterFirstRoleNameDelegate(bind_id)
  self.DataSystem:UnRegisterFirstRoleNameDelegate(bind_id)
end

function SM_CR_CreateRole:RegisterSecondRoleNameDelegate(lua_object, callback, ...)
  return self.DataSystem:RegisterSecondRoleNameDelegate(lua_object, callback, ...)
end

function SM_CR_CreateRole:UnRegisterSecondRoleNameDelegate(bind_id)
  self.DataSystem:UnRegisterSecondRoleNameDelegate(bind_id)
end

function SM_CR_CreateRole:RegisterCreateRoleResultDelegate(lua_object, callback, ...)
  return self.DataSystem:RegisterCreateRoleResultDelegate(lua_object, callback, ...)
end

function SM_CR_CreateRole:UnRegisterCreateRoleResultDelegate(bind_id)
  self.DataSystem:UnRegisterCreateRoleResultDelegate(bind_id)
end

function SM_CR_CreateRole:RegisterInitRoleWaitingDelegate(lua_object, callback, ...)
  return self.DataSystem:RegisterInitRoleWaitingDelegate(lua_object, callback, ...)
end

function SM_CR_CreateRole:UnRegisterInitRoleWaitingDelegate(bind_id)
  self.DataSystem:UnRegisterInitRoleWaitingDelegate(bind_id)
end

return SM_CR_CreateRole
