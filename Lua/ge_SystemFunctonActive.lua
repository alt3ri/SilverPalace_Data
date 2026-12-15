local ge_SystemFunctonActive = _SP.MakeClass("Module/CommonSubModule/SubModule_Guide/GuideEvents/ge_ScriptBase")
local t_insert = table.insert
local MATCH_ROOT_KEYS = {
  ActiveParams = true,
  DeActiveParams = true,
  SwitcherParams = true,
  ObserverParams = true
}
local DEFAULT_MATCH_ROOTS = {
  "ActiveParams",
  "SwitcherParams",
  "ObserverParams"
}

function ge_SystemFunctonActive:OnInitialize()
  self._system_id_to_subscriptions = {}
  self._system_active_handles = {}
end

function ge_SystemFunctonActive:_TrimString(value)
  local text = tostring(value or "")
  return (string.gsub(text, "^%s*(.-)%s*$", "%1"))
end

function ge_SystemFunctonActive:_ParseConfigValue(value)
  local text = self:_TrimString(value)
  if "" == text then
    return ""
  end
  local first_char = string.sub(text, 1, 1)
  local last_char = string.sub(text, -1, -1)
  if #text >= 2 and ("\"" == first_char and "\"" == last_char or "'" == first_char and "'" == last_char) then
    text = string.sub(text, 2, -2)
  end
  local lower_text = string.lower(text)
  if "true" == lower_text then
    return true
  end
  if "false" == lower_text then
    return false
  end
  local number_value = tonumber(text)
  if nil ~= number_value then
    return number_value
  end
  return text
end

function ge_SystemFunctonActive:_SplitPathSegments(path)
  local path_segments = {}
  for segment in string.gmatch(tostring(path or ""), "[^%.]+") do
    local trimmed_segment = self:_TrimString(segment)
    if "" ~= trimmed_segment then
      path_segments[#path_segments + 1] = trimmed_segment
    end
  end
  return path_segments
end

function ge_SystemFunctonActive:_ParseSubscribeConfig(table_cfg)
  local config_tokens = {}
  if type(table_cfg) == "table" then
    for i = 1, #table_cfg do
      local token = self:_TrimString(table_cfg[i])
      if "" ~= token then
        config_tokens[#config_tokens + 1] = token
      end
    end
  else
    config_tokens = self:_SplitConfigTokens(table_cfg)
  end
  local require_system = tonumber(config_tokens[1]) or 0
  if #config_tokens <= 1 then
    return require_system, nil
  end
  local field_path, expected_value_text = self:_ParseInlineMatchRule(config_tokens[2])
  if nil ~= field_path then
    if #config_tokens > 2 then
      self:Warning("\231\179\187\231\187\159\229\138\159\232\131\189\230\191\128\230\180\187\228\186\139\228\187\182\228\187\133\230\148\175\230\140\129\228\184\128\230\157\161\229\143\130\230\149\176\232\167\132\229\136\153\239\188\140\233\162\157\229\164\150\233\133\141\231\189\174\229\176\134\232\162\171\229\191\189\231\149\165")
    end
    return require_system, self:_BuildMatchRule(field_path, expected_value_text)
  end
  field_path = config_tokens[2]
  expected_value_text = config_tokens[3]
  if nil == expected_value_text then
    local rule = self:_BuildMatchRule(field_path, nil)
    if nil ~= rule then
      self:Warning(string.format("\231\179\187\231\187\159\229\138\159\232\131\189\230\191\128\230\180\187\228\186\139\228\187\182\229\143\130\230\149\176\231\188\186\229\176\145\229\173\151\230\174\181\229\128\188\239\188\140\229\176\134\228\187\133\230\163\128\230\159\165\229\173\151\230\174\181\229\173\152\229\156\168: %s", tostring(field_path)))
    end
    return require_system, rule
  end
  if #config_tokens > 3 then
    self:Warning("\231\179\187\231\187\159\229\138\159\232\131\189\230\191\128\230\180\187\228\186\139\228\187\182\228\187\133\230\148\175\230\140\129\228\184\128\230\157\161\229\143\130\230\149\176\232\167\132\229\136\153\239\188\140\233\162\157\229\164\150\233\133\141\231\189\174\229\176\134\232\162\171\229\191\189\231\149\165")
  end
  return require_system, self:_BuildMatchRule(field_path, expected_value_text)
end

function ge_SystemFunctonActive:_SplitConfigTokens(table_cfg)
  local config_text = self:_TrimString(table_cfg)
  if "" == config_text then
    return {}
  end
  local delimiters = {
    ",",
    "|",
    ";"
  }
  for _, delimiter in ipairs(delimiters) do
    local raw_tokens = _SP.SPUtil.split(config_text, delimiter)
    if nil ~= raw_tokens and #raw_tokens > 1 then
      local tokens = {}
      for _, token in ipairs(raw_tokens) do
        local trimmed_token = self:_TrimString(token)
        if "" ~= trimmed_token then
          tokens[#tokens + 1] = trimmed_token
        end
      end
      if #tokens > 0 then
        return tokens
      end
    end
  end
  return {config_text}
end

function ge_SystemFunctonActive:_ParseInlineMatchRule(token)
  local field_path, expected_value = string.match(token, "^([^=]+)=(.*)$")
  if nil == field_path then
    field_path, expected_value = string.match(token, "^([^:]+):(.*)$")
  end
  if nil == field_path then
    return nil, nil
  end
  field_path = self:_TrimString(field_path)
  if "" == field_path then
    return nil, nil
  end
  return field_path, self:_TrimString(expected_value)
end

function ge_SystemFunctonActive:_BuildMatchRule(field_path, expected_value_text)
  local normalized_path = self:_TrimString(field_path)
  if "" == normalized_path then
    return nil
  end
  local rule = {
    FieldPath = normalized_path,
    PathSegments = self:_SplitPathSegments(normalized_path),
    RequireValueMatch = nil ~= expected_value_text,
    ExpectedValueRaw = nil ~= expected_value_text and self:_TrimString(expected_value_text) or nil
  }
  rule.ExpectedValue = rule.RequireValueMatch and self:_ParseConfigValue(rule.ExpectedValueRaw) or nil
  return rule
end

function ge_SystemFunctonActive:_BuildPrefixedPathSegments(path_segments, root_key)
  local prefixed_segments = {root_key}
  for _, segment in ipairs(path_segments) do
    prefixed_segments[#prefixed_segments + 1] = segment
  end
  return prefixed_segments
end

function ge_SystemFunctonActive:_TryGetValueByPath(current, path_segments, index)
  if index > #path_segments then
    return true, current
  end
  if type(current) ~= "table" then
    return false, nil
  end
  local next_value = current[path_segments[index]]
  if nil == next_value then
    return false, nil
  end
  return self:_TryGetValueByPath(next_value, path_segments, index + 1)
end

function ge_SystemFunctonActive:_IsFieldValueMatched(actual_value, match_rule)
  if not match_rule.RequireValueMatch then
    return nil ~= actual_value
  end
  local expected_value = match_rule.ExpectedValue
  if actual_value == expected_value then
    return true
  end
  if type(actual_value) == "string" and self:_ParseConfigValue(actual_value) == expected_value then
    return true
  end
  if type(expected_value) == "number" then
    local actual_number = tonumber(actual_value)
    if nil ~= actual_number and actual_number == expected_value then
      return true
    end
  elseif type(expected_value) == "boolean" and (1 == actual_value or 0 == actual_value) then
    return 1 == actual_value == expected_value
  end
  if type(actual_value) ~= "table" then
    return tostring(actual_value) == tostring(match_rule.ExpectedValueRaw)
  end
  return false
end

function ge_SystemFunctonActive:_FindMatchedFieldByName(current, field_name, match_rule, visited)
  if type(current) ~= "table" then
    return false
  end
  if visited[current] then
    return false
  end
  visited[current] = true
  local field_value = current[field_name]
  if nil ~= field_value and self:_IsFieldValueMatched(field_value, match_rule) then
    return true
  end
  for _, child in pairs(current) do
    if type(child) == "table" and self:_FindMatchedFieldByName(child, field_name, match_rule, visited) then
      return true
    end
  end
  return false
end

function ge_SystemFunctonActive:_IsParamRuleMatched(params, match_rule)
  local path_segments = match_rule.PathSegments
  if 0 == #path_segments then
    return false
  end
  if #path_segments > 1 then
    local candidate_paths = {path_segments}
    if not MATCH_ROOT_KEYS[path_segments[1]] then
      for _, root_key in ipairs(DEFAULT_MATCH_ROOTS) do
        candidate_paths[#candidate_paths + 1] = self:_BuildPrefixedPathSegments(path_segments, root_key)
      end
    end
    for _, candidate_path in ipairs(candidate_paths) do
      local found, actual_value = self:_TryGetValueByPath(params, candidate_path, 1)
      if found and self:_IsFieldValueMatched(actual_value, match_rule) then
        return true
      end
    end
    return false
  end
  local field_name = path_segments[1]
  local found, actual_value = self:_TryGetValueByPath(params, path_segments, 1)
  if found and self:_IsFieldValueMatched(actual_value, match_rule) then
    return true
  end
  for _, root_key in ipairs(DEFAULT_MATCH_ROOTS) do
    local root_value = params[root_key]
    if type(root_value) == "table" and self:_FindMatchedFieldByName(root_value, field_name, match_rule, {}) then
      return true
    end
  end
  return false
end

function ge_SystemFunctonActive:_IsSubscriptionItemListEmpty(subscription_items)
  return nil == subscription_items or 0 == #subscription_items
end

function ge_SystemFunctonActive:Subscribe(subscription_id, table_cfg)
  local require_system, require_param_rule = self:_ParseSubscribeConfig(table_cfg)
  if not self._system_id_to_subscriptions[require_system] then
    self._system_id_to_subscriptions[require_system] = {}
  end
  t_insert(self._system_id_to_subscriptions[require_system], {SubscriptionID = subscription_id, RequireParamRule = require_param_rule})
end

function ge_SystemFunctonActive:UnSubscribe(subscription_id)
  for system_id, subscription_items in pairs(self._system_id_to_subscriptions) do
    for i = #subscription_items, 1, -1 do
      if subscription_items[i].SubscriptionID == subscription_id then
        table.remove(subscription_items, i)
        break
      end
    end
    if self:_IsSubscriptionItemListEmpty(subscription_items) then
      self._system_id_to_subscriptions[system_id] = nil
    end
  end
end

function ge_SystemFunctonActive:OnActivate()
  self.Super.Super.OnActivate(self)
  if next(self._system_id_to_subscriptions) == nil then
    self:Warning("\230\178\161\230\156\137\233\133\141\231\189\174\228\187\187\228\189\149\231\179\187\231\187\159\229\138\159\232\131\189\230\191\128\230\180\187\230\157\161\228\187\182\232\174\162\233\152\133\239\188\140\228\186\139\228\187\182\232\132\154\230\156\172\230\151\160\233\156\128\229\144\175\229\138\168")
    return
  end
  for system_id, _ in pairs(self._system_id_to_subscriptions) do
    local ObserverHandle = _SP.SystemFunctionController:RequestSystemObserverHandle(system_id)
    if ObserverHandle then
      local ActiveBindID = ObserverHandle:RegisterOnSystemFunctionActive(self, self._OnSystemFunctionActive)
      self._system_active_handles[system_id] = ActiveBindID
    end
  end
end

function ge_SystemFunctonActive:OnDeactivate()
  self.Super.Super.OnDeactivate(self)
  for system_id, bind_id in pairs(self._system_active_handles) do
    local ObserverHandle = _SP.SystemFunctionController:RequestSystemObserverHandle(system_id)
    if ObserverHandle then
      ObserverHandle:UnRegisterOnSystemFunctionActive(bind_id)
    end
  end
  self._system_active_handles = {}
end

function ge_SystemFunctonActive:_OnSystemFunctionActive(SystemFunctionType, Params)
  if not self.isActive then
    return
  end
  local to_remove_lv = {}
  for system_id, subscription_items in pairs(self._system_id_to_subscriptions) do
    if SystemFunctionType == system_id then
      for i = #subscription_items, 1, -1 do
        local subscription_item = subscription_items[i]
        local require_param_rule = subscription_item.RequireParamRule
        if nil == require_param_rule or type(Params) == "table" and self:_IsParamRuleMatched(Params, require_param_rule) then
          self:NotifyListeners(subscription_item.SubscriptionID)
          self:Log(string.format("\231\179\187\231\187\159\229\138\159\232\131\189\230\191\128\230\180\187 %d %s", system_id, self:GetSubscriptionLogContext(subscription_item.SubscriptionID)))
          table.remove(subscription_items, i)
        end
      end
      if self:_IsSubscriptionItemListEmpty(subscription_items) then
        t_insert(to_remove_lv, system_id)
      end
    end
  end
  for _, lv in ipairs(to_remove_lv) do
    self._system_id_to_subscriptions[lv] = nil
  end
end

function ge_SystemFunctonActive:Cleanup()
  self.Super.Super.Cleanup(self)
  self._system_id_to_subscriptions = {}
  self._system_active_handles = {}
end

return ge_SystemFunctonActive
