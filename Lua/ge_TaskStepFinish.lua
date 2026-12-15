local ge_TaskStepFinish = _SP.MakeClass("Module/CommonSubModule/SubModule_Guide/GuideEvents/ge_ScriptBase")
local t_insert = table.insert

function ge_TaskStepFinish:OnInitialize()
  self._step_id_to_subscriptions = {}
end

function ge_TaskStepFinish:Subscribe(subscription_id, table_cfg)
  local _task_step_id = tonumber(table_cfg) or 0
  if not self._step_id_to_subscriptions[_task_step_id] then
    self._step_id_to_subscriptions[_task_step_id] = {}
  end
  t_insert(self._step_id_to_subscriptions[_task_step_id], subscription_id)
end

function ge_TaskStepFinish:UnSubscribe(subscription_id)
  for _, subscription_ids in pairs(self._step_id_to_subscriptions) do
    for i, id in ipairs(subscription_ids) do
      if id == subscription_id then
        table.remove(subscription_ids, i)
        break
      end
    end
  end
end

function ge_TaskStepFinish:OnActivate()
  self.Super.Super.OnActivate(self)
  if next(self._step_id_to_subscriptions) == nil then
    self:Warning("\230\178\161\230\156\137\233\133\141\231\189\174\228\187\187\228\189\149\228\187\187\229\138\161\230\173\165\233\170\164\229\174\140\230\136\144\230\157\161\228\187\182\232\174\162\233\152\133\239\188\140\228\186\139\228\187\182\232\132\154\230\156\172\230\151\160\233\156\128\229\144\175\229\138\168")
    return
  end
  local TaskModule = self:GetOtherSubModule("GameTaskSystem")
  if not TaskModule then
    _SP.Logger.LogWarn("ge_TaskStepFinish:OnActivate:TaskModule is nil")
    return
  end
  self.TaskInfoSystem = TaskModule:GetSubModuleSystem("TaskInfoSystem")
  if not self.TaskInfoSystem then
    return
  end
  self.OnTaskStepFinishHandle = self.TaskInfoSystem.MultiCastDelegate_OnStepFinished:Register(self, self.OnTaskStepFinish)
end

function ge_TaskStepFinish:OnDeactivate()
  self.Super.Super.OnDeactivate(self)
  if self.OnTaskStepFinishHandle then
    self.TaskInfoSystem.MultiCastDelegate_OnStepFinished:UnRegister(self.OnTaskStepFinishHandle)
  end
  self.OnTaskStepFinishHandle = nil
end

function ge_TaskStepFinish:OnTaskStepFinish(TaskType, StepID)
  if not self.isActive then
    return
  end
  local to_remove_lv = {}
  for step_id, subscription_ids in pairs(self._step_id_to_subscriptions) do
    if StepID == step_id then
      for _, subscription_id in ipairs(subscription_ids) do
        self:NotifyListeners(subscription_id)
        self:Log(string.format("\228\187\187\229\138\161\230\173\165\233\170\164\229\174\140\230\136\144 %d %s", step_id, self:GetSubscriptionLogContext(subscription_id)))
      end
      t_insert(to_remove_lv, step_id)
    end
  end
  for _, lv in ipairs(to_remove_lv) do
    self._step_id_to_subscriptions[lv] = nil
  end
end

function ge_TaskStepFinish:Cleanup()
  self.Super.Super.Cleanup(self)
  self._step_id_to_subscriptions = {}
end

return ge_TaskStepFinish
