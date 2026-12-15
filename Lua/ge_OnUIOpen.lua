local ge_OnUIOpen = _SP.MakeClass("Module/CommonSubModule/SubModule_Guide/GuideEvents/ge_ScriptBase")
local t_insert = table.insert

function ge_OnUIOpen:OnInitialize()
  self._uiname_pattern_to_subscriptions = {}
end

function ge_OnUIOpen:Subscribe(subscription_id, table_cfg)
  if not table_cfg then
    self:Error("ge_OnUIOpen:Subscribe \231\188\186\229\176\145table_cfg\229\143\130\230\149\176")
    return
  end
  local _require_ui_name = table_cfg or ""
  local _name_pattern = _require_ui_name .. "."
  if not self._uiname_pattern_to_subscriptions[_name_pattern] then
    self._uiname_pattern_to_subscriptions[_name_pattern] = {}
  end
  t_insert(self._uiname_pattern_to_subscriptions[_name_pattern], subscription_id)
end

function ge_OnUIOpen:UnSubscribe(subscription_id)
  for _, subscription_ids in pairs(self._uiname_pattern_to_subscriptions) do
    for i, id in ipairs(subscription_ids) do
      if id == subscription_id then
        table.remove(subscription_ids, i)
        break
      end
    end
  end
end

function ge_OnUIOpen:OnActivate()
  self.Super.Super.OnActivate(self)
  if next(self._uiname_pattern_to_subscriptions) == nil then
    self:Warning("\230\178\161\230\156\137\233\133\141\231\189\174\228\187\187\228\189\149\231\149\140\233\157\162\230\137\147\229\188\128\230\157\161\228\187\182\232\174\162\233\152\133\239\188\140\228\186\139\228\187\182\232\132\154\230\156\172\230\151\160\233\156\128\229\144\175\229\138\168")
    return
  end
  if _SP.UIManager then
    self._ui_open_handle = _SP.UIManager:RegisterListenOnWidgetOpened(self, self._OnUIOpened)
  end
end

function ge_OnUIOpen:OnDeactivate()
  self.Super.Super.OnDeactivate(self)
  if _SP.UIManager and self._ui_open_handle then
    _SP.UIManager:UnRegisterListenOnWidgetOpened(self._ui_open_handle)
    self._ui_open_handle = nil
  end
end

function ge_OnUIOpen:_OnUIOpened(controllerID, WidgetPath)
  if not self.isActive then
    return
  end
  local to_remove_lv = {}
  for _name_pattern, subscription_ids in pairs(self._uiname_pattern_to_subscriptions) do
    local found = string.find(WidgetPath, _name_pattern, 1, true)
    if found then
      for _, subscription_id in ipairs(subscription_ids) do
        self:NotifyListeners(subscription_id)
        self:Log(string.format("\231\149\140\233\157\162\229\188\128\229\144\175\239\188\154%s %s", _name_pattern, self:GetSubscriptionLogContext(subscription_id)))
      end
      t_insert(to_remove_lv, _name_pattern)
    end
  end
  for _, lv in ipairs(to_remove_lv) do
    self._uiname_pattern_to_subscriptions[lv] = nil
  end
end

function ge_OnUIOpen:Cleanup()
  self.Super.Super.Cleanup(self)
  self._uiname_pattern_to_subscriptions = {}
end

return ge_OnUIOpen
