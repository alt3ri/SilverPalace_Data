local ge_FinishBattleField = _SP.MakeClass("Module/CommonSubModule/SubModule_Guide/GuideEvents/ge_ScriptBase")
local t_insert = table.insert
local ANY_KEY = "__any__"

function ge_FinishBattleField:OnInitialize()
  self._battle_field_to_subscriptions = {}
end

function ge_FinishBattleField:_NormalizeBattleFieldKey(table_cfg)
  if nil == table_cfg then
    return ANY_KEY
  end
  local battle_field_key = string.gsub(tostring(table_cfg), "^%s*(.-)%s*$", "%1")
  if "" == battle_field_key then
    return ANY_KEY
  end
  local battle_field_id = tonumber(battle_field_key)
  if nil ~= battle_field_id then
    return battle_field_id
  end
  self:Warning(string.format("\229\174\140\230\136\144\230\136\152\229\156\186\228\186\139\228\187\182\229\143\130\230\149\176\228\184\141\230\152\175\230\156\137\230\149\136\231\154\132 battleFieldID: %s", tostring(table_cfg)))
  return battle_field_key
end

function ge_FinishBattleField:_NormalizeBattleFieldKeys(table_cfg)
  if nil == table_cfg then
    return {ANY_KEY}
  end
  local table_cfg_str = tostring(table_cfg)
  if not string.find(table_cfg_str, "#", 1, true) then
    return {
      self:_NormalizeBattleFieldKey(table_cfg)
    }
  end
  local battle_field_keys = {}
  local battle_field_key_map = {}
  for battle_field_cfg in string.gmatch(table_cfg_str, "[^#]+") do
    local battle_field_key = self:_NormalizeBattleFieldKey(battle_field_cfg)
    if not battle_field_key_map[battle_field_key] then
      battle_field_key_map[battle_field_key] = true
      battle_field_keys[#battle_field_keys + 1] = battle_field_key
    end
  end
  if 0 == #battle_field_keys then
    return {ANY_KEY}
  end
  return battle_field_keys
end

function ge_FinishBattleField:Subscribe(subscription_id, table_cfg)
  local battle_field_keys = self:_NormalizeBattleFieldKeys(table_cfg)
  for _, battle_field_key in ipairs(battle_field_keys) do
    if not self._battle_field_to_subscriptions[battle_field_key] then
      self._battle_field_to_subscriptions[battle_field_key] = {}
    end
    t_insert(self._battle_field_to_subscriptions[battle_field_key], subscription_id)
  end
end

function ge_FinishBattleField:UnSubscribe(subscription_id)
  for battle_field_key, subscription_ids in pairs(self._battle_field_to_subscriptions) do
    for i = #subscription_ids, 1, -1 do
      local id = subscription_ids[i]
      if id == subscription_id then
        table.remove(subscription_ids, i)
      end
    end
    if 0 == #subscription_ids then
      self._battle_field_to_subscriptions[battle_field_key] = nil
    end
  end
end

function ge_FinishBattleField:OnActivate()
  self.Super.Super.OnActivate(self)
  if next(self._battle_field_to_subscriptions) == nil then
    self:Warning("\230\178\161\230\156\137\233\133\141\231\189\174\228\187\187\228\189\149\229\174\140\230\136\144\230\136\152\229\156\186\230\157\161\228\187\182\232\174\162\233\152\133\239\188\140\228\186\139\228\187\182\232\132\154\230\156\172\230\151\160\233\156\128\229\144\175\229\138\168")
    return
  end
  self._battle_field_module = self:GetOtherSubModule("BattleFieldModule")
  if not self._battle_field_module then
    self:Warning("\229\174\140\230\136\144\230\136\152\229\156\186\228\186\139\228\187\182\229\144\175\229\138\168\229\164\177\232\180\165\239\188\154BattleFieldModule \228\184\141\229\173\152\229\156\168")
    return
  end
  self._finish_battle_field_handle = self._battle_field_module:RegisterOnFinishBattleField(self, self.OnFinishBattleField)
end

function ge_FinishBattleField:OnDeactivate()
  self.Super.Super.OnDeactivate(self)
  if self._battle_field_module and self._finish_battle_field_handle then
    self._battle_field_module:UnregisterOnFinishBattleField(self._finish_battle_field_handle)
  end
  self._finish_battle_field_handle = nil
  self._battle_field_module = nil
end

function ge_FinishBattleField:OnFinishBattleField(battle_field_key)
  if not self.isActive then
    return
  end
  local normalized_key = self:_NormalizeBattleFieldKey(battle_field_key)
  local notified_subscriptions = {}
  local subscription_ids_to_remove = {}
  local target_keys = {normalized_key}
  if normalized_key ~= ANY_KEY then
    target_keys[#target_keys + 1] = ANY_KEY
  end
  for _, target_key in ipairs(target_keys) do
    local subscription_ids = self._battle_field_to_subscriptions[target_key]
    if subscription_ids then
      for _, subscription_id in ipairs(subscription_ids) do
        if not notified_subscriptions[subscription_id] then
          notified_subscriptions[subscription_id] = true
          subscription_ids_to_remove[#subscription_ids_to_remove + 1] = subscription_id
          self:NotifyListeners(subscription_id)
          self:Log(string.format("\229\174\140\230\136\144\230\136\152\229\156\186\239\188\154%s %s", tostring(target_key), self:GetSubscriptionLogContext(subscription_id)))
        end
      end
    end
  end
  for _, subscription_id in ipairs(subscription_ids_to_remove) do
    self:UnSubscribe(subscription_id)
  end
end

function ge_FinishBattleField:Cleanup()
  self.Super.Super.Cleanup(self)
  self._battle_field_to_subscriptions = {}
end

return ge_FinishBattleField
