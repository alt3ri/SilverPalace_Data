local lt_Common_TaskSystem_Action_FinishPuzzle = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_FinishPuzzle:OnConstruct_CallFromBase(ActionConfig, ...)
  self.PuzzleID = math.floor(tonumber(ActionConfig.client_param1))
  self.bFinishResult = 0 ~= math.floor(tonumber(ActionConfig.client_param2))
  assert(self.PuzzleID ~= nil and self.PuzzleID > 0)
end

function lt_Common_TaskSystem_Action_FinishPuzzle:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_FinishPuzzle:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_FinishPuzzle:StartAction_CallFromBase(...)
  if self.PuzzleID ~= nil and self.PuzzleID > 0 then
    local PuzzleModule = _SP.ModuleManager:GetSubModule("PuzzleModule")
    PuzzleModule:FinishPuzzle(self.PuzzleID, self.bFinishResult)
  end
  self:OnActionEnd_Base()
end

return lt_Common_TaskSystem_Action_FinishPuzzle
