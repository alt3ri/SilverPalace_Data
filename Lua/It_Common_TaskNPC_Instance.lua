local It_Common_TaskNPC_Instance = _SP.MakeClass("Module/CommonSubModule/SubModule_FunctionalNPC/ModuleSystem/Instances/lt_Common_FunctionalNPC_InstanceBase")

function It_Common_TaskNPC_Instance:Construct(TemplateData)
  self.TemplateData = TemplateData
end

It_Common_TaskNPC_Instance.NPCState = {
  BeforeAccept = 0,
  Interacting = 2,
  AftertAccept = 4
}

function It_Common_TaskNPC_Instance:OnActive()
end

function It_Common_TaskNPC_Instance:Deactive()
end

function It_Common_TaskNPC_Instance:Destroy()
  self:AddOrRemoveDScenario(false)
  self:Destroy_Base()
end

function It_Common_TaskNPC_Instance:AddOrRemoveDScenario(bShow)
  local TemplateData = self.TemplateData
  if nil == TemplateData then
    return
  end
  local DScenarioIDs = TemplateData.DScenarioIDs
  if nil == DScenarioIDs or 0 == #DScenarioIDs then
    return
  end
  local ScenarioModule = self.ParentSystem:GetOtherSubModule("ScenarioModule")
  if nil == ScenarioModule then
    _SP.Logger.LogWarn("It_Common_TaskNPC_Instance:AddOrRemoveDScenario, ScenarioModule is nil, InstanceID=%s", tostring(self.ID))
    return
  end
  local ScenarioSys = ScenarioModule:GetSubModuleSystem("ScenarioSys")
  if nil == ScenarioSys then
    _SP.Logger.LogWarn("It_Common_TaskNPC_Instance:AddOrRemoveDScenario, ScenarioSys is nil, InstanceID=%s", tostring(self.ID))
    return
  end
  _SP.Logger.Log("It_Common_TaskNPC_Instance:AddOrRemoveDScenario InstanceID:%s, TemplateID:%s, Show:%s", tostring(self.ID), tostring(TemplateData.ID), tostring(bShow))
  local InstanceState = bShow and UE.ESPLEInstancesState.Active or UE.ESPLEInstancesState.Unload
  ScenarioSys:UpdateDScenarioState(InstanceState, DScenarioIDs)
end

function It_Common_TaskNPC_Instance:OnInteractingObjectCreateOver()
  self:AddOrRemoveDScenario(true)
end

function It_Common_TaskNPC_Instance:OnInteractingObjectStateChange(ID, LastState, CurrentState)
  _SP.Logger.Log(string.format("It_Common_TaskNPC_Instance:OnInteractingObjectStateChange, ID:[%d],LastState:[%d],CurrentState:[%d]", ID, LastState, CurrentState))
  if CurrentState == self.NPCState.BeforeAccept then
    local TaskID = self.TemplateData.TaskID
    if nil ~= TaskID then
      local TaskStage = self.ParentSystem:GetTaskStage(TaskID)
      if TaskStage ~= self.ParentSystem.TaskStage.Unlock then
        _SP.Logger.Log("It_Common_TaskNPC_Instance:has accept task")
        self.InteractingObjectHandle:SendLogicEvent(self.ParentSystem.LogicEvent_UnInteractable)
      end
    end
  elseif CurrentState == self.NPCState.Interacting then
    if nil ~= self.ParentSystem and nil ~= self.ParentSystem.FuncNpcInfoSystem then
      self.ParentSystem.FuncNpcInfoSystem:SetNPCIconOverride(self.ID, nil, true)
    end
    if nil ~= self.TemplateData.ScenarioID then
      local ScenarioModule = self.ParentSystem:GetOtherSubModule("ScenarioModule")
      if nil == ScenarioModule then
        _SP.Logger.LogWarn("It_Common_TaskNPC_Instance:OnInteractingObjectStateChange, ScenarioModule is nil")
        self:AcceptTask()
        return
      end
      local ScenarioSys = ScenarioModule:GetSubModuleSystem("ScenarioSys")
      if nil == ScenarioSys then
        _SP.Logger.LogWarn(string.format("It_Common_TaskNPC_Instance:OnInteractingObjectStateChange, ScenarioSys is nil"))
        self:AcceptTask()
        return
      end
      local PlayerParams = ScenarioSys:GetPlayerParams()
      PlayerParams.ScenarioInstanceIDs = {
        self.TemplateData.ScenarioID
      }
      PlayerParams.PlayReason = "TaskNPC"
      PlayerParams.LuaObj = self
      
      function PlayerParams.LuaCallBack()
        self:AcceptTask()
      end
      
      ScenarioSys:ControllerPlay(PlayerParams)
    else
      self:AcceptTask()
    end
  elseif CurrentState == self.NPCState.AftertAccept and nil ~= self.ParentSystem and nil ~= self.ParentSystem.FuncNpcInfoSystem then
    self.ParentSystem.FuncNpcInfoSystem:RemoveNPCIconOverrideAndChangeState(self.ID, 2)
  end
end

function It_Common_TaskNPC_Instance:AcceptTask()
  _SP.Logger.Log(string.format("It_Common_TaskNPC_Instance:AcceptTask"))
  self.ParentSystem.TaskAcceptDelegate:Broadcast(self.InstanceData.ID, self.TemplateData.ID, self.TemplateData.TaskID)
  self.InteractingObjectHandle:SendLogicEvent("LogicEvent_SetUnInteractable")
end

return It_Common_TaskNPC_Instance
