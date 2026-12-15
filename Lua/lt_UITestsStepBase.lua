local LT_UITestsStepBase = {}

function LT_UITestsStepBase:OnInitialize_Base(TargetUserWidget, stepData, ActionArgs, StepManager, FinishCallback, SubModuleName, UserWidgetName)
  self.TargetUserWidget = TargetUserWidget
  self.StepManager = StepManager
  self.FinishCallback = FinishCallback
  self.StepData = stepData
  self.ParsedArgs = self:_ParseStepDataValues(stepData.Values, ActionArgs)
  self.SubModuleName = SubModuleName
  self.UserWidgetName = UserWidgetName
end

function LT_UITestsStepBase:Execute()
  self:_NotifyExecuteFinished()
end

function LT_UITestsStepBase:OnUnInitialize_Base()
  self.TargetUserWidget = nil
  self.StepData = nil
  self.ActionArgs = nil
  self.StepManager = nil
  self.FinishCallback = nil
  self.SubModuleName = nil
end

function LT_UITestsStepBase:_NotifyExecuteFinished()
  if self.FinishCallback then
    if self.StepManager then
      self.FinishCallback(self.StepManager)
    else
      self.FinishCallback()
    end
    self.FinishCallback = nil
    self.StepManager = nil
  end
end

function LT_UITestsStepBase:_ParseStepDataValues(Values, ActionArgs)
  local result = {}
  if not Values then
    return result
  end
  for i, v in ipairs(Values) do
    local parsedVal = v
    if type(v) == "string" then
      local argIndexStr = string.match(v, "^{AArg_(%d+)}$")
      if argIndexStr then
        local argIndex = tonumber(argIndexStr)
        if argIndex and ActionArgs and ActionArgs[argIndex + 1] then
          parsedVal = ActionArgs[argIndex + 1]
        end
      end
    end
    table.insert(result, parsedVal)
  end
  return result
end

function LT_UITestsStepBase:_ResolveTargetPath(targetPath)
  if not targetPath or "" == targetPath then
    return nil
  end
  local pathParts = {}
  for part in string.gmatch(targetPath, "[^%.]+") do
    table.insert(pathParts, part)
  end
  if 0 == #pathParts then
    return nil
  end
  local currentWidget = self.TargetUserWidget
  for i, partName in ipairs(pathParts) do
    if currentWidget[partName] then
      currentWidget = currentWidget[partName]
    else
      _SP.Logger.LogError("LT_UITestsStepBase: Path not found at level " .. i .. " (" .. partName .. ")")
      return nil
    end
  end
  return currentWidget
end

return LT_UITestsStepBase
