local lt_Common_TaskSystem_Action_OpenBookUI = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_OpenBookUI:OnConstruct_CallFromBase(ActionConfig)
  if not ActionConfig then
    self:LevelActionLog("LA - OpenBookUI:OnConstruct ActionConfig is nil")
    return
  end
  if ActionConfig.client_param1 == nil or ActionConfig.client_param1 == "" then
    self:LevelActionLogWarn("LA - OpenBookUI:OnConstruct ActionConfig client_param1 is nil")
    return
  end
  self.BookUIID = tonumber(ActionConfig.client_param1)
  self:LevelActionLog("LA - OpenBookUI:OnConstruct BookUIID : %d", self.BookUIID)
end

function lt_Common_TaskSystem_Action_OpenBookUI:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_OpenBookUI:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_OpenBookUI:StartAction_CallFromBase()
  self:LevelActionLog("LA - OpenBookUI:StartAction")
  local GameSystemDisp = self.ParentSystem:GetOtherSubModule("GameplaySystemDispatcher")
  if nil == GameSystemDisp then
    self:LevelActionLogWarn("LA - OpenBookUI:StartAction GameplaySystemDispatcher is nil")
    self:OnActionEnd_Base()
    return
  end
  self.GameplaySystemDispatcher = GameSystemDisp
  self.DispatchFinishBindID = GameSystemDisp:RegisterSystemDeActiveFinishDelegate(self, self.OnSystemDispatchFinish)
  GameSystemDisp:PushRequest(_SP.SystemFunctionController.Config.SystemFunctionType.BookCollectionContentUI, {
    BookUIID = self.BookUIID
  })
  self:LevelActionLog("LA - OpenBookUI:PushRequest BookUIID : %d", self.BookUIID)
end

function lt_Common_TaskSystem_Action_OpenBookUI:OnSystemDispatchFinish(last_system_function_type, execute_params, deactive_finish_params)
  self:LevelActionLog("LA - OpenBookUI:OnSystemDispatchFinish Enter")
  if last_system_function_type == _SP.SystemFunctionController.Config.SystemFunctionType.BookCollectionContentUI then
    self:LevelActionLog("LA - OpenBookUI:OnSystemDispatchFinish BookCollectionContentUI finished")
    self:OnActionEnd_Base()
  end
end

function lt_Common_TaskSystem_Action_OpenBookUI:OnUnInitialize_CallFromBase()
  self:LevelActionLog("LA - OpenBookUI:OnUnInitialize_CallFromBase Enter")
  if self.DispatchFinishBindID then
    if self.GameplaySystemDispatcher then
      self.GameplaySystemDispatcher:UnRegisterSystemDeActiveFinishDelegate(self.DispatchFinishBindID)
    end
    self.DispatchFinishBindID = nil
  end
  self.GameplaySystemDispatcher = nil
end

return lt_Common_TaskSystem_Action_OpenBookUI
