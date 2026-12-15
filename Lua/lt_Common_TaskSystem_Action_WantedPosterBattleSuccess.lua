local lt_Common_TaskSystem_Action_WantedPosterBattleSuccess = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_WantedPosterBattleSuccess:OnConstruct_CallFromBase(ActionConfig)
  self:LevelActionLog("lt_Common_TaskSystem_Action_WantedPosterBattleSuccess:OnConstruct_CallFromBase")
end

function lt_Common_TaskSystem_Action_WantedPosterBattleSuccess:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_WantedPosterBattleSuccess:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_WantedPosterBattleSuccess:StartAction_CallFromBase(...)
  local WantedPosterGameplay = self.ParentSubModule:GetOtherSubModule("WantedPosterGameplay")
  if nil == WantedPosterGameplay then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_WantedPosterBattleSuccess:StartAction_CallFromBase, WantedPosterGameplay is nil")
    return
  end
  self.BindBattleSucc = WantedPosterGameplay:RegisterStepBattleSuccessEvent(self, self.OnBattleSuccess)
end

function lt_Common_TaskSystem_Action_WantedPosterBattleSuccess:OnBattleSuccess()
  _SP.Logger.LogWithGFrameNumber("lt_Common_TaskSystem_Action_WantedPosterBattleSuccess:OnBattleSuccess")
  self:OnActionEnd_Base()
end

function lt_Common_TaskSystem_Action_WantedPosterBattleSuccess:OnUnInitialize_CallFromBase()
  if self.BindBattleSucc then
    local WantedPosterGameplay = self.ParentSubModule:GetOtherSubModule("WantedPosterGameplay")
    if nil == WantedPosterGameplay then
      self:LevelActionLogWarn("lt_Common_TaskSystem_Action_WantedPosterBattleSuccess:OnUnInitialize_CallFromBase, WantedPosterGameplay is nil")
      return
    end
    WantedPosterGameplay:UnRegisterStepBattleSuccessEvent(self.BindBattleSucc)
  end
end

return lt_Common_TaskSystem_Action_WantedPosterBattleSuccess
