local lt_UITestsStep_ExecuteGM = _SP.MakeClass("Module/CommonSubModule/SubModule_UITests/Step/lt_UITestsStepBase")

function lt_UITestsStep_ExecuteGM:Execute()
  if self.ParsedArgs and #self.ParsedArgs > 0 then
    local SystemJumpId = tostring(self.ParsedArgs[1])
    _SP.Logger.Log("lt_UITestsStep_ExecuteGM: Execute SystemJump with ID: " .. SystemJumpId)
    _SP.SystemFunctionController:ExecuteSystemJump(SystemJumpId, _SP.SystemFunctionController.Config.SwitchReason.UserOperation)
  end
  self:_NotifyExecuteFinished()
end

return lt_UITestsStep_ExecuteGM
