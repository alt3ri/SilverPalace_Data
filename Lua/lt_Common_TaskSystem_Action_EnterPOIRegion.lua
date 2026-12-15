local lt_Common_TaskSystem_Action_EnterPOIRegion = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_EnterPOIRegion:OnConstruct_CallFromBase(ActionConfig)
  if ActionConfig.client_param1 == nil then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_CaseInspectResult:OnConstruct_CallFromBase Error client_param1")
    return
  end
  local POITaskIDNum = tonumber(ActionConfig.client_param1)
  if nil == POITaskIDNum then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_EnterPOIRegion:OnConstruct_CallFromBase Error client_param1 is not a valid number: " .. tostring(ActionConfig.client_param1))
    return
  end
  self.POITaskID = math.floor(POITaskIDNum)
  self.bActivePOI = false
end

function lt_Common_TaskSystem_Action_EnterPOIRegion:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_EnterPOIRegion:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_EnterPOIRegion:StartAction_CallFromBase(...)
  self:LevelActionLog("lt_Common_TaskSystem_Action_EnterPOIRegion:StartAction_CallFromBase POITaskID : %s ", tostring(self.POITaskID))
  local LocationPointModule = self.ParentSubModule:GetOtherSubModule("LocationPointModule")
  if LocationPointModule then
    self.bActivePOI = LocationPointModule:IsInPOITaskRegion(self.POITaskID)
    if self.bActivePOI and self.ParentSystem:CheckPlayerArrivePositionRule() then
      self:TryTriggerGuide()
      self:OnActionEnd_Base()
    else
      if self.bActivePOI then
        self.ParentSystem.TickManager:RegisterTickObject(self)
      end
      self.ChangePOITaskHandle = LocationPointModule:RegisterPOITaskRegionStateChangeDelegate(self, self.OnActivePOITask)
    end
  end
end

function lt_Common_TaskSystem_Action_EnterPOIRegion:OnActivePOITask(bActive, POITaskID)
  if POITaskID ~= self.POITaskID then
    return
  end
  self.bActivePOI = bActive
  self:LevelActionLog("lt_Common_TaskSystem_Action_EnterPOIRegion:OnActivePOITask POITaskID : %s bActive : %s ", tostring(POITaskID), tostring(bActive))
  if bActive then
    if not self:TryFinishByPOIRegion() then
      self:LevelActionLog("... POIActive but state not valid")
      self.ParentSystem.TickManager:RegisterTickObject(self)
    end
  else
    self.ParentSystem.TickManager:UnRegisterTickObject(self)
  end
end

function lt_Common_TaskSystem_Action_EnterPOIRegion:OnCoreTick(DeltaTime)
  self:TryFinishByPOIRegion()
end

function lt_Common_TaskSystem_Action_EnterPOIRegion:TryFinishByPOIRegion()
  local LocationPointModule = self.ParentSubModule:GetOtherSubModule("LocationPointModule")
  if nil == LocationPointModule then
    return false
  end
  if self.bActivePOI ~= true then
    return false
  end
  if not self.ParentSystem:CheckPlayerArrivePositionRule() then
    return false
  end
  self:TryTriggerGuide()
  self:OnActionEnd_Base()
  return true
end

function lt_Common_TaskSystem_Action_EnterPOIRegion:TryTriggerGuide()
  if not (self.ParentAction and self.ParentAction.ParentTaskID) or not self.ParentAction.ParentSystem then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_EnterPOIRegion:TryTriggerGuide failed!!! ParentAction is nil")
    return
  end
  if not self.ParentAction.TaskType or self.ParentAction.TaskType ~= _SP.DataManager.DataEnumTypeConfig.EGameTaskType.POIQuest then
    return
  end
  local taskID = self.ParentAction.ParentTaskID
  local guideId
  local poiTaskConfig = self.ParentAction.ParentSystem:GetTargetTaskUIConfig(self.ParentAction.TaskType, taskID)
  if poiTaskConfig and poiTaskConfig.GuideID then
    guideId = poiTaskConfig.GuideID
  end
  if not guideId or guideId <= 0 then
    return
  end
  local guideModule = self.ParentSystem:GetOtherSubModule("Guide")
  if nil == guideModule then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_EnterPOIRegion:TryTriggerGuide failed!!! guideModule is nil")
    return
  end
  local bFinished = guideModule:IsFinished(guideId)
  if bFinished then
    return
  end
  guideModule:StartGuide(guideId)
end

function lt_Common_TaskSystem_Action_EnterPOIRegion:ClearHandler()
  if self.ChangePOITaskHandle ~= nil then
    local LocationPointModule = self.ParentSubModule:GetOtherSubModule("LocationPointModule")
    if LocationPointModule then
      LocationPointModule:UnregisterPOITaskRegionStateChangeDelegate(self.ChangePOITaskHandle)
      self.ChangePOITaskHandle = nil
    end
  end
end

function lt_Common_TaskSystem_Action_EnterPOIRegion:OnActionEnd_CallFromBase(...)
  self:ClearHandler()
end

function lt_Common_TaskSystem_Action_EnterPOIRegion:OnUnInitialize_CallFromBase()
  self:ClearHandler()
end

return lt_Common_TaskSystem_Action_EnterPOIRegion
