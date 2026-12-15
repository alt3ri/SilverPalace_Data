local ScenarioActionBase = _SP.LuaClass()
ScenarioActionBase.ExecuteStatusEnum = {
  None = 1,
  Processing = 2,
  Finished = 3
}

function ScenarioActionBase:OnConstruct_Base(ComponentInstance, Parameter)
  self.Component = ComponentInstance
  self.Parameter = Parameter
  self:OnConstruct()
end

function ScenarioActionBase:OnConstruct()
  self.CurExecuteStatus = self.ExecuteStatusEnum.None
  self.bNeedTick = false
end

function ScenarioActionBase:GetPlayer()
  return self.Component:GetPlayer()
end

function ScenarioActionBase:Execute()
end

function ScenarioActionBase:IsFinished()
  return self.CurExecuteStatus == self.ExecuteStatusEnum.Finished
end

function ScenarioActionBase:IsNeedTick()
  return self.bNeedTick
end

function ScenarioActionBase:SetFinish()
  self.CurExecuteStatus = self.ExecuteStatusEnum.Finished
end

function ScenarioActionBase:OnReset()
end

function ScenarioActionBase:StartTimeoutTrigger(Duration)
  if nil == Duration or Duration <= 0 then
    self.CurExecuteStatus = self.ExecuteStatusEnum.Finished
    return
  end
  self.ElapsedTime = 0
  self.Duration = Duration
  self.bNeedTick = true
  self.CurExecuteStatus = self.ExecuteStatusEnum.Processing
end

function ScenarioActionBase:Tick(DeltaTime)
  if self.CurExecuteStatus == self.ExecuteStatusEnum.Processing and self.Duration > 0 and DeltaTime > 0 then
    self.ElapsedTime = self.ElapsedTime + DeltaTime
    if self.ElapsedTime >= self.Duration then
      self.CurExecuteStatus = self.ExecuteStatusEnum.Finished
    end
  end
end

return ScenarioActionBase
