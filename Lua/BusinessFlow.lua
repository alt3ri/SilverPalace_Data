local BusinessState = {
  None = 1,
  Execute = 2,
  Finish = 3
}
local BusinessStateToString = {
  [1] = "None",
  [2] = "Execute",
  [3] = "Finish"
}
local BusinessContext = {}
BusinessContext.__metatable = false
BusinessContext.__index = BusinessContext

function BusinessContext:__newindex(key, value)
  _SP.Logger.LogWarn("[BusinessContext] Can't add new member (key = %s, value = %s) !", tostring(key), tostring(value))
end

function BusinessContext:__tostring()
  return self:ToString()
end

function BusinessContext.New(business_flow, custom_temp_table_pool)
  local instance = setmetatable({
    Flow = business_flow,
    StepIndex = 0,
    TempTablePool = custom_temp_table_pool or require("Util/BusinessUtil/TempTablePool").New("BusinessFlow")
  }, BusinessContext)
  return instance
end

function BusinessContext:Log(critical, format, ...)
  if self.Flow.VerboseLog or critical then
    _SP.Logger.LogWithGFrameNumber("[BusinessFlow] Name: %s, CurrentStep: %s, " .. format, self.Flow.Name, self:GetCurrentStepName(), ...)
  end
end

function BusinessContext:LogWarn(critical, format, ...)
  if self.Flow.VerboseLog or critical then
    _SP.Logger.LogWarn("[BusinessFlow] Name: %s, CurrentStep: %s, " .. format, self.Flow.Name, self:GetCurrentStepName(), ...)
  end
end

function BusinessContext:LogError(critical, format, ...)
  if self.Flow.VerboseLog or critical then
    _SP.Logger.LogError("[BusinessFlow] Name: %s, CurrentStep: %s, " .. format, self.Flow.Name, self:GetCurrentStepName(), ...)
  end
end

function BusinessContext:Execute(step_index, ...)
  if self:IsRunning() then
    self:LogWarn(false, "Currently running !")
    return false
  end
  self:Log(true, "Execute")
  if not self:ChangeStep(step_index) then
    return false
  end
  self:SetCustomArguments(...)
  return true
end

function BusinessContext:IsRunning()
  return self.StepIndex > 0
end

function BusinessContext:SetCustomArguments(...)
  if not self:IsRunning() then
    self:LogWarn(false, "SetCustomArguments can only be called when business flow is running !")
    return false
  end
  local custom_args_count = select("#", ...)
  if custom_args_count < 1 then
    return false
  end
  if self.CustomArguments ~= nil then
    _SP.SPUtil.ResetTable(self.CustomArguments)
  else
    rawset(self, "CustomArguments", self:BorrowTempTable())
  end
  if self.CustomArguments == nil then
    return false
  end
  for i = 1, custom_args_count do
    self.CustomArguments[i] = select(i, ...)
  end
  return true
end

function BusinessContext:AppendCustomArguments(...)
  if self.CustomArguments == nil then
    return self:SetCustomArguments(...)
  end
  if not self:IsRunning() then
    self:LogWarn(false, "SetCustomArguments can only be called when business flow is running !")
    return false
  end
  local custom_args_count = select("#", ...)
  if custom_args_count < 1 then
    self:LogWarn(false, "No custom argument found !")
    return false
  end
  for i = 1, custom_args_count do
    self.CustomArguments[#self.CustomArguments + 1] = select(i, ...)
  end
  return true
end

function BusinessContext:ChangeStep(step_index)
  local step = self.Flow.StepList[step_index]
  if nil == step then
    self:LogWarn(true, "Step not found by index %s", tostring(step_index))
    return false
  end
  self:Log(true, "Change to step %s", step.Name)
  self.StepIndex = step_index
  if nil ~= self.ActionStateMap then
    self:ReturnTempTable(self.ActionStateMap)
    rawset(self, "ActionStateMap", nil)
  end
  for _, action in ipairs(step.ActionList) do
    if nil == self.ActionStateMap then
      rawset(self, "ActionStateMap", self:BorrowTempTable())
    end
    if nil ~= self.ActionStateMap then
      self.ActionStateMap[action.Name] = BusinessState.None
    end
  end
  if nil ~= self.ActionElapsedMap then
    self:ReturnTempTable(self.ActionElapsedMap)
    rawset(self, "ActionElapsedMap", nil)
  end
  for _, action in ipairs(step.ActionList) do
    if action:IsTimeLimited() then
      if nil == self.ActionElapsedMap then
        rawset(self, "ActionElapsedMap", self:BorrowTempTable())
      end
      if nil ~= self.ActionElapsedMap then
        self.ActionElapsedMap[action.Name] = 0
      end
    end
  end
  return true
end

function BusinessContext:GetCurrentStepName()
  local step = self.Flow.StepList[self.StepIndex]
  return nil ~= step and step.Name or "None"
end

function BusinessContext:IsCurrentStep(step_name)
  local step = self.Flow.StepList[self.StepIndex]
  return nil ~= step and step.Name == step_name
end

function BusinessContext:GetStateString(state)
  return type(state) == "number" and BusinessStateToString[state] or tostring(state)
end

function BusinessContext:GetActionState(action_name)
  return self.ActionStateMap ~= nil and self.ActionStateMap[action_name] or nil
end

function BusinessContext:SetActionState(action_name, action_state)
  if self.ActionStateMap == nil then
    self:LogWarn(false, "ActionStateMap is nil !")
    return false
  end
  local state = self.ActionStateMap[action_name]
  if nil == state then
    self:LogWarn(false, "Action state not found by name %s !", action_name)
    return false
  end
  self:Log(false, "Action %s state change from %s to %s", action_name, self:GetStateString(state), self:GetStateString(action_state))
  self.ActionStateMap[action_name] = action_state
  return true
end

function BusinessContext:GetActionElapsed(action_name)
  return self.ActionElapsedMap ~= nil and self.ActionElapsedMap[action_name] or -1
end

function BusinessContext:AddActionElapsed(action, delta_time)
  if nil == action then
    self:LogWarn(false, "Action is nil !")
    return false
  end
  if not action:IsTimeLimited() then
    self:LogWarn(false, "Action %s is not time limited !", action.Name)
    return false
  end
  if nil == self.ActionElapsedMap then
    self:LogWarn(false, "ActionElapsedMap is nil !")
    return false
  end
  local elapsed = self.ActionElapsedMap[action.Name]
  if nil == elapsed then
    self:LogWarn(false, "Action elapsed not found by name %s !", action.Name)
    return false
  end
  elapsed = elapsed + delta_time
  self.ActionElapsedMap[action.Name] = elapsed
  return elapsed >= action.Timeout
end

function BusinessContext:BorrowTempTable(no_log)
  return self.TempTablePool:BorrowTempTable(not self.Flow.VerboseLog or no_log)
end

function BusinessContext:ReturnTempTable(temp_table, no_log)
  self.TempTablePool:ReturnTempTable(temp_table, not self.Flow.VerboseLog or no_log)
end

function BusinessContext:Reset()
  self.StepIndex = 0
  if self.ActionStateMap ~= nil then
    self:ReturnTempTable(self.ActionStateMap)
    rawset(self, "ActionStateMap", nil)
  end
  if nil ~= self.ActionElapsedMap then
    self:ReturnTempTable(self.ActionElapsedMap)
    rawset(self, "ActionElapsedMap", nil)
  end
  if nil ~= self.CustomArguments then
    self:ReturnTempTable(self.CustomArguments)
    rawset(self, "CustomArguments", nil)
  end
end

function BusinessContext:ToString()
  if not self:IsRunning() then
    return string.format("[BusinessFlow] Name: %s, CurrentStep: None, CurrentActions: { None }, VerboseLog: %s", self.Flow.Name, tostring(self.Flow.VerboseLog))
  end
  local step = self.Flow.StepList[self.StepIndex]
  if nil == step then
    return string.format("[BusinessFlow] Name: %s, CurrentStep: None, CurrentActions: { None }, VerboseLog: %s", self.Flow.Name, tostring(self.Flow.VerboseLog))
  end
  for _, action in ipairs(step.ActionList) do
    local state = nil ~= self.ActionStateMap and self.ActionStateMap[action.Name] or -1
    local state_str = BusinessStateToString[state]
    if nil ~= state_str then
      self.TempTable[#self.TempTable + 1] = string.format("%s(%s)", action.Name, state_str)
    end
  end
  local action_list_str = table.concat(self.TempTable, ", ")
  _SP.SPUtil.ResetTable(self.TempTable)
  return string.format("[BusinessFlow] Name: %s, CurrentStep: %s, CurrentActions: { %s }, VerboseLog: %s", self.Flow.Name, step.Name, action_list_str, tostring(self.Flow.VerboseLog))
end

local BusinessAction = {}
BusinessAction.__metatable = false
BusinessAction.__index = BusinessAction

function BusinessAction:__newindex(key, value)
  _SP.Logger.LogWarn("[BusinessAction] Can't add new member (key = %s, value = %s) !", tostring(key), tostring(value))
end

function BusinessAction:__tostring()
  return self.Name
end

function BusinessAction.New(owner, name, lua_object, execute_callback, timeout, ...)
  if nil == owner then
    _SP.Logger.LogError("[BusinessAction] Invalid owner step !")
    return nil
  end
  if _SP.SPUtil.IsNullOrEmpty(name) then
    _SP.Logger.LogError("[BusinessAction] Invalid action name !")
    return nil
  end
  if nil == lua_object then
    _SP.Logger.LogError("[BusinessAction] Invalid lua object !")
    return nil
  end
  if type(execute_callback) ~= "function" then
    _SP.Logger.LogError("[BusinessAction] Invalid execute callback !")
    return nil
  end
  local instance = {
    Owner = owner,
    Name = name,
    LuaObject = lua_object,
    ExecuteCallback = execute_callback,
    Timeout = timeout or -1
  }
  local custom_args_count = select("#", ...)
  if custom_args_count > 0 then
    instance.CustomArguments = owner.Owner.Context:BorrowTempTable()
    for i = 1, custom_args_count do
      instance.CustomArguments[i] = select(i, ...)
    end
  end
  setmetatable(instance, BusinessAction)
  return instance
end

function BusinessAction:GetContext()
  local step = self.Owner
  local flow = step.Owner
  local context = flow.Context
  return flow, step, context
end

function BusinessAction:BuildCustomArguments(context)
  local argument_list
  if context.CustomArguments ~= nil then
    for _, argument in ipairs(context.CustomArguments) do
      if nil == argument_list then
        argument_list = context:BorrowTempTable()
      end
      argument_list[#argument_list + 1] = argument
    end
  end
  if self.CustomArguments ~= nil then
    for _, argument in ipairs(self.CustomArguments) do
      if nil == argument_list then
        argument_list = context:BorrowTempTable()
      end
      argument_list[#argument_list + 1] = argument
    end
  end
  return argument_list
end

function BusinessAction:NeedTick()
  return self.TickCallback ~= nil or self:IsTimeLimited()
end

function BusinessAction:RegisterTick(tick_callback)
  if type(tick_callback) ~= "function" then
    _SP.Logger.LogError("[BusinessAction] Invalid tick callback !")
    return false
  end
  rawset(self, "TickCallback", tick_callback)
  return true
end

function BusinessAction:IsTimeLimited()
  return self.Timeout >= 0
end

function BusinessAction:RegisterTimeout(timeout_callback)
  if type(timeout_callback) ~= "function" then
    _SP.Logger.LogError("[BusinessAction] Invalid timeout callback !")
    return false
  end
  if not self:IsTimeLimited() then
    _SP.Logger.LogWarn("[BusinessAction] Can't register timeout callback because action %s is not time limited !", self.Name)
    return false
  end
  rawset(self, "TimeoutCallback", timeout_callback)
  return true
end

function BusinessAction:Execute()
  local flow, step, context = self:GetContext()
  if not context:IsCurrentStep(step.Name) then
    context:LogWarn(false, "Can't execute action %s because current step is not %s", self.Name, step.Name)
    return false
  end
  local action_state = context:GetActionState(self.Name)
  if action_state ~= BusinessState.None then
    context:LogWarn(false, "Can't execute action %s because current state is %s", self.Name, context:GetStateString(action_state))
    return false
  end
  context:Log(true, "ExecuteAction: %s", self.Name)
  context:SetActionState(self.Name, BusinessState.Execute)
  local custom_arguments = self:BuildCustomArguments(context)
  if nil ~= custom_arguments then
    self.ExecuteCallback(self.LuaObject, flow, step.Name, self.Name, table.unpack(custom_arguments))
    context:ReturnTempTable(custom_arguments)
  else
    self.ExecuteCallback(self.LuaObject, flow, step.Name, self.Name)
  end
  return true
end

function BusinessAction:OnTick(delta_time)
  local flow, step, context = self:GetContext()
  if self.TickCallback ~= nil and context:IsCurrentStep(step.Name) and context:GetActionState(self.Name) == BusinessState.Execute then
    local elapsed = context:GetActionElapsed(self.Name)
    local custom_arguments = self:BuildCustomArguments(context)
    if nil ~= custom_arguments then
      self.TickCallback(self.LuaObject, delta_time, flow, step.Name, self.Name, table.unpack(custom_arguments))
      context:ReturnTempTable(custom_arguments)
    else
      self.TickCallback(self.LuaObject, delta_time, flow, step.Name, self.Name)
    end
  end
  if self:IsTimeLimited() and context:IsCurrentStep(self.Owner.Name) and context:GetActionState(self.Name) == BusinessState.Execute and context:AddActionElapsed(self, delta_time) then
    self:OnTimeout()
  end
end

function BusinessAction:OnFinish()
  local flow, step, context = self:GetContext()
  if not context:IsCurrentStep(step.Name) then
    context:LogWarn(false, "Can't finish action %s because current step is not %s", self.Name, step.Name)
    return false
  end
  local action_state = context:GetActionState(self.Name)
  if action_state ~= BusinessState.Execute then
    context:LogWarn(false, "Can't finish action %s because current state is %s", self.Name, context:GetStateString(action_state))
    return false
  end
  context:Log(true, "FinishAction: %s, FinishReason: Manual", self.Name)
  step:OnActionFinish(self.Name)
  return true
end

function BusinessAction:OnTimeout()
  local flow, step, context = self:GetContext()
  if not context:IsCurrentStep(step.Name) then
    context:LogWarn(false, "Can't finish action %s because current step is not %s", self.Name, step.Name)
    return false
  end
  local action_state = context:GetActionState(self.Name)
  if action_state ~= BusinessState.Execute then
    context:LogWarn(false, "Can't finish action %s because current state is %s", self.Name, context:GetStateString(action_state))
    return false
  end
  context:Log(true, "FinishAction: %s, FinishReason: Timeout", self.Name)
  if self.TimeoutCallback ~= nil then
    local custom_arguments = self:BuildCustomArguments(context)
    if nil ~= custom_arguments then
      self.TimeoutCallback(self.LuaObject, flow, step.Name, self.Name, table.unpack(custom_arguments))
      context:ReturnTempTable(custom_arguments)
    else
      self.TimeoutCallback(self.LuaObject, flow, step.Name, self.Name)
    end
  end
  step:OnActionFinish(self.Name)
  return true
end

local BusinessStep = {}
BusinessStep.__metatable = false
BusinessStep.__index = BusinessStep

function BusinessStep:__newindex(key, value)
  _SP.Logger.LogWarn("[BusinessStep] Can't add new member (key = %s, value = %s) !", tostring(key), tostring(value))
end

function BusinessStep:__tostring()
  return self.Name
end

function BusinessStep.New(owner, name)
  if nil == owner then
    _SP.Logger.LogError("[BusinessStep] Invalid owner flow !")
    return nil
  end
  if _SP.SPUtil.IsNullOrEmpty(name) then
    _SP.Logger.LogError("[BusinessStep] Invalid action name !")
    return nil
  end
  local instance = setmetatable({
    Owner = owner,
    Name = name,
    ActionList = {}
  }, BusinessStep)
  return instance
end

function BusinessStep:GetAction(action_name)
  for _, action in ipairs(self.ActionList) do
    if action.Name == action_name then
      return action
    end
  end
  return nil
end

function BusinessStep:EnqueueAction(action)
  self.ActionList[#self.ActionList + 1] = action
end

function BusinessStep:Execute()
  local context = self.Owner.Context
  for _, action in ipairs(self.ActionList) do
    if context:IsCurrentStep(self.Name) then
      action:Execute()
    else
      break
    end
  end
end

function BusinessStep:OnTick(delta_time)
  local context = self.Owner.Context
  for _, action in ipairs(self.ActionList) do
    if context:IsCurrentStep(self.Name) and action:NeedTick() then
      action:OnTick(delta_time)
    else
      break
    end
  end
end

function BusinessStep:OnActionFinish(action_name)
  local context = self.Owner.Context
  if not context:IsCurrentStep(self.Name) then
    return
  end
  context:SetActionState(action_name, BusinessState.Finish)
  for _, action in ipairs(self.ActionList) do
    if context:GetActionState(action.Name) ~= BusinessState.Finish then
      return
    end
  end
  context:Log(true, "FinishStep: %s", self.Name)
  self.Owner:OnStepFinish(self.Name)
end

local BusinessFlow = {}
BusinessFlow.__metatable = false
BusinessFlow.__index = BusinessFlow

function BusinessFlow:__newindex(key, value)
  _SP.Logger.LogWarn("[BusinessFlow] Can't add new member (key = %s, value = %s) !", tostring(key), tostring(value))
end

function BusinessFlow:__tostring()
  return self:ToString()
end

BusinessFlow.FinalStepName = "FinalStep"
BusinessFlow.FinalActionName = "FinalAction"

function BusinessFlow.New(name, custom_temp_table_pool)
  local instance = {
    Name = name or "BusinessFlow",
    StepList = {},
    VerboseLog = false
  }
  instance.Context = BusinessContext.New(instance, custom_temp_table_pool)
  setmetatable(instance, BusinessFlow)
  return instance
end

function BusinessFlow:RegisterStep(step_name, lua_object, callback, timeout, ...)
  for _, existing_step in ipairs(self.StepList) do
    if existing_step.Name == step_name then
      _SP.Logger.LogError("[BusinessFlow] Name: %s, Error: Can't register same step %s with default action ! Please call interface \"BusinessFlow:RegisterStepAction\".", self.Name, step_name)
      return false
    end
  end
  return self:RegisterStepAction(step_name, "Default", lua_object, callback, timeout, ...)
end

function BusinessFlow:RegisterStepAction(step_name, action_name, lua_object, callback, timeout, ...)
  for _, existing_step in ipairs(self.StepList) do
    if existing_step.Name == step_name then
      if BusinessFlow.FinalStepName == step_name then
        _SP.Logger.LogError("[BusinessFlow] Name: %s, Error: Final step can only have one default action !", self.Name)
        return false
      end
      if existing_step:GetAction(action_name) ~= nil then
        _SP.Logger.LogError("[BusinessFlow] Name: %s, Error: Action called %s is already in step %s !", self.Name, action_name, step_name)
        return false
      end
      local action = BusinessAction.New(existing_step, action_name, lua_object, callback, timeout, ...)
      if nil ~= action then
        existing_step:EnqueueAction(action)
        if self.VerboseLog then
          _SP.Logger.LogWithGFrameNumber("[BusinessFlow] Name: %s, Message: Action %s has been successfully registered to step %s !", self.Name, action_name, step_name)
        end
      end
      return true
    end
  end
  local new_step = BusinessStep.New(self, step_name)
  if nil == new_step then
    return false
  end
  local action = BusinessAction.New(new_step, action_name, lua_object, callback, timeout, ...)
  if nil == action then
    return false
  end
  new_step:EnqueueAction(action)
  local final_step = self.StepList[#self.StepList]
  if nil ~= final_step and final_step.Name == BusinessFlow.FinalStepName then
    self.StepList[#self.StepList] = new_step
    self.StepList[#self.StepList + 1] = final_step
  else
    self.StepList[#self.StepList + 1] = new_step
  end
  if self.VerboseLog then
    _SP.Logger.LogWithGFrameNumber("[BusinessFlow] Name: %s, Message: Step %s has been successfully created with the first action named %s !", self.Name, step_name, action_name)
  end
  return true
end

function BusinessFlow:RegisterStepTick(step_name, callback)
  return self:RegisterStepActionTick(step_name, "Default", callback)
end

function BusinessFlow:RegisterStepActionTick(step_name, action_name, callback)
  if step_name == BusinessFlow.FinalStepName then
    _SP.Logger.LogError("[BusinessFlow] Name: %s, Error: Can't register tick callback to final step !", self.Name)
    return false
  end
  local step
  for _, existing_step in ipairs(self.StepList) do
    if existing_step.Name == step_name then
      step = existing_step
      break
    end
  end
  if nil == step then
    _SP.Logger.LogError("[BusinessFlow] Name: %s, Error: Step %s not found ! Please call interface \"BusinessFlow:RegisterStep\" or \"BusinessFlow:RegisterStepAction\" first.", self.Name, step_name)
    return false
  end
  local action = step:GetAction(action_name)
  if nil == action then
    _SP.Logger.LogError("[BusinessFlow] Name: %s, Error: Action %s not found in step %s ! Please call interface \"BusinessFlow:RegisterStep\" or \"BusinessFlow:RegisterStepAction\" first.", self.Name, action_name, step_name)
    return false
  end
  return action:RegisterTick(callback)
end

function BusinessFlow:RegisterStepTimeout(step_name, callback)
  return self:RegisterStepActionTimeout(step_name, "Default", callback)
end

function BusinessFlow:RegisterStepActionTimeout(step_name, action_name, callback)
  if step_name == BusinessFlow.FinalStepName then
    _SP.Logger.LogError("[BusinessFlow] Name: %s, Error: Can't register timeout callback to final step !", self.Name)
    return false
  end
  local step
  for _, existing_step in ipairs(self.StepList) do
    if existing_step.Name == step_name then
      step = existing_step
      break
    end
  end
  if nil == step then
    _SP.Logger.LogError("[BusinessFlow] Name: %s, Error: Step %s not found ! Please call interface \"BusinessFlow:RegisterStep\" or \"BusinessFlow:RegisterStepAction\" first.", self.Name, step_name)
    return false
  end
  local action = step:GetAction(action_name)
  if nil == action then
    _SP.Logger.LogError("[BusinessFlow] Name: %s, Error: Action %s not found in step %s ! Please call interface \"BusinessFlow:RegisterStep\" or \"BusinessFlow:RegisterStepAction\" first.", self.Name, action_name, step_name)
    return false
  end
  return action:RegisterTimeout(callback)
end

function BusinessFlow:RegisterFinal(lua_object, callback, ...)
  return self:RegisterStepAction(BusinessFlow.FinalStepName, BusinessFlow.FinalActionName, lua_object, callback, 0, ...)
end

function BusinessFlow:Execute(...)
  local context = self.Context
  if #self.StepList < 1 then
    context:LogError(true, "No step registered !")
    return false
  end
  if not context:Execute(1, ...) then
    return false
  end
  self.StepList[1]:Execute()
  return true
end

function BusinessFlow:IsRunning()
  return self.Context:IsRunning()
end

function BusinessFlow:SetCustomArguments(...)
  return self.Context:SetCustomArguments(...)
end

function BusinessFlow:AppendCustomArguments(...)
  return self.Context:AppendCustomArguments(...)
end

function BusinessFlow:Tick(delta_time)
  local step = self.StepList[self.Context.StepIndex]
  if nil ~= step then
    self.Context:Log(false, "Tick")
    step:OnTick(delta_time)
  end
end

function BusinessFlow:GetCurrentStepName()
  return self.Context:GetCurrentStepName()
end

function BusinessFlow:IsCurrentStep(step_name)
  return self.Context:IsCurrentStep(step_name)
end

function BusinessFlow:HasFinalStep()
  local final_step = self.StepList[#self.StepList]
  return nil ~= final_step and final_step.Name == BusinessFlow.FinalStepName
end

function BusinessFlow:IsCurrentFinalStep()
  return self.Context:IsCurrentStep(BusinessFlow.FinalStepName)
end

function BusinessFlow:GetStepActionElapsed(step_name, action_name)
  return self:IsCurrentStep(step_name) and self.Context:GetActionElapsed(action_name) or -1
end

function BusinessFlow:IsStepActionRunning(step_name, action_name)
  if not self:IsCurrentStep(step_name) then
    return false
  end
  local action_state = self.Context:GetActionState(action_name)
  return action_state == BusinessState.Execute
end

function BusinessFlow:IsStepActionFinish(step_name, action_name)
  if not self:IsCurrentStep(step_name) then
    return false
  end
  local action_state = self.Context:GetActionState(action_name)
  return action_state == BusinessState.Finish
end

function BusinessFlow:OnStepActionFinish(step_name, action_name)
  local context = self.Context
  local step = self.StepList[context.StepIndex]
  if nil == step or step.Name ~= step_name then
    context:LogWarn(false, "Can't finish action %s because current step is not %s", action_name, step_name)
    return
  end
  local action = step:GetAction(action_name)
  if nil == action then
    context:LogWarn(false, "Can't finish action %s because it is not in step %s", action_name, step_name)
    return
  end
  action:OnFinish()
end

function BusinessFlow:OnStepFinish(step_name)
  local context = self.Context
  if not context:IsCurrentStep(step_name) then
    context:LogWarn(false, "Can't finish step because current step is not %s", step_name)
    return
  end
  local step_index = context.StepIndex
  local step_count = #self.StepList
  if step_index < step_count then
    for i = step_index + 1, step_count do
      if context:ChangeStep(i) then
        self.StepList[i]:Execute()
        return
      end
    end
    self:OnFlowFinish("Failure")
  else
    self:OnFlowFinish("Success")
  end
end

function BusinessFlow:OnFlowFinish(result)
  local context = self.Context
  if not context:IsRunning() then
    return
  end
  context:Log(true, "FinishFlow: %s", result or "Abort")
  if not self:HasFinalStep() then
    context:Reset()
    return
  end
  if not self:IsCurrentFinalStep() then
    local step_index = #self.StepList
    if context:ChangeStep(step_index) then
      self.StepList[step_index]:Execute()
    else
      context:Reset()
      return
    end
  end
  if self:IsCurrentFinalStep() then
    context:Reset()
  end
end

function BusinessFlow:EnableVerboseLog(state)
  self.VerboseLog = state
end

function BusinessFlow:ToString()
  return self.Context:ToString()
end

return BusinessFlow
