local lt_Common_TaskSystem_Action_CaseBoard = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_CaseBoard:OnConstruct_CallFromBase(ActionConfig)
  self.CaseType = tonumber(ActionConfig.client_param1 or 0)
  self.CaseID = tonumber(ActionConfig.client_param2 or 0)
  self:LevelActionLog("lt_Common_TaskSystem_Action_CaseBoard:OnConstruct_CallFromBase")
end

function lt_Common_TaskSystem_Action_CaseBoard:StartLoading_CallFromBase(...)
  self:LevelActionLog("lt_Common_TaskSystem_Action_CaseBoard:StartLoading_CallFromBase")
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_CaseBoard:StartCreating_CallFromBase(...)
  self:LevelActionLog("lt_Common_TaskSystem_Action_CaseBoard:StartCreating_CallFromBase")
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_CaseBoard:StartAction_CallFromBase(...)
  self:LevelActionLog("lt_Common_TaskSystem_Action_CaseBoard:StartAction_CallFromBase caseID = %s - %s", tostring(self.CaseID), tostring(self.CaseType))
  self:OpenCaseBoardBySystemFunctionGroup()
  self:OnActionEnd_Base()
end

function lt_Common_TaskSystem_Action_CaseBoard:OnUnInitialize_CallFromBase()
  if self.DispatchFinishBindID then
    if self.GameplaySystemDispatcherSubModule then
      self.GameplaySystemDispatcherSubModule:UnRegisterSystemActiveFinishDelegate(self.DispatchFinishBindID)
    end
    self.DispatchFinishBindID = nil
  end
end

function lt_Common_TaskSystem_Action_CaseBoard:OpenCaseBoardBySystemFunctionGroup()
  if 0 ~= self.CaseID and 0 ~= self.CaseType then
    if _SP.SystemFunctionController:IsGroupActive("CaseBoard") then
      _SP.SystemFunctionController:SwitchMutexGroup("ClueBoard", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "ClueBoard", {
        CaseID = self.CaseID,
        CaseType = self.CaseType
      }, false)
    elseif _SP.SystemFunctionController:IsGroupActive("ClueBoard") then
      local ClueBoardNew = self.ParentSystem:GetOtherSubModule("CaseUIModule")
      if ClueBoardNew and ClueBoardNew:GetCurrentCaseID() ~= self.CaseID then
        ClueBoardNew:MarkLevelActionPendingOpenCaseID(self.CaseID)
      end
    else
      _SP.SystemFunctionController:SwitchMutexGroup("ClueBoard", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic, "ClueBoard", {
        CaseID = self.CaseID,
        CaseType = self.CaseType
      }, false)
    end
  else
    _SP.SystemFunctionController:SwitchGroupBySystemLogic("CaseBoard")
  end
end

function lt_Common_TaskSystem_Action_CaseBoard:OpenCaseBoardByGameplay()
  if 0 ~= self.CaseID and 0 ~= self.CaseType then
    self.DispatchFinishBindID = self.GameplaySystemDispatcherSubModule:RegisterSystemActiveFinishDelegate(self, self.OnSystemDispatchFinish)
    self.GameplaySystemDispatcherSubModule:PushRequest(_SP.SystemFunctionController.Config.SystemFunctionType.ClueBoard, {
      CaseID = self.CaseID,
      CaseType = self.CaseType
    })
  else
    self:OnActionEnd_Base()
  end
  self:LevelActionLog("lt_Common_TaskSystem_Action_CaseBoard:OpenCaseBoardByGameplay caseID = %s - %s", tostring(self.CaseID), tostring(self.CaseType))
end

function lt_Common_TaskSystem_Action_CaseBoard:OnSystemDispatchFinish(last_system_function_type, execute_params, deactive_finish_params)
  self:LevelActionLog("lt_Common_TaskSystem_Action_CaseBoard OnSystemDispatchFinish")
  if last_system_function_type == _SP.SystemFunctionController.Config.SystemFunctionType.CaseBoard or last_system_function_type == _SP.SystemFunctionController.Config.SystemFunctionType.ClueBoard then
    self:LevelActionLog("lt_Common_TaskSystem_Action_CaseBoard OnSystemDispatchFinish finished")
    self:OnActionEnd_Base()
  end
end

return lt_Common_TaskSystem_Action_CaseBoard
