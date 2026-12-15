local lt_Common_TaskSystem_Action_StartTrackGameplay = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_StartTrackGameplay:OnConstruct_CallFromBase(ActionConfig, ...)
end

function lt_Common_TaskSystem_Action_StartTrackGameplay:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_StartTrackGameplay:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_StartTrackGameplay:StartAction_CallFromBase(...)
  local TrackableGameplayModule = _SP.ModuleManager:GetSubModule("TrackableGameplay")
  if nil ~= TrackableGameplayModule then
    TrackableGameplayModule:StartTrack()
  else
    _SP.Logger.LogWarn("lt_Common_TaskSystem_Action_StartTrackGameplay:StartAction_CallFromBase, invalid trackable gameplay module")
  end
  self:OnActionEnd_Base()
end

return lt_Common_TaskSystem_Action_StartTrackGameplay
