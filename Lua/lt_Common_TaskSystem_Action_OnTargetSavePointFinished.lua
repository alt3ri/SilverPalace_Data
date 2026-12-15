local lt_Common_TaskSystem_Action_OnTargetSavePointFinished = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_OnTargetSavePointFinished:OnConstruct_CallFromBase(ActionConfig)
  self:LevelActionLog("lt_Common_TaskSystem_Action_OnTargetSavePointFinished:OnConstruct_CallFromBase client_param1 : %s ", tostring(ActionConfig.client_param1))
  if ActionConfig.client_param1 == nil then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_OnTargetSavePointFinished:OnConstruct_CallFromBase Error client_param1")
  end
  self.SavePointID = math.floor(tonumber(ActionConfig.client_param1))
  self.LocationPointModule = self.ParentSystem:GetOtherSubModule("LocationPointModule")
  if nil == self.LocationPointModule then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_OnTargetSavePointFinished:StartAction_CallFromBase LocationPointModule is nil")
    return
  end
  self.DelegateHandle_SavePointSaveSuccess = self.LocationPointModule:RegisterSavePointSyncSuccess(self, self.OnSavePointSyncSuccess)
  self.haveFinished = false
end

function lt_Common_TaskSystem_Action_OnTargetSavePointFinished:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_OnTargetSavePointFinished:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_OnTargetSavePointFinished:StartAction_CallFromBase(...)
  if self.haveFinished == true then
    self:OnActionEnd_Base()
  end
  self.haveStarted = true
end

function lt_Common_TaskSystem_Action_OnTargetSavePointFinished:OnSavePointSyncSuccess(SavePointID)
  self:LevelActionLog("lt_Common_TaskSystem_Action_OnTargetSavePointFinished:OnConstruct_CallFromBase SavePointID : %s", tostring(SavePointID))
  if self.DelegateHandle_SavePointSaveSuccess ~= nil then
    self.LocationPointModule:UnregisterSavePointSyncSuccess(self.DelegateHandle_SavePointSaveSuccess)
    self.DelegateHandle_SavePointSaveSuccess = nil
  end
  self.haveFinished = true
  if math.floor(tonumber(SavePointID)) == math.floor(tonumber(self.SavePointID)) and true == self.haveStarted then
    self:OnActionEnd_Base()
  end
end

return lt_Common_TaskSystem_Action_OnTargetSavePointFinished
