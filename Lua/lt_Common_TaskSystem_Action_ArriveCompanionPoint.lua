local lt_Common_TaskSystem_Action_ArriveCompanionPoint = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_ArriveCompanionPoint:OnConstruct_CallFromBase(ActionConfig, ...)
  self.NPCInstanceID = math.floor(tonumber(ActionConfig.client_param1 or -1) or -1)
  self.PointIndex = math.floor(tonumber(ActionConfig.client_param2 or -1) or -1)
  if self.NPCInstanceID <= 0 then
    _SP.Logger.LogError("lt_Common_TaskSystem_Action_ActivateCompanion:OnConstruct_CallFromBase, invalid npc instance id, id: %d", self.ParentAction.ActionID)
  end
  if self.PointIndex < 0 then
    _SP.Logger.LogError("lt_Common_TaskSystem_Action_ActivateCompanion:OnConstruct_CallFromBase, invalid companion point id, id: %d", self.ParentAction.ActionID)
  end
  self.OnArrivePointHandle = nil
  self:LevelActionLog("lt_Common_TaskSystem_Action_ArriveCompanionPoint:OnConstruct_CallFromBase, NPCInstanceID:%d, PointIndex:%d", self.NPCInstanceID or -1, self.PointIndex or -1)
end

function lt_Common_TaskSystem_Action_ArriveCompanionPoint:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_ArriveCompanionPoint:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_ArriveCompanionPoint:OnUnInitialize_CallFromBase()
  if 0 == self.PointIndex then
    self:UnregisterFinishHandle()
  else
    self:UnregisterArriveHandle()
  end
end

function lt_Common_TaskSystem_Action_ArriveCompanionPoint:StartAction_CallFromBase(...)
  if self.NPCInstanceID ~= nil and self.NPCInstanceID > 0 then
    local ActualPointIndex = self.PointIndex - 1
    local FunctionalNPCModule = _SP.ModuleManager:GetSubModule("FunctionalNPCModule")
    if -1 == ActualPointIndex then
      self.OnArrivePointHandle = FunctionalNPCModule:RegisterFinishCompanionSpline(self, self.OnFinishSpline)
    else
      self.OnArrivePointHandle = FunctionalNPCModule:RegisterArriveCompanionPoint(self, self.OnArrivePoint)
    end
    self:LevelActionLog("lt_Common_TaskSystem_Action_ArriveCompanionPoint:StartAction_CallFromBase, ActualPointIndex:%d", ActualPointIndex)
  end
end

function lt_Common_TaskSystem_Action_ArriveCompanionPoint:OnArrivePoint(NPCInstanceID, PointIndex)
  self:LevelActionLog("lt_Common_TaskSystem_Action_ArriveCompanionPoint:OnArrivePoint, NPCInstanceID:%d, PointIndex:%d", NPCInstanceID, PointIndex or -1)
  if self.NPCInstanceID == NPCInstanceID and self.PointIndex == PointIndex then
    self:UnregisterArriveHandle()
    self:OnActionEnd_Base()
  end
end

function lt_Common_TaskSystem_Action_ArriveCompanionPoint:UnregisterArriveHandle()
  if self.OnArrivePointHandle then
    local FunctionalNPCModule = _SP.ModuleManager:GetSubModule("FunctionalNPCModule")
    FunctionalNPCModule:UnregisterArriveCompanionPoint(self.OnArrivePointHandle)
    self.OnArrivePointHandle = nil
  end
end

function lt_Common_TaskSystem_Action_ArriveCompanionPoint:OnFinishSpline(NPCInstanceID)
  if self.NPCInstanceID == NPCInstanceID then
    self:UnregisterFinishHandle()
    self:OnActionEnd_Base()
  end
end

function lt_Common_TaskSystem_Action_ArriveCompanionPoint:UnregisterFinishHandle()
  if self.OnArrivePointHandle then
    local FunctionalNPCModule = _SP.ModuleManager:GetSubModule("FunctionalNPCModule")
    FunctionalNPCModule:UnregisterFinishCompanionSpline(self.OnArrivePointHandle)
    self.OnArrivePointHandle = nil
  end
end

return lt_Common_TaskSystem_Action_ArriveCompanionPoint
