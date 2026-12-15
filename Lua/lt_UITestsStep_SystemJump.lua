local lt_UITestsStep_SystemJump = _SP.MakeClass("Module/CommonSubModule/SubModule_UITests/Step/lt_UITestsStepBase")

function lt_UITestsStep_SystemJump:Execute()
  if self.ParsedArgs and #self.ParsedArgs > 0 then
    local SystemJumpId = tonumber(self.ParsedArgs[1])
    _SP.Logger.Log("lt_UITestsStep_SystemJump: Execute SystemJump with ID: " .. SystemJumpId)
    _SP.ModuleManager.CurrentModule.SubModules.SystemFunctionController.SubSystems.SystemFunctionInfoCenter.GM:ExecuteSystemJump(SystemJumpId, _SP.SystemFunctionController.Config.SwitchReason.UserOperation)
  end
  self:_NotifyExecuteFinished()
end

return lt_UITestsStep_SystemJump
