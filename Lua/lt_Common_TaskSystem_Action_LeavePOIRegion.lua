local lt_Common_TaskSystem_Action_LeavePOIRegion = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_LeavePOIRegion:OnConstruct_CallFromBase(ActionConfig)
  if ActionConfig.client_param1 == nil then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_LeavePOIRegion:OnConstruct_CallFromBase Error client_param1")
    return
  end
  local POITaskIDNum = tonumber(ActionConfig.client_param1)
  if nil == POITaskIDNum then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_LeavePOIRegion:OnConstruct_CallFromBase Error client_param1 is not a valid number: " .. tostring(ActionConfig.client_param1))
    return
  end
  self.POITaskID = math.floor(POITaskIDNum)
end

function lt_Common_TaskSystem_Action_LeavePOIRegion:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_LeavePOIRegion:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_LeavePOIRegion:StartAction_CallFromBase(...)
  self.LocationPointModule = self.ParentSubModule:GetOtherSubModule("LocationPointModule")
  if self.LocationPointModule then
    if self.LocationPointModule:IsInPOITaskRegion(self.POITaskID) == false then
      self:OnActionEnd_Base()
    else
      self.ChangePOITaskHandle = self.LocationPointModule:RegisterPOITaskRegionStateChangeDelegate(self, self.OnActivePOITask)
    end
  end
end

function lt_Common_TaskSystem_Action_LeavePOIRegion:ChckTaskActiveRegion()
  local tasksys = self.ParentSubModule:GetOtherSubModule("GameTaskSystem")
  if tasksys then
    self.TaskInfoSystem = tasksys:GetSubModuleSystem("TaskInfoSystem")
    local TaskObj = self.TaskInfoSystem:GetTaskDataByType(_SP.DataManager.DataEnumTypeConfig.EGameTaskType.POIQuest, self.POITaskID)
    if not TaskObj then
      return
    end
    local TaskPersistentObjectTable = TaskObj.TaskPersistentObjectTable
    if not TaskPersistentObjectTable then
      return
    end
    for Index, TaskPersistentObject in pairs(TaskPersistentObjectTable) do
      local TaskPersistentInstance = TaskPersistentObject[TaskObj.CurrentStepIndex]
      if TaskPersistentInstance and TaskPersistentInstance and TaskPersistentInstance.SystemType == _SP.DataManager.DataEnumTypeConfig.ETaskObjectSystemType.POITaskRegion then
        local InstanceIDStr = string.format("%s%02d%02d", math.floor(tonumber(self.POITaskID)), math.floor(tonumber(_SP.DataManager.DataEnumTypeConfig.EGameTaskType.POIQuest)), math.floor(tonumber(Index)))
        self.LocationPointModule:CheckPlayerInRegion(tonumber(InstanceIDStr))
      end
    end
  end
end

function lt_Common_TaskSystem_Action_LeavePOIRegion:OnActivePOITask(bActive, POITaskID)
  if POITaskID == self.POITaskID and false == bActive then
    self:OnActionEnd_Base()
  end
end

function lt_Common_TaskSystem_Action_LeavePOIRegion:OnUnInitialize_CallFromBase()
  if self.ChangePOITaskHandle ~= nil then
    if self.LocationPointModule then
      self.LocationPointModule:UnregisterPOITaskRegionStateChangeDelegate(self.ChangePOITaskHandle)
    end
    self.ChangePOITaskHandle = nil
  end
end

return lt_Common_TaskSystem_Action_LeavePOIRegion
