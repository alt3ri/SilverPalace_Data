local ge_EnterBattleField = _SP.MakeClass("Module/CommonSubModule/SubModule_Guide/GuideEvents/ge_ScriptBase")
local t_insert = table.insert
local ANY_KEY = "__any__"

function ge_EnterBattleField:OnInitialize()
  self._battle_field_to_subscriptions = {}
end

function ge_EnterBattleField:_NormalizeBattleFieldKey(table_cfg)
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
  self:Warning(string.format("\232\191\155\229\133\165\230\136\152\229\156\186\228\186\139\228\187\182\229\143\130\230\149\176\228\184\141\230\152\175\230\156\137\230\149\136\231\154\132 battleFieldID: %s", tostring(table_cfg)))
  return battle_field_key
end

function ge_EnterBattleField:Subscribe(subscription_id, table_cfg)
  local battle_field_key = self:_NormalizeBattleFieldKey(table_cfg)
  if not self._battle_field_to_subscriptions[battle_field_key] then
    self._battle_field_to_subscriptions[battle_field_key] = {}
  end
  t_insert(self._battle_field_to_subscriptions[battle_field_key], subscription_id)
end

function ge_EnterBattleField:UnSubscribe(subscription_id)
  for _, subscription_ids in pairs(self._battle_field_to_subscriptions) do
    for i, id in ipairs(subscription_ids) do
      if id == subscription_id then
        table.remove(subscription_ids, i)
        break
      end
    end
  end
end

function ge_EnterBattleField:OnActivate()
  self.Super.Super.OnActivate(self)
  if next(self._battle_field_to_subscriptions) == nil then
    self:Warning("\230\178\161\230\156\137\233\133\141\231\189\174\228\187\187\228\189\149\232\191\155\229\133\165\230\136\152\229\156\186\230\157\161\228\187\182\232\174\162\233\152\133\239\188\140\228\186\139\228\187\182\232\132\154\230\156\172\230\151\160\233\156\128\229\144\175\229\138\168")
    return
  end
  self._battle_field_module = self:GetOtherSubModule("BattleFieldModule")
  if not self._battle_field_module then
    self:Warning("\232\191\155\229\133\165\230\136\152\229\156\186\228\186\139\228\187\182\229\144\175\229\138\168\229\164\177\232\180\165\239\188\154BattleFieldModule \228\184\141\229\173\152\229\156\168")
    return
  end
  self._start_battle_field_handle = self._battle_field_module:RegisterOnStartBattleField(self, self.OnEnterBattleField)
end

function ge_EnterBattleField:OnDeactivate()
  self.Super.Super.OnDeactivate(self)
  if self._battle_field_module and self._start_battle_field_handle then
    self._battle_field_module:UnregisterOnStartBattleField(self._start_battle_field_handle)
  end
  self._start_battle_field_handle = nil
  self._battle_field_module = nil
end

function ge_EnterBattleField:OnEnterBattleField(battle_field_key)
  if not self.isActive then
    return
  end
  local normalized_key = self:_NormalizeBattleFieldKey(battle_field_key)
  local to_remove_keys = {}
  local target_keys = {normalized_key}
  if normalized_key ~= ANY_KEY then
    target_keys[#target_keys + 1] = ANY_KEY
  end
  for _, target_key in ipairs(target_keys) do
    local subscription_ids = self._battle_field_to_subscriptions[target_key]
    if subscription_ids then
      for _, subscription_id in ipairs(subscription_ids) do
        self:NotifyListeners(subscription_id)
        self:Log(string.format("\232\191\155\229\133\165\230\136\152\229\156\186\239\188\154%s %s", tostring(target_key), self:GetSubscriptionLogContext(subscription_id)))
      end
      to_remove_keys[#to_remove_keys + 1] = target_key
    end
  end
  for _, key in ipairs(to_remove_keys) do
    self._battle_field_to_subscriptions[key] = nil
  end
end

function ge_EnterBattleField:Cleanup()
  self.Super.Super.Cleanup(self)
  self._battle_field_to_subscriptions = {}
end

return ge_EnterBattleField
