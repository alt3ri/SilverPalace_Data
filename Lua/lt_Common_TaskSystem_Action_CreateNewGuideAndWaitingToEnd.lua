local lt_Common_TaskSystem_Action_CreateNewGuideAndWaitingToEnd = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_CreateNewGuideAndWaitingToEnd:OnConstruct_CallFromBase(ActionConfig)
  self:LevelActionLog("lt_Common_TaskSystem_Action_CreateNewGuideAndWaitingToEnd:OnConstruct_CallFromBase client_param1 : %s ", tostring(ActionConfig.client_param1))
  if ActionConfig.client_param1 == nil then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_CreateNewGuideAndWaitingToEnd:OnConstruct_CallFromBase Error client_param1")
  end
  self.TargetGuideID = math.floor(tonumber(ActionConfig.client_param1))
end

function lt_Common_TaskSystem_Action_CreateNewGuideAndWaitingToEnd:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_CreateNewGuideAndWaitingToEnd:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_CreateNewGuideAndWaitingToEnd:StartAction_CallFromBase(...)
  self:LevelActionLog("lt_Common_TaskSystem_Action_CreateNewGuideAndWaitingToEnd:StartAction_CallFromBase GuideID : %s", tostring(self.TargetGuideID))
  local GuideModule = self.ParentSubModule:GetOtherSubModule("GuideModule")
  if nil ~= GuideModule then
    GuideModule:OpenGuideWidget(self.TargetGuideID)
    local System = GuideModule:GetSubModuleSystem("GuideData")
    if nil ~= System then
      self.Handle_WidgetClose = System.OnWidgetCloseEvent:Register(self, self.OnNewGuidePlayOver)
    end
  end
end

function lt_Common_TaskSystem_Action_CreateNewGuideAndWaitingToEnd:OnNewGuidePlayOver()
  self:LevelActionLog("lt_Common_TaskSystem_Action_CreateNewGuideAndWaitingToEnd:OnNewGuidePlayOver GuideID : %s", tostring(self.TargetGuideID))
  self:OnActionEnd_Base()
  if self.Handle_WidgetClose ~= nil then
    local GuideModule = self.ParentSubModule:GetOtherSubModule("GuideModule")
    if nil ~= GuideModule then
      local System = GuideModule:GetSubModuleSystem("GuideData")
      if nil ~= System then
        System.OnWidgetCloseEvent:UnRegister(self.Handle_WidgetClose)
        self.Handle_WidgetClose = nil
      end
    end
  end
end

function lt_Common_TaskSystem_Action_CreateNewGuideAndWaitingToEnd:OnUnInitialize_CallFromBase()
  if self.Handle_WidgetClose ~= nil then
    local GuideModule = self.ParentSubModule:GetOtherSubModule("GuideModule")
    if nil ~= GuideModule then
      local System = GuideModule:GetSubModuleSystem("GuideData")
      if nil ~= System then
        System.OnWidgetCloseEvent:UnRegister(self.Handle_WidgetClose)
        self.Handle_WidgetClose = nil
      end
    end
  end
end

return lt_Common_TaskSystem_Action_CreateNewGuideAndWaitingToEnd
