local lt_Common_TaskSystem_Action_WantedRewardOpen = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_WantedRewardOpen:OnConstruct_CallFromBase(ActionConfig)
  if ActionConfig.client_param1 == nil then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_WantedRewardOpen:OnConstruct_CallFromBase Error client_param1")
    return
  end
  self.TargetRewardType = math.floor(tonumber(ActionConfig.client_param1))
  self:LevelActionLog("lt_Common_TaskSystem_Action_WantedRewardOpen:OnConstruct_CallFromBase TargetRewardType : %s", tostring(self.TargetRewardType))
end

function lt_Common_TaskSystem_Action_WantedRewardOpen:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_WantedRewardOpen:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_WantedRewardOpen:StartAction_CallFromBase(...)
  local WantedUIDispatcher = self.ParentSubModule:GetOtherSubModule("WantedPosterUIDispatcher")
  if not WantedUIDispatcher then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_WantedRewardOpen:StartAction_CallFromBase, WantedUIDispatcher is nil")
    return
  end
  self.BindID = WantedUIDispatcher:RegisterRewardTypeOpen(self, self.OnRewardOpen)
end

function lt_Common_TaskSystem_Action_WantedRewardOpen:OnRewardOpen(RewardType)
  if RewardType ~= self.TargetRewardType then
    return
  end
  self:OnActionEnd_Base()
end

function lt_Common_TaskSystem_Action_WantedRewardOpen:OnUnInitialize_CallFromBase()
  if self.BindID then
    local WantedUIDispatcher = self.ParentSubModule:GetOtherSubModule("WantedPosterUIDispatcher")
    if WantedUIDispatcher then
      WantedUIDispatcher:UnRegisterRewardTypeOpen(self.BindID)
      self.BindID = nil
    end
  end
end

return lt_Common_TaskSystem_Action_WantedRewardOpen
