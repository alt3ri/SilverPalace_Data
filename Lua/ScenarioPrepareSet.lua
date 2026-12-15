local ScenarioPrepareSet = _SP.LuaClass()
ScenarioPrepareSet.PrepareType = {
  None = 0,
  Prepare = 1,
  Queue = 2
}

function ScenarioPrepareSet:OnConstruct(ScenarioType, MaxPreparedCount)
  self.ScenarioType = ScenarioType
  self.AllPrepareTask = {}
  self.ScenarioQueue = _SP.BaseType.LuaQueue:new()
  self.PreparedScenarios = _SP.BaseType.LuaLRUMaker.New(MaxPreparedCount or 0)
  self.ScenarioModule = _SP.ModuleManager.CurrentModule.SubModules.ScenarioModule
end

function ScenarioPrepareSet:GetMaxPreparedCount()
  return self.PreparedScenarios:GetCapacity()
end

function ScenarioPrepareSet:IsFull()
  return self.PreparedScenarios:IsFull()
end

function ScenarioPrepareSet:IsEmpty()
  return self.PreparedScenarios:IsEmpty()
end

function ScenarioPrepareSet:Add(Params)
  local ScenarioInstanceID = Params.ScenarioInstanceID
  if self.AllPrepareTask[ScenarioInstanceID] ~= nil then
    self:_Log(string.format("ScenarioPrepareSet:Add Scenario Existed\239\188\140ScenarioType\239\188\154%d\239\188\140ScenarioInstanceID\239\188\154%d", self.ScenarioType, ScenarioInstanceID))
    return ScenarioPrepareSet.PrepareType.None
  end
  local PrepareTask = {PlayerParams = Params, bValid = true}
  self.AllPrepareTask[ScenarioInstanceID] = PrepareTask
  if self:IsFull() then
    self:_Log(string.format("ScenarioPrepareSet:Add Prepared Scenarios Full\239\188\140Add to Queue\239\188\140ScenarioType\239\188\154%d\239\188\140ScenarioInstanceID\239\188\154%d", self.ScenarioType, ScenarioInstanceID))
    self.ScenarioQueue:Enqueue(PrepareTask)
    return ScenarioPrepareSet.PrepareType.Queue
  end
  self.PreparedScenarios:Set(ScenarioInstanceID, true)
  self:_Log(string.format("ScenarioPrepareSet:Add Prepared Scenario Success\239\188\140ScenarioType\239\188\154%d\239\188\140ScenarioInstanceID\239\188\154%d", self.ScenarioType, ScenarioInstanceID))
  return ScenarioPrepareSet.PrepareType.Prepare
end

function ScenarioPrepareSet:Remove(ScenarioInstanceID)
  local Task = self.AllPrepareTask[ScenarioInstanceID]
  if nil == Task then
    return nil
  end
  self.AllPrepareTask[ScenarioInstanceID] = nil
  Task.bValid = false
  self.PreparedScenarios:Remove(ScenarioInstanceID)
  self:_Log(string.format("ScenarioPrepareSet:Remove Remove Prepared Scenario Success\239\188\140ScenarioType\239\188\154%d\239\188\140ScenarioInstanceID\239\188\154%d", self.ScenarioType, ScenarioInstanceID))
  if not self:IsFull() then
    while not self.ScenarioQueue:IsEmpty() do
      local QueueTask = self.ScenarioQueue:Dequeue()
      local NextID = QueueTask.PlayerParams.ScenarioInstanceID
      if nil ~= NextID then
        if QueueTask.bValid then
          self:_Log(string.format("ScenarioPrepareSet:Remove Remove Prepared Scenario from Queue Success\239\188\140ScenarioType\239\188\154%d\239\188\140ScenarioInstanceID\239\188\154%d is Valid", self.ScenarioType, NextID))
          self.PreparedScenarios:Set(QueueTask.PlayerParams.ScenarioInstanceID, true)
          return QueueTask.PlayerParams
        else
          self:_Log(string.format("ScenarioPrepareSet:Remove Remove Prepared Scenario from Queue Success\239\188\140ScenarioType\239\188\154%d\239\188\140ScenarioInstanceID\239\188\154%d is Invalid", self.ScenarioType, NextID))
        end
      else
        self:_Log(string.format("ScenarioPrepareSet:Remove Remove Prepared Scenario from Queue Success\239\188\140ScenarioType\239\188\154%d\239\188\140ScenarioInstanceID is nil", self.ScenarioType))
      end
    end
  end
  return nil
end

function ScenarioPrepareSet:SwitchMaxPreparedCount(MaxPreparedCount)
  MaxPreparedCount = MaxPreparedCount or 0
  local CurrentMaxPreparedCount = self.PreparedScenarios:GetCapacity()
  if CurrentMaxPreparedCount == MaxPreparedCount then
    self:_Log(string.format("ScenarioPrepareSet:SwitchMaxPreparedCount Max Prepared Count Unchanged\239\188\140ScenarioType\239\188\154%d\239\188\140Max Prepared Count\239\188\154%d", self.ScenarioType, MaxPreparedCount))
    return nil, nil
  end
  local Params, InstanceIDs
  if MaxPreparedCount > CurrentMaxPreparedCount and not self.ScenarioQueue:IsEmpty() then
    Params = {}
    local Count = MaxPreparedCount - CurrentMaxPreparedCount
    while not self.ScenarioQueue:IsEmpty() and Count > 0 do
      local Task = self.ScenarioQueue:Dequeue()
      if nil == Task or not Task.bValid then
        local ScenarioInstanceID = -1
        if nil ~= Task and nil ~= Task.PlayerParams then
          ScenarioInstanceID = Task.PlayerParams.ScenarioInstanceID
        end
        self:_Log(string.format("ScenarioPrepareSet:SwitchMaxPreparedCount Cached Scenario not exist or invalid\239\188\140ScenarioType\239\188\154%d\239\188\140ScenarioInstanceID\239\188\154%d", self.ScenarioType or -1, ScenarioInstanceID or -1))
      else
        table.insert(Params, Task.PlayerParams)
      end
      Count = Count - 1
    end
  elseif MaxPreparedCount < CurrentMaxPreparedCount and not self.PreparedScenarios:IsEmpty() then
    InstanceIDs = {}
    local Count = CurrentMaxPreparedCount - MaxPreparedCount
    while Count > 0 and not self.PreparedScenarios:IsEmpty() do
      local InstanceID, _ = self.PreparedScenarios:RemoveLast()
      local Task = self.AllPrepareTask[InstanceID]
      if nil == Task or not Task.bValid then
        self:_Log(string.format("ScenarioPrepareSet:SwitchMaxPreparedCount a Cached Scenario not exist or invalid\239\188\140ScenarioType\239\188\154%d\239\188\140ScenarioInstanceID\239\188\154%d", self.ScenarioType or -1, InstanceID or -1))
      else
        self.ScenarioQueue:Enqueue(Task)
        table.insert(InstanceIDs, InstanceID)
      end
      Count = Count - 1
    end
  end
  self.PreparedScenarios:SetCapacity(MaxPreparedCount)
  return Params, InstanceIDs
end

function ScenarioPrepareSet:_Log(Content)
  if self.ScenarioModule.bEnableDebug or self.ScenarioType ~= _SP.DataManager.DataEnumTypeConfig.ScenarioType.D then
    _SP.Logger.Log("[ScenarioPrepareManager ---]" .. Content)
  end
end

function ScenarioPrepareSet:_LogWarning(Content)
  _SP.Logger.LogWarn("[ScenarioPrepareManager ---]" .. Content)
end

function ScenarioPrepareSet:_LogError(Content)
  _SP.Logger.LogError("[ScenarioPrepareManager ---]" .. Content)
end

return ScenarioPrepareSet
