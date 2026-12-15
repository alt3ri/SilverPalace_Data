local s_BW_POIT_HuntPOI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_BW_POIT_HuntPOI:OnConstruct()
  self.StartedHuntPOITaskMap = {}
  self.LastTrackHuntPOITaskID = nil
end

function s_BW_POIT_HuntPOI:OnInitialize()
  self.POITaskSys = self:GetSubModuleOtherSystem("POITask")
  self.BindID_OnTaskActiveStateChange = self.POITaskSys:RegisterPOITaskActiveDelegate(self, self.OnTaskActiveStateChange)
  self.BindID_TaskStart = self.POITaskSys.POITaskStartDelegate:Register(self, self.OnTaskStart)
  self.BindID_TaskDestroy = self.POITaskSys.POITaskDestroyDelegate:Register(self, self.OnTaskDestroy)
end

function s_BW_POIT_HuntPOI:OnUnInitialize()
  if self.BindID_OnTaskActiveStateChange then
    self.POITaskSys:UnRegisterPOITaskActiveDelegate(self.BindID_OnTaskActiveStateChange)
    self.BindID_OnTaskActiveStateChange = nil
  end
  if self.BindID_TaskStart then
    self.POITaskSys.POITaskStartDelegate:UnRegister(self.BindID_TaskStart)
    self.BindID_TaskStart = nil
  end
  if self.BindID_TaskDestroy then
    self.POITaskSys.POITaskDestroyDelegate:UnRegister(self.BindID_TaskDestroy)
    self.BindID_TaskDestroy = nil
  end
end

function s_BW_POIT_HuntPOI:OnTaskStart(POITaskType, TaskUICfg)
  if POITaskType ~= _SP.DataManager.DataEnumTypeConfig.POITaskType.Hunt then
    return
  end
  self.StartedHuntPOITaskMap[TaskUICfg.ID] = true
  self.POITaskSys:RegisterPOIInfoToMapWithActive(TaskUICfg.ID)
end

function s_BW_POIT_HuntPOI:OnTaskDestroy(POITaskType, TaskUICfg)
  if POITaskType ~= _SP.DataManager.DataEnumTypeConfig.POITaskType.Hunt then
    return
  end
  self.StartedHuntPOITaskMap[TaskUICfg.ID] = nil
  self.POITaskSys:RemoveMapTagAndTrack(TaskUICfg)
end

function s_BW_POIT_HuntPOI:OnTaskActiveStateChange(TaskID, bActive)
  if not self.StartedHuntPOITaskMap[TaskID] then
    return
  end
  if bActive then
    return
  end
  self.POITaskSys:RegisterPOIInfoToMapWithActive(TaskID)
  if self.POITaskSys:GetLastTrackTaskID() == TaskID then
    self.POITaskSys:AddPOITaskNavigationPoint(TaskID)
  end
end

return s_BW_POIT_HuntPOI
