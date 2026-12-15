local ScenarioActionCheckInteract = _SP.MakeClass("Module/CommonSubModule/SubModule_Scenario/ModuleSystem/Component/ScenarioActionBase")

function ScenarioActionCheckInteract:Execute()
  if self.Parameter ~= nil and nil ~= self.Parameter.PrepareCompletionTime and self.Parameter.PrepareCompletionTime > 0 then
    if self.Component.TransitionElapsedTime >= self.Parameter.PrepareCompletionTime then
      self:SetFinish()
    else
      local LeftTime = self.Parameter.PrepareCompletionTime - self.Component.TransitionElapsedTime
      self:StartTimeoutTrigger(LeftTime)
    end
  else
    self:SetFinish()
  end
end

return ScenarioActionCheckInteract
