local ScenarioFlow = _SP.LuaClass()
ScenarioFlow.StepState = {
  None = 0,
  Processing = 1,
  Finish = 2,
  TimeOut = 3
}

function ScenarioFlow:OnConstruct(ID, Name, EnableLog)
  self.ID = ID
  self.Name = Name
  self.EnableLog = EnableLog
  self.Step = {}
  self.Immediately = true
end

function ScenarioFlow:Reset()
  self.Step = {}
end

function ScenarioFlow:AddStep(StepType, ExecuteObj, ExecuteFunc, Dependencies, TimeOut)
  if nil == StepType or nil ~= self.Step[StepType] then
    return
  end
  self.Step[StepType] = {
    State = ScenarioFlow.StepState.None,
    ExecuteObj = ExecuteObj,
    Func = ExecuteFunc,
    Dependencies = Dependencies,
    TimeOut = TimeOut or -1,
    ElapsedTime = 0
  }
end

function ScenarioFlow:Run(Immediately)
  self.Immediately = Immediately
  if Immediately then
    self:ExecuteStep(0)
  end
end

function ScenarioFlow:Tick(DeltaTime)
  self:ExecuteStep(DeltaTime)
end

function ScenarioFlow:ExecuteStep(DeltaTime)
  for StepType, StepData in pairs(self.Step) do
    if nil ~= StepData then
      if StepData.State == self.StepState.None then
        local CanExecute = true
        if nil ~= StepData.Dependencies then
          for _, dependency in ipairs(StepData.Dependencies) do
            if self.Step[dependency].State ~= self.StepState.Finish then
              CanExecute = false
              break
            end
          end
        end
        if CanExecute then
          if self.EnableLog then
            _SP.Logger.Log(string.format("ScenarioFlow:ExecuteFlowStep ID %s Name %s StepType %s", self.ID, self.Name, StepType))
          end
          StepData.State = self.StepState.Processing
          if nil ~= StepData.Func and nil ~= StepData.ExecuteObj then
            StepData.Func(StepData.ExecuteObj)
            if self.Immediately == false then
              break
            end
          end
        end
      end
      if StepData.State == self.StepState.Processing and StepData.TimeOut > 0 and DeltaTime > 0 then
        StepData.ElapsedTime = StepData.ElapsedTime + DeltaTime
        if StepData.ElapsedTime > StepData.TimeOut then
          self:SetStepState(StepType, self.StepState.TimeOut)
        end
      end
    end
  end
end

function ScenarioFlow:FinishStep(StepType)
  self:SetStepState(StepType, self.StepState.Finish)
end

function ScenarioFlow:SetStepState(StepType, State)
  if self.EnableLog then
    _SP.Logger.Log(string.format("ScenarioFlow:SetStepState ID %s Name %s StepType %s State %s", self.ID, self.Name, StepType, State))
  end
  local StepData = self.Step[StepType]
  if not StepData then
    return
  end
  StepData.State = State
end

function ScenarioFlow:IsAllDone()
  local AllDone = true
  for StepType, StepData in pairs(self.Step) do
    if nil ~= StepData and StepData.State ~= self.StepState.Finish then
      if self.EnableLog then
        _SP.Logger.Log(string.format("ScenarioFlow:IsAllDone ID %s Name %s StepType %s State %s", self.ID, self.Name, StepType, StepData.State))
      end
      AllDone = false
      break
    end
  end
  return AllDone
end

return ScenarioFlow
