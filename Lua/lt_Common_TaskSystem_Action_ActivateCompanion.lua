local lt_Common_TaskSystem_Action_ActivateCompanion = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_ActivateCompanion:OnConstruct_CallFromBase(ActionConfig, ...)
  self.NPCInstanceID = math.floor(tonumber(ActionConfig.client_param1 or -1) or -1)
  self.bStartOrStop = 1 == math.floor(tonumber(ActionConfig.client_param2 or 1))
  if self.NPCInstanceID <= 0 then
    _SP.Logger.LogError("lt_Common_TaskSystem_Action_ActivateCompanion:OnConstruct_CallFromBase, invalid npc instance id, id: %d", self.ParentAction.ActionID)
  end
end

function lt_Common_TaskSystem_Action_ActivateCompanion:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_ActivateCompanion:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_ActivateCompanion:StartAction_CallFromBase(...)
  if self.NPCInstanceID == nil or self.NPCInstanceID <= 0 then
    self:OnActionEnd_Base()
    return
  end
  local FunctionalNPCModule = _SP.ModuleManager:GetSubModule("FunctionalNPCModule")
  if nil == FunctionalNPCModule then
    _SP.Logger.LogError("lt_Common_TaskSystem_Action_ActivateCompanion:StartAction_CallFromBase, emtpty FunctionalNPCModule")
    self:OnActionEnd_Base()
    return
  end
  if FunctionalNPCModule:HasCompanionNPC(self.NPCInstanceID) then
    self:ActivateCompanion()
    self:OnActionEnd_Base()
    return
  end
  self:LevelActionLog("lt_Common_TaskSystem_Action_ActivateCompanion:StartAction_CallFromBase, wait companion npc, NPCInstanceID:%d", self.NPCInstanceID)
  self.ParentSystem.TickManager:RegisterTickObject(self)
end

function lt_Common_TaskSystem_Action_ActivateCompanion:OnCoreTick(DeltaTime)
  local FunctionalNPCModule = _SP.ModuleManager:GetSubModule("FunctionalNPCModule")
  if nil == FunctionalNPCModule then
    _SP.Logger.LogError("lt_Common_TaskSystem_Action_ActivateCompanion:OnCoreTick, emtpty FunctionalNPCModule")
    self:OnActionEnd_Base()
    return
  end
  if not FunctionalNPCModule:HasCompanionNPC(self.NPCInstanceID) then
    return
  end
  self:ActivateCompanion()
  self:OnActionEnd_Base()
end

function lt_Common_TaskSystem_Action_ActivateCompanion:ActivateCompanion()
  local FunctionalNPCModule = _SP.ModuleManager:GetSubModule("FunctionalNPCModule")
  if FunctionalNPCModule then
    if self.bStartOrStop then
      FunctionalNPCModule:StartCompanion(self.NPCInstanceID)
    else
      FunctionalNPCModule:StopCompanion(self.NPCInstanceID)
    end
  end
end

return lt_Common_TaskSystem_Action_ActivateCompanion
