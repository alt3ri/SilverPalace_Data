local ge_PlayerLevel = _SP.MakeClass("Module/CommonSubModule/SubModule_Guide/GuideEvents/ge_ScriptBase")
local t_insert = table.insert

function ge_PlayerLevel:OnInitialize()
  self._level_to_subscriptions = {}
end

function ge_PlayerLevel:Subscribe(subscription_id, table_cfg)
  local _require_level = tonumber(table_cfg) or 0
  if not self._level_to_subscriptions[_require_level] then
    self._level_to_subscriptions[_require_level] = {}
  end
  t_insert(self._level_to_subscriptions[_require_level], subscription_id)
end

function ge_PlayerLevel:UnSubscribe(subscription_id)
  for _, subscription_ids in pairs(self._level_to_subscriptions) do
    for i, id in ipairs(subscription_ids) do
      if id == subscription_id then
        table.remove(subscription_ids, i)
        break
      end
    end
  end
end

function ge_PlayerLevel:OnActivate()
  self.Super.Super.OnActivate(self)
  if next(self._level_to_subscriptions) == nil then
    self:Warning("\230\178\161\230\156\137\233\133\141\231\189\174\228\187\187\228\189\149\231\142\169\229\174\182\231\173\137\231\186\167\230\157\161\228\187\182\232\174\162\233\152\133\239\188\140\228\186\139\228\187\182\232\132\154\230\156\172\230\151\160\233\156\128\229\144\175\229\138\168")
    return
  end
  self.WorldAndTeamLevelChangeBindId = _SP.NetWork:RegisterWorldAndTeamLevelChangeDelegate(self, self.OnPlayerLevelChanged)
  self:OnPlayerLevelChanged(0, 0, 0, 0, 0, _SP.NetWork:GetPlayerTeamLevel(), 0, 0)
end

function ge_PlayerLevel:OnDeactivate()
  self.Super.Super.OnDeactivate(self)
  _SP.NetWork:UnRegisterWorldAndTeamLevelChangeDelegate(self.WorldAndTeamLevelChangeBindId)
end

function ge_PlayerLevel:OnPlayerLevelChanged(_, WorldLevel, PreWorldLevelMax, WorldLevelMax, PreTeamLevel, TeamLevel, PreTeamExp, TeamExp)
  if not self.isActive then
    return
  end
  local to_remove_lv = {}
  for require_lv, subscription_ids in pairs(self._level_to_subscriptions) do
    if require_lv <= TeamLevel then
      for _, subscription_id in ipairs(subscription_ids) do
        self:NotifyListeners(subscription_id)
        self:Log(string.format("\231\142\169\229\174\182\231\173\137\231\186\167\229\143\152\229\140\150\239\188\154%d %s", TeamLevel, self:GetSubscriptionLogContext(subscription_id)))
      end
      t_insert(to_remove_lv, require_lv)
    end
  end
  for _, lv in ipairs(to_remove_lv) do
    self._level_to_subscriptions[lv] = nil
  end
end

function ge_PlayerLevel:Cleanup()
  self.Super.Super.Cleanup(self)
  self._level_to_subscriptions = {}
end

return ge_PlayerLevel
