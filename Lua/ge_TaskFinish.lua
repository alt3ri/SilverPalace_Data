local ge_TaskFinish = _SP.MakeClass("Module/CommonSubModule/SubModule_Guide/GuideEvents/ge_ScriptBase")
local t_insert = table.insert

function ge_TaskFinish:OnInitialize()
  self._task_id_to_subscriptions = {}
end

function ge_TaskFinish:Subscribe(subscription_id, table_cfg)
  local _task_step_id = tonumber(table_cfg) or 0
  if not self._task_id_to_subscriptions[_task_step_id] then
    self._task_id_to_subscriptions[_task_step_id] = {}
  end
  t_insert(self._task_id_to_subscriptions[_task_step_id], subscription_id)
end

function ge_TaskFinish:UnSubscribe(subscription_id)
  for _, subscription_ids in pairs(self._task_id_to_subscriptions) do
    for i, id in ipairs(subscription_ids) do
      if id == subscription_id then
        table.remove(subscription_ids, i)
        break
      end
    end
  end
end

function ge_TaskFinish:OnActivate()
  self.Super.Super.OnActivate(self)
  if next(self._task_id_to_subscriptions) == nil then
    self:Warning("\230\178\161\230\156\137\233\133\141\231\189\174\228\187\187\228\189\149\228\187\187\229\138\161\231\187\147\230\157\159\230\157\161\228\187\182\232\174\162\233\152\133\239\188\140\228\186\139\228\187\182\232\132\154\230\156\172\230\151\160\233\156\128\229\144\175\229\138\168")
    return
  end
  local TaskModule = self:GetOtherSubModule("GameTaskSystem")
  if not TaskModule then
    _SP.Logger.LogWarn("ge_TaskFinish:OnActivate:TaskModule is nil")
    return
  end
  self.TaskInfoSystem = TaskModule:GetSubModuleSystem("TaskInfoSystem")
  if not self.TaskInfoSystem then
    return
  end
  self.OnTaskFinishHandle = self.TaskInfoSystem.MultiCastDelegate_OnTaskFinished:Register(self, self.OnTaskFinish)
end

function ge_TaskFinish:OnDeactivate()
  self.Super.Super.OnDeactivate(self)
  if self.OnTaskFinishHandle then
    self.TaskInfoSystem.MultiCastDelegate_OnTaskFinished:UnRegister(self.OnTaskFinishHandle)
  end
  self.OnTaskFinishHandle = nil
end

function ge_TaskFinish:OnTaskFinish(TaskType, TaskID)
  if not self.isActive then
    return
  end
  local to_remove_lv = {}
  for task_id, subscription_ids in pairs(self._task_id_to_subscriptions) do
    if TaskID == task_id then
      for _, subscription_id in ipairs(subscription_ids) do
        self:NotifyListeners(subscription_id)
        self:Log(string.format("\228\187\187\229\138\161\231\187\147\230\157\159 %d %s", task_id, self:GetSubscriptionLogContext(subscription_id)))
      end
      t_insert(to_remove_lv, task_id)
    end
  end
  for _, lv in ipairs(to_remove_lv) do
    self._task_id_to_subscriptions[lv] = nil
  end
end

function ge_TaskFinish:Cleanup()
  self.Super.Super.Cleanup(self)
  self._task_id_to_subscriptions = {}
end

return ge_TaskFinish
