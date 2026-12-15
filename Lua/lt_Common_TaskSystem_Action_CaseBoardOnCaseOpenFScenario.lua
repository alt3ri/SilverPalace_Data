local lt_Common_TaskSystem_Action_CaseBoardOnCaseOpenFScenario = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_CaseBoardOnCaseOpenFScenario:OnConstruct_CallFromBase(ActionConfig)
  self.CaseID = ActionConfig.client_param1 and tonumber(ActionConfig.client_param1) or nil
  self.FScenarioID = ActionConfig.client_param2 and tonumber(ActionConfig.client_param2) or nil
  self.ScenarioModule = self.ParentSystem:GetOtherSubModule("ScenarioModule")
  if self.ScenarioModule then
    self.ScenarioSystem = self.ScenarioModule:GetSubModuleSystem("ScenarioSys")
  end
  self.CaseModule = self.ParentSystem:GetOtherSubModule("CaseModule")
  if self.CaseModule then
    self.OnCaseOpenDelegateId = self.CaseModule.Delegate_OnCaseOpen:Register(self, self.OnOpenCertainCase)
  end
  self:LevelActionLog("lt_Common_TaskSystem_Action_CaseBoardOnCaseOpenFScenario:OnConstruct_CallFromBase")
end

function lt_Common_TaskSystem_Action_CaseBoardOnCaseOpenFScenario:StartLoading_CallFromBase(...)
  self:LevelActionLog("lt_Common_TaskSystem_Action_CaseBoardOnCaseOpenFScenario:StartLoading_CallFromBase")
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_CaseBoardOnCaseOpenFScenario:StartCreating_CallFromBase(...)
  self:LevelActionLog("lt_Common_TaskSystem_Action_CaseBoardOnCaseOpenFScenario:StartCreating_CallFromBase")
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_CaseBoardOnCaseOpenFScenario:StartAction_CallFromBase(...)
  self:LevelActionLog("lt_Common_TaskSystem_Action_CaseBoardOnCaseOpenFScenario:StartAction_CallFromBase caseID = %s - %s", tostring(self.CaseID), tostring(self.CaseType))
  if self.CaseID == nil then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_CaseBoardOnCaseOpenFScenario:StartAction_CallFromBase self.CaseID == 0")
    self:OnActionEnd_Base()
    return
  end
  if nil == self.FScenarioID then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_CaseBoardOnCaseOpenFScenario:StartAction_CallFromBase self.FScenarioID == 0")
    self:OnActionEnd_Base()
    return
  end
  if nil == self.ScenarioSystem then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_CaseBoardOnCaseOpenFScenario:StartAction_CallFromBase self.ScenarioSystem is nil")
    self:OnActionEnd_Base()
    return
  end
  if nil == self.OnCaseOpenDelegateId then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_CaseBoardOnCaseOpenFScenario:StartAction_CallFromBase self.OnCaseOpenDelegateId == nil")
    self:OnActionEnd_Base()
    return
  end
  self:LevelActionLog("lt_Common_TaskSystem_Action_CaseBoardOnCaseOpenFScenario:StartAction_CallFromBase caseID = %s FScenarioID %s", tostring(self.CaseID), tostring(self.FScenarioID))
end

function lt_Common_TaskSystem_Action_CaseBoardOnCaseOpenFScenario:OnUnInitialize_CallFromBase()
  if self.OnCaseOpenDelegateId then
    self.CaseModule.Delegate_OnCaseOpen:UnRegister(self.OnCaseOpenDelegateId)
    self.OnCaseOpenDelegateId = nil
  end
end

function lt_Common_TaskSystem_Action_CaseBoardOnCaseOpenFScenario:OnOpenCertainCase(CaseID)
  if CaseID == self.CaseID then
    self:LevelActionLog("lt_Common_TaskSystem_Action_CaseBoardOnCaseOpenFScenario:OnOpenCertainCase")
    self:PlayFScenario()
    self:OnActionEnd_Base()
  end
end

function lt_Common_TaskSystem_Action_CaseBoardOnCaseOpenFScenario:PlayFScenario()
  if self.ScenarioSystem == nil then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_CaseBoardOnCaseOpenFScenario:PlayFScenario self.ScenarioSystem is nil")
    return
  end
  local PlayerParams = self.ScenarioSystem:GetPlayerParams()
  PlayerParams.ScenarioInstanceIDs = {
    self.FScenarioID
  }
  PlayerParams.PlayReason = "lt_Common_TaskSystem_Action_CaseBoardOnCaseOpenFScenario:PlayFScenario"
  self.ScenarioSystem:ControllerPlay(PlayerParams)
end

return lt_Common_TaskSystem_Action_CaseBoardOnCaseOpenFScenario
