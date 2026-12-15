local lt_Common_TaskSystem_Action_CameraAction = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_CameraAction:OnConstruct_CallFromBase(ActionConfig)
  if not ActionConfig then
    self:LevelActionLog("lt_Common_TaskSystem_Action_CameraAction:OnConstruct_CallFromBase ActionConfig is nil")
    return
  end
  if ActionConfig.client_param1 == nil or ActionConfig.client_param1 == "" then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_CameraAction:OnConstruct_CallFromBase ActionConfig client_param1 is nil")
    return
  end
  self.TableConfigID = tonumber(ActionConfig.client_param1) or -1
  self:LevelActionLog("lt_Common_TaskSystem_Action_CameraAction:OnConstruct_CallFromBase TableConfigID : %d", self.TableConfigID)
end

function lt_Common_TaskSystem_Action_CameraAction:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_CameraAction:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_CameraAction:StartAction_CallFromBase()
  self.CameraActionInstanceModule = self.ParentSystem:GetOtherSubModule("CameraActionInstanceSubModule")
  if not self.CameraActionInstanceModule then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_CameraAction:StartAction_CallFromBase CameraActionInstanceModule is nil")
    self:OnActionEnd_Base()
    return
  end
  self:LevelActionLog("lt_Common_TaskSystem_Action_CameraAction:StartAction_CallFromBase Start")
  self.RegisterCameraActionEndDelegateID = self.CameraActionInstanceModule:RegisterCameraActionEndDelegate(self, self.OnCameraActionInstanceEnd)
  self.CameraActionInstanceModule:BindCameraTaskLevelActionLogMsgDelegate(self, self.OnCameraActionInstanceLogMsg)
  self.CameraActionInstanceModule:BindCameraTaskLevelActionLogWarnDelegate(self, self.OnCameraActionInstanceLogWarn)
  self.CameraActionInstanceModule:StartCameraActionInstance(self.TableConfigID)
end

function lt_Common_TaskSystem_Action_CameraAction:OnActionEnd_CallFromBase()
  self:LevelActionLog("lt_Common_TaskSystem_Action_CameraAction:OnActionEnd_CallFromBase End")
  if self.CameraActionInstanceModule then
    self.CameraActionInstanceModule:StopCameraActionInstance()
    if self.RegisterCameraActionEndDelegateID then
      self.CameraActionInstanceModule:UnRegisterCameraActionEndDelegate(self.RegisterCameraActionEndDelegateID)
      self.RegisterCameraActionEndDelegateID = nil
    end
    self.CameraActionInstanceModule:UnBindCameraTaskLevelActionLogMsgDelegate()
    self.CameraActionInstanceModule:UnBindCameraTaskLevelActionLogWarnDelegate()
    self:LevelActionLog("lt_Common_TaskSystem_Action_CameraAction:OnActionEnd_CallFromBase UnBindCameraTaskLevelActionLogMsgDelegate UnBindCameraTaskLevelActionLogWarnDelegate")
  end
end

function lt_Common_TaskSystem_Action_CameraAction:OnUnInitialize_CallFromBase()
end

function lt_Common_TaskSystem_Action_CameraAction:OnCameraActionInstanceEnd()
  self:OnActionEnd_Base()
end

function lt_Common_TaskSystem_Action_CameraAction:OnCameraActionInstanceLogMsg(Message)
  self:LevelActionLog("CameraActionInstance LogMsg : %s", Message)
end

function lt_Common_TaskSystem_Action_CameraAction:OnCameraActionInstanceLogWarn(Message)
  self:LevelActionLogWarn("CameraActionInstance WarnMsg : %s", Message)
end

return lt_Common_TaskSystem_Action_CameraAction
