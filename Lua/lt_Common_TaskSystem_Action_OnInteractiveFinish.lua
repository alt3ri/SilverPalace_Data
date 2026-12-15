local lt_Common_TaskSystem_Action_OnInteractiveFinish = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_OnInteractiveFinish:OnConstruct_CallFromBase(ActionConfig, ...)
  self.NPCInstanceID = math.floor(tonumber(ActionConfig.client_param1))
end

function lt_Common_TaskSystem_Action_OnInteractiveFinish:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_OnInteractiveFinish:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_OnInteractiveFinish:StartAction_CallFromBase(...)
  self.FunctionalNPCModule = _SP.ModuleManager.CurrentModule:GetSubModule("FunctionalNPCModule")
  if self.FunctionalNPCModule:InInteractive() then
    self.InteractiveStateChangeBindID = self.FunctionalNPCModule:RegisterInteractiveStateChange(self, self.OnInteractiveStateChange)
  else
    self:OnActionEnd_Base()
  end
end

function lt_Common_TaskSystem_Action_OnInteractiveFinish:OnInteractiveStateChange(bIsEnter, NPCInstanceID)
  if not bIsEnter and NPCInstanceID == self.NPCInstanceID then
    self.FunctionalNPCModule:UnregisterInteractiveStateChange(self.InteractiveStateChangeBindID)
    self.InteractiveStateChangeBindID = nil
    self:OnActionEnd_Base()
  end
end

function lt_Common_TaskSystem_Action_OnInteractiveFinish:OnUnInitialize_CallFromBase()
  self:LevelActionLog("lt_Common_TaskSystem_Action_OnInteractiveFinish:OnUnInitialize")
  if self.InteractiveStateChangeBindID ~= nil then
    self.FunctionalNPCModule:UnregisterInteractiveStateChange(self.InteractiveStateChangeBindID)
    self.InteractiveStateChangeBindID = nil
  end
end

return lt_Common_TaskSystem_Action_OnInteractiveFinish
