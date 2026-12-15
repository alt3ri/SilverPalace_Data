local lt_UITestsStep_EditableTextInput = _SP.MakeClass("Module/CommonSubModule/SubModule_UITests/Step/lt_UITestsStepBase")

function lt_UITestsStep_EditableTextInput:Execute()
  if self.TargetUserWidget and self.StepData and self.StepData.Target then
    local targetPath = self.StepData.Target
    local targetWidget = self:_ResolveTargetPath(targetPath)
    if targetWidget then
      if targetWidget.SetText then
        local inputText = ""
        if self.ParsedArgs and #self.ParsedArgs > 0 then
          inputText = tostring(self.ParsedArgs[1])
        end
        _SP.Logger.Log(string.format("lt_UITestsStep_EditableTextInput: SetText for %s to '%s'", tostring(targetPath), inputText))
        targetWidget:SetText(inputText)
        if targetWidget.OnTextCommitted and targetWidget.OnTextCommitted.Broadcast then
          targetWidget.OnTextCommitted:Broadcast(-1, inputText)
        end
      else
        _SP.Logger.LogError("lt_UITestsStep_EditableTextInput: Target widget has no SetText method: " .. tostring(targetPath))
      end
    else
      _SP.Logger.LogError("lt_UITestsStep_EditableTextInput: Target widget not found: " .. tostring(targetPath))
    end
  else
    _SP.Logger.LogError("lt_UITestsStep_EditableTextInput: Invalid TargetUserWidget or StepData.Target")
  end
  self:_NotifyExecuteFinished()
end

return lt_UITestsStep_EditableTextInput
