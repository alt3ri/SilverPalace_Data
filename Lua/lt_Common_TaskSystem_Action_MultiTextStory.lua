local lt_Common_TaskSystem_Action_MultiTextStory = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_MultiTextStory:OnConstruct_CallFromBase(ActionConfig)
  self.GameplaySystemDispatcher = nil
  self.DispatchFinishBindID = nil
  if not ActionConfig then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_MultiTextStory:OnConstruct_CallFromBase ActionConfig is nil")
    self.MultiTextIDList = ""
    self.MultiTextTimeList = ""
    self.FadeType = 1
    return
  end
  self:LevelActionLog("lt_Common_TaskSystem_Action_MultiTextStory:OnConstruct_CallFromBase client_param1 : %s ", tostring(ActionConfig.client_param1))
  self:LevelActionLog("lt_Common_TaskSystem_Action_MultiTextStory:OnConstruct_CallFromBase client_param2 : %s ", tostring(ActionConfig.client_param2))
  self:LevelActionLog("lt_Common_TaskSystem_Action_MultiTextStory:OnConstruct_CallFromBase client_param3 : %s ", tostring(ActionConfig.client_param3))
  self.MultiTextIDList = ActionConfig.client_param1 or ""
  self.MultiTextTimeList = ActionConfig.client_param2 or ""
  self.FadeType = tonumber(ActionConfig.client_param3) or 1
  if self.MultiTextIDList == "" then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_MultiTextStory:OnConstruct_CallFromBase Error client_param1")
  end
  if "" == self.MultiTextTimeList then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_MultiTextStory:OnConstruct_CallFromBase Error client_param2")
  end
end

function lt_Common_TaskSystem_Action_MultiTextStory:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_MultiTextStory:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_MultiTextStory:StartAction_CallFromBase(...)
  self:LevelActionLog("lt_Common_TaskSystem_Action_MultiTextStory:StartAction_CallFromBase MultiTextIDList : %s MultiTextTimeList : %s FadeType : %s", tostring(self.MultiTextIDList), tostring(self.MultiTextTimeList), tostring(self.FadeType))
  local GameplaySystemDispatcher = self.ParentSubModule.MainModule:GetSubModule("GameplaySystemDispatcher")
  if GameplaySystemDispatcher then
    self.GameplaySystemDispatcher = GameplaySystemDispatcher
    self.DispatchFinishBindID = GameplaySystemDispatcher:RegisterSystemDeActiveFinishDelegate(self, self.OnSystemDispatchFinish)
    if not self.DispatchFinishBindID then
      self:LevelActionLogWarn("lt_Common_TaskSystem_Action_MultiTextStory:StartAction_CallFromBase RegisterSystemDeActiveFinishDelegate failed")
      self:OnActionEnd_Base()
      return
    end
    self:LevelActionLog("lt_Common_TaskSystem_Action_MultiTextStory:StartAction_CallFromBase RegisterSystemDeActiveFinishDelegate BindID : %s", tostring(self.DispatchFinishBindID))
    self:StopCurrentFScenario()
    GameplaySystemDispatcher:PushRequest(_SP.SystemFunctionController.Config.SystemFunctionType.MultiTextStory, {
      MultiTextIDList = self.MultiTextIDList,
      MultiTextTimeList = self.MultiTextTimeList,
      FadeType = self.FadeType
    })
    GameplaySystemDispatcher:Start()
    self:LevelActionLog("lt_Common_TaskSystem_Action_MultiTextStory:StartAction_CallFromBase PushRequest")
  else
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_MultiTextStory:StartAction_CallFromBase GameplaySystemDispatcher is nil")
    self:OnActionEnd_Base()
  end
end

function lt_Common_TaskSystem_Action_MultiTextStory:StopCurrentFScenario()
  local ScenarioModule = self.ParentSubModule:GetOtherSubModule("ScenarioModule")
  if not ScenarioModule then
    self:LevelActionLog("lt_Common_TaskSystem_Action_MultiTextStory:StopCurrentFScenario ScenarioModule is nil")
    return
  end
  local ScenarioSys = ScenarioModule:GetSubModuleSystem("ScenarioSys")
  if ScenarioSys and ScenarioSys.StopCurrentF then
    ScenarioSys:StopCurrentF()
    self:LevelActionLog("lt_Common_TaskSystem_Action_MultiTextStory:StopCurrentFScenario StopCurrentF")
  else
    self:LevelActionLog("lt_Common_TaskSystem_Action_MultiTextStory:StopCurrentFScenario ScenarioSys is nil")
  end
end

function lt_Common_TaskSystem_Action_MultiTextStory:OnSystemDispatchFinish(last_system_function_type, execute_params, deactive_finish_params)
  self:LevelActionLog("lt_Common_TaskSystem_Action_MultiTextStory:OnSystemDispatchFinish Enter last_system_function_type : %s", tostring(last_system_function_type))
  if last_system_function_type == _SP.SystemFunctionController.Config.SystemFunctionType.MultiTextStory then
    self:LevelActionLog("lt_Common_TaskSystem_Action_MultiTextStory:OnSystemDispatchFinish MultiTextStory finished")
    self:OnActionEnd_Base()
  end
end

function lt_Common_TaskSystem_Action_MultiTextStory:OnUnInitialize_CallFromBase()
  self:LevelActionLog("lt_Common_TaskSystem_Action_MultiTextStory:OnUnInitialize_CallFromBase Enter")
  if self.DispatchFinishBindID then
    self:LevelActionLog("lt_Common_TaskSystem_Action_MultiTextStory:OnUnInitialize_CallFromBase UnRegisterSystemDeActiveFinishDelegate BindID : %s", tostring(self.DispatchFinishBindID))
    if self.GameplaySystemDispatcher then
      self.GameplaySystemDispatcher:UnRegisterSystemDeActiveFinishDelegate(self.DispatchFinishBindID)
      self:LevelActionLog("lt_Common_TaskSystem_Action_MultiTextStory:OnUnInitialize_CallFromBase UnRegisterSystemDeActiveFinishDelegate Done")
    else
      self:LevelActionLogWarn("lt_Common_TaskSystem_Action_MultiTextStory:OnUnInitialize_CallFromBase GameplaySystemDispatcher is nil")
    end
    self.DispatchFinishBindID = nil
  else
    self:LevelActionLog("lt_Common_TaskSystem_Action_MultiTextStory:OnUnInitialize_CallFromBase DispatchFinishBindID is nil")
  end
  self.GameplaySystemDispatcher = nil
end

return lt_Common_TaskSystem_Action_MultiTextStory
