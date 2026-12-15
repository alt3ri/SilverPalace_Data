local lt_UITestsStep_ButtonClick = _SP.MakeClass("Module/CommonSubModule/SubModule_UITests/Step/lt_UITestsStepBase")

function lt_UITestsStep_ButtonClick:Execute()
  if self.TargetUserWidget and self.StepData and self.StepData.Target then
    local targetPath = self.StepData.Target
    local targetWidget = self:_ResolveTargetPath(targetPath)
    if targetWidget then
      if targetWidget.OnClicked and targetWidget.OnClicked.Broadcast then
        _SP.Logger.Log("lt_UITestsStep_ButtonClick: Broadcast OnClicked for " .. tostring(targetPath))
        targetWidget.OnClicked:Broadcast()
      else
        _SP.Logger.LogError("lt_UITestsStep_ButtonClick: Target is not a button or missing OnClicked: " .. tostring(targetPath))
      end
    else
      _SP.Logger.LogError("lt_UITestsStep_ButtonClick: Target widget not found: " .. tostring(targetPath))
    end
  else
    _SP.Logger.LogError("lt_UITestsStep_ButtonClick: Invalid TargetUserWidget or StepData.Target")
  end
  self:_NotifyExecuteFinished()
end

return lt_UITestsStep_ButtonClick
