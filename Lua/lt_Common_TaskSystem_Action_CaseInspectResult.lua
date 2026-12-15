local lt_Common_TaskSystem_Action_CaseInspectResult = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_CaseInspectResult:OnConstruct_CallFromBase(ActionConfig)
  if ActionConfig.client_param1 == nil then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_CaseInspectResult:OnConstruct_CallFromBase Error client_param1")
    return
  end
  self:LevelActionLog("lt_Common_TaskSystem_Action_CaseInspectResult:OnConstruct_CallFromBase client_param1 : %s", tostring(ActionConfig.client_param1))
  self.CaseInspectID = math.floor(tonumber(ActionConfig.client_param1))
  if nil == ActionConfig.client_param2 then
    self.bNeedSuccess = true
  else
    self.bNeedSuccess = 1 == math.floor(tonumber(ActionConfig.client_param2 or 1))
  end
end

function lt_Common_TaskSystem_Action_CaseInspectResult:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_CaseInspectResult:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_CaseInspectResult:StartAction_CallFromBase(...)
  local CaseInspectModule = self.ParentSubModule:GetOtherSubModule("CaseInspectModule")
  if nil ~= CaseInspectModule then
    self.DelegateHandle_CaseInspectFinish = CaseInspectModule:RegisterCaseInspectResultBroadcast(self, self.OnCaseInspectOver)
  end
end

function lt_Common_TaskSystem_Action_CaseInspectResult:OnCaseInspectOver(CaseInspectID, bIsSuccess)
  if self.CaseInspectID == CaseInspectID then
    if self.bNeedSuccess == true and true == bIsSuccess then
      self:OnActionEnd_Base()
      local CaseInspectModule = self.ParentSubModule:GetOtherSubModule("CaseInspectModule")
      if nil ~= CaseInspectModule then
        CaseInspectModule:UnregisterCaseInspectResultBroadcast(self.DelegateHandle_CaseInspectFinish)
        self.DelegateHandle_CaseInspectFinish = nil
      end
    elseif self.bNeedSuccess == false and false == bIsSuccess then
      self:OnActionEnd_Base()
      local CaseInspectModule = self.ParentSubModule:GetOtherSubModule("CaseInspectModule")
      if nil ~= CaseInspectModule then
        CaseInspectModule:UnregisterCaseInspectResultBroadcast(self.DelegateHandle_CaseInspectFinish)
        self.DelegateHandle_CaseInspectFinish = nil
      end
    end
  end
end

function lt_Common_TaskSystem_Action_CaseInspectResult:OnUnInitialize_CallFromBase()
  if self.DelegateHandle_CaseInspectFinish ~= nil then
    local CaseInspectModule = self.ParentSubModule:GetOtherSubModule("CaseInspectModule")
    if nil ~= CaseInspectModule then
      CaseInspectModule:UnregisterCaseInspectResultBroadcast(self.DelegateHandle_CaseInspectFinish)
      self.DelegateHandle_CaseInspectFinish = nil
    end
  end
end

return lt_Common_TaskSystem_Action_CaseInspectResult
