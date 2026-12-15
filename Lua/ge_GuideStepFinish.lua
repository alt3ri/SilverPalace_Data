local ge_GuideStepFinish = _SP.MakeClass("Module/CommonSubModule/SubModule_Guide/GuideEvents/ge_ScriptBase")
local t_insert = table.insert

function ge_GuideStepFinish:OnInitialize()
  self._step_id_to_subscriptions = {}
end

function ge_GuideStepFinish:Subscribe(subscription_id, table_cfg)
  local _task_step_id = tonumber(table_cfg) or 0
  if not self._step_id_to_subscriptions[_task_step_id] then
    self._step_id_to_subscriptions[_task_step_id] = {}
  end
  t_insert(self._step_id_to_subscriptions[_task_step_id], subscription_id)
end

function ge_GuideStepFinish:UnSubscribe(subscription_id)
  for _, subscription_ids in pairs(self._step_id_to_subscriptions) do
    for i, id in ipairs(subscription_ids) do
      if id == subscription_id then
        table.remove(subscription_ids, i)
        break
      end
    end
  end
end

function ge_GuideStepFinish:OnActivate()
  self.Super.Super.OnActivate(self)
  if next(self._step_id_to_subscriptions) == nil then
    self:Warning("\230\178\161\230\156\137\233\133\141\231\189\174\228\187\187\228\189\149\229\188\149\229\175\188\230\173\165\233\170\164\231\187\147\230\157\159\230\157\161\228\187\182\232\174\162\233\152\133\239\188\140\228\186\139\228\187\182\232\132\154\230\156\172\230\151\160\233\156\128\229\144\175\229\138\168")
    return
  end
  local GuideModule = self:GetOtherSubModule("Guide")
  if not GuideModule then
    _SP.Logger.LogWarn("ge_GuideStepFinish:OnActivate:GuideModule is nil")
    return
  end
  self.OnGuideStepFinishHandle = GuideModule:RegisterGuideStopDelegate(self, self.OnGuideStepFinish)
end

function ge_GuideStepFinish:OnDeactivate()
  self.Super.Super.OnDeactivate(self)
  local GuideModule = self:GetOtherSubModule("Guide")
  if GuideModule and self.OnGuideStepFinishHandle then
    GuideModule:UnRegisterGuideStopDelegate(self.OnGuideStepFinishHandle)
  end
  self.OnGuideStepFinishHandle = nil
end

function ge_GuideStepFinish:OnGuideStepFinish(StepID)
  if not self.isActive then
    return
  end
  local to_remove_lv = {}
  for step_id, subscription_ids in pairs(self._step_id_to_subscriptions) do
    if StepID == step_id then
      for _, subscription_id in ipairs(subscription_ids) do
        self:NotifyListeners(subscription_id)
        self:Log(string.format("\229\188\149\229\175\188\230\173\165\233\170\164\231\187\147\230\157\159 %d %s", step_id, self:GetSubscriptionLogContext(subscription_id)))
      end
      t_insert(to_remove_lv, step_id)
    end
  end
  for _, lv in ipairs(to_remove_lv) do
    self._step_id_to_subscriptions[lv] = nil
  end
end

function ge_GuideStepFinish:Cleanup()
  self.Super.Super.Cleanup(self)
  self._step_id_to_subscriptions = {}
end

return ge_GuideStepFinish
