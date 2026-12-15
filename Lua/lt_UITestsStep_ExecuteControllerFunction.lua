local lt_UITestsStep_ExecuteControllerFunction = _SP.MakeClass("Module/CommonSubModule/SubModule_UITests/Step/lt_UITestsStepBase")

function lt_UITestsStep_ExecuteControllerFunction:Execute()
  if self.StepData and self.ParsedArgs then
    local functionName = self.ParsedArgs[1]
    if not functionName or "" == functionName then
      _SP.Logger.LogError("lt_UITestsStep_ExecuteControllerFunction: FunctionName is required")
      self:_NotifyExecuteFinished()
      return
    end
    local controller = self:_GetWidgetController()
    if not controller then
      _SP.Logger.LogError("lt_UITestsStep_ExecuteControllerFunction: Cannot get Controller for widget")
      self:_NotifyExecuteFinished()
      return
    end
    local func = controller[functionName]
    if not func or type(func) ~= "function" then
      _SP.Logger.LogError("lt_UITestsStep_ExecuteControllerFunction: Function '" .. tostring(functionName) .. "' not found in Controller")
      self:_NotifyExecuteFinished()
      return
    end
    local params = {}
    for i = 2, #self.ParsedArgs do
      table.insert(params, self.ParsedArgs[i])
    end
    _SP.Logger.Log("lt_UITestsStep_ExecuteControllerFunction: Calling function '" .. tostring(functionName) .. "' on Controller")
    local success, result = pcall(func, controller, table.unpack(params))
    if success then
      _SP.Logger.Log("lt_UITestsStep_ExecuteControllerFunction: Function '" .. tostring(functionName) .. "' executed successfully")
    else
      _SP.Logger.LogError("lt_UITestsStep_ExecuteControllerFunction: Error executing function '" .. tostring(functionName) .. "': " .. tostring(result))
    end
  else
    _SP.Logger.LogError("lt_UITestsStep_ExecuteControllerFunction: Invalid StepData or ParsedArgs")
  end
  self:_NotifyExecuteFinished()
end

function lt_UITestsStep_ExecuteControllerFunction:_GetWidgetController()
  if not (self.TargetUserWidget and self.SubModuleName) or not self.StepManager then
    _SP.Logger.LogError("lt_UITestsStep_ExecuteControllerFunction: TargetUserWidget or SubModuleName or StepManager is nil")
    return nil
  end
  local targetSM = self.StepManager:GetOtherSubModule(self.SubModuleName)
  if not targetSM then
    _SP.Logger.LogError("lt_UITestsStep_ExecuteControllerFunction: Failed to find SubModule: " .. tostring(self.SubModuleName))
    return nil
  end
  local targetVM = targetSM:GetViewModel()
  if not targetVM then
    _SP.Logger.LogError("lt_UITestsStep_ExecuteControllerFunction: Failed to find ViewModel in SubModule: " .. tostring(self.SubModuleName))
    return nil
  end
  return targetVM:GetWidgetLuaObject(self.UserWidgetName)
end

return lt_UITestsStep_ExecuteControllerFunction
