local lt_Common_TaskSystem_Action_StartGraphicGuide = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_StartGraphicGuide:OnConstruct_CallFromBase(ActionConfig)
  self:LevelActionLog("lt_Common_TaskSystem_Action_StartGraphicGuide:OnConstruct_CallFromBase client_param1 : %s ", tostring(ActionConfig.client_param1))
  if ActionConfig.client_param1 == nil then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_StartGraphicGuide:OnConstruct_CallFromBase Error client_param1")
  end
  self.TargetGuideID = math.floor(tonumber(ActionConfig.client_param1))
end

function lt_Common_TaskSystem_Action_StartGraphicGuide:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_StartGraphicGuide:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_StartGraphicGuide:StartAction_CallFromBase(...)
  self:LevelActionLog("lt_Common_TaskSystem_Action_StartGraphicGuide:StartAction_CallFromBase GuideID : %s", tostring(self.TargetGuideID))
  local GameplaySystemDispatcher = self.ParentSubModule.MainModule:GetSubModule("GameplaySystemDispatcher")
  if GameplaySystemDispatcher then
    GameplaySystemDispatcher:PushRequest(_SP.SystemFunctionController.Config.SystemFunctionType.GuideTipsUI, {
      GuideID = self.TargetGuideID
    })
    GameplaySystemDispatcher:Start()
  end
  self:OnActionEnd_Base()
end

function lt_Common_TaskSystem_Action_StartGraphicGuide:OnNewGuidePlayOver()
  self:LevelActionLog("lt_Common_TaskSystem_Action_StartGraphicGuide:OnNewGuidePlayOver GuideID : %s", tostring(self.TargetGuideID))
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

function lt_Common_TaskSystem_Action_StartGraphicGuide:OnUnInitialize_CallFromBase()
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

return lt_Common_TaskSystem_Action_StartGraphicGuide
