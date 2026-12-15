local s_CSM_IS_Pipeline = _SP.LuaClass()

function s_CSM_IS_Pipeline:OnConstruct(InSystem)
  if nil == InSystem then
    _SP.Logger.LogError("s_CSM_IS_Pipeline:OnConstruct InSystem is nil")
  end
  self.InteractiveSystem = InSystem
  self.SubPhaseTemplates = {}
  self.CurrentSubPhaseIndex = 0
  self.ActiveTasks = {}
  self.NameToActive = {}
  self.BootParams = {}
  _SP.Logger.Log("s_CSM_IS_Pipeline:OnConstruct")
end

function s_CSM_IS_Pipeline:AppendTaskToSubPhase(SubPhaseIndex, TaskClass)
  if type(SubPhaseIndex) ~= "number" or SubPhaseIndex <= 0 then
    _SP.Logger.LogError("s_CSM_IS_Pipeline:AppendTaskToSubPhase invalid SubPhaseIndex=%s", tostring(SubPhaseIndex))
    return
  end
  if nil == TaskClass then
    _SP.Logger.LogError("s_CSM_IS_Pipeline:AppendTaskToSubPhase TaskClass is nil for SubPhase=%d", SubPhaseIndex)
    return
  end
  if nil == self.SubPhaseTemplates[SubPhaseIndex] then
    self.SubPhaseTemplates[SubPhaseIndex] = {}
  end
  table.insert(self.SubPhaseTemplates[SubPhaseIndex], TaskClass)
  _SP.Logger.LogFormat("s_CSM_IS_Pipeline:AppendTaskToSubPhase SubPhase=%d, total=%d", SubPhaseIndex, #self.SubPhaseTemplates[SubPhaseIndex])
end

function s_CSM_IS_Pipeline:AppendSubPhase(TaskClasses)
  if nil == TaskClasses or type(TaskClasses) ~= "table" then
    _SP.Logger.LogError("s_CSM_IS_Pipeline:AppendSubPhase TaskClasses is nil or invalid")
    return
  end
  local NewIndex = 1
  for Idx, _ in pairs(self.SubPhaseTemplates) do
    if Idx >= NewIndex then
      NewIndex = Idx + 1
    end
  end
  local NewList = {}
  for _, TC in ipairs(TaskClasses) do
    if nil == TC then
      _SP.Logger.LogError("s_CSM_IS_Pipeline:AppendSubPhase encountered nil TaskClass at SubPhase=%d", NewIndex)
    else
      table.insert(NewList, TC)
    end
  end
  self.SubPhaseTemplates[NewIndex] = NewList
  _SP.Logger.LogFormat("s_CSM_IS_Pipeline:AppendSubPhase SubPhase=%d, count=%d", NewIndex, #NewList)
end

function s_CSM_IS_Pipeline:InsertSubPhase(Index, TaskClasses)
  if type(Index) ~= "number" or Index <= 0 then
    _SP.Logger.LogError("s_CSM_IS_Pipeline:InsertSubPhase invalid Index=%s", tostring(Index))
    return
  end
  if nil == TaskClasses or type(TaskClasses) ~= "table" then
    _SP.Logger.LogError("s_CSM_IS_Pipeline:InsertSubPhase TaskClasses is nil or invalid")
    return
  end
  local MaxIdx = 0
  for Idx, _ in pairs(self.SubPhaseTemplates) do
    if Idx > MaxIdx then
      MaxIdx = Idx
    end
  end
  for i = MaxIdx, Index, -1 do
    self.SubPhaseTemplates[i + 1] = self.SubPhaseTemplates[i]
  end
  local NewList = {}
  for _, TC in ipairs(TaskClasses) do
    if nil == TC then
      _SP.Logger.LogError("s_CSM_IS_Pipeline:InsertSubPhase encountered nil TaskClass at Index=%d", Index)
    else
      table.insert(NewList, TC)
    end
  end
  self.SubPhaseTemplates[Index] = NewList
  _SP.Logger.LogFormat("s_CSM_IS_Pipeline:InsertSubPhase Index=%d count=%d", Index, #NewList)
end

function s_CSM_IS_Pipeline:Reset()
  local ActiveCount = #self.ActiveTasks
  _SP.Logger.LogFormat("s_CSM_IS_Pipeline:Reset CurrentSubPhase=%d, ActiveCount=%d", self.CurrentSubPhaseIndex or -1, ActiveCount)
  for _, task in ipairs(self.ActiveTasks) do
    if nil ~= task then
      if task.OnFinish then
        task:OnFinish()
      else
        _SP.Logger.LogError("s_CSM_IS_Pipeline:Reset task missing OnFinish, Name=%s", tostring(task.Name))
      end
    end
  end
  self.ActiveTasks = {}
  self.NameToActive = {}
  self.CurrentSubPhaseIndex = 0
  self.BootParams = {}
end

function s_CSM_IS_Pipeline:_AdvanceWhileEmpty()
  while 0 == #self.ActiveTasks do
    if not self:AdvanceToNextSubPhase() then
      return false
    end
  end
  return true
end

function s_CSM_IS_Pipeline:Tick(DeltaTime)
  if not self:_AdvanceWhileEmpty() then
    return
  end
  for i = #self.ActiveTasks, 1, -1 do
    local task = self.ActiveTasks[i]
    if nil == task then
      _SP.Logger.LogError("s_CSM_IS_Pipeline:Tick encountered nil task at index=%d", i)
      table.remove(self.ActiveTasks, i)
    else
      task:Update(DeltaTime)
      if task:IsFinished() then
        _SP.Logger.LogFormat("s_CSM_IS_Pipeline:Tick task finished, Name=%s SubPhase=%d", tostring(task.Name), self.CurrentSubPhaseIndex)
        task:OnFinish()
        table.remove(self.ActiveTasks, i)
        if nil ~= task.Name and task.Name ~= "" then
          self.NameToActive[task.Name] = nil
        end
      end
    end
  end
  self:_AdvanceWhileEmpty()
end

function s_CSM_IS_Pipeline:AdvanceToNextSubPhase()
  self.CurrentSubPhaseIndex = self.CurrentSubPhaseIndex + 1
  local templates = self.SubPhaseTemplates[self.CurrentSubPhaseIndex]
  if nil == templates then
    _SP.Logger.LogFormat("s_CSM_IS_Pipeline:AdvanceToNextSubPhase no more templates at index=%d", self.CurrentSubPhaseIndex)
    return false
  end
  _SP.Logger.LogFormat("s_CSM_IS_Pipeline:AdvanceToNextSubPhase index=%d, template_count=%d", self.CurrentSubPhaseIndex, #templates)
  for _, TaskClass in ipairs(templates) do
    if nil == TaskClass then
      _SP.Logger.LogError("s_CSM_IS_Pipeline:AdvanceToNextSubPhase nil TaskClass in SubPhase=%d", self.CurrentSubPhaseIndex)
    else
      local task = TaskClass.New(self.InteractiveSystem, self)
      if nil == task then
        _SP.Logger.LogError("s_CSM_IS_Pipeline:AdvanceToNextSubPhase task instantiation returned nil in SubPhase=%d", self.CurrentSubPhaseIndex)
      elseif task:ShouldRun() then
        _SP.Logger.LogFormat("s_CSM_IS_Pipeline:AdvanceToNextSubPhase task enqueue Name=%s SubPhase=%d", tostring(task.Name), self.CurrentSubPhaseIndex)
        task:OnStart()
        table.insert(self.ActiveTasks, task)
        if nil ~= task.Name and task.Name ~= "" then
          self.NameToActive[task.Name] = task
        end
      else
        _SP.Logger.LogFormat("s_CSM_IS_Pipeline:AdvanceToNextSubPhase task ShouldRun=false, Name=%s SubPhase=%d skipped", tostring(task.Name), self.CurrentSubPhaseIndex)
      end
    end
  end
  return true
end

function s_CSM_IS_Pipeline:HasActiveTask(Name)
  if nil == Name or "" == Name then
    _SP.Logger.LogError("s_CSM_IS_Pipeline:HasActiveTask Name is nil or empty")
    return false
  end
  return nil ~= self.NameToActive[Name]
end

function s_CSM_IS_Pipeline:IsAllEmpty()
  if #self.ActiveTasks > 0 then
    return false
  end
  if self.SubPhaseTemplates[self.CurrentSubPhaseIndex + 1] ~= nil then
    return false
  end
  return true
end

function s_CSM_IS_Pipeline:IsCurrentSubPhaseEmpty()
  return 0 == #self.ActiveTasks
end

function s_CSM_IS_Pipeline:DumpSubPhases()
  local Buffer = {}
  local Keys = {}
  for Idx, _ in pairs(self.SubPhaseTemplates) do
    table.insert(Keys, Idx)
  end
  table.sort(Keys)
  for _, Idx in ipairs(Keys) do
    local Names = {}
    for _, TC in ipairs(self.SubPhaseTemplates[Idx]) do
      table.insert(Names, tostring(TC.DebugName or "?"))
    end
    table.insert(Buffer, string.format("[%d]={%s}", Idx, table.concat(Names, ",")))
  end
  return table.concat(Buffer, " ")
end

function s_CSM_IS_Pipeline:SetTaskBootParam(Name, Key, Value)
  if nil == Name or "" == Name then
    _SP.Logger.LogError("s_CSM_IS_Pipeline:SetTaskBootParam Name is nil or empty")
    return
  end
  if nil == Key then
    _SP.Logger.LogError("s_CSM_IS_Pipeline:SetTaskBootParam Key is nil for Name=%s", tostring(Name))
    return
  end
  if nil == self.BootParams[Name] then
    self.BootParams[Name] = {}
  end
  self.BootParams[Name][Key] = Value
  _SP.Logger.LogFormat("s_CSM_IS_Pipeline:SetTaskBootParam Name=%s Key=%s Value=%s", tostring(Name), tostring(Key), tostring(Value))
end

function s_CSM_IS_Pipeline:ConsumeTaskBootParam(Name, Key)
  if nil == Name or "" == Name then
    _SP.Logger.LogError("s_CSM_IS_Pipeline:ConsumeTaskBootParam Name is nil or empty")
    return nil
  end
  if nil == Key then
    _SP.Logger.LogError("s_CSM_IS_Pipeline:ConsumeTaskBootParam Key is nil for Name=%s", tostring(Name))
    return nil
  end
  local Params = self.BootParams[Name]
  if nil == Params then
    _SP.Logger.LogWarn(string.format("s_CSM_IS_Pipeline:ConsumeTaskBootParam, Params is nil"))
    return nil
  end
  local Value = Params[Key]
  Params[Key] = nil
  _SP.Logger.LogFormat("s_CSM_IS_Pipeline:ConsumeTaskBootParam Name=%s Key=%s Value=%s", tostring(Name), tostring(Key), tostring(Value))
  return Value
end

return s_CSM_IS_Pipeline
