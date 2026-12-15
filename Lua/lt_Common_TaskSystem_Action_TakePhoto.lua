local lt_Common_TaskSystem_Action_TakePhoto = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_TakePhoto:OnConstruct_CallFromBase(ActionConfig)
  if not ActionConfig then
    self:LevelActionLog("lt_Common_TaskSystem_Action_TakePhoto:OnConstruct_CallFromBase ActionConfig is nil")
    return
  end
  if ActionConfig.client_param1 == nil or ActionConfig.client_param1 == "" then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_TakePhoto:OnConstruct_CallFromBase ActionConfig client_param1 is nil")
    return
  end
  self.DetectionGroupID = tonumber(ActionConfig.client_param1)
  self:LevelActionLog("lt_Common_TaskSystem_Action_TakePhoto:OnConstruct_CallFromBase DetectionGroupID : %d", self.DetectionGroupID)
end

function lt_Common_TaskSystem_Action_TakePhoto:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_TakePhoto:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_TakePhoto:StartAction_CallFromBase()
  if self.DetectionGroupID then
    local PhotoModule = _SP.ModuleManager:GetSubModule("PhotoModule")
    if PhotoModule then
      self.PhotoDetectionBindID = PhotoModule:RegisterOnPhotoTaskFinishedDelegate(self, self.OnTakePhotoFinished)
    end
  end
end

function lt_Common_TaskSystem_Action_TakePhoto:OnTakePhotoFinished(DetectionGroupID)
  if self.DetectionGroupID == DetectionGroupID then
    self:LevelActionLog("lt_Common_TaskSystem_Action_TakePhoto:OnConstruct_CallFromBase DetectionGroupID : %d, OnActionEnd_Base", self.DetectionGroupID)
    self:OnActionEnd_Base()
    if self.PhotoDetectionBindID then
      local PhotoModule = _SP.ModuleManager:GetSubModule("PhotoModule")
      if PhotoModule then
        PhotoModule:UnRegisterOnPhotoTaskFinishedDelegate(self.PhotoDetectionBindID)
      end
      self.PhotoDetectionBindID = nil
    end
    self.DetectionGroupID = nil
  end
end

function lt_Common_TaskSystem_Action_TakePhoto:OnUnInitialize_CallFromBase()
  if self.PhotoDetectionBindID then
    local PhotoModule = _SP.ModuleManager:GetSubModule("PhotoModule")
    if PhotoModule then
      PhotoModule:UnRegisterOnPhotoTaskFinishedDelegate(self.PhotoDetectionBindID)
    end
    self.PhotoDetectionBindID = nil
  end
end

return lt_Common_TaskSystem_Action_TakePhoto
