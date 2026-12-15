local lt_Common_TaskSystem_Action_WantedPosterBattleFailed = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_WantedPosterBattleFailed:OnConstruct_CallFromBase(ActionConfig)
  self:LevelActionLog("lt_Common_TaskSystem_Action_WantedPosterBattleFailed:OnConstruct_CallFromBase")
end

function lt_Common_TaskSystem_Action_WantedPosterBattleFailed:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_WantedPosterBattleFailed:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_WantedPosterBattleFailed:StartAction_CallFromBase(...)
  local WantedPosterGameplay = self.ParentSubModule:GetOtherSubModule("WantedPosterGameplay")
  if nil == WantedPosterGameplay then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_WantedPosterBattleFailed:StartAction_CallFromBase, WantedPosterGameplay is nil")
    return
  end
  self.BindID = WantedPosterGameplay:RegisterStepBattleFailedEvent(self, self.OnBattleFailed)
end

function lt_Common_TaskSystem_Action_WantedPosterBattleFailed:OnBattleFailed()
  _SP.Logger.LogWithGFrameNumber("lt_Common_TaskSystem_Action_WantedPosterBattleFailed:OnBattleFailed")
  self:OnActionEnd_Base()
end

function lt_Common_TaskSystem_Action_WantedPosterBattleFailed:OnUnInitialize_CallFromBase()
  if self.BindID then
    local WantedPosterGameplay = self.ParentSubModule:GetOtherSubModule("WantedPosterGameplay")
    if nil == WantedPosterGameplay then
      self:LevelActionLogWarn("lt_Common_TaskSystem_Action_WantedPosterBattleFailed:OnUnInitialize_CallFromBase, WantedPosterGameplay is nil")
      return
    end
    WantedPosterGameplay:UnRegisterStepBattleFailedEvent(self.BindID)
  end
end

return lt_Common_TaskSystem_Action_WantedPosterBattleFailed
