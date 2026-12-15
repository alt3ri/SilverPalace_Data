local lt_Common_TaskSystem_Action_WaitForTrackGameplayEnd = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_WaitForTrackGameplayEnd:OnConstruct_CallFromBase(ActionConfig, ...)
  self.StateChangeHandle = nil
end

function lt_Common_TaskSystem_Action_WaitForTrackGameplayEnd:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_WaitForTrackGameplayEnd:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_WaitForTrackGameplayEnd:OnUnInitialize_CallFromBase()
  if self.StateChangeHandle then
    local TrackableGameplayModule = _SP.ModuleManager:GetSubModule("TrackableGameplay")
    if nil ~= TrackableGameplayModule then
      TrackableGameplayModule:UnregisterStateChanged(self.StateChangeHandle)
    end
    self.StateChangeHandle = nil
  end
end

function lt_Common_TaskSystem_Action_WaitForTrackGameplayEnd:StartAction_CallFromBase(...)
  local TrackableGameplayModule = _SP.ModuleManager:GetSubModule("TrackableGameplay")
  if nil ~= TrackableGameplayModule then
    self.StateChangeHandle = TrackableGameplayModule:RegisterStateChanged(self, self.OnTrackGameplayEnd)
  else
    _SP.Logger.LogWarn("lt_Common_TaskSystem_Action_WaitForTrackGameplayEnd:StartAction_CallFromBase, invalid trackable gameplay module")
    self:OnActionEnd_Base()
  end
end

function lt_Common_TaskSystem_Action_WaitForTrackGameplayEnd:OnTrackGameplayEnd(NewState)
  local ETrackGameplayState = _SP.DataManager.DataEnumTypeConfig.ETrackGameplayState
  if NewState == ETrackGameplayState.Success then
    local TrackableGameplayModule = _SP.ModuleManager:GetSubModule("TrackableGameplay")
    if nil ~= TrackableGameplayModule then
      TrackableGameplayModule:UnregisterStateChanged(self.StateChangeHandle)
      self.StateChangeHandle = nil
    end
    self:OnActionEnd_Base()
  end
end

return lt_Common_TaskSystem_Action_WaitForTrackGameplayEnd
