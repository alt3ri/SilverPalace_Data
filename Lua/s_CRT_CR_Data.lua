local s_CRT_CR_Data = _SP.MakeClass("Module/MainModule_CreateRole/SM_CR_CreateRole/ModuleSystem/s_CR_CR_Data")

function s_CRT_CR_Data:OnInitialize(waiting_list)
  self._flow_control_module = self:GetOtherSubModule("FlowControl")
  if self._flow_control_module ~= nil then
    self._flow_control_module:RegisterFlowStopDelegate(self, self._OnCreateRoleFlowStopped)
  else
    _SP.Logger.LogError("s_CRT_CR_Data:OnInitialize: FlowControl module not found")
  end
  self._gameplay_system_dispatcher = self:GetOtherSubModule("GameplaySystemDispatcher")
  if nil ~= self._gameplay_system_dispatcher then
    self._create_role_system_handle = self._gameplay_system_dispatcher:RequestSystemPipeline(_SP.SystemFunctionController.Config.SystemFunctionType.CreateRole)
    self._create_role_system_handle:RegistSystemActiveStart(self, s_CRT_CR_Data.Super._OnCreateRoleSystemActiveStart)
    self._create_role_system_handle:RegistSystemDeActiveStart(self, s_CRT_CR_Data.Super._OnCreateRoleSystemDeActiveStart)
  else
    _SP.Logger.LogError("s_CRT_CR_Data:OnInitialize: GameplaySystemDispatcher module not found")
  end
end

function s_CRT_CR_Data:_LocalCheckFirstRoleName()
  return true
end

function s_CRT_CR_Data:_CheckFirstRoleName(callback)
  if nil ~= callback then
    callback(self)
  end
end

function s_CRT_CR_Data:_LocalCheckSecondRoleName()
  return true
end

function s_CRT_CR_Data:_CheckSecondRoleName(callback)
  if nil ~= callback then
    callback(self)
  end
end

function s_CRT_CR_Data:_Request_InitRoleGenderAndName()
  local callback = self._init_role_callback
  self._init_role_callback = nil
  if nil ~= callback then
    callback(self)
  end
end

function s_CRT_CR_Data:_OnCreateRoleFlowStopped(last_phase)
  local flow_control_module = self:GetOtherSubModule("FlowControl")
  if nil ~= flow_control_module then
    flow_control_module:StartFlow()
  end
end

function s_CRT_CR_Data:NeedCreateRole()
  return true
end

return s_CRT_CR_Data
