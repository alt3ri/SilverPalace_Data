local It_Common_GuideNPC_Instance = _SP.MakeClass("Module/CommonSubModule/SubModule_FunctionalNPC/ModuleSystem/Instances/lt_Common_FunctionalNPC_InstanceBase")

function It_Common_GuideNPC_Instance:Construct(TemplateData)
  self.GuideNPCData = TemplateData
  self.bInteractable = false
end

function It_Common_GuideNPC_Instance:OnActive()
  self:UpdateNPCState()
end

function It_Common_GuideNPC_Instance:Deactive()
end

function It_Common_GuideNPC_Instance:Destroy()
  self.bInteractable = false
  self.GuideNPCData = nil
end

function It_Common_GuideNPC_Instance:GetScenarioSystem()
  local ScenarioModule = self.ParentSystem:GetOtherSubModule("ScenarioModule")
  if nil == ScenarioModule then
    _SP.Logger.LogWarn(string.format("It_Common_GuideNPC_Instance:GetScenarioSystem, ScenarioModule is nil"))
    return nil
  end
  return ScenarioModule:GetSubModuleSystem("ScenarioSys")
end

function It_Common_GuideNPC_Instance:PlayScenario(TaskID, ExtraParams)
  local TaskInfo = self.ParentSystem.AllTasks[TaskID]
  if nil == TaskInfo then
    _SP.Logger.LogWarn(string.format("It_Common_GuideNPC_Instance:PlayScenario, TaskInfo is nil, TaskID:%d", TaskID))
    return
  end
  local ScenarioSys = self:GetScenarioSystem()
  if nil == ScenarioSys then
    return
  end
  local ScenarioID
  if nil ~= TaskInfo.Scenario_C then
    ScenarioID = TaskInfo.Scenario_C
  elseif nil ~= TaskInfo.Scenario_E then
    ScenarioID = TaskInfo.Scenario_E
  elseif nil ~= TaskInfo.Scenario_F then
    ScenarioID = TaskInfo.Scenario_F
  end
  if nil == ScenarioID then
    _SP.Logger.LogWarn(string.format("It_Common_GuideNPC_Instance:PlayScenario, no ScenarioID found, TaskID:%d", TaskID))
    return
  end
  local PlayerParams = ScenarioSys.GetPlayerParams()
  PlayerParams.ScenarioInstanceIDs = {ScenarioID}
  PlayerParams.PlayReason = "GuideNPC"
  PlayerParams.LuaObj = self
  
  function PlayerParams.LuaCallBack()
    self:StartTrackingTask(TaskID)
  end
  
  if ExtraParams then
    PlayerParams.PlotActorHandles = ExtraParams.PlotActorHandles
    PlayerParams.OverrideClapperPos = ExtraParams.OverrideClapperPos
    PlayerParams.OverrideClapperRot = ExtraParams.OverrideClapperRot
    PlayerParams.FPendingStartHandler = ExtraParams.FPendingStartHandler
    PlayerParams.FPendingEndHandler = ExtraParams.FPendingEndHandler
  end
  _SP.Logger.Log(string.format("It_Common_GuideNPC_Instance:PlayScenario, TaskID:%d, ScenarioID:%d", TaskID, ScenarioID))
  ScenarioSys:ControllerPlay(PlayerParams)
end

function It_Common_GuideNPC_Instance:PrepareTrackingTask(TaskID)
  local TaskInfo = self.ParentSystem.AllTasks[TaskID]
  local bNeedPlayScenario = nil ~= TaskInfo and (nil ~= TaskInfo.Scenario_C or nil ~= TaskInfo.Scenario_E or nil ~= TaskInfo.Scenario_F)
  if bNeedPlayScenario then
    self:PlayScenario(TaskID)
  else
    self:StartTrackingTask(TaskID)
  end
end

function It_Common_GuideNPC_Instance:StartTrackingTask(TaskID)
  if self.GuideNPCData ~= nil and nil ~= self.GuideNPCData.TipsID then
    local PopupModule = self.ParentSystem:GetOtherSubModule("Popup")
    if nil ~= PopupModule then
      PopupModule:ShowToastWidgetByID(self.GuideNPCData.TipsID)
    end
  end
  self.ParentSystem:StartTrackingTask(TaskID)
end

function It_Common_GuideNPC_Instance:GetMapSubModule()
  if self.MapSubModule ~= nil then
    return self.MapSubModule
  end
  self.MapSubModule = _SP.ModuleManager:GetSubModule("MapSubModule")
  if self.MapSubModule == nil then
    _SP.Logger.LogWarn(string.format("It_Common_GuideNPC_Instance:GetTaskSubModule, GetMapSubModule is nil"))
  else
    return self.MapSubModule
  end
end

function It_Common_GuideNPC_Instance:GetWorldRegionSubModule()
  if self.WorldRegionSubModule ~= nil then
    return self.WorldRegionSubModule
  end
  self.WorldRegionSubModule = _SP.ModuleManager:GetSubModule("WorldRegionModule")
  if self.WorldRegionSubModule == nil then
    _SP.Logger.LogWarn(string.format("It_Common_GuideNPC_Instance:GetWorldRegionSubModule, RegionMapSubModule is nil"))
  else
    return self.WorldRegionSubModule
  end
end

function It_Common_GuideNPC_Instance:ShowNPCMapIcon()
  local WorldID = self:GetWorldRegionSubModule():GetCurrentWorldID()
  local InstanceID = self.InstanceData.ID
  local TagParam = self:GetMapSubModule():GetTagParam()
  TagParam.IconID = self.TemplateData.MapIconID
  TagParam.LocationX = self.InstanceData.Position.x
  TagParam.LocationY = self.InstanceData.Position.y
  TagParam.LocationZ = self.InstanceData.Position.z
  self:GetMapSubModule():SetTagData(WorldID, self.ParentSystem.MapTagType, InstanceID, TagParam)
end

function It_Common_GuideNPC_Instance:HideNPCMapIcon()
  local WorldID = -1
  local InstanceID = self.InstanceData.ID
  self:GetMapSubModule():RemoveTagData(WorldID, self.ParentSystem.MapTagType, InstanceID, true)
end

function It_Common_GuideNPC_Instance:OnInteractingObjectStateChange(ID, LastState, CurrentState)
  if LastState == self.ParentSystem.InteractingObjectState.Interactable and CurrentState == self.ParentSystem.InteractingObjectState.UnInteractable then
    local bInteractable, TaskID = self:IsNPCInteractable()
    if bInteractable then
      self:PrepareTrackingTask(TaskID)
    else
      _SP.Logger.Log(string.format("It_Common_GuideNPC_Instance:OnInteractingObjectStateChange, LastState:%d, CurrentState:%d", LastState, CurrentState))
    end
  else
    _SP.Logger.LogWarn(string.format("It_Common_GuideNPC_Instance:OnInteractingObjectStateChange, invalid state change, LastState:%d, CurrentState:%d", LastState, CurrentState))
  end
end

function It_Common_GuideNPC_Instance:SetInteractable()
end

function It_Common_GuideNPC_Instance:SetUnInteractable()
end

function It_Common_GuideNPC_Instance:UpdateNPCState()
  self.bInteractable = self:IsNPCInteractable()
  if self.bInteractable then
    self:ShowNPCMapIcon()
    self:ShowNPCHeadIcon()
    self:SetInteractable()
  else
    self:HideNPCMapIcon()
    self:HideNPCHeadIcon()
    self:SetUnInteractable()
  end
end

function It_Common_GuideNPC_Instance:IsNPCInteractable()
  if -1 ~= self.ParentSystem.TrackingTaskID then
    return false
  end
  for _, TaskID in pairs(self.GuideNPCData.Tasks) do
    local RealTaskID = self.ParentSystem.GuideNPCTaskTable[TaskID].RealTaskID
    local bActivated = self.ParentSystem:GetTaskSubModule():IsTaskActivate(self.ParentSystem.TaskType, RealTaskID)
    if not bActivated then
      return true, TaskID
    end
  end
  return false, nil
end

function It_Common_GuideNPC_Instance:ShowNPCHeadIcon()
  local FuncNpcInfoSystem = self.ParentSystem:GetSubModuleOtherSystem("FuncNpcInfoSystem")
  if nil ~= FuncNpcInfoSystem then
    FuncNpcInfoSystem:NPCInfoStateChange(self.InstanceData.ID, 1)
  end
end

function It_Common_GuideNPC_Instance:HideNPCHeadIcon()
  local FuncNpcInfoSystem = self.ParentSystem:GetSubModuleOtherSystem("FuncNpcInfoSystem")
  if nil ~= FuncNpcInfoSystem then
    FuncNpcInfoSystem:NPCInfoStateChange(self.InstanceData.ID, -1)
  end
end

return It_Common_GuideNPC_Instance
