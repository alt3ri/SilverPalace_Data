local lt_Common_TaskSystem_Action_WantedAdventureStart = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_WantedAdventureStart:OnConstruct_CallFromBase(ActionConfig)
  self:LevelActionLog("lt_Common_TaskSystem_Action_WantedAdventureStart:OnConstruct_CallFromBase")
end

function lt_Common_TaskSystem_Action_WantedAdventureStart:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_WantedAdventureStart:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_WantedAdventureStart:StartAction_CallFromBase(...)
  local AdventureModule = self.ParentSubModule:GetOtherSubModule("Adventure")
  if nil == AdventureModule then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_WantedAdventureStart:StartAction_CallFromBase, WantedPosterGameplay is nil")
    return
  end
  self.BindID = AdventureModule:RegisterAdventureStartDelegate(self, self.OnAdventureStart)
end

function lt_Common_TaskSystem_Action_WantedAdventureStart:OnAdventureStart()
  self:OnActionEnd_Base()
end

function lt_Common_TaskSystem_Action_WantedAdventureStart:OnUnInitialize_CallFromBase()
  if self.BindID then
    local AdventureModule = self.ParentSubModule:GetOtherSubModule("Adventure")
    if nil == AdventureModule then
      self:LevelActionLogWarn("lt_Common_TaskSystem_Action_WantedAdventureStart:OnUnInitialize_CallFromBase, WantedPosterGameplay is nil")
      return
    end
    AdventureModule:UnRegisterAdventureStartDelegate(self.BindID)
  end
end

return lt_Common_TaskSystem_Action_WantedAdventureStart
