local ge_UnlockCondition = _SP.MakeClass("Module/CommonSubModule/SubModule_Guide/GuideEvents/ge_ScriptBase")
local t_insert = table.insert
local ANY_KEY = "__any__"

function ge_UnlockCondition:OnInitialize()
  self._unlock_condition_to_subscriptions = {}
  self._unlock_condition_change_bind_id = nil
  self._global_event_module = nil
end

function ge_UnlockCondition:_NormalizeConditionKey(table_cfg)
  if nil == table_cfg then
    return ANY_KEY
  end
  local condition_key = string.gsub(tostring(table_cfg), "^%s*(.-)%s*$", "%1")
  if "" == condition_key then
    return ANY_KEY
  end
  local condition_id = tonumber(condition_key)
  if nil ~= condition_id then
    return condition_id
  end
  self:Warning(string.format("\232\167\163\233\148\129\230\157\161\228\187\182\228\186\139\228\187\182\229\143\130\230\149\176\228\184\141\230\152\175\230\156\137\230\149\136\231\154\132 unlockConditionID: %s", tostring(table_cfg)))
  return condition_key
end

function ge_UnlockCondition:Subscribe(subscription_id, table_cfg)
  local condition_key = self:_NormalizeConditionKey(table_cfg)
  if not self._unlock_condition_to_subscriptions[condition_key] then
    self._unlock_condition_to_subscriptions[condition_key] = {}
  end
  t_insert(self._unlock_condition_to_subscriptions[condition_key], subscription_id)
end

function ge_UnlockCondition:UnSubscribe(subscription_id)
  for _, subscription_ids in pairs(self._unlock_condition_to_subscriptions) do
    for i, id in ipairs(subscription_ids) do
      if id == subscription_id then
        table.remove(subscription_ids, i)
        break
      end
    end
  end
end

function ge_UnlockCondition:OnActivate()
  self.Super.Super.OnActivate(self)
  if next(self._unlock_condition_to_subscriptions) == nil then
    self:Warning("\230\178\161\230\156\137\233\133\141\231\189\174\228\187\187\228\189\149\232\167\163\233\148\129\230\157\161\228\187\182\232\174\162\233\152\133\239\188\140\228\186\139\228\187\182\232\132\154\230\156\172\230\151\160\233\156\128\229\144\175\229\138\168")
    return
  end
  self._global_event_module = self:GetOtherSubModule("GlobalEvent")
  if not self._global_event_module then
    self:Warning("GlobalEvent \229\173\144\230\168\161\229\157\151\228\184\141\229\173\152\229\156\168\239\188\140\230\151\160\230\179\149\231\155\145\229\144\172\232\167\163\233\148\129\230\157\161\228\187\182\229\143\152\229\140\150")
    return
  end
  self._unlock_condition_change_bind_id = self._global_event_module:RegisterUnlockConditionChange(self, self.OnUnlockConditionTriggered)
end

function ge_UnlockCondition:OnDeactivate()
  self.Super.Super.OnDeactivate(self)
  if self._global_event_module and self._unlock_condition_change_bind_id then
    self._global_event_module:UnregisterUnlockConditionChange(self._unlock_condition_change_bind_id)
  end
  self._unlock_condition_change_bind_id = nil
  self._global_event_module = nil
end

function ge_UnlockCondition:OnUnlockConditionTriggered(condition_key, unlock_state)
  if not self.isActive then
    return
  end
  if not unlock_state then
    return
  end
  local normalized_key = self:_NormalizeConditionKey(condition_key)
  local to_remove_keys = {}
  local target_keys = {normalized_key}
  if normalized_key ~= ANY_KEY then
    target_keys[#target_keys + 1] = ANY_KEY
  end
  for _, target_key in ipairs(target_keys) do
    local subscription_ids = self._unlock_condition_to_subscriptions[target_key]
    if subscription_ids then
      for _, subscription_id in ipairs(subscription_ids) do
        self:NotifyListeners(subscription_id)
        self:Log(string.format("\232\167\163\233\148\129\230\157\161\228\187\182\232\190\190\230\136\144\239\188\154%s %s", tostring(target_key), self:GetSubscriptionLogContext(subscription_id)))
      end
      to_remove_keys[#to_remove_keys + 1] = target_key
    end
  end
  for _, key in ipairs(to_remove_keys) do
    self._unlock_condition_to_subscriptions[key] = nil
  end
end

function ge_UnlockCondition:Cleanup()
  self.Super.Super.Cleanup(self)
  self._unlock_condition_to_subscriptions = {}
  self._unlock_condition_change_bind_id = nil
  self._global_event_module = nil
end

return ge_UnlockCondition
