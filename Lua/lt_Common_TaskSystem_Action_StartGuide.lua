local lt_Common_TaskSystem_Action_StartGuide = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_StartGuide:OnConstruct_CallFromBase(ActionConfig)
  self:LevelActionLog("lt_Common_TaskSystem_Action_StartGuide:OnConstruct_CallFromBase client_param1 : %s ", tostring(ActionConfig.client_param1))
  if ActionConfig.client_param1 == nil then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_StartGuide:OnConstruct_CallFromBase Error client_param1")
    return
  end
  local Param1 = ActionConfig.client_param1
  self.GuideList = {}
  if type(Param1) == "string" then
    local Param1Tbl = _SP.SPUtil.split(Param1, ",")
    for i, v in ipairs(Param1Tbl) do
      if nil ~= tonumber(v) then
        table.insert(self.GuideList, {
          ID = tonumber(v),
          bHaveFinished = false
        })
      end
    end
  end
  if 0 == #self.GuideList then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_PlayScenarioList:OnConstruct_CallFromBase Error ScenarioList")
    return
  end
end

function lt_Common_TaskSystem_Action_StartGuide:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_StartGuide:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_StartGuide:StartAction_CallFromBase(...)
  local GuideModule = self.ParentSystem:GetOtherSubModule("Guide")
  if nil == GuideModule then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_StartGuide:StartAction_CallFromBase GuideModule is nil")
    self:OnActionEnd_Base()
    return
  end
  self.BindID_GuideStopDelegate = GuideModule:RegisterGuideGroupStopDelegate(self, self.OnGuideStop)
  local IsAnyStartSuccess = false
  for i = 1, #self.GuideList do
    local GuideID = self.GuideList[i].ID
    if GuideModule:IsGuiding(GuideID) or GuideModule:IsWaiting(GuideID) then
      self:LevelActionLogWarn("lt_Common_TaskSystem_Action_StartGuide:StartAction_CallFromBase GuideID : %s is Guiding or Waiting", tostring(GuideID))
      IsAnyStartSuccess = true
    else
      self:LevelActionLog("s_Common_TS_TaskInfoSystem lt_Common_TaskSystem_Action_StartGuide:StartAction_CallFromBase GuideID : %s", tostring(GuideID))
      local bResult = GuideModule:StartGuide(GuideID)
      if false == bResult then
        self:LevelActionLogWarn("lt_Common_TaskSystem_Action_StartGuide:StartAction_CallFromBase GuideID : %s StartGuide failed", tostring(GuideID))
      else
        IsAnyStartSuccess = true
      end
    end
  end
  if not IsAnyStartSuccess then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_StartGuide:StartAction_CallFromBase All Failed")
    self:OnActionEnd_Base()
  end
end

function lt_Common_TaskSystem_Action_StartGuide:OnActionEnd_CallFromBase(...)
  local GuideModule = self.ParentSystem:GetOtherSubModule("Guide")
  if nil == GuideModule then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_StartGuide:OnActionEnd_CallFromBase GuideModule is nil")
    return
  end
  if self.BindID_GuideStopDelegate then
    GuideModule:UnRegisterGuideGroupStopDelegate(self.BindID_GuideStopDelegate)
  end
  self.BindID_GuideStopDelegate = nil
end

function lt_Common_TaskSystem_Action_StartGuide:OnUnInitialize_CallFromBase(...)
  local GuideModule = self.ParentSystem:GetOtherSubModule("Guide")
  if nil == GuideModule then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_StartGuide:OnUnInitialize_CallFromBase GuideModule is nil")
    return
  end
  if self.BindID_GuideStopDelegate then
    GuideModule:UnRegisterGuideGroupStopDelegate(self.BindID_GuideStopDelegate)
  end
  self.BindID_GuideStopDelegate = nil
end

function lt_Common_TaskSystem_Action_StartGuide:OnGuideStop(GuideID, Reason, ReasonParam)
  local GuideModule = self.ParentSystem:GetOtherSubModule("Guide")
  if nil == GuideModule then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_StartGuide:OnGuideStop GuideModule is nil")
    return
  end
  self:LevelActionLog("s_Common_TS_TaskInfoSystem lt_Common_TaskSystem_Action_StartGuide:OnGuideStop GuideID : %s , Reason : %s , ReasonParam : %s", tostring(GuideID), tostring(Reason), tostring(ReasonParam))
  for i = 1, #self.GuideList do
    if self.GuideList[i].ID == GuideID then
      self.GuideList[i].bHaveFinished = true
      self:LevelActionLog("s_Common_TS_TaskInfoSystem lt_Common_TaskSystem_Action_StartGuide:OnGuideStop GuideID : %s", tostring(GuideID))
      break
    end
  end
  local bAllFinished = true
  for i = 1, #self.GuideList do
    if self.GuideList[i].bHaveFinished == false then
      self:LevelActionLog("s_Common_TS_TaskInfoSystem lt_Common_TaskSystem_Action_StartGuide:OnGuideStop GuideID : %s Not Finished", tostring(self.GuideList[i].ID))
      bAllFinished = false
      break
    end
  end
  if true == bAllFinished then
    self:LevelActionLog("s_Common_TS_TaskInfoSystem lt_Common_TaskSystem_Action_StartGuide:OnGuideStop All GuideID Finished")
    self:OnActionEnd_Base()
  end
end

return lt_Common_TaskSystem_Action_StartGuide
