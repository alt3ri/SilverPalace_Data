local lt_Common_TaskSystem_Action_StartCheckListGuide = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_StartCheckListGuide:OnConstruct_CallFromBase(ActionConfig)
  self:LevelActionLog("lt_Common_TaskSystem_Action_StartCheckListGuide:OnConstruct_CallFromBase client_param1 : %s ", tostring(ActionConfig.client_param1))
  if ActionConfig.client_param1 == nil then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_StartCheckListGuide:OnConstruct_CallFromBase Error client_param1")
    return
  end
  self.GuideID = math.floor(tonumber(ActionConfig.client_param1))
  self.GuideModule = self.ParentSystem:GetOtherSubModule("GuideCheckList")
  if nil == self.GuideModule then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_StartCheckListGuide:StartLoading_CallFromBase GuideModule is nil")
  end
end

function lt_Common_TaskSystem_Action_StartCheckListGuide:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_StartCheckListGuide:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_StartCheckListGuide:StartAction_CallFromBase(...)
  self:LevelActionLog("lt_Common_TaskSystem_Action_StartCheckListGuide:StartAction_CallFromBase GuideID : %s", tostring(self.GuideID))
  if self.GuideModule ~= nil then
    self.BindID_GuideStopDelegate = self.GuideModule:RegisterGuideEndDelegate(self, self.OnGuideStop)
    self.GuideModule:StartGuide(self.GuideID)
  else
    self:LevelActionLog("lt_Common_TaskSystem_Action_StartCheckListGuide:Error GuideID : %s", tostring(self.GuideID))
    self:OnActionEnd_Base()
  end
end

function lt_Common_TaskSystem_Action_StartCheckListGuide:OnGuideStop(GuideID)
  self:LevelActionLog("lt_Common_TaskSystem_Action_StartCheckListGuide:OnGuideStop %s - %s", tostring(GuideID), tostring(self.GuideID))
  if self.GuideID == GuideID then
    self:LevelActionLog("lt_Common_TaskSystem_Action_StartCheckListGuide:OnGuideStop")
    if self.GuideModule ~= nil then
      self.GuideModule:UnRegisterGuideEndDelegate(self.BindID_GuideStopDelegate)
      self.BindID_GuideStopDelegate = nil
    end
    self:OnActionEnd_Base()
  end
end

function lt_Common_TaskSystem_Action_StartCheckListGuide:OnUnInitialize_CallFromBase()
  self:LevelActionLog("lt_Common_TaskSystem_Action_StartCheckListGuide:OnUnInitialize")
  if self.BindID_GuideStopDelegate ~= nil and nil ~= self.GuideModule then
    self.GuideModule:UnRegisterGuideEndDelegate(self.BindID_GuideStopDelegate)
    self.BindID_GuideStopDelegate = nil
  end
end

return lt_Common_TaskSystem_Action_StartCheckListGuide
