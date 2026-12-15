local lt_Common_TaskSystem_Action_WaitCameraActionToTravel = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_WaitCameraActionToTravel:OnConstruct_CallFromBase(ActionConfig)
  if nil == ActionConfig then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_WaitCameraActionToTravel:OnConstruct_CallFromBase ActionConfig is nil")
    return
  end
  self.ConfigID = tonumber(ActionConfig.client_param1)
  self.MapID = tonumber(ActionConfig.client_param2)
  self.WaitSec = tonumber(ActionConfig.client_param3)
end

function lt_Common_TaskSystem_Action_WaitCameraActionToTravel:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_WaitCameraActionToTravel:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_WaitCameraActionToTravel:StartAction_CallFromBase()
  _SP.Logger.LogWithGFrameNumber("lt_Common_TaskSystem_Action_WaitCameraActionToTravel:StartAction_CallFromBase ConfigID: %s, MapID: %s, WaitSec: %s", tostring(self.ConfigID), tostring(self.MapID), tostring(self.WaitSec))
  if self.ConfigID == nil or self.MapID == nil or self.WaitSec == nil then
    _SP.Logger.LogError("lt_Common_TaskSystem_Action_WaitCameraActionToTravel:StartAction_CallFromBase invalid parameters, ConfigID: %s, MapID: %s, WaitSec: %s", tostring(self.ConfigID), tostring(self.MapID), tostring(self.WaitSec))
  end
  local CameraActionInstanceModule = self.ParentSubModule:GetOtherSubModule("CameraActionInstanceSubModule")
  if nil == CameraActionInstanceModule then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_WaitCameraActionToTravel:StartAction_CallFromBase CameraActionInstanceModule is nil")
    self:OnActionEnd_Base()
    return
  end
  CameraActionInstanceModule:StartWaitCameraActionToTravel(self.ConfigID, self.MapID, self.WaitSec)
  self:OnActionEnd_Base()
end

return lt_Common_TaskSystem_Action_WaitCameraActionToTravel
