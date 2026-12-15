local ge_OnSystemUnlock = _SP.MakeClass("Module/CommonSubModule/SubModule_Guide/GuideEvents/ge_ScriptBase")
local t_insert = table.insert

function ge_OnSystemUnlock:OnInitialize()
  self._system_id_to_subscriptions = {}
  self._system_unlock_handles = {}
end

function ge_OnSystemUnlock:Subscribe(subscription_id, table_cfg)
  local _require_system = tonumber(table_cfg) or 0
  if not self._system_id_to_subscriptions[_require_system] then
    self._system_id_to_subscriptions[_require_system] = {}
  end
  t_insert(self._system_id_to_subscriptions[_require_system], subscription_id)
end

function ge_OnSystemUnlock:UnSubscribe(subscription_id)
  for _, subscription_ids in pairs(self._system_id_to_subscriptions) do
    for i, id in ipairs(subscription_ids) do
      if id == subscription_id then
        table.remove(subscription_ids, i)
        break
      end
    end
  end
end

function ge_OnSystemUnlock:OnActivate()
  self.Super.Super.OnActivate(self)
  if next(self._system_id_to_subscriptions) == nil then
    self:Warning("\230\178\161\230\156\137\233\133\141\231\189\174\228\187\187\228\189\149\231\179\187\231\187\159\232\167\163\233\148\129\230\157\161\228\187\182\232\174\162\233\152\133\239\188\140\228\186\139\228\187\182\232\132\154\230\156\172\230\151\160\233\156\128\229\144\175\229\138\168")
    return
  end
  for system_id, subscription_ids in pairs(self._system_id_to_subscriptions) do
    local ObserverHandle = _SP.SystemFunctionController:RequestSystemObserverHandle(system_id)
    if ObserverHandle then
      local UnLockBindID = ObserverHandle:RegisterOnSystemFunctionUnLock(self, self._OnSystemUnLock)
      self._system_unlock_handles[system_id] = UnLockBindID
    end
  end
end

function ge_OnSystemUnlock:OnDeactivate()
  self.Super.Super.OnDeactivate(self)
  for system_id, bind_id in pairs(self._system_unlock_handles) do
    local ObserverHandle = _SP.SystemFunctionController:RequestSystemObserverHandle(system_id)
    if ObserverHandle then
      ObserverHandle:UnRegisterOnSystemFunctionUnLock(bind_id)
    end
  end
end

function ge_OnSystemUnlock:_OnSystemUnLock(SystemFunctionType, Params)
  if not self.isActive then
    return
  end
  local to_remove_lv = {}
  for system_id, subscription_ids in pairs(self._system_id_to_subscriptions) do
    if SystemFunctionType == system_id then
      for _, subscription_id in ipairs(subscription_ids) do
        self:NotifyListeners(subscription_id)
        self:Log(string.format("\231\179\187\231\187\159\232\167\163\233\148\129 %d %s", system_id, self:GetSubscriptionLogContext(subscription_id)))
      end
      t_insert(to_remove_lv, system_id)
    end
  end
  for _, lv in ipairs(to_remove_lv) do
    self._system_id_to_subscriptions[lv] = nil
  end
end

function ge_OnSystemUnlock:Cleanup()
  self.Super.Super.Cleanup(self)
  self._system_id_to_subscriptions = {}
end

return ge_OnSystemUnlock
