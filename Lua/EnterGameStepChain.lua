local EnterGameStepChain = {}
EnterGameStepChain.__index = EnterGameStepChain

function EnterGameStepChain.New(params)
  local self = setmetatable({}, EnterGameStepChain)
  self.steps = params.steps
  self.owner = params.owner
  self.onAllPassed = params.onAllPassed
  self.onFailed = params.onFailed
  self.onBeforeStep = params.onBeforeStep
  self.cursor = 0
  self.running = false
  return self
end

function EnterGameStepChain:IsRunning()
  return self.running == true
end

function EnterGameStepChain:GetCurrentStep()
  if not self.running then
    return nil
  end
  return self.steps[self.cursor]
end

function EnterGameStepChain:Run()
  if self.running then
    _SP.Logger.LogWarn("[LoginProcedure] EnterGameStepChain:Run already running, ignored")
    return
  end
  _SP.Logger.Log("[LoginProcedure] EnterGameStepChain:Run steps=" .. tostring(#self.steps))
  self.running = true
  self.cursor = 0
  self:Advance()
end

function EnterGameStepChain:Advance()
  while self.running do
    local step = self.steps[self.cursor + 1]
    if nil == step then
      self.running = false
      _SP.Logger.Log("[LoginProcedure] EnterGameStepChain:Advance all steps passed")
      self.onAllPassed(self.owner)
      return
    end
    if not self.onBeforeStep(self.owner, step.Name) then
      _SP.Logger.Log("[LoginProcedure] EnterGameStepChain:Advance halted by gate before step " .. tostring(step.Name))
      self.running = false
      return
    end
    self.cursor = self.cursor + 1
    if not step:TryPass(self) then
      if self.running then
        _SP.Logger.Log("[LoginProcedure] EnterGameStepChain:Advance suspended at step " .. tostring(step.Name))
      end
      return
    end
    _SP.Logger.Log("[LoginProcedure] EnterGameStepChain:Advance step passed: " .. tostring(step.Name))
  end
end

function EnterGameStepChain:OnStepPassed(step)
  if not self.running then
    _SP.Logger.LogWarn("[LoginProcedure] EnterGameStepChain:OnStepPassed dropped, chain not running: " .. tostring(step.Name))
    return
  end
  if self.steps[self.cursor] ~= step then
    _SP.Logger.LogWarn("[LoginProcedure] EnterGameStepChain:OnStepPassed dropped as out-of-order: " .. tostring(step.Name))
    return
  end
  _SP.Logger.Log("[LoginProcedure] EnterGameStepChain:OnStepPassed " .. tostring(step.Name))
  self:Advance()
end

function EnterGameStepChain:OnStepFailed(step, textId, errorCode)
  if not self.running then
    _SP.Logger.LogWarn("[LoginProcedure] EnterGameStepChain:OnStepFailed dropped, chain not running: " .. tostring(step.Name))
    return
  end
  _SP.Logger.LogError(string.format("[LoginProcedure] EnterGameStepChain:OnStepFailed step=%s textId=%s", tostring(step.Name), tostring(textId)))
  self.running = false
  self.onFailed(self.owner, textId, errorCode)
end

function EnterGameStepChain:Cancel()
  self.running = false
  self.cursor = 0
  for i = 1, #self.steps do
    self.steps[i]:Cancel()
  end
end

function EnterGameStepChain:Tick(deltaTime)
  local step = self:GetCurrentStep()
  if nil ~= step and nil ~= step.Tick then
    step:Tick(deltaTime)
  end
end

function EnterGameStepChain:OnReconnecting()
  local step = self:GetCurrentStep()
  if nil ~= step and nil ~= step.OnReconnecting then
    step:OnReconnecting()
  end
end

function EnterGameStepChain:OnReestablished()
  local step = self:GetCurrentStep()
  if nil ~= step and nil ~= step.OnReestablished then
    step:OnReestablished(self)
  end
end

return EnterGameStepChain
